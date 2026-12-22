
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.commutator@1</c> mathematical operation. Matrices that are not square, or not of one size, are an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix MatrixCommutator(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireSquare(left, nameof(left));
        MathBlockGuard.RequireSameShape(left, right, nameof(right));
        return MathBlockLinearAlgebra.Subtract(MathBlockLinearAlgebra.Multiply(left, right), MathBlockLinearAlgebra.Multiply(right, left));
    }
}
