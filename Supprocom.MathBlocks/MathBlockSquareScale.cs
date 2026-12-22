namespace Supprocom.MathBlocks;

// The scale of a sum of squares or of fourth powers: the values are multiplied by an exact power of two, the unchanged formula runs, and the power is
// taken out of the result. The power is 1 for ordinary data, which keeps its bits, and for a NaN or infinite largest magnitude, which so runs
// through the formula as it is.
internal static class MathBlockSquareScale
{
    // Fewer than 2^31 deviations below 2^(HighExponent + 1) have fourth powers that sum below 2^99. With a largest magnitude of at least
    // 2^LowExponent the smallest nonzero deviation is about 2^-31, whose fourth power 2^-124 is still normal.
    // UGG override: UGG7001
    // Why: the two exponents follow from the range of IEEE single and from a count below 2^31, as the lines above say.
    private const int HighExponent = 16, LowExponent = -7;

    // The binary exponent of the scale for a largest magnitude. Zero and subnormal values have the exponent -127 here, so their power is 127;
    // an infinity and a NaN have the exponent 128, above that of every finite value.
    internal static int Power(float largest)
    {
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        return exponent > MathBlockBits32.Bias ? 0 : exponent >= HighExponent ? HighExponent - 1 - exponent : exponent < LowExponent ? -exponent : 0;
    }

    internal static int Power(ReadOnlySpan<float> values)
    {
        var largest = 0f;
        foreach (var value in values)
            largest = Larger(largest, value);
        return Power(largest);
    }

    // 2^power for a power that Power returns.
    internal static float OfPower(int power) => BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + power) << MathBlockBits32.ExponentShift);

    internal static float Of(float largest) => OfPower(Power(largest));

    internal static float Of(ReadOnlySpan<float> values) => OfPower(Power(values));

    // The larger of largest and the magnitude of value. A NaN is passed over: it makes the result of the formula NaN under every scale.
    internal static float Larger(float largest, float value)
    {
        var magnitude = Math.Abs(value);
        return magnitude > largest ? magnitude : largest;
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
