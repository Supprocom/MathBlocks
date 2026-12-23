using System.Runtime.CompilerServices;

namespace Supprocom.MathBlocks;

// Kernels of the window forms whose per-value work (a logarithm or a power) depends only on the value: the work is done
// once per series element into a term array, and every window adds the stored terms in the order the source adds them,
// so the bits are the source's. A value outside the domain of the source gets a NaN term, which makes the sum, and with
// it the row, invalid.
internal static class MathBlockWindowTermKernels
{
    // The terms of one series, reused across widths and runs on the thread.
    [ThreadStatic]
    private static float[]? terms;

    private static Span<float> Terms(int count)
    {
        if (terms is null || terms.Length < count)
            terms = new float[count];
        return terms.AsSpan(0, count);
    }

    // p log p for p > 0, 0 for p = 0, NaN outside the domain.
    private static void EntropyTerms(ReadOnlySpan<float> series, Span<float> result)
    {
        for (var index = 0; index < series.Length; index++)
        {
            var value = series[index];
            result[index] = value > 0f
                ? value * MathBlockScalar.NaturalLogarithm(value)
                : value == 0f ? 0f : float.NaN;
        }
    }

    private static bool SumsToOne(ReadOnlySpan<float> window) =>
        Math.Abs(MathBlockVectorMath.SumSpan(window) - 1f) <= MathBlockPrimitives.DistributionSumTolerance;

    private static float Entropy(ReadOnlySpan<float> window)
    {
        var entropy = 0f;
        for (var index = 0; index < window.Length; index++)
            entropy -= window[index];
        return entropy;
    }

    private static float Sum(ReadOnlySpan<float> window)
    {
        var sum = 0f;
        for (var index = 0; index < window.Length; index++)
            sum += window[index];
        return sum;
    }

