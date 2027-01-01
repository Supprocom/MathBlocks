namespace Supprocom.MathBlocks;

// The kernel of window.statistics.theil-sen-slope runs the shared MathBlockTheilSen core over eight fixed distances per
// window (all pairs up to width nine). The exact full-pair helpers below remain for MathBlockStatistics.TheilSenSlope.
internal sealed unsafe class MathBlockWindowTheilSenSlopeKernel : MathBlockWindowKernel
{
    internal override void Run(
        object? prepared,
        IReadOnlyList<MathBlockValue> inputs,
        int count,
        int width,
        float fill,
        Span<float> values,
        Span<bool> valid)
    {
        var first = inputs[0].AsVector().Span;
        var second = inputs[1].AsVector().Span;
        MathBlockWindowSliceKernel.FillPrefix(width - 1, fill, values, valid);
        // UGG override: UGG7001
        // Why: a Theil-Sen slope needs at least 2 points to form one pair.
        if (width < 2)
        {
            for (var end = width - 1; end < count; end++)
                MathBlockWindowSliceKernel.StoreRow(end, float.NaN, fill, values, valid);
            return;
        }

        float* held = stackalloc float[MathBlockTheilSen.FloatState];
        int* tally = stackalloc int[MathBlockTheilSen.IntState];
        fixed (float* x = first)
        fixed (float* y = second)
        {
            for (var end = width - 1; end < count; end++)
            {
                if (end == width - 1)
                    MathBlockTheilSen.Begin(x, y, end, width, held, tally);
                else
                    MathBlockTheilSen.Advance(x, y, end, width, held, tally);
                var result = 0.0f;
                var computed = MathBlockTheilSen.Value(x, y, end, width, held, tally, &result);
                MathBlockWindowSliceKernel.StoreRow(end, computed ? result : float.NaN, fill, values, valid);
            }
        }
    }

    internal static float EvaluateSlopes(ReadOnlySpan<float> left, ReadOnlySpan<float> right)
    {
        var capacity = checked((int)((long)left.Length * (left.Length - 1L) / 2L));
        if (capacity == 0)
            return float.NaN;
        var slopes = MathBlockWindowScratch.Pairs(capacity);
        if (right.Length < left.Length)
            return EvaluateSlopesShortRight(left, right, slopes);

        var slopeCount = 0;
        var hasPositiveZero = false;
        var hasNegativeZero = false;
        for (var first = 0; first < left.Length; first++)
        {
            var xFirst = left[first];
            var yFirst = right[first];
            for (var second = first + 1; second < left.Length; second++)
            {
                var difference = left[second] - xFirst;
                if (!Math.IsFinite(difference))
                    return float.NaN;
                if (difference != 0f)
                {
                    var rise = right[second] - yFirst;
                    var slope = rise / difference;
                    if (!Math.IsFinite(rise) || !Math.IsFinite(slope))
                        return float.NaN;
                    if (slope == 0f)
                    {
                        if (BitConverter.SingleToInt32Bits(slope) < 0)
                            hasNegativeZero = true;
                        else
                            hasPositiveZero = true;
                    }

                    slopes[slopeCount++] = slope;
                }
            }
        }

        return slopeCount == 0
            ? float.NaN
            : MedianFiniteSlopes(slopes[..slopeCount], hasPositiveZero && hasNegativeZero);
    }

    internal static float MedianFiniteSlopes(Span<float> filled, bool hasMixedZeros)
    {
        if (hasMixedZeros)
        {
            var work = MathBlockWindowScratch.PairWork(filled.Length)[..filled.Length];
            MathBlockCollectionPrimitives.SortFloatsAscending(filled, work);
            return MathBlockVectorMath.QuantileOfSorted(filled, 0.5f);
        }

        return MedianFiniteWithoutMixedZeros(filled);
    }

    private static float EvaluateSlopesShortRight(ReadOnlySpan<float> left, ReadOnlySpan<float> right, Span<float> slopes)
    {
        var slopeCount = 0;
        var hasPositiveZero = false;
        var hasNegativeZero = false;
        for (var first = 0; first < left.Length; first++)
        {
            var xFirst = left[first];
            for (var second = first + 1; second < left.Length; second++)
            {
                var difference = left[second] - xFirst;
                if (!Math.IsFinite(difference))
                    return float.NaN;
                if (difference != 0f)
                {
                    var rise = right[second] - right[first];
                    var slope = rise / difference;
                    if (!Math.IsFinite(rise) || !Math.IsFinite(slope))
                        return float.NaN;
                    if (slope == 0f)
                    {
                        if (BitConverter.SingleToInt32Bits(slope) < 0)
                            hasNegativeZero = true;
                        else
                            hasPositiveZero = true;
                    }

                    slopes[slopeCount++] = slope;
                }
            }
        }

        return slopeCount == 0
            ? float.NaN
            : MedianFiniteSlopes(slopes[..slopeCount], hasPositiveZero && hasNegativeZero);
    }

    // Exact median of finite values without mixed +0.0/-0.0: every equal pair is bit-identical, so linear-time selection matches stable sorting bit for bit.
    private static float MedianFiniteWithoutMixedZeros(Span<float> values)
    {
        var count = values.Length;
        // UGG override: UGG7001
        // Why: a single slope value is its own median without partitioning.
        if (count == 1)
            return values[0];
        var position = 0.5f * (count - 1);
        var lower = (int)position;
        var upper = (count & 1) == 0 ? lower + 1 : lower;
        SelectAt(values, lower);
        var lowerValue = values[lower];
        if (lower == upper)
            return lowerValue;
        var upperValue = values[upper];
        for (var index = upper + 1; index < count; index++)
        {
            if (values[index] < upperValue)
                upperValue = values[index];
        }

        var weight = position - lower;
        return (lowerValue * (1f - weight)) + (upperValue * weight);
    }

    private static void SelectAt(Span<float> values, int target)
    {
        var left = 0;
        var right = values.Length - 1;
        while (left < right)
        {
            var middle = left + ((right - left) >> 1);
            var a = values[left];
            var b = values[middle];
            var c = values[right];
            var pivot = a < b
                ? (b < c ? b : (a < c ? c : a))
                : (a < c ? a : (b < c ? c : b));
            var i = left;
            var j = right;
            while (i <= j)
            {
                while (values[i] < pivot)
                    i++;
                while (values[j] > pivot)
                    j--;
                if (i <= j)
                {
                    var tmp = values[i];
                    values[i] = values[j];
                    values[j] = tmp;
                    i++;
                    j--;
                }
            }

            if (target <= j)
                right = j;
            else if (target >= i)
                left = i;
            else
                return;
        }
    }
}
