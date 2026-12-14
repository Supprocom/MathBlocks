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
            if (float.IsNaN(best))
                return span.Length == 1 ? best : Math.NaN;
            for (var index = 1; index < span.Length; index++)
            {
                var current = span[index];
                if (current < best)
                {
                    best = current;
                }
                else if (!(current > best))
                {
                    if (float.IsNaN(current))
                        return Math.NaN;
                    if (MathBlockBits32.IsNegative(current))
                        best = current;
                }
            }
            return best;
        }

        var result = values[0];
        for (var index = 1; index < values.Count; index++)
            result = Math.Min(result, values[index]);
        return result;
    }
}
