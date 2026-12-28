namespace Supprocom.MathBlocks;

internal static class MathBlockCollectionPrimitives
{
    // UGG override: UGG7001
    // Why: the run length insertion-sorted before merging, in every merge sort here; speed only, the merge is stable.
    private const int MergeRunLength = 8;

    // UGG override: UGG7001
    // Why: the first size of a growing buffer, here and in the number reader; it doubles when full.
    internal const int InitialCapacity = 4;

    public static int CompareDoubleAscending(float left, float right) =>
        left < right ? -1 : left > right ? 1 : 0;

    public static int CompareDoubleDescending(float left, float right) =>
        left > right ? -1 : left < right ? 1 : 0;

    public static T[] Copy<T>(IReadOnlyList<T> values)
    {
        var result = new T[values.Count];
        for (var index = 0; index < values.Count; index++)
            result[index] = values[index];
        return result;
    }

    public static T[] CopyEnumerable<T>(IEnumerable<T> values)
    {
        var result = new T[InitialCapacity];
        var count = 0;
        foreach (var value in values)
        {
            if (count == result.Length)
            {
                if (result.Length > int.MaxValue / 2)
                    throw new InvalidOperationException("The sequence is too large.");
                var expanded = new T[result.Length * 2];
                for (var index = 0; index < count; index++)
                    expanded[index] = result[index];
                result = expanded;
            }
            result[count++] = value;
        }

        var exact = new T[count];
        for (var index = 0; index < count; index++)
            exact[index] = result[index];
        return exact;
    }

    public static TResult[] Map<TSource, TResult>(
        IReadOnlyList<TSource> values,
        Func<TSource, TResult> function)
    {
        var result = new TResult[values.Count];
        for (var index = 0; index < values.Count; index++)
            result[index] = function(values[index]);
        return result;
    }

    public static TResult[] MapIndexed<TSource, TResult>(
        IReadOnlyList<TSource> values,
        Func<TSource, int, TResult> function)
    {
        var result = new TResult[values.Count];
        for (var index = 0; index < values.Count; index++)
            result[index] = function(values[index], index);
        return result;
    }

    public static bool All<T>(IReadOnlyList<T> values, Func<T, bool> predicate)
    {
        for (var index = 0; index < values.Count; index++)
            if (!predicate(values[index]))
                return false;
        return true;
    }

    public static bool Any<T>(IReadOnlyList<T> values, Func<T, bool> predicate)
    {
        for (var index = 0; index < values.Count; index++)
            if (predicate(values[index]))
                return true;
        return false;
    }

    public static int Count<T>(IReadOnlyList<T> values, Func<T, bool> predicate)
    {
        var result = 0;
        for (var index = 0; index < values.Count; index++)
            if (predicate(values[index]))
                result++;
        return result;
    }

    public static int[] Range(int count)
    {
        var result = new int[count];
        for (var index = 0; index < count; index++)
            result[index] = index;
        return result;
    }

    public static T[] Repeat<T>(T value, int count)
    {
        var result = new T[count];
        for (var index = 0; index < count; index++)
            result[index] = value;
        return result;
    }

    public static T[] ConcatenateAfterFirst<T>(IReadOnlyList<T> left, IReadOnlyList<T> right)
    {
        var result = new T[left.Count + Math.Max(0, right.Count - 1)];
        for (var index = 0; index < left.Count; index++)
            result[index] = left[index];
        for (var index = 1; index < right.Count; index++)
            result[left.Count + index - 1] = right[index];
        return result;
    }

    public static T[] SortedCopy<T>(IReadOnlyList<T> values, Comparison<T> comparison)
    {
        var result = Copy(values);
        StableMergeSort(result, comparison);
        return result;
    }

    public static int[] SortedIndices<T>(IReadOnlyList<T> values, Comparison<T> comparison)
    {
        var result = Range(values.Count);
        StableMergeSort(result, (left, right) =>
        {
            var order = comparison(values[left], values[right]);
            return order != 0 ? order : left.CompareTo(right);
        });
        return result;
    }

    public static T[] DistinctSortedCopy<T>(
        IReadOnlyList<T> values,
        Comparison<T> comparison,
        Func<T, T, bool> equal)
    {
        var sorted = SortedCopy(values, comparison);
        if (sorted.Length < MathBlockSampleSizes.Pair)
            return sorted;
        var count = 1;
        for (var index = 1; index < sorted.Length; index++)
            if (!equal(sorted[index], sorted[count - 1]))
                sorted[count++] = sorted[index];
        var result = new T[count];
        for (var index = 0; index < count; index++)
            result[index] = sorted[index];
        return result;
    }

