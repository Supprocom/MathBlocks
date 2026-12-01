namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.cumulative-deviation-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedCumulativeDeviation() => MathBlockMaskedExpansion.Create(
        "path.cumulative-deviation-masked", MathBlockMaskedExpansion.CumulativeDeviation, validity: false, MathBlockCausalityInfo.Expanding);
}
