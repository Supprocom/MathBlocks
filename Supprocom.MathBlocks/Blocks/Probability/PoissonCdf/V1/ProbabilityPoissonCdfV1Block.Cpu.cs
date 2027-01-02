namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>probability.poisson-cdf@1</c> mathematical operation.</summary>
    public static float PoissonCdf(float rate, int count) => MathBlockPoisson.Distribution(rate, count);
}