    public static int[] SelectedIndices(int count, Func<int, bool> predicate)
    {
        var selected = new int[count];
        var selectedCount = 0;
        for (var index = 0; index < count; index++)
            if (predicate(index))
                selected[selectedCount++] = index;
        var result = new int[selectedCount];
        for (var index = 0; index < selectedCount; index++)
            result[index] = selected[index];
        return result;
    }

    public static void StableMergeSort<T>(T[] values, Comparison<T> comparison)
    {
        StableMergeSort(values, new T[values.Length], comparison);
    }

    // The same merge sort with a caller-owned scratch array of at least values.Length elements, so a loop over many
    // windows allocates nothing. The order of comparisons and moves is the same as the overload above.
    internal static void StableMergeSort<T>(T[] values, T[] scratch, Comparison<T> comparison) =>
        StableMergeSort(values.AsSpan(), scratch.AsSpan(), comparison);

    internal static void StableMergeSort<T>(Span<T> values, Span<T> scratch, Comparison<T> comparison)
    {
        if (values.Length < MathBlockSampleSizes.Pair)
            return;
        var width = 1;
        while (true)
        {
            var start = 0;
            while (start < values.Length)
            {
                var remaining = values.Length - start;
                var middle = width < remaining ? start + width : values.Length;
                var pairWidth = width > int.MaxValue - width ? int.MaxValue : width + width;
                var end = pairWidth < remaining ? start + pairWidth : values.Length;
                var left = start;
                var right = middle;
                var output = start;
                while (left < middle && right < end)
                    scratch[output++] = comparison(values[left], values[right]) <= 0
                        ? values[left++]
                        : values[right++];
                while (left < middle)
                    scratch[output++] = values[left++];
                while (right < end)
                    scratch[output++] = values[right++];
                for (var index = start; index < end; index++)
                    values[index] = scratch[index];
                start = end;
            }

            if (width >= values.Length - width)
                return;
            width += width;
        }
    }

    // Stably orders 0 .. values.Length - 1 into indices using scratch (both at least values.Length), with no delegate
    // allocation or intermediate copy-back passes; equal values (-0 and +0 included) keep their input index order.
    internal static void StableSortIndices(ReadOnlySpan<float> values, Span<int> indices, Span<int> scratch, bool descending = false)
    {
        var count = values.Length;
        for (var chunkStart = 0; chunkStart < count; chunkStart += MergeRunLength)
        {
            var chunkEnd = count - chunkStart < MergeRunLength ? count : chunkStart + MergeRunLength;
            indices[chunkStart] = chunkStart;
            for (var index = chunkStart + 1; index < chunkEnd; index++)
            {
                var current = values[index];
                var position = index;
                while (position > chunkStart)
                {
                    var previousIndex = indices[position - 1];
                    var precedes = descending ? current > values[previousIndex] : current < values[previousIndex];
                    if (!precedes)
                        break;
                    indices[position] = previousIndex;
                    position--;
                }

                indices[position] = index;
            }
        }

        if (count <= MergeRunLength)
            return;

        var inScratch = false;
        var width = MergeRunLength;
        while (true)
        {
            var source = inScratch ? scratch : indices;
            var target = inScratch ? indices : scratch;
            var start = 0;
            while (start < count)
            {
                var remaining = count - start;
                var middle = width < remaining ? start + width : count;
                var pairWidth = width > int.MaxValue - width ? int.MaxValue : width + width;
                var end = pairWidth < remaining ? start + pairWidth : count;
                var left = start;
                var right = middle;
                var output = start;
                while (left < middle && right < end)
                {
                    var leftIndex = source[left];
                    var rightIndex = source[right];
                    var takeRight = descending
                        ? values[rightIndex] > values[leftIndex]
                        : values[rightIndex] < values[leftIndex];
                    target[output++] = takeRight ? source[right++] : source[left++];
                }
                while (left < middle)
                    target[output++] = source[left++];
                while (right < end)
                    target[output++] = source[right++];
                start = end;
            }

            inScratch = !inScratch;
            if (width >= count - width)
                break;
            width += width;
        }

        if (inScratch)
            scratch[..count].CopyTo(indices);
    }

