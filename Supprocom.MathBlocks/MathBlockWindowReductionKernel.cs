using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The window sum, mean, variances, standard deviations, covariances, correlation and regressions, plain and masked in one
// route: each row walks its window in order, an absent row contributes nothing, and the count of present rows divides.
// Absent rows are packed away, so every window is a run of present values. Scale finding and compensated summation are
// fused into one pass (falling back to MathBlockSquareScale.ScaledSum only when a window needs a non-unit scale). The
// two-series forms are the operations' own functions on the present values of the window.
internal sealed class MathBlockWindowReductionKernel(MathBlockWindowReductionKernel.Form form) : MathBlockWindowPresentSeriesKernel
{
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
        // The number of present rows up to row end: the values of its window are the last of these.
        var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
        for (var end = width - 1; end < count; end++)
        {
            through += masked ? present[end] : 1;
            var rows = slots.Next(end);
            var result = float.NaN;
            if (rows != 0)
                result = Evaluate(first.Slice(through - rows, rows), paired ? second.Slice(through - rows, rows) : default);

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

    private static float Squared(float value) => value * value;

    // Finds the square scale and compensated sum in one pass; only a non-unit scale re-sums the window.
    private static float ScaleAndSum(ReadOnlySpan<float> x, out float scale)
    {
        var largest = 0f;
        var sum = 0f;
        var correction = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var value = x[index];
            var magnitude = Math.Abs(value);
            if (magnitude > largest)
                largest = magnitude;
            var next = sum + value;
            correction += Math.Abs(sum) >= magnitude ? sum - next + value : value - next + sum;
            sum = next;
        }

        scale = MathBlockSquareScale.Of(largest);
        return scale == 1f ? sum + correction : MathBlockSquareScale.ScaledSum(x, scale);
    }

    private static float ScaledVariance(ReadOnlySpan<float> x, float scale, float mean)
    {
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var difference = x[index] * scale - mean;
            sum += difference * difference;
        }

        return sum / x.Length;
    }

    private static float ScaledPopulationVariance(ReadOnlySpan<float> x)
    {
        var mean = ScaleAndSum(x, out var scale) / x.Length;
        return ScaledVariance(x, scale, mean) / scale / scale;
    }

    private static float ScaledSampleVariance(ReadOnlySpan<float> x)
    {
        var mean = ScaleAndSum(x, out var scale) / x.Length;
        return MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, mean), x.Length) / scale / scale;
    }

    private static float PopulationStandardDeviation(ReadOnlySpan<float> x)
    {
        var mean = ScaleAndSum(x, out var scale) / x.Length;
        return Math.Sqrt(ScaledVariance(x, scale, mean)) / scale;
    }

    private static float SampleStandardDeviation(ReadOnlySpan<float> x)
    {
        var mean = ScaleAndSum(x, out var scale) / x.Length;
        return Math.Sqrt(MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, mean), x.Length)) / scale;
    }
}
