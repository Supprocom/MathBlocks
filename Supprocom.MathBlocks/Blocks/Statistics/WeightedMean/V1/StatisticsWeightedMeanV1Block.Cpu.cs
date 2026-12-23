namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.weighted-mean@1</c> mathematical operation.</summary>
    public static float WeightedMean(IReadOnlyList<float> values, IReadOnlyList<float> weights)
    {
        ArgumentNullException.ThrowIfNull(values);
        ArgumentNullException.ThrowIfNull(weights);
        MathBlockGuard.RequireCount(weights.Count, values.Count, nameof(weights));
        return WeightedMeanSpan(MathBlockSpans.AsSpan(values), MathBlockSpans.AsSpanSecond(weights));
    }

    internal static float WeightedMeanSpan(ReadOnlySpan<float> values, ReadOnlySpan<float> weights)
    {
        WeightedScales(values, weights, out var valueScale, out var weightScale);
        var weightSum = MathBlockSquareScale.ScaledSum(weights[..values.Length], weightScale);
        return ScaledWeightedSum(values, weights, valueScale, weightScale) / weightSum / valueScale;
    }

    // The scales of a weighted statistic: of the values that carry a weight, and of the weights.
    internal static void WeightedScales(ReadOnlySpan<float> values, ReadOnlySpan<float> weights, out float valueScale, out float weightScale)
    {
        var largest = 0f;
        for (var index = 0; index < values.Length; index++)
            largest = weights[index] != 0f ? MathBlockSquareScale.Larger(largest, values[index]) : largest;
        valueScale = MathBlockSquareScale.Of(largest, MathBlockSquareScale.SlopeHighExponent);
        weightScale = MathBlockSquareScale.Of(weights[..values.Length], MathBlockSquareScale.SlopeHighExponent);
    }

    // The compensated sum of the products of the scaled values and weights; a value without a weight adds nothing.
    internal static float ScaledWeightedSum(ReadOnlySpan<float> values, ReadOnlySpan<float> weights, float valueScale, float weightScale)
    {
        var products = MathBlockWindowScratch.Products(values.Length)[..values.Length];
        for (var index = 0; index < products.Length; index++)
            products[index] = weights[index] != 0f ? values[index] * valueScale * (weights[index] * weightScale) : 0f;
        return MathBlockVectorMath.SumSpan(products);
    }
}
