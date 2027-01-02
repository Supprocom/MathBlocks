namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>polynomial.elementary-symmetric@1</c> mathematical operation.</summary>
    public static float ElementarySymmetricPolynomial(IReadOnlyList<float> values, int order)
    {
        ArgumentNullException.ThrowIfNull(values);
        var coefficients = new float[order + MathBlockSampleSizes.Single];
        coefficients[0] = 1f;
        // UGG override: UGG7001
        // Why: the empty product of degree 0 never changes, so the update ends at degree 1.
        const int LowestUpdatedDegree = 1;
        for (var valueIndex = 0; valueIndex < values.Count; valueIndex++)
            for (var degree = Math.Min(order, valueIndex + 1); degree >= LowestUpdatedDegree; degree--)
                coefficients[degree] += values[valueIndex] * coefficients[degree - 1];
        return coefficients[order];
    }
}
