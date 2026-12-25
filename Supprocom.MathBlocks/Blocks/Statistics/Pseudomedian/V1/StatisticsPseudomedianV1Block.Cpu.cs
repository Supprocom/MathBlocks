
namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.pseudomedian@1</c> mathematical operation.</summary>
    public static float Pseudomedian(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var averages = new List<float>(values.Count * (values.Count + 1) / 2);
        for (var left = 0; left < values.Count; left++)
            for (var right = left; right < values.Count; right++)
                averages.Add((values[left] + values[right]) / 2f);
        // The mean of two middle averages is rounded once; the general median halves each first and can round twice.
        if ((averages.Count & 1) != 0)
            return MathBlockVectorMath.Median(averages);
        var sorted = MathBlockCollectionPrimitives.SortedCopy(averages, MathBlockCollectionPrimitives.CompareDoubleAscending);
        return MathBlockPseudomedian.Middle(sorted[(sorted.Length / 2) - 1], sorted[sorted.Length / 2]);
    }
}
