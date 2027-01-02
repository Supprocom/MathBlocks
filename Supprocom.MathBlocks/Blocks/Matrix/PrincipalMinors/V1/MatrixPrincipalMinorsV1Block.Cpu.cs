
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.principal-minors@1</c> mathematical operation. A matrix with fewer columns than rows is an <see cref="ArgumentException"/>.</summary>
    public static float[] PrincipalMinors(MathBlockMatrix matrix)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireNotTall(matrix, nameof(matrix));
        var result = new float[(1 << matrix.Rows) - 1];
        PrincipalMinorsSpan(matrix, new float[matrix.Rows * matrix.Rows], new int[matrix.Rows], result);
        return result;
    }

    internal static void PrincipalMinorsSpan(MathBlockMatrix matrix, Span<float> submatrix, Span<int> indices, Span<float> output)
    {
        for (var mask = 1; mask <= output.Length; mask++)
        {
            var size = 0;
            for (var index = 0; index < matrix.Rows; index++)
            {
                if ((mask & (1 << index)) != 0)
                    indices[size++] = index;
            }

            for (var r = 0; r < size; r++)
            {
                for (var c = 0; c < size; c++)
                    submatrix[r * size + c] = matrix[indices[r], indices[c]];
            }

            output[mask - 1] = MathBlockLinearAlgebra.DeterminantInPlace(submatrix[..(size * size)], size);
        }
    }
}
