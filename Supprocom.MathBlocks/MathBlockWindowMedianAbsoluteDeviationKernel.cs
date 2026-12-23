namespace Supprocom.MathBlocks;

// The kernel of window.statistics.median-absolute-deviation.
internal sealed class MathBlockWindowMedianAbsoluteDeviationKernel : MathBlockWindowKernel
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
            MathBlockOrderStatistic.MedianAbsoluteDeviation, inputs[0].AsVector().Span, count, width, 0.5f, fill, values, valid);
}
