namespace Supprocom.MathBlocks;

public static partial class MathBlockAdvanced
{
    /// <summary>Computes the <c>statistics.pseudomedian@1</c> mathematical operation.</summary>
    public static float Pseudomedian(IReadOnlyList<float> values)
    {
        ArgumentNullException.ThrowIfNull(values);
        var count = values.Count;
        if (count == 0)
            return MathBlockVectorMath.Median(values);
        if (count == 1)
            return (values[0] + values[0]) * 0.5f;

        var hasNaN = false;
        var hasNegativeInfinity = false;
        var hasPositiveInfinity = false;
        var hasNegativeZeroOrSubnormal = false;
        for (var index = 0; index < count; index++)
        {
            var item = values[index];
            if (float.IsNaN(item))
                hasNaN = true;
            else if (float.IsNegativeInfinity(item))
                hasNegativeInfinity = true;
            else if (float.IsPositiveInfinity(item))
                hasPositiveInfinity = true;
            var bits = (uint)BitConverter.SingleToInt32Bits(item);
            if (bits >= 0x8000_0000u && bits <= 0x8000_0002u)
                hasNegativeZeroOrSubnormal = true;
        }

        if (hasNaN || (hasNegativeInfinity && hasPositiveInfinity))
            return float.NaN;

        var sorted = MathBlockCollectionPrimitives.SortedCopy(values, MathBlockCollectionPrimitives.CompareDoubleAscending);
        var total = (long)count * (count + 1) / 2;
        var lowerRank = (total - 1) / 2;
        var upperRank = total / 2;
        SelectMiddlePairAverages(sorted, lowerRank, upperRank, out var lower, out var upper);

        if (lower == 0f && upper == 0f && hasNegativeZeroOrSubnormal)
            return ResolveSignedZeroMedian(values, sorted, lowerRank, upperRank);
        return (total & 1L) != 0L ? lower : MathBlockPseudomedian.Middle(lower, upper);
    }

    // Finds the exact pair averages at 0-based ranks lowerRank and upperRank over (sorted[i] + sorted[j]) * 0.5f (i <= j)
    // by bisecting the IEEE-754 magnitude order key and narrowing to the adjacent observed pair averages on each walk.
    private static void SelectMiddlePairAverages(float[] sorted, long lowerRank, long upperRank, out float lower, out float upper)
    {
        var count = sorted.Length;
        var lowKey = MagnitudeOrderKey((sorted[0] + sorted[0]) * 0.5f);
        var highKey = MagnitudeOrderKey((sorted[count - 1] + sorted[count - 1]) * 0.5f);
        while (lowKey < highKey)
        {
            var middleKey = lowKey + ((highKey - lowKey - 1u) >> 1);
            var trial = FromMagnitudeOrderKey(middleKey);
            var notAbove = 0L;
            var largestKey = 0u;
            var hasLargest = false;
            var smallestKey = uint.MaxValue;
            var hasSmallest = false;
            var right = count - 1;
            for (var left = 0; left < count; left++)
            {
                var first = sorted[left];
                while (right >= left && (first + sorted[right]) * 0.5f > trial)
                    right--;
                if (right >= left)
                {
                    notAbove += right - left + 1;
                    var pairKey = MagnitudeOrderKey((first + sorted[right]) * 0.5f);
                    if (!hasLargest || pairKey > largestKey)
                    {
                        largestKey = pairKey;
                        hasLargest = true;
                    }
                }
                var next = right + 1 > left ? right + 1 : left;
                if (next < count)
                {
                    var pairKey = MagnitudeOrderKey((first + sorted[next]) * 0.5f);
                    if (!hasSmallest || pairKey < smallestKey)
                    {
                        smallestKey = pairKey;
                        hasSmallest = true;
                    }
                }
            }

            if (lowerRank == upperRank)
            {
                if (hasLargest && notAbove - 1 == lowerRank)
                {
                    lower = upper = FromMagnitudeOrderKey(largestKey);
                    return;
                }
                if (hasSmallest && notAbove == lowerRank)
                {
                    lower = upper = FromMagnitudeOrderKey(smallestKey);
                    return;
                }
            }
            else if (hasLargest && hasSmallest && notAbove == upperRank)
            {
                lower = FromMagnitudeOrderKey(largestKey);
                upper = FromMagnitudeOrderKey(smallestKey);
                return;
            }

            if (notAbove <= lowerRank)
                lowKey = hasSmallest && smallestKey > middleKey ? smallestKey : middleKey + 1u;
            else
                highKey = hasLargest && largestKey <= middleKey ? largestKey : middleKey;
        }

        lower = upper = FromMagnitudeOrderKey(lowKey);
    }

