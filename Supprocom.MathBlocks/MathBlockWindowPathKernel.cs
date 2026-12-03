namespace Supprocom.MathBlocks;

// The kernel of window.path.maximum-decline, maximum-relative-decline, turning-point-count and zero-crossing-count:
// each window goes through the same span helper as the block. A count becomes the float result by the same int to
// float conversion the block's definition applies.
internal sealed class MathBlockWindowPathKernel(MathBlockWindowPathKernel.Form form) : MathBlockWindowSliceKernel
{
    internal enum Form
    {
        MaximumDecline,
        MaximumRelativeDecline,
        TurningPointCount,
        ZeroCrossingCount
    }

    protected override float Evaluate(ReadOnlySpan<float> window) => form switch
    {
        Form.MaximumDecline => MathBlockPath.MaximumDeclineSpan(window),
        Form.MaximumRelativeDecline => MathBlockPath.MaximumRelativeDeclineSpan(window),
        Form.TurningPointCount => MathBlockPath.TurningPointCountSpan(window),
        _ => MathBlockPath.ZeroCrossingCountSpan(window)
    };
}
