namespace Supprocom.MathBlocks;

// The kernel of window.statistics.interquartile-range: Quantile(v, 0.75) - Quantile(v, 0.25). The direct lift sorts
// the window twice with the same stable sort, so one sort into a reused buffer gives both picks the same bits.
internal sealed class MathBlockWindowInterquartileRangeKernel : MathBlockWindowSliceKernel
{
    [ThreadStatic]
    private static float[]? sorted;

    [ThreadStatic]
    private static float[]? scratch;

    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var buffer = MathBlockWindowScratch.Exact(ref sorted, window.Length);
        MathBlockVectorMath.SortInto(window, buffer, MathBlockWindowScratch.Exact(ref scratch, window.Length));
        return MathBlockVectorMath.QuantileOfSorted(buffer, 0.75f) - MathBlockVectorMath.QuantileOfSorted(buffer, 0.25f);
    }
}
