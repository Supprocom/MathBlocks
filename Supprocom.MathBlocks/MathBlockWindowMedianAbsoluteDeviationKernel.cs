using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.median-absolute-deviation: maintains an index-stable sliding sorted copy of the
// window, evaluates the window median from that sorted span, and selects the median of |v - median| in O(width) by
// merging the two already-monotone halves |sorted[left] - median| (left descending from split - 1) and
// |sorted[right] - median| (right ascending from split), matching the two-sort reference bit for bit.
internal sealed class MathBlockWindowMedianAbsoluteDeviationKernel : MathBlockWindowKernel
{
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var series = inputs[0].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        if (count < width)
            return;

        var sorted = MathBlockWindowScratch.Sorted(width);
        var work = MathBlockWindowScratch.SortWork(width);
        MathBlockVectorMath.SortInto(series[..width], sorted, work);

        var writeValues = !values.IsEmpty;
        var writeValid = !valid.IsEmpty;
        var firstResult = EvaluateFromSorted(sorted);
        var firstFinite = Math.IsFinite(firstResult);
        if (writeValues)
            values[width - 1] = firstFinite ? firstResult : fill;
        if (writeValid)
            valid[width - 1] = firstFinite;

        for (var end = width; end < count; end++)
        {
            MathBlockWindowScratch.SlideSorted(sorted, series[end - width], series[end]);
            var result = EvaluateFromSorted(sorted);
            var finite = Math.IsFinite(result);
            if (writeValues)
                values[end] = finite ? result : fill;
            if (writeValid)
                valid[end] = finite;
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private static float EvaluateFromSorted(ReadOnlySpan<float> sorted)
    {
        var width = sorted.Length;
        var median = MathBlockVectorMath.QuantileOfSorted(sorted, 0.5f);
        if (width == 1)
            return Math.Abs(sorted[0] - median);

        var position = 0.5f * (width - 1);
        var lowerRank = (int)Math.Floor(position);
        var upperRank = (int)Math.Ceiling(position);
        var weight = position - lowerRank;

        var split = width >> 1;
        while (split > 0 && sorted[split - 1] > median)
            split--;
        while (split < width && sorted[split] < median)
            split++;

        var left = split - 1;
        var right = split;
        var leftDeviation = left >= 0 ? Math.Abs(sorted[left] - median) : Math.PositiveInfinity;
        var rightDeviation = right < width ? Math.Abs(sorted[right] - median) : Math.PositiveInfinity;
        var lowerValue = 0f;
        var upperValue = 0f;
        for (var rank = 0; rank <= upperRank; rank++)
        {
            float next;
            if (left >= 0 && (right >= width || leftDeviation <= rightDeviation))
            {
                next = leftDeviation;
                left--;
                if (left >= 0)
                    leftDeviation = Math.Abs(sorted[left] - median);
            }
            else
            {
                next = rightDeviation;
                right++;
                if (right < width)
                    rightDeviation = Math.Abs(sorted[right] - median);
            }

            if (rank == lowerRank)
                lowerValue = next;
            if (rank == upperRank)
                upperValue = next;
        }

        return lowerValue * (1f - weight) + upperValue * weight;
    }
}
