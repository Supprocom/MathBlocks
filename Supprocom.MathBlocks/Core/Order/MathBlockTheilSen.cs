namespace Supprocom.MathBlocks;

// The Theil-Sen slope of trailing windows, the one route of CoreCLR and the device (window.statistics.theil-sen-slope and its
// masked forms): the exact median of the pair slopes (y[j] - y[i]) / (x[j] - x[i]) over the pairs with x[j] != x[i].
//
// Each series of a window is rounded to whole multiples of 2^(E - 51), E the exponent of the window's largest magnitude. A
// float within a factor 2^28 of the largest is unchanged; a smaller one changes by less than the last place of any
// difference it enters that matters. Every difference of two rounded values is then exact as a double, so a pair's slope is
// its true quotient rounded once, and "slope <= b" is one consistent order for every b.
//
// The window's rows are kept in the order of their residuals y - b*x at the current b, with the number K of pairs whose slope
// is at most b. A row enters or leaves in one pass over the order. b then moves to the median: the slopes of ranks K - 1 and
// K are those of neighbours in the order, and re-sorting by insertion at a new b exchanges exactly the pairs passed. The
// steps are secant steps on K, and after FreeSteps every second one halves the interval of doubles between the bounds, so a
// window ends within FreeSteps + 130 steps whatever its values. The result is a function of the window alone.
//
// The state is 8 + 2*width + (width + 1) / 2 doubles: the totals, then x and y in residual order, then their row numbers.
internal static unsafe class MathBlockTheilSen
{
    private const int FreeSteps = 8;

    // 64 halvings of the doubles, one every second step, and two steps to spare.
    private const int StepLimit = FreeSteps + 130;

