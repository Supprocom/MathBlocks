namespace Supprocom.MathBlocks;

// The kernel of one window-accurate.* form and its sibling: one run of MathBlockWindowAccurateSum over all rows. The device
// runs the same function, each thread over a stretch of rows.
internal sealed unsafe class MathBlockWindowAccurateKernel(MathBlockWindowAccurateStatistic statistic) : MathBlockWindowKernel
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
        fixed (float* series = inputs[0].AsVector().Span)
        fixed (float* rows = values)
        fixed (bool* flags = valid)
            MathBlockWindowAccurateSum.Run(series, 0, count, width, (int)statistic, rows, (byte*)flags);
        if (values.IsEmpty)
            return;
        for (var row = 0; row < count; row++)
        {
            if (float.IsNaN(values[row]))
                values[row] = fill;
        }
    }
}
