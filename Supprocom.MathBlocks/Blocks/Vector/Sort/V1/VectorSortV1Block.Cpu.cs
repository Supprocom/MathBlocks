namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    // The longest column whose sorted copy is allocated on the stack (one quarter OS guard page of floats); longer columns use the heap with identical results.
    internal static readonly int MaximumStackSortElements = Environment.SystemPageSize / (MathBlockSampleSizes.Pair * MathBlockSampleSizes.Pair * sizeof(float));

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
