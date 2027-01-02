
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.frobenius-norm@1</c> mathematical operation.</summary>
    public static float FrobeniusNorm(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var span = matrix.Span;
        return MathBlockVectorMath.L2NormSpan(span, MathBlockWindowScratch.Products(span.Length));
    }
}
