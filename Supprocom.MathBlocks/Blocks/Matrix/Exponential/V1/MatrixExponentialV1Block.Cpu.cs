
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    // UGG override: UGG7001
    // Why: scaling and squaring halves the matrix until its norm is at most this.
    private const float ScalingNorm = 1f;

    /// <summary>Computes the <c>matrix.exponential@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static MathBlockMatrix MatrixExponential(MathBlockMatrix matrix) => MatrixExponential(matrix, MathBlockDomainOptions.Default.MatrixExponentialTaylorTerms);

    // The Taylor series of the scaled matrix has the given number of terms.
    internal static MathBlockMatrix MatrixExponential(MathBlockMatrix matrix, int taylorTerms)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireSquare(matrix, nameof(matrix));
        var norm = 0f;
        for (var row = 0; row < matrix.Rows; row++)
        {
            var rowSum = 0f;
            for (var column = 0; column < matrix.Columns; column++)
                rowSum += Math.Abs(matrix[row, column]);
            norm = Math.Max(norm, rowSum);
        }

        // An overflowing norm would ask for int.MaxValue squarings. The result is then not finite, as for any
        // overflow in the series or the squarings.
        if (!float.IsFinite(norm))
            return new MathBlockMatrix(matrix.Rows, matrix.Columns, MathBlockCollectionPrimitives.Repeat(float.NaN, matrix.Rows * matrix.Columns), true);
        // exp(A) overflows when trace(A) / n > ln(DBL_MAX) + ln(n) / 2: det(exp A) = exp(trace A), and by Hadamard |det M| <= (sqrt(n) * max|m_ij|)^n,
        // so some entry of exp(A) exceeds exp(trace(A) / n) / sqrt(n). (The bound with ln(n) instead of ln(n) / 2 is also valid and stricter.) The scaling
        // and squaring below can lose such a result to zeros without ever producing a non-finite value.
        var trace = 0f;
        for (var index = 0; index < matrix.Rows; index++)
            trace += matrix[index, index];
        if (trace / matrix.Rows > 88.72283905206835f + 0.5f * (MathBlockScalar.BinaryLogarithm(matrix.Rows) * 0.693147180559945309417f))
            return new MathBlockMatrix(matrix.Rows, matrix.Columns, MathBlockCollectionPrimitives.Repeat(float.NaN, matrix.Rows * matrix.Columns), true);
        var scaling = norm > ScalingNorm ? Math.Max(0, (int)Math.Ceiling(MathBlockScalar.BinaryLogarithm(norm))) : 0;
        var scaled = MathBlockLinearAlgebra.Scale(matrix, MathBlockScalar.Power(2f, -scaling));
        var result = MathBlockLinearAlgebra.Identity(matrix.Rows);
        var term = MathBlockLinearAlgebra.Identity(matrix.Rows);
        for (var order = 1; order <= taylorTerms; order++)
        {
            term = MathBlockLinearAlgebra.Scale(MathBlockLinearAlgebra.Multiply(term, scaled), 1f / order);
            result = MathBlockLinearAlgebra.Add(result, term);
        }

        for (var iteration = 0; iteration < scaling; iteration++)
            result = MathBlockLinearAlgebra.Multiply(result, result);
        return result;
    }
}
