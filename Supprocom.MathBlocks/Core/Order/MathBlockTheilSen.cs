namespace Supprocom.MathBlocks;

// The Theil-Sen slope of trailing windows, the one route of CoreCLR and the device (window.statistics.theil-sen-slope and its
// masked forms): the median of the pair slopes (y[j] - y[i]) / (x[j] - x[i]) with x[j] != x[i] over pairs at eight fixed
// distances across the window (all distances for widths up to nine, so those widths are exact). Zeros are held as +0, so the
// median depends only on the numeric values and runs in linear expected time with a guaranteed O(m log m) heapsort fallback.
// Plain static methods over pointers, one source for CoreCLR and the device.
internal static unsafe class MathBlockTheilSen
{
    // UGG override: UGG7001
    // Why: windows wider than ExactWidthLimit sample 8 fixed lags spanning roughly 12% to 71% of the window width.
    private const int DistanceCount = 8;
    // UGG override: UGG7001
    // Why: up to width 9 there are at most 8 lags (at most 36 pairs), so all pairs are evaluated exactly without sampling.
    private const int ExactWidthLimit = 9;

    // Scratch floats one thread needs for one window of the given width. Widths up to nine use all pairs; wider windows
    // sample eight lags totaling under 4.8 * width pairs, bounded by 5 * width.
    internal static long ScratchValues(long width)
    {
        // UGG override: UGG7001
        // Why: a window of width 1 or less has no pairs of distinct observations, so zero slope scratch elements are needed.
        if (width <= 1L)
            return 0L;
        if (width <= ExactWidthLimit)
            return width * (width - 1L) / 2L;
        return 5L * width;
    }

    // Evaluates the window ending at end with width values from x and y, writing slopes into scratch (capacity at least
    // ScratchValues(width)) and the median into *value. Returns false when width < 2, any window value is non-finite, any
    // difference, rise or slope is non-finite, all sampled pairs have equal x, or the median is non-finite.
    public static bool Row(float* x, float* y, int end, int width, float* scratch, float* value)
    {
        // UGG override: UGG7001
        // Why: a slope requires at least two points to form a pair (y[j] - y[i]) / (x[j] - x[i]).
        if (width < 2)
            return false;
        int first = end - width + 1;
        for (int row = first; row <= end; row++)
        {
            if (!float.IsFinite(x[row]) || !float.IsFinite(y[row]))
                return false;
        }

        int slopeCount = CollectSlopes(x, y, first, width, scratch);
        if (slopeCount <= 0)
            return false;
        float median = Median(scratch, slopeCount);
        if (!float.IsFinite(median))
            return false;
        *value = median;
        return true;
    }

    private static int CollectSlopes(float* x, float* y, int first, int width, float* slopes)
    {
        int slopeCount = 0;
        int lags = width <= ExactWidthLimit ? width - 1 : DistanceCount;
        int previous = 0;
        for (int index = 0; index < lags; index++)
        {
            int lag = NextLag(width, index, previous);
            previous = lag;
            int limit = width - lag;
            for (int offset = 0; offset < limit; offset++)
            {
                int left = first + offset;
                int right = left + lag;
                float difference = x[right] - x[left];
                if (!float.IsFinite(difference))
                    return -1;
                if (difference != 0.0f)
                {
                    float rise = y[right] - y[left];
                    float slope = rise / difference;
                    if (!float.IsFinite(slope))
                        return -1;
                    slopes[slopeCount++] = slope + 0.0f;
                }
            }
        }

        return slopeCount;
    }

    // Eight lags spanning roughly 12% to 71% of width, alternating parity so half are odd and half are even at every
    // width >= 10, avoiding resonance on periodic series and bounding total pairs below 5 * width.
    private static int NextLag(int width, int index, int previous)
    {
        if (width <= ExactWidthLimit)
            return index + 1;
        long numerator = LagNumerator(index);
        int raw = (int)(((width * numerator) + 512L) >> 10);
        int lag = raw > previous ? raw : previous + 1;
        if ((lag & 1) != (index & 1) && lag + 1 < width - (DistanceCount - 1 - index))
            lag++;
        return lag;
    }

