
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.commutator@1</c> mathematical operation. Matrices whose two products or their difference cannot be formed are refused with an exception.</summary>
    public static MathBlockMatrix MatrixCommutator(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        return MathBlockLinearAlgebra.Subtract(MathBlockLinearAlgebra.Multiply(left, right), MathBlockLinearAlgebra.Multiply(right, left));
    }
}
