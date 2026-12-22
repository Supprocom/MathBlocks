
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>matrix.perron-vector@1</c> mathematical operation. A matrix that is not square is an <see cref="ArgumentException"/>.</summary>
    public static float[] PerronVector(MathBlockMatrix matrix, int iterations)
    {
        ArgumentNullException.ThrowIfNull(matrix);
        MathBlockGuard.RequireSquare(matrix, nameof(matrix));
        var vector = MathBlockCollectionPrimitives.Repeat(1f / matrix.Rows, matrix.Rows);
        for (var iteration = 0; iteration < iterations; iteration++)
        {
            var next = MathBlockLinearAlgebra.Multiply(matrix, vector);
            for (var index = 0; index < next.Length; index++)
                next[index] += vector[index];
            vector = next;
            var norm = MathBlockVectorMath.Sum(vector);
            for (var index = 0; index < vector.Length; index++)
                vector[index] /= norm;
        }

        return vector;
    }
}
