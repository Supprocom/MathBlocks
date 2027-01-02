namespace Supprocom.MathBlocks;

internal static partial class MathBlockGraphMath
{
    /// <summary>Computes the <c>graph.triangle-count@1</c> mathematical operation.</summary>
    /// <remarks>Time and memory depend on the edges, not on the vertex count. The count is exact in 64 bits and returned rounded to the nearest float.</remarks>
    public static float TriangleCount(MathBlockGraph graph)
    {
        ArgumentNullException.ThrowIfNull(graph);
        var pairs = ConnectedPairs(graph);
        var ids = EndpointsOf(pairs);
        var sources = new int[pairs.Length];
        var targets = new int[pairs.Length];
        var degrees = new int[ids.Length];
        for (var index = 0; index < pairs.Length; index++)
        {
            sources[index] = Array.BinarySearch(ids, (int)(pairs[index] >> 32));
            targets[index] = Array.BinarySearch(ids, (int)pairs[index]);
            degrees[sources[index]]++;
            degrees[targets[index]]++;
        }

        // Each edge points from the vertex with fewer neighbours to the one with more, a tie from the lower to the higher.
        var start = new int[ids.Length + 1];
        for (var index = 0; index < pairs.Length; index++)
        {
            if (degrees[sources[index]] > degrees[targets[index]])
                (sources[index], targets[index]) = (targets[index], sources[index]);
            start[sources[index] + 1]++;
        }

        for (var vertex = 0; vertex < ids.Length; vertex++)
            start[vertex + 1] += start[vertex];
        // The pairs are sorted, so every list is filled in ascending order.
        var neighbours = new int[pairs.Length];
        // The degrees have been read; their array now counts the neighbours filled in.
        for (var vertex = 0; vertex < degrees.Length; vertex++)
            degrees[vertex] = 0;
        for (var index = 0; index < pairs.Length; index++)
            neighbours[start[sources[index]] + degrees[sources[index]]++] = targets[index];

        var count = 0L;
        for (var index = 0; index < pairs.Length; index++)
        {
            var first = sources[index];
            var second = targets[index];
            count += CommonCount(
                neighbours.AsSpan(start[first], start[first + 1] - start[first]),
                neighbours.AsSpan(start[second], start[second + 1] - start[second]));
        }

        return count;
    }

    // Each pair of connected vertices once, without direction, repeats or loops, as (lower << 32) | higher, ascending.
    private static long[] ConnectedPairs(MathBlockGraph graph)
    {
        var pairs = new long[graph.Count];
        var count = 0;
        foreach (var edge in graph)
        {
            if (edge.From != edge.To)
                pairs[count++] = ((long)Math.Min(edge.From, edge.To) << 32) | (uint)Math.Max(edge.From, edge.To);
        }

        Array.Resize(ref pairs, count);
        MathBlockCollectionPrimitives.StableMergeSort(pairs, static (left, right) => left.CompareTo(right));
        var distinct = 0;
        for (var index = 0; index < count; index++)
        {
            if (distinct == 0 || pairs[distinct - 1] != pairs[index])
                pairs[distinct++] = pairs[index];
        }

        Array.Resize(ref pairs, distinct);
        return pairs;
    }

    // The vertices that have an edge, ascending.
    private static int[] EndpointsOf(long[] pairs)
    {
        var ends = new int[checked(pairs.Length * 2)];
        for (var index = 0; index < pairs.Length; index++)
        {
            ends[2 * index] = (int)(pairs[index] >> 32);
            ends[(2 * index) + 1] = (int)pairs[index];
        }

        MathBlockCollectionPrimitives.StableMergeSort(ends, static (left, right) => left.CompareTo(right));
        var distinct = 0;
        for (var index = 0; index < ends.Length; index++)
        {
            if (distinct == 0 || ends[distinct - 1] != ends[index])
                ends[distinct++] = ends[index];
        }

        Array.Resize(ref ends, distinct);
        return ends;
    }

    private static int CommonCount(ReadOnlySpan<int> left, ReadOnlySpan<int> right)
    {
        var count = 0;
        var first = 0;
        var second = 0;
        while (first < left.Length && second < right.Length)
        {
            var difference = left[first].CompareTo(right[second]);
            if (difference == 0)
                count++;
            if (difference <= 0)
                first++;
            if (difference >= 0)
                second++;
        }

        return count;
    }
}
