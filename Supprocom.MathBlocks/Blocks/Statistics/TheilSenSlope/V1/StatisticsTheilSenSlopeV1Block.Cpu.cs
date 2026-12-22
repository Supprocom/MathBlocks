namespace Supprocom.MathBlocks;

public static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.theil-sen-slope@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static float TheilSenSlope(IReadOnlyList<float> x, IReadOnlyList<float> y)
    {
        ArgumentNullException.ThrowIfNull(x);
        ArgumentNullException.ThrowIfNull(y);
        MathBlockGuard.RequireCount(y.Count, x.Count, nameof(y));
        var slopes = new List<float>(x.Count * (x.Count - 1) / 2);
        for (var first = 0; first < x.Count; first++)
        {
            for (var second = first + 1; second < x.Count; second++)
            {
                var difference = x[second] - x[first];
                // An overflowing difference, rise or slope would divide by an infinity (a zero slope) or put an infinity in the median; the result is not finite.
                if (!Math.IsFinite(difference))
                    return Math.NaN;
                if (difference != 0f)
                {
                    var rise = y[second] - y[first];
                    var slope = rise / difference;
                    if (!Math.IsFinite(rise) || !Math.IsFinite(slope))
                        return Math.NaN;
                    slopes.Add(slope);
                }
            }
        }

        return MathBlockVectorMath.Median(slopes);
    }
}
