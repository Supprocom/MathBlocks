using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The scale of a sum of squares, of fourth powers, or of pair products: values are multiplied by an exact power of two, the unchanged formula runs, and
// the power is taken out of the result. The power is 1 for ordinary data, which keeps its bits, and for a NaN or infinite operand, which so runs
// through the formula as it is.
internal static class MathBlockSquareScale
{
    // UGG override: UGG7001
    // Why: fewer than 2^31 deviations below 2^(HighExponent + 1) have fourth powers below 2^99, and with a largest magnitude of at least
    // 2^LowExponent the smallest nonzero deviation (~2^-31) has a normal fourth power (~2^-124) in IEEE single.
    private const int HighExponent = 16, LowExponent = -7;

    // UGG override: UGG7001
    // Why: the upper limit of regression slope x (enters squared only): at exponent e spacing is 2^(e - 23), so |slope| < 2^(151 - e) and
    // slope * 2^(e - 46) stays below 2^105 for e >= 47; below 47 the scale is 1 and fewer than 2^31 squared deviations below 2^48 fit.
    internal const int SlopeHighExponent = 47;

    // UGG override: UGG7001
    // Why: thresholds for scaling means (fewer than 2^31 terms below 2^96 fit below 2^127), pair products (fewer than 2^31 products below 2^95 fit below
    // 2^126; products from 2^-14 up keep their ordinary bits), and exact single power-of-two scaling steps within [-126, 126].
    private const int MeanHighExponent = 96, MeanLowExponent = -100, PairHighExponent = 93, PairLowExponent = 2 * LowExponent,
        MaximumSinglePower = 126, PowerStep = 100;

    // The scale for a largest magnitude. Zero and subnormal values have the exponent -127 here, so their power is 127; an
    // infinity and a NaN have the exponent 128, above that of every finite value.
    internal static float Of(float largest) => Of(largest, HighExponent);

