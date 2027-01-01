using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The processor's forms of MathBlockScale over spans: the largest magnitude with vectors, and scaling a whole series. The
// pair statistics are MathBlockPairMoments.
internal static class MathBlockSquareScale
{
    internal const int SlopeHighExponent = MathBlockPairMoments.SlopeHighExponent;

    internal static float Of(ReadOnlySpan<float> values) => Of(values, MathBlockScale.HighExponent);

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
        return MathBlockScale.Of(largest, highExponent);
    }

    // The larger of largest and the magnitude of value. A NaN is passed over: it makes the result of the formula NaN under every scale.
    internal static float Larger(float largest, float value)
    {
        var magnitude = Math.Abs(value);
        return magnitude > largest ? magnitude : largest;
    }

    // MathBlockScale.ScaledSum over a span.
    internal static unsafe float ScaledSum(ReadOnlySpan<float> values, float scale)
    {
        fixed (float* first = values)
            return MathBlockScale.ScaledSum(first, values.Length, scale);
    }

    // Writes values times the scale of their largest magnitude to the start of destination (which may be values itself) and returns the scale.
    internal static float Apply(ReadOnlySpan<float> values, Span<float> destination)
    {
        var scale = Of(values);
        MathBlockSimd.Scale(values, scale, destination[..values.Length]);
        return scale;
    }
}
