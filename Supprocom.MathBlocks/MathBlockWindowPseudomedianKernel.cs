namespace Supprocom.MathBlocks;

// The kernel of window.statistics.pseudomedian: the rows of the order-statistic windows, each value from a few order statistics
// of its window (MathBlockPseudomedian), the same core as the device.
internal sealed class MathBlockWindowPseudomedianKernel : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid) =>
        MathBlockOrderRows.Window(
            MathBlockOrderStatistic.Pseudomedian, inputs[0].AsVector().Span, count, width, 0.5f, fill, values, valid);
}