    // window.information.shannon-entropy and binary-shannon-entropy.
    internal sealed class ShannonEntropy(bool binary) : MathBlockWindowKernel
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
            var scratch = Terms(count);
            EntropyTerms(series, scratch);
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var result = float.NaN;
                if (SumsToOne(series.Slice(start, width)))
                {
                    result = Entropy(scratch.Slice(start, width));
                    if (binary)
                        result /= MathBlockProbability.NaturalLogTwo;
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.information.renyi-entropy and tsallis-entropy; order 1 is the Shannon entropy.
    internal sealed class OrderedEntropy(bool tsallis) : MathBlockWindowKernel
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
            var order = inputs[1].AsScalar();
            if (!(order > 0f))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var series = inputs[0].AsVector().Span;
            var scratch = Terms(count);
            if (order == 1f)
            {
                EntropyTerms(series, scratch);
            }
            else
            {
                for (var index = 0; index < series.Length; index++)
                    scratch[index] = series[index] >= 0f ? MathBlockScalar.Power(series[index], order) : float.NaN;
            }

            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
            {
                var start = end - width + 1;
                var result = float.NaN;
                if (SumsToOne(series.Slice(start, width)))
                {
                    if (order == 1f)
                    {
                        result = Entropy(scratch.Slice(start, width));
                    }
                    else
                    {
                        var sum = Sum(scratch.Slice(start, width));
                        result = tsallis ? (1f - sum) / (order - 1f) : MathBlockScalar.NaturalLogarithm(sum) / (1f - order);
                    }
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.path.power-variation: the term of row i is |x[i] - x[i - 1]|^order, and a window adds its width - 1 last terms.
    internal sealed class PowerVariation : MathBlockWindowKernel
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
            var order = inputs[1].AsScalar();
            if (!(order > 0f))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var series = inputs[0].AsVector().Span;
            var scratch = Terms(count);
            scratch[0] = 0f;
            for (var index = 1; index < series.Length; index++)
                scratch[index] = MathBlockScalar.Power(Math.Abs(series[index] - series[index - 1]), order);
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
                MathBlockWindowSliceKernel.StoreRow(end, Sum(scratch.Slice(end - width + 2, width - 1)), fill, values, valid);
        }
    }

    // window.statistics.raw-moment: the term of row i is x[i]^order.
    internal sealed class RawMoment : MathBlockWindowKernel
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
            var orderValue = inputs[1].AsScalar();
            if (!(orderValue is >= int.MinValue and <= int.MaxValue && orderValue == Math.Truncate(orderValue)) || (int)orderValue < 0)
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var order = (int)orderValue;
            var series = inputs[0].AsVector().Span;
            var scratch = Terms(count);
            for (var index = 0; index < series.Length; index++)
                scratch[index] = MathBlockScalar.Power(series[index], order);
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            for (var end = width - 1; end < count; end++)
                MathBlockWindowSliceKernel.StoreRow(end, Sum(scratch.Slice(end - width + 1, width)) / width, fill, values, valid);
        }
    }

    // window.statistics.central-moment: the power depends on the window's mean, so it is taken per window and value,
    // by the multiplications of the source's integer power, chosen once for the run.
    internal sealed class CentralMoment : MathBlockWindowKernel
    {
        // Below this magnitude a square is 0 (d * d < 2^-150), so for an order of 2 or more the term is a zero, which
        // leaves the sum as it is. Skipping it also keeps subnormal arithmetic off the data of tiny values.
        private static readonly float SquareVanishes = BitConverter.Int32BitsToSingle((127 - 75) << 23);

        private interface IPower
        {
            static abstract float Apply(float value, int order);
        }

        private readonly struct Zeroth : IPower
        {
            public static float Apply(float value, int order) => 1f;
        }

        private readonly struct First : IPower
        {
            public static float Apply(float value, int order) => value;
        }

        private readonly struct Second : IPower
        {
            public static float Apply(float value, int order) => Math.Abs(value) < SquareVanishes ? 0f : value * value;
        }

        private readonly struct Third : IPower
        {
            public static float Apply(float value, int order) => Math.Abs(value) < SquareVanishes ? 0f : value * (value * value);
        }

        private readonly struct Fourth : IPower
        {
            public static float Apply(float value, int order)
            {
                if (Math.Abs(value) < SquareVanishes)
                    return 0f;
                var square = value * value;
                return square * square;
            }
        }

        private readonly struct Higher : IPower
        {
            public static float Apply(float value, int order)
            {
                if (Math.Abs(value) < SquareVanishes)
                    return 0f;
                var powerBase = value;
                var result = 1f;
                for (var remaining = order; ;)
                {
                    if ((remaining & 1) != 0)
                        result *= powerBase;
                    remaining >>= 1;
                    if (remaining == 0)
                        return result;
                    powerBase *= powerBase;
                }
            }
        }

        internal override void Run(
            object? prepared,
            IReadOnlyList<MathBlockValue> inputs,
            int count,
            int width,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            var orderValue = inputs[1].AsScalar();
            if (!(orderValue is >= int.MinValue and <= int.MaxValue && orderValue == Math.Truncate(orderValue)) || (int)orderValue < 0)
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var order = (int)orderValue;
            var series = inputs[0].AsVector().Span;
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            switch (order)
            {
                case 0:
                    Rows<Zeroth>(series, order, count, width, fill, values, valid);
                    break;
                case 1:
                    Rows<First>(series, order, count, width, fill, values, valid);
                    break;
                case 2:
                    Rows<Second>(series, order, count, width, fill, values, valid);
                    break;
                case 3:
                    Rows<Third>(series, order, count, width, fill, values, valid);
                    break;
                case 4:
                    Rows<Fourth>(series, order, count, width, fill, values, valid);
                    break;
                default:
                    Rows<Higher>(series, order, count, width, fill, values, valid);
                    break;
            }
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static void Rows<TPower>(
            ReadOnlySpan<float> series,
            int order,
            int count,
            int width,
            float fill,
            Span<float> values,
            Span<bool> valid)
            where TPower : struct, IPower
        {
            for (var end = width - 1; end < count; end++)
            {
                var window = series.Slice(end - width + 1, width);
                var mean = MathBlockVectorMath.MeanSpan(window);
                var sum = 0f;
                for (var index = 0; index < window.Length; index++)
                    sum += TPower.Apply(window[index] - mean, order);
                MathBlockWindowSliceKernel.StoreRow(end, sum / width, fill, values, valid);
            }
        }
    }

    // window.path.maximum-relative-decline. While the running maximum stays at one positive value, the rounded
    // (maximum - x) / maximum does not decrease as x decreases, so the largest of a run of rows is that of its smallest
    // value: one division per new maximum and one at the end give the source's bits. A negative maximum gives no positive
    // decline. At a zero maximum the source divides by zero: 0 / 0 or +inf make the window invalid, -inf is never the
    // largest.
    internal sealed class MaximumRelativeDecline : MathBlockWindowSliceKernel
    {
        protected override float Evaluate(ReadOnlySpan<float> window)
        {
            var maximum = window[0];
            var lowest = maximum;
            var decline = 0f;
            for (var index = 1; index < window.Length; index++)
            {
                var value = window[index];
                if (value > maximum)
                {
                    if (lowest < maximum && maximum > 0f)
                        decline = Math.Max(decline, (maximum - lowest) / maximum);
                    maximum = value;
                    lowest = value;
                    if (value == 0f)
                        return float.NaN;
                }
                else
                {
                    if (value < lowest)
                        lowest = value;
                    if (maximum == 0f && (value == 0f || !float.IsNegative(maximum)))
                        return float.NaN;
                }
            }

            if (lowest < maximum && maximum > 0f)
                decline = Math.Max(decline, (maximum - lowest) / maximum);
            return decline;
        }
    }
}
