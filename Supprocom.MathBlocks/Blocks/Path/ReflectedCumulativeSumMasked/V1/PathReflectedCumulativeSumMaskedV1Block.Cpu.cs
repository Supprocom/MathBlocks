namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.reflected-cumulative-sum-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedReflectedCumulativeSum() => MathBlockMaskedExpansion.Create(
        "path.reflected-cumulative-sum-masked", MathBlockMaskedExpansion.ReflectedCumulativeSum, validity: false, MathBlockCausalityInfo.Expanding);
}
