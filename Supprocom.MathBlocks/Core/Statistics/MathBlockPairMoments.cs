namespace Supprocom.MathBlocks;

// The two-series statistics (sums, mean, covariance, slope, intercept and correlation), one source for CoreCLR and the
// device. Plain static methods over pointers; the scaling that one-series statistics use as well comes from
// MathBlockPairScale.
//
// Each statistic is defined by its Scaled function. All usual data takes two passes with the same bits: the first finds
// each series' largest magnitude and compensated sum, and from them the means; the second multiplies each series'
// deviations by its own power of two and sums their products and squares. Scaling by a power of two changes no bit as long
// as nothing overflows and no product or quotient becomes subnormal, so the result comes from these sums with the powers
// taken out at the end. Where a condition below does not hold, the Scaled function runs. It stays because the powers alone
// cannot give every result: x = 1e20, -1e20, 1e-30, -1e-30 and y = 0, 0, 1, -1 have the covariance 5e-31, which the powers
// alone give as 0.
internal static unsafe class MathBlockPairMoments
{
    // UGG override: UGG7001
    // Why: the upper limit of regression slope x (enters squared only): at exponent e spacing is 2^(e - 23), so |slope| < 2^(151 - e) and
    // slope * 2^(e - 46) stays below 2^105 for e >= 47; below 47 the scale is 1 and fewer than 2^31 squared deviations below 2^48 fit.
    public const int SlopeHighExponent = 47;

    // UGG override: UGG7001
    // Why: thresholds for scaling means (fewer than 2^31 terms below 2^96 fit below 2^127), pair products (fewer than 2^31 products below 2^95
    // fit below 2^126; products from 2^-14 up keep their ordinary bits), and exact single power-of-two scaling steps within [-126, 126].
    private const int MeanHighExponent = 96, MeanLowExponent = -100, PairHighExponent = 93, PairLowExponent = -14, MaximumSinglePower = 126,
        ColumnPower = 100;

    // UGG override: UGG7001
    // Why: from 2^-125 up a rounded number was rounded as a normal one (2^-126 itself may be a smaller number rounded up), the largest
    // exponent of IEEE single, and the exponent below which a magnitude rounds to zero.
    private const int SafeExponent = -125, LargestExponent = 127, RoundsToZeroExponent = -152;

    // UGG override: UGG7001
    // Why: 2^-54 and 2^-126, the smallest normal number. Products of magnitudes of at least 2^-54 are at least 2^-108, and those of
    // the scaled definition are at least 2^-18 times as large: its pair shift leaves the largest exponent sum at -14 or above,
    // which is at most 4 above -xPower - yPower.
    private const float SmallestFactor = 5.5511151e-17f, SmallestNormal = 1.17549435e-38f;

    // The largest magnitude and the compensated sum of one series: the first pass. A NaN is passed over by the largest
    // magnitude and makes the sum NaN.
    public static void LargestAndSum([CudaReadOnly] float* values, int count, float* largest, float* sum)
    {
        float most = 0.0f;
        float total = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = values[index];
            float magnitude = System.MathF.Abs(value);
            most = magnitude > most ? magnitude : most;
            float next = total + value;
            correction += System.MathF.Abs(total) >= magnitude ? total - next + value : value - next + total;
            total = next;
        }

