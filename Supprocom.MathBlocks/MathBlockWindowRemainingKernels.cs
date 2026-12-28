using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Kernels for the remaining window.* and window-valid.* sources, replacing the per-window allocating lift so every
// window operation has a direct span kernel. The first 15 sources (16 window forms) are followed by the remaining 4
// sources; every kernel performs the exact operations of its source block in the same order.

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
    internal sealed class Autocorrelation : MathBlockWindowPresentKernel
    {
        protected override bool HasParameter => true;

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
            var count = series.Length;
            if (!(parameter == Math.Truncate(parameter) && parameter > 0f && parameter < width))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var lag = (int)parameter;
            var masked = !present.IsEmpty;
            var held = masked ? MathBlockWindowPackedRows.First(series, present) : series;
            var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
            {
                through += masked ? present[end] : 1;
                var rows = slots.Next(end);
                var result = float.NaN;
                if (lag < rows)
                {
                    var start = through - rows;
                    var sliceLength = rows - lag;
                    result = MathBlockWindowReductionKernel.PearsonCorrelation(
                        held.Slice(start, sliceLength),
                        held.Slice(start + lag, sliceLength));
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // 8-15. The weighted window forms; the paired linear ones are MathBlockWindowReductionKernel.
    internal sealed class PairedLinearStatistic(PairedLinearStatistic.Form form)
        : MathBlockWindowPairSliceKernel
    {
        internal enum Form
        {
            WeightedMean,
            WeightedPopulationVariance
        }

        protected override float Evaluate(ReadOnlySpan<float> left, ReadOnlySpan<float> right) => form switch
        {
            Form.WeightedMean => MathBlockStatistics.WeightedMeanSpan(left, right),
            _ => MathBlockStatistics.WeightedPopulationVarianceSpan(left, right)
        };
    }

    // 19. window.path.longest-true-run (BooleanVector series).
    internal sealed class LongestTrueRun : MathBlockWindowPresentSeriesKernel
    {
        internal override void Run(
            object? prepared,
            IReadOnlyList<MathBlockValue> inputs,
            int count,
            int width,
            float fill,
            Span<float> values,
            Span<bool> valid) =>
            Rows(inputs[0].AsBooleanVector().Span[..count], default, width, 0, fill, values, valid);

        internal override void RunPresent(
            ReadOnlySpan<MathBlockValue> inputs,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid) =>
            Rows(inputs[0].AsBooleanVector().Span, present, width, maxMissing, fill, values, valid);

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static void Rows(
            ReadOnlySpan<bool> flags,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            var masked = !present.IsEmpty;
            var held = masked ? MathBlockWindowPackedRows.Flags(flags, present) : flags;
            var through = masked ? MathBlockWindowPackedRows.Before(present, width) : width - 1;
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < flags.Length; end++)
            {
                through += masked ? present[end] : 1;
                var rows = slots.Next(end);
                var maximum = 0;
                var current = 0;
                for (var index = through - rows; index < through; index++)
                {
                    if (held[index])
                    {
                        current++;
                        if (current > maximum)
                            maximum = current;
                    }
                    else
                    {
                        current = 0;
                    }
                }

                if (!values.IsEmpty)
                    values[end] = rows != 0 ? maximum : fill;
                if (!valid.IsEmpty)
                    valid[end] = rows != 0;
            }
        }
    }
}
