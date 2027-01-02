
namespace Supprocom.MathBlocks;

internal static partial class MathBlockLinearAlgebra
{
    /// <summary>Computes the <c>matrix.outer-product@1</c> mathematical operation.</summary>
    public static MathBlockMatrix OuterProduct(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        var result = new float[left.Count * right.Count];
        for (var row = 0; row < left.Count; row++)
            for (var column = 0; column < right.Count; column++)
                result[row * right.Count + column] = left[row] * right[column];
        return new MathBlockMatrix(left.Count, right.Count, result, true);
    }
}
