
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.subtract@1</c> mathematical operation. Matrices of different shapes are an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix Subtract(MathBlockMatrix left, MathBlockMatrix right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        return Elementwise(left, right, MathBlockScalar.Subtract);
    }
}
