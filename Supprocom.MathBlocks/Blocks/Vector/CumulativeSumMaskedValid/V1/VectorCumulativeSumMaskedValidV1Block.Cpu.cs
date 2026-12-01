namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Creates the <c>vector.cumulative-sum-masked-valid@1</c> operation.</summary>
    internal static MathBlockOperation MaskedCumulativeSumValid() => MathBlockMaskedExpansion.Create(
        "vector.cumulative-sum-masked-valid", MathBlockMaskedExpansion.CumulativeSum, validity: true, MathBlockCausalityInfo.Expanding);
}
