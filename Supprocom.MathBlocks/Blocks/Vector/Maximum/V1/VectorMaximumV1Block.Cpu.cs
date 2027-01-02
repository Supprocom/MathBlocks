namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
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
        if (float.IsNaN(best))
            return span.Length == MathBlockSampleSizes.Single ? best : Math.NaN;
        for (var index = 1; index < span.Length; index++)
        {
            var current = span[index];
            if (current > best)
            {
                best = current;
            }
            else if (!(current < best))
            {
                if (float.IsNaN(current))
                    return Math.NaN;
                if (MathBlockBits32.IsNegative(best))
                    best = current;
            }
        }

        return best;
    }
}
