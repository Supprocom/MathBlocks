namespace Supprocom.MathBlocks;

// The kernel of window.path.maximum-decline, turning-point-count, zero-crossing-count,
// total-variation and quadratic-variation: each window goes through the same span helper as the block. A count
// becomes the float result by the same int to float conversion the block's definition applies.
internal sealed class MathBlockWindowPathKernel(MathBlockWindowPathKernel.Form form) : MathBlockWindowSliceKernel
{
    internal enum Form
    {
        MaximumDecline,
        TurningPointCount,
        ZeroCrossingCount,
        TotalVariation,
        QuadraticVariation
    }

    protected override float Evaluate(ReadOnlySpan<float> window) => form switch
    {
        Form.MaximumDecline => MathBlockPath.MaximumDeclineSpan(window),
        Form.TurningPointCount => MathBlockPath.TurningPointCountSpan(window),
        Form.ZeroCrossingCount => MathBlockPath.ZeroCrossingCountSpan(window),
        Form.TotalVariation => TotalVariationSpan(window),
        _ => QuadraticVariationSpan(window)
    };

    private static float TotalVariationSpan(ReadOnlySpan<float> window)
    {
        var sum = 0f;
        for (var index = 1; index < window.Length; index++)
            sum += Math.Abs(window[index] - window[index - 1]);
        return sum;
    }

    private static float QuadraticVariationSpan(ReadOnlySpan<float> window)
    {
        var sum = 0f;
        for (var index = 1; index < window.Length; index++)
        {
            var change = window[index] - window[index - 1];
            sum += change * change;
        }

        return sum;
    }
}
