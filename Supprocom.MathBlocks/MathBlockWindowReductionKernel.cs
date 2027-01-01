using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The window sum, mean, variances, standard deviations, covariances, correlation and regressions, plain and masked in one
// route: each row walks its window in order, an absent row contributes nothing, and the count of present rows divides.
// A window with every row present runs the source's own code path without presence checks, so the plain form is the
// masked one with every row present. Scale finding and compensated summation are fused into one pass (falling back to
// MathBlockSquareScale.ScaledSum only when a window needs a non-unit scale), and centred products and squares are
// accumulated together in one pass. The covariances and the two regressions are the operations' own functions on the
// present values of the window.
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

    // The forms that call the operation's own function on the present values, gathered.
    private bool Gathers => form is Form.PopulationCovariance or Form.SampleCovariance or Form.LinearSlope or Form.LinearIntercept;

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
        var first = Gathers ? MathBlockWindowPackedRows.First(series, present) : Zeroed(series, present, ref firstPresent);
        var second = !Paired ? default
            : Gathers ? MathBlockWindowPackedRows.Second(inputs[1].AsVector().Span, present)
            : Zeroed(inputs[1].AsVector().Span, present, ref secondPresent);
        Rows(first, second, present, series.Length, width, maxMissing, fill, values, valid);
    }

    // Fused scale-and-sum Pearson correlation on two contiguous spans of equal length, bit-identical to
    // MathBlockStatistics.PearsonCorrelationSpan. Reused by window.statistics.autocorrelation.
    internal static float PearsonCorrelation(ReadOnlySpan<float> left, ReadOnlySpan<float> right) =>
        Correlation(left, right, default, left.Length);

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
        var gathers = Gathers;
        var masked = !present.IsEmpty;
        // The number of present rows up to row end: the gathered values of its window are the last of these.
        var through = masked && gathers ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
        for (var end = width - 1; end < count; end++)
        {
            var start = end - width + 1;
            through += masked && gathers ? present[end] : 1;
            var rows = slots.Next(end);
            var result = float.NaN;
            if (rows != 0)
            {
                // Empty when every row of the window is present.
                var held = rows == width ? default : present.Slice(start, width);
                var from = gathers ? through - rows : start;
                var length = gathers ? rows : width;
                result = Evaluate(first.Slice(from, length), paired ? second.Slice(from, length) : default, held, rows);
            }

            MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
        }
    }

    private float Evaluate(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows) => form switch
    {
        Form.Sum => MathBlockVectorMath.SumSpan(x),
        Form.Mean => MathBlockVectorMath.SumSpan(x) / rows,
        Form.PopulationVariance => ScaledPopulationVariance(x, present, rows),
        Form.SampleVariance => ScaledSampleVariance(x, present, rows),
        Form.PopulationStandardDeviation => PopulationStandardDeviation(x, present, rows),
        Form.SampleStandardDeviation => SampleStandardDeviation(x, present, rows),
        Form.PopulationCovariance => MathBlockStatistics.PopulationCovarianceSpan(x, y),
        Form.SampleCovariance => MathBlockStatistics.PopulationCovarianceSpan(x, y) * rows / (rows - 1f),
        Form.PearsonCorrelation => Correlation(x, y, present, rows),
        Form.LinearRSquared => Squared(Correlation(x, y, present, rows)),
        Form.LinearSlope => MathBlockStatistics.LinearSlopeSpan(x, y),
        _ => MathBlockStatistics.LinearInterceptSpan(x, y)
    };

    private static float Squared(float value) => value * value;

    // Finds the square scale and compensated sum in one pass. Absent slots hold 0f (from Zeroed), which leaves both
    // the largest magnitude and the compensated sum unchanged; only a non-unit scale re-sums the window.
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

    private static void PairScaleAndSum(
        ReadOnlySpan<float> x,
        ReadOnlySpan<float> y,
        out float xScale,
        out float yScale,
        out float xSum,
        out float ySum)
    {
        var largestX = 0f;
        var largestY = 0f;
        var sumX = 0f;
        var corrX = 0f;
        var sumY = 0f;
        var corrY = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var vx = x[index];
            var mx = Math.Abs(vx);
            if (mx > largestX)
                largestX = mx;
            var nextX = sumX + vx;
            corrX += Math.Abs(sumX) >= mx ? sumX - nextX + vx : vx - nextX + sumX;
            sumX = nextX;

            var vy = y[index];
            var my = Math.Abs(vy);
            if (my > largestY)
                largestY = my;
            var nextY = sumY + vy;
            corrY += Math.Abs(sumY) >= my ? sumY - nextY + vy : vy - nextY + sumY;
            sumY = nextY;
        }

        xScale = MathBlockSquareScale.Of(largestX);
        yScale = MathBlockSquareScale.Of(largestY);
        xSum = xScale == 1f ? sumX + corrX : MathBlockSquareScale.ScaledSum(x, xScale);
        ySum = yScale == 1f ? sumY + corrY : MathBlockSquareScale.ScaledSum(y, yScale);
    }

    private static float ScaledVariance(ReadOnlySpan<float> x, float scale, ReadOnlySpan<int> present, int rows, float mean)
    {
        var sum = 0f;
        if (present.IsEmpty)
        {
            for (var index = 0; index < x.Length; index++)
            {
                var difference = x[index] * scale - mean;
                sum += difference * difference;
            }
        }
        else
        {
            for (var index = 0; index < x.Length; index++)
            {
                if (present[index] == 0)
                    continue;
                var difference = x[index] * scale - mean;
                sum += difference * difference;
            }
        }

        return sum / rows;
    }

    private static float ScaledPopulationVariance(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var mean = ScaleAndSum(x, out var scale) / rows;
        return ScaledVariance(x, scale, present, rows, mean) / scale / scale;
    }

    private static float ScaledSampleVariance(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var mean = ScaleAndSum(x, out var scale) / rows;
        return MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, present, rows, mean), rows) / scale / scale;
    }

    private static float PopulationStandardDeviation(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var mean = ScaleAndSum(x, out var scale) / rows;
        return Math.Sqrt(ScaledVariance(x, scale, present, rows, mean)) / scale;
    }

    private static float SampleStandardDeviation(ReadOnlySpan<float> x, ReadOnlySpan<int> present, int rows)
    {
        var mean = ScaleAndSum(x, out var scale) / rows;
        return Math.Sqrt(MathBlockStatistics.SampleVarianceFromPopulation(ScaledVariance(x, scale, present, rows, mean), rows)) / scale;
    }

    private static void CentredProducts(
        ReadOnlySpan<float> x,
        ReadOnlySpan<float> y,
        ReadOnlySpan<int> present,
        float xScale,
        float yScale,
        float xMean,
        float yMean,
        out float products,
        out float xSquares,
        out float ySquares)
    {
        var prod = 0f;
        var xx = 0f;
        var yy = 0f;
        if (present.IsEmpty)
        {
            for (var index = 0; index < x.Length; index++)
            {
                var dx = x[index] * xScale - xMean;
                var dy = y[index] * yScale - yMean;
                prod += dx * dy;
                xx += dx * dx;
                yy += dy * dy;
            }
        }
        else
        {
            for (var index = 0; index < x.Length; index++)
            {
                if (present[index] == 0)
                    continue;
                var dx = x[index] * xScale - xMean;
                var dy = y[index] * yScale - yMean;
                prod += dx * dy;
                xx += dx * dx;
                yy += dy * dy;
            }
        }

        products = prod;
        xSquares = xx;
        ySquares = yy;
    }

    private static float Correlation(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        PairScaleAndSum(x, y, out var xScale, out var yScale, out var xSum, out var ySum);
        CentredProducts(x, y, present, xScale, yScale, xSum / rows, ySum / rows, out var products, out var xSquares, out var ySquares);
        var denominator = Math.Sqrt(xSquares / rows) * Math.Sqrt(ySquares / rows);
        return (products / rows) / denominator;
    }
}
