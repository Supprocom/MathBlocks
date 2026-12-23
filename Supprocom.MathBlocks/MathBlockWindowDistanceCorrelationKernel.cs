namespace Supprocom.MathBlocks;

// The kernel of window.statistics.distance-correlation: MathBlockDistanceWindow, which the device runs too, slid over
// the series. A masked window is one call with its gathered values as the series.
internal sealed class MathBlockWindowDistanceCorrelationKernel : MathBlockWindowKernel
{
    internal override unsafe void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var sums = new uint[2 * width];
        var totals = stackalloc long[MathBlockDistanceWindow.Totals];
        totals[0] = 0L;
        var bits = MathBlockDistanceWindow.Bits(width);
        fixed (float* x = inputs[0].AsVector().Span, y = inputs[1].AsVector().Span)
        fixed (uint* rowSums = sums)
        {
            for (var end = width - 1; end < count; end++)
            {
                var value = 0f;
                var computed = MathBlockDistanceWindow.Row(x, y, end, width, bits, totals, rowSums, &value);
                if (!values.IsEmpty)
                    values[end] = computed ? value : fill;
                if (!valid.IsEmpty)
                    valid[end] = computed;
            }
        }
    }
}
