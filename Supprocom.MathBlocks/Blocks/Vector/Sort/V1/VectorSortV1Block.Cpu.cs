namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // UGG override: UGG7001
    // Why: the longest column whose sorted copy is allocated on the stack; longer columns use the heap with identical results.
    internal const int MaximumStackSortElements = 256;

    // The values in ascending order, written to sorted; spare holds at least as many.
    internal static void SortInto(IReadOnlyList<float> values, Span<float> sorted, Span<float> spare)
    {
        for (var index = 0; index < sorted.Length; index++)
            sorted[index] = values[index];
        MathBlockCollectionPrimitives.StableMergeSort(sorted, spare, MathBlockCollectionPrimitives.CompareDoubleAscending);
    }

    /// <summary>Computes the <c>vector.sort@1</c> mathematical operation.</summary>
    public static float[] Sort(IReadOnlyList<float> values) =>
        MathBlockCollectionPrimitives.SortedCopy(
            values,
            MathBlockCollectionPrimitives.CompareDoubleAscending);
}
