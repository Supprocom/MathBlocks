using System.Buffers;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.spearman-correlation. The window's members stay in a ring of width slots with twice their
// average ranks, 2 * less + equal + 1, a whole number. A row that replaces the oldest one changes every member's doubled rank by
// 2 * (new < member) + (new == member) - 2 * (old < member) - (old == member) and counts its own less and equal members in the
// same pass, which also sums the products of the centred doubled ranks, rank - (width + 1). An empty slot holds NaN, which
// compares false with everything, so the first rows run the same pass. The sums are whole numbers: the value is
// Pearson's on the ranks, each sum rounded once, the bits of the 32-bit accumulation for every width up to 369.
internal sealed class MathBlockWindowSpearmanCorrelationKernel : MathBlockWindowKernel
{
    // UGG override: UGG7001
    // Why: flush interval in slots so partial double sums stay exact before folding into 128-bit integer totals.
    private const int ExactSlots = 512;

    // UGG override: UGG7001
    // Why: up to 2^22, ExactSlots squared centred doubled ranks fit in double's 53-bit significand before folding into Int128.
    private const int ExactDoubleWidth = 4_194_304;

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
        var exactDouble = width <= ExactDoubleWidth;

        var lanes = Vector256<float>.Count;
        var slots = checked((width + lanes - 1) / lanes * lanes);
        var ring = ArrayPool<float>.Shared.Rent(checked(2 * slots));
        var ranks = ArrayPool<int>.Shared.Rent(checked(2 * slots));
        ring.AsSpan(0, 2 * slots).Fill(float.NaN);
        ranks.AsSpan(0, 2 * slots).Clear();
        ref var x = ref MemoryMarshal.GetArrayDataReference(ring);
        ref var y = ref Unsafe.Add(ref x, slots);
        ref var xRank = ref MemoryMarshal.GetArrayDataReference(ranks);
        ref var yRank = ref Unsafe.Add(ref xRank, slots);
        var center = Vector256.Create(width + 1);
        var slot = 0;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var row = 0; row < count; row++)
        {
            var xOld = Unsafe.Add(ref x, slot);
            var yOld = Unsafe.Add(ref y, slot);
            Unsafe.Add(ref x, slot) = first[row];
            Unsafe.Add(ref y, slot) = second[row];
            var pass = Pass(ref x, ref xRank, slots, center, first[row], second[row], xOld, yOld, exactDouble);

            // The new member's slot went through the pass with the rank of the member it replaced: its own goes in its place.
            long xStale = Unsafe.Add(ref xRank, slot) - (width + 1);
            long yStale = Unsafe.Add(ref yRank, slot) - (width + 1);
            var xFresh = (2 * pass.XLess) + pass.XEqual + 1;
            var yFresh = (2 * pass.YLess) + pass.YEqual + 1;
            Unsafe.Add(ref xRank, slot) = xFresh;
            Unsafe.Add(ref yRank, slot) = yFresh;
            slot = slot + 1 == width ? 0 : slot + 1;
            // UGG override: UGG7001
            // Why: the first full window ends at row width - 1, so earlier rows only fill the ring.
            if (row < width - 1)
                continue;
            long xCentred = xFresh - (width + 1);
            long yCentred = yFresh - (width + 1);
            var covariance = (float)(pass.Xy - ((Int128)xStale * yStale) + ((Int128)xCentred * yCentred)) * 0.25f / width;
            var leftVariance = (float)(pass.Xx - ((Int128)xStale * xStale) + ((Int128)xCentred * xCentred)) * 0.25f / width;
            var rightVariance = (float)(pass.Yy - ((Int128)yStale * yStale) + ((Int128)yCentred * yCentred)) * 0.25f / width;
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
        Vector256<int> center,
        float xEntering,
        float yEntering,
        float xLeaving,
        float yLeaving,
        bool exactDouble)
    {
        ref var y = ref Unsafe.Add(ref x, slots);
        ref var yRank = ref Unsafe.Add(ref xRank, slots);
        var lanes = Vector256<float>.Count;
        var xNew = Vector256.Create(xEntering);
        var yNew = Vector256.Create(yEntering);
        var xOld = Vector256.Create(xLeaving);
        var yOld = Vector256.Create(yLeaving);
        var xLess = Vector256<int>.Zero;
        var yLess = Vector256<int>.Zero;
        var xEqual = Vector256<int>.Zero;
        var yEqual = Vector256<int>.Zero;
        Int128 xySum = 0;
        Int128 xxSum = 0;
        Int128 yySum = 0;
        var xy = Vector256<double>.Zero;
        var xx = Vector256<double>.Zero;
        var yy = Vector256<double>.Zero;
        for (var index = 0; index < slots; index += lanes)
        {
            var xs = Load(ref x, index);
            var ys = Load(ref y, index);
            var xr = Load(ref xRank, index);
            var yr = Load(ref yRank, index);
            // A true comparison is -1.
            var above = Vector256.LessThan(xNew, xs).AsInt32();
            var same = Vector256.Equals(xNew, xs).AsInt32();
            var oldAbove = Vector256.LessThan(xOld, xs).AsInt32();
            xr += oldAbove + oldAbove + Vector256.Equals(xOld, xs).AsInt32() - above - above - same;
            xLess -= Vector256.LessThan(xs, xNew).AsInt32();
            xEqual -= same;
            above = Vector256.LessThan(yNew, ys).AsInt32();
            same = Vector256.Equals(yNew, ys).AsInt32();
            oldAbove = Vector256.LessThan(yOld, ys).AsInt32();
            yr += oldAbove + oldAbove + Vector256.Equals(yOld, ys).AsInt32() - above - above - same;
            yLess -= Vector256.LessThan(ys, yNew).AsInt32();
            yEqual -= same;
            Store(ref xRank, index, xr);
            Store(ref yRank, index, yr);
            var occupied = Vector256.Equals(xs, xs).AsInt32();
            var centredX = (xr - center) & occupied;
            var centredY = (yr - center) & occupied;
            if (exactDouble)
            {
                var (xLow, xHigh) = Vector256.Widen(Vector256.ConvertToSingle(centredX));
                var (yLow, yHigh) = Vector256.Widen(Vector256.ConvertToSingle(centredY));
                xy += (xLow * yLow) + (xHigh * yHigh);
                xx += (xLow * xLow) + (xHigh * xHigh);
                yy += (yLow * yLow) + (yHigh * yHigh);
                // The products of this many slots are exact in double up to ExactDoubleWidth; the whole sums are in Int128.
                if ((index + lanes) % ExactSlots == 0 || index + lanes == slots)
                {
                    xySum += (long)Vector256.Sum(xy);
                    xxSum += (long)Vector256.Sum(xx);
                    yySum += (long)Vector256.Sum(yy);
                    xy = Vector256<double>.Zero;
                    xx = Vector256<double>.Zero;
                    yy = Vector256<double>.Zero;
                }
            }
            else
            {
                AccumulateWideProducts(centredX, centredY, ref xySum, ref xxSum, ref yySum);
            }
        }
        return new RowPass(Vector256.Sum(xLess), Vector256.Sum(xEqual), Vector256.Sum(yLess), Vector256.Sum(yEqual), xySum, xxSum, yySum);
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void AccumulateWideProducts(
        Vector256<int> centredX,
        Vector256<int> centredY,
        ref Int128 xySum,
        ref Int128 xxSum,
        ref Int128 yySum)
    {
        var (xLow, xHigh) = Vector256.Widen(centredX);
        var (yLow, yHigh) = Vector256.Widen(centredY);
        var xy = (xLow * yLow) + (xHigh * yHigh);
        var xx = (xLow * xLow) + (xHigh * xHigh);
        var yy = (yLow * yLow) + (yHigh * yHigh);
        for (var lane = 0; lane < Vector256<long>.Count; lane++)
        {
            xySum += xy.GetElement(lane);
            xxSum += xx.GetElement(lane);
            yySum += yy.GetElement(lane);
        }
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static Vector256<T> Load<T>(ref T start, int index)
    {
        // UGG override: UGG4002
        // Why: reads one Vector256<T> from the rented float or int ring buffer padded to a multiple of lanes.
        return Unsafe.ReadUnaligned<Vector256<T>>(ref Unsafe.As<T, byte>(ref Unsafe.Add(ref start, index)));
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static void Store<T>(ref T start, int index, Vector256<T> value)
    {
        // UGG override: UGG4002
        // Why: writes one Vector256<T> to the rented float or int ring buffer padded to a multiple of lanes.
        Unsafe.WriteUnaligned(ref Unsafe.As<T, byte>(ref Unsafe.Add(ref start, index)), value);
    }

    [StructLayout(LayoutKind.Auto)]
    private readonly record struct RowPass(int XLess, int XEqual, int YLess, int YEqual, Int128 Xy, Int128 Xx, Int128 Yy);
}
