namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.l2-norm@1</c> mathematical operation.</summary>
    public static float L2Norm(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        return L2NormSpan(span, MathBlockWindowScratch.Products(span.Length));
    }

    // The span form of L2Norm, shared with the window kernels: Dot(x, x) of the values scaled by MathBlockSquareScale,
    // in the caller's scratch (at least values.Length long; the products overwrite the scaled values), and the root
    // divided by the scale.
    internal static float L2NormSpan(ReadOnlySpan<float> values, Span<float> scratch)
    {
        var scaled = scratch[..values.Length];
        var scale = MathBlockSquareScale.Apply(values, scaled);
        return Math.Sqrt(DotSelfSpan(scaled, scratch)) / scale;
    }
}
