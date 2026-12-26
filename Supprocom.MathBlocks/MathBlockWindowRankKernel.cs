namespace Supprocom.MathBlocks;

// The kernel of window.vector.rank (LastRow lift): the average 1-based rank of the window's last value, with the counts and the
// arithmetic of MathBlockVectorMath.Rank, taken from the window's set of ranks (MathBlockOrderStatistic.LastRank).
internal sealed class MathBlockWindowRankKernel : MathBlockWindowKernel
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
            MathBlockOrderStatistic.Rank, inputs[0].AsVector().Span, count, width, 0.5f, fill, values, valid);
}
