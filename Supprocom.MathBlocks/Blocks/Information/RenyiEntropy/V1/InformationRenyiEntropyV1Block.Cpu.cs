namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>information.renyi-entropy@1</c> mathematical operation.</summary>
    public static float RenyiEntropy(IReadOnlyList<float> probabilities, float order)
    {
        ArgumentNullException.ThrowIfNull(probabilities);
        if (order == 1f)
            return ShannonEntropy(probabilities);
        var bases = MathBlockWindowScratch.Products(probabilities.Count)[..probabilities.Count];
        for (var index = 0; index < bases.Length; index++)
            bases[index] = probabilities[index];
        var sum = MathBlockSingleElementaryVector.PowerSum(bases, order);
        return MathBlockScalar.NaturalLogarithm(sum) / (1f - order);
    }
}
