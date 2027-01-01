using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.distance-correlation: the parts of MathBlockDistanceWindow, which the device runs too,
// slid over the series, with four slots a step in Vector128. The last operations of a row are the hardware's here and
// MathBlockSoftDouble's on the device (MathBlockDistanceWindow.Correlation), with the same bits.
// A wider window rounds to coarser steps, at most width / 2^26 of its range, so that every sum keeps its bound at any
// width: an estimate, with the same bits on the device.
internal sealed class MathBlockWindowDistanceCorrelationKernel : MathBlockWindowKernel
{
    // The mark in held[0] that the arrays hold the window of the row before.
    private const long HoldsWindow = 1L;

    // UGG override: UGG7001
    // Why: a held window is a valid flag, two exponents and the running numbers.
    private const int Held = 3 + MathBlockDistanceWindow.Running;

    internal override unsafe void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        // UGG override: UGG7001
        // Why: each holds two arrays of width values: the places q and r, and the row sums a and b.
        var places = new int[2L * width];
        // UGG override: UGG7001
        // Why: as above.
        var sums = new uint[2L * width];
        var held = stackalloc long[Held];
        var totals = stackalloc long[MathBlockDistanceWindow.Totals];
        held[0] = 0L;
        var bits = MathBlockDistanceWindow.Bits(width);
        fixed (float* x = inputs[0].AsVector().Span, y = inputs[1].AsVector().Span)
        fixed (int* q = places)
        fixed (uint* a = sums)
        {
            for (var end = width - 1; end < count; end++)
            {
                var value = 0f;
                var computed = Row(x, y, end, width, bits, held, q, a, totals);
                if (computed)
                {
                    value = Correlation(totals, width);
                    computed = float.IsFinite(value);
                }

                if (!values.IsEmpty)
                    values[end] = computed ? value : fill;
                if (!valid.IsEmpty)
                    valid[end] = computed;
            }
        }
    }

    // The distance correlation of two whole columns of one length: that of the one window of their length, as the device
    // computes it (mathblocks_window_distance_whole). NaN for empty and for constant columns and for a value that is not finite.
    internal static unsafe float Column(ReadOnlySpan<float> first, ReadOnlySpan<float> second)
    {
        var width = first.Length;
        if (width == 0)
            return float.NaN;
        // UGG override: UGG7001
        // Why: each holds two arrays of width values: the places q and r, and the row sums a and b.
        var places = new int[2L * width];
        // UGG override: UGG7001
        // Why: as above.
        var sums = new uint[2L * width];
        var held = stackalloc long[Held];
        var totals = stackalloc long[MathBlockDistanceWindow.Totals];
        held[0] = 0L;
        fixed (float* x = first, y = second)
        fixed (int* q = places)
        fixed (uint* a = sums)
        {
            var value = Row(x, y, width - 1, width, MathBlockDistanceWindow.Bits(width), held, q, a, totals)
                ? Correlation(totals, width)
                : float.NaN;
            return value + MathBlockSortedColumns.Zero(x, width) + MathBlockSortedColumns.Zero(y, width);
        }
    }

    // The window x[end - width + 1 .. end] and y, with bits from MathBlockDistanceWindow.Bits(width). q and a each hold
    // 2 * width values: q those of q and r, a those of a and b. held[0] is 0, or held, q and a hold the window that ended
    // one row earlier. Returns whether the window has distances (a constant series has none), and then gives its totals.
    private static unsafe bool Row(float* x, float* y, int end, int width, int bits, long* held, int* q, uint* a, long* totals)
    {
        var first = end - width + 1;
        // UGG override: UGG7001
        // Why: the lowest and the highest value of both series.
        var extremes = stackalloc float[4];
        Extremes(x, y, first, width, extremes);
        var exponentX = 0;
        var exponentY = 0;
        if (!MathBlockDistanceWindow.Units(extremes, bits, &exponentX, &exponentY))
        {
            held[0] = 0L;
            return false;
        }

        var r = q + width;
        var b = a + width;
        var running = held + 3;
        var pass = stackalloc long[MathBlockDistanceWindow.Accumulators];
        for (var index = 0; index < MathBlockDistanceWindow.Accumulators; index++)
            pass[index] = 0L;
        if (held[0] == HoldsWindow && held[1] == exponentX && held[2] == exponentY)
        {
            var slot = end % width;
            var newX = MathBlockDistanceWindow.Quantise(x[end], exponentX);
            var newY = MathBlockDistanceWindow.Quantise(y[end], exponentY);
            var oldX = MathBlockDistanceWindow.Quantise(x[first - 1], exponentX);
            var oldY = MathBlockDistanceWindow.Quantise(y[first - 1], exponentY);
            var goneA = a[slot];
            var goneB = b[slot];
            MathBlockDistanceWindow.Enter(q, r, a, b, slot, (int)newX, (int)newY, (int)oldX, (int)oldY);
            Slide(q, r, a, b, width, (int)newX, (int)newY, (int)oldX, (int)oldY, pass);
            MathBlockDistanceWindow.Slid(a, b, slot, newX, newY, oldX, oldY, goneA, goneB, pass, running);
        }
        else
        {
            for (var index = 0; index < MathBlockDistanceWindow.Running; index++)
                running[index] = 0L;
            for (var row = first; row <= end; row++)
                MathBlockDistanceWindow.Place(x, y, row, row % width, exponentX, exponentY, q, r, running);
            Build(q, r, a, b, width, pass);
            MathBlockDistanceWindow.Begun(pass, running);
            held[0] = HoldsWindow;
            held[1] = exponentX;
            held[2] = exponentY;
        }

        MathBlockDistanceWindow.Moments(width, running, pass, totals);
        return true;
    }

    // MathBlockDistanceWindow.Extremes over the whole window, four rows a step.
    private static unsafe void Extremes(float* x, float* y, int first, int width, float* extremes)
    {
        var lowX = Vector128.Create(x[first]);
        var highX = lowX;
        var lowY = Vector128.Create(y[first]);
        var highY = lowY;
        var whole = width - (width % Vector128<int>.Count);
        for (var offset = 0; offset < whole; offset += Vector128<float>.Count)
        {
            var valueX = Vector128.Load(x + first + offset);
            var valueY = Vector128.Load(y + first + offset);
            lowX = Vector128.ConditionalSelect(Vector128.LessThan(valueX, lowX), valueX, lowX);
            highX = Vector128.ConditionalSelect(Vector128.GreaterThan(valueX, highX), valueX, highX);
            lowY = Vector128.ConditionalSelect(Vector128.LessThan(valueY, lowY), valueY, lowY);
            highY = Vector128.ConditionalSelect(Vector128.GreaterThan(valueY, highY), valueY, highY);
        }

        // UGG override: UGG7001
        // Why: one thread takes every row.
        MathBlockDistanceWindow.Extremes(x, y, first, whole, 1, width, extremes);
        for (var lane = 0; lane < Vector128<float>.Count; lane++)
        {
            extremes[0] = lowX.GetElement(lane) < extremes[0] ? lowX.GetElement(lane) : extremes[0];
            extremes[1] = highX.GetElement(lane) > extremes[1] ? highX.GetElement(lane) : extremes[1];
            extremes[2] = lowY.GetElement(lane) < extremes[2] ? lowY.GetElement(lane) : extremes[2];
            extremes[3] = highY.GetElement(lane) > extremes[3] ? highY.GetElement(lane) : extremes[3];
        }
    }

    // MathBlockDistanceWindow.Difference of four pairs.
    private static Vector128<uint> Difference(Vector128<int> left, Vector128<int> right)
    {
        var difference = left - right;
        var sign = Vector128.ShiftRightArithmetic(difference, 31);
        return ((difference ^ sign) - sign).AsUInt32();
    }

    // The 64-bit products of four pairs of 32-bit values, added in two pairs.
    private static Vector128<ulong> Multiply(Vector128<uint> left, Vector128<uint> right) =>
        (Vector128.WidenLower(left) * Vector128.WidenLower(right)) + (Vector128.WidenUpper(left) * Vector128.WidenUpper(right));

    // Adds the low and the high halves of the 64-bit products of four pairs of 32-bit values.
    private static void Split(Vector128<uint> left, Vector128<uint> right, ref Vector128<ulong> low, ref Vector128<ulong> high)
    {
        var lower = Vector128.WidenLower(left) * Vector128.WidenLower(right);
        var upper = Vector128.WidenUpper(left) * Vector128.WidenUpper(right);
        var mask = Vector128.Create((ulong)uint.MaxValue);
        low += (lower & mask) + (upper & mask);
        high += Vector128.ShiftRightLogical(lower, 32) + Vector128.ShiftRightLogical(upper, 32);
    }

    // The pass of a slide: MathBlockDistanceWindow.Slot on every slot.
    private static unsafe void Slide(
        int* q, int* r, uint* a, uint* b, int width, int newX, int newY, int oldX, int oldY, long* pass)
    {
        var enterX = Vector128.Create(newX);
        var enterY = Vector128.Create(newY);
        var leaveX = Vector128.Create(oldX);
        var leaveY = Vector128.Create(oldY);
        var sumX = Vector128<uint>.Zero;
        var sumY = Vector128<uint>.Zero;
        var products = Vector128<ulong>.Zero;
        var lowAB = Vector128<ulong>.Zero;
        var lowAA = Vector128<ulong>.Zero;
        var lowBB = Vector128<ulong>.Zero;
        var highAB = Vector128<ulong>.Zero;
        var highAA = Vector128<ulong>.Zero;
        var highBB = Vector128<ulong>.Zero;
        var whole = width - (width % Vector128<int>.Count);
        for (var slot = 0; slot < whole; slot += Vector128<int>.Count)
        {
            var valueX = Vector128.Load(q + slot);
            var valueY = Vector128.Load(r + slot);
            var dx = Difference(valueX, enterX);
            var dy = Difference(valueY, enterY);
            var goneX = Difference(valueX, leaveX);
            var goneY = Difference(valueY, leaveY);
            var sumA = Vector128.Load(a + slot) + dx - goneX;
            var sumB = Vector128.Load(b + slot) + dy - goneY;
            sumA.Store(a + slot);
            sumB.Store(b + slot);
            sumX += dx;
            sumY += dy;
            products += Multiply(dx, dy) - Multiply(goneX, goneY);
            Split(sumA, sumB, ref lowAB, ref highAB);
            Split(sumA, sumA, ref lowAA, ref highAA);
            Split(sumB, sumB, ref lowBB, ref highBB);
        }

        pass[0] = (long)Vector128.Sum(products);
        // The new member's row sums fit 32 bits.
        pass[1] = Vector128.Sum(sumX);
        pass[2] = Vector128.Sum(sumY);
        pass[3] = (long)Vector128.Sum(lowAB);
        pass[4] = (long)Vector128.Sum(lowAA);
        pass[5] = (long)Vector128.Sum(lowBB);
        pass[6] = (long)Vector128.Sum(highAB);
        pass[7] = (long)Vector128.Sum(highAA);
        pass[8] = (long)Vector128.Sum(highBB);
        for (var slot = whole; slot < width; slot++)
            MathBlockDistanceWindow.Slot(q, r, a, b, slot, newX, newY, oldX, oldY, pass);
    }

    // Every member's distances to all members, four a step.
    private static unsafe void Build(int* q, int* r, uint* a, uint* b, int width, long* pass)
    {
        var whole = width - (width % Vector128<int>.Count);
        for (var slot = 0; slot < width; slot++)
        {
            var valueX = Vector128.Create(q[slot]);
            var valueY = Vector128.Create(r[slot]);
            var sumsA = Vector128<uint>.Zero;
            var sumsB = Vector128<uint>.Zero;
            var products = Vector128<ulong>.Zero;
            for (var other = 0; other < whole; other += Vector128<int>.Count)
            {
                var dx = Difference(Vector128.Load(q + other), valueX);
                var dy = Difference(Vector128.Load(r + other), valueY);
                sumsA += dx;
                sumsB += dy;
                products += Multiply(dx, dy);
            }

            var sumA = Vector128.Sum(sumsA);
            var sumB = Vector128.Sum(sumsB);
            var rest = MathBlockDistanceWindow.Distances(q, r, slot, whole, width, &sumA, &sumB);
            MathBlockDistanceWindow.Built(a, b, slot, sumA, sumB, (long)Vector128.Sum(products) + rest, pass);
        }
    }

    // MathBlockDistanceWindow.Correlation in hardware double precision.
    private static unsafe float Correlation(long* totals, int width)
    {
        var square = (double)width * width;
        var twice = 2.0 * width;
        double sa = totals[3];
        double sb = totals[4];
        var covariance = (square * (2.0 * totals[0])) - (twice * Wide(totals[5], totals[6])) + (sa * sb);
        var varianceX = (square * (2.0 * totals[1])) - (twice * Wide(totals[7], totals[8])) + (sa * sa);
        var varianceY = (square * (2.0 * totals[2])) - (twice * Wide(totals[9], totals[10])) + (sb * sb);
        covariance = covariance > 0.0 ? covariance : 0.0;
        return (float)Root(covariance / Root(varianceX * varianceY));
    }

    // The correctly rounded square root of a double, by the hardware.
    private static double Root(double value) => Vector128.Sqrt(Vector128.CreateScalar(value)).ToScalar();

    private static double Wide(long low, long high) => (high * 18446744073709551616.0) + (ulong)low;
}
