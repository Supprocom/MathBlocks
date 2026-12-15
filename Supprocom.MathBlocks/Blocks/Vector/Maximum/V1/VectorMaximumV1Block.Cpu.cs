namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.maximum@1</c> mathematical operation.</summary>
    public static float Maximum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        if (span.Length == 0)
            return values[0];
        return MaximumSpan(span);
    }

    internal static float MaximumSpan(ReadOnlySpan<float> span)
    {
        var best = span[0];
        for (var index = 1; index < span.Length; index++)
            best = Math.Max(best, span[index]);
        return best;
    }
}
