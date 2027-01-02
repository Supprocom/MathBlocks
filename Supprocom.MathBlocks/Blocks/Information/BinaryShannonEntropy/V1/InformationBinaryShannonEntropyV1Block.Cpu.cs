namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    // 0.693147182f (0x3f317218) equals MathBlockScalar.NaturalLogarithm(2f) bit for bit.
    internal const float NaturalLogTwo = 0.693147182f;

    /// <summary>Computes the <c>information.binary-shannon-entropy@1</c> mathematical operation.</summary>
    public static float BinaryShannonEntropy(IReadOnlyList<float> probabilities) => ShannonEntropy(probabilities) / NaturalLogTwo;
}