        *largest = most;
        *sum = total + correction;
    }

    // The compensated mean, scaled down only when values reach 2^96 so ordinary data keeps its bits and huge data does not
    // overflow. largest and sum are those of LargestAndSum.
    public static float Mean([CudaReadOnly] float* values, int count, float largest, float sum)
    {
        int exponent = (System.BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
        if (exponent > LargestExponent || exponent < MeanHighExponent)
            return sum / count;
        float scale = System.BitConverter.Int32BitsToSingle((127 + MeanHighExponent - 1 - exponent) << 23);
        return MathBlockPairScale.ScaledSum(values, count, scale) / count / scale;
    }

    public static float Mean([CudaReadOnly] float* values, int count)
    {
        float largest;
        float sum;
        LargestAndSum(values, count, &largest, &sum);
        return Mean(values, count, largest, sum);
    }

    // The mean of column in a row-major matrix, in the plain accumulation order for ordinary values, scaled up for a column
    // of tiny values only.
    public static float MeanColumn([CudaReadOnly] float* values, int rows, int columns, int column)
    {
        float largest = 0.0f;
        for (int row = 0; row < rows; row++)
        {
            float magnitude = System.MathF.Abs(values[row * columns + column]);
            largest = magnitude > largest ? magnitude : largest;
        }

        if ((System.BitConverter.SingleToInt32Bits(largest) >> 23) - 127 >= MeanLowExponent)
        {
            float sum = 0.0f;
            for (int row = 0; row < rows; row++)
                sum += values[row * columns + column] / rows;
            return sum;
        }

        float scale = System.BitConverter.Int32BitsToSingle((127 + ColumnPower) << 23);
        float scaled = 0.0f;
        for (int row = 0; row < rows; row++)
            scaled += values[row * columns + column] * scale;
        return scaled / rows / scale;
    }

    // The population covariance of count pairs.
    public static float Covariance([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count)
    {
        float xLargest;
        float yLargest;
        float xSum;
        float ySum;
        LargestAndSum(x, count, &xLargest, &xSum);
        LargestAndSum(y, count, &yLargest, &ySum);
        float xMean = Mean(x, count, xLargest, xSum);
        float yMean = Mean(y, count, yLargest, ySum);
        int xPower = FramePower(xLargest);
        int yPower = FramePower(yLargest);
        float c;
        float vx;
        float vy;
        if (SecondPass(x, y, count, xMean, yMean, xPower, yPower, &c, &vx, &vy) && MeanHolds(xSum, xMean) && MeanHolds(ySum, yMean)
            && ResultHolds(c, -xPower - yPower))
            return MathBlockPairScale.ScaleByPowerOfTwo(c, -xPower - yPower);
        return ScaledCovarianceAbout(x, y, count, 1, xMean, yMean);
    }

    // The slope of the regression of y on x over count pairs.
    public static float Slope([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count)
    {
        float xLargest;
        float yLargest;
        float xSum;
        float ySum;
        LargestAndSum(x, count, &xLargest, &xSum);
        LargestAndSum(y, count, &yLargest, &ySum);
        float xMean = Mean(x, count, xLargest, xSum);
        float yMean = Mean(y, count, yLargest, ySum);
        int xPower = FramePower(xLargest);
        int yPower = FramePower(yLargest);
        float c;
        float vx;
        float vy;
        if (SecondPass(x, y, count, xMean, yMean, xPower, yPower, &c, &vx, &vy) && MeanHolds(xSum, xMean) && MeanHolds(ySum, yMean))
        {
            float quotient = c / vx;
            if (QuotientHolds(quotient, c, vx, xLargest, xPower, yPower) && ResultHolds(quotient, xPower - yPower))
                return MathBlockPairScale.ScaleByPowerOfTwo(quotient, xPower - yPower);
        }

        return ScaledSlope(x, y, count, xLargest, xSum, yMean);
    }

    // The intercept of the regression of y on x over count pairs.
    public static float Intercept([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count)
    {
        float xLargest;
        float yLargest;
        float xSum;
        float ySum;
        LargestAndSum(x, count, &xLargest, &xSum);
        LargestAndSum(y, count, &yLargest, &ySum);
        float xMean = Mean(x, count, xLargest, xSum);
        float yMean = Mean(y, count, yLargest, ySum);
        int xPower = FramePower(xLargest);
        int yPower = FramePower(yLargest);
        float c;
        float vx;
        float vy;
        if (SecondPass(x, y, count, xMean, yMean, xPower, yPower, &c, &vx, &vy) && MeanHolds(xSum, xMean) && MeanHolds(ySum, yMean))
        {
            float quotient = c / vx;
            float mean = MathBlockPairScale.ScaleByPowerOfTwo(xMean, xPower);
            float product = quotient * mean;
            if (QuotientHolds(quotient, c, vx, xLargest, xPower, yPower)
                && ProductHolds(product, quotient, mean, xMean, c, xLargest, xPower, yPower))
                return yMean - MathBlockPairScale.ScaleByPowerOfTwo(product, -yPower);
        }

        return ScaledIntercept(x, y, count, xLargest, xSum, yMean);
    }

    // The Pearson correlation of count pairs. Each side has its own scale, and the ratio does not depend on either.
    public static float Correlation([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count)
    {
        float xLargest;
        float yLargest;
        float xSum;
        float ySum;
        LargestAndSum(x, count, &xLargest, &xSum);
        LargestAndSum(y, count, &yLargest, &ySum);
        float xMean = Mean(x, count, xLargest, xSum);
        float yMean = Mean(y, count, yLargest, ySum);
        int xPower = FramePower(xLargest);
        int yPower = FramePower(yLargest);
        float c;
        float vx;
        float vy;
        if (SecondPass(x, y, count, xMean, yMean, xPower, yPower, &c, &vx, &vy) && MeanHolds(xSum, xMean) && MeanHolds(ySum, yMean))
        {
            float correlation = c / (MathBlockPairScale.Sqrt(vx) * MathBlockPairScale.Sqrt(vy));
            if (CorrelationHolds(correlation, c, vx, vy, xLargest, yLargest, xPower, yPower))
                return correlation;
        }

        return ScaledCorrelation(x, y, count, xLargest, yLargest, xSum, ySum);
    }

    // The power of two that puts a largest magnitude into [1, 2), kept such that the scale is a normal number.
    public static int FramePower(float largest)
    {
        int power = 127 - (System.BitConverter.SingleToInt32Bits(largest) >> 23);
        return power > MaximumSinglePower ? MaximumSinglePower : power < -MaximumSinglePower ? -MaximumSinglePower : power;
    }

    // The second pass: the sums of dx * dy, dx * dx and dy * dy over count, with dx = (x - xMean) * 2^xPower and dy
    // likewise. Returns whether they hold: no nonzero value or deviation is below 2^-54 after its scale (tested against the
    // value before it, as one that the scale turns into 0 would go unseen), the three sums are finite, and the covariance is
    // 0 or a normal number.
    public static bool SecondPass(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        float xMean,
        float yMean,
        int xPower,
        int yPower,
        float* covariance,
        float* xVariance,
        float* yVariance)
    {
        float xScale = System.BitConverter.Int32BitsToSingle((127 + xPower) << 23);
        float yScale = System.BitConverter.Int32BitsToSingle((127 + yPower) << 23);
        float products = 0.0f;
        float xSquares = 0.0f;
        float ySquares = 0.0f;
        bool lost = false;
        for (int index = 0; index < count; index++)
        {
            float xDeviation = x[index] - xMean;
            float yDeviation = y[index] - yMean;
            float dx = xDeviation * xScale;
            float dy = yDeviation * yScale;
            products += dx * dy;
            xSquares += dx * dx;
            ySquares += dy * dy;
            lost = lost || Lost(x[index], xScale) || Lost(y[index], yScale) || Lost(xDeviation, xScale) || Lost(yDeviation, yScale);
        }

        *covariance = products / count;
        *xVariance = xSquares / count;
        *yVariance = ySquares / count;
        return !lost && float.IsFinite(products) && float.IsFinite(xSquares) && float.IsFinite(ySquares) && Normal(*covariance, 0);
    }

    // A mean is that of the scaled definition when the sum is 0 or the mean is above 2^-126: a mean that underflows to 0
    // is not a mean of 0, and one of 2^-126 may be a subnormal mean rounded up.
    public static bool MeanHolds(float sum, float mean) => sum == 0.0f || System.MathF.Abs(mean) > SmallestNormal;

    // A result with its powers taken out is 0, or at least 2^-125, or below 2^-152, which is 0 on both ways.
    public static bool ResultHolds(float value, int power)
    {
        if (value == 0.0f)
            return true;
        if (!Normal(value, 0))
            return false;
        int exponent = MathBlockPairScale.ILogB(value) + power;
        return exponent >= SafeExponent || exponent < RoundsToZeroExponent;
    }

    // The quotient c / vx holds when vx, the quotient, and the covariance, variance and quotient that the scaled definition
    // computes are 0 or normal numbers. Its quotient is the slope times 2^(shift - 2 * e), with 2^e the scale of x and shift the pair shift.
    public static bool QuotientHolds(float quotient, float covariance, float xVariance, float xLargest, int xPower, int yPower)
    {
        int scaleExponent = MathBlockPairScale.ILogB(MathBlockPairScale.Of(xLargest, SlopeHighExponent));
        if (!Normal(xVariance, 0) || !Normal(xVariance, 2 * (scaleExponent - xPower)) || !Normal(quotient, 0))
            return false;
        return ShiftedHolds(covariance, -xPower - yPower, covariance, xPower, yPower)
            && ShiftedHolds(quotient, xPower - yPower - 2 * scaleExponent, covariance, xPower, yPower);
    }

    // The slope times the mean of x holds when the mean with its power, and the product here and in the scaled definition, are
    // 0 or normal numbers, and the product is 0 only where a factor is.
    public static bool ProductHolds(
        float product,
        float quotient,
        float mean,
        float xMean,
        float covariance,
        float xLargest,
        int xPower,
        int yPower)
    {
        if ((mean == 0.0f && xMean != 0.0f) || !Normal(mean, 0) || !Normal(product, 0) || (product == 0.0f && quotient != 0.0f && mean != 0.0f))
            return false;
        int scaleExponent = MathBlockPairScale.ILogB(MathBlockPairScale.Of(xLargest, SlopeHighExponent));
        return ShiftedHolds(product, -yPower - scaleExponent, covariance, xPower, yPower) && ResultHolds(product, -yPower);
    }

    // The correlation holds when the variances and the correlation are 0 or normal numbers, and so are the covariance and
    // variances of the scaled definition.
    public static bool CorrelationHolds(
        float correlation,
        float covariance,
        float xVariance,
        float yVariance,
        float xLargest,
        float yLargest,
        int xPower,
        int yPower)
    {
        int x = MathBlockPairScale.ILogB(MathBlockPairScale.Of(xLargest)) - xPower;
        int y = MathBlockPairScale.ILogB(MathBlockPairScale.Of(yLargest)) - yPower;
        return Normal(xVariance, 0) && Normal(yVariance, 0) && Normal(correlation, 0) && Normal(covariance, x + y)
            && Normal(xVariance, 2 * x) && Normal(yVariance, 2 * y);
    }

    // The population covariance about the given means, over count pairs stride apart (1 for vectors, the column count for
    // matrix columns), with the power of two of the largest pair product taken out.
    public static float ScaledCovarianceAbout([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count, int stride, float xMean, float yMean)
    {
        int shift;
        float xSquares;
        float covariance = ShiftedCovariance(x, y, count, stride, xMean, yMean, &shift, &xSquares);
        return MathBlockPairScale.ScaleByPowerOfTwo(covariance, -shift);
    }

    // The shifted covariance over the variance of the scaled x, with both scales taken out. yMean is that of the whole of y,
    // which may be longer than count.
    public static float ScaledSlope([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count, float xLargest, float xSum, float yMean)
    {
        float xScale = MathBlockPairScale.Of(xLargest, SlopeHighExponent);
        float xMean = Mean(x, count, xLargest, xSum);
        int shift;
        float xSquares;
        float covariance = ShiftedCovariance(x, y, count, 1, xMean, yMean, &shift, &xSquares);
        // A scale of 1 means the largest |x| is below 2^47 (or not finite), so xMean is the plain mean and the squares summed
        // with the covariance are those of the variance.
        float variance = xScale == 1.0f ? xSquares / count : MathBlockPairScale.ScaledVariance(x, count, xScale);
        return MathBlockPairScale.ScaleByPowerOfTwo(covariance / variance, 2 * MathBlockPairScale.ILogB(xScale) - shift);
    }

    // The slope times the mean of x, taken from the mean of y. yMean is that of the whole of y, which may be longer than count.
    public static float ScaledIntercept([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count, float xLargest, float xSum, float yMean)
    {
        float xScale = MathBlockPairScale.Of(xLargest, SlopeHighExponent);
        float xMeanScaled = (xScale == 1.0f ? xSum : MathBlockPairScale.ScaledSum(x, count, xScale)) / count;
        float xMean = Mean(x, count, xLargest, xSum);
        int shift;
        float xSquares;
        float covariance = ShiftedCovariance(x, y, count, 1, xMean, yMean, &shift, &xSquares);
        float variance = xScale == 1.0f ? xSquares / count : MathBlockPairScale.ScaledVariance(x, count, xScale);
        return yMean - MathBlockPairScale.ScaleByPowerOfTwo(covariance / variance * xMeanScaled, MathBlockPairScale.ILogB(xScale) - shift);
    }

    // The correlation of each side's values times its own scale.
    private static float ScaledCorrelation(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        float xLargest,
        float yLargest,
        float xSum,
        float ySum)
    {
        float xScale = MathBlockPairScale.Of(xLargest);
        float yScale = MathBlockPairScale.Of(yLargest);
        float xMean = (xScale == 1.0f ? xSum : MathBlockPairScale.ScaledSum(x, count, xScale)) / count;
        float yMean = (yScale == 1.0f ? ySum : MathBlockPairScale.ScaledSum(y, count, yScale)) / count;
        float products = 0.0f;
        float xSquares = 0.0f;
        float ySquares = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float dx = x[index] * xScale - xMean;
            float dy = y[index] * yScale - yMean;
            products += dx * dy;
            xSquares += dx * dx;
            ySquares += dy * dy;
        }

        return products / count / (MathBlockPairScale.Sqrt(xSquares / count) * MathBlockPairScale.Sqrt(ySquares / count));
    }

    // mean((x[i] - xMean) * (y[i] - yMean) * 2^shift). The power of two follows the largest nonzero pair product and goes onto
    // the larger operand of each pair, keeping tiny pairs intact when other pairs have a zero operand. The plain products are
    // summed with their largest magnitude; only a largest magnitude that does not settle the shift at 0 reads the values
    // again. xSquares receives the sum of the squared x deviations.
    private static float ShiftedCovariance(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        int stride,
        float xMean,
        float yMean,
        int* shift,
        float* xSquares)
    {
        float largest = 0.0f;
        float sum = 0.0f;
        float squares = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float xDeviation = x[index * stride] - xMean;
            float product = xDeviation * (y[index * stride] - yMean);
            sum += product;
            squares += xDeviation * xDeviation;
            float magnitude = System.MathF.Abs(product);
            largest = magnitude > largest ? magnitude : largest;
        }

        // The largest rounded product has the largest exponent sum or one more, so from 2^(PairLowExponent + 1) to below
        // 2^PairHighExponent that sum needs no shift. A NaN product never becomes the largest, and a deviation that is not
        // finite has a shift of 0 as well.
        bool settled = largest >= System.BitConverter.Int32BitsToSingle((127 + PairLowExponent + 1) << 23)
            && largest < System.BitConverter.Int32BitsToSingle((127 + PairHighExponent) << 23);
        int selected = settled ? 0 : ExactPairShift(x, y, count, stride, xMean, yMean);
        *shift = selected;
        *xSquares = squares;
        if (selected != 0)
        {
            sum = 0.0f;
            for (int index = 0; index < count; index++)
                sum += ScalePairProduct(x[index * stride] - xMean, y[index * stride] - yMean, selected);
        }

        return sum / count;
    }

    // The shift of the largest exponent sum over the pairs with two nonzero deviations: down so fewer than 2^31 products sum
    // without overflow, up when all products are small so tiny nonzero pairs stay representable, and 0 on the ordinary range,
    // without such a pair or with a deviation that is not finite.
    private static int ExactPairShift([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count, int stride, float xMean, float yMean)
    {
        bool hasProduct = false;
        int most = 0;
        for (int index = 0; index < count; index++)
        {
            float xDeviation = x[index * stride] - xMean;
            float yDeviation = y[index * stride] - yMean;
            if (!float.IsFinite(xDeviation) || !float.IsFinite(yDeviation))
                return 0;
            if (xDeviation == 0.0f || yDeviation == 0.0f)
                continue;
            int exponent = MathBlockPairScale.ILogB(xDeviation) + MathBlockPairScale.ILogB(yDeviation);
            if (!hasProduct || exponent > most)
            {
                most = exponent;
                hasProduct = true;
            }
        }

        return hasProduct ? PairShift(most) : 0;
    }

    // The shift for the largest exponent sum of the pairs: it never grows when the sum does.
    private static int PairShift(int exponent) =>
        exponent >= PairHighExponent ? PairHighExponent - exponent : exponent < PairLowExponent ? -exponent : 0;

    // The product of first and second with 2^shift applied onto the larger operand first (clamped to keep it finite), and any
    // remainder onto the smaller operand.
    private static float ScalePairProduct(float first, float second, int shift)
    {
        if (shift == 0 || first == 0.0f || second == 0.0f)
            return first * second;
        if (System.MathF.Abs(first) < System.MathF.Abs(second))
        {
            float swap = first;
            first = second;
            second = swap;
        }

        if (shift > 0)
        {
            int headroom = MaximumSinglePower - MathBlockPairScale.ILogB(first);
            int firstShift = shift < headroom ? shift : headroom;
            firstShift = firstShift < 0 ? 0 : firstShift;
            return MathBlockPairScale.ScaleByPowerOfTwo(first, firstShift) * MathBlockPairScale.ScaleByPowerOfTwo(second, shift - firstShift);
        }

        int downFirst = shift > -MaximumSinglePower ? shift : -MaximumSinglePower;
        return MathBlockPairScale.ScaleByPowerOfTwo(first, downFirst) * MathBlockPairScale.ScaleByPowerOfTwo(second, shift - downFirst);
    }

    // Whether a nonzero value is below 2^-54 after its scale.
    private static bool Lost(float value, float scale) => value != 0.0f && System.MathF.Abs(value * scale) < SmallestFactor;

    // Whether value is 0, or it and value * 2^power are normal numbers of at least 2^-125.
    private static bool Normal(float value, int power)
    {
        if (value == 0.0f)
            return true;
        if (!float.IsFinite(value))
            return false;
        int exponent = MathBlockPairScale.ILogB(value);
        return exponent >= SafeExponent && exponent + power >= SafeExponent && exponent + power <= LargestExponent;
    }

    // Whether the number that the scaled definition computes, value * 2^(power + shift), is normal for every pair shift it can
    // take with this covariance.
    private static bool ShiftedHolds(float value, int power, float covariance, int xPower, int yPower)
    {
        if (value == 0.0f)
            return true;
        // The largest exponent sum is at most 4 above those of the largest magnitudes, and at least 2 below that of the covariance.
        int lowest = PairShift(4 - xPower - yPower);
        int highest = PairShift(MathBlockPairScale.ILogB(covariance) - xPower - yPower - 2);
        int exponent = MathBlockPairScale.ILogB(value) + power;
        return exponent + lowest >= SafeExponent && exponent + highest < LargestExponent;
    }
}
