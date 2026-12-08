namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Creates the <c>sequence.exponential-moving-average-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedExponentialMovingAverage() => MathBlockMaskedExpansion.Create(
        "sequence.exponential-moving-average-masked", MathBlockMaskedExpansion.ExponentialMovingAverage, validity: false, MathBlockCausalityInfo.Expanding);
}
