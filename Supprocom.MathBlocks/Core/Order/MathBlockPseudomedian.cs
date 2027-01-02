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
// found by counting along their staircase: each step counts the averages not above a trial and moves one end to an average.
// Zeros are held as +0.
// Plain static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockPseudomedian
{
    [System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
    private struct PseudomedianTally
    {
        public long Below;
        public long At;
    }

    [System.Runtime.InteropServices.StructLayout(System.Runtime.InteropServices.LayoutKind.Sequential)]
    private struct PseudomedianNeighbours
    {
        public float Largest;
        public float Smallest;
    }

    internal const int Samples = 16;

    // Every third step of Select halves the count of floats between its ends, fewer than 2^32 at the start, and no step
    // raises it: 32 halvings, in 96 steps, leave the ends equal.
    private const int MostSteps = 96;

    internal static int Count(int width)
    {
        if (width > Samples)
        {
            MathBlockTrace.RecordLimit(115, width, Samples);
            return Samples;
        }

        return width;
    }

    // The rank of sample index among count samples of width values: the middle of the index-th of count equal parts, and in
    // the upper half the mirror of the lower.
    internal static int Rank(int index, int count, int width)
    {
        if (count == width)
            return index;
        var mirror = count - 1 - index;
        var lower = index < mirror ? index : mirror;
        var rank = (int)((2L * lower + 1L) * width / (2L * count));
        return lower == index ? rank : width - 1 - rank;
    }

    // count samples in ascending order, of width values; the data themselves as MathBlockRankSet holds them: the values
    // sorted[r] of the ranks r set in words, or of every rank from first to last where words is null, the smallest at rank
    // first and the largest at rank last; capacity is the set's, unused where words is null. A result that is not finite makes the row invalid.
    internal static float Value(
        float* samples, int count, int width, float* sorted, ulong* words, int capacity, int first, int last)
    {
        var pairs = count * (count + 1) / 2;
        var lower = width <= count ? (pairs - 1) / 2 : pairs * 47 / 100;
        // The first trial is the average of the middle samples.
        var estimate = Read(samples, count, lower, pairs - 1 - lower, Average(samples[(count - 1) / 2], samples[count / 2]));
        if (width <= count)
            return estimate;
        var total = (long)width * (width + 1) / 2;
        var middle = (total - 1) / 2;
        var after = total / 2;
        PseudomedianTally tally;
        PseudomedianNeighbours nearest;
        Walk(sorted, words, capacity, first, last, width, estimate, &tally, &nearest);
        var below = tally.Below;
        var notAbove = below + tally.At;
        if (below <= middle && after < notAbove)
            return estimate;
        // The two middle pairs are on the two sides of the estimate, or one at it: each is the estimate or its neighbour.
        if (notAbove > middle && after >= below)
            return Middle(middle < below ? nearest.Largest : estimate, after >= notAbove ? nearest.Smallest : estimate);
        PseudomedianTally sampleTally;
        PseudomedianNeighbours sampleNearest;
        Walk(samples, null, 0, 0, count - 1, count, estimate, &sampleTally, &sampleNearest);
        // The rank among the samples' pair averages at the moved share, in halves of 1 / total: whole numbers, and the mirror
        // of it for negated data.
        var unit = 2L * total;
        var position = total * (2L * sampleTally.Below + sampleTally.At + pairs - 1L) - pairs * (2L * below + tally.At);
        var end = (pairs - 1L) * unit;
        position = position < 0L ? 0L : (position > end ? end : position);
        var lowerIndex = (int)(position / unit);
        var upperIndex = lowerIndex * unit == position ? lowerIndex : lowerIndex + 1;
        // The share moved from the one at the estimate, so the search starts there.
        var value = Read(samples, count, lowerIndex, upperIndex, estimate);
        if (notAbove <= middle)
            return value > nearest.Smallest ? value : nearest.Smallest;
        return value < nearest.Largest ? value : nearest.Largest;
    }

    // The mean of the samples' pair averages of two ranks, lower <= upper. The second search starts at the first result: for
    // the next rank it is one pass.
    private static float Read(float* samples, int count, int lower, int upper, float trial)
    {
        var first = Select(samples, count, lower, Average(samples[0], samples[0]), trial);
        if (upper == lower)
            return first;
        return Middle(first, Select(samples, count, upper, first, first));
    }

    // Counts along the staircase of the data's pairs (value i, value j), i <= j: tally->Below the pair averages below pivot,
    // tally->At those at it, nearest->Largest the largest below it and nearest->Smallest the smallest above it. Two ranks come
    // down from the largest value as value i goes up.
    private static void Walk(
        float* sorted,
        ulong* words,
        int capacity,
        int first,
        int last,
        int width,
        float pivot,
        PseudomedianTally* tally,
        PseudomedianNeighbours* nearest)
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
            // The averages of the last comparisons: underPair at under where the first loop stops, overPair at notAbove + 1
            // where the second has moved.
            var underPair = 0.0f;
            var overPair = 0.0f;
            var moved = false;
            while (under >= index)
            {
                underPair = Average(value, sorted[underRank] + 0.0f);
                if (underPair < pivot)
                    break;
                under--;
                if (under >= 0)
                    underRank = words == null ? underRank - 1 : MathBlockRankSet.Previous(words, capacity, underRank);
            }
            while (notAbove >= index)
            {
                var pair = Average(value, sorted[notAboveRank] + 0.0f);
                if (!(pair > pivot))
                    break;
                overPair = pair;
                moved = true;
                notAbove--;
                aboveRank = notAboveRank;
                if (notAbove >= 0)
                    notAboveRank = words == null ? notAboveRank - 1 : MathBlockRankSet.Previous(words, capacity, notAboveRank);
            }
            var lower = under >= index ? under - index + 1 : 0;
            below += lower;
            at += (notAbove >= index ? notAbove - index + 1 : 0) - lower;
            if (under >= index && underPair > largest)
                largest = underPair;
            var next = notAbove >= index ? notAbove + 1 : index;
            if (next < width)
            {
                var pair = moved ? overPair : Average(value, sorted[notAbove >= index ? aboveRank : rank] + 0.0f);
                if (pair < smallest)
                    smallest = pair;
            }
            if (index + 1 < width)
                rank = words == null ? rank + 1 : MathBlockRankSet.Next(words, capacity, rank);
        }
        tally->Below = below;
        tally->At = at;
        nearest->Largest = largest;
        nearest->Smallest = smallest;
    }

    // The mean of two pair averages, rounded once, ties to even. A sum below 2^-125 is exact, so halving it is the one
    // rounding; a sum that overflows is of halves that are exact.
    internal static float Middle(float lower, float upper)
    {
        var sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    // The pair average of the given rank, from 0, not below low, which is the smallest average or one of a lower or equal
    // rank. Each step counts the averages not above a trial from low up to below high and moves one end to an average: the
    // first trial is the one given, where it lies between the ends, then the one at the rank's share of the counts between
    // them, and every third one the middle float. The result does not depend on the trials: a zero is returned only as low
    // or as the smallest average above a trial, which is the same zero for every trial.
    private static float Select(float* samples, int count, int rank, float low, float trial)
    {
        var high = Average(samples[count - 1], samples[count - 1]);
        var lowCount = 0;
        var highCount = count * (count + 1) / 2;
        PseudomedianNeighbours nearest;
        for (var step = 0; low < high; step++)
        {
            if (step >= MostSteps)
            {
                MathBlockTrace.RecordLimit(116, step, MostSteps);
                break;
            }

            if (step % 3 == 2)
            {
                MathBlockTrace.RecordBranch(117);
                var lowOrdinal = Ordinal(low);
                trial = FromOrdinal(lowOrdinal + (int)(((long)Ordinal(high) - lowOrdinal) >> 1));
            }
            else if (step > 0 || !(trial >= low && trial < high))
            {
                trial = low + (high - low) * ((rank - lowCount + 0.5f) / (highCount - lowCount));
                // Infinite ends or a wide span leave no value between them.
                if (!(trial >= low && trial < high))
                    trial = low;
            }
            var notAbove = Pass(samples, count, trial, &nearest);
            if (notAbove > rank)
            {
                high = nearest.Largest;
                highCount = notAbove;
                // The rank is the last one counted.
                if (notAbove == rank + 1 && high != 0.0f)
                    return high;
            }
            else
            {
                low = nearest.Smallest;
                lowCount = notAbove;
                // The rank is the first one not counted.
                if (notAbove == rank)
                    return low;
            }
        }
        return low;
    }

    // The number of the samples' pair averages not above trial, by one walk along their staircase: nearest->Largest is the
    // largest of them and nearest->Smallest the smallest above trial.
    private static int Pass(float* samples, int count, float trial, PseudomedianNeighbours* nearest)
    {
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
            var next = last >= index ? last + 1 : index;
            if (next < count)
            {
                var pair = Average(value, samples[next]);
                if (pair < smallest)
                    smallest = pair;
            }
        }
        nearest->Largest = largest;
        nearest->Smallest = smallest;
        return notAbove;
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
