namespace Supprocom.MathBlocks;

// The scale of a square root of a sum of squares: the values are multiplied by an exact power of two, the unchanged formula runs, and the root is
// divided by the power. The power is 1 for ordinary data, which keeps its bits; a NaN or infinite largest magnitude gives NaN.
internal static class MathBlockSquareScale
{
    // Fewer than 2^31 squares of deviations below 2^(HighExponent + 1) sum below 2^128. With a largest magnitude of at least 2^LowExponent the
    // smallest nonzero deviation is about 2^-54, whose square 2^-108 is still normal.
    // UGG override: UGG7001
    // Why: the two exponents follow from the range of IEEE single and from a count below 2^31, as the lines above say.
    private const int HighExponent = 47, LowExponent = -30;

    // largest is a magnitude. Zero and subnormal values have the exponent -127 here, so their power is 2^127.
    internal static float Of(float largest)
    {
        if (!float.IsFinite(largest))
            return float.NaN;
        var exponent = (BitConverter.SingleToInt32Bits(largest) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        var power = exponent >= HighExponent ? HighExponent - 1 - exponent : exponent < LowExponent ? -exponent : 0;
        return BitConverter.Int32BitsToSingle((MathBlockBits32.Bias + power) << MathBlockBits32.ExponentShift);
    }

    // The larger of largest and the magnitude of value; a NaN stays the largest once it is taken.
    internal static float Larger(float largest, float value)
    {
        var magnitude = Math.Abs(value);
        return magnitude > largest || float.IsNaN(magnitude) ? magnitude : largest;
    }

    // Writes values times the scale of their largest magnitude to the start of destination (which may be values itself) and returns the scale.
    internal static float Apply(ReadOnlySpan<float> values, Span<float> destination)
    {
        var largest = 0f;
        foreach (var value in values)
            largest = Larger(largest, value);
        var scale = Of(largest);
        MathBlockSimd.Scale(values, scale, destination[..values.Length]);
        return scale;
    }
}
