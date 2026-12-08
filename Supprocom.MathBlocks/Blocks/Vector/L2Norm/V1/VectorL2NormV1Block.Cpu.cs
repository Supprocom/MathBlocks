namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.l2-norm@1</c> mathematical operation.</summary>
    public static float L2Norm(IReadOnlyList<float> values) => Math.Sqrt(Dot(values, values));

    // The span form of L2Norm, shared with the window kernels: Dot(values, values) in the caller's scratch
    // (at least values.Length long).
    internal static float L2NormSpan(ReadOnlySpan<float> values, Span<float> scratch) =>
        Math.Sqrt(DotSelfSpan(values, scratch));
}
