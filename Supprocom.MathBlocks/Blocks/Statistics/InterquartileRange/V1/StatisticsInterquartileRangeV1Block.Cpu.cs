namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.interquartile-range@1</c> mathematical operation.</summary>
    public static float InterquartileRange(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        if (count == 0)
        {
            return MathBlockVectorMath.QuantileOfSorted(ReadOnlySpan<float>.Empty, 0.75f) -
                   MathBlockVectorMath.QuantileOfSorted(ReadOnlySpan<float>.Empty, 0.25f);
        }

        if (count == MathBlockSampleSizes.Single)
        {
            var only = values[0];
            return only - only;
        }

        if (count == MathBlockSampleSizes.Pair)
        {
            return MathBlockVectorMath.QuantileOfPair(values[0], values[1], 0.75f) -
                   MathBlockVectorMath.QuantileOfPair(values[0], values[1], 0.25f);
        }

        var buffer = MathBlockWindowScratch.OrderValues(count);
        MathBlockVectorMath.CopyToBuffer(values, buffer);
        return InterquartileRangeInPlace(buffer, MathBlockWindowScratch.OrderWork(count));
    }

    private static float InterquartileRangeInPlace(Span<float> values, Span<float> scratch)
    {
        if (MathBlockCollectionPrimitives.NeedsStableFloatSort(values, out _))
        {
            MathBlockCollectionPrimitives.SortFloatsAscending(values, scratch);
            return MathBlockVectorMath.QuantileOfSorted(values, 0.75f) -
                   MathBlockVectorMath.QuantileOfSorted(values, 0.25f);
        }

        var count = values.Length;
        var span = count - 1;
        var position25 = 0.25f * span;
        var lower25 = (int)Math.Floor(position25);
        var upper25 = (int)Math.Ceiling(position25);
        var weight25 = position25 - lower25;
        var position75 = 0.75f * span;
        var lower75 = (int)Math.Floor(position75);
        var upper75 = (int)Math.Ceiling(position75);
        var weight75 = position75 - lower75;

        MathBlockCollectionPrimitives.SelectFloatRange(values, 0, count - 1, lower25, scratch);
        var lower25Value = values[lower25];
        float upper25Value;
        float lower75Value;
        float upper75Value;
        if (lower75 > lower25)
        {
            MathBlockCollectionPrimitives.SelectFloatRange(values, lower25 + 1, count - 1, lower75, scratch);
            upper25Value = upper25 == lower25
                ? lower25Value
                : upper25 == lower75
                    ? values[upper25]
                    : MathBlockCollectionPrimitives.MinimumFloat(values.Slice(lower25 + 1, lower75 - lower25));
            lower75Value = values[lower75];
            upper75Value = upper75 == lower75
                ? lower75Value
                : MathBlockCollectionPrimitives.MinimumFloat(values[(lower75 + 1)..]);
        }
        else
        {
            var nextValue = upper25 == lower25 && upper75 == lower25
                ? lower25Value
                : MathBlockCollectionPrimitives.MinimumFloat(values[(lower25 + 1)..]);
            upper25Value = upper25 == lower25 ? lower25Value : nextValue;
            lower75Value = lower25Value;
            upper75Value = upper75 == lower25 ? lower25Value : nextValue;
        }

        var q25 = lower25Value * (1f - weight25) + upper25Value * weight25;
        var q75 = lower75Value * (1f - weight75) + upper75Value * weight75;
        return q75 - q25;
    }
}