    // state[0] is 0 before the first row, or the state holds the window that ended one row earlier. Returns whether the row
    // is computed: every value finite, two distinct x, and a finite median.
    public static bool Row(float* x, float* y, int end, int width, double* state, float* value)
    {
        long* totals = (long*)state;
        int first = end - width + 1;
        int largestX = 0;
        int largestY = 0;
        for (int row = first; row <= end; row++)
        {
            int bitsX = System.BitConverter.SingleToInt32Bits(x[row]) & 2147483647;
            int bitsY = System.BitConverter.SingleToInt32Bits(y[row]) & 2147483647;
            largestX = bitsX > largestX ? bitsX : largestX;
            largestY = bitsY > largestY ? bitsY : largestY;
        }
        if (largestX >= 2139095040 || largestY >= 2139095040)
        {
            totals[0] = 0L;
            return false;
        }
        int exponentX = (largestX >> 23) - 127;
        int exponentY = (largestY >> 23) - 127;
        double* orderX = state + 8;
        double* orderY = orderX + width;
        int* rows = (int*)(orderY + width);
        // A new grid keeps the state only if no value that stays is rounded differently on it.
        bool keep = totals[0] == 1L;
        if (keep && (totals[1] != exponentX || totals[2] != exponentY))
        {
            for (int row = first; row < end; row++)
                keep = keep && Grid(x[row], (int)totals[1]) == Grid(x[row], exponentX) && Grid(y[row], (int)totals[2]) == Grid(y[row], exponentY);
        }
        double b = keep ? state[5] : 0.0;
        double density = keep ? state[6] : 0.0;
        long atMost = keep ? totals[3] : 0L;
        long pairs = keep ? totals[4] : 0L;
        if (keep)
        {
            Remove(orderX, orderY, rows, width, end - width, &atMost, &pairs);
            Insert(orderX, orderY, rows, width - 1, Grid(x[end], exponentX), Grid(y[end], exponentY), end, b, &atMost, &pairs);
        }
        else
        {
            for (int size = 0; size < width; size++)
                Insert(orderX, orderY, rows, size, Grid(x[first + size], exponentX), Grid(y[first + size], exponentY), first + size, b, &atMost, &pairs);
        }
        totals[0] = 1L;
        totals[1] = exponentX;
        totals[2] = exponentY;

        bool computed = false;
        if (pairs > 0L)
        {
            long lowerRank = (pairs - 1L) / 2L;
            long upperRank = pairs / 2L;
            double lower = double.NegativeInfinity;
            double upper = double.PositiveInfinity;
            double previous = 0.0;
            long previousAtMost = -1L;
            for (int step = 0; step < StepLimit && !computed; step++)
            {
                double below;
                double above;
                Neighbours(orderX, orderY, width, &below, &above);
                // below is the slope of rank atMost - 1 and above the slope of rank atMost.
                if ((pairs & 1L) != 0L && (atMost == lowerRank + 1L || atMost == lowerRank))
                {
                    *value = (float)(atMost == lowerRank ? above : below);
                    computed = true;
                    break;
                }
                if ((pairs & 1L) == 0L && atMost == upperRank)
                {
                    *value = (float)below * 0.5f + (float)above * 0.5f;
                    computed = true;
                    break;
                }
                if (atMost <= lowerRank)
                    lower = above;
                else
                    upper = below;
                // Tied slopes: the count jumps over the wanted ranks, and both bounds are then that slope.
                if (lower >= upper)
                {
                    *value = (float)lower;
                    computed = true;
                    break;
                }
                if (previousAtMost >= 0L && System.Math.Abs(atMost - previousAtMost) >= 8L && b != previous)
                {
                    double slopeDensity = (atMost - previousAtMost) / (b - previous);
                    if (slopeDensity > 0.0 && slopeDensity < double.PositiveInfinity)
                        density = slopeDensity;
                }
                previous = b;
                previousAtMost = atMost;
                double under = Value(Ordinal(upper) - 1L);
                long low = Ordinal(lower);
                double middle = Value(low + (long)((ulong)(Ordinal(under) - low) >> 1));
                double missing = ((pairs & 1L) != 0L ? lowerRank + 0.5 : upperRank) - atMost;
                double next = atMost <= lowerRank ? above : under;
                if (System.Math.Abs(missing) > 4.0 && density > 0.0)
                    next = b + missing / density;
                if (step >= FreeSteps && ((step - FreeSteps) & 1) == 0)
                    next = middle;
                // The next trial stays between the bounds and below the upper one, so every step narrows them.
                if (atMost <= lowerRank && next < above)
                    next = above;
                next = next < lower ? lower : (next > under ? under : next);
                if (!(next > double.NegativeInfinity && next < double.PositiveInfinity))
                    next = middle;
                if (density == 0.0)
                    density = pairs / (1.0 + System.Math.Abs(next));
                b = next;
                Sort(orderX, orderY, rows, width, b, &atMost);
            }
        }
        state[5] = b;
        state[6] = density;
        totals[3] = atMost;
        totals[4] = pairs;
        return computed && float.IsFinite(*value);
    }

    private static double PowerOfTwo(int exponent)
    {
        return System.BitConverter.Int64BitsToDouble((long)(1023 + exponent) << 52);
    }

    // The value rounded to the grid of a window whose largest exponent is exponent. Adding 0 turns -0 into +0.
    private static double Grid(float value, int exponent)
    {
        return System.Math.Round(value * PowerOfTwo(51 - exponent)) * PowerOfTwo(exponent - 51) + 0.0;
    }

    // The doubles in their order as whole numbers, both zeros 0.
    private static long Ordinal(double value)
    {
        long bits = System.BitConverter.DoubleToInt64Bits(value);
        return bits >= 0L ? bits : (-9223372036854775807L - 1L) - bits;
    }

    private static double Value(long ordinal)
    {
        long bits = ordinal >= 0L ? ordinal : (-9223372036854775807L - 1L) - ordinal;
        return System.BitConverter.Int64BitsToDouble(bits);
    }

    // dy / dx <= b with one rounding of the quotient, dx > 0. The product decides unless the two are too close to call.
    private static bool AtMost(double dy, double dx, double b)
    {
        double product = b * dx;
        double difference = product - dy;
        double margin = 8e-16 * (System.Math.Abs(product) + System.Math.Abs(dy));
        if (difference > margin)
            return true;
        if (difference < -margin)
            return false;
        return dy / dx <= b;
    }

