namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.weighted-population-variance@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float WeightedPopulationVariance(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        MathBlockGuard.RequireCount(weights.Count, values.Count, nameof(weights));
        var valueSpan = MathBlockSpans.AsSpan(values);
        var weightSpan = MathBlockSpans.AsSpanSecond(weights);
        return WeightedPopulationVarianceSpan(valueSpan, weightSpan);
    }

    internal static float WeightedPopulationVarianceSpan(ReadOnlySpan<float> valueSpan, ReadOnlySpan<float> weightSpan)
    {
        var weightSum = MathBlockVectorMath.SumSpan(weightSpan);
        var scale = MathBlockSquareScale.Of(valueSpan);
        var products = MathBlockWindowScratch.Products(valueSpan.Length)[..valueSpan.Length];
        for (var index = 0; index < products.Length; index++)
            products[index] = valueSpan[index] * scale * weightSpan[index];
        var mean = MathBlockVectorMath.SumSpan(products) / weightSum;
        var numerator = 0f;
        for (var index = 0; index < valueSpan.Length; index++)
        {
            var difference = valueSpan[index] * scale - mean;
            numerator += weightSpan[index] * difference * difference;
        }

        return numerator / weightSum / scale / scale;
    }
}
