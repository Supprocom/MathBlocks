using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Kernels for the remaining window.* and window-valid.* sources, replacing the per-window allocating lift so every
// window operation has a direct span kernel. The 15 sources not held out by PatternResearcher (16 window forms) come
// first, followed by the remaining 4 sources; every kernel performs the exact operations of its source block in the
// same order.

internal static class MathBlockWindowRemainingKernels
{
    // 3. window.path.first-passage-index and window-valid.path.first-passage-index (non-held-out).
    internal sealed class FirstPassageIndex : MathBlockWindowKernel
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
            var threshold = inputs[1].AsScalar();
            var atOrAbove = inputs[2].AsBoolean();
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            if (!valid.IsEmpty)
                valid[(width - 1)..count].Fill(true);
            if (values.IsEmpty)
                return;

            if (atOrAbove)
            {
                for (var end = width - 1; end < count; end++)
                {
                    var window = series.Slice(end - width + 1, width);
                    var found = -1;
                    for (var index = 0; index < window.Length; index++)
                    {
                        if (window[index] >= threshold)
                        {
                            found = index;
                            break;
                        }
                    }

                    values[end] = found;
                }

                return;
            }

            for (var end = width - 1; end < count; end++)
            {
                var window = series.Slice(end - width + 1, width);
                var found = -1;
                for (var index = 0; index < window.Length; index++)
                {
                    if (window[index] <= threshold)
                    {
                        found = index;
                        break;
                    }
                }

                values[end] = found;
            }
        }
    }

    // 5. window.statistics.autocorrelation (non-held-out).
    internal sealed class Autocorrelation : MathBlockWindowKernel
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
            var lagValue = inputs[1].AsScalar();
            if (!(lagValue == Math.Truncate(lagValue) && lagValue > 0f && lagValue < width))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var lag = (int)lagValue;
            var sliceLength = width - lag;
            var series = inputs[0].AsVector().Span;
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var result = MathBlockStatistics.PearsonCorrelationSpan(
                    series.Slice(start, sliceLength),
                    series.Slice(start + lag, sliceLength));
                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // 8-15. Paired linear and weighted statistical window forms (all 8 non-held-out):
    // population-covariance, sample-covariance, pearson-correlation, linear-r-squared, linear-slope, linear-intercept,
    // weighted-mean, weighted-population-variance.
    internal sealed class PairedLinearStatistic(PairedLinearStatistic.Form form)
        : MathBlockWindowPairSliceKernel
    {
        internal enum Form
        {
            PopulationCovariance,
            SampleCovariance,
            PearsonCorrelation,
            LinearRSquared,
            LinearSlope,
            LinearIntercept,
            WeightedMean,
            WeightedPopulationVariance
        }

        protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right) => form switch
        {
            Form.PopulationCovariance => MathBlockStatistics.PopulationCovarianceSpan(left, right),
            Form.SampleCovariance => MathBlockStatistics.PopulationCovarianceSpan(left, right) * left.Length / (left.Length - 1f),
            Form.PearsonCorrelation => MathBlockStatistics.PearsonCorrelationSpan(left, right),
            Form.LinearRSquared => LinearRSquaredSpan(left, right),
            Form.LinearSlope => MathBlockStatistics.LinearSlopeSpan(left, right),
            Form.LinearIntercept => MathBlockStatistics.LinearInterceptSpan(left, right),
            Form.WeightedMean => MathBlockVectorMath.DotSpan(left, right, MathBlockWindowScratch.Products(left.Length)) / MathBlockVectorMath.SumSpan(right),
            _ => MathBlockStatistics.WeightedPopulationVarianceSpan(left, right)
        };

        private static float LinearRSquaredSpan(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
        {
            var correlation = MathBlockStatistics.PearsonCorrelationSpan(left, right);
            return correlation * correlation;
        }
    }

    // 16-17. window.statistics.population-variance and window.statistics.sample-variance.
    internal sealed class Variance(bool sample) : MathBlockWindowSliceKernel
    {
        protected override float Evaluate(ReadOnlySpan<float> window) =>
            sample ? MathBlockStatistics.SampleVarianceSpan(window) : MathBlockStatistics.PopulationVarianceSpan(window);
    }

    // 18. window.path.recurrence-rate.
    internal sealed class RecurrenceRate : MathBlockWindowKernel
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

            var series = inputs[0].AsVector().Span;
            var total = (long)width * width;
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
            {
                var window = series.Slice(end - width + 1, width);
                var recurrent = 0L;
                for (var left = 0; left < window.Length; left++)
                {
                    var leftValue = window[left];
                    for (var right = 0; right < window.Length; right++)
                    {
                        if (Math.Abs(leftValue - window[right]) <= threshold)
                            recurrent++;
                    }
                }

                MathBlockWindowSliceKernel.StoreRow(end, (float)recurrent / total, fill, values, valid);
            }
        }
    }

    // 19. window.path.longest-true-run (BooleanVector series).
    internal sealed class LongestTrueRun : MathBlockWindowKernel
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
            var flags = inputs[0].AsBooleanVector().Span;
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            if (!valid.IsEmpty)
                valid[(width - 1)..count].Fill(true);
            if (values.IsEmpty)
                return;

            for (var end = width - 1; end < count; end++)
            {
                var window = flags.Slice(end - width + 1, width);
                var maximum = 0;
                var current = 0;
                for (var index = 0; index < window.Length; index++)
                {
                    current = window[index] ? current + 1 : 0;
                    if (current > maximum)
                        maximum = current;
                }

                values[end] = maximum;
            }
        }
    }
}
