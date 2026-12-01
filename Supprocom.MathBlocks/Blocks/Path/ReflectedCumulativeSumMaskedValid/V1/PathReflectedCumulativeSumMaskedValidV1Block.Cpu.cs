namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.reflected-cumulative-sum-masked-valid@1</c> operation.</summary>
    internal static MathBlockOperation MaskedReflectedCumulativeSumValid() => MathBlockMaskedExpansion.Create(
        "path.reflected-cumulative-sum-masked-valid", MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: true, MathBlockCausalityInfo.Expanding);
}
