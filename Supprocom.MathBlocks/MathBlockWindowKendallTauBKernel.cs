using System.Buffers;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// window.statistics.kendall-tau-b: concordant minus discordant pairs and the pairs tied in each series. The pairs that are not
// tied in y are concordant + discordant + tied in x only, which tau-b's denominator takes first, and likewise for x.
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
        Span<int> differences = stackalloc int[Vector256<float>.Count];
        Span<int> left = stackalloc int[Vector256<float>.Count];
        Span<int> right = stackalloc int[Vector256<float>.Count];
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var first = 0; first < count; first += Vector256<float>.Count)
        {
            var entering = width + first;
            var xEntering = Load(x, entering);
            var yEntering = Load(y, entering);
            var xLeaving = Load(x, first);
            var yLeaving = Load(y, first);
            var differenceChange = Vector256<int>.Zero;
            var leftChange = Vector256<int>.Zero;
            var rightChange = Vector256<int>.Zero;
            for (var distance = 1; distance < width; distance++)
            {
                // The pair (row - distance, row) enters and the pair (row - width, row - width + distance) leaves.
                var xOlder = Load(x, entering - distance);
                var yOlder = Load(y, entering - distance);
                var xNewer = Load(x, first + distance);
                var yNewer = Load(y, first + distance);
                var xUp = Vector256.GreaterThan(xEntering, xOlder).AsInt32();
                var xDown = Vector256.LessThan(xEntering, xOlder).AsInt32();
                var yUp = Vector256.GreaterThan(yEntering, yOlder).AsInt32();
                var yDown = Vector256.LessThan(yEntering, yOlder).AsInt32();
                // A true comparison is -1, so discordant minus concordant masks is the pair's sign of dx * dy.
                differenceChange += ((xUp & yDown) | (xDown & yUp)) - ((xUp & yUp) | (xDown & yDown));
                leftChange -= Vector256.Equals(xEntering, xOlder).AsInt32();
                rightChange -= Vector256.Equals(yEntering, yOlder).AsInt32();
                xUp = Vector256.GreaterThan(xNewer, xLeaving).AsInt32();
                xDown = Vector256.LessThan(xNewer, xLeaving).AsInt32();
                yUp = Vector256.GreaterThan(yNewer, yLeaving).AsInt32();
                yDown = Vector256.LessThan(yNewer, yLeaving).AsInt32();
                differenceChange -= ((xUp & yDown) | (xDown & yUp)) - ((xUp & yUp) | (xDown & yDown));
                leftChange += Vector256.Equals(xNewer, xLeaving).AsInt32();
                rightChange += Vector256.Equals(yNewer, yLeaving).AsInt32();
            }

            differenceChange.CopyTo(differences);
            leftChange.CopyTo(left);
            rightChange.CopyTo(right);
            var rows = Math.Min(Vector256<float>.Count, count - first);
            for (var lane = 0; lane < rows; lane++)
            {
                difference += differences[lane];
                leftTies += left[lane];
                rightTies += right[lane];
                var row = first + lane;
                // UGG override: UGG7001
                // Why: rows before width - 1 do not yet have a full window of width elements.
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
