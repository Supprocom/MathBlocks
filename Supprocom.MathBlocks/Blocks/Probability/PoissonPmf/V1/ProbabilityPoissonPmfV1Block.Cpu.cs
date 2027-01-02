
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>probability.poisson-pmf@1</c> mathematical operation.</summary>
    public static float PoissonPmf(float rate, int count) => MathBlockPoisson.Probability(rate, count);
}
