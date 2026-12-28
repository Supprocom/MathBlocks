using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The kernel of window.statistics.distance-correlation: MathBlockDistanceWindow, which the device runs too, slid over
// the series. The last operations of a row are the hardware's here and MathBlockSoftDouble's on the device
// (MathBlockDistanceWindow.Correlation), with the same bits. A masked window is one call with its gathered values as the
// series.
internal sealed class MathBlockWindowDistanceCorrelationKernel : MathBlockWindowKernel
{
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
        // Why: holds the two distance row-sum arrays (one for x, one for y), each of length width.
        var sums = new uint[2 * width];
        var totals = stackalloc long[MathBlockDistanceWindow.Totals];
        totals[0] = 0L;
        var bits = MathBlockDistanceWindow.Bits(width);
        fixed (float* x = inputs[0].AsVector().Span, y = inputs[1].AsVector().Span)
        fixed (uint* rowSums = sums)
        {
            for (var end = width - 1; end < count; end++)
            {
                var value = 0f;
                var computed = MathBlockDistanceWindow.Row(x, y, end, width, bits, totals, rowSums);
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

    // MathBlockDistanceWindow.Correlation in hardware double precision.
    private static unsafe float Correlation(long* totals, int width)
    {
        var square = (double)width * width;
        var twice = 2.0 * width;
        double sa = totals[6];
        double sb = totals[7];
        var covariance = (square * (2.0 * totals[3])) - (twice * Wide(totals[8], totals[9])) + (sa * sb);
        var varianceX = (square * (2.0 * totals[4])) - (twice * Wide(totals[10], totals[11])) + (sa * sa);
        var varianceY = (square * (2.0 * totals[5])) - (twice * Wide(totals[12], totals[13])) + (sb * sb);
        covariance = covariance > 0.0 ? covariance : 0.0;
        return (float)Root(covariance / Root(varianceX * varianceY));
    }

    // The correctly rounded square root of a double, by the hardware.
    private static double Root(double value) => Vector128.Sqrt(Vector128.CreateScalar(value)).ToScalar();

    private static double Wide(long low, long high) => (high * 18446744073709551616.0) + (ulong)low;
}
