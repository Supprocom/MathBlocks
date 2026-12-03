namespace Supprocom.MathBlocks;

// The kernel of window.statistics.median-absolute-deviation: the median of the window, then the median of
// |v - median| taken in window order, each through the sort and pick the public Quantile uses.
internal sealed class MathBlockWindowMedianAbsoluteDeviationKernel : MathBlockWindowSliceKernel
{
    [ThreadStatic]
    private static float[]? sorted;

    [ThreadStatic]
    private static float[]? scratch;

    [ThreadStatic]
    private static float[]? deviations;

    protected override float Evaluate(ReadOnlySpan<float> window)
    {
        var buffer = MathBlockWindowScratch.Exact(ref sorted, window.Length);
        var work = MathBlockWindowScratch.Exact(ref scratch, window.Length);
        MathBlockVectorMath.SortInto(window, buffer, work);
        var median = MathBlockVectorMath.QuantileOfSorted(buffer, 0.5f);
        var absolute = MathBlockWindowScratch.Exact(ref deviations, window.Length);
        for (var index = 0; index < window.Length; index++)
            absolute[index] = Math.Abs(window[index] - median);
        MathBlockVectorMath.SortInto(absolute, buffer, work);
        return MathBlockVectorMath.QuantileOfSorted(buffer, 0.5f);
    }
}
