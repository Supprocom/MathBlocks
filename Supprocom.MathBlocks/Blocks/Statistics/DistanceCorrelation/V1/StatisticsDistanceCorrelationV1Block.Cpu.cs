namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.distance-correlation@1</c> mathematical operation. Inputs whose lengths do not fit are an <see cref="ArgumentException"/>.</summary>
    public static unsafe float DistanceCorrelation(IReadOnlyList<float> left, IReadOnlyList<float> right)
    {
        ArgumentNullException.ThrowIfNull(left);
        ArgumentNullException.ThrowIfNull(right);
        MathBlockGuard.RequireCount(right.Count, left.Count, nameof(right));
        var count = left.Count;
        if (count == 0)
            return float.NaN;
        // UGG override: UGG7001
        // Why: MathBlockColumnDistance.Correlation holds 8 four-byte values a row.
        var state = new uint[8L * count];
        fixed (float* x = MathBlockSpans.AsSpan(left), y = MathBlockSpans.AsSpanSecond(right))
        fixed (uint* held = state)
        {
            var value = MathBlockColumnDistance.Correlation(x, y, count, held);
            // NaN for a value that is not finite.
            return value + MathBlockSortedColumns.Zero(x, count) + MathBlockSortedColumns.Zero(y, count);
        }
    }
}
