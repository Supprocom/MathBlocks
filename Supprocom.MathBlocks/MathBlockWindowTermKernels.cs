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
            if (value > 0f)
            {
                var logarithm = MathBlockScalar.NaturalLogarithm(value);
                var bits = MathBlockBits32.ToBits(value);
                result[index] = bits < MathBlockBits32.ImplicitBit
                    ? MathBlockWindowReductionKernel.ScaleDownFromDouble149((double)bits * logarithm)
                    : value * logarithm;
            }
            else
            {
                result[index] = value == 0f ? 0f : float.NaN;
            }
        }
    }

    private static bool SumsToOneWithEntropy(ReadOnlySpan<float> probabilities, ReadOnlySpan<float> terms, out float entropy)
    {
        var sum = 0f;
        var correction = 0f;
        var total = 0f;
        for (var index = 0; index < probabilities.Length; index++)
        {
            var value = probabilities[index];
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
            total -= terms[index];
        }

        entropy = total;
        return Math.Abs(sum + correction - 1f) <= MathBlockPrimitives.DistributionSumTolerance;
    }

    private static bool SumsToOneWithSum(ReadOnlySpan<float> probabilities, ReadOnlySpan<float> terms, out float termSum)
    {
        var sum = 0f;
        var correction = 0f;
        var total = 0f;
        for (var index = 0; index < probabilities.Length; index++)
        {
            var value = probabilities[index];
            var next = sum + value;
            correction += Math.Abs(sum) >= Math.Abs(value) ? sum - next + value : value - next + sum;
            sum = next;
            total += terms[index];
        }

        termSum = total;
        return Math.Abs(sum + correction - 1f) <= MathBlockPrimitives.DistributionSumTolerance;
    }

    private static float Sum(ReadOnlySpan<float> window)
    {
        var sum = 0f;
        for (var index = 0; index < window.Length; index++)
            sum += window[index];
        return sum;
    }

    // window.information.shannon-entropy and binary-shannon-entropy.
    internal sealed class ShannonEntropy(bool binary) : MathBlockWindowPresentKernel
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
            var filled = MathBlockWindowPresentKernel.Present(series, present);
            if (!MathBlockWindowReductionKernel.HasAnyAtLeastTinyLimit(filled))
            {
                MathBlockWindowSliceKernel.FillPrefix(series.Length, fill, values, valid);
                return;
            }

            var scratch = Terms(series.Length);
            EntropyTerms(filled, scratch);
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            var lastNonTiny = MathBlockWindowReductionKernel.LastAtLeastTinyLimit(filled, width - 1);
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < series.Length; end++)
            {
                if ((MathBlockBits32.ToBits(filled[end]) & MathBlockBits32.MagnitudeMask) >= MathBlockWindowReductionKernel.TinyLimitBits)
                    lastNonTiny = end;
                var start = end - width + 1;
                var result = float.NaN;
                if (slots.Next(end) != 0 && lastNonTiny >= start && SumsToOneWithEntropy(filled.Slice(start, width), scratch.Slice(start, width), out var entropy))
                    result = binary ? entropy / MathBlockProbability.NaturalLogTwo : entropy;

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.information.renyi-entropy and tsallis-entropy; order 1 is the Shannon entropy.
    internal sealed class OrderedEntropy(bool tsallis) : MathBlockWindowPresentKernel
    {
        protected override bool HasParameter => true;

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        protected override void Rows(
            ReadOnlySpan<float> series,
            float order,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            var count = series.Length;
            if (!(order > 0f))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var filled = MathBlockWindowPresentKernel.Present(series, present);
            if (!MathBlockWindowReductionKernel.HasAnyAtLeastTinyLimit(filled))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var scratch = Terms(count);
            if (order == 1f)
            {
                EntropyTerms(filled, scratch);
            }
            else
            {
                MathBlockSingleElementaryVector.Power(filled, order, scratch);
                for (var index = 0; index < filled.Length; index++)
                {
                    if (!(filled[index] >= 0f))
                        scratch[index] = float.NaN;
                }
            }

            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            var lastNonTiny = MathBlockWindowReductionKernel.LastAtLeastTinyLimit(filled, width - 1);
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < count; end++)
            {
                if ((MathBlockBits32.ToBits(filled[end]) & MathBlockBits32.MagnitudeMask) >= MathBlockWindowReductionKernel.TinyLimitBits)
                    lastNonTiny = end;
                var start = end - width + 1;
                var result = float.NaN;
                if (slots.Next(end) != 0 && lastNonTiny >= start)
                {
                    if (order == 1f)
                    {
                        if (SumsToOneWithEntropy(filled.Slice(start, width), scratch.Slice(start, width), out var entropy))
                            result = entropy;
                    }
                    else if (SumsToOneWithSum(filled.Slice(start, width), scratch.Slice(start, width), out var sum))
                    {
                        result = tsallis ? (1f - sum) / (order - 1f) : MathBlockScalar.NaturalLogarithm(sum) / (1f - order);
                    }
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.path.power-variation: the term of a row is |x - previous present x|^order, and a window adds the terms of its
    // present rows after the first.
    internal sealed class PowerVariation : MathBlockWindowPresentKernel
    {
        protected override bool HasParameter => true;

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        protected override void Rows(
            ReadOnlySpan<float> series,
            float order,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            var count = series.Length;
            if (!(order > 0f))
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var scratch = Terms(count);
            var previous = -1;
            for (var index = 0; index < count; index++)
            {
                if (!present.IsEmpty && present[index] == 0)
                {
                    scratch[index] = 0f;
                    continue;
                }

                scratch[index] = previous < 0 ? 0f : Math.Abs(series[index] - series[previous]);
                previous = index;
            }

            MathBlockSingleElementaryVector.Power(scratch, order, scratch);

            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < count; end++)
            {
                var result = float.NaN;
                if (slots.Next(end) != 0)
                {
                    var head = end - width + 1;
                    while (!present.IsEmpty && present[head] == 0)
                        head++;
                    result = Sum(scratch.Slice(head + 1, end - head));
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.statistics.raw-moment: the term of row i is x[i]^order.
    internal sealed class RawMoment : MathBlockWindowPresentKernel
    {
        protected override bool HasParameter => true;

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        protected override void Rows(
            ReadOnlySpan<float> series,
            float orderValue,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            var count = series.Length;
            if (!(orderValue is >= int.MinValue and <= int.MaxValue && orderValue == Math.Truncate(orderValue)) || (int)orderValue < 0)
            {
                MathBlockWindowSliceKernel.FillPrefix(count, fill, values, valid);
                return;
            }

            var order = (int)orderValue;
            var scratch = Terms(count);
            if (present.IsEmpty)
            {
                MathBlockSingleElementaryVector.Power(series[..count], order, scratch);
            }
            else
            {
                for (var index = 0; index < count; index++)
                    scratch[index] = present[index] != 0 ? series[index] : 0f;
                MathBlockSingleElementaryVector.Power(scratch, order, scratch);
                if (order == 0)
                {
                    for (var index = 0; index < count; index++)
                    {
                        if (present[index] == 0)
                            scratch[index] = 0f;
                    }
                }
            }
            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < count; end++)
            {
                var rows = slots.Next(end);
                var result = rows != 0 ? Sum(scratch.Slice(end - width + 1, width)) / rows : float.NaN;
                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.statistics.central-moment: the power depends on the window's mean, so it is taken per window and value,
    // by the multiplications of the source's integer power, chosen once for the run.
    internal sealed class CentralMoment : MathBlockWindowPresentKernel
    {
        private const int
            FirstOrder = 1,
            SecondOrder = 2,
            ThirdOrder = 3,
            FourthOrder = 4;

        protected override bool HasParameter => true;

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

        protected override void Rows(
            ReadOnlySpan<float> series,
            float orderValue,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
        {
            if (!(orderValue is >= int.MinValue and <= int.MaxValue && orderValue == Math.Truncate(orderValue)) || (int)orderValue < 0)
            {
                MathBlockWindowSliceKernel.FillPrefix(series.Length, fill, values, valid);
                return;
            }

            MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
            if (present.IsEmpty)
                Powers<EveryRow>(series, (int)orderValue, present, width, maxMissing, fill, values, valid);
            else
                Powers<PresentRows>(series, (int)orderValue, present, width, maxMissing, fill, values, valid);
        }

        private static void Powers<TRows>(
            ReadOnlySpan<float> series,
            int order,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
            where TRows : struct, IRows
        {
            switch (order)
            {
                case 0:
                    Windows<Zeroth, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
                case FirstOrder:
                    Windows<First, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
                case SecondOrder:
                    Windows<Second, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
                case ThirdOrder:
                    Windows<Third, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
                case FourthOrder:
                    Windows<Fourth, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
                default:
                    Windows<Higher, TRows>(series, order, present, width, maxMissing, fill, values, valid);
                    break;
            }
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static void Windows<TPower, TRows>(
            ReadOnlySpan<float> series,
            int order,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
            where TPower : struct, IPower
            where TRows : struct, IRows
        {
            var filled = MathBlockWindowPresentKernel.Present(series, present);
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < series.Length; end++)
            {
                var start = end - width + 1;
                var rows = slots.Next(end);
                var result = float.NaN;
                if (rows != 0)
                {
                    var window = filled.Slice(start, width);
                    var mean = MathBlockVectorMath.SumSpan(window) / rows;
                    var sum = 0f;
                    for (var index = 0; index < window.Length; index++)
                    {
                        if (TRows.Includes(present, start + index))
                            sum += TPower.Apply(window[index] - mean, order);
                    }

                    result = sum / rows;
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }
    }

    // window.path.maximum-relative-decline. While the running maximum stays at one positive value, the rounded
    // (maximum - x) / maximum does not decrease as x decreases, so the largest of a run of rows is that of its smallest
    // value: one division per new maximum and one at the end give the source's bits. A negative maximum gives no positive
    // decline. At a zero maximum the source divides by zero: 0 / 0 or +inf make the window invalid, -inf is never the
    // largest.
    internal sealed class MaximumRelativeDecline : MathBlockWindowPresentKernel
    {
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
            if (present.IsEmpty)
                Windows<EveryRow>(series, present, width, maxMissing, fill, values, valid);
            else
                Windows<PresentRows>(series, present, width, maxMissing, fill, values, valid);
        }

        [MethodImpl(MethodImplOptions.AggressiveOptimization)]
        private static void Windows<TRows>(
            ReadOnlySpan<float> series,
            ReadOnlySpan<int> present,
            int width,
            int maxMissing,
            float fill,
            Span<float> values,
            Span<bool> valid)
            where TRows : struct, IRows
        {
            var slots = new MathBlockPresentSlots(present, width, maxMissing);
            for (var end = width - 1; end < series.Length; end++)
            {
                var result = float.NaN;
                if (slots.Next(end) != 0)
                {
                    var head = end - width + 1;
                    while (!TRows.Includes(present, head))
                        head++;
                    result = Decline<TRows>(series, present, head, end);
                }

                MathBlockWindowSliceKernel.StoreRow(end, result, fill, values, valid);
            }
        }

        // The decline of the present rows head .. end, of which head is the first.
        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static float Decline<TRows>(ReadOnlySpan<float> series, ReadOnlySpan<int> present, int head, int end)
            where TRows : struct, IRows
        {
            var maximum = series[head];
            var lowest = maximum;
            var decline = 0f;
            for (var index = head + 1; index <= end; index++)
            {
                if (!TRows.Includes(present, index))
                    continue;
                var value = series[index];
                if (value > maximum)
                {
                    if (lowest < maximum && maximum > 0f)
                        decline = Math.Max(decline, RelativeDecline(maximum, lowest));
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
                decline = Math.Max(decline, RelativeDecline(maximum, lowest));
            return decline;
        }

        [MethodImpl(MethodImplOptions.AggressiveInlining)]
        private static float RelativeDecline(float maximum, float lowest)
        {
            if (MathBlockBits32.ToBits(maximum) < MathBlockWindowReductionKernel.TinyLimitBits
                && (MathBlockBits32.ToBits(lowest) & MathBlockBits32.MagnitudeMask) < MathBlockWindowReductionKernel.TinyLimitBits)
            {
                var scaledMax = MathBlockSimd.ScaleUp(maximum);
                return (scaledMax - MathBlockSimd.ScaleUp(lowest)) / scaledMax;
            }

            return (maximum - lowest) / maximum;
        }
    }

    // Which rows a window walks: every row, or the present ones. A type parameter, so the walk over every row has no test.
    private interface IRows
    {
        static abstract bool Includes(ReadOnlySpan<int> present, int row);
    }

    private readonly struct EveryRow : IRows
    {
        public static bool Includes(ReadOnlySpan<int> present, int row) => true;
    }

    private readonly struct PresentRows : IRows
    {
        public static bool Includes(ReadOnlySpan<int> present, int row) => present[row] != 0;
    }
}
