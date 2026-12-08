namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Creates the <c>sequence.exponential-moving-average-masked-valid@1</c> operation.</summary>
    internal static MathBlockOperation MaskedExponentialMovingAverageValid() => MathBlockMaskedExpansion.Create(
        "sequence.exponential-moving-average-masked-valid", MathBlockMaskedExpansion.ExponentialMovingAverage, validity: true, MathBlockCausalityInfo.Expanding);
}
