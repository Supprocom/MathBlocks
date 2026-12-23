namespace Supprocom.MathBlocks;

// The distance correlation of trailing windows, the one route of CoreCLR and the device (window.statistics.distance-correlation
// and its masked forms). Each series is rounded to whole multiples of 2^E, with E from the window's own range (max - min),
// in steps of 4, so that the range takes at most bits bits; distances are differences, so the level of the values does not
// matter. With a[i] the sum of member i's distances in x and b[i] in y, P the sum over pairs of dx dy and Tx, Ty the sums
// over pairs of the squared distances, the doubly centred moment times width^4 is
// width^2 * 2 P - 2 width * sum a[i] b[i] + (sum a)(sum b), and the variances are the same with a series against itself.
// One row entering and one leaving updates all of it in one pass over the window. Every number kept is a whole number and
// the three sums of products are added as 128-bit numbers, so a row's bits depend on its window only.
internal static unsafe class MathBlockDistanceWindow
{
    // The first longs of the memory: 1 when the state holds a window, the two exponents, then P, Tx, Ty, sum a, sum b.
    public const int Totals = 8;

    // Longs of memory for windows of width values: the totals, then q of x and of y and the row sums a and b, each a ring
    // whose slot is the value's position modulo width.
    public static long MemoryLength(long width) => Totals + 4 * width;

    // The most bits of a range for which every whole number fits a signed 64-bit one: the largest b with
    // width (width - 1) 2^(2b) below 2^63, which bounds P, Tx, Ty and every a[i] b[i].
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

    // Forgets the window the memory holds.
    public static void Start(long* memory)
    {
        memory[0] = 0L;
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
        int floor = Exponent(largest) - 60;
        exponent = exponent > floor ? exponent : floor;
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

    // The window x[end - width + 1 .. end] and y, with bits from Bits(width). The memory holds the window that ended one
    // row earlier, or was started. Returns whether the row is computed; a constant series has no distances.
    public static bool Row(float* x, float* y, int end, int width, int bits, long* memory, float* value)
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
            memory[0] = 0L;
            return false;
        }
        int exponentX = Unit(lowX, highX, bits);
        int exponentY = Unit(lowY, highY, bits);
        double scaleX = Scale(exponentX);
        double scaleY = Scale(exponentY);
        long* qx = memory + Totals;
        long* qy = qx + width;
        long* a = qy + width;
        long* b = a + width;
        int newest = end % width;
        if (memory[0] == 1L && memory[1] == exponentX && memory[2] == exponentY)
            Slide(x, y, end, width, scaleX, scaleY, memory);
        else
        {
            for (int row = first; row <= end; row++)
            {
                int place = row % width;
                qx[place] = (long)System.Math.Round(x[row] * scaleX);
                qy[place] = (long)System.Math.Round(y[row] * scaleY);
                a[place] = 0L;
                b[place] = 0L;
            }
            long p = 0L;
            long tx = 0L;
            long ty = 0L;
            long sumA = 0L;
            long sumB = 0L;
            for (int i = 1; i < width; i++)
            {
                for (int j = 0; j < i; j++)
                {
                    long dx = qx[i] > qx[j] ? qx[i] - qx[j] : qx[j] - qx[i];
                    long dy = qy[i] > qy[j] ? qy[i] - qy[j] : qy[j] - qy[i];
                    a[i] += dx;
                    a[j] += dx;
                    b[i] += dy;
                    b[j] += dy;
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
            memory[0] = 1L;
            memory[1] = exponentX;
            memory[2] = exponentY;
            memory[3] = p;
            memory[4] = tx;
            memory[5] = ty;
            memory[6] = sumA;
            memory[7] = sumB;
        }

        ulong productsLow = 0UL;
        ulong productsHigh = 0UL;
        ulong squaresALow = 0UL;
        ulong squaresAHigh = 0UL;
        ulong squaresBLow = 0UL;
        ulong squaresBHigh = 0UL;
        for (int place = 0; place < width; place++)
        {
            Add(&productsLow, &productsHigh, a[place] * b[place]);
            Add(&squaresALow, &squaresAHigh, a[place] * a[place]);
            Add(&squaresBLow, &squaresBHigh, b[place] * b[place]);
        }
        double square = (double)width * width;
        double twice = 2.0 * width;
        double sa = memory[6];
        double sb = memory[7];
        double covariance = square * (2.0 * memory[3]) - twice * ToDouble(productsLow, productsHigh) + sa * sb;
        double varianceX = square * (2.0 * memory[4]) - twice * ToDouble(squaresALow, squaresAHigh) + sa * sa;
        double varianceY = square * (2.0 * memory[5]) - twice * ToDouble(squaresBLow, squaresBHigh) + sb * sb;
        covariance = covariance > 0.0 ? covariance : 0.0;
        *value = (float)System.Math.Sqrt(covariance / System.Math.Sqrt(varianceX * varianceY));
        return float.IsFinite(*value);
    }

    // The value at end takes the slot of the value that leaves, and the other members' row sums follow.
    private static void Slide(float* x, float* y, int end, int width, double scaleX, double scaleY, long* memory)
    {
        long* qx = memory + Totals;
        long* qy = qx + width;
        long* a = qy + width;
        long* b = a + width;
        int newest = end % width;
        long oldX = qx[newest];
        long oldY = qy[newest];
        long newX = (long)System.Math.Round(x[end] * scaleX);
        long newY = (long)System.Math.Round(y[end] * scaleY);
        long sumX = 0L;
        long sumY = 0L;
        long goneX = 0L;
        long goneY = 0L;
        long p = 0L;
        long tx = 0L;
        long ty = 0L;
        for (int place = 0; place < width; place++)
        {
            if (place == newest)
                continue;
            long q = qx[place];
            long r = qy[place];
            long dxOld = q > oldX ? q - oldX : oldX - q;
            long dyOld = r > oldY ? r - oldY : oldY - r;
            long dx = q > newX ? q - newX : newX - q;
            long dy = r > newY ? r - newY : newY - r;
            a[place] += dx - dxOld;
            b[place] += dy - dyOld;
            sumX += dx;
            sumY += dy;
            goneX += dxOld;
            goneY += dyOld;
            p += dx * dy - dxOld * dyOld;
            tx += dx * dx - dxOld * dxOld;
            ty += dy * dy - dyOld * dyOld;
        }
        qx[newest] = newX;
        qy[newest] = newY;
        a[newest] = sumX;
        b[newest] = sumY;
        memory[3] += p;
        memory[4] += tx;
        memory[5] += ty;
        memory[6] += 2L * (sumX - goneX);
        memory[7] += 2L * (sumY - goneY);
    }
}