    // Whether row i comes before row j in the order at b: by residual, then the larger x, then the row number.
    private static bool Before(double xi, double yi, int rowI, double xj, double yj, int rowJ, double b)
    {
        double dx = xj - xi;
        double dy = yj - yi;
        if (dx > 0.0)
            return !AtMost(dy, dx, b);
        if (dx < 0.0)
            return AtMost(-dy, -dx, b);
        return dy != 0.0 ? dy > 0.0 : rowI < rowJ;
    }

    // Adds a row to the size rows of the order. A pair counts in atMost when its larger x comes first.
    private static void Insert(double* orderX, double* orderY, int* rows, int size, double x, double y, int row, double b, long* atMost, long* pairs)
    {
        int low = 0;
        int high = size;
        while (low < high)
        {
            int middle = low + ((high - low) >> 1);
            if (Before(orderX[middle], orderY[middle], rows[middle], x, y, row, b))
                low = middle + 1;
            else
                high = middle;
        }
        for (int place = 0; place < low; place++)
        {
            if (orderX[place] > x)
                *atMost += 1L;
            if (orderX[place] != x)
                *pairs += 1L;
        }
        for (int place = size; place > low; place--)
        {
            double movedX = orderX[place - 1];
            orderX[place] = movedX;
            orderY[place] = orderY[place - 1];
            rows[place] = rows[place - 1];
            if (movedX < x)
                *atMost += 1L;
            if (movedX != x)
                *pairs += 1L;
        }
        orderX[low] = x;
        orderY[low] = y;
        rows[low] = row;
    }

    private static void Remove(double* orderX, double* orderY, int* rows, int width, int row, long* atMost, long* pairs)
    {
        int position = 0;
        while (position < width - 1 && rows[position] != row)
            position++;
        double x = orderX[position];
        for (int place = 0; place < position; place++)
        {
            if (orderX[place] > x)
                *atMost -= 1L;
            if (orderX[place] != x)
                *pairs -= 1L;
        }
        for (int place = position + 1; place < width; place++)
        {
            double movedX = orderX[place];
            if (movedX < x)
                *atMost -= 1L;
            if (movedX != x)
                *pairs -= 1L;
            orderX[place - 1] = movedX;
            orderY[place - 1] = orderY[place];
            rows[place - 1] = rows[place];
        }
    }

    // The largest slope at most b and the smallest above it, each the slope of two neighbours in the order.
    private static void Neighbours(double* orderX, double* orderY, int width, double* below, double* above)
    {
        double largest = double.NegativeInfinity;
        double smallest = double.PositiveInfinity;
        for (int place = 0; place + 1 < width; place++)
        {
            double dx = orderX[place + 1] - orderX[place];
            if (dx > 0.0)
            {
                double dy = orderY[place + 1] - orderY[place];
                if (!(dy - smallest * dx > 8e-16 * (System.Math.Abs(dy) + System.Math.Abs(smallest * dx))))
                {
                    double slope = dy / dx;
                    smallest = slope < smallest ? slope : smallest;
                }
            }
            else if (dx < 0.0)
            {
                double dy = orderY[place] - orderY[place + 1];
                double run = -dx;
                if (!(largest * run - dy > 8e-16 * (System.Math.Abs(dy) + System.Math.Abs(largest * run))))
                {
                    double slope = dy / run;
                    largest = slope > largest ? slope : largest;
                }
            }
        }
        *below = largest;
        *above = smallest;
    }

    // Insertion sort of the almost sorted order at b: each exchange is one pair slope passed.
    private static void Sort(double* orderX, double* orderY, int* rows, int width, double b, long* atMost)
    {
        for (int index = 1; index < width; index++)
        {
            double x = orderX[index];
            double y = orderY[index];
            int row = rows[index];
            int place = index - 1;
            while (place >= 0 && Before(x, y, row, orderX[place], orderY[place], rows[place], b))
            {
                if (x > orderX[place])
                    *atMost += 1L;
                else if (x < orderX[place])
                    *atMost -= 1L;
                orderX[place + 1] = orderX[place];
                orderY[place + 1] = orderY[place];
                rows[place + 1] = rows[place];
                place--;
            }
            orderX[place + 1] = x;
            orderY[place + 1] = y;
            rows[place + 1] = row;
        }
    }
}
