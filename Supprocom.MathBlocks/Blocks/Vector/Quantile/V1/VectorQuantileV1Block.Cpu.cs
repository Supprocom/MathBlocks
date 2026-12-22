namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.quantile@1</c> mathematical operation.</summary>
    public static float Quantile(IReadOnlyList<float> values, float probability)
    {
        var sorted = MathBlockCollectionPrimitives.SortedCopy(
            values,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
        return QuantileOfSorted(sorted, probability);
    }

    // The span form of Quantile's sort: copies values into sorted and stable-sorts it with the same comparer. Both
    // spans have the length of values; scratch is the merge sort's work buffer.
    internal static void SortInto(ReadOnlySpan<float> values, Span<float> sorted, Span<float> scratch)
    {
        values.CopyTo(sorted);
        MathBlockCollectionPrimitives.StableMergeSort(
            sorted,
            scratch,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
    }

    // The pick of Quantile from values already sorted ascending.
    internal static float QuantileOfSorted(ReadOnlySpan<float> sorted, float probability)
    {
        if (sorted.Length == MathBlockSampleSizes.Single)
            return sorted[0];
        var position = probability * (sorted.Length - 1);
        var lower = (int)Math.Floor(position);
        var upper = (int)Math.Ceiling(position);
        var weight = position - lower;
        return sorted[lower] * (1f - weight) + sorted[upper] * weight;
    }
}
