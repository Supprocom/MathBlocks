namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.population-variance@1</c> mathematical operation.</summary>
    public static float PopulationVariance(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (MathBlockSpans.TryGet(values, out var span))
            return PopulationVarianceSpan(span);

        var mean = MathBlockVectorMath.Mean(values);
        var sum = 0f;
        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            sum += difference * difference;
        }

        return sum / values.Count;
    }

    // The span form of PopulationVariance, shared with the window kernels: the same accumulation in the same order.
    internal static float PopulationVarianceSpan(ReadOnlySpan<float> span)
    {
        var spanMean = MathBlockVectorMath.SumSpan(span) / span.Length;
        var spanSum = 0f;
        for (var index = 0; index < span.Length; index++)
        {
            var difference = span[index] - spanMean;
            spanSum += difference * difference;
        }

        return spanSum / span.Length;
    }
}
