namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    [ThreadStatic]
    private static int[]? rankIndicesScratch;

    [ThreadStatic]
    private static int[]? rankWorkScratch;

    // UGG override: UGG7001
    // Why: up to this many values the working array is on the stack, above it per thread; the ranks are the same.
    private const int StackedRanks = 256;

    /// <summary>Computes the <c>vector.rank@1</c> mathematical operation.</summary>
    public static float[] Rank(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var span = MathBlockSpans.AsSpan(values);
        var result = new float[span.Length];
        RankSpan(span, result);
        return result;
    }

    internal static void RankSpan(ReadOnlySpan<float> values, Span<float> destination)
    {
        var count = values.Length;
        if (count == 0)
            return;
        if (count <= StackedRanks)
        {
            Span<int> stackIndices = stackalloc int[count];
            Span<int> stackWork = stackalloc int[count];
            RankWithScratch(values, stackIndices, stackWork, destination);
            return;
        }

        if (rankIndicesScratch is null || rankIndicesScratch.Length < count)
            rankIndicesScratch = new int[count];
        if (rankWorkScratch is null || rankWorkScratch.Length < count)
            rankWorkScratch = new int[count];
        RankWithScratch(values, rankIndicesScratch.AsSpan(0, count), rankWorkScratch.AsSpan(0, count), destination);
    }

    private static void RankWithScratch(
        ReadOnlySpan<float> values,
        Span<int> indexed,
        Span<int> work,
        Span<float> destination)
    {
        MathBlockCollectionPrimitives.StableSortIndices(values, indexed, work);
        var start = 0;
        while (start < indexed.Length)
        {
            var end = start + 1;
            while (end < indexed.Length && values[indexed[end]] == values[indexed[start]])
                end++;
            var averageRank = (start + 1f + end) / 2f;
            for (var index = start; index < end; index++)
                destination[indexed[index]] = averageRank;
            start = end;
        }
    }
}
