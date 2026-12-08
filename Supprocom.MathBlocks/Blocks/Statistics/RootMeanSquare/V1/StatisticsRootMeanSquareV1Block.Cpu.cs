namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.root-mean-square@1</c> mathematical operation.</summary>
    public static float RootMeanSquare(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return Math.Sqrt(MathBlockVectorMath.Dot(values, values) / values.Count);
    }

    // The span form of RootMeanSquare, shared with the window kernels: Dot(values, values) in the caller's scratch
    // (at least values.Length long), divided by the count.
    internal static float RootMeanSquareSpan(ReadOnlySpan<float> values, Span<float> scratch) =>
        Math.Sqrt(MathBlockVectorMath.DotSelfSpan(values, scratch) / values.Length);
}
