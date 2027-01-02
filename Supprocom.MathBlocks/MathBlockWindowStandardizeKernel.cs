using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The kernel of window.vector.standardize, whose lift is LastRow: the row is element [width - 1] of
// Standardize(window), valid only when every element of the standardized window is finite (the vector the lift
// evaluates is valid only then). Rows before the first full window get fill and invalid, and so does a row with a
// non-finite element. Only the last element is computed: the largest magnitude is found on raw bits so subnormal
// windows skip the discarded unscaled sum and scale without hardware subnormal assists, and the variance and largest
// rounded numerator are accumulated together in a second pass with no scratch write.
internal sealed class MathBlockWindowStandardizeKernel : MathBlockWindowPresentKernel
{
    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    protected override void Rows(
        ReadOnlySpan<float> series,
        float parameter,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var masked = !present.IsEmpty;
        var held = masked ? MathBlockWindowPackedRows.First(series, present) : series;
        var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        for (var end = width - 1; end < series.Length; end++)
        {
            through += masked ? present[end] : 1;
            var rows = slots.Next(end);
            var last = 0f;
            var finite = rows != 0 && StandardizeLastFast(held.Slice(through - rows, rows), out last);
            if (!values.IsEmpty)
                values[end] = finite ? last : fill;
            if (!valid.IsEmpty)
                valid[end] = finite;
        }
    }

    private static bool StandardizeLastFast(ReadOnlySpan<float> window, out float last)
    {
        var largestBits = MathBlockWindowReductionKernel.MaxMagnitudeBits(window);
        if (largestBits > MathBlockBits32.ExponentMask)
        {
            last = float.NaN;
            return false;
        }

        var scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return StandardizeUnitScale(window, out last);

        if (largestBits < MathBlockBits32.ImplicitBit)
            return StandardizeAllSubnormal(window, out last);

        var scaleBits = MathBlockBits32.ToBits(scale);
        if (scaleBits >= MathBlockWindowReductionKernel.MinFastScaleBits)
        {
            return StandardizeFastScale(
                window,
                scale,
                MathBlockBits32.FromBits(scaleBits - MathBlockWindowReductionKernel.SubnormalScaleShift),
                out last);
        }

        return StandardizeGeneralScale(window, scale, out last);
    }

    private static bool StandardizeUnitScale(ReadOnlySpan<float> window, out float last)
    {
        var mean = MathBlockVectorMath.SumSpan(window) / window.Length;
        var variance = 0f;
        var maxNumerator = 0f;
        for (var index = 0; index < window.Length; index++)
        {
            var difference = window[index] - mean;
            variance += difference * difference;
            var magnitude = Math.Abs(difference);
            if (magnitude > maxNumerator)
                maxNumerator = magnitude;
        }

        var checkedNumerator = float.IsNaN(variance) ? Math.NaN : maxNumerator;
        var deviation = Math.Sqrt(variance / window.Length);
        last = (window[^1] - mean) / deviation;
        return MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation);
    }

    private static bool StandardizeAllSubnormal(ReadOnlySpan<float> window, out float last)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumAllSubnormal(window) / window.Length;
        var variance = 0f;
        var maxNumerator = 0f;
        for (var index = 0; index < window.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleSubnormalBy127(window[index]) - mean;
            variance += difference * difference;
            var magnitude = Math.Abs(difference);
            if (magnitude > maxNumerator)
                maxNumerator = magnitude;
        }

        var checkedNumerator = float.IsNaN(variance) ? Math.NaN : maxNumerator;
        var deviation = Math.Sqrt(variance / window.Length);
        last = (MathBlockWindowReductionKernel.ScaleSubnormalBy127(window[^1]) - mean) / deviation;
        return MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation);
    }

    private static bool StandardizeFastScale(ReadOnlySpan<float> window, float scale, float subScale, out float last)
    {
        var mean = MathBlockWindowReductionKernel.ScaledSumFast(window, scale, subScale) / window.Length;
        var variance = 0f;
        var maxNumerator = 0f;
        for (var index = 0; index < window.Length; index++)
        {
            var difference = MathBlockWindowReductionKernel.ScaleByPowerOfTwoFast(window[index], scale, subScale) - mean;
            variance += difference * difference;
            var magnitude = Math.Abs(difference);
            if (magnitude > maxNumerator)
                maxNumerator = magnitude;
        }

        var checkedNumerator = float.IsNaN(variance) ? Math.NaN : maxNumerator;
        var deviation = Math.Sqrt(variance / window.Length);
        last = (MathBlockWindowReductionKernel.ScaleByPowerOfTwoFast(window[^1], scale, subScale) - mean) / deviation;
        return MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation);
    }

    private static bool StandardizeGeneralScale(ReadOnlySpan<float> window, float scale, out float last)
    {
        var mean = MathBlockSquareScale.ScaledSum(window, scale) / window.Length;
        var variance = 0f;
        var maxNumerator = 0f;
        for (var index = 0; index < window.Length; index++)
        {
            var difference = window[index] * scale - mean;
            variance += difference * difference;
            var magnitude = Math.Abs(difference);
            if (magnitude > maxNumerator)
                maxNumerator = magnitude;
        }

        var checkedNumerator = float.IsNaN(variance) ? Math.NaN : maxNumerator;
        var deviation = Math.Sqrt(variance / window.Length);
        last = (window[^1] * scale - mean) / deviation;
        return MathBlockVectorMath.StandardizedFinite(checkedNumerator, deviation);
    }
}
