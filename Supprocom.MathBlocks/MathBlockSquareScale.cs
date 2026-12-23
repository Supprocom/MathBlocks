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

    // The upper limit of the x of a regression slope, which enters squared and no further: x at exponent e has a spacing of
    // 2^(e - 23), so |slope| < 2^(151 - e), and the slope against the scaled x, slope * 2^(e - 46), stays below 2^105 for
    // every e >= 47. Below 47 the scale is 1 and the squares fit: fewer than 2^31 deviations below 2^48.
    // The y of a slope and both sides of a covariance take the same limit: their products with a value below 2^48 sum
    // below the largest float.
    // UGG override: UGG7001
    // Why: the exponent follows from the range and the spacing of IEEE single, as the lines above say.
    internal const int SlopeHighExponent = 47;

    // The exponent of a scale that Of returned.
    internal static int ExponentOf(float scale) => (BitConverter.SingleToInt32Bits(scale) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;

    // value * 2^exponent, for a sum or a difference of the exponents of two scales, in two steps of half the exponent. Both
    // move the value the same way, so an intermediate leaves the range only where the result does.
    internal static float Shift(float value, int exponent)
    {
        var half = exponent / 2;
        return value * BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + half) << MathBlockBits32.ExponentShift) *
            BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + exponent - half) << MathBlockBits32.ExponentShift);
    }

    // The scale for a largest magnitude. Zero and subnormal values have the exponent -127 here, so their power is 127; an
    // infinity and a NaN have the exponent 128, above that of every finite value.
    internal static float Of(float largest) => Of(largest, HighExponent);

    internal static float Of(float largest, int highExponent)
    {
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        var power = exponent > MathBlockBits32.Bias ? 0 : exponent >= highExponent ? highExponent - 1 - exponent : exponent < LowExponent ? -exponent : 0;
        return BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + power) << MathBlockBits32.ExponentShift);
    }

    internal static float Of(ReadOnlySpan<float> values) => Of(values, HighExponent);

    internal static float Of(ReadOnlySpan<float> values, int highExponent)
    {
        var largest = 0f;
        foreach (ref readonly var value in values)
            largest = Larger(largest, value);
        return Of(largest, highExponent);
    }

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
