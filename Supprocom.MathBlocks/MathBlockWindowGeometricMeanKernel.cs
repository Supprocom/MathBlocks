using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.vector.geometric-mean: evaluates MathBlockScalar.NaturalLogarithm once per series element into
// a 2 * width mirrored thread-static ring so ring.Slice(slot, width) holds the window's logarithms in exact left-to-right
// window order, then evaluates Exponential(SumSpan(...) / count) with the exact bits of MathBlockVectorMath.GeometricMean.
// The masked form runs the same rows: see MathBlockWindowPresentKernel.
internal sealed class MathBlockWindowGeometricMeanKernel : MathBlockWindowPresentKernel
{
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    protected override void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var count = series.Length;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var ring = MathBlockWindowScratch.Logarithms(checked(width * 2));
        // UGG override: UGG7001
        // Why: preload the first width - 1 rows so the main loop starts at the first complete window.
        for (var row = 0; row < width - 1; row++)
        {
            var initialLog = Term(series, present, row);
            ring[row] = initialLog;
            ring[row + width] = initialLog;
        }

        // UGG override: UGG7001
        // Why: a window of width 1 wraps immediately to slot 0 instead of width - 1.
        var slot = width == 1 ? 0 : width - 1;
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        for (var end = width - 1; end < count; end++)
        {
            var currentLog = Term(series, present, end);
            ring[slot] = currentLog;
            ring[slot + width] = currentLog;
            slot++;
            if (slot == width)
                slot = 0;
            var rows = slots.Next(end);
            var result = rows != 0
                ? MathBlockScalar.Exponential(MathBlockVectorMath.SumSpan(ring.Slice(slot, width)) / rows)
                : float.NaN;
            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    // An absent row's term is 0, which leaves the sum as it is.
    private static float Term(ReadOnlySpan<float> series, ReadOnlySpan<int> present, int row) =>
        present.IsEmpty || present[row] != 0 ? MathBlockScalar.NaturalLogarithm(series[row]) : 0f;
}
