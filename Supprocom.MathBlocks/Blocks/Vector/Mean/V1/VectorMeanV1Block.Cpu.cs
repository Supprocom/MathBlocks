namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.mean@1</c> mathematical operation.</summary>
    public static float Mean(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        return MathBlockSpans.TryGet(values, out var span) ? SumSpan(span) / span.Length : Sum(values) / values.Count;
    }
}
