namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>special.beta@1</c> mathematical operation.</summary>
    public static float Beta(float left, float right) => MathBlockScalar.Exponential(LogGamma(left) + LogGamma(right) - LogGamma(left + right));
}
