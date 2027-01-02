
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.spectral-norm@1</c> mathematical operation.</summary>
    /// <returns>
    /// The largest singular value; positive infinity when it is above <see cref="float.MaxValue"/>, and
    /// <see cref="float.NaN"/> when an entry is NaN or infinite.
    /// </returns>
    public static float SpectralNorm(MathBlockMatrix matrix, int _) => SpectralNorm(matrix, MathBlockDomainContext.Default, out bool _);

    // The spectral norm under the context's Jacobi options. nonconverged is true under the Invalid policy when Jacobi stopped at
    // its budget, and the result is then NaN.
    internal static float SpectralNorm(MathBlockMatrix matrix, MathBlockDomainContext domain, out bool nonconverged)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        nonconverged = false;
        // Large entries are scaled down, and the norm is scaled back.
        var scale = MathBlockLinearAlgebra.PowerOfTwoScale(matrix.Span, MathBlockLinearAlgebra.GramScaleLimit);
        if (float.IsNaN(scale))
            return float.NaN;
        if (scale != 1f)
        {
            var values = matrix.ToArray();
            for (var index = 0; index < values.Length; index++)
                values[index] *= scale;
            matrix = new MathBlockMatrix(matrix.Rows, matrix.Columns, values, true);
        }

        var gram = MathBlockLinearAlgebra.Gram(matrix);

        var eigenvalues = MathBlockLinearAlgebra.SymmetricEigenvalues(gram, domain);
        if (eigenvalues is null)
        {
            nonconverged = true;
            return float.NaN;
        }

        return Math.Sqrt(Math.Max(0f, eigenvalues[^1])) / scale;
    }
}
