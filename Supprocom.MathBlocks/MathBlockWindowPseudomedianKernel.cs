namespace Supprocom.MathBlocks;

// The kernel of window.statistics.pseudomedian: the median of the w * (w + 1) / 2 Walsh averages (v[i] + v[j]) / 2f
// over 0 <= i <= j < w, sorted with the same stable merge sort as MathBlockAdvanced.Pseudomedian without per-row allocations.
internal sealed class MathBlockWindowPseudomedianKernel : MathBlockWindowSliceKernel
{
    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var count = checked((int)((long)window.Length * (window.Length + 1L) / 2L));
        var averages = MathBlockWindowScratch.Pairs(count)[..count];
        var work = MathBlockWindowScratch.PairWork(count)[..count];
        var position = 0;
        for (var left = 0; left < window.Length; left++)
        {
            var leftValue = window[left];
            for (var right = left; right < window.Length; right++)
                averages[position++] = (leftValue + window[right]) / 2f;
        }

        MathBlockCollectionPrimitives.StableMergeSort(averages, work, MathBlockCollectionPrimitives.CompareDoubleAscending);
        return MathBlockVectorMath.QuantileOfSorted(averages, 0.5f);
    }
}
