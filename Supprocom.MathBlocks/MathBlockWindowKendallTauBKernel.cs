using System.Buffers;
using System.Numerics;
using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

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
