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
        var memory = new long[checked((int)MathBlockDistanceWindow.MemoryLength(width))];
        var bits = MathBlockDistanceWindow.Bits(width);
        fixed (float* x = inputs[0].AsVector().Span, y = inputs[1].AsVector().Span)
        fixed (long* state = memory)
        {
            for (var end = width - 1; end < count; end++)
            {
                var value = 0f;
                var computed = MathBlockDistanceWindow.Row(x, y, end, width, bits, state, &value);
                if (!values.IsEmpty)
                    values[end] = computed ? value : fill;
                if (!valid.IsEmpty)
                    valid[end] = computed;
            }
        }
    }
}