    // Preserves the exact signed-zero bit (-0.0f vs +0.0f) of StableMergeSort(..., CompareDoubleAscending) over the
    // (left, right) enumeration when both middle ranks fall inside the == 0.0f run, in O(n log n) time and O(n) space.
    private static float ResolveSignedZeroMedian(IReadOnlyList<float> values, float[] sorted, long lowerRank, long upperRank)
    {
        var count = sorted.Length;
        var strictlyNegative = 0L;
        var right = count - 1;
        for (var left = 0; left < count; left++)
        {
            var first = sorted[left];
            while (right >= left && (first + sorted[right]) * 0.5f >= 0f)
                right--;
            if (right >= left)
                strictlyNegative += right - left + 1;
        }

        var lowerOffset = lowerRank - strictlyNegative;
        var upperOffset = upperRank - strictlyNegative;

        var indexed = new IndexedFloat[count];
        var work = new IndexedFloat[count];
        for (var index = 0; index < count; index++)
            indexed[index] = new IndexedFloat(MathBlockBits32.TotalOrderKey(values[index]), values[index], index);
        MathBlockCollectionPrimitives.StableMergeSort(indexed, work, CompareIndexedByBits);

        Span<int> candidateKeys = stackalloc int[8];
        Span<int> runStarts = stackalloc int[8];
        Span<int> runEnds = stackalloc int[8];
        var seenZeros = 0L;
        var foundLower = false;
        var lowerZero = 0f;
        for (var left = 0; left < count; left++)
        {
            var first = values[left];
            var candidateCount = ZeroPartnerKeys(first, candidateKeys);
            var rowZeros = 0;
            for (var c = 0; c < candidateCount; c++)
            {
                FindKeyRun(indexed, candidateKeys[c], left, out var start, out var end);
                runStarts[c] = start;
                runEnds[c] = end;
                rowZeros += end - start;
            }

            if (!foundLower && seenZeros + rowZeros > lowerOffset)
            {
                lowerZero = SelectKthInRuns(indexed, first, runStarts, runEnds, candidateCount, (int)(lowerOffset - seenZeros));
                foundLower = true;
                if (lowerOffset == upperOffset)
                    return lowerZero;
            }

            if (foundLower && seenZeros + rowZeros > upperOffset)
            {
                var upperZero = SelectKthInRuns(indexed, first, runStarts, runEnds, candidateCount, (int)(upperOffset - seenZeros));
                return MathBlockPseudomedian.Middle(lowerZero, upperZero);
            }

            seenZeros += rowZeros;
        }

        return 0f;
    }

