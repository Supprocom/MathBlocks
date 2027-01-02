
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.maximal-minors@1</c> mathematical operation.</summary>
    public static float[] MaximalMinors(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        var result = new List<float>();
        var rows = MathBlockCollectionPrimitives.Range(matrix.Rows);
        foreach (var columns in Combinations(matrix.Columns, matrix.Rows))
            result.Add(MathBlockLinearAlgebra.Determinant(Submatrix(matrix, rows, columns)));
        return MathBlockCollectionPrimitives.Copy(result);
    }
}
