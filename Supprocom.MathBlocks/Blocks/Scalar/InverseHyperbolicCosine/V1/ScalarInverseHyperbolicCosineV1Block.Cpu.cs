namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.inverse-hyperbolic-cosine@1</c> mathematical operation.</summary>
    public static float InverseHyperbolicCosine(float value) =>
        MathBlockSingleElementary.InverseHyperbolicCosine(value, Math.Sqrt(MathBlockSingleElementary.InverseHyperbolicCosineRadicand(value)));
}
