namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.hysteresis-masked@1</c> operation.</summary>
    internal static MathBlockOperation MaskedHysteresis() => MathBlockMaskedExpansion.Create(
        "path.hysteresis-masked", MathBlockMaskedExpansion.Hysteresis, validity: false, MathBlockCausalityInfo.Expanding);
}
