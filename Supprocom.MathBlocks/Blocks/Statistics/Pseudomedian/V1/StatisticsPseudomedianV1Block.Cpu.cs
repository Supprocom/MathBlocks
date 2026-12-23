namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.pseudomedian@1</c> mathematical operation.</summary>
    public static unsafe float Pseudomedian(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var width = values.Count;
        var sorted = MathBlockCollectionPrimitives.SortedCopy(values, MathBlockCollectionPrimitives.CompareDoubleAscending);
        var count = MathBlockPseudomedian.Count(width);
        Span<float> samples = stackalloc float[MathBlockPseudomedian.Samples];
        // The largest sample is the largest value; without values there is none, and this read throws.
        samples[count - 1] = sorted[width - 1] + 0.0f;
        for (var index = 0; index < count - 1; index++)
            samples[index] = sorted[MathBlockPseudomedian.Rank(index, count, width)] + 0.0f;
        fixed (float* first = samples)
        fixed (float* data = sorted)
            return MathBlockPseudomedian.Value(first, count, width, data, null, 0, width - 1);
    }
}
