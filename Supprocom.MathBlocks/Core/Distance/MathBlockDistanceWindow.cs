namespace Supprocom.MathBlocks;

// The distance correlation of trailing windows, the one route of CoreCLR and the device (window.statistics.distance-correlation
// and its masked forms). Each series is rounded to whole multiples of 2^E, with E from the window's own range (max - min),
// in steps of 4, so that the range takes at most bits bits; distances are differences, so the level of the values does not
// matter. With a[i] the sum of member i's distances in x and b[i] in y, P the sum over pairs of dx dy and Tx, Ty the sums
// over pairs of the squared distances, the doubly centred moment times width^4 is
// width^2 * 2 P - 2 width * sum a[i] b[i] + (sum a)(sum b), and the variances are the same with a series against itself.
// One row entering and one leaving updates all of it in one pass over the window. Every number kept is a whole number and
// the three sums of products are added as 128-bit numbers, so a row's bits depend on its window only. A member's q is
// computed again from the series when it is needed; only the row sums are kept, and each fits 32 bits.
internal static unsafe class MathBlockDistanceWindow
{
    // The totals the caller holds for its slid window: 1 when they and the row sums hold a window, the two exponents,
    // then P, Tx, Ty, sum a, sum b.
    public const int Totals = 8;

    // The most bits of a range for which every whole number fits a signed 64-bit one: the largest b with
    // width (width - 1) 2^(2b) below 2^63, which bounds P, Tx, Ty and every a[i] b[i], and puts
    // every a[i] and b[i] below 2^32.
    public static int Bits(int width)
    {
        long pairs = (long)width * (width - 1);
        int length = 0;
        while (pairs > 0L)
        {
            length++;
            pairs >>= 1;
        }
        return (63 - length) / 2;
    }

    private static int Exponent(double value)
    {
        return (int)((System.BitConverter.DoubleToInt64Bits(value) >> 52) & 2047L) - 1023;
    }

    // The exponent of the unit: from the range, and no smaller than keeps the values themselves below 2^61 units, which
    // matters for double values alone (a float window's level is at most 2^25 times its range).
    private static int Unit(double low, double high, int bits)
    {
        int exponent = Exponent(high - low) + 1 - bits;
        double largest = high > -low ? high : -low;
        int lowest = Exponent(largest) - 60;
        exponent = exponent > lowest ? exponent : lowest;
        return ((exponent + 3) >> 2) << 2;
    }

    private static double Scale(int exponent)
    {
        return System.BitConverter.Int64BitsToDouble((long)(1023 - exponent) << 52);
    }

    // Adds a product that is not negative to a 128-bit sum.
    private static void Add(ulong* low, ulong* high, long product)
    {
        ulong sum = *low + (ulong)product;
        *high += sum < *low ? 1UL : 0UL;
        *low = sum;
    }

    private static double ToDouble(ulong low, ulong high)
    {
        return (double)high * 18446744073709551616.0 + (double)low;
    }

    // The quantised value: the nearest whole number of units, a half going to the even one.
    private static long Quantise(float value, double scale)
    {
        double units = value * scale;
        double whole = System.Math.Floor(units);
        double fraction = units - whole;
        long below = (long)whole;
        return fraction > 0.5 || (fraction == 0.5 && (below & 1L) != 0L) ? below + 1L : below;
    }

    private static long Distance(long left, long right)
    {
        return left > right ? left - right : right - left;
    }

