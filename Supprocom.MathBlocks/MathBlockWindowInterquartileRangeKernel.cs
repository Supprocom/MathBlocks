using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.interquartile-range: Quantile(v, 0.75) - Quantile(v, 0.25) over an index-stable
// sliding sorted window buffer, producing the exact bits of StableMergeSort on every window in O(width) per row.
internal sealed class MathBlockWindowInterquartileRangeKernel : MathBlockWindowKernel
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
        var firstResult = MathBlockVectorMath.QuantileOfSorted(sorted, 0.75f) - MathBlockVectorMath.QuantileOfSorted(sorted, 0.25f);
        var firstFinite = Math.IsFinite(firstResult);
        if (writeValues)
            values[width - 1] = firstFinite ? firstResult : fill;
        if (writeValid)
            valid[width - 1] = firstFinite;

        for (var end = width; end < count; end++)
        {
            MathBlockWindowScratch.SlideSorted(sorted, series[end - width], series[end]);
            var result = MathBlockVectorMath.QuantileOfSorted(sorted, 0.75f) - MathBlockVectorMath.QuantileOfSorted(sorted, 0.25f);
            var finite = Math.IsFinite(result);
            if (writeValues)
                values[end] = finite ? result : fill;
            if (writeValid)
                valid[end] = finite;
        }
    }
}
