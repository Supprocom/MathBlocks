using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The window sum, mean, variances, standard deviations, covariances, correlation and regressions, plain and masked in one
// route: each row walks its window in order, an absent row contributes nothing, and the count of present rows divides.
// A window with every row present runs the source's own code, so the plain form is the masked one with every row present.
// The masked rows have the bits of the source on the gathered present values: an absent 0 leaves every running sum as it is.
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

    [ThreadStatic]
    private static float[]? firstPresent;

    [ThreadStatic]
    private static float[]? secondPresent;

    private bool Paired => form >= Form.PopulationCovariance;

    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid) =>
        Rows(inputs[0].AsVector().Span[..count], Paired ? inputs[1].AsVector().Span[..count] : default, default, width, 0, fill, values, valid);

    // The masked form's rows: row t is computed when slot t is present and at most maxMissing slots of its window are not.
    // secondInput is read by the forms over two series only.
    internal override void RunPresent(
        ReadOnlySpan<MathBlockValue> inputs,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = Zeroed(inputs[0].AsVector().Span, present, ref firstPresent);
        var second = Paired ? Zeroed(inputs[1].AsVector().Span, present, ref secondPresent) : default;
        Rows(first, second, present, width, maxMissing, fill, values, valid);
    }

    // The series with 0 in place of every absent row.
    private static ReadOnlySpan<float> Zeroed(ReadOnlySpan<float> series, ReadOnlySpan<int> present, ref float[]? buffer)
    {
        if (buffer is null || buffer.Length < series.Length)
            buffer = new float[series.Length];
        for (var index = 0; index < series.Length; index++)
            buffer[index] = present[index] != 0 ? series[index] : 0f;
        return buffer.AsSpan(0, series.Length);
    }

    [MethodImpl(MethodImplOptions.AggressiveOptimization)]
    private void Rows(
        ReadOnlySpan<float> first,
        ReadOnlySpan<float> second,
        ReadOnlySpan<int> present,
        int width,
        int maxMissing,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        var slots = new MathBlockPresentSlots(present, width, maxMissing);
        var paired = Paired;
        for (var end = width - 1; end < first.Length; end++)
        {
            var start = end - width + 1;
            var rows = slots.Next(end);
            var result = float.NaN;
            if (rows != 0)
            {
                // Empty when every row of the window is present.
                var held = rows == width ? default : present.Slice(start, width);
                result = Evaluate(first.Slice(start, width), paired ? second.Slice(start, width) : default, held, rows);
            }

            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    private float Evaluate(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows) => form switch
    {
        Form.Sum => MathBlockVectorMath.SumSpan(x),
        Form.Mean => MathBlockVectorMath.SumSpan(x) / rows,
        Form.PopulationVariance => PopulationVariance(x, present, rows),
        Form.SampleVariance => SampleVariance(x, present, rows),
        Form.PopulationStandardDeviation => PopulationStandardDeviation(x, present, rows),
        Form.SampleStandardDeviation => SampleStandardDeviation(x, present, rows),
        Form.PopulationCovariance => Covariance(x, y, present, rows),
        Form.SampleCovariance => Covariance(x, y, present, rows) * rows / (rows - 1f),
        Form.PearsonCorrelation => Correlation(x, y, present, rows),
        Form.LinearRSquared => Squared(Correlation(x, y, present, rows)),
        Form.LinearSlope => Slope(x, y, present, rows),
        _ => Intercept(x, y, present, rows)
    };

    private static float Squared(float value) => value * value;

    private static float ScaledVariance(ReadOnlySpan<float> x, float scale, ReadOnlySpan<int> present, int rows)
    {
        if (present.IsEmpty)
            return MathBlockStatistics.ScaledPopulationVariance(x, scale);
        var mean = MathBlockSquareScale.ScaledSum(x, scale) / rows;
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var difference = present[index] != 0 ? x[index] * scale - mean : 0f;
            sum += difference * difference;
        }

        return sum / rows;
    }

    private static float ScaledCovariance(
        ReadOnlySpan<float> x, ReadOnlySpan<float> y, float xScale, float yScale, ReadOnlySpan<int> present, int rows)
    {
        if (present.IsEmpty)
            return MathBlockStatistics.ScaledPopulationCovariance(x, y, xScale, yScale);
        var xMean = MathBlockSquareScale.ScaledSum(x, xScale) / rows;
        var yMean = MathBlockSquareScale.ScaledSum(y, yScale) / rows;
        var sum = 0f;
        for (var index = 0; index < x.Length; index++)
            sum += present[index] != 0 ? (x[index] * xScale - xMean) * (y[index] * yScale - yMean) : 0f;
        return sum / rows;
    }

    private static float PopulationVariance(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var scale = MathBlockSquareScale.Of(x);
        return ScaledVariance(x, scale, present, rows) / scale / scale;
    }

    private static float SampleVariance(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var scale = MathBlockSquareScale.Of(x);
        return MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, present, rows), rows) / scale / scale;
    }

    private static float PopulationStandardDeviation(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var scale = MathBlockSquareScale.Of(x);
        return Math.Sqrt(ScaledVariance(x, scale, present, rows)) / scale;
    }

    private static float SampleStandardDeviation(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var scale = MathBlockSquareScale.Of(x);
        return Math.Sqrt(MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, present, rows), rows)) / scale;
    }

    private static float Covariance(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y, MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            ScaledCovariance(x, y, xScale, yScale, present, rows),
            -MathBlockSquareScale.ExponentOf(xScale) - MathBlockSquareScale.ExponentOf(yScale));
    }

    private static float Correlation(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        var xScale = MathBlockSquareScale.Of(x);
        var yScale = MathBlockSquareScale.Of(y);
        var xVariance = ScaledVariance(x, xScale, present, rows);
        var yVariance = ScaledVariance(y, yScale, present, rows);
        var denominator = Math.Sqrt(xVariance) * Math.Sqrt(yVariance);
        return ScaledCovariance(x, y, xScale, yScale, present, rows) / denominator;
    }

    private static float Slope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y, MathBlockSquareScale.SlopeHighExponent);
        return MathBlockSquareScale.Shift(
            ScaledCovariance(x, y, xScale, yScale, present, rows) / ScaledVariance(x, xScale, present, rows),
            MathBlockSquareScale.ExponentOf(xScale) - MathBlockSquareScale.ExponentOf(yScale));
    }

    private static float Intercept(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        var xScale = MathBlockSquareScale.Of(x, MathBlockSquareScale.SlopeHighExponent);
        var yScale = MathBlockSquareScale.Of(y, MathBlockSquareScale.SlopeHighExponent);
        var slope = ScaledCovariance(x, y, xScale, yScale, present, rows) / ScaledVariance(x, xScale, present, rows);
        var xMean = MathBlockSquareScale.ScaledSum(x, xScale) / rows;
        var yMean = MathBlockSquareScale.ScaledSum(y, yScale) / rows;
        return MathBlockSquareScale.Shift(yMean - slope * xMean, -MathBlockSquareScale.ExponentOf(yScale));
    }
}
