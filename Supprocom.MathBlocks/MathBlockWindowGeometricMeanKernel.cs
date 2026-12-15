using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.vector.geometric-mean: evaluates MathBlockScalar.NaturalLogarithm once per series element into
// a 2 * width mirrored thread-static ring so ring.Slice(slot, width) holds the window's logarithms in exact left-to-right
// window order, then evaluates Exponential(MeanSpan(...)) with the exact bits of MathBlockVectorMath.GeometricMean.
internal sealed class MathBlockWindowGeometricMeanKernel : MathBlockWindowKernel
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
        var series = inputs[0].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var ring = MathBlockWindowScratch.Logarithms(checked(width * 2));
        for (var row = 0; row < width - 1; row++)
        {
            var initialLog = MathBlockScalar.NaturalLogarithm(series[row]);
            ring[row] = initialLog;
            ring[row + width] = initialLog;
        }

        var slot = width == 1 ? 0 : width - 1;
        var writeValues = !values.IsEmpty;
        var writeValid = !valid.IsEmpty;
        for (var end = width - 1; end < count; end++)
        {
            var currentLog = MathBlockScalar.NaturalLogarithm(series[end]);
            ring[slot] = currentLog;
            ring[slot + width] = currentLog;
            slot++;
            if (slot == width)
                slot = 0;
            var result = MathBlockScalar.Exponential(MathBlockVectorMath.MeanSpan(ring.Slice(slot, width)));
            var finite = Math.IsFinite(result);
            if (writeValues)
                values[end] = finite ? result : fill;
            if (writeValid)
                valid[end] = finite;
        }
    }
}
