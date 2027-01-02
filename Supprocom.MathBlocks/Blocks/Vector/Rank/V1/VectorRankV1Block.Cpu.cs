using System.Buffers;

namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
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
        var indices = ArrayPool<int>.Shared.Rent(count);
        var work = ArrayPool<int>.Shared.Rent(count);
        try
        {
            RankWithScratch(values, indices.AsSpan(0, count), work.AsSpan(0, count), destination);
        }
        finally
        {
            ArrayPool<int>.Shared.Return(indices);
            ArrayPool<int>.Shared.Return(work);
        }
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