    private static int LagNumerator(int index)
    {
        if (index == 0)
            return 125;
        // UGG override: UGG7001
        // Why: lag table slot 1 of the 8 fixed distances (207/1024 of window width).
        if (index == 1)
            return 207;
        // UGG override: UGG7001
        // Why: lag table slot 2 of the 8 fixed distances (295/1024 of window width).
        if (index == 2)
            return 295;
        // UGG override: UGG7001
        // Why: lag table slot 3 of the 8 fixed distances (373/1024 of window width).
        if (index == 3)
            return 373;
        // UGG override: UGG7001
        // Why: lag table slot 4 of the 8 fixed distances (449/1024 of window width).
        if (index == 4)
            return 449;
        // UGG override: UGG7001
        // Why: lag table slot 5 of the 8 fixed distances (536/1024 of window width).
        if (index == 5)
            return 536;
        // UGG override: UGG7001
        // Why: lag table slot 6 of the 8 fixed distances (627/1024 of window width).
        if (index == 6)
            return 627;
        return 731;
    }

    // Finds the median of count finite values normalized so every zero is +0.0f.
    private static float Median(float* values, int count)
    {
        // UGG override: UGG7001
        // Why: a single slope is already its own median.
        if (count == 1)
            return values[0];
        int lowerIndex = (count - 1) >> 1;
        int upperIndex = count >> 1;
        Select(values, count, lowerIndex);
        float lower = values[lowerIndex];
        if (lowerIndex == upperIndex)
            return lower;
        float upper = values[upperIndex];
        for (int index = upperIndex + 1; index < count; index++)
        {
            if (values[index] < upper)
                upper = values[index];
        }

        float sum = lower + upper;
        return float.IsFinite(sum) ? sum * 0.5f : (lower * 0.5f) + (upper * 0.5f);
    }

    // Places the target-th smallest element at values[target], with all elements before it <= values[target] and all after >= it.
    // Uses 3-way partitioning so ties finish in one pass, and falls back to heapsort if the depth limit is exhausted.
    private static void Select(float* values, int count, int target)
    {
        int left = 0;
        int right = count - 1;
        int depthLimit = 2 * Log2Floor(count);
        while (left < right)
        {
            if (depthLimit == 0)
            {
                HeapSortRange(values, left, right - left + 1);
                return;
            }

            depthLimit--;
            float pivot = MedianOfThree(values[left], values[left + ((right - left) >> 1)], values[right]);
            int less = left;
            int scan = left;
            int greater = right;
            while (scan <= greater)
            {
                float current = values[scan];
                if (current < pivot)
                {
                    values[scan] = values[less];
                    values[less] = current;
                    less++;
                    scan++;
                }
                else if (current > pivot)
                {
                    values[scan] = values[greater];
                    values[greater] = current;
                    greater--;
                }
                else
                {
                    scan++;
                }
            }

            if (target < less)
                right = less - 1;
            else if (target > greater)
                left = greater + 1;
            else
                return;
        }
    }

    private static float MedianOfThree(float a, float b, float c)
    {
        if (a < b)
        {
            if (b < c)
                return b;
            return a < c ? c : a;
        }

        if (a < c)
            return a;
        return b < c ? c : b;
    }

    private static int Log2Floor(int value)
    {
        int result = 0;
        int current = value;
        // UGG override: UGG7001
        // Why: floor(log2(value)) halts once current reaches 1 (2^0).
        while (current > 1)
        {
            // UGG override: UGG7001
            // Why: halving by one bit per iteration computes floor(log2(value)).
            current >>= 1;
            result++;
        }

        return result;
    }

    private static void HeapSortRange(float* values, int offset, int length)
    {
        float* slice = values + offset;
        for (int start = (length >> 1) - 1; start >= 0; start--)
            SiftDown(slice, start, length);
        for (int end = length - 1; end > 0; end--)
        {
            float largest = slice[0];
            slice[0] = slice[end];
            slice[end] = largest;
            SiftDown(slice, 0, end);
        }
    }

    private static void SiftDown(float* values, int root, int length)
    {
        int current = root;
        while (true)
        {
            int child = (current << 1) + 1;
            if (child >= length)
                return;
            int right = child + 1;
            if (right < length && values[right] > values[child])
                child = right;
            if (values[current] >= values[child])
                return;
            float temp = values[current];
            values[current] = values[child];
            values[child] = temp;
            current = child;
        }
    }
}
