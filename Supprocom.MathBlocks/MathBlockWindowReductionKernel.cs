using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using System.Runtime.Intrinsics;

namespace Supprocom.MathBlocks;

// The window sum, mean, variances, standard deviations, covariances, correlation and regressions, plain and masked in one
// route: each row walks its window in order, an absent row contributes nothing, and the count of present rows divides.
// Absent rows are packed away, so every window is a run of present values. The variances and standard deviations find the
// scale on raw bits so subnormal windows skip the discarded unscaled sum and avoid hardware subnormal assists. The
// two-series forms are the operations' own functions on the present values of the window.
internal sealed class MathBlockWindowReductionKernel(MathBlockWindowReductionKernel.Form form) : MathBlockWindowPresentSeriesKernel
{
    internal const uint SubnormalScaleShift = (uint)(-MathBlockBits32.SmallestSubnormalExponent) << MathBlockBits32.ExponentShift;
    internal const uint MinFastScaleBits = (uint)(MathBlockBits32.Bias + MathBlockBits32.ExponentShift) << MathBlockBits32.ExponentShift;
    internal static readonly uint TinyLimitBits = MathBlockBits32.ToBits(MathBlockSimd.TinyLimit);
    private static readonly float TwoToMinus22 = MathBlockBits32.FromBits(
        (uint)(MathBlockBits32.Bias + MathBlockBits32.Bias + MathBlockBits32.SmallestSubnormalExponent) << MathBlockBits32.ExponentShift);
    private static readonly double TwoToSmallestSubnormal = MathBlockBits64.FromBits(
        (ulong)(MathBlockBits64.Bias + MathBlockBits32.SmallestSubnormalExponent) << MathBlockBits64.ExponentShift);

    // The forms from PopulationCovariance on take two series.
    internal enum Form
    {
        Sum,
        Mean,
        PopulationVariance,
        SampleVariance,
        PopulationStandardDeviation,
        SampleStandardDeviation,
        PopulationCovariance,
        SampleCovariance,
        PearsonCorrelation,
        LinearRSquared,
        LinearSlope,
        LinearIntercept
    }

    private enum TinySeriesMode
    {
        General,
        AllSubnormal,
        AllTiny
    }

