namespace Supprocom.MathBlocks;

internal static partial class MathBlockVectorMath
{
    /// <summary>Computes the <c>vector.quantile@1</c> mathematical operation.</summary>
    public static float Quantile(IReadOnlyList<float> values, float probability)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        if (count == 0)
            return QuantileOfSorted(ReadOnlySpan<float>.Empty, probability);
        if (count == MathBlockSampleSizes.Single)
            return values[0];
        if (count == MathBlockSampleSizes.Pair)
            return QuantileOfPair(values[0], values[1], probability);
        if (TryGetSpan(values, out var span))
            return QuantileOf(span, probability);

        var buffer = MathBlockWindowScratch.OrderValues(count);
        for (var index = 0; index < count; index++)
            buffer[index] = values[index];
        return QuantileInPlace(buffer, probability, MathBlockWindowScratch.OrderWork(count));
    }

    internal static float QuantileOf(ReadOnlySpan<float> values, float probability)
    {
        var count = values.Length;
        if (count == 0)
            return QuantileOfSorted(values, probability);
        if (count == MathBlockSampleSizes.Single)
            return values[0];
        if (count == MathBlockSampleSizes.Pair)
            return QuantileOfPair(values[0], values[1], probability);

        var buffer = MathBlockWindowScratch.OrderValues(count);
        values.CopyTo(buffer);
        return QuantileInPlace(buffer, probability, MathBlockWindowScratch.OrderWork(count));
    }

    internal static float QuantileInPlace(Span<float> values, float probability, Span<float> scratch)
    {
        var count = values.Length;
        if (count <= MathBlockSampleSizes.Single)
            return QuantileOfSorted(values, probability);
        var position = probability * (count - 1);
        var lower = (int)Math.Floor(position);
        var upper = (int)Math.Ceiling(position);
        if (float.IsNaN(position) || lower < 0 || upper >= count ||
            MathBlockCollectionPrimitives.NeedsStableFloatSort(values, out _))
        {
            MathBlockCollectionPrimitives.SortFloatsAscending(values, scratch);
            return QuantileOfSorted(values, probability);
        }

        MathBlockCollectionPrimitives.SelectFloatRange(values, 0, count - 1, lower, scratch);
        var lowerValue = values[lower];
        var upperValue = upper == lower ? lowerValue : MathBlockCollectionPrimitives.MinimumFloat(values[(lower + 1)..]);
        var weight = position - lower;
        return lowerValue * (1f - weight) + upperValue * weight;
    }

    internal static float MedianInPlace(Span<float> values, Span<float> scratch, bool needsStableSort)
    {
        var count = values.Length;
        if (count <= MathBlockSampleSizes.Single)
            return QuantileOfSorted(values, 0.5f);
        if (needsStableSort)
        {
            MathBlockCollectionPrimitives.SortFloatsAscending(values, scratch);
            return QuantileOfSorted(values, 0.5f);
        }

        var position = 0.5f * (count - 1);
        var lower = (int)Math.Floor(position);
        var upper = (int)Math.Ceiling(position);
        MathBlockCollectionPrimitives.SelectFloatRange(values, 0, count - 1, lower, scratch);
        var lowerValue = values[lower];
        var upperValue = upper == lower ? lowerValue : MathBlockCollectionPrimitives.MinimumFloat(values[(lower + 1)..]);
        var weight = position - lower;
        return lowerValue * (1f - weight) + upperValue * weight;
    }

    internal static bool TryGetSpan(IReadOnlyList<float> values, out ReadOnlySpan<float> span)
    {
        if (values is MathBlockVector vector)
        {
            span = vector.Span;
            return true;
        }

        if (values is float[] array)
        {
            span = array;
            return true;
        }

        span = default;
        return false;
    }

    internal static void CopyToBuffer(IReadOnlyList<float> values, Span<float> destination)
    {
        if (TryGetSpan(values, out var span))
        {
            span.CopyTo(destination);
            return;
        }

        for (var index = 0; index < destination.Length; index++)
            destination[index] = values[index];
    }

    internal static float QuantileOfPair(float first, float second, float probability)
    {
        Span<float> pair = stackalloc float[MathBlockSampleSizes.Pair];
        if (second < first)
        {
            pair[0] = second;
            pair[1] = first;
        }
        else
        {
            pair[0] = first;
            pair[1] = second;
        }

        return QuantileOfSorted(pair, probability);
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