    // Stably orders 0 .. leftValues.Length - 1 into indices ascending by (leftValues[i], rightValues[i]), breaking
    // joint ties by input order.
    internal static void StableSortPairIndicesAscending(
        ReadOnlySpan<float> leftValues,
        ReadOnlySpan<float> rightValues,
        Span<int> indices,
        Span<int> scratch)
    {
        var count = leftValues.Length;
        for (var chunkStart = 0; chunkStart < count; chunkStart += MergeRunLength)
        {
            var chunkEnd = count - chunkStart < MergeRunLength ? count : chunkStart + MergeRunLength;
            indices[chunkStart] = chunkStart;
            for (var index = chunkStart + 1; index < chunkEnd; index++)
            {
                var currentX = leftValues[index];
                var currentY = rightValues[index];
                var position = index;
                while (position > chunkStart)
                {
                    var previousIndex = indices[position - 1];
                    var previousX = leftValues[previousIndex];
                    if (currentX < previousX || (currentX == previousX && currentY < rightValues[previousIndex]))
                    {
                        indices[position] = previousIndex;
                        position--;
                    }
                    else
                    {
                        break;
                    }
                }

                indices[position] = index;
            }
        }

        if (count <= MergeRunLength)
            return;

        var inScratch = false;
        var width = MergeRunLength;
        while (true)
        {
            var source = inScratch ? scratch : indices;
            var target = inScratch ? indices : scratch;
            var start = 0;
            while (start < count)
            {
                var remaining = count - start;
                var middle = width < remaining ? start + width : count;
                var pairWidth = width > int.MaxValue - width ? int.MaxValue : width + width;
                var end = pairWidth < remaining ? start + pairWidth : count;
                var left = start;
                var right = middle;
                var output = start;
                while (left < middle && right < end)
                {
                    var leftIndex = source[left];
                    var rightIndex = source[right];
                    var leftX = leftValues[leftIndex];
                    var rightX = leftValues[rightIndex];
                    var takeRight = rightX < leftX || (rightX == leftX && rightValues[rightIndex] < rightValues[leftIndex]);
                    target[output++] = takeRight ? source[right++] : source[left++];
                }
                while (left < middle)
                    target[output++] = source[left++];
                while (right < end)
                    target[output++] = source[right++];
                start = end;
            }

            inScratch = !inScratch;
            if (width >= count - width)
                break;
            width += width;
        }

        if (inScratch)
            scratch[..count].CopyTo(indices);
    }

    // Stably sorts values ascending in place using scratch (at least values.Length) and returns the exact number of
    // strict inversions (pairs a < b with values[a] > values[b]).
    internal static long StableSortFloatsCountingInversions(Span<float> values, Span<float> scratch)
    {
        var count = values.Length;

        long inversions = 0;
        for (var chunkStart = 0; chunkStart < count; chunkStart += MergeRunLength)
        {
            var chunkEnd = count - chunkStart < MergeRunLength ? count : chunkStart + MergeRunLength;
            for (var index = chunkStart + 1; index < chunkEnd; index++)
            {
                var current = values[index];
                var position = index;
                while (position > chunkStart && current < values[position - 1])
                {
                    values[position] = values[position - 1];
                    position--;
                }

                values[position] = current;
                inversions += index - position;
            }
        }

        if (count <= MergeRunLength)
            return inversions;

        var inScratch = false;
        var width = MergeRunLength;
        while (true)
        {
            var source = inScratch ? scratch : values;
            var target = inScratch ? values : scratch;
            var start = 0;
            while (start < count)
            {
                var remaining = count - start;
                var middle = width < remaining ? start + width : count;
                var pairWidth = width > int.MaxValue - width ? int.MaxValue : width + width;
                var end = pairWidth < remaining ? start + pairWidth : count;
                var left = start;
                var right = middle;
                var output = start;
                while (left < middle && right < end)
                {
                    if (source[right] < source[left])
                    {
                        inversions += middle - left;
                        target[output++] = source[right++];
                    }
                    else
                    {
                        target[output++] = source[left++];
                    }
                }
                while (left < middle)
                    target[output++] = source[left++];
                while (right < end)
                    target[output++] = source[right++];
                start = end;
            }

            inScratch = !inScratch;
            if (width >= count - width)
                break;
            width += width;
        }

        if (inScratch)
            scratch[..count].CopyTo(values);
        return inversions;
    }

    internal static bool NeedsStableFloatSort(ReadOnlySpan<float> values, out bool hasNonFinite)
    {
        var hasPositiveZero = false;
        var hasNegativeZero = false;
        hasNonFinite = false;
        for (var index = 0; index < values.Length; index++)
        {
            var value = values[index];
            if (value == 0f)
            {
                if (BitConverter.SingleToInt32Bits(value) < 0)
                    hasNegativeZero = true;
                else
                    hasPositiveZero = true;
            }
            else if (!Math.IsFinite(value))
            {
                hasNonFinite = true;
                if (float.IsNaN(value))
                    return true;
            }
        }

        return hasPositiveZero && hasNegativeZero;
    }

