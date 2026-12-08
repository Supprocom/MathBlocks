namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.minimum@1</c> mathematical operation.</summary>
    public static float Minimum(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span) && span.Length > 0)
        {
            var best = span[0];
            for (var index = 1; index < span.Length; index++)
                best = Math.Min(best, span[index]);
            return best;
        }

        var result = values[0];
        for (var index = 1; index < values.Count; index++)
            result = Math.Min(result, values[index]);
        return result;
    }
}
