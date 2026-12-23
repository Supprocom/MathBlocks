namespace Supprocom.MathBlocks;

// The kernel of window.statistics.theil-sen-slope: MathBlockTheilSen keeps the window in residual order and slides it from
// row to row, the same core as the device.
internal sealed unsafe class MathBlockWindowTheilSenSlopeKernel : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = inputs[0].AsVector().Span;
        var second = inputs[1].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var state = MathBlockWindowScratch.Order((int)MathBlockTheilSen.StateWords(width));
        // The buffer is reused: it holds no window yet.
        state[0] = 0L;
        fixed (float* x = first)
        fixed (float* y = second)
        fixed (long* kept = state)
        {
            for (var end = width - 1; end < count; end++)
            {
                var result = 0.0f;
                var computed = MathBlockTheilSen.Row(x, y, end, width, kept, &result);
                MathBlockWindowSliceKernel.StoreRow(end, computed ? result : float.NaN, fill, values, valid);
            }
        }
    }
}
