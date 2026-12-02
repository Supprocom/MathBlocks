namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.weighted-population-variance@1</c> mathematical operation.</summary>
    public static float WeightedPopulationVariance(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        var mean = WeightedMean(values, weights);
        var numerator = 0f;
        if (MathBlockSpans.TryGet(values, out var valueSpan) && MathBlockSpans.TryGet(weights, out var weightSpan) && weightSpan.Length >= valueSpan.Length)
        {
            for (var index = 0; index < valueSpan.Length; index++)
            {
                var difference = valueSpan[index] - mean;
                numerator += weightSpan[index] * difference * difference;
            }

            return numerator / MathBlockVectorMath.Sum(weights);
        }

        for (var index = 0; index < values.Count; index++)
        {
            var difference = values[index] - mean;
            numerator += weights[index] * difference * difference;
        }

        return numerator / MathBlockVectorMath.Sum(weights);
    }
}
