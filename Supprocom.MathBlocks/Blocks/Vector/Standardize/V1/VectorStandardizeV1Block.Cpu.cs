namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.standardize@1</c> mathematical operation.</summary>
    public static float[] Standardize(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
        {
            var standardized = new float[span.Length];
            StandardizeSpan(span, standardized);
            return standardized;
        }

        var mean = Mean(values);
        var variance = 0f;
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

    // The span form of Standardize: the same mean, variance and division, in the same order, into destination,
    // which must have the length of values. The public method and the window kernel both call it.
    internal static void StandardizeSpan(ReadOnlySpan<float> values, Span<float> destination)
    {
        var mean = SumSpan(values) / values.Length;
        var deviation = StandardizeDeviation(values, mean);
        for (var index = 0; index < destination.Length; index++)
            destination[index] = (values[index] - mean) / deviation;
    }

    // The deviation Standardize divides by: the square root of the population variance around mean, or NaN when
    // the variance is not finite.
    internal static float StandardizeDeviation(ReadOnlySpan<float> values, float mean)
    {
        var variance = 0f;
        for (var index = 0; index < values.Length; index++)
        {
            var difference = values[index] - mean;
            variance += difference * difference;
        }

        variance /= values.Length;
        return Math.IsFinite(variance) ? Math.Sqrt(variance) : Math.NaN;
    }
}
