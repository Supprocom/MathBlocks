
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>markov.entropy-production@1</c> mathematical operation. A matrix that is not square, or a distribution shorter than the number of rows, is refused with an exception.</summary>
    public static float EntropyProduction(MathBlockMatrix transition, IReadOnlyList<float> stationary)
    {
        ArgumentNullException.ThrowIfNull(stationary);
        ArgumentNullException.ThrowIfNull(transition);
        MathBlockGuard.RequireSquare(transition, nameof(transition));
        var result = 0f;
        for (var row = 0; row < transition.Rows; row++)
        {
            for (var column = 0; column < transition.Columns; column++)
            {
                var forward = stationary[row] * transition[row, column];
                var reverse = stationary[column] * transition[column, row];
                if (forward > 0f && reverse == 0f)
                    return Math.PositiveInfinity;
                if (forward > 0f && reverse > 0f)
                    result += forward * MathBlockScalar.NaturalLogarithm(forward / reverse);
            }
        }

        return result;
    }
}
