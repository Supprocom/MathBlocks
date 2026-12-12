namespace Supprocom.MathBlocks;

public static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.rank@1</c> mathematical operation.</summary>
    public static float[] Rank(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        var result = new float[count];
        if (count == 0)
            return result;
        if (MathBlockSpans.TryGet(values, out var span))
        {
            RankSpan(span, result);
            return result;
        }

        var copy = count <= 256 ? stackalloc float[count] : new float[count];
        for (var index = 0; index < count; index++)
            copy[index] = values[index];
        RankSpan(copy, result);
        return result;
    }

    internal static void RankSpan(ReadOnlySpan<float> values, Span<float> destination)
    {
        var count = values.Length;
        if (count == 0)
            return;
        if (count <= 256)
        {
            Span<int> indices = stackalloc int[count];
            Span<int> work = stackalloc int[count];
            RankWithScratch(values, indices, work, destination);
            return;
        }

        RankWithScratch(
            values,
            MathBlockWindowScratch.Indices(count)[..count],
            MathBlockWindowScratch.IndexWork(count)[..count],
            destination);
    }

    internal static void RankWithScratch(
        ReadOnlySpan<float> values,
        Span<int> indices,
        Span<int> work,
        Span<float> destination)
    {
        var count = values.Length;
        MathBlockCollectionPrimitives.StableSortIndices(values, indices, work);
        var start = 0;
        while (start < count)
        {
            var startValue = values[indices[start]];
            var end = start + 1;
            while (end < count && values[indices[end]] == startValue)
                end++;
            var averageRank = start + ((end - start + 1f) / 2f);
            for (var index = start; index < end; index++)
                destination[indices[index]] = averageRank;
            start = end;
        }
    }
}
