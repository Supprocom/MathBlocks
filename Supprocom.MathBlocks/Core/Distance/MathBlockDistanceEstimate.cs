namespace Supprocom.MathBlocks;

// The distance correlation of one window, shared by CoreCLR and the device (window.statistics.distance-correlation). A row
// depends on its window alone. Each series is centred on a value of its own sample and multiplied by a power of two that
// puts its range into [1, 2), so that no series overflows and a series times a power of two has the same bits.
//
// Up to a width of ExactWidth the moments are the sums over all pairs of rows. Above it each series is cut at Cuts points,
// and every cell between two cuts stands for the mean of its rows. The moments of that coarser series need only, for each
// cut, the number of rows below it and their sum, and for each pair of cuts (one of x, one of y) the number of rows below
// both. A row gives one bit for each cut, the sign of value - cut; the bits are gathered in words and counted.
//
// Every operation on floats has one order here, and no multiplication is fused with an addition, so that the processor's
// vector form (MathBlockWindowDistanceCorrelationKernel) and the device give the same bits.
internal static unsafe class MathBlockDistanceEstimate
{
    [System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
    private struct SeriesExtremes
    {
        public float Low;
        public float High;
    }

    [System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
    private struct SeriesFrame
    {
        public float CentredMiddle;
        public float Half;
        public float FirstScale;
        public float SecondScale;
    }

    // Up to this width all pairs of rows cost no more than the estimate.
    public const int ExactWidth = 24;

    // The cuts at quantiles of the sample: its quarters, sorted places 4, 8 and 12.
    public const int Inner = 3;

    // The cuts towards the ends of the range, each half of the way from the middle towards the end of the longer side.
    public const int Outer = 4;

    // The cut points of a series. SortCuts is a network for 7 of them, and the processor's vector form holds them in one
    // Vector256, so at most 8.
    public const int Cuts = Inner + Outer;

    // The rows of a series that give its middle and quantiles; the sorting network takes this many values.
    public const int Sample = 16;

    private const ulong Offsets = 0xA47D093F6C18E2B5UL;

    // The correlation of x[0 .. width - 1] and y; NaN for a constant series. The values are finite: the caller makes a
    // window with another one invalid.
    public static float Value(float* x, float* y, int width)
    {
        if (width <= ExactWidth)
        {
            MathBlockTrace.RecordLimit(225, width, ExactWidth);
            return Exact(x, y, width);
        }

        return Estimate(x, y, width);
    }

    // The row of sample i. The rows are uneven: at equal distances all of them would meet the same phase of a season as long
    // as a sixteenth of the window.
    public static int SampleRow(int sample, int width)
    {
        int offset = (int)((Offsets >> (4 * sample)) & 15UL);
        return (int)(((long)((Sample * sample) + offset) * width) >> 8);
    }

    // The smallest and the largest value.
    public static void Extremes(float* values, int width, float* extremes)
    {
        SeriesExtremes result = FindExtremes(values, width);
        extremes[0] = result.Low;
        extremes[1] = result.High;
    }

    private static SeriesExtremes FindExtremes(float* values, int width)
    {
        float low = values[0];
        float high = low;
        for (int row = 1; row < width; row++)
        {
            float value = values[row];
            low = value < low ? value : low;
            high = value > high ? value : high;
        }

        SeriesExtremes result;
        result.Low = low;
        result.High = high;
        return result;
    }

    // The centre and the scale of a series that is not constant: frame holds middle * half, half and two powers of two, whose
    // product puts the range into [1, 2). half is 1, and 1/2 where the range passes the largest float. Two factors, because
    // the power for a subnormal range passes the largest float too.
    public static void Scale(float smallest, float largest, float middle, float* frame)
    {
        SeriesFrame result = BuildFrame(smallest, largest, middle);
        frame[0] = result.CentredMiddle;
        frame[1] = result.Half;
        frame[2] = result.FirstScale;
        frame[3] = result.SecondScale;
    }

    private static SeriesFrame BuildFrame(float smallest, float largest, float middle)
    {
        float half = 1.0f;
        float range = largest - smallest;
        if (!float.IsFinite(range))
        {
            half = 0.5f;
            range = (largest * half) - (smallest * half);
        }

        // The exponent of the range; a subnormal one is read after a multiplication by 2^64.
        float normal = range;
        int biasShift = 0;
        if (range < 1.17549435e-38f)
        {
            MathBlockTrace.RecordBranch(226);
            normal = range * 18446744073709551616.0f;
            biasShift = 64;
        }

        int exponent = ((System.BitConverter.SingleToInt32Bits(normal) >> 23) & 255) - 127 - biasShift;
        int first = -exponent / 2;
        int second = -exponent - first;
        SeriesFrame result;
        result.CentredMiddle = middle * half;
        result.Half = half;
        result.FirstScale = System.BitConverter.Int32BitsToSingle((127 + first) << 23);
        result.SecondScale = System.BitConverter.Int32BitsToSingle((127 + second) << 23);
        return result;
    }

    // A value centred and scaled. The added 0 makes a negative zero positive.
    public static float Centred(float value, float* frame)
    {
        return ((((value * frame[1]) - frame[0]) * frame[2]) * frame[3]) + 0.0f;
    }

    private static float Centred(float value, SeriesFrame frame)
    {
        return ((((value * frame.Half) - frame.CentredMiddle) * frame.FirstScale) * frame.SecondScale) + 0.0f;
    }

    // The Cuts cut points of one series before they are sorted: Inner quantiles of the sorted sample, then Outer points, each
    // half of the way to the farther end that is left.
    public static void Places(float* sorted, float* extremes, float* frame, float* cut)
    {
        SeriesExtremes ext;
        ext.Low = extremes[0];
        ext.High = extremes[1];
        SeriesFrame frm;
        frm.CentredMiddle = frame[0];
        frm.Half = frame[1];
        frm.FirstScale = frame[2];
        frm.SecondScale = frame[3];
        Places(sorted, ext, frm, cut);
    }

    private static void Places(float* sorted, SeriesExtremes extremes, SeriesFrame frame, float* cut)
    {
        for (int index = 0; index < Inner; index++)
            cut[index] = Centred(sorted[Sample * (index + 1) / (Inner + 1)], frame);
        // The middle is 0 here.
        float high = Centred(extremes.High, frame);
        float low = 0.0f - Centred(extremes.Low, frame);
        for (int index = Inner; index < Cuts; index++)
        {
            bool up = high >= low;
            float halfHigh = high * 0.5f;
            float halfLow = low * 0.5f;
            cut[index] = up ? halfHigh : 0.0f - halfLow;
            high = up ? halfHigh : high;
            low = up ? low : halfLow;
        }
    }

    private static float Abs(float value) =>
        System.BitConverter.Int32BitsToSingle(System.BitConverter.SingleToInt32Bits(value) & int.MaxValue);

    private static void Order(float* values, int first, int second)
    {
        float a = values[first];
        float b = values[second];
        values[first] = a < b ? a : b;
        values[second] = a < b ? b : a;
    }

    // The 7 cuts of a series in ascending order, by a network of 16 comparisons.
    public static void SortCuts(float* v)
    {
        Order(v, 0, 6); Order(v, 2, 3); Order(v, 4, 5); Order(v, 0, 2); Order(v, 1, 4); Order(v, 3, 6);
        Order(v, 0, 1); Order(v, 2, 5); Order(v, 3, 4); Order(v, 1, 2); Order(v, 4, 6); Order(v, 2, 3);
        Order(v, 4, 5); Order(v, 1, 2); Order(v, 3, 4); Order(v, 5, 6);
    }

    // The Sample values in ascending order, by Green's network of 60 comparisons.
    public static void Sort(float* v)
    {
        Order(v, 0, 13); Order(v, 1, 12); Order(v, 2, 15); Order(v, 3, 14); Order(v, 4, 8); Order(v, 5, 6);
        Order(v, 7, 11); Order(v, 9, 10); Order(v, 0, 5); Order(v, 1, 7); Order(v, 2, 9); Order(v, 3, 4);
        Order(v, 6, 13); Order(v, 8, 14); Order(v, 10, 15); Order(v, 11, 12); Order(v, 0, 1); Order(v, 2, 3);
        Order(v, 4, 5); Order(v, 6, 8); Order(v, 7, 9); Order(v, 10, 11); Order(v, 12, 13); Order(v, 14, 15);
        Order(v, 0, 2); Order(v, 1, 3); Order(v, 4, 10); Order(v, 5, 11); Order(v, 6, 7); Order(v, 8, 9);
        Order(v, 12, 14); Order(v, 13, 15); Order(v, 1, 2); Order(v, 3, 12); Order(v, 4, 6); Order(v, 5, 7);
        Order(v, 8, 10); Order(v, 9, 11); Order(v, 13, 14); Order(v, 1, 4); Order(v, 2, 6); Order(v, 5, 8);
        Order(v, 7, 10); Order(v, 9, 13); Order(v, 11, 14); Order(v, 2, 4); Order(v, 3, 6); Order(v, 9, 12);
        Order(v, 11, 13); Order(v, 3, 5); Order(v, 6, 8); Order(v, 7, 9); Order(v, 10, 12); Order(v, 3, 4);
        Order(v, 5, 6); Order(v, 7, 8); Order(v, 9, 10); Order(v, 11, 12); Order(v, 6, 7); Order(v, 8, 9);
    }

    // The extremes and the frame of one series, with its sorted sample; false for a constant series.
    private static bool Frame(float* values, int width, float* sorted, SeriesExtremes* extremes, SeriesFrame* frame)
    {
        *extremes = FindExtremes(values, width);
        if (!(extremes->High > extremes->Low))
            return false;
        for (int sample = 0; sample < Sample; sample++)
            sorted[sample] = values[SampleRow(sample, width)];
        Sort(sorted);
        *frame = BuildFrame(extremes->Low, extremes->High, sorted[Sample / 2]);
        return true;
    }

    // Up to ExactWidth: the doubly centred distances of all pairs of rows. Each row's sum starts with its diagonal and
    // adds twice the pairs with the rows before it.
    private static float Exact(float* x, float* y, int width)
    {
        float* sorted = stackalloc float[Sample];
        SeriesExtremes extremes;
        SeriesFrame frame;
        float* u = stackalloc float[ExactWidth];
        float* v = stackalloc float[ExactWidth];
        if (!Frame(x, width, sorted, &extremes, &frame))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        for (int row = 0; row < width; row++)
            u[row] = Centred(x[row], frame);
        if (!Frame(y, width, sorted, &extremes, &frame))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        for (int row = 0; row < width; row++)
            v[row] = Centred(y[row], frame);
        float* a = stackalloc float[ExactWidth];
        float* b = stackalloc float[ExactWidth];
        float totalA = 0.0f;
        float totalB = 0.0f;
        for (int row = 0; row < width; row++)
        {
            float sumA = 0.0f;
            float sumB = 0.0f;
            for (int other = 0; other < width; other++)
            {
                sumA += Abs(u[row] - u[other]);
                sumB += Abs(v[row] - v[other]);
            }

            a[row] = sumA / width;
            b[row] = sumB / width;
            totalA += sumA;
            totalB += sumB;
        }

        float meanA = totalA / ((float)width * width);
        float meanB = totalB / ((float)width * width);
        float covariance = 0.0f;
        float varianceX = 0.0f;
        float varianceY = 0.0f;
        for (int row = 0; row < width; row++)
        {
            float p = meanA - (2.0f * a[row]);
            float q = meanB - (2.0f * b[row]);
            float ab = p * q;
            float aa = p * p;
            float bb = q * q;
            for (int other = 0; other < row; other++)
            {
                p = Abs(u[row] - u[other]) - a[row] - a[other] + meanA;
                q = Abs(v[row] - v[other]) - b[row] - b[other] + meanB;
                ab += 2.0f * p * q;
                aa += 2.0f * p * p;
                bb += 2.0f * q * q;
            }

            covariance += ab;
            varianceX += aa;
            varianceY += bb;
        }

        return Ratio(covariance, varianceX, varianceY);
    }

    // Above ExactWidth: the rows in order, each giving a bit and a part of a sum for every cut.
    private static float Estimate(float* x, float* y, int width)
    {
        float* sorted = stackalloc float[Sample];
        SeriesExtremes extremes;
        SeriesFrame frameX;
        SeriesFrame frameY;
        float* cutX = stackalloc float[Cuts];
        float* cutY = stackalloc float[Cuts];
        if (!Frame(x, width, sorted, &extremes, &frameX))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        Places(sorted, extremes, frameX, cutX);
        SortCuts(cutX);
        if (!Frame(y, width, sorted, &extremes, &frameY))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        Places(sorted, extremes, frameY, cutY);
        SortCuts(cutY);
        // Of each cut: the sum of value - cut over the rows below it, the bits of the latest rows and the rows below it.
        float* belowX = stackalloc float[Cuts];
        float* belowY = stackalloc float[Cuts];
        uint* wordX = stackalloc uint[Cuts];
        uint* wordY = stackalloc uint[Cuts];
        int* countX = stackalloc int[Cuts];
        int* countY = stackalloc int[Cuts];
        int* joint = stackalloc int[Cuts * Cuts];
        for (int cut = 0; cut < Cuts; cut++)
        {
            belowX[cut] = 0.0f;
            belowY[cut] = 0.0f;
            wordX[cut] = 0U;
            wordY[cut] = 0U;
            countX[cut] = 0;
            countY[cut] = 0;
        }

        for (int pair = 0; pair < Cuts * Cuts; pair++)
            joint[pair] = 0;
        float totalX = 0.0f;
        float totalY = 0.0f;
        uint pending = 1U;
        int lastRow = width - 1;
        for (int row = 0; row < width; row++)
        {
            float u = Centred(x[row], frameX);
            float v = Centred(y[row], frameY);
            totalX += u;
            totalY += v;
            for (int cut = 0; cut < Cuts; cut++)
            {
                float d = u - cutX[cut];
                float e = v - cutY[cut];
                wordX[cut] = (wordX[cut] >> 1) | ((uint)System.BitConverter.SingleToInt32Bits(d) & 0x80000000U);
                wordY[cut] = (wordY[cut] >> 1) | ((uint)System.BitConverter.SingleToInt32Bits(e) & 0x80000000U);
                belowX[cut] += d < 0.0f ? d : 0.0f;
                belowY[cut] += e < 0.0f ? e : 0.0f;
            }

            pending <<= 1;
            if (pending == 0U || row == lastRow)
            {
                Count(wordX, wordY, countX, countY, joint);
                pending = 1U;
                for (int cut = 0; cut < Cuts; cut++)
                {
                    wordX[cut] = 0U;
                    wordY[cut] = 0U;
                }
            }
        }

        return Finish(cutX, belowX, countX, totalX, cutY, belowY, countY, totalY, joint, width);
    }

    // Adds the rows of one word to the counts below each cut and below each pair of cuts.
    private static void Count(uint* wordX, uint* wordY, int* countX, int* countY, int* joint)
    {
        for (int first = 0; first < Cuts; first++)
        {
            countX[first] += MathBlockBitCount.Of(wordX[first]);
            countY[first] += MathBlockBitCount.Of(wordY[first]);
            for (int second = 0; second < Cuts; second++)
                joint[(first * Cuts) + second] += MathBlockBitCount.Of(wordX[first] & wordY[second]);
        }
    }

    // The share of the rows below each cut, and after each cut the step from the mean of the filled cell before it to the
    // mean of the next filled one: 0 where no row is below it. below holds the sums of value - cut, so below + count * cut is
    // the sum of the values below the cut; the last cell ends at the total.
    private static void Cells(float* cut, float* below, int* count, float total, int width, float* share, float* gap)
    {
        float inverse = 1.0f / width;
        float last = 0.0f;
        float sum = 0.0f;
        int counted = 0;
        for (int cell = 0; cell <= Cuts; cell++)
        {
            int upto = cell < Cuts ? count[cell] : width;
            float through = cell < Cuts ? below[cell] + ((float)upto * cut[cell]) : total;
            int members = upto - counted;
            float mean = members > 0 ? (through - sum) / members : last;
            if (cell > 0)
                gap[cell - 1] = counted > 0 ? mean - last : 0.0f;
            if (cell < Cuts)
                share[cell] = (float)upto * inverse;
            last = mean;
            sum = through;
            counted = upto;
        }
    }

    // The variance of a series of cells: over all pairs of gaps, (F(low) - F(low) F(high))^2 times both gaps.
    private static float Variance(float* share, float* gap)
    {
        float sum = 0.0f;
        for (int low = 0; low < Cuts; low++)
        {
            float rest = 0.0f;
            for (int high = low + 1; high < Cuts; high++)
            {
                float apart = share[low] - (share[low] * share[high]);
                rest += apart * apart * gap[high];
            }

            float same = share[low] - (share[low] * share[low]);
            sum += gap[low] * ((2.0f * rest) + (same * same * gap[low]));
        }

        return sum;
    }

    // The value of the row from the sums and counts of its cuts.
    public static float Finish(
        float* cutX, float* belowX, int* countX, float totalX,
        float* cutY, float* belowY, int* countY, float totalY,
        int* joint, int width)
    {
        float* shareX = stackalloc float[Cuts];
        float* shareY = stackalloc float[Cuts];
        float* gapX = stackalloc float[Cuts];
        float* gapY = stackalloc float[Cuts];
        Cells(cutX, belowX, countX, totalX, width, shareX, gapX);
        Cells(cutY, belowY, countY, totalY, width, shareY, gapY);
        float inverse = 1.0f / width;
        float covariance = 0.0f;
        for (int first = 0; first < Cuts; first++)
        {
            float sum = 0.0f;
            for (int second = 0; second < Cuts; second++)
            {
                float apart = ((float)joint[(first * Cuts) + second] * inverse) - (shareX[first] * shareY[second]);
                sum += apart * apart * gapY[second];
            }

            covariance += sum * gapX[first];
        }

        return Ratio(covariance, Variance(shareX, gapX), Variance(shareY, gapY));
    }

    // The root of the covariance over the root of the product of the variances, at most 1; NaN where that product is 0. A
    // covariance that rounding puts below 0 counts as 0.
    public static float Ratio(float covariance, float varianceX, float varianceY)
    {
        covariance = covariance > 0.0f ? covariance : 0.0f;
        float product = varianceX * varianceY;
        if (!(product > 0.0f))
            return System.BitConverter.Int32BitsToSingle(0x7FC00000);
        float root = MathBlockWindowRoot.Of(product);
        if (covariance > root)
        {
            MathBlockTrace.RecordBranch(227);
            return 1.0f;
        }

        return MathBlockWindowRoot.Of(covariance / root);
    }
}
