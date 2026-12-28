namespace Supprocom.MathBlocks;

// The pseudomedian from a few values of the data in ascending order. The samples are the values at Count ranks spread evenly
// over the sorted data, the upper half the mirror image of the lower, so that negating the data negates the samples. Up to
// Samples values the samples are the data, and the result is the median of the pair averages (v[i] + v[j]) / 2 over i <= j.
// Above, it is the mean of the pair averages at 0.47 and 0.53 of the samples' pair averages: the middle of a narrow band, so
// that a jump of the median between two levels shows as the level between them. That estimate is then checked against the
// data: one walk along the staircase of all the data's pairs counts those below and at the estimate. Where a middle pair is at
// the estimate or both neighbours of it, the result is the median itself; otherwise the samples' pair averages are read once
// more, at a share moved by the difference between the samples' share at the estimate and the data's, and kept beyond the
// nearest pair average on the median's side. The pair averages are never written out: an order statistic of the samples' is
// found by counting along their staircase, in at most 32 steps. Zeros are held as +0.
// Plain static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockPseudomedian
{
    // UGG override: UGG7001
    // Why: fixed even sample count (16) balancing pseudomedian approximation error against per-value evaluation cost.
    internal const int Samples = 16;

    // UGG override: UGG7001
    // Why: IEEE 754 binary32 has 2^32 bit patterns, so binary search over ordinal float values terminates in at most 32 halvings.
    private const int MostSteps = 32;

    internal static int Count(int width) => width < Samples ? width : Samples;

    // The rank of sample index among count samples of width values: the middle of the index-th of count equal parts, and in
    // the upper half the mirror of the lower.
    internal static int Rank(int index, int count, int width)
    {
        if (count == width)
            return index;
        // UGG override: UGG7001
        // Why: splits the sorted sample ranks into lower and upper mirrored halves so negating the data negates the samples.
        var lower = index < count / 2 ? index : count - 1 - index;
        var rank = (int)((2L * lower + 1L) * width / (2L * count));
        return lower == index ? rank : width - 1 - rank;
    }

    // count samples in ascending order, of width values; the data themselves as MathBlockRankSet holds them: the values
    // sorted[r] of the ranks r set in words, or of every rank from first to last where words is null, the smallest at rank
    // first and the largest at rank last. A result that is not finite makes the row invalid.
    internal static float Value(float* samples, int count, int width, float* sorted, ulong* words, int first, int last)
    {
        var pairs = count * (count + 1) / 2;
        var lower = width <= count ? (pairs - 1) / 2 : pairs * 47 / 100;
        var estimate = Read(samples, count, lower, pairs - 1 - lower);
        if (width <= count)
            return estimate;
        var total = (long)width * (width + 1) / 2;
        var middle = (total - 1) / 2;
        var after = total / 2;
        // UGG override: UGG7001
        // Why: Walk outputs two counts: pairs strictly below the pivot (0) and pairs equal to it (1).
        long* tally = stackalloc long[2];
        // UGG override: UGG7001
        // Why: Walk outputs two neighbours: largest pair average below the pivot (0) and smallest above it (1).
        float* nearest = stackalloc float[2];
        Walk(sorted, words, first, last, width, estimate, tally, nearest);
        var below = tally[0];
        var notAbove = below + tally[1];
        if (below <= middle && after < notAbove)
            return estimate;
        // The two middle pairs are on the two sides of the estimate, or one at it: each is the estimate or its neighbour.
        if (notAbove > middle && after >= below)
            return Middle(middle < below ? nearest[0] : estimate, after >= notAbove ? nearest[1] : estimate);
        // UGG override: UGG7001
        // Why: Walk outputs two sample-pair counts: pairs strictly below the estimate (0) and pairs equal to it (1).
        long* sampleTally = stackalloc long[2];
        // UGG override: UGG7001
        // Why: Walk outputs two sample-pair neighbours: largest pair average below the estimate (0) and smallest above it (1).
        float* sampleNearest = stackalloc float[2];
        Walk(samples, null, 0, count - 1, count, estimate, sampleTally, sampleNearest);
        // The rank among the samples' pair averages at the moved share, in halves of 1 / total: whole numbers, and the mirror
        // of it for negated data.
        var unit = 2L * total;
        var position = total * (2L * sampleTally[0] + sampleTally[1] + pairs - 1L) - pairs * (2L * below + tally[1]);
        var end = (pairs - 1L) * unit;
        position = position < 0L ? 0L : (position > end ? end : position);
        var lowerIndex = (int)(position / unit);
        var value = Read(samples, count, lowerIndex, lowerIndex * unit == position ? lowerIndex : lowerIndex + 1);
        if (notAbove <= middle)
            return value > nearest[1] ? value : nearest[1];
        return value < nearest[0] ? value : nearest[0];
    }

    // The mean of the samples' pair averages of two ranks.
    private static float Read(float* samples, int count, int lower, int upper)
    {
        var first = Select(samples, count, lower);
        if (upper == lower)
            return first;
        return Middle(first, Select(samples, count, upper));
    }

    // Counts along the staircase of the data's pairs (value i, value j), i <= j: tally[0] the pair averages below pivot,
    // tally[1] those at it, nearest[0] the largest below it and nearest[1] the smallest above it. Two ranks come down from
    // the largest value as value i goes up.
    private static void Walk(
        float* sorted, ulong* words, int first, int last, int width, float pivot, long* tally, float* nearest)
    {
        var below = 0L;
        var at = 0L;
        var largest = float.NegativeInfinity;
        var smallest = float.PositiveInfinity;
        var rank = first;
        // Position under and rank underRank: the last value whose average with value i is below the pivot; notAbove the
        // same for not above it, and aboveRank the rank one position after it.
        var under = width - 1;
        var underRank = last;
        var notAbove = width - 1;
        var notAboveRank = last;
        var aboveRank = last;
        for (var index = 0; index < width; index++)
        {
            var value = sorted[rank] + 0.0f;
            while (under >= index && !(Average(value, sorted[underRank] + 0.0f) < pivot))
            {
                under--;
                if (under >= 0)
                    underRank = words == null ? underRank - 1 : MathBlockRankSet.Previous(words, underRank);
            }
            while (notAbove >= index && Average(value, sorted[notAboveRank] + 0.0f) > pivot)
            {
                notAbove--;
                aboveRank = notAboveRank;
                if (notAbove >= 0)
                    notAboveRank = words == null ? notAboveRank - 1 : MathBlockRankSet.Previous(words, notAboveRank);
            }
            var lower = under >= index ? under - index + 1 : 0;
            below += lower;
            at += (notAbove >= index ? notAbove - index + 1 : 0) - lower;
            if (under >= index)
            {
                var pair = Average(value, sorted[underRank] + 0.0f);
                if (pair > largest)
                    largest = pair;
            }
            // UGG override: UGG7001
            // Why: notAbove + 1 is the first column past pairs not above pivot; clamping to index enforces upper-triangle pairs i <= j.
            var next = notAbove + 1 > index ? notAbove + 1 : index;
            if (next < width)
            {
                // UGG override: UGG7001
                // Why: notAbove + 1 > index selects aboveRank (first column past pivot) rather than diagonal rank i == j.
                var pair = Average(value, sorted[notAbove + 1 > index ? aboveRank : rank] + 0.0f);
                if (pair < smallest)
                    smallest = pair;
            }
            if (index + 1 < width)
                rank = words == null ? rank + 1 : MathBlockRankSet.Next(words, rank);
        }
        tally[0] = below;
        tally[1] = at;
        nearest[0] = largest;
        nearest[1] = smallest;
    }

    // The mean of two pair averages, rounded once, ties to even. A sum below 2^-125 is exact, so halving it is the one
    // rounding; a sum that overflows is of halves that are exact.
    internal static float Middle(float lower, float upper)
    {
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    // The pair average of the given rank, from 0: between the smallest and the largest average, each step counts the averages
    // not above the middle float and moves one end to an average.
    private static float Select(float* samples, int count, int rank)
    {
        var low = Average(samples[0], samples[0]);
        var high = Average(samples[count - 1], samples[count - 1]);
        for (var step = 0; step < MostSteps && low < high; step++)
        {
            var lowOrdinal = Ordinal(low);
            var trial = FromOrdinal(lowOrdinal + (int)(((long)Ordinal(high) - lowOrdinal) >> 1));
            var notAbove = 0;
            var largest = float.NegativeInfinity;
            var smallest = float.PositiveInfinity;
            var last = count - 1;
            for (var index = 0; index < count; index++)
            {
                var value = samples[index];
                while (last >= index && Average(value, samples[last]) > trial)
                    last--;
                if (last >= index)
                {
                    notAbove += last - index + 1;
                    var pair = Average(value, samples[last]);
                    if (pair > largest)
                        largest = pair;
                }
                // UGG override: UGG7001
                // Why: last + 1 is the first column past pairs not above trial; clamping to index enforces upper-triangle pairs i <= j.
                var next = last + 1 > index ? last + 1 : index;
                if (next < count)
                {
                    var pair = Average(value, samples[next]);
                    if (pair < smallest)
                        smallest = pair;
                }
            }
            if (notAbove > rank)
                high = largest;
            else
                low = smallest;
        }
        return low;
    }

    // The floats in order as whole numbers, both zeros 0.
    private static int Ordinal(float value)
    {
        var bits = System.BitConverter.SingleToInt32Bits(value);
        return bits < 0 ? -(bits & int.MaxValue) : bits;
    }

    private static float FromOrdinal(int ordinal) =>
        System.BitConverter.Int32BitsToSingle(ordinal < 0 ? int.MinValue | -ordinal : ordinal);

    // Halved by a multiplication, which has the bits of a division by 2: the card divides by a longer path for numbers near
    // zero.
    private static float Average(float left, float right) => (left + right) * 0.5f;
}
