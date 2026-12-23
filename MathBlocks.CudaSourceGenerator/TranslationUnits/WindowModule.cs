#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

// Trailing-window forms. Opcode 2 * source + sibling, with source the index in the window source list (0 .. 52)
// or a window-accurate source (53 .. 58). Every thread checks the inputs itself and then evaluates its rows: the
// window kernel passes the grid-wide thread index and count, the device dispatch path the thread index in the
// block. Most sources take the rows end = thread, thread + threads, ..., and row end >= width - 1 calls the
// source's per-thread function on rows end - width + 1 .. end of each series. The order-statistic sources share a
// block's rows (mathblocks_window_order_rows), and distance correlation and the window-accurate sources give each
// thread one block of consecutive rows and slide their state through it.
// Warm-up rows and rows whose result is invalid hold the fill (form) or false (sibling).
[TranspileToCUDA]
internal static unsafe class WindowModule
{
    [CudaExternal]
    private static bool mathblocks_result_fits(MathBlockSlot* output, long count) => throw new NotSupportedException();

    [CudaExternal]
    public struct MathBlockSlot
    {
        public float scalar_value;
        public CudaInt32 valid;
        public ulong data_pointer;
        public ulong scratch_pointer;
        public CudaInt32 boolean_value;
        public int reserved;
        public int rows;
        public int columns;
        public int count;
        public int capacity;
    }

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_absolute_sum([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_product_sum([CudaReadOnly] float* first, [CudaReadOnly] float* second, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_l2_norm([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_root_mean_square([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_values_scale([CudaReadOnly] float* values, int count, int high_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_variance([CudaReadOnly] float* values, int count, bool sample) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_population_covariance([CudaReadOnly] float* left, [CudaReadOnly] float* right, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_linear_slope([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_linear_intercept([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scaled_sum([CudaReadOnly] float* values, int count, float scale) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_standard_deviation([CudaReadOnly] float* values, int count, bool sample) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_sum([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_maximum(float first, float second) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_minimum(float first, float second) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_natural_logarithm(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_positive_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_pearson([CudaReadOnly] float* left, [CudaReadOnly] float* right, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_statistics_sort_copy([CudaReadOnly] float* values, int count, float* result, bool descending) => throw new NotSupportedException();

    [CudaExternal]
    private static float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_sorted_quantile([CudaReadOnly] float* sorted, int count, float probability) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_statistics_rank([CudaReadOnly] float* values, int count, float* result) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_moment_value([CudaReadOnly] float* values, int count, float order_value, bool central, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_kendall_value([CudaReadOnly] float* left_values, [CudaReadOnly] float* right_values, int count, float* scratch, int stride, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_shape_moment_value([CudaReadOnly] float* values, int count, bool kurtosis, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_weighted_value([CudaReadOnly] float* values, [CudaReadOnly] float* weights, int count, int weight_count, bool variance, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static int mathblocks_statistics_pair_averages([CudaReadOnly] float* values, int count, float* averages) => throw new NotSupportedException();

    [CudaExternal]
    private static int mathblocks_statistics_pair_slopes([CudaReadOnly] float* x, [CudaReadOnly] float* y, int count, float* slopes) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_first_passage_value([CudaReadOnly] float* values, int count, float threshold, bool at_or_above) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_longest_run_value([CudaReadOnly] CudaInt32* values, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_decline_value([CudaReadOnly] float* values, int count, bool relative, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_variation_value([CudaReadOnly] float* values, int count, float order, bool absolute, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_recurrence_value([CudaReadOnly] float* values, int count, float threshold, float* value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_sign_change_value([CudaReadOnly] float* values, int count, bool differenced) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static bool mathblocks_probability_distribution([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_probability_entropy([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_probability_ordered_entropy_value([CudaReadOnly] float* values, int count, float order, bool renyi, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static float mathblocks_quantile_values([CudaReadOnly] float* values, int count, float* sorted, float probability) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_vector_geometric_mean_value([CudaReadOnly] float* values, int count, float* logarithms, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_vector_arg_extreme_value([CudaReadOnly] float* values, int count, bool maximum, float* value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_vector_rank_at([CudaReadOnly] float* values, int count, int position) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_exponential(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_power(float value, float exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_leading_zeros(uint value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_nonnegative_integer(float value, int* result) => throw new NotSupportedException();

    // Source inputs: the series first, then the scalar parameters.
    [CudaDevice]
    private static int mathblocks_window_source_arity(int source)
    {
        switch (source)
        {
            case 34:
                return 3;
            case 0:
            case 1:
            case 2:
            case 4:
            case 5:
            case 6:
            case 7:
            case 9:
            case 10:
            case 16:
            case 18:
            case 21:
            case 22:
            case 23:
            case 24:
            case 28:
            case 30:
            case 36:
            case 37:
            case 48:
                return 2;
            default:
                return 1;
        }
    }

    [CudaDevice]
    private static int mathblocks_window_series_count(int source)
    {
        switch (source)
        {
            case 2:
            case 4:
            case 5:
            case 6:
            case 7:
            case 9:
            case 10:
            case 18:
            case 21:
            case 22:
            case 23:
            case 24:
                return 2;
            default:
                return 1;
        }
    }

    // Scratch doubles one thread needs for one window of the given width. The host plan sizes each thread's
    // slice with the same table.
    [CudaDevice]
    private static long mathblocks_window_scratch_count(int source, int width)
    {
        long count = width;
        switch (source)
        {
            case 44:
            case 47:
            case 48:
                return count;
            case 2:
            case 3:
            case 4:
            case 8:
            case 21:
                return count * 2;
            case 22:
                return count * (count - 1);
            case 15:
                return count * (count + 1);
            case 53:
            case 54:
                return 118;
            case 55:
            case 56:
            case 57:
            case 58:
                return 236;
            default:
                return 0;
        }
    }

    // One distance-correlation window (the masked forms' gathered values): MathBlockDistanceWindow, started on it.
    [CudaDevice]
    private static bool mathblocks_window_distance(
        [CudaReadOnly] float* left_values,
        [CudaReadOnly] float* right_values,
        int count,
        float* scratch,
        float* value)
    {
        if (count <= 0)
            return false;
        long* totals = stackalloc long[8];
        totals[0] = 0L;
        return Supprocom.MathBlocks.MathBlockDistanceWindow.Row(
            (float*)left_values, (float*)right_values, count - 1, count,
            Supprocom.MathBlocks.MathBlockDistanceWindow.Bits(count), totals, (uint*)scratch, value);
    }

    // The distance-correlation rows first_row .. last_row - 1 of one thread, sliding one state over them.
    [CudaDevice]
    private static void mathblocks_window_distance_rows(
        float* x,
        float* y,
        int width,
        int first_row,
        int last_row,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        uint* sums)
    {
        int bits = Supprocom.MathBlocks.MathBlockDistanceWindow.Bits(width);
        long* totals = stackalloc long[8];
        totals[0] = 0L;
        for (int end = first_row; end < last_row; end++)
        {
            bool row_valid = false;
            float value = 0.0f;
            if (end >= width - 1)
                row_valid = Supprocom.MathBlocks.MathBlockDistanceWindow.Row(x, y, end, width, bits, totals, sums, &value);
            if (sibling)
                boolean_result[end] = row_valid;
            else
                result[end] = row_valid ? value : fill;
        }
    }

    // Sifts values[root] down in the max-heap of the first end values.
    [CudaDevice]
    private static void mathblocks_window_heap_sift(float* values, int root, int end)
    {
        int child = 2 * root + 1;
        while (child < end)
        {
            if (child + 1 < end && values[child + 1] > values[child])
                child++;
            if (!(values[child] > values[root]))
                break;
            float moved = values[root];
            values[root] = values[child];
            values[child] = moved;
            root = child;
            child = 2 * root + 1;
        }
    }

    // Sorts count values ascending in place. The order of equal values (-0.0 and +0.0 among them) is not defined, which
    // the rank counts below do not need: they only compare. Not used with a NaN.
    [CudaDevice]
    private static void mathblocks_window_heap_sort(float* values, int count)
    {
        for (int start = count / 2 - 1; start >= 0; start--)
            mathblocks_window_heap_sift(values, start, count);
        for (int end = count - 1; end > 0; end--)
        {
            float top = values[0];
            values[0] = values[end];
            values[end] = top;
            mathblocks_window_heap_sift(values, 0, end);
        }
    }

    // The average rank of value among the count sorted values: the same exact counts as mathblocks_statistics_rank_at,
    // found by binary search (the values below it, the values not above it), and the same expression.
    [CudaDevice]
    private static float mathblocks_window_sorted_rank([CudaReadOnly] float* sorted, int count, float value)
    {
        int low = 0;
        int high = count;
        while (low < high)
        {
            int middle = low + (high - low) / 2;
            if (sorted[middle] < value)
                low = middle + 1;
            else
                high = middle;
        }
        int lower = low;
        high = count;
        while (low < high)
        {
            int middle = low + (high - low) / 2;
            if (sorted[middle] > value)
                high = middle;
            else
                low = middle + 1;
        }
        int equal = low - lower;
        return lower + (equal + 1.0f) / 2.0f;
    }

    // The average ranks of a into scratch[0, count) and of b into scratch[count, 2 * count), the values of
    // mathblocks_statistics_rank. With no NaN a sorted copy and a binary search give the same counts; the
    // two ranks of a row are kept as twice their value (an integer below 2^31, exact) in the two halves of one
    // 64-bit word while the second sorted copy is in the second half of the scratch. A NaN, or a count above 2^28,
    // takes the counting loop.
    [CudaDevice]
    private static void mathblocks_window_ranks(
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        float* scratch)
    {
        float* left = scratch;
        float* right = scratch + count;
        bool fast = count <= 4095;
        for (int index = 0; fast && index < count; index++)
            if (float.IsNaN(a[index]) || float.IsNaN(b[index]))
                fast = false;
        if (!fast)
        {
            mathblocks_statistics_rank(a, count, left);
            mathblocks_statistics_rank(b, count, right);
            return;
        }
        for (int index = 0; index < count; index++)
            right[index] = a[index];
        mathblocks_window_heap_sort(right, count);
        // Why the packing is exact: a rank is lower + (equal + 1.0) / 2.0 with both counts at most count, so it is a
        // multiple of 0.5 below 2^23 and every operation of the expression is exact. Twice the rank is an integer
        // of at most 2 * count, below 2^13 for the count bound of 4095 (above it the counting loop runs), so it fits
        // 16 bits, and (float)twice * 0.5 gives back the same value. The top three bits of a word stay zero, so the
        // word is never a NaN or infinity, and it is only copied, never computed on, until unpacked.
        for (int index = 0; index < count; index++)
        {
            int twice = (int)(mathblocks_window_sorted_rank(right, count, a[index]) * 2.0f);
            left[index] = BitConverter.Int32BitsToSingle(twice << 16);
        }
        for (int index = 0; index < count; index++)
            right[index] = b[index];
        mathblocks_window_heap_sort(right, count);
        for (int index = 0; index < count; index++)
        {
            int twice = (int)(mathblocks_window_sorted_rank(right, count, b[index]) * 2.0f);
            left[index] = BitConverter.Int32BitsToSingle(BitConverter.SingleToInt32Bits(left[index]) | twice);
        }
        for (int index = 0; index < count; index++)
        {
            int packed = BitConverter.SingleToInt32Bits(left[index]);
            right[index] = (float)(packed & 0xffff) * 0.5f;
            left[index] = (float)((packed >> 16) & 0xffff) * 0.5f;
        }
    }

    // The source's median of the first count scratch values, sorted with the merge sort into the buffer after them.
    [CudaDevice]
    private static float mathblocks_window_scratch_median(float* scratch, int count)
    {
        float* sorted = mathblocks_stable_merge_sort(scratch, scratch + count, count, false);
        return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
    }

    // vector.standardize on the window, taken at its last position. The window is invalid when any standardized
    // value is not finite, as for the source.
    [CudaDevice]
    private static bool mathblocks_window_standardize_last(
        [CudaReadOnly] float* values,
        int count,
        float* value)
    {
        if (count <= 0)
            return false;
        // The moments of mathblocks_vector_standardize_moments with the same operations in the same order, and without a
        // return at the first quotient that is not finite, so that every row takes the same path whatever the values. The
        // variance is never negative, so the square root is that of mathblocks_square_root.
        float scale = mathblocks_square_values_scale(values, count, 16);
        float mean = mathblocks_scaled_sum(values, count, scale) / count;
        float variance = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float difference = values[index] * scale - mean;
            variance += difference * difference;
        }
        variance /= count;
        float deviation = MathF.Sqrt(variance);
        bool finite = true;
        for (int index = 0; index < count; index++)
            if (!float.IsFinite((values[index] * scale - mean) / deviation))
                finite = false;
        *value = (values[count - 1] * scale - mean) / deviation;
        return finite;
    }

    // Evaluates the source on one window of count rows: a and b are the series windows (b is null for a single
    // series), flags is the Boolean series window of path.longest-true-run, and the parameters are the source's
    // scalar inputs. The validity rules are those of the source's dispatcher case. Returns whether the result is
    // valid; value holds the result.
    // window.statistics.central-moment: the power is taken per window and value, by the multiplications of the integer
    // power of the source, chosen once for the window.
    [CudaDevice]
    private static bool mathblocks_window_central_moment(
        [CudaReadOnly] float* values,
        int count,
        float order_value,
        float* value)
    {
        int order = 0;
        if (count <= 0 || !mathblocks_nonnegative_integer(order_value, &order))
            return false;
        float mean = mathblocks_compensated_sum(values, count) / count;
        float sum = 0.0f;
        if (order == 0)
        {
            for (int index = 0; index < count; index++)
                sum += 1.0f;
        }
        else if (order == 1)
        {
            for (int index = 0; index < count; index++)
                sum += values[index] - mean;
        }
        else if (order == 2)
        {
            for (int index = 0; index < count; index++)
            {
                float change = values[index] - mean;
                sum += change * change;
            }
        }
        else if (order == 3)
        {
            for (int index = 0; index < count; index++)
            {
                float change = values[index] - mean;
                sum += change * (change * change);
            }
        }
        else if (order == 4)
        {
            for (int index = 0; index < count; index++)
            {
                float change = values[index] - mean;
                float square = change * change;
                sum += square * square;
            }
        }
        else
        {
            for (int index = 0; index < count; index++)
            {
                float power_base = values[index] - mean;
                float result = 1.0f;
                for (int remaining = order; remaining != 0; remaining >>= 1)
                {
                    if ((remaining & 1) != 0)
                        result *= power_base;
                    if (remaining > 1)
                        power_base *= power_base;
                }
                sum += result;
            }
        }
        *value = sum / count;
        return float.IsFinite(*value);
    }

    // window.path.maximum-relative-decline: while the running maximum stays at one positive value, the largest decline
    // of those rows is that of their smallest value, so there is one division per new maximum and one at the end. At a
    // zero maximum 0 / 0 or +inf make the window invalid. It mirrors MathBlockWindowTermKernels.MaximumRelativeDecline.
    [CudaDevice]
    private static bool mathblocks_window_relative_decline(
        [CudaReadOnly] float* values,
        int count,
        float* value)
    {
        if (count <= 0)
            return false;
        float maximum = values[0];
        float lowest = maximum;
        float decline = 0.0f;
        for (int index = 1; index < count; index++)
        {
            float current = values[index];
            if (current > maximum)
            {
                if (lowest < maximum && maximum > 0.0f)
                {
                    float candidate = (maximum - lowest) / maximum;
                    if (candidate > decline)
                        decline = candidate;
                }
                maximum = current;
                lowest = current;
                if (current == 0.0f)
                    return false;
            }
            else
            {
                if (current < lowest)
                    lowest = current;
                if (maximum == 0.0f && (current == 0.0f || BitConverter.SingleToInt32Bits(maximum) >= 0))
                    return false;
            }
        }
        if (lowest < maximum && maximum > 0.0f)
        {
            float candidate = (maximum - lowest) / maximum;
            if (candidate > decline)
                decline = candidate;
        }
        *value = decline;
        return float.IsFinite(decline);
    }

    [CudaDevice]
    private static bool mathblocks_window_value(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        [CudaReadOnly] CudaInt32* flags,
        int count,
        [CudaReadOnly] MathBlockSlot* first_parameter,
        [CudaReadOnly] MathBlockSlot* second_parameter,
        float* scratch,
        float* strided_scratch,
        int scratch_stride,
        float* value)
    {
        switch (source)
        {
            case 0:
            {
                int lag = 0;
                if (!mathblocks_sequence_positive_integer(first_parameter->scalar_value, &lag) || lag >= count)
                    return false;
                *value = mathblocks_statistics_pearson(a, a + lag, count - lag);
                break;
            }
            case 1:
                return mathblocks_window_central_moment(a, count, first_parameter->scalar_value, value);
            case 16:
                return mathblocks_statistics_moment_value(a, count, first_parameter->scalar_value, false, value);
            case 2:
                return mathblocks_window_distance(a, b, count, scratch, value);
            case 3:
                if (count <= 0 || scratch == null)
                    return false;
                mathblocks_statistics_sort_copy(a, count, scratch, false);
                *value =
                    mathblocks_statistics_sorted_quantile(scratch, count, 0.75f) -
                    mathblocks_statistics_sorted_quantile(scratch, count, 0.25f);
                break;
            case 4:
                return mathblocks_statistics_kendall_value(a, b, count, strided_scratch, scratch_stride, value);
            case 5:
            case 6:
            case 7:
            case 9:
            case 10:
            case 18:
            {
                if (count <= 0)
                    return false;
                if (source == 10 || source == 18)
                {
                    float covariance = mathblocks_statistics_population_covariance(a, b, count);
                    *value = source == 10
                        ? covariance
                        : covariance * count / (count - 1.0f);
                }
                else if (source == 7)
                {
                    *value = mathblocks_statistics_linear_slope(a, b, count);
                }
                else if (source == 5)
                {
                    *value = mathblocks_statistics_linear_intercept(a, b, count);
                }
                else
                {
                    float correlation = mathblocks_statistics_pearson(a, b, count);
                    *value = source == 6 ? correlation * correlation : correlation;
                }
                break;
            }
            case 8:
            {
                if (count <= 0 || scratch == null)
                    return false;
                float* sorted = scratch;
                float* deviations = scratch + count;
                mathblocks_statistics_sort_copy(a, count, sorted, false);
                float median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
                for (int index = 0; index < count; index++)
                    deviations[index] = MathF.Abs(a[index] - median);
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
                *value = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
                break;
            }
            case 11:
            case 12:
                return mathblocks_statistics_shape_moment_value(a, count, source == 11, value);
            case 13:
            case 14:
            case 19:
            case 20:
            {
                if (count <= 0)
                    return false;
                if (source == 13 || source == 19)
                {
                    *value = mathblocks_statistics_standard_deviation(a, count, source == 19);
                    break;
                }
                *value = mathblocks_statistics_variance(a, count, source == 20);
                break;
            }
            case 15:
            {
                if (count <= 0 || scratch == null)
                    return false;
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
                *value = mathblocks_window_scratch_median(scratch, average_count);
                break;
            }
            case 17:
                *value = mathblocks_root_mean_square(a, count);
                break;
            case 21:
            {
                if (count <= 0 || scratch == null)
                    return false;
                float* left_ranks = scratch;
                float* right_ranks = scratch + count;
                mathblocks_window_ranks(a, b, count, scratch);
                *value = mathblocks_statistics_pearson(left_ranks, right_ranks, count);
                break;
            }
            case 22:
            {
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
                if (slope_count <= 0)
                    return false;
                *value = mathblocks_window_scratch_median(scratch, slope_count);
                break;
            }
            case 23:
            case 24:
                return mathblocks_statistics_weighted_value(a, b, count, count, source == 24, value);
            case 25:
                *value = mathblocks_sequence_longest_run_value(flags, count);
                return true;
            case 26:
                return mathblocks_sequence_decline_value(a, count, false, value);
            case 27:
                return mathblocks_window_relative_decline(a, count, value);
            case 28:
                return mathblocks_sequence_variation_value(a, count, first_parameter->scalar_value, false, value);
            case 29:
                return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
            case 30:
                return mathblocks_sequence_recurrence_value(a, count, first_parameter->scalar_value, value);
            case 31:
                return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
            case 32:
            case 33:
                *value = mathblocks_sequence_sign_change_value(a, count, source == 32);
                return true;
            case 34:
                *value = mathblocks_sequence_first_passage_value(
                    a,
                    count,
                    first_parameter->scalar_value,
                    second_parameter->boolean_value != 0);
                return true;
            case 35:
            case 36:
            case 37:
            case 38:
            case 39:
                if (!mathblocks_probability_distribution(a, count))
                    return false;
                if (source == 35)
                {
                    *value = mathblocks_probability_entropy(a, count);
                }
                else if (source == 39)
                {
                    // 0.693147182f (0x3f317218) equals mathblocks_natural_logarithm(2.0f) bit for bit.
                    *value = mathblocks_probability_entropy(a, count) / 0.693147182f;
                }
                else if (source == 38)
                {
                    *value = 1.0f - mathblocks_compensated_product_sum(a, a, count);
                }
                else if (!mathblocks_probability_ordered_entropy_value(
                             a,
                             count,
                             first_parameter->scalar_value,
                             source == 36,
                             value))
                {
                    return false;
                }
                break;
            case 40:
            case 41:
            {
                float sum = mathblocks_compensated_sum(a, count);
                *value = source == 41 ? sum / count : sum;
                break;
            }
            case 42:
            case 43:
            {
                if (count <= 0)
                    return false;
                float selected = a[0];
                for (int index = 1; index < count; index++)
                    selected = source == 43
                        ? mathblocks_maximum(selected, a[index])
                        : mathblocks_minimum(selected, a[index]);
                *value = selected;
                return true;
            }
            case 44:
                return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
            case 45:
                *value = mathblocks_compensated_absolute_sum(a, count);
                break;
            case 46:
                *value = mathblocks_l2_norm(a, count);
                break;
            case 47:
            case 48:
            {
                float probability = source == 47 ? 0.5f : first_parameter->scalar_value;
                if (count <= 0 || scratch == null || probability < 0.0f || probability > 1.0f)
                    return false;
                *value = mathblocks_quantile_values(a, count, scratch, probability);
                break;
            }
            case 49:
            case 50:
                return mathblocks_vector_arg_extreme_value(a, count, source == 49, value);
            case 51:
                *value = mathblocks_vector_rank_at(a, count, count - 1);
                return true;
            case 52:
                return mathblocks_window_standardize_last(a, count, value);
            default:
                return false;
        }
        return float.IsFinite(*value);
    }

    // The window-accurate.* sources (53 sum, 54 mean, 55 population variance, 56 sample variance, 57 population
    // standard deviation, 58 sample standard deviation) mirror MathBlockExactAccumulator and MathBlockWindowAccurate
    // step for step. An accumulator is 59 longs of the thread's scratch: the chunks 0 .. 27 (chunk i counts units
    // of 2^(-352 + 32 i)), the read scratch 28 .. 55, then lowest, highest and the count of additions since the
    // last in-place carry. The sum is exact, so its value, and every read, does not depend on the order or history
    // of the additions; a thread can start from any earlier row.
    [CudaDevice]
    private static float mathblocks_window_power_of_two(int exponent)
    {
        return BitConverter.Int32BitsToSingle((exponent + 127) << 23);
    }

    [CudaDevice]
    private static void mathblocks_window_exact_clear(long* accumulator)
    {
        for (int index = 0; index < 56; index++)
            accumulator[index] = 0L;
        accumulator[56] = 28L;
        accumulator[57] = -1L;
        accumulator[58] = 0L;
    }

    // Adds value * 2^shift to the chunks of target in pieces below 2^32 and returns the lowest chunk index touched.
    [CudaDevice]
    private static int mathblocks_window_exact_add_to(long* target, float value, int shift, bool subtract)
    {
        int bits = BitConverter.SingleToInt32Bits(value);
        bool negative = (bits < 0) != subtract;
        int biased = (bits >> 23) & 255;
        long significand = bits & 8388607;
        int exponent;
        if (biased == 0)
        {
            exponent = -149;
        }
        else
        {
            significand |= 1L << 23;
            exponent = biased - 150;
        }
        int position = exponent + shift + 352;
        int index = position >> 5;
        int offset = position & 31;
        long shifted = significand << offset;
        long first = shifted & 4294967295L;
        long second = shifted >> 32;
        if (negative)
        {
            target[index] -= first;
            target[index + 1] -= second;
        }
        else
        {
            target[index] += first;
            target[index + 1] += second;
        }
        return index;
    }

    // Carries chunks first .. last into [0, 2^32) and adds the final carry to chunk last + 1, which then holds the
    // sign of the value.
    [CudaDevice]
    private static long mathblocks_window_exact_carry(long* target, int first, int last)
    {
        long carry = 0L;
        for (int index = first; index <= last; index++)
        {
            long current = target[index] + carry;
            carry = current >> 32;
            target[index] = current & 4294967295L;
        }
        target[last + 1] += carry;
        return target[last + 1];
    }

    [CudaDevice]
    private static void mathblocks_window_exact_negate(long* target, int first, int last)
    {
        for (int index = first; index <= last; index++)
            target[index] = -target[index];
    }

    [CudaDevice]
    private static void mathblocks_window_exact_add(long* accumulator, float value, int shift, bool subtract)
    {
        if (value == 0.0f)
            return;
        int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
        if (index < accumulator[56])
            accumulator[56] = index;
        if (index + 1 > accumulator[57])
            accumulator[57] = index + 1;
        accumulator[58] += 1L;
        if (accumulator[58] == 134217728L)
        {
            mathblocks_window_exact_carry(accumulator, (int)accumulator[56], (int)accumulator[57]);
            accumulator[57] += 1L;
            accumulator[58] = 0L;
        }
    }

    [CudaDevice]
    private static void mathblocks_window_split(float a, float* high, float* low)
    {
        float c = 4097.0f * a;
        *high = c - (c - a);
        *low = a - *high;
    }

    // Dekker's product without FMA: p = fl(a b) and p + e = a b exactly, barring overflow and underflow.
    [CudaDevice]
    private static void mathblocks_window_two_product(float a, float b, float* p, float* e)
    {
        *p = a * b;
        float ah = 0.0f;
        float al = 0.0f;
        float bh = 0.0f;
        float bl = 0.0f;
        mathblocks_window_split(a, &ah, &al);
        mathblocks_window_split(b, &bh, &bl);
        *e = ((ah * bh - *p) + ah * bl + al * bh) + al * bl;
    }

    // Adds (or subtracts) value^2 exactly as the product pair of value scaled by 2^90 below 2^-40 or by 2^-70 above
    // 2^40, added back at that scale.
    [CudaDevice]
    private static void mathblocks_window_exact_add_square(long* accumulator, float value, bool subtract)
    {
        if (value == 0.0f)
            return;
        float magnitude = MathF.Abs(value);
        float scaled = value;
        int shift = 0;
        if (magnitude < mathblocks_window_power_of_two(-40))
        {
            scaled = value * mathblocks_window_power_of_two(90);
            shift = -180;
        }
        else if (magnitude > mathblocks_window_power_of_two(40))
        {
            scaled = value * mathblocks_window_power_of_two(-70);
            shift = 140;
        }
        float product = 0.0f;
        float error = 0.0f;
        mathblocks_window_two_product(scaled, scaled, &product, &error);
        mathblocks_window_exact_add(accumulator, product, shift, subtract);
        mathblocks_window_exact_add(accumulator, error, shift, subtract);
    }

    // Copies the chunks into the read scratch in canonical form with the magnitude of the value and returns top:
    // chunks lowest .. top are in [0, 2^32).
    [CudaDevice]
    private static int mathblocks_window_exact_load(long* accumulator, bool* negative)
    {
        long* scratch = accumulator + 28;
        int lowest = (int)accumulator[56];
        int highest = (int)accumulator[57];
        for (int index = lowest; index <= highest; index++)
            scratch[index] = accumulator[index];
        for (int index = highest + 1; index <= highest + 4; index++)
            scratch[index] = 0L;
        *negative = mathblocks_window_exact_carry(scratch, lowest, highest) < 0L;
        if (*negative)
        {
            mathblocks_window_exact_negate(scratch, lowest, highest + 1);
            mathblocks_window_exact_carry(scratch, lowest, highest + 1);
        }
        return highest + 1;
    }

    // count (1 .. 53) bits of the canonical value starting at the bit with weight 2^position.
    [CudaDevice]
    private static long mathblocks_window_exact_bits([CudaReadOnly] long* value, int position, int count)
    {
        int relative = position + 352;
        int index = relative >> 5;
        int offset = relative & 31;
        ulong word = (ulong)value[index] | ((ulong)value[index + 1] << 32);
        ulong result = word >> offset;
        if (offset != 0)
            result |= (ulong)value[index + 2] << (64 - offset);
        return (long)(result & ((1UL << count) - 1UL));
    }

    // Whether any bit with weight below 2^position is set.
    [CudaDevice]
    private static bool mathblocks_window_exact_any_below([CudaReadOnly] long* value, int lowest, int position)
    {
        int relative = position + 352;
        int index = relative >> 5;
        int offset = relative & 31;
        if ((value[index] & ((1L << offset) - 1L)) != 0L)
            return true;
        for (int chunk = lowest; chunk < index; chunk++)
            if (value[chunk] != 0L)
                return true;
        return false;
    }

    // Rounds a nonnegative canonical value (zero above top) to the nearest single, ties to even, with sticky an
    // extra nonzero part below every chunk bit. The result's bits are built directly.
    [CudaDevice]
    private static float mathblocks_window_exact_round([CudaReadOnly] long* value, int lowest, int top, bool sticky)
    {
        int chunk = top;
        while (chunk >= lowest && value[chunk] == 0L)
            chunk--;
        if (chunk < lowest)
            return 0.0f;
        int bit = 31 - mathblocks_leading_zeros((uint)value[chunk]);
        int most = -352 + 32 * chunk + bit;
        int least = most - 23 < -149 ? -149 : most - 23;
        int count = most - least + 1;
        long significand = count > 0 ? mathblocks_window_exact_bits(value, least, count) : 0L;
        bool round = mathblocks_window_exact_bits(value, least - 1, 1) != 0L;
        bool below = sticky || mathblocks_window_exact_any_below(value, lowest, least - 1);
        if (round && (below || (significand & 1L) != 0L))
            significand++;
        if (significand == 1L << 24)
        {
            significand = 1L << 23;
            least++;
        }
        if (significand >= 1L << 23)
        {
            int biased = least + 150;
            if (biased >= 255)
                return BitConverter.Int32BitsToSingle(0x7f800000);
            return BitConverter.Int32BitsToSingle((biased << 23) | (int)(significand - (1L << 23)));
        }
        return BitConverter.Int32BitsToSingle((int)significand);
    }

    // high = RN(S) and low = RN(S - high); an overflow gives an infinite high and a zero low. zero tells whether
    // the exact value is 0, which a high of 0 alone doesn't (S may round to 0).
    [CudaDevice]
    private static void mathblocks_window_exact_read_pair(long* accumulator, float* high, float* low, bool* zero)
    {
        *high = 0.0f;
        *low = 0.0f;
        *zero = true;
        if (accumulator[57] < 0L)
            return;
        long* scratch = accumulator + 28;
        int lowest = (int)accumulator[56];
        bool negative = false;
        int top = mathblocks_window_exact_load(accumulator, &negative);
        for (int index = lowest; index <= top; index++)
            if (scratch[index] != 0L)
                *zero = false;
        *high = mathblocks_window_exact_round(scratch, lowest, top, false);
        if (!float.IsFinite(*high))
        {
            *high = negative ? -*high : *high;
            return;
        }
        mathblocks_window_exact_add_to(scratch, *high, 0, true);
        bool rest_negative = mathblocks_window_exact_carry(scratch, lowest, top) < 0L;
        if (rest_negative)
        {
            mathblocks_window_exact_negate(scratch, lowest, top + 1);
            mathblocks_window_exact_carry(scratch, lowest, top + 1);
        }
        *low = mathblocks_window_exact_round(scratch, lowest, top + 1, false);
        if (rest_negative)
            *low = -*low;
        if (negative)
        {
            *high = -*high;
            *low = -*low;
        }
    }

    // RN(S / divisor) for an integer divisor >= 1 by long division over the canonical chunks, down to four chunks
    // below the leading one, with a nonzero remainder as the sticky bit; the chunks below lowest that it writes are
    // cleared again.
    [CudaDevice]
    private static float mathblocks_window_exact_read_quotient(long* accumulator, int divisor)
    {
        if (accumulator[57] < 0L)
            return 0.0f;
        long* scratch = accumulator + 28;
        int lowest = (int)accumulator[56];
        bool negative = false;
        int top = mathblocks_window_exact_load(accumulator, &negative);
        int leading = top;
        while (leading > lowest && scratch[leading] == 0L)
            leading--;
        int start = leading - 4 < lowest ? leading - 4 : lowest;
        if (start < 0)
            start = 0;
        long remainder = 0L;
        for (int index = top + 1; index >= start; index--)
        {
            long current = (remainder << 32) | scratch[index];
            scratch[index] = current / divisor;
            remainder = current % divisor;
        }
        float result = mathblocks_window_exact_round(scratch, start, top + 1, remainder != 0L);
        for (int index = start; index < lowest; index++)
            scratch[index] = 0L;
        return negative ? -result : result;
    }

    [CudaDevice]
    private static void mathblocks_window_two_sum(float a, float b, float* s, float* e)
    {
        *s = a + b;
        float b_virtual = *s - a;
        float a_virtual = *s - b_virtual;
        *e = (a - a_virtual) + (b - b_virtual);
    }

    [CudaDevice]
    private static void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
    {
        *s = a + b;
        *e = b - (*s - a);
    }

    // (h + l)^2: h^2 exactly plus the rounded cross term 2 h l.
    [CudaDevice]
    private static void mathblocks_window_square(float h, float l, float* sh, float* sl)
    {
        float p = 0.0f;
        float e = 0.0f;
        mathblocks_window_two_product(h, h, &p, &e);
        float low = e + (h + h) * l;
        mathblocks_window_fast_two_sum(p, low, sh, sl);
    }

    // (h + l) / width: the quotient's high part, then the exact remainder h - q width plus l, over width.
    [CudaDevice]
    private static void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
    {
        float divisor = width;
        float high = h / divisor;
        float p = 0.0f;
        float e = 0.0f;
        mathblocks_window_two_product(high, divisor, &p, &e);
        float low = ((h - p) - e + l) / divisor;
        mathblocks_window_fast_two_sum(high, low, qh, ql);
    }

    // (ah + al) - (bh + bl) by the accurate double-double addition, rounded once to double.
    [CudaDevice]
    private static float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
    {
        float sh = 0.0f;
        float sl = 0.0f;
        float th = 0.0f;
        float tl = 0.0f;
        mathblocks_window_two_sum(ah, -bh, &sh, &sl);
        mathblocks_window_two_sum(al, -bl, &th, &tl);
        float c = sl + th;
        float vh = 0.0f;
        float vl = 0.0f;
        mathblocks_window_fast_two_sum(sh, c, &vh, &vl);
        float w = tl + vl;
        float zh = 0.0f;
        float zl = 0.0f;
        mathblocks_window_fast_two_sum(vh, w, &zh, &zl);
        return zh;
    }

    // Whether value is 0 or within [2^-101, largest]; false for an infinity or NaN.
    [CudaDevice]
    private static bool mathblocks_window_in_range(float value, float largest)
    {
        return value == 0.0f ||
            (MathF.Abs(value) >= mathblocks_window_power_of_two(-101) && MathF.Abs(value) <= largest);
    }

    // The rows first_row .. last_row - 1 of a window-accurate source. The thread first adds the up to width - 1 rows
    // before first_row, then adds x[row] and subtracts x[row - width] per row as the sequential CoreCLR pass does;
    // the change count covers the pairs of adjacent rows inside the window in the same way.
    [CudaDevice]
    private static void mathblocks_window_accurate_rows(
        int source,
        [CudaReadOnly] float* x,
        int width,
        int first_row,
        int last_row,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        long* scratch)
    {
        bool variance = source >= 55;
        bool sample = source == 56 || source == 58;
        bool deviation = source >= 57;
        long* first = scratch;
        long* second = scratch + 59;
        mathblocks_window_exact_clear(first);
        if (variance)
            mathblocks_window_exact_clear(second);
        float divisor = sample ? width - 1.0f : width;
        int begin = first_row - width + 1 < 0 ? 0 : first_row - width + 1;
        int changes = 0;
        for (int row = begin; row < last_row; row++)
        {
            mathblocks_window_exact_add(first, x[row], 0, false);
            if (variance)
            {
                mathblocks_window_exact_add_square(second, x[row], false);
                if (row > begin && x[row] != x[row - 1])
                    changes++;
            }
            if (row - width >= begin)
            {
                mathblocks_window_exact_add(first, x[row - width], 0, true);
                if (variance)
                {
                    mathblocks_window_exact_add_square(second, x[row - width], true);
                    if (x[row - width + 1] != x[row - width])
                        changes--;
                }
            }
            if (row < first_row)
                continue;
            bool computed = false;
            float value = 0.0f;
            if (row >= width - 1)
            {
                if (!variance)
                {
                    float low = 0.0f;
                    bool zero = true;
                    if (source == 54)
                        value = mathblocks_window_exact_read_quotient(first, width);
                    else
                        mathblocks_window_exact_read_pair(first, &value, &low, &zero);
                    computed = float.IsFinite(value);
                }
                else
                {
                    float moment = 0.0f;
                    bool in_range = true;
                    if (changes != 0)
                    {
                        float s1h = 0.0f;
                        float s1l = 0.0f;
                        float s2h = 0.0f;
                        float s2l = 0.0f;
                        float qh = 0.0f;
                        float ql = 0.0f;
                        float rh = 0.0f;
                        float rl = 0.0f;
                        bool s1_zero = true;
                        bool s2_zero = true;
                        mathblocks_window_exact_read_pair(first, &s1h, &s1l, &s1_zero);
                        mathblocks_window_exact_read_pair(second, &s2h, &s2l, &s2_zero);
                        mathblocks_window_square(s1h, s1l, &qh, &ql);
                        mathblocks_window_divide_by_integer(qh, ql, width, &rh, &rl);
                        moment = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                        float largest = BitConverter.Int32BitsToSingle(0x7f7fffff);
                        if (!mathblocks_window_in_range(s2h, largest) ||
                            !mathblocks_window_in_range(qh, largest) ||
                            !mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115)) ||
                            (s2h == 0.0f && !s2_zero) || (qh == 0.0f && s1h != 0.0f) ||
                            (moment > 0.0f && moment < mathblocks_window_power_of_two(-101)))
                            in_range = false;
                        else if (moment <= 0.0f)
                            moment = 0.0f;
                    }
                    value = moment / divisor;
                    if (deviation)
                        value = mathblocks_square_root(value);
                    computed = in_range && float.IsFinite(value);
                }
            }
            if (sibling)
                boolean_result[row] = computed;
            else
                result[row] = computed ? value : fill;
        }
    }

    // The order-statistic sources (3 interquartile range, 8 median absolute deviation, 47 median, 48 quantile). A block
    // takes the window ends in groups: the group's values (its rows and the width - 1 before them) are sorted once by all its
    // threads, and each thread slides the window over its run of the group's rows as a set of ranks (MathBlockRankSet,
    // MathBlockOrderStatistic, the core CoreCLR runs too).
    [CudaDevice]
    private static bool mathblocks_window_is_order(int source)
    {
        return source == 3 || source == 8 || source == 47 || source == 48;
    }

    // Rows of one group for blocks of lanes threads: 64 rows per thread, and four widths so that building a thread's
    // set and sorting the rows before the group stay below the sliding. It mirrors WindowCudaBlockCatalog.OrderGroupRows.
    [CudaDevice]
    private static long mathblocks_window_order_group(int width, int lanes)
    {
        long by_lanes = 64L * lanes;
        long by_width = 4L * width;
        return by_lanes > by_width ? by_lanes : by_width;
    }

    // Bytes of one thread's set of ranks below capacity and its cursors, a multiple of 8.
    [CudaDevice]
    private static long mathblocks_window_order_set_bytes(long capacity)
    {
        long words = (capacity + 63) / 64;
        long counts = (capacity + 16383) / 16384 + (capacity + 511) / 512;
        return (8 * words + 4 * (counts + Supprocom.MathBlocks.MathBlockOrderStatistic.Cursors) + 7) / 8 * 8;
    }

    // Scratch floats per thread: a block's scratch holds two arrays of 64-bit sort keys, then the ranks and sorted values
    // in the first and one set per thread from the second on. It mirrors WindowCudaBlockCatalog.OrderScratch.
    [CudaDevice]
    private static long mathblocks_window_order_scratch_count(int width, int lanes)
    {
        long capacity = mathblocks_window_order_group(width, lanes) + width - 1;
        long bytes = 16 * capacity;
        long sets = 8 * capacity + lanes * mathblocks_window_order_set_bytes(capacity);
        if (sets > bytes)
            bytes = sets;
        long floats = (bytes + 4L * lanes - 1) / (4L * lanes);
        return (floats + 1) / 2 * 2;
    }

    // Sorts the keys of one chunk in place (heap sort; the keys differ, so the order is defined).
    [CudaDevice]
    private static void mathblocks_window_key_sort(ulong* keys, int count)
    {
        int start = count / 2;
        int end = count;
        while (end > 1)
        {
            ulong moved = 0UL;
            if (start > 0)
            {
                start--;
                moved = keys[start];
            }
            else
            {
                end--;
                moved = keys[end];
                keys[end] = keys[0];
            }
            int root = start;
            int child = 2 * root + 1;
            while (child < end)
            {
                if (child + 1 < end && keys[child + 1] > keys[child])
                    child++;
                if (keys[child] <= moved)
                    break;
                keys[root] = keys[child];
                root = child;
                child = 2 * root + 1;
            }
            keys[root] = moved;
        }
    }

    // The ranks of a group of size values, by all threads of the block: each sorts its chunk of the keys, then rounds of
    // merges in which each thread writes its chunk of the output (its share of the two runs found on the merge path).
    // rank[position] is the rank of the group's position and sorted[rank] its value.
    [CudaDevice]
    private static void mathblocks_window_group_ranks(
        [CudaReadOnly] float* group,
        int size,
        byte* pool,
        int* rank,
        float* sorted,
        int lane,
        int lanes)
    {
        int chunk = (size + lanes - 1) / lanes;
        int rounds = 0;
        for (long run = chunk; run < size; run *= 2)
            rounds++;
        // The keys end in the second array.
        ulong* first_array = (ulong*)pool;
        ulong* second_array = first_array + size;
        ulong* from = rounds % 2 == 0 ? second_array : first_array;
        ulong* to = rounds % 2 == 0 ? first_array : second_array;
        long begin_long = (long)lane * chunk;
        int begin = begin_long < size ? (int)begin_long : size;
        int stop = size - begin < chunk ? size : begin + chunk;
        for (int position = begin; position < stop; position++)
            from[position] = Supprocom.MathBlocks.MathBlockOrderStatistic.Key(group[position], position);
        mathblocks_window_key_sort(from + begin, stop - begin);
        Cuda.SyncThreads();
        for (long run = chunk; run < size; run *= 2)
        {
            if (begin < stop)
            {
                long pair = begin / (2 * run) * (2 * run);
                long middle = pair + run < size ? pair + run : size;
                long pair_end = pair + 2 * run < size ? pair + 2 * run : size;
                ulong* a = from + (int)pair;
                ulong* b = from + (int)middle;
                int a_count = (int)(middle - pair);
                int b_count = (int)(pair_end - middle);
                int diagonal = (int)(begin - pair);
                int low = diagonal > b_count ? diagonal - b_count : 0;
                int high = diagonal < a_count ? diagonal : a_count;
                while (low < high)
                {
                    int probe = low + (high - low) / 2;
                    if (a[probe] < b[diagonal - 1 - probe])
                        low = probe + 1;
                    else
                        high = probe;
                }
                int i = low;
                int j = diagonal - low;
                for (int index = begin; index < stop; index++)
                {
                    if (j >= b_count || (i < a_count && a[i] < b[j]))
                        to[index] = a[i++];
                    else
                        to[index] = b[j++];
                }
            }
            Cuda.SyncThreads();
            ulong* swap = from;
            from = to;
            to = swap;
        }
        for (int index = begin; index < stop; index++)
        {
            int position = (int)(uint)from[index];
            rank[position] = index;
            sorted[index] = group[position];
        }
        Cuda.SyncThreads();
    }

    // All rows of an order-statistic source; every thread of the block takes part. lane is the thread's index in its block
    // and lanes the threads that share a group (a lane from lanes on only takes part in the barriers); block b of the grid
    // takes the groups b, b + blocks, ... rolling: the rows of sequence.rolling-median and rolling-quantile, one per whole
    // window, written from result[0], with no fill; the maximum of equal values is the first of them and a value that is
    // not finite makes the output invalid.
    [CudaDevice]
    private static void mathblocks_window_order_rows(
        int source,
        [CudaReadOnly] float* x,
        int count,
        int width,
        float probability,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        byte* pool,
        int lane,
        int lanes,
        int block,
        int blocks,
        bool rolling,
        MathBlockSlot* output)
    {
        int kind = source == 3 ? 1 : (source == 8 ? 2 : 0);
        bool computable = source == 3 || source == 8 || !(probability < 0.0f || probability > 1.0f);
        bool first_maximum = rolling && probability == 1.0f;
        int offset = rolling ? 0 : width - 1;
        if (!rolling)
        {
            for (int row = block * lanes + lane; row < width - 1; row += blocks * lanes)
            {
                if (sibling)
                    boolean_result[row] = false;
                else
                    result[row] = fill;
            }
            // The rows before the first window end are no thread's run below.
            if (block == 0 && lane == 0)
                mathblocks_window_clear_owned(x, 0, width - 1, output);
        }
        long group_rows = mathblocks_window_order_group(width, lanes);
        long ends = (long)count - width + 1;
        for (long first = block * group_rows; first < ends; first += blocks * group_rows)
        {
            int rows = (int)(ends - first < group_rows ? ends - first : group_rows);
            int size = rows + width - 1;
            int* rank = (int*)pool;
            float* sorted = (float*)(pool + 4 * size);
            // No thread may still slide over the previous group when its arrays are written again.
            Cuda.SyncThreads();
            mathblocks_window_group_ranks(x + (int)first, size, pool, rank, sorted, lane, lanes);
            int share = (rows + lanes - 1) / lanes;
            long begin_long = (long)lane * share;
            if (begin_long >= rows)
                continue;
            int begin = (int)begin_long;
            int stop = rows - begin < share ? rows : begin + share;
            byte* set = pool + (int)(8L * size + lane * mathblocks_window_order_set_bytes(size));
            ulong* words = (ulong*)set;
            int* counts = (int*)(words + (size + 63) / 64);
            int* cursor = counts + Supprocom.MathBlocks.MathBlockRankSet.CountLength(size);
            Supprocom.MathBlocks.MathBlockRankSet.Clear(words, counts, size);
            for (int position = begin; position < begin + width - 1; position++)
                Supprocom.MathBlocks.MathBlockRankSet.Add(words, counts, size, rank[position]);
            for (int index = begin; index < stop; index++)
            {
                Supprocom.MathBlocks.MathBlockRankSet.Add(words, counts, size, rank[index + width - 1]);
                long row = first + offset + index;
                bool computed = false;
                float value = 0.0f;
                // A probability outside [0, 1] places no member.
                if (computable)
                {
                    if (index == begin)
                        Supprocom.MathBlocks.MathBlockOrderStatistic.Start(kind, words, counts, size, width, probability, cursor);
                    else
                        Supprocom.MathBlocks.MathBlockOrderStatistic.Track(cursor, rank[index + width - 1], 1);
                    value = first_maximum
                        ? Supprocom.MathBlocks.MathBlockOrderStatistic.FirstMaximum(words, counts, size, sorted, width)
                        : Supprocom.MathBlocks.MathBlockOrderStatistic.Value(
                            kind, words, counts, size, sorted, width, probability, cursor);
                    computed = float.IsFinite(value);
                }
                if (rolling)
                {
                    result[row] = value;
                    if (!computed)
                        Cuda.AtomicExchange(ref output->valid, 0);
                }
                else if (sibling)
                    boolean_result[row] = computed;
                else
                    result[row] = computed ? value : fill;
                Supprocom.MathBlocks.MathBlockRankSet.Remove(words, counts, size, rank[index]);
                if (computable)
                    Supprocom.MathBlocks.MathBlockOrderStatistic.Track(cursor, rank[index], -1);
            }
            if (!rolling)
                mathblocks_window_clear_owned(x, (int)first + width - 1 + begin, (int)first + width - 1 + stop, output);
        }
    }

    // sequence.rolling-median (sequence opcode 5) and rolling-quantile (7) on one block: the rows of window.vector.quantile
    // from the first whole window on. The scratch is planned for 128 threads (MathBlocksCUDAProgram), so no more take a share.
    [CudaDevice(Name = "mathblocks_window_rolling_dispatch")]
    private static void mathblocks_window_rolling(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        MathBlockSlot* first = Cuda.ReadOnly(input_count > 0 ? inputs[0] : null);
        MathBlockSlot* second = Cuda.ReadOnly(input_count > 1 ? inputs[1] : null);
        MathBlockSlot* third = Cuda.ReadOnly(input_count > 2 ? inputs[2] : null);
        if (thread == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = first == null || first->valid;
            if (second != null)
                output->valid = output->valid && second->valid;
            if (third != null)
                output->valid = output->valid && third->valid;
        }
        Cuda.SyncThreads();
        if (!output->valid)
            return;
        int width = 0;
        float probability = opcode == 5 ? 0.5f : third->scalar_value;
        if (!mathblocks_sequence_positive_integer(second->scalar_value, &width) || width > first->count ||
            !(probability >= 0.0f && probability <= 1.0f) || output->scratch_pointer == 0)
        {
            if (thread == 0)
                output->valid = 0;
            return;
        }
        int rows = first->count - width + 1;
        bool fits = mathblocks_result_fits(output, rows);
        if (thread == 0)
        {
            output->rows = rows;
            output->count = rows;
            if (!fits)
                output->valid = 0;
        }
        if (!fits)
            return;
        Cuda.SyncThreads();
        int lanes = (int)Cuda.BlockDim.X < 128 ? (int)Cuda.BlockDim.X : 128;
        mathblocks_window_order_rows(
            48,
            (float*)first->data_pointer,
            first->count,
            width,
            probability,
            0.0f,
            false,
            (float*)output->data_pointer,
            null,
            (byte*)output->scratch_pointer,
            thread,
            lanes,
            0,
            1,
            true,
            output);
    }

    // The sources whose per-value work (a logarithm or a power) depends only on the value: raw moment (16), power
    // variation (28), the Shannon (35), Renyi (36), Tsallis (37) and binary Shannon (39) entropies and the geometric
    // mean (44). The block computes each value's term once into its scratch and the rows add the stored terms in the
    // order of the source. A value outside the source's domain gets a NaN term, which makes its rows invalid.
    [CudaDevice]
    private static bool mathblocks_window_has_terms(int source)
    {
        return source == 16 || source == 28 || (source >= 35 && source <= 37) || source == 39 || source == 44;
    }

    [CudaDevice]
    private static float mathblocks_window_term(int source, [CudaReadOnly] float* a, int row, float order)
    {
        float current = a[row];
        if (source == 16)
            return mathblocks_power(current, order);
        if (source == 28)
            return row == 0 ? 0.0f : mathblocks_power(MathF.Abs(current - a[row - 1]), order);
        if (source == 44)
        {
            float logarithm = mathblocks_natural_logarithm(current);
            return float.IsFinite(logarithm) ? logarithm : BitConverter.Int32BitsToSingle(0x7fc00000);
        }
        if (current < 0.0f)
            return BitConverter.Int32BitsToSingle(0x7fc00000);
        if (source == 35 || source == 39 || order == 1.0f)
            return current > 0.0f ? current * mathblocks_natural_logarithm(current) : 0.0f;
        return mathblocks_power(current, order);
    }

    // The rows of the block's share of a term source, in tiles that fit the block's scratch: all threads of the block
    // write the terms of the tile's rows and of the width - 1 rows before them, then take the tile's rows.
    [CudaDevice]
    private static void mathblocks_window_term_rows(
        int source,
        [CudaReadOnly] float* a,
        int count,
        int width,
        float order,
        int thread,
        int threads,
        float* block_scratch,
        int capacity,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        MathBlockSlot* output)
    {
        int lanes = (int)Cuda.BlockDim.X;
        int lane = thread % lanes;
        int block = thread / lanes;
        int blocks = threads / lanes;
        long chunk = ((long)count + blocks - 1) / blocks;
        long first_row = block * chunk;
        if (first_row >= count)
            return;
        long last_row = count - first_row < chunk ? count : first_row + chunk;
        long tile = (long)lanes * capacity - (width - 1);
        float* terms = block_scratch + block * lanes * capacity;
        bool order_valid = true;
        if (source == 16)
        {
            int whole = 0;
            order_valid = mathblocks_nonnegative_integer(order, &whole);
            order = (float)whole;
        }
        else if (source == 28 || source == 36 || source == 37)
        {
            order_valid = order > 0.0f;
        }
        bool finite = true;
        for (long start_row = first_row; start_row < last_row; start_row += tile)
        {
            int tile_first = (int)start_row;
            int tile_end = (int)(last_row - start_row < tile ? last_row : start_row + tile);
            int low = tile_first - width + 1 < 0 ? 0 : tile_first - width + 1;
            if (order_valid)
                for (int row = low + lane; row < tile_end; row += lanes)
                    terms[row - low] = mathblocks_window_term(source, a, row, order);
            Cuda.SyncThreads();
            for (int end = tile_first + lane; end < tile_end; end += lanes)
            {
                bool row_valid = false;
                float value = 0.0f;
                if (end >= width - 1 && order_valid)
                {
                    int start = end - width + 1;
                    float* window = terms + (start - low);
                    bool distribution = source >= 35 && source <= 39;
                    if (!distribution || MathF.Abs(mathblocks_compensated_sum(a + start, width) - 1.0f) <= 1e-5f)
                    {
                        if (source == 44)
                        {
                            value = mathblocks_exponential(mathblocks_compensated_sum(window, width) / width);
                        }
                        else if (source == 35 || source == 39 || ((source == 36 || source == 37) && order == 1.0f))
                        {
                            for (int index = 0; index < width; index++)
                                value -= window[index];
                            if (source == 39)
                                value = value / 0.693147182f;
                        }
                        else
                        {
                            // Power variation adds the width - 1 changes inside the window.
                            float sum = 0.0f;
                            for (int index = source == 28 ? 1 : 0; index < width; index++)
                                sum += window[index];
                            if (source == 16)
                                value = sum / width;
                            else if (source == 28)
                                value = sum;
                            else if (source == 36)
                                value = mathblocks_natural_logarithm(sum) / (1.0f - order);
                            else
                                value = (1.0f - sum) / (order - 1.0f);
                        }
                        row_valid = float.IsFinite(value);
                    }
                }
                finite = finite && float.IsFinite(a[end]);
                if (sibling)
                    boolean_result[end] = row_valid;
                else
                    result[end] = row_valid ? value : fill;
            }
            Cuda.SyncThreads();
        }
        if (!finite)
            Cuda.AtomicExchange(ref output->valid, 0);
    }

    // Thread 0 writes the output header; the other threads only write rows.
    [CudaDevice]
    private static void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
    {
        if (thread != 0)
            return;
        output->scalar_value = 0.0f;
        output->boolean_value = 0;
        output->rows = valid ? count : 0;
        output->count = valid ? count : 0;
        output->valid = valid;
    }

    // The masked forms (opcodes 118 .. 209, opcode = 118 + 2 * index + sibling): window-masked.<source> and
    // window-masked-valid.<source> for the 46 sources of WindowMaskedMathBlocks.Sources, in that order. This table gives the
    // window source (0 .. 52) that each index evaluates; a test pins it to WindowCudaBlockCatalog.MaskedSources.
    [CudaDevice]
    private static int mathblocks_window_masked_source(int index)
    {
        switch (index)
        {
            case 0:
                return 42;
            case 1:
                return 41;
            case 2:
                return 17;
            case 3:
                return 50;
            case 4:
                return 52;
            case 5:
                return 19;
            case 6:
                return 13;
            case 7:
                return 31;
            case 8:
                return 26;
            case 9:
                return 43;
            case 10:
                return 40;
            case 11:
                return 27;
            case 12:
                return 45;
            case 13:
                return 11;
            case 14:
                return 38;
            case 15:
                return 32;
            case 16:
                return 35;
            case 17:
                return 39;
            case 18:
                return 12;
            case 19:
                return 46;
            case 20:
                return 49;
            case 21:
                return 33;
            case 22:
                return 47;
            case 23:
                return 48;
            case 24:
                return 44;
            case 25:
                return 0;
            case 26:
                return 1;
            case 27:
                return 16;
            case 28:
                return 3;
            case 29:
                return 8;
            case 30:
                return 7;
            case 31:
                return 5;
            case 32:
                return 6;
            case 33:
                return 9;
            case 34:
                return 10;
            case 35:
                return 18;
            case 36:
                return 14;
            case 37:
                return 20;
            case 38:
                return 23;
            case 39:
                return 24;
            case 40:
                return 29;
            case 41:
                return 28;
            case 42:
                return 25;
            case 43:
                return 36;
            case 44:
                return 37;
            case 45:
                return 51;
            default:
                return -1;
        }
    }

    // Scratch values one thread needs for one masked window: the unmasked source's scratch, then the gathered float series
    // (none for source 25, whose series is Boolean), then the width window offsets and, for source 25, the width gathered
    // flags. It mirrors WindowCudaBlockCatalog.MaskedScratchDoubles.
    [CudaDevice]
    private static long mathblocks_window_masked_scratch_count(int index, int width)
    {
        int source = mathblocks_window_masked_source(index);
        long float_series = source == 25 ? 0 : mathblocks_window_series_count(source);
        long int_slots = source == 25 ? 2 : 1;
        return mathblocks_window_scratch_count(source, width) + ((float_series + int_slots) * width);
    }

    // One masked form or sibling. The inputs are the source's series, the presence, the source's parameters, the width W, the
    // maximum missing K and, for the form, the fill. Row end >= W - 1 asks the shared core (MathBlockMaskedGather.Row) for the
    // present slots of its window and their count n, gathers the series on them (MathBlockMaskedGather.GatherValues and
    // GatherFlags) and runs today's per-window function on the n gathered values; an index source's index is mapped back to the
    // window slot by MathBlockMaskedGather.Result. The row is the fill (false for the sibling) when slot end is absent, more than K
    // A valid vector holds finite rows only on CoreCLR (MathBlockValue.Vector), so a series row that is read and is not
    // finite makes the result invalid, for the form and its sibling. A computed value that is not finite does not: the
    // row takes the fill and its flag is false (MathBlockWindowKernel.cs:10-11, MathBlockWindowForm.cs:423-427). The
    // thread clears the validity (atomic exchange to 0) for the rows it owns; the header, which sets valid, is always
    // written before this runs (see mathblocks_window_run).
    [CudaDevice]
    private static void mathblocks_window_clear_owned(
        [CudaReadOnly] float* a,
        int first_row,
        int last_row,
        MathBlockSlot* output)
    {
        bool finite = true;
        for (int row = first_row; row < last_row; row++)
            finite = finite && float.IsFinite(a[row]);
        if (!finite)
            Cuda.AtomicExchange(ref output->valid, 0);
    }

    // Evaluates both plain/accurate window forms (opcodes 0 .. 117) and masked window forms (opcodes 118 .. 219)
    // through one shared row loop so mathblocks_window_value has a single device call site and is not duplicated
    // during NVRTC inlining.
    // thread is this thread's index among the threads that evaluate rows; scratch_capacity is the planned
    // scratch floats per thread, and a negative capacity (the device dispatch path) takes the run-time
    // requirement of the width.
    // phase: 0 runs the header (thread 0 writes it, a barrier follows) and the rows in one block (the lane route);
    // 1 is the head of a launch in two nodes, one block, which writes the header only; 2 is the rows of that launch,
    // a grid that never writes the header and only clears validity. The graph runs the head before the rows (a
    // dependency edge), so every clear follows the write of valid.
    [CudaDevice]
    private static void mathblocks_window_run(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output,
        int thread,
        int threads,
        int scratch_capacity,
        int phase)
    {
        bool masked = opcode >= 118;
        int masked_index = (opcode - 118) / 2;
        bool sibling = opcode % 2 != 0;
        int source = masked ? mathblocks_window_masked_source(masked_index) : opcode / 2;
        int arity = source >= 0 ? mathblocks_window_source_arity(source) : 0;
        int series = source >= 0 ? mathblocks_window_series_count(source) : 0;
        bool valid = masked
            ? (source >= 0 && input_count == arity + (sibling ? 3 : 4))
            : (opcode >= 0 && source < 59 && input_count == arity + (sibling ? 1 : 2));
        for (int index = 0; valid && index < input_count; index++)
            if (inputs[index] == null || !inputs[index]->valid)
                valid = false;
        // A valid scalar parameter or fill is finite on CoreCLR (MathBlockValue.Scalar), so a non-finite one makes the call
        // invalid; second_parameter of source 34 (first-passage-index) is a Boolean slot, and width and missing count are
        // checked as finite integers below.
        if (valid && arity > series && !float.IsFinite(inputs[masked ? series + 1 : series]->scalar_value))
            valid = false;
        if (valid && !sibling && !float.IsFinite(inputs[input_count - 1]->scalar_value))
            valid = false;
        if (!valid)
        {
            if (phase != 2)
                mathblocks_window_publish(output, false, 0, thread);
            return;
        }

        MathBlockSlot* first = Cuda.ReadOnly(input_count > 0 ? inputs[0] : null);
        MathBlockSlot* second = Cuda.ReadOnly(series > 1 ? inputs[1] : null);
        MathBlockSlot* presence = Cuda.ReadOnly(masked ? inputs[series] : null);
        int parameter_base = masked ? series + 1 : series;
        MathBlockSlot* first_parameter = Cuda.ReadOnly(arity > series ? inputs[parameter_base] : null);
        MathBlockSlot* second_parameter = Cuda.ReadOnly(arity > series + 1 ? inputs[parameter_base + 1] : null);
        MathBlockSlot* width_input = Cuda.ReadOnly(inputs[masked ? arity + 1 : arity]);
        MathBlockSlot* missing_input = Cuda.ReadOnly(masked ? inputs[arity + 2] : null);
        MathBlockSlot* fill_input = Cuda.ReadOnly(sibling ? null : inputs[masked ? arity + 3 : arity + 1]);
        int count = first->count;
        int width = 0;
        if ((second != null && second->count != count) || (presence != null && presence->count != count))
            valid = false;
        if (!mathblocks_sequence_positive_integer(width_input->scalar_value, &width) || width > count)
            valid = false;
        float missing_value = masked ? missing_input->scalar_value : 0.0f;
        if (masked && (!(missing_value >= 0.0f) || !(missing_value < (float)width) || missing_value != MathF.Truncate(missing_value)))
            valid = false;
        if (!mathblocks_result_fits(output, count))
            valid = false;
        bool order = !masked && mathblocks_window_is_order(source);
        bool terms = !masked && mathblocks_window_has_terms(source);
        long required = 0;
        if (valid)
            required = masked
                ? mathblocks_window_masked_scratch_count(masked_index, width)
                : (order
                    ? mathblocks_window_order_scratch_count(width, (int)Cuda.BlockDim.X)
                    : (terms ? width : mathblocks_window_scratch_count(source, width)));
        long capacity = scratch_capacity < 0 ? required : scratch_capacity;
        if (required > capacity || (required > 0 && output->scratch_pointer == 0))
            valid = false;
        if (phase != 2)
            mathblocks_window_publish(output, valid, count, thread);
        if (!valid || phase == 1)
            return;
        // Every thread reaches this barrier (valid and phase are the same for all of them): the write of valid by
        // thread 0 precedes every clear below. In phase 2 the head node has already completed.
        if (phase == 0)
            Cuda.SyncThreads();

        int missing = (int)missing_value;
        float fill = sibling ? 0.0f : fill_input->scalar_value;
        float* a = (float*)first->data_pointer;
        CudaInt32* flags = (CudaInt32*)first->data_pointer;
        float* b = second == null ? null : (float*)second->data_pointer;
        int* present = presence == null ? null : (int*)presence->data_pointer;
        float* result = (float*)output->data_pointer;
        CudaInt32* boolean_result = (CudaInt32*)output->data_pointer;
        float* scratch = (float*)output->scratch_pointer + thread * (int)capacity;
        float* strided_scratch = masked ? scratch : ((float*)output->scratch_pointer + thread);
        int scratch_stride = masked ? 1 : threads;
        int base_count = masked ? (int)mathblocks_window_scratch_count(source, width) : 0;
        int float_series = source == 25 ? 0 : series;
        float* gathered_first = scratch + base_count;
        float* gathered_second = gathered_first + width;
        int* offsets = (int*)(gathered_first + (float_series * width));
        int* gathered_flags = offsets + width;
        int maps_index = source == 49 || source == 50 ? 1 : 0;
        if (masked && (source == 42 || source == 43 || source == 49 || source == 50))
        {
            int chunk = (count + threads - 1) / threads;
            int begin = thread * chunk;
            int stop = begin + chunk;
            if (stop > count)
                stop = count;
            if (begin < stop)
                Supprocom.MathBlocks.MathBlockMaskedExtreme.Rows(
                    a,
                    present,
                    width,
                    missing,
                    source == 43 || source == 49,
                    source == 49 || source == 50,
                    begin,
                    stop,
                    offsets,
                    fill,
                    sibling,
                    result,
                    (int*)output->data_pointer);
            if (begin < stop)
                mathblocks_window_clear_owned(a, begin, stop, output);
            return;
        }
        if (order)
        {
            int lanes = (int)Cuda.BlockDim.X;
            int block = thread / lanes;
            mathblocks_window_order_rows(
                source,
                a,
                count,
                width,
                source == 48 ? first_parameter->scalar_value : 0.5f,
                fill,
                sibling,
                result,
                boolean_result,
                (byte*)output->scratch_pointer + (int)((long)block * lanes * capacity * 4),
                thread % lanes,
                lanes,
                block,
                threads / lanes,
                false,
                output);
            return;
        }
        if (terms)
        {
            mathblocks_window_term_rows(
                source,
                a,
                count,
                width,
                first_parameter == null ? 0.0f : first_parameter->scalar_value,
                thread,
                threads,
                (float*)output->scratch_pointer,
                (int)capacity,
                fill,
                sibling,
                result,
                boolean_result,
                output);
            return;
        }
        if (!masked && source == 2)
        {
            // Distance correlation slides a state over consecutive rows too: one block of rows per thread.
            long share = ((long)count + threads - 1) / threads;
            long begin = thread * share;
            if (begin >= count)
                return;
            long stop = count - begin < share ? count : begin + share;
            mathblocks_window_distance_rows(
                a, b, width, (int)begin, (int)stop, fill, sibling, result, boolean_result, (uint*)scratch);
            mathblocks_window_clear_owned(a, (int)begin, (int)stop, output);
            mathblocks_window_clear_owned(b, (int)begin, (int)stop, output);
            return;
        }
        if (!masked && source >= 53)
        {
            // These sources slide a state over consecutive rows, so each thread owns one block of rows.
            long rows_per_thread = ((long)count + threads - 1) / threads;
            long first_row = thread * rows_per_thread;
            if (first_row >= count)
                return;
            long last_row = count - first_row < rows_per_thread ? count : first_row + rows_per_thread;
            mathblocks_window_accurate_rows(
                source,
                a,
                width,
                (int)first_row,
                (int)last_row,
                fill,
                sibling,
                result,
                boolean_result,
                (long*)scratch);
            mathblocks_window_clear_owned(a, (int)first_row, (int)last_row, output);
            return;
        }
        bool finite = true;
        for (int end = thread; end < count; end += threads)
        {
            bool row_valid = false;
            float value = 0.0f;
            if (end >= width - 1)
            {
                int start = end - width + 1;
                int window_count = masked
                    ? Supprocom.MathBlocks.MathBlockMaskedGather.Row(present, end, width, missing, offsets)
                    : width;
                if (window_count >= 0)
                {
                    float* window_a = a + start;
                    float* window_b = b == null ? a : b + start;
                    CudaInt32* window_flags = flags + start;
                    if (masked)
                    {
                        if (source == 25)
                        {
                            Supprocom.MathBlocks.MathBlockMaskedGather.GatherFlags((int*)first->data_pointer, start, offsets, window_count, gathered_flags);
                            window_flags = (CudaInt32*)gathered_flags;
                        }
                        else
                        {
                            Supprocom.MathBlocks.MathBlockMaskedGather.GatherValues(a, start, offsets, window_count, gathered_first);
                            window_a = gathered_first;
                            if (series > 1)
                            {
                                Supprocom.MathBlocks.MathBlockMaskedGather.GatherValues(b, start, offsets, window_count, gathered_second);
                                window_b = gathered_second;
                            }
                        }
                    }
                    row_valid = mathblocks_window_value(
                        source,
                        window_a,
                        window_b,
                        window_flags,
                        window_count,
                        first_parameter,
                        second_parameter,
                        scratch,
                        strided_scratch,
                        scratch_stride,
                        &value);
                    if (masked && row_valid)
                        value = Supprocom.MathBlocks.MathBlockMaskedGather.Result(maps_index, value, offsets, window_count);
                }
            }
            // path.longest-true-run (source 25) reads Boolean flags, which have no finiteness.
            finite = finite && (source == 25 || float.IsFinite(a[end])) && (b == null || float.IsFinite(b[end]));
            if (sibling)
                boolean_result[end] = row_valid;
            else
                result[end] = row_valid ? value : fill;
        }
        if (!finite)
            Cuda.AtomicExchange(ref output->valid, 0);
    }

    [CudaDevice(Name = "mathblocks_window_dispatch")]
    private static void mathblocks_window(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_window_run(
            opcode,
            inputs,
            input_count,
            output,
            (int)Cuda.ThreadIdx.X,
            (int)Cuda.BlockDim.X,
            -1,
            0);
    }
}
