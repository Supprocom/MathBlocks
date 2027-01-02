namespace Supprocom.MathBlocks;

internal static partial class MathBlockStatistics
{
    /// <summary>Computes the <c>statistics.median-absolute-deviation@1</c> mathematical operation.</summary>
    public static float MedianAbsoluteDeviation(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        if (count == 0)
            return MathBlockVectorMath.QuantileOfSorted(ReadOnlySpan<float>.Empty, 0.5f);
        if (count == MathBlockSampleSizes.Single)
        {
            var only = values[0];
            return Math.Abs(only - only);
        }

        if (count == MathBlockSampleSizes.Pair)
            return MedianAbsoluteDeviationOfPair(values[0], values[1]);

        var buffer = MathBlockWindowScratch.OrderValues(count);
        MathBlockVectorMath.CopyToBuffer(values, buffer);
        var scratch = MathBlockWindowScratch.OrderWork(count);
        var needsStable = MathBlockCollectionPrimitives.NeedsStableFloatSort(buffer, out var hasNonFinite);
        var median = MathBlockVectorMath.MedianInPlace(buffer, scratch, needsStable);
        if (!hasNonFinite)
        {
            for (var index = 0; index < count; index++)
                buffer[index] = Math.Abs(buffer[index] - median);
            return MathBlockVectorMath.MedianInPlace(buffer, scratch, needsStableSort: false);
        }

        var deviations = MathBlockWindowScratch.OrderDeviations(count);
        if (MathBlockVectorMath.TryGetSpan(values, out var span))
        {
            for (var index = 0; index < count; index++)
                deviations[index] = Math.Abs(span[index] - median);
        }
        else
        {
            for (var index = 0; index < count; index++)
                deviations[index] = Math.Abs(values[index] - median);
        }

        return MathBlockVectorMath.QuantileInPlace(deviations, 0.5f, scratch);
    }

    private static float MedianAbsoluteDeviationOfPair(float first, float second)
    {
        var low = first;
        var high = second;
        if (high < low)
            (low, high) = (high, low);
        var median = low * 0.5f + high * 0.5f;
        var firstDeviation = Math.Abs(first - median);
        var secondDeviation = Math.Abs(second - median);
        if (secondDeviation < firstDeviation)
            (firstDeviation, secondDeviation) = (secondDeviation, firstDeviation);
        return firstDeviation * 0.5f + secondDeviation * 0.5f;
    }
}
