namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.standardize@1</c> mathematical operation.</summary>
    public static float[] Standardize(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var mean = Mean(values);
        var variance = 0f;
        if (MathBlockSpans.TryGet(values, out var span))
        {
            for (var index = 0; index < span.Length; index++)
            {
                var difference = span[index] - mean;
                variance += difference * difference;
            }

            variance /= span.Length;
            var spanDeviation = Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
            var standardized = new float[span.Length];
            for (var index = 0; index < standardized.Length; index++)
                standardized[index] = (span[index] - mean) / spanDeviation;
            return standardized;
        }

        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
        }

        variance /= values.Count;
        // A variance that overflows would divide every difference by an infinity and give zeros; every element is then NaN (invalid).
        var deviation = Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
        return Map(values, value => (value - mean) / deviation);
    }
}
