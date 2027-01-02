namespace Supprocom.MathBlocks;

internal static partial class MathBlockScalar
{
    /// <summary>Computes the <c>scalar.inverse-hyperbolic-sine@1</c> mathematical operation.</summary>
    public static float InverseHyperbolicSine(float value) =>
        MathBlockSingleElementary.InverseHyperbolicSine(value, Math.Sqrt(MathBlockSingleElementary.InverseHyperbolicSineRadicand(value)));
}
