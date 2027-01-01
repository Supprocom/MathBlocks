using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The scale of a sum of squares or of fourth powers: values are multiplied by an exact power of two, the unchanged formula runs, and the power is
// taken out of the result. The power is 1 for ordinary data, which keeps its bits, and for a NaN or infinite operand, which so runs through the
// formula as it is. The pair statistics are MathBlockPairMoments.
internal static class MathBlockSquareScale
{
    // UGG override: UGG7001
    // Why: fewer than 2^31 deviations below 2^(HighExponent + 1) have fourth powers below 2^99, and with a largest magnitude of at least
    // 2^LowExponent the smallest nonzero deviation (~2^-31) has a normal fourth power (~2^-124) in IEEE single.
    private const int HighExponent = 16, LowExponent = -7;

    internal const int SlopeHighExponent = MathBlockPairMoments.SlopeHighExponent;

    // UGG override: UGG7001
    // Why: exact single power-of-two scaling steps within [-126, 126].
    private const int PowerStep = 100;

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
