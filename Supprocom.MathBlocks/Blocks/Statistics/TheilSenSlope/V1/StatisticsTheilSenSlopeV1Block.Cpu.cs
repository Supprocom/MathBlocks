namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.theil-sen-slope@1</c> mathematical operation. A second argument that is too short for a pair that is read is refused with an exception.</summary>
    public static float TheilSenSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        if (TryGetSpan(x, out var xSpan) && TryGetSpan(y, out var ySpan))
            return MathBlockWindowTheilSenSlopeKernel.EvaluateSlopes(xSpan, ySpan);

        var count = x.Count;
        // UGG override: UGG7001
        // Why: fewer than two points form no pair, so no pairwise slope exists.
        if (count < 2)
            return float.NaN;
        var capacity = checked((int)((long)count * (count - 1L) / 2L));
        var slopes = MathBlockWindowScratch.Pairs(capacity);
        var slopeCount = 0;
        var hasPositiveZero = false;
        var hasNegativeZero = false;
        for (var first = 0; first < count; first++)
        {
            for (var second = first + 1; second < count; second++)
            {
                var difference = x[second] - x[first];
                // An overflowing difference, rise or slope would divide by an infinity (a zero slope) or put an infinity in the median; the result is not finite.
                if (!Math.IsFinite(difference))
                    return float.NaN;
                if (difference != 0f)
                {
                    var rise = y[second] - y[first];
                    var slope = rise / difference;
                    if (!Math.IsFinite(rise) || !Math.IsFinite(slope))
                        return float.NaN;
                    if (slope == 0f)
                    {
                        if (BitConverter.SingleToInt32Bits(slope) < 0)
                            hasNegativeZero = true;
                        else
                            hasPositiveZero = true;
                    }

                    slopes[slopeCount++] = slope;
                }
            }
        }

        return slopeCount == 0
            ? float.NaN
            : MathBlockWindowTheilSenSlopeKernel.MedianFiniteSlopes(slopes[..slopeCount], hasPositiveZero && hasNegativeZero);
    }

    private static bool TryGetSpan(IReadOnlyList<float> values, out ReadOnlySpan<float> span)
    {
        if (values is MathBlockVector vector)
        {
            span = vector.Span;
            return true;
        }

        if (values is float[] array)
        {
            span = array;
            return true;
        }

        span = default;
        return false;
    }
}
