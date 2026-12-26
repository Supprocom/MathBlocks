namespace Supprocom.MathBlocks;

// The kernel of one window-accurate.* form and its sibling. The segment states depend on the width, so there is no
// width-independent preparation: each width runs its own pass.
internal sealed class MathBlockWindowAccurateKernel(MathBlockWindowAccurateStatistic statistic) : MathBlockWindowKernel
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
        MathBlockWindowAccurate.Run(inputs[0].AsVector().Span, count, width, statistic, fill, values, valid);
    }
}
