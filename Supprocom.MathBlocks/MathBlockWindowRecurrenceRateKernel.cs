using System.Buffers;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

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
        var radius = Vector256.Create(threshold);
        var total = (long)width * width;
        long recurrent = 0;
        Span<int> changes = stackalloc int[Vector256<float>.Count];
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        for (var first = 0; first < count; first += Vector256<float>.Count)
        {
            var entering = width + first;
            var xEntering = Load(x, entering);
            var xLeaving = Load(x, first);
            var change = Vector256<int>.Zero;
            for (var distance = 1; distance < width; distance++)
            {
                change -= Vector256.LessThanOrEqual(Vector256.Abs(xEntering - Load(x, entering - distance)), radius).AsInt32();
                change += Vector256.LessThanOrEqual(Vector256.Abs(xLeaving - Load(x, first + distance)), radius).AsInt32();
            }

            change.CopyTo(changes);
            var rows = Math.Min(Vector256<float>.Count, count - first);
            for (var lane = 0; lane < rows; lane++)
            {
                recurrent += changes[lane];
                var row = first + lane;
                // UGG override: UGG7001
                // Why: the first full window of width elements ends at row width - 1.
                if (row >= width - 1)
                    MathBlockWindowSliceKernel.StoreRow(row, (float)(width + 2 * recurrent) / total, fill, values, valid);
            }
        }

        ArrayPool<float>.Shared.Return(x);
    }
}
