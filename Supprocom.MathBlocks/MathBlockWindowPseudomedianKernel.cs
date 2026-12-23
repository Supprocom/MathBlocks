namespace Supprocom.MathBlocks;

// The kernel of window.statistics.pseudomedian: the window is kept sorted while it slides, and MathBlockPseudomedian finds
// the median of the pair averages from it by counting, the same core as the device.
internal sealed unsafe class MathBlockWindowPseudomedianKernel : MathBlockWindowKernel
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
        var series = inputs[0].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var sorted = MathBlockWindowScratch.Sorted(width);
        for (var index = 0; index < width; index++)
            sorted[index] = series[index] + 0.0f;
        sorted.Sort();
        fixed (float* window = sorted)
        {
            for (var end = width - 1; end < count; end++)
            {
                if (end >= width)
                    MathBlockPseudomedian.Slide(window, width, series[end - width], series[end]);
                MathBlockWindowSliceKernel.StoreRow(end, MathBlockPseudomedian.Value(window, width), fill, values, valid);
            }
        }
    }
}
