namespace Supprocom.MathBlocks;

internal static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.pseudomedian@2</c> mathematical operation.</summary>
    public static unsafe float Pseudomedian(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var width = values.Count;
        var sorted = MathBlockCollectionPrimitives.SortedCopy(values, MathBlockCollectionPrimitives.CompareDoubleAscending);
        // Without values there is no sample; reading before the start throws as before.
        if (width == 0)
            return sorted[width - 1];
        var count = MathBlockPseudomedian.Count(width);
        Span<float> samples = stackalloc float[MathBlockPseudomedian.Samples];
        for (var index = 0; index < count; index++)
            samples[index] = sorted[MathBlockPseudomedian.Rank(index, count, width)] + 0.0f;
        fixed (float* first = samples)
        fixed (float* data = sorted)
            return MathBlockPseudomedian.Value(first, count, width, data, null, 0, 0, width - 1);
    }
}
