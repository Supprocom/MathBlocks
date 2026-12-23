using System.Buffers;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.spearman-correlation. The window's members stay in a ring of width slots with twice their
// average ranks, 2 * less + equal + 1, a whole number. A row that replaces the oldest one changes every member's doubled rank by
// 2 * (new < member) + (new == member) - 2 * (old < member) - (old == member) and counts its own less and equal members in the
// same pass, which also sums the products of the centred doubled ranks, rank - (width + 1). An empty slot holds NaN, which
// compares false with everything, so the first rows run the same pass. The sums are whole numbers: the value is
// Pearson's on the ranks, each sum rounded once, the bits of the 32-bit accumulation for every width up to 369.
internal sealed class MathBlockWindowSpearmanCorrelationKernel : MathBlockWindowKernel
{
    private const int ExactSlots = 4096;

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = inputs[0].AsVector().Span;
        var second = inputs[1].AsVector().Span;
        var lanes = Vector<float>.Count;
        var slots = checked((width + lanes - 1) / lanes * lanes);
        var ring = ArrayPool<float>.Shared.Rent(checked(2 * slots));
        var ranks = ArrayPool<int>.Shared.Rent(checked(2 * slots));
        ring.AsSpan(0, 2 * slots).Fill(float.NaN);
        ranks.AsSpan(0, 2 * slots).Clear();
        ref var x = ref MemoryMarshal.GetArrayDataReference(ring);
        ref var y = ref Unsafe.Add(ref x, slots);
        ref var xRank = ref MemoryMarshal.GetArrayDataReference(ranks);
        ref var yRank = ref Unsafe.Add(ref xRank, slots);
        var center = new Vector<int>(width + 1);
        var slot = 0;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var row = 0; row < count; row++)
        {
            var xOld = Unsafe.Add(ref x, slot);
            var yOld = Unsafe.Add(ref y, slot);
            Unsafe.Add(ref x, slot) = first[row];
            Unsafe.Add(ref y, slot) = second[row];
            var pass = Pass(ref x, ref xRank, slots, center, first[row], second[row], xOld, yOld);

            // The new member's slot went through the pass with the rank of the member it replaced: its own goes in its place.
            long xStale = Unsafe.Add(ref xRank, slot) - (width + 1);
            long yStale = Unsafe.Add(ref yRank, slot) - (width + 1);
            var xFresh = (2 * pass.XLess) + pass.XEqual + 1;
            var yFresh = (2 * pass.YLess) + pass.YEqual + 1;
            Unsafe.Add(ref xRank, slot) = xFresh;
            Unsafe.Add(ref yRank, slot) = yFresh;
            slot = slot + 1 == width ? 0 : slot + 1;
            if (row < width - 1)
                continue;
            long xCentred = xFresh - (width + 1);
            long yCentred = yFresh - (width + 1);
            var covariance = (float)(pass.Xy - (xStale * yStale) + (xCentred * yCentred)) * 0.25f / width;
            var leftVariance = (float)(pass.Xx - (xStale * xStale) + (xCentred * xCentred)) * 0.25f / width;
            var rightVariance = (float)(pass.Yy - (yStale * yStale) + (yCentred * yCentred)) * 0.25f / width;
            var value = covariance / (Math.Sqrt(leftVariance) * Math.Sqrt(rightVariance));
            MathBlockWindowSliceKernel.StoreRow(row, value, fill, values, valid);
        }

        ArrayPool<float>.Shared.Return(ring);
        ArrayPool<int>.Shared.Return(ranks);
    }

    // One pass over the ring for the row that replaces the oldest one: every member's doubled rank follows, and the pass counts the
    // members below and equal to the new ones and sums the products of the centred doubled ranks. The y ring and its ranks lie
    // slots elements after those of x.
    [MethodImpl(MethodImplOptions.AggressiveInlining | MethodImplOptions.AggressiveOptimization)]
    private static RowPass Pass(
        ref float x,
        ref int xRank,
        int slots,
        Vector<int> center,
        float xEntering,
        float yEntering,
        float xLeaving,
        float yLeaving)
    {
        ref var y = ref Unsafe.Add(ref x, slots);
        ref var yRank = ref Unsafe.Add(ref xRank, slots);
        var lanes = Vector<float>.Count;
        var xNew = new Vector<float>(xEntering);
        var yNew = new Vector<float>(yEntering);
        var xOld = new Vector<float>(xLeaving);
        var yOld = new Vector<float>(yLeaving);
        var xLess = Vector<int>.Zero;
        var yLess = Vector<int>.Zero;
        var xEqual = Vector<int>.Zero;
        var yEqual = Vector<int>.Zero;
        long xySum = 0;
        long xxSum = 0;
        long yySum = 0;
        var xy = Vector<double>.Zero;
        var xx = Vector<double>.Zero;
        var yy = Vector<double>.Zero;
        for (var index = 0; index < slots; index += lanes)
        {
            var xs = Load(ref x, index);
            var ys = Load(ref y, index);
            var xr = Load(ref xRank, index);
            var yr = Load(ref yRank, index);
            // A true comparison is -1.
            var above = Vector.LessThan(xNew, xs);
            var same = Vector.Equals(xNew, xs);
            var oldAbove = Vector.LessThan(xOld, xs);
            xr += oldAbove + oldAbove + Vector.Equals(xOld, xs) - above - above - same;
            xLess -= Vector.LessThan(xs, xNew);
            xEqual -= same;
            above = Vector.LessThan(yNew, ys);
            same = Vector.Equals(yNew, ys);
            oldAbove = Vector.LessThan(yOld, ys);
            yr += oldAbove + oldAbove + Vector.Equals(yOld, ys) - above - above - same;
            yLess -= Vector.LessThan(ys, yNew);
            yEqual -= same;
            Store(ref xRank, index, xr);
            Store(ref yRank, index, yr);
            var occupied = Vector.Equals(xs, xs);
            Vector.Widen(Vector.ConvertToSingle((xr - center) & occupied), out var xLow, out var xHigh);
            Vector.Widen(Vector.ConvertToSingle((yr - center) & occupied), out var yLow, out var yHigh);
            xy += (xLow * yLow) + (xHigh * yHigh);
            xx += (xLow * xLow) + (xHigh * xHigh);
            yy += (yLow * yLow) + (yHigh * yHigh);
            // The products of this many slots are exact in double below a width of a million; the whole sums are in long.
            if ((index + lanes) % ExactSlots == 0 || index + lanes == slots)
            {
                xySum += (long)Vector.Sum(xy);
                xxSum += (long)Vector.Sum(xx);
                yySum += (long)Vector.Sum(yy);
                xy = Vector<double>.Zero;
                xx = Vector<double>.Zero;
                yy = Vector<double>.Zero;
            }
        }
        return new RowPass(Vector.Sum(xLess), Vector.Sum(xEqual), Vector.Sum(yLess), Vector.Sum(yEqual), xySum, xxSum, yySum);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector<T> Load<T>(ref T start, int index) => Unsafe.ReadUnaligned<Vector<T>>(ref Unsafe.As<T, byte>(ref Unsafe.Add(ref start, index)));

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void Store<T>(ref T start, int index, Vector<T> value) => Unsafe.WriteUnaligned(ref Unsafe.As<T, byte>(ref Unsafe.Add(ref start, index)), value);

    [StructLayout(LayoutKind.Auto)]
    private readonly record struct RowPass(int XLess, int XEqual, int YLess, int YEqual, long Xy, long Xx, long Yy);
}
