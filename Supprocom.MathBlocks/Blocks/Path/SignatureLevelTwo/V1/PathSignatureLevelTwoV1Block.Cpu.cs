
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.signature-level-two@1</c> mathematical operation.</summary>
    public static MathBlockMatrix SignatureLevelTwo(MathBlockMatrix path)
    {
        ArgumentNullException.ThrowIfNull(path);
        var dimension = path.Columns;
        var result = new float[dimension * dimension];
        var cumulative = new float[dimension];
        for (var row = 1; row < path.Rows; row++)
        {
            var increment = new float[dimension];
            for (var column = 0; column < dimension; column++)
                increment[column] = path[row, column] - path[row - 1, column];
            for (var left = 0; left < dimension; left++)
            {
                for (var right = 0; right < dimension; right++)
                {
                    result[left * dimension + right] += cumulative[left] * increment[right] + 0.5f * increment[left] * increment[right];
                }
            }

            for (var column = 0; column < dimension; column++)
                cumulative[column] += increment[column];
        }

        return new MathBlockMatrix(dimension, dimension, result, true);
    }
}