    internal static float Of(float largest, int highExponent)
    {
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        var power = exponent > MathBlockBits32.Bias ? 0 : exponent >= highExponent ? highExponent - 1 - exponent : exponent < LowExponent ? -exponent : 0;
        return BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + power) << MathBlockBits32.ExponentShift);
    }

    // The same scale, halved where needed so that it is an even power of two.
    internal static float EvenOf(float largest, int highExponent)
    {
        var scale = Of(largest, highExponent);
        return ((BitConverter.SingleToInt32Bits(scale) >> MathBlockBits32.ExponentShift) & 1) == 0 ? scale * 0.5f : scale;
    }

    internal static float Of(ReadOnlySpan<float> values) => Of(values, HighExponent);

    internal static float Of(ReadOnlySpan<float> values, int highExponent)
    {
        var index = 0;
        var largest = 0f;
        if (MathBlockSimd.UseBlocks && values.Length >= Vector128<float>.Count)
        {
            var lanes = Vector128<float>.Zero;
            for (; index <= values.Length - Vector128<float>.Count; index += Vector128<float>.Count)
            {
                // A NaN lane compares false and is passed over, as in Larger.
                var magnitude = Vector128.Abs(Vector128.Create<float>(values[index..]));
                lanes = Vector128.ConditionalSelect(Vector128.GreaterThan(magnitude, lanes), magnitude, lanes);
            }

            for (var lane = 0; lane < Vector128<float>.Count; lane++)
                largest = Larger(largest, lanes[lane]);
        }

        for (; index < values.Length; index++)
            largest = Larger(largest, values[index]);
        return Of(largest, highExponent);
    }

    // The unbiased exponent of an exact power of two returned by Of.
    internal static int ExponentOf(float scale) =>
        (BitConverter.SingleToInt32Bits(scale) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;

    // The larger of largest and the magnitude of value. A NaN is passed over: it makes the result of the formula NaN under every scale.
    internal static float Larger(float largest, float value)
    {
        var magnitude = Math.Abs(value);
        return magnitude > largest ? magnitude : largest;
    }

    // Multiplies value by 2^power in exact power-of-two steps without an intermediate leaving the normal range unless the result does.
    internal static float ScaleByPowerOfTwo(float value, int power)
    {
        if (power == 0 || value == 0f || !float.IsFinite(value))
            return value;
        var step = power > 0 ? PowerStep : -PowerStep;
        var stepScale = BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + step) << MathBlockBits32.ExponentShift);
        var remaining = power;
        while (remaining > PowerStep || remaining < -PowerStep)
        {
            value *= stepScale;
            if (value == 0f || !float.IsFinite(value))
                return value;
            remaining -= step;
        }

        return value * BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + remaining) << MathBlockBits32.ExponentShift);
    }

    // The unbiased binary exponent of a nonzero finite pair's product (exp(first) + exp(second)), exact even when the product itself overflows or underflows.
    internal static int PairProductExponent(float first, float second) =>
        MathBlockBits32.ILogB(first) + MathBlockBits32.ILogB(second);

    // The power of two applied to the largest pair product: down so fewer than 2^31 products sum without overflow, up when all products are small so
    // tiny nonzero pairs stay representable, and 0 on the ordinary range so ordinary bits are unchanged.
    internal static int PairProductShift(int maxProductExponent) =>
        maxProductExponent >= PairHighExponent ? PairHighExponent - maxProductExponent
        : maxProductExponent < PairLowExponent ? -maxProductExponent
        : 0;

    // Whether the largest magnitude of the rounded pair products settles the shift at 0. Its exponent is the largest exponent sum or one
    // more, so from 2^(PairLowExponent + 1) to below 2^PairHighExponent that sum needs no shift. A NaN product never becomes the largest,
    // and a deviation that is not finite has a shift of 0 as well.
    internal static bool PairShiftIsZero(float largestProduct) =>
        largestProduct >= BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + PairLowExponent + 1) << MathBlockBits32.ExponentShift)
        && largestProduct < BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + PairHighExponent) << MathBlockBits32.ExponentShift);

    // The product of first and second with 2^shift applied onto the larger operand first (clamped to keep it finite), and any remainder onto the smaller operand.
    internal static float ScalePairProduct(float first, float second, int shift)
    {
        if (shift == 0 || first == 0f || second == 0f)
            return first * second;
        if (Math.Abs(first) < Math.Abs(second))
        {
            var swap = first;
            first = second;
            second = swap;
        }

        if (shift > 0)
        {
            var headroom = MaximumSinglePower - MathBlockBits32.ILogB(first);
            var firstShift = Math.Max(0, Math.Min(shift, headroom));
            return ScaleByPowerOfTwo(first, firstShift) * ScaleByPowerOfTwo(second, shift - firstShift);
        }

        var downFirst = Math.Max(shift, -MaximumSinglePower);
        return ScaleByPowerOfTwo(first, downFirst) * ScaleByPowerOfTwo(second, shift - downFirst);
    }

    // The compensated mean of values, scaled down only when values reach 2^96 so ordinary data keeps its exact bits and huge data does not overflow.
    internal static float Mean(ReadOnlySpan<float> values)
    {
        var largest = 0f;
        foreach (ref readonly var value in values)
            largest = Larger(largest, value);
        return Mean(values, largest, ScaledSum(values, 1f));
    }

    // The same mean, given the largest magnitude and the compensated sum of the values.
    internal static float Mean(ReadOnlySpan<float> values, float largest, float sum)
    {
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        if (exponent > MathBlockBits32.Bias || exponent < MeanHighExponent)
            return sum / values.Length;
        var scale = BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + MeanHighExponent - 1 - exponent) << MathBlockBits32.ExponentShift);
        return ScaledSum(values, scale) / values.Length / scale;
    }

    // The largest magnitude and the compensated sum of each of two series of one length, all read in one pass.
    internal static void LargestAndSums(
        ReadOnlySpan<float> left,
        ReadOnlySpan<float> right,
        out float leftLargest,
        out float rightLargest,
        out float leftSum,
        out float rightSum)
    {
        var firstLargest = 0f;
        var firstSum = 0f;
        var firstCorrection = 0f;
        var secondLargest = 0f;
        var secondSum = 0f;
        var secondCorrection = 0f;
        for (var index = 0; index < left.Length; index++)
        {
            var first = left[index];
            var firstMagnitude = Math.Abs(first);
            firstLargest = firstMagnitude > firstLargest ? firstMagnitude : firstLargest;
            var firstNext = firstSum + first;
            firstCorrection += Math.Abs(firstSum) >= firstMagnitude ? firstSum - firstNext + first : first - firstNext + firstSum;
            firstSum = firstNext;
            var second = right[index];
            var secondMagnitude = Math.Abs(second);
            secondLargest = secondMagnitude > secondLargest ? secondMagnitude : secondLargest;
            var secondNext = secondSum + second;
            secondCorrection += Math.Abs(secondSum) >= secondMagnitude ? secondSum - secondNext + second : second - secondNext + secondSum;
            secondSum = secondNext;
        }

        leftLargest = firstLargest;
        rightLargest = secondLargest;
        leftSum = firstSum + firstCorrection;
        rightSum = secondSum + secondCorrection;
    }

    // The mean of column in a row-major matrix, matching the plain accumulation order for ordinary values and scaling only extreme magnitudes.
    internal static float MeanColumn(ReadOnlySpan<float> values, int rows, int columns, int column)
    {
        var largest = 0f;
        for (var row = 0; row < rows; row++)
            largest = Larger(largest, values[row * columns + column]);
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        if (exponent >= MeanLowExponent)
        {
            var sum = 0f;
            for (var row = 0; row < rows; row++)
                sum += values[row * columns + column] / rows;
            return sum;
        }

        var scale = BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + PowerStep) << MathBlockBits32.ExponentShift);
        var scaled = 0f;
        for (var row = 0; row < rows; row++)
            scaled += values[row * columns + column] * scale;
        return scaled / rows / scale;
    }

    // The compensated sum of the values times scale, in the order of Sum.
    internal static float ScaledSum(ReadOnlySpan<float> values, float scale)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var value = values[index] * scale;
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    // Writes values times the scale of their largest magnitude to the start of destination (which may be values itself) and returns the scale.
    internal static float Apply(ReadOnlySpan<float> values, Span<float> destination)
    {
        var scale = Of(values);
        MathBlockSimd.Scale(values, scale, destination[..values.Length]);
        return scale;
    }
}
