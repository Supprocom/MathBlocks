namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.mean@1</c> mathematical operation.</summary>
    public static float Mean(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return MathBlockSpans.TryGet(values, out var span) ? MeanSpan(span) : Sum(values) / values.Count;
    }

    // The span form of Mean: SumSpan divided by the length.
    internal static float MeanSpan(ReadOnlySpan<float> values) => SumSpan(values) / values.Length;
}
