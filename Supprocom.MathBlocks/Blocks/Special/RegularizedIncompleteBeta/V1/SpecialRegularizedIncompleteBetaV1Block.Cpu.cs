namespace Supprocom.MathBlocks;

internal static partial class MathBlockProbability
{
    /// <summary>Computes the <c>special.regularized-incomplete-beta@1</c> mathematical operation.</summary>
    public static float RegularizedIncompleteBeta(float x, float left, float right) => MathBlockBeta.Regularized(x, left, right);
}
