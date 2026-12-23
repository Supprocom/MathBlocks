using System.Buffers;
using System.Numerics;
using System.Runtime.CompilerServices;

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