    private bool Paired => form >= Form.PopulationCovariance;

    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid) =>
        Rows(inputs[0].AsVector().Span[..count], Paired ? inputs[1].AsVector().Span[..count] : default, default, count, width, 0, fill, values, valid);

    // The masked form's rows: row t is computed when slot t is present and at most maxMissing slots of its window are not.
    internal override void RunPresent(
        ReadOnlySpan<MathBlockValue> inputs,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var series = inputs[0].AsVector().Span;
        var first = MathBlockWindowPackedRows.First(series, present);
        var second = Paired ? MathBlockWindowPackedRows.Second(inputs[1].AsVector().Span, present) : default;
        Rows(first, second, present, series.Length, width, maxMissing, fill, values, valid);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void Rows(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<int> present,
        int count,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        var paired = Paired;
        var masked = !present.IsEmpty;
        var sumTinyMode = form is Form.Sum or Form.Mean ? ClassifyTinySeries(first) : TinySeriesMode.General;
        // The number of present rows up to row end: the values of its window are the last of these.
        var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
        for (var end = width - 1; end < count; end++)
        {
            through += masked ? present[end] : 1;
            var rows = slots.Next(end);
            var result = float.NaN;
            if (rows != 0)
            {
                var x = first.Slice(through - rows, rows);
                result = sumTinyMode == TinySeriesMode.General
                    ? Evaluate(x, paired ? second.Slice(through - rows, rows) : default)
                    : EvaluateTinySumOrMean(x, sumTinyMode);
            }

            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    private float Evaluate(ReadOnlySpan<float> x, ReadOnlySpan<float> y) => form switch
    {
        Form.Sum => MathBlockVectorMath.SumSpan(x),
        Form.Mean => MathBlockVectorMath.SumSpan(x) / x.Length,
        Form.PopulationVariance => ScaledPopulationVariance(x),
        Form.SampleVariance => ScaledSampleVariance(x),
        Form.PopulationStandardDeviation => PopulationStandardDeviation(x),
        Form.SampleStandardDeviation => SampleStandardDeviation(x),
        Form.PopulationCovariance => MathBlockStatistics.PopulationCovarianceSpan(x, y),
        Form.SampleCovariance => MathBlockStatistics.PopulationCovarianceSpan(x, y) * x.Length / (x.Length - 1f),
        Form.PearsonCorrelation => MathBlockStatistics.PearsonCorrelationSpan(x, y),
        Form.LinearRSquared => Squared(MathBlockStatistics.PearsonCorrelationSpan(x, y)),
        Form.LinearSlope => MathBlockStatistics.LinearSlopeSpan(x, y),
        _ => MathBlockStatistics.LinearInterceptSpan(x, y)
    };

    private float EvaluateTinySumOrMean(ReadOnlySpan<float> x, TinySeriesMode mode)
    {
        var scaledSum = mode == TinySeriesMode.AllSubnormal ? SumSubnormalScaled149(x) : SumTinyScaled149(x);
        return form == Form.Sum
            ? MathBlockSimd.ScaleDown(scaledSum)
            : ScaleDownFromDouble149((double)scaledSum / (float)x.Length);
    }

    private static TinySeriesMode ClassifyTinySeries(ReadOnlySpan<float> values)
    {
        var maxBits = MaxMagnitudeBits(values);
        if (maxBits < MathBlockBits32.ImplicitBit)
            return TinySeriesMode.AllSubnormal;
        return maxBits < TinyLimitBits ? TinySeriesMode.AllTiny : TinySeriesMode.General;
    }

    private static float Squared(float value) => value * value;

    // Maximum raw magnitude bit pattern across x without floating-point arithmetic. Values above ExponentMask indicate NaN.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static uint MaxMagnitudeBits(ReadOnlySpan<float> x)
    {
        var index = 0;
        var largest = 0;
        ref var origin = ref MemoryMarshal.GetReference(x);
        if (Vector256.IsHardwareAccelerated && x.Length >= Vector256<int>.Count)
        {
            var mask = Vector256.Create((int)MathBlockBits32.MagnitudeMask);
            var lanes = Vector256<int>.Zero;
            for (; index <= x.Length - Vector256<int>.Count; index += Vector256<int>.Count)
                lanes = Vector256.Max(lanes, Vector256.LoadUnsafe(ref origin, (nuint)index).AsInt32() & mask);
            var half = Vector128.Max(lanes.GetLower(), lanes.GetUpper());
            for (var lane = 0; lane < Vector128<int>.Count; lane++)
            {
                var value = half[lane];
                if (value > largest)
                    largest = value;
            }
        }
        else if (Vector128.IsHardwareAccelerated && x.Length >= Vector128<int>.Count)
        {
            var mask = Vector128.Create((int)MathBlockBits32.MagnitudeMask);
            var lanes = Vector128<int>.Zero;
            for (; index <= x.Length - Vector128<int>.Count; index += Vector128<int>.Count)
                lanes = Vector128.Max(lanes, Vector128.LoadUnsafe(ref origin, (nuint)index).AsInt32() & mask);
            for (var lane = 0; lane < Vector128<int>.Count; lane++)
            {
                var value = lanes[lane];
                if (value > largest)
                    largest = value;
            }
        }

        for (; index < x.Length; index++)
        {
            var value = BitConverter.SingleToInt32Bits(Unsafe.Add(ref origin, index)) & (int)MathBlockBits32.MagnitudeMask;
            if (value > largest)
                largest = value;
        }

        return (uint)largest;
    }

    internal static bool HasAnyAtLeastTinyLimit(ReadOnlySpan<float> values)
    {
        var index = 0;
        ref var origin = ref MemoryMarshal.GetReference(values);
        if (Vector256.IsHardwareAccelerated && values.Length >= Vector256<int>.Count)
        {
            var mask = Vector256.Create((int)MathBlockBits32.MagnitudeMask);
            var threshold = Vector256.Create((int)TinyLimitBits);
            for (; index <= values.Length - Vector256<int>.Count; index += Vector256<int>.Count)
            {
                var mag = Vector256.LoadUnsafe(ref origin, (nuint)index).AsInt32() & mask;
                if (Vector256.GreaterThanOrEqual(mag, threshold) != Vector256<int>.Zero)
                    return true;
            }
        }
        else if (Vector128.IsHardwareAccelerated && values.Length >= Vector128<int>.Count)
        {
            var mask = Vector128.Create((int)MathBlockBits32.MagnitudeMask);
            var threshold = Vector128.Create((int)TinyLimitBits);
            for (; index <= values.Length - Vector128<int>.Count; index += Vector128<int>.Count)
            {
                var mag = Vector128.LoadUnsafe(ref origin, (nuint)index).AsInt32() & mask;
                if (Vector128.GreaterThanOrEqual(mag, threshold) != Vector128<int>.Zero)
                    return true;
            }
        }

        for (; index < values.Length; index++)
        {
            if ((MathBlockBits32.ToBits(Unsafe.Add(ref origin, index)) & MathBlockBits32.MagnitudeMask) >= TinyLimitBits)
                return true;
        }

        return false;
    }

    internal static int LastAtLeastTinyLimit(ReadOnlySpan<float> values, int length)
    {
        for (var index = length - 1; index >= 0; index--)
        {
            if ((MathBlockBits32.ToBits(values[index]) & MathBlockBits32.MagnitudeMask) >= TinyLimitBits)
                return index;
        }

        return -1;
    }

    // Exact value * 2^127 for a subnormal or signed-zero float without hardware subnormal assists.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float ScaleSubnormalBy127(float value)
    {
        var bits = MathBlockBits32.ToBits(value);
        var sign = bits & MathBlockBits32.SignMask;
        var scaled = (float)(int)(bits ^ sign) * TwoToMinus22;
        return MathBlockBits32.FromBits(MathBlockBits32.ToBits(scaled) | sign);
    }

    // Exact value * scale for scale = 2^p with p in [23, 127] and subScale = 2^(p - 149), without subnormal assists.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float ScaleByPowerOfTwoFast(float value, float scale, float subScale)
    {
        var bits = MathBlockBits32.ToBits(value);
        var sign = bits & MathBlockBits32.SignMask;
        var magnitude = bits ^ sign;
        if (magnitude < MathBlockBits32.ImplicitBit)
        {
            var scaled = (float)(int)magnitude * subScale;
            return MathBlockBits32.FromBits(MathBlockBits32.ToBits(scaled) | sign);
        }

        return value * scale;
    }

    // Rounds value * 2^-149 from double to binary32 once (ties to even) without hardware subnormal assists.
    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    internal static float ScaleDownFromDouble149(double value)
    {
        var bits = MathBlockBits64.ToBits(value);
        var sign = (bits & MathBlockBits64.SignMask) != 0ul ? MathBlockBits32.SignMask : 0u;
        var magnitude = bits & MathBlockBits64.MagnitudeMask;
        if (magnitude == 0ul)
            return MathBlockBits32.FromBits(sign);
        var exponent = (int)(magnitude >> MathBlockBits64.ExponentShift) - MathBlockBits64.Bias;
        if (exponent >= MathBlockBits32.ExponentShift)
            return (float)(value * TwoToSmallestSubnormal);
        var shift = MathBlockBits64.ExponentShift - exponent;
        if (shift >= MathBlockBits64.ShiftedOut)
            return MathBlockBits32.FromBits(sign);
        var significand = MathBlockBits64.ImplicitBit | (magnitude & MathBlockBits64.MantissaMask);
        var quotient = significand >> shift;
        var remainder = significand & ((1ul << shift) - 1ul);
        var halfway = 1ul << (shift - 1);
        if (remainder > halfway || (remainder == halfway && (quotient & 1ul) != 0ul))
            quotient++;
        return MathBlockBits32.FromBits(sign | (uint)quotient);
    }

    internal static float ScaledSumAllSubnormal(ReadOnlySpan<float> x)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var value = ScaleSubnormalBy127(x[index]);
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    internal static float ScaledSumFast(ReadOnlySpan<float> x, float scale, float subScale)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var value = ScaleByPowerOfTwoFast(x[index], scale, subScale);
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float ScaleSubnormalBy149(float value)
    {
        var bits = MathBlockBits32.ToBits(value);
        var sign = bits & MathBlockBits32.SignMask;
        var scaled = (float)(int)(bits ^ sign);
        return MathBlockBits32.FromBits(MathBlockBits32.ToBits(scaled) | sign);
    }

    private static float SumSubnormalScaled149(ReadOnlySpan<float> x)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var value = ScaleSubnormalBy149(x[index]);
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    private static float SumTinyScaled149(ReadOnlySpan<float> x)
    {
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var value = MathBlockSimd.ScaleUp(x[index]);
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
        }

        return sum + correction;
    }

    // The population variance of the window's values times their square scale, and that scale.
    private static unsafe float VarianceOfScaled(ReadOnlySpan<float> x, out float scale)
    {
        var largestBits = MaxMagnitudeBits(x);
        if (largestBits > MathBlockBits32.ExponentMask)
        {
            scale = 1f;
            return float.NaN;
        }

        scale = MathBlockScale.Of(MathBlockBits32.FromBits(largestBits));
        if (scale == 1f)
            return VarianceUnitScale(x);

        if (largestBits < MathBlockBits32.ImplicitBit)
            return VarianceAllSubnormal(x);

        var scaleBits = MathBlockBits32.ToBits(scale);
        if (scaleBits >= MinFastScaleBits)
            return VarianceFastScale(x, scale, MathBlockBits32.FromBits(scaleBits - SubnormalScaleShift));

        fixed (float* first = x)
        {
            var mean = MathBlockScale.ScaledSum(first, x.Length, scale) / x.Length;
            return MathBlockScale.ScaledVariance(first, x.Length, scale, mean);
        }
    }

    private static float VarianceUnitScale(ReadOnlySpan<float> x)
    {
        var mean = MathBlockVectorMath.SumSpan(x) / x.Length;
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var difference = x[index] - mean;
            sum += difference * difference;
        }

        return sum / x.Length;
    }

    private static float VarianceAllSubnormal(ReadOnlySpan<float> x)
    {
        var mean = ScaledSumAllSubnormal(x) / x.Length;
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var difference = ScaleSubnormalBy127(x[index]) - mean;
            sum += difference * difference;
        }

        return sum / x.Length;
    }

    private static float VarianceFastScale(ReadOnlySpan<float> x, float scale, float subScale)
    {
        var mean = ScaledSumFast(x, scale, subScale) / x.Length;
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var difference = ScaleByPowerOfTwoFast(x[index], scale, subScale) - mean;
            sum += difference * difference;
        }

        return sum / x.Length;
    }

    [MethodImpl(MethodImplOptions.AggressiveInlining)]
    private static float DivideByScale(float value, float scale)
    {
        if (scale == 1f)
            return value;
        var power = (int)(MathBlockBits32.ToBits(scale) >> MathBlockBits32.ExponentShift) - MathBlockBits32.Bias;
        return MathBlockBits32.ScaleB(value, -power);
    }

    private static float ScaledPopulationVariance(ReadOnlySpan<float> x)
    {
        var variance = VarianceOfScaled(x, out var scale);
        return DivideByScale(DivideByScale(variance, scale), scale);
    }

    private static float ScaledSampleVariance(ReadOnlySpan<float> x)
    {
        var variance = VarianceOfScaled(x, out var scale);
        return DivideByScale(DivideByScale(MathBlockStatistics.SampleVarianceFromPopulation(variance, x.Length), scale), scale);
    }

    private static float PopulationStandardDeviation(ReadOnlySpan<float> x)
    {
        var variance = VarianceOfScaled(x, out var scale);
        return DivideByScale(Math.Sqrt(variance), scale);
    }

    private static float SampleStandardDeviation(ReadOnlySpan<float> x)
    {
        var variance = VarianceOfScaled(x, out var scale);
        return DivideByScale(Math.Sqrt(MathBlockStatistics.SampleVarianceFromPopulation(variance, x.Length)), scale);
    }
}