    // Distinct IEEE-754 float bit patterns w (as TotalOrderKeys) such that (first + w) * 0.5f == 0.0f.
    private static int ZeroPartnerKeys(float first, Span<int> keys)
    {
        var magnitudeBits = (uint)BitConverter.SingleToInt32Bits(first) & 0x7fff_ffffu;
        if (magnitudeBits > 3u)
        {
            var opposite = -first;
            if ((first + opposite) * 0.5f == 0f)
            {
                keys[0] = MathBlockBits32.TotalOrderKey(opposite);
                return 1;
            }
            return 0;
        }

        var count = 0;
        for (var subnormal = 3; subnormal >= 1; subnormal--)
        {
            var negative = BitConverter.Int32BitsToSingle(unchecked((int)(0x8000_0000u | (uint)subnormal)));
            if ((first + negative) * 0.5f == 0f)
                keys[count++] = MathBlockBits32.TotalOrderKey(negative);
        }
        if ((first + -0.0f) * 0.5f == 0f)
            keys[count++] = MathBlockBits32.TotalOrderKey(-0.0f);
        if ((first + 0.0f) * 0.5f == 0f)
            keys[count++] = MathBlockBits32.TotalOrderKey(0.0f);
        for (var subnormal = 1; subnormal <= 3; subnormal++)
        {
            var positive = BitConverter.Int32BitsToSingle(subnormal);
            if ((first + positive) * 0.5f == 0f)
                keys[count++] = MathBlockBits32.TotalOrderKey(positive);
        }
        return count;
    }

    private static void FindKeyRun(IndexedFloat[] indexed, int key, int minimumOriginalIndex, out int start, out int end)
    {
        var low = 0;
        var high = indexed.Length;
        while (low < high)
        {
            var middle = low + ((high - low) >> 1);
            if (indexed[middle].Key < key || (indexed[middle].Key == key && indexed[middle].OriginalIndex < minimumOriginalIndex))
                low = middle + 1;
            else
                high = middle;
        }
        start = low;

        low = start;
        high = indexed.Length;
        while (low < high)
        {
            var middle = low + ((high - low) >> 1);
            if (indexed[middle].Key <= key)
                low = middle + 1;
            else
                high = middle;
        }
        end = low;
    }

    // Finds the kth element by ascending OriginalIndex across at most 8 disjoint sorted runs in O(runs^2 log n).
    private static float SelectKthInRuns(
        IndexedFloat[] indexed,
        float first,
        ReadOnlySpan<int> starts,
        ReadOnlySpan<int> ends,
        int runCount,
        int target)
    {
        var lowIndex = 0;
        var highIndex = indexed.Length - 1;
        while (lowIndex < highIndex)
        {
            var middleIndex = lowIndex + ((highIndex - lowIndex) >> 1);
            var notAbove = 0;
            for (var r = 0; r < runCount; r++)
            {
                var lo = starts[r];
                var hi = ends[r];
                while (lo < hi)
                {
                    var mid = lo + ((hi - lo) >> 1);
                    if (indexed[mid].OriginalIndex <= middleIndex)
                        lo = mid + 1;
                    else
                        hi = mid;
                }
                notAbove += lo - starts[r];
            }

            if (notAbove <= target)
                lowIndex = middleIndex + 1;
            else
                highIndex = middleIndex;
        }

        for (var r = 0; r < runCount; r++)
        {
            var lo = starts[r];
            var hi = ends[r];
            while (lo < hi)
            {
                var mid = lo + ((hi - lo) >> 1);
                if (indexed[mid].OriginalIndex < lowIndex)
                    lo = mid + 1;
                else
                    hi = mid;
            }
            if (lo < ends[r] && indexed[lo].OriginalIndex == lowIndex)
                return (first + indexed[lo].Value) * 0.5f;
        }

        return 0f;
    }

    private static int CompareIndexedByBits(IndexedFloat left, IndexedFloat right) =>
        left.Key < right.Key ? -1 : left.Key > right.Key ? 1 : 0;

    private static uint MagnitudeOrderKey(float value)
    {
        if (value == 0f)
            return 0x8000_0000u;
        var bits = (uint)BitConverter.SingleToInt32Bits(value);
        return (bits & 0x8000_0000u) != 0 ? (~bits) + 1u : bits | 0x8000_0000u;
    }

    private static float FromMagnitudeOrderKey(uint key)
    {
        if (key == 0x8000_0000u)
            return 0f;
        var bits = key > 0x8000_0000u ? key & 0x7fff_ffffu : ~(key - 1u);
        return BitConverter.Int32BitsToSingle((int)bits);
    }

    private readonly record struct IndexedFloat(int Key, float Value, int OriginalIndex);
}
