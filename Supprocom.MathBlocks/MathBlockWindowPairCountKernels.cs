using System.Buffers;
using System.Numerics;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;

namespace Supprocom.MathBlocks;

// The kernel of the window forms whose value is made of counts over the pairs of the window. The window ending at row t differs
// from the one before by the pairs of row t with the w - 1 rows before it and the pairs of row t - w with the w - 1 rows after
// it, so each row's change of the counts costs 2 * (w - 1) pairs, the rows of one vector at once, and the counts are a running
// sum of whole numbers. The series are read through a copy with w NaNs before them: a NaN compares false with everything, so a
// pair with a row before the series counts nothing and the first rows need no code of their own.
internal abstract class MathBlockWindowPairCountKernel : MathBlockWindowKernel
{
    // The copy of the series for one width: row t is at x[width + t], and Vector<float>.Count NaNs follow the last row.
    protected static float[] Padded(ReadOnlySpan<float> series, int width)
    {
        var length = checked(width + series.Length + Vector<float>.Count);
        var buffer = ArrayPool<float>.Shared.Rent(length);
        buffer.AsSpan(0, width).Fill(float.NaN);
        series.CopyTo(buffer.AsSpan(width));
        buffer.AsSpan(width + series.Length, Vector<float>.Count).Fill(float.NaN);
        return buffer;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    protected static Vector<float> Load(float[] buffer, int index) =>
        Unsafe.ReadUnaligned<Vector<float>>(ref Unsafe.As<float, byte>(ref Unsafe.Add(ref MemoryMarshal.GetArrayDataReference(buffer), index)));
}

// window.statistics.kendall-tau-b: concordant minus discordant pairs and the pairs tied in each series. The pairs that are not
// tied in y are concordant + discordant + tied in x only, the first factor of tau-b's denominator, and likewise for x.
internal sealed class MathBlockWindowKendallTauBKernel : MathBlockWindowPairCountKernel
{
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
        var x = Padded(inputs[0].AsVector().Span, width);
        var y = Padded(inputs[1].AsVector().Span, width);
        var pairs = (long)width * (width - 1) / 2;
        long difference = 0;
        long leftTies = 0;
        long rightTies = 0;
        Span<int> differences = stackalloc int[Vector<float>.Count];
        Span<int> left = stackalloc int[Vector<float>.Count];
        Span<int> right = stackalloc int[Vector<float>.Count];
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var first = 0; first < count; first += Vector<float>.Count)
        {
            var entering = width + first;
            var xEntering = Load(x, entering);
            var yEntering = Load(y, entering);
            var xLeaving = Load(x, first);
            var yLeaving = Load(y, first);
            var differenceChange = Vector<int>.Zero;
            var leftChange = Vector<int>.Zero;
            var rightChange = Vector<int>.Zero;
            for (var distance = 1; distance < width; distance++)
            {
                // The pair (row - distance, row) enters and the pair (row - width, row - width + distance) leaves.
                var xOlder = Load(x, entering - distance);
                var yOlder = Load(y, entering - distance);
                var xNewer = Load(x, first + distance);
                var yNewer = Load(y, first + distance);
                var xUp = Vector.GreaterThan(xEntering, xOlder);
                var xDown = Vector.LessThan(xEntering, xOlder);
                var yUp = Vector.GreaterThan(yEntering, yOlder);
                var yDown = Vector.LessThan(yEntering, yOlder);
                // A true comparison is -1, so discordant minus concordant masks is the pair's sign of dx * dy.
                differenceChange += ((xUp & yDown) | (xDown & yUp)) - ((xUp & yUp) | (xDown & yDown));
                leftChange -= Vector.Equals(xEntering, xOlder);
                rightChange -= Vector.Equals(yEntering, yOlder);
                xUp = Vector.GreaterThan(xNewer, xLeaving);
                xDown = Vector.LessThan(xNewer, xLeaving);
                yUp = Vector.GreaterThan(yNewer, yLeaving);
                yDown = Vector.LessThan(yNewer, yLeaving);
                differenceChange -= ((xUp & yDown) | (xDown & yUp)) - ((xUp & yUp) | (xDown & yDown));
                leftChange += Vector.Equals(xNewer, xLeaving);
                rightChange += Vector.Equals(yNewer, yLeaving);
            }

            differenceChange.CopyTo(differences);
            leftChange.CopyTo(left);
            rightChange.CopyTo(right);
            var rows = Math.Min(Vector<float>.Count, count - first);
            for (var lane = 0; lane < rows; lane++)
            {
                difference += differences[lane];
                leftTies += left[lane];
                rightTies += right[lane];
                var row = first + lane;
                if (row < width - 1)
                    continue;
                var value = difference / Math.Sqrt((float)(pairs - rightTies) * (pairs - leftTies));
                MathBlockWindowSliceKernel.StoreRow(row, value, fill, values, valid);
            }
        }

        ArrayPool<float>.Shared.Return(x);
        ArrayPool<float>.Shared.Return(y);
    }
}

// window.path.recurrence-rate: the pairs of different rows within the radius. Every row is within it of itself and the distance
// is symmetric, so the recurrent ordered pairs are width + 2 * those.
internal sealed class MathBlockWindowRecurrenceRateKernel : MathBlockWindowPairCountKernel
{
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
        var threshold = inputs[1].AsScalar();
        if (!(threshold >= 0f))
        {
            MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
            return;
        }

        var x = Padded(inputs[0].AsVector().Span, width);
        var radius = new Vector<float>(threshold);
        var total = (long)width * width;
        long recurrent = 0;
        Span<int> changes = stackalloc int[Vector<float>.Count];
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var first = 0; first < count; first += Vector<float>.Count)
        {
            var entering = width + first;
            var xEntering = Load(x, entering);
            var xLeaving = Load(x, first);
            var change = Vector<int>.Zero;
            for (var distance = 1; distance < width; distance++)
            {
                change -= Vector.LessThanOrEqual(Vector.Abs(xEntering - Load(x, entering - distance)), radius);
                change += Vector.LessThanOrEqual(Vector.Abs(xLeaving - Load(x, first + distance)), radius);
            }

            change.CopyTo(changes);
            var rows = Math.Min(Vector<float>.Count, count - first);
            for (var lane = 0; lane < rows; lane++)
            {
                recurrent += changes[lane];
                var row = first + lane;
                if (row >= width - 1)
                    MathBlockWindowSliceKernel.StoreRow(row, (float)(width + 2 * recurrent) / total, fill, values, valid);
            }
        }

        ArrayPool<float>.Shared.Return(x);
    }
}
