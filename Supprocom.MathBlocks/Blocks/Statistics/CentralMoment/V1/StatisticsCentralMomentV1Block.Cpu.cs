
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.central-moment@1</c> mathematical operation.</summary>
    public static float CentralMoment(IReadOnlyList<float> values, int order)
    {
        ArgumentNullException.ThrowIfNull(values);
        var mean = MathBlockVectorMath.Mean(values);
        var bases = MathBlockWindowScratch.Products(values.Count)[..values.Count];
        for (var index = 0; index < bases.Length; index++)
            bases[index] = values[index] - mean;
        return MathBlockSingleElementaryVector.PowerSum(bases, order) / values.Count;
    }
}
