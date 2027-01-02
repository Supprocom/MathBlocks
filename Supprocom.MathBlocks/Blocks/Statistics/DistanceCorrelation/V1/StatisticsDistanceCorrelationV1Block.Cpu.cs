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
        var a = new ulong[count];
        var b = new ulong[count];
        var u = new uint[count];
        var v = new uint[count];
        var order = new int[count];
        var spare = new int[count];
        fixed (float* x = MathBlockSpans.AsSpan(left), y = MathBlockSpans.AsSpanSecond(right))
        fixed (ulong* aPtr = a, bPtr = b)
        fixed (uint* uPtr = u, vPtr = v)
        fixed (int* orderPtr = order, sparePtr = spare)
        {
            var value = MathBlockColumnDistance.Correlation(x, y, count, aPtr, bPtr, uPtr, vPtr, orderPtr, sparePtr);
            // NaN for a value that is not finite.
            return value + MathBlockSortedColumns.Zero(x, count) + MathBlockSortedColumns.Zero(y, count);
        }
    }
}
