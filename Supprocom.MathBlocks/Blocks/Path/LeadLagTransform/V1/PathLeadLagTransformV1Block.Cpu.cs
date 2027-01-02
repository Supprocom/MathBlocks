
namespace Supprocom.MathBlocks;

internal static partial class MathBlockPath
{
    /// <summary>Computes the <c>path.lead-lag-transform@1</c> mathematical operation.</summary>
    public static MathBlockMatrix LeadLagTransform(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (values.Count == MathBlockSampleSizes.Single)
            return new MathBlockMatrix(1, 2, [values[0], values[0]]);
        var result = new float[(2 * values.Count - 1) * 2];
        var row = 0;
        result[0] = values[0];
        result[1] = values[0];
        for (var index = 1; index < values.Count; index++)
        {
            row++;
            result[row * 2] = values[index];
            result[row * 2 + 1] = values[index - 1];
            row++;
            result[row * 2] = values[index];
            result[row * 2 + 1] = values[index];
        }

        return new MathBlockMatrix(MathBlockSampleSizes.Pair * values.Count - MathBlockSampleSizes.Single, MathBlockSampleSizes.Pair, result, true);
    }
}