    // Places the target-th smallest element of values[left..right] at index target, partitioning smaller elements before
    // it and larger elements after it. Precondition: values[left..right] contains no NaN.
    internal static void SelectFloatRange(Span<float> values, int left, int right, int target, Span<float> scratch)
    {
        var remainingDepth = 8;
        // UGG override: UGG7001
        // Why: halves size down to 1 to budget O(log2 n) introselect depth before falling back to merge sort.
        for (var size = right - left + 1; size > 1; size >>= 1)
            remainingDepth += 2;

        while (left < right)
        {
            var length = right - left + 1;
            // UGG override: UGG7001
            // Why: small-partition cutoff for insertion sort inside introselect; output order is identical for any cutoff.
            if (length <= 16)
            {
                InsertionSortFloats(values, left, right);
                return;
            }

            if (remainingDepth == 0)
            {
                SortFloatsAscending(values.Slice(left, length), scratch);
                return;
            }

            remainingDepth--;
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
                    (values[i], values[j]) = (values[j], values[i]);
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

    internal static float MinimumFloat(ReadOnlySpan<float> values)
    {
        var minimum = values[0];
        for (var index = 1; index < values.Length; index++)
        {
            if (values[index] < minimum)
                minimum = values[index];
        }

        return minimum;
    }

    private static void InsertionSortFloats(Span<float> values, int left, int right)
    {
        for (var index = left + 1; index <= right; index++)
        {
            var current = values[index];
            var position = index;
            while (position > left && current < values[position - 1])
            {
                values[position] = values[position - 1];
                position--;
            }

            values[position] = current;
        }
    }

    internal static void SortFloatsAscending(Span<float> values, Span<float> scratch)
    {
        var count = values.Length;

        for (var chunkStart = 0; chunkStart < count; chunkStart += MergeRunLength)
        {
            var chunkEnd = count - chunkStart < MergeRunLength ? count : chunkStart + MergeRunLength;
            var hasNaN = false;
            for (var index = chunkStart; index < chunkEnd; index++)
            {
                if (float.IsNaN(values[index]))
                {
                    hasNaN = true;
                    break;
                }
            }

            if (hasNaN)
            {
                SortChunkWithNaN(values, scratch, chunkStart, chunkEnd);
                continue;
            }

            for (var index = chunkStart + 1; index < chunkEnd; index++)
            {
                var current = values[index];
                var position = index;
                while (position > chunkStart && current < values[position - 1])
                {
                    values[position] = values[position - 1];
                    position--;
                }

                values[position] = current;
            }
        }

        if (count <= MergeRunLength)
            return;

        var inScratch = false;
        var width = MergeRunLength;
        while (true)
        {
            var source = inScratch ? scratch : values;
            var target = inScratch ? values : scratch;
            var start = 0;
            while (start < count)
            {
                var remaining = count - start;
                var middle = width < remaining ? start + width : count;
                var pairWidth = width > int.MaxValue - width ? int.MaxValue : width + width;
                var end = pairWidth < remaining ? start + pairWidth : count;
                var left = start;
                var right = middle;
                var output = start;
                while (left < middle && right < end)
                    target[output++] = source[right] < source[left] ? source[right++] : source[left++];
                while (left < middle)
                    target[output++] = source[left++];
                while (right < end)
                    target[output++] = source[right++];
                start = end;
            }

            inScratch = !inScratch;
            if (width >= count - width)
                break;
            width += width;
        }

        if (inScratch)
            scratch[..count].CopyTo(values);
    }

    // Preserve exact CompareDoubleAscending bottom-up merge order when a chunk holds NaN.
    private static void SortChunkWithNaN(Span<float> values, Span<float> scratch, int chunkStart, int chunkEnd)
    {
        var chunkLength = chunkEnd - chunkStart;
        var localWidth = 1;
        while (localWidth < chunkLength)
        {
            var localStart = chunkStart;
            while (localStart < chunkEnd)
            {
                var remaining = chunkEnd - localStart;
                var middle = localWidth < remaining ? localStart + localWidth : chunkEnd;
                var pair = localWidth + localWidth;
                var end = pair < remaining ? localStart + pair : chunkEnd;
                var left = localStart;
                var right = middle;
                var output = localStart;
                while (left < middle && right < end)
                    scratch[output++] = values[right] < values[left] ? values[right++] : values[left++];
                while (left < middle)
                    scratch[output++] = values[left++];
                while (right < end)
                    scratch[output++] = values[right++];
                scratch.Slice(localStart, end - localStart).CopyTo(values.Slice(localStart, end - localStart));
                localStart = end;
            }

            localWidth += localWidth;
        }
    }
}
