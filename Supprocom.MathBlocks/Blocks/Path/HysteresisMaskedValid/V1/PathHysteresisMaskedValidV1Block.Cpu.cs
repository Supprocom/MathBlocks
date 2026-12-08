namespace Supprocom.MathBlocks;

public static partial class MathBlockPath
{
    /// <summary>Creates the <c>path.hysteresis-masked-valid@1</c> operation.</summary>
    internal static MathBlockOperation MaskedHysteresisValid() => MathBlockMaskedExpansion.Create(
        "path.hysteresis-masked-valid", MathBlockMaskedExpansion.Hysteresis, validity: true, MathBlockCausalityInfo.Expanding);
}
