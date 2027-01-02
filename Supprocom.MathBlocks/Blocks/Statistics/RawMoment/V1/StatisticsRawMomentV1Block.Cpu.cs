
namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.raw-moment@1</c> mathematical operation.</summary>
    public static float RawMoment(IReadOnlyList<float> values, int order)
    {
        ArgumentNullException.ThrowIfNull(values);
        var bases = MathBlockWindowScratch.Products(values.Count)[..values.Count];
        for (var index = 0; index < bases.Length; index++)
            bases[index] = values[index];
        return MathBlockSingleElementaryVector.PowerSum(bases, order) / values.Count;
    }
}