    // The window x[end - width + 1 .. end] and y, with bits from Bits(width). sums holds 2 * width row sums, a then b, each
    // a ring whose slot is the row modulo width. totals[0] is 0, or totals and sums hold the window that ended one row
    // earlier. Returns whether the row is computed; a constant series has no distances.
    public static bool Row(float* x, float* y, int end, int width, int bits, long* totals, uint* sums, float* value)
    {
        int first = end - width + 1;
        float lowX = x[first];
        float highX = lowX;
        float lowY = y[first];
        float highY = lowY;
        for (int row = first + 1; row <= end; row++)
        {
            float valueX = x[row];
            float valueY = y[row];
            lowX = valueX < lowX ? valueX : lowX;
            highX = valueX > highX ? valueX : highX;
            lowY = valueY < lowY ? valueY : lowY;
            highY = valueY > highY ? valueY : highY;
        }
        if (!(highX > lowX) || !(highY > lowY))
        {
            totals[0] = 0L;
            return false;
        }
        int exponentX = Unit(lowX, highX, bits);
        int exponentY = Unit(lowY, highY, bits);
        double scaleX = Scale(exponentX);
        double scaleY = Scale(exponentY);
        uint* a = sums;
        uint* b = sums + width;
        if (totals[0] == 1L && totals[1] == exponentX && totals[2] == exponentY)
            Slide(x, y, end, width, scaleX, scaleY, totals, sums);
        else
            Start(x, y, end, width, scaleX, scaleY, exponentX, exponentY, totals, sums);

        ulong productsLow = 0UL;
        ulong productsHigh = 0UL;
        ulong squaresALow = 0UL;
        ulong squaresAHigh = 0UL;
        ulong squaresBLow = 0UL;
        ulong squaresBHigh = 0UL;
        for (int place = 0; place < width; place++)
        {
            Add(&productsLow, &productsHigh, (long)a[place] * b[place]);
            Add(&squaresALow, &squaresAHigh, (long)a[place] * a[place]);
            Add(&squaresBLow, &squaresBHigh, (long)b[place] * b[place]);
        }
        double square = (double)width * width;
        double twice = 2.0 * width;
        double sa = totals[6];
        double sb = totals[7];
        double covariance = square * (2.0 * totals[3]) - twice * ToDouble(productsLow, productsHigh) + sa * sb;
        double varianceX = square * (2.0 * totals[4]) - twice * ToDouble(squaresALow, squaresAHigh) + sa * sa;
        double varianceY = square * (2.0 * totals[5]) - twice * ToDouble(squaresBLow, squaresBHigh) + sb * sb;
        covariance = covariance > 0.0 ? covariance : 0.0;
        *value = (float)System.Math.Sqrt(covariance / System.Math.Sqrt(varianceX * varianceY));
        return float.IsFinite(*value);
    }

    // The row sums and totals of the window that ends at end, from all its pairs.
    private static void Start(
        float* x, float* y, int end, int width, double scaleX, double scaleY, int exponentX, int exponentY, long* totals, uint* sums)
    {
        uint* a = sums;
        uint* b = sums + width;
        int first = end - width + 1;
        for (int place = 0; place < width; place++)
        {
            a[place] = 0U;
            b[place] = 0U;
        }
        long p = 0L;
        long tx = 0L;
        long ty = 0L;
        long sumA = 0L;
        long sumB = 0L;
        for (int row = first + 1; row <= end; row++)
        {
            long rowX = Quantise(x[row], scaleX);
            long rowY = Quantise(y[row], scaleY);
            int place = row % width;
            for (int other = first; other < row; other++)
            {
                long dx = Distance(rowX, Quantise(x[other], scaleX));
                long dy = Distance(rowY, Quantise(y[other], scaleY));
                int slot = other % width;
                a[place] += (uint)dx;
                a[slot] += (uint)dx;
                b[place] += (uint)dy;
                b[slot] += (uint)dy;
                p += dx * dy;
                tx += dx * dx;
                ty += dy * dy;
            }
        }
        for (int place = 0; place < width; place++)
        {
            sumA += a[place];
            sumB += b[place];
        }
        totals[0] = 1L;
        totals[1] = exponentX;
        totals[2] = exponentY;
        totals[3] = p;
        totals[4] = tx;
        totals[5] = ty;
        totals[6] = sumA;
        totals[7] = sumB;
    }

    // The value at end takes the slot of the value that leaves, and the other members' row sums follow.
    private static void Slide(float* x, float* y, int end, int width, double scaleX, double scaleY, long* totals, uint* sums)
    {
        uint* a = sums;
        uint* b = sums + width;
        int first = end - width + 1;
        int newest = end % width;
        long oldX = Quantise(x[first - 1], scaleX);
        long oldY = Quantise(y[first - 1], scaleY);
        long newX = Quantise(x[end], scaleX);
        long newY = Quantise(y[end], scaleY);
        long sumX = 0L;
        long sumY = 0L;
        long goneX = 0L;
        long goneY = 0L;
        long p = 0L;
        long tx = 0L;
        long ty = 0L;
        int place = first % width;
        for (int row = first; row < end; row++)
        {
            long q = Quantise(x[row], scaleX);
            long r = Quantise(y[row], scaleY);
            long dxOld = Distance(q, oldX);
            long dyOld = Distance(r, oldY);
            long dx = Distance(q, newX);
            long dy = Distance(r, newY);
            a[place] = (uint)(a[place] + dx - dxOld);
            b[place] = (uint)(b[place] + dy - dyOld);
            sumX += dx;
            sumY += dy;
            goneX += dxOld;
            goneY += dyOld;
            p += dx * dy - dxOld * dyOld;
            tx += dx * dx - dxOld * dxOld;
            ty += dy * dy - dyOld * dyOld;
            place = place + 1 == width ? 0 : place + 1;
        }
        a[newest] = (uint)sumX;
        b[newest] = (uint)sumY;
        totals[3] += p;
        totals[4] += tx;
        totals[5] += ty;
        totals[6] += 2L * (sumX - goneX);
        totals[7] += 2L * (sumY - goneY);
    }
}
