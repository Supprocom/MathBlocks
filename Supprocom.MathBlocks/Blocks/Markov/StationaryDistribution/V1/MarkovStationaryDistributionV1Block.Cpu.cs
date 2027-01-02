
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>markov.stationary-distribution@1</c> mathematical operation. A matrix with more columns than rows is refused with an exception.</summary>
    public static float[] StationaryDistribution(MathBlockMatrix transition, int iterations)
    {
        ArgumentNullException.ThrowIfNull(transition);
        var distribution = new float[transition.Rows];
        StationaryDistributionSpan(transition, iterations, distribution, new float[transition.Rows]);
        return distribution;
    }

    internal static void StationaryDistributionSpan(MathBlockMatrix transition, int iterations, Span<float> distribution, Span<float> next)
    {
        distribution.Fill(1f / transition.Rows);
        for (var iteration = 0; iteration < iterations; iteration++)
        {
            next.Clear();
            for (var row = 0; row < transition.Rows; row++)
            {
                var current = distribution[row];
                for (var column = 0; column < transition.Columns; column++)
                    next[column] += current * transition[row, column];
            }

            next.CopyTo(distribution);
        }
    }
}
