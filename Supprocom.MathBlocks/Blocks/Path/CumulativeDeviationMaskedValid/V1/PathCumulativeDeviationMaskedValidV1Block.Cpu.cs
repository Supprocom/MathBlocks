namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.cumulative-deviation-masked-valid@1</c> operation.</summary>
    internal static MathBlockOperation MaskedCumulativeDeviationValid() => MathBlockMaskedExpansion.Create(
        "path.cumulative-deviation-masked-valid", MathBlockMaskedExpansion.CumulativeDeviation, validity: true, MathBlockCausalityInfo.Expanding);
}
