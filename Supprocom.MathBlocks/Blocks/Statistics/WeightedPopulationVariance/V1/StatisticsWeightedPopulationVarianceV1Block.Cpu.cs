namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.weighted-population-variance@1</c> mathematical operation. Fewer weights than values are an <see cref="ArgumentException"/>. All weights count in the weight sum.</summary>
    public static float WeightedPopulationVariance(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        MathBlockGuard.RequireAtLeast(weights.Count, values.Count, nameof(weights));
        var valueSpan = MathBlockSpans.AsSpan(values);
        var weightSpan = MathBlockSpans.AsSpanSecond(weights);
        return WeightedPopulationVarianceSpan(valueSpan, weightSpan);
    }

    internal static float WeightedPopulationVarianceSpan(ReadOnlySpan<float> valueSpan, ReadOnlySpan<float> weightSpan)
    {
        var weightSum = MathBlockVectorMath.SumSpan(weightSpan);
        var mean = MathBlockVectorMath.DotSpan(valueSpan, weightSpan, MathBlockWindowScratch.Products(valueSpan.Length)) / weightSum;
        var numerator = 0f;
        for (var index = 0; index < valueSpan.Length; index++)
        {
            var difference = valueSpan[index] - mean;
            numerator += weightSpan[index] * difference * difference;
        }

        return numerator / weightSum;
    }
}
