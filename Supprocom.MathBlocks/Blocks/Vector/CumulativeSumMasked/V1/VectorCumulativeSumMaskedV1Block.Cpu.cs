namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Creates the <c>vector.cumulative-sum-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedCumulativeSum() => MathBlockMaskedExpansion.Create(
        "vector.cumulative-sum-masked", MathBlockMaskedExpansion.CumulativeSum, validity: false, MathBlockCausalityInfo.Expanding);
}
