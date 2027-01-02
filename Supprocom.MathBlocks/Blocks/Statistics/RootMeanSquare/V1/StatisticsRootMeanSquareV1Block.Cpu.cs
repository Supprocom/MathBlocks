namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.root-mean-square@1</c> mathematical operation.</summary>
    public static float RootMeanSquare(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        return RootMeanSquareSpan(span, MathBlockWindowScratch.Products(span.Length));
    }

    // The span form of RootMeanSquare, shared with the window kernels: Dot(x, x) of the values scaled by
    // MathBlockSquareScale, in the caller's scratch (at least values.Length long; the products overwrite the scaled
    // values), divided by the count, and the root divided by the scale.
    internal static float RootMeanSquareSpan(ReadOnlySpan<float> values, Span<float> scratch)
    {
        var scaled = scratch[..values.Length];
        var scale = MathBlockSquareScale.Apply(values, scaled);
        return Math.Sqrt(MathBlockVectorMath.DotSelfSpan(scaled, scratch) / values.Length) / scale;
    }
}
