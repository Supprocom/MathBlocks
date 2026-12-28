using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// The window sum, mean, variances, standard deviations, covariances, correlation and regressions, plain and masked in one
// route: each row walks its window in order, an absent row contributes nothing, and the count of present rows divides.
// A window with every row present runs the source's own code path without presence checks, so the plain form is the
// masked one with every row present. Scale finding and compensated summation are fused into one pass (falling back to
// MathBlockSquareScale.ScaledSum only when a window needs a non-unit scale), and centred products and squares are
// accumulated together in one pass.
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
        Form.PopulationVariance => ScaledPopulationVariance(x, present, rows),
        Form.SampleVariance => ScaledSampleVariance(x, present, rows),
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

    private static void PairSum(ReadOnlySpan<float> x, ReadOnlySpan<float> y, out float xSum, out float ySum)
    {
        var sumX = 0f;
        var corrX = 0f;
        var sumY = 0f;
        var corrY = 0f;
        for (var index = 0; index < x.Length; index++)
        {
            var vx = x[index];
            var nextX = sumX + vx;
            corrX += Math.Abs(sumX) >= Math.Abs(vx) ? sumX - nextX + vx : vx - nextX + sumX;
            sumX = nextX;

            var vy = y[index];
            var nextY = sumY + vy;
            corrY += Math.Abs(sumY) >= Math.Abs(vy) ? sumY - nextY + vy : vy - nextY + sumY;
            sumY = nextY;
        }

        xSum = sumX + corrX;
        ySum = sumY + corrY;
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

    private static void ScaleAndSumLeftPair(
        ReadOnlySpan<float> x,
        ReadOnlySpan<float> y,
        out float xScale,
        out float xSum,
        out float ySum)
    {
        var largestX = 0f;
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
            var nextY = sumY + vy;
            corrY += Math.Abs(sumY) >= Math.Abs(vy) ? sumY - nextY + vy : vy - nextY + sumY;
            sumY = nextY;
        }

        xScale = MathBlockSquareScale.Of(largestX, MathBlockSquareScale.SlopeHighExponent);
        xSum = xScale == 1f ? sumX + corrX : MathBlockSquareScale.ScaledSum(x, xScale);
        ySum = sumY + corrY;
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

    // Covariance is not scaled: linear values keep their scale of 1.
    private static float Covariance(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        PairSum(x, y, out var xSum, out var ySum);
        var xMean = xSum / rows;
        var yMean = ySum / rows;
        var sum = 0f;
        if (present.IsEmpty)
        {
            for (var index = 0; index < x.Length; index++)
                sum += (x[index] - xMean) * (y[index] - yMean);
        }
        else
        {
            for (var index = 0; index < x.Length; index++)
            {
                // UGG override: UGG3105
                // Why: absent slots are excluded from the covariance sum by the presence mask; the denominator uses the present row count.
                if (present[index] == 0)
                    continue;
                sum += (x[index] - xMean) * (y[index] - yMean);
            }
        }

        return sum / rows;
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

    private static void CentredProductsLeft(
        ReadOnlySpan<float> x,
        ReadOnlySpan<float> y,
        ReadOnlySpan<int> present,
        float xScale,
        float xMean,
        float yMean,
        out float products,
        out float xSquares)
    {
        var prod = 0f;
        var xx = 0f;
        if (present.IsEmpty)
        {
            for (var index = 0; index < x.Length; index++)
            {
                var dx = x[index] * xScale - xMean;
                var dy = y[index] - yMean;
                prod += dx * dy;
                xx += dx * dx;
            }
        }
        else
        {
            for (var index = 0; index < x.Length; index++)
            {
                if (present[index] == 0)
                    continue;
                var dx = x[index] * xScale - xMean;
                var dy = y[index] - yMean;
                prod += dx * dy;
                xx += dx * dx;
            }
        }

        products = prod;
        xSquares = xx;
    }

    private static float Correlation(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        PairScaleAndSum(x, y, out var xScale, out var yScale, out var xSum, out var ySum);
        CentredProducts(x, y, present, xScale, yScale, xSum / rows, ySum / rows, out var products, out var xSquares, out var ySquares);
        var denominator = Math.Sqrt(xSquares / rows) * Math.Sqrt(ySquares / rows);
        return (products / rows) / denominator;
    }

    // Only x, which enters squared, is scaled.
    private static float Slope(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        ScaleAndSumLeftPair(x, y, out var xScale, out var xSum, out var ySum);
        CentredProductsLeft(x, y, present, xScale, xSum / rows, ySum / rows, out var products, out var xSquares);
        return (products / rows) / (xSquares / rows) * xScale;
    }

    // Only x, which enters squared, is scaled.
    private static float Intercept(ReadOnlySpan<float> x, ReadOnlySpan<float> y, ReadOnlySpan<int> present, int rows)
    {
        ScaleAndSumLeftPair(x, y, out var xScale, out var xSum, out var ySum);
        var xMean = xSum / rows;
        var yMean = ySum / rows;
        CentredProductsLeft(x, y, present, xScale, xMean, yMean, out var products, out var xSquares);
        var slope = (products / rows) / (xSquares / rows);
        return yMean - slope * xMean;
    }
}
