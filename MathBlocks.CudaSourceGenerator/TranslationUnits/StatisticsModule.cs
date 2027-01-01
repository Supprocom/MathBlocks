#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

[TranspileToCUDA]
internal static unsafe class StatisticsModule
{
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
    private static float mathblocks_root_mean_square([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_values_scale([CudaReadOnly] float* values, int count, int high_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_sum([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_nonnegative_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_power(float value, float exponent) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_positive_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_set_matrix_shape(MathBlockSlot* output, int rows, int columns) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    internal static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_quiet_nan() => throw new NotSupportedException();
    [CudaDevice]
    private static float mathblocks_statistics_mean([CudaReadOnly] float* values, int count)
    {
        return mathblocks_compensated_sum(values, count) / count;
    }

    // MathBlockScale, which CoreCLR runs too. The Vector unit and others call the first two.
    [CudaDevice]
    private static float mathblocks_square_scale(float largest, int high_exponent)
    {
        return Supprocom.MathBlocks.MathBlockScale.Of(largest, high_exponent);
    }

    [CudaDevice]
    private static float mathblocks_scaled_sum([CudaReadOnly] float* values, int count, float scale)
    {
        return Supprocom.MathBlocks.MathBlockScale.ScaledSum(values, count, scale);
    }

    [CudaDevice]
    private static float mathblocks_even_scale(float largest, int high_exponent)
    {
        return Supprocom.MathBlocks.MathBlockScale.EvenOf(largest, high_exponent);
    }

    [CudaDevice]
    private static float mathblocks_statistics_scaled_variance(
        [CudaReadOnly] float* values,
        int count,
        float scale)
    {
        return Supprocom.MathBlocks.MathBlockScale.ScaledVariance(values, count, scale);
    }

    // The population or sample variance: that of the values times their scale, divided by the scale twice.
    [CudaDevice]
    private static float mathblocks_statistics_variance(
        [CudaReadOnly] float* values,
        int count,
        bool sample)
    {
        float scale = mathblocks_square_values_scale(values, count, 16);
        float variance = mathblocks_statistics_scaled_variance(values, count, scale);
        if (sample)
            variance = variance * count / (count - 1.0f);
        return variance / scale / scale;
    }

    // The population or sample standard deviation: the root of the variance of the scaled values, divided by the scale.
    [CudaDevice]
    private static float mathblocks_statistics_standard_deviation(
        [CudaReadOnly] float* values,
        int count,
        bool sample)
    {
        float scale = mathblocks_square_values_scale(values, count, 16);
        float variance = mathblocks_statistics_scaled_variance(values, count, scale);
        if (sample)
            variance = variance * count / (count - 1.0f);
        return mathblocks_square_root(variance) / scale;
    }

    // The two-series statistics are MathBlockPairMoments, which CoreCLR runs too.
    [CudaDevice]
    private static float mathblocks_statistics_population_covariance(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count)
    {
        return Supprocom.MathBlocks.MathBlockPairMoments.Covariance(left, right, count);
    }

    [CudaDevice]
    private static float mathblocks_statistics_linear_slope(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        return Supprocom.MathBlocks.MathBlockPairMoments.Slope(x, y, count);
    }

    [CudaDevice]
    private static float mathblocks_statistics_linear_intercept(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        return Supprocom.MathBlocks.MathBlockPairMoments.Intercept(x, y, count);
    }

    // The distance correlation from the three moments.
    [CudaDevice]
    private static float mathblocks_statistics_distance_correlation_value(
        float covariance_square,
        float left_variance_square,
        float right_variance_square)
    {
        float denominator = mathblocks_square_root(left_variance_square * right_variance_square);
        return mathblocks_square_root(covariance_square / denominator);
    }

    [CudaDevice]
    private static float mathblocks_statistics_pearson(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count)
    {
        return Supprocom.MathBlocks.MathBlockPairMoments.Correlation(left, right, count);
    }

    [CudaExternal]
    private static float mathblocks_pseudomedian_of_sorted(float* sorted, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending) => throw new NotSupportedException();

    [CudaExternal]
    private static void mathblocks_stable_sort_into([CudaReadOnly] float* values, int count, float* result, float* buffer, bool descending) => throw new NotSupportedException();

    [CudaExternal]
    private static int* mathblocks_stable_pair_index_sort([CudaReadOnly] float* left_values, [CudaReadOnly] float* right_values, int count, int* index_source, int* index_target, int stride) => throw new NotSupportedException();

    // The same with the buffer in the count doubles after result: result needs 2 * count doubles.
    [CudaDevice]
    private static void mathblocks_statistics_sort_copy(
        [CudaReadOnly] float* values,
        int count,
        float* result,
        bool descending)
    {
        mathblocks_stable_sort_into(values, count, result, result + count, descending);
    }

    [CudaDevice]
    private static float mathblocks_statistics_sorted_quantile(
        [CudaReadOnly] float* sorted,
        int count,
        float probability)
    {
        if (count == 1)
            return sorted[0];
        float position = probability * (count - 1);
        int lower = (int)MathF.Floor(position);
        int upper = (int)MathF.Ceiling(position);
        float weight = position - lower;
        return sorted[lower] * (1.0f - weight) + sorted[upper] * weight;
    }

    [CudaDevice]
    private static float mathblocks_statistics_median(float* values, int count)
    {
        float* sorted = mathblocks_stable_merge_sort(values, values + count, count, false);
        return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
    }

    // The average ranks of values into ranks, as MathBlockVectorMath.Rank: the merge sort of Kendall tau-b orders the indices by
    // value (the values as both of its keys), and each run of equal values takes the mean of its 1-based positions. order and
    // buffer hold count ints.
    [CudaDevice]
    private static void mathblocks_statistics_sorted_ranks(
        [CudaReadOnly] float* values,
        int count,
        float* ranks,
        int* order,
        int* buffer)
    {
        int* sorted = mathblocks_stable_pair_index_sort(values, values, count, order, buffer, 1);
        int start = 0;
        while (start < count)
        {
            int end = start + 1;
            while (end < count && values[sorted[end]] == values[sorted[start]])
                end++;
            float rank = (start + 1.0f + end) / 2.0f;
            for (int index = start; index < end; index++)
                ranks[sorted[index]] = rank;
            start = end;
        }
    }

    [CudaDevice]
    private static void mathblocks_statistics_center_distance(
        [CudaReadOnly] float* values,
        int count,
        float* result,
        float* row_means)
    {
        float total_mean = 0.0f;
        for (int row = 0; row < count; row++)
        {
            row_means[row] = 0.0f;
            for (int column = 0; column < count; column++)
            {
                float distance = MathF.Abs(values[row] - values[column]);
                result[row * count + column] = distance;
                row_means[row] += distance;
                total_mean += distance;
            }
            row_means[row] /= count;
        }
        total_mean /= count * count;
        for (int row = 0; row < count; row++)
            for (int column = 0; column < count; column++)
                result[row * count + column] -=
                    row_means[row] + row_means[column] - total_mean;
    }

    [CudaDevice]
    private static bool mathblocks_statistics_moment_value(
        [CudaReadOnly] float* values,
        int count,
        float order_value,
        bool central,
        float* value)
    {
        int order = 0;
        if (count <= 0 ||
            !mathblocks_nonnegative_integer(order_value, &order))
            return false;
        float mean = central ? mathblocks_statistics_mean(values, count) : 0.0f;
        float sum = 0.0f;
        for (int index = 0; index < count; index++)
            sum += mathblocks_power(values[index] - mean, (float)order);
        *value = sum / count;
        return float.IsFinite(*value);
    }

    [CudaDevice]
    private static long mathblocks_statistics_equal_run_pairs([CudaReadOnly] float* sorted, int count, int stride)
    {
        long pairs = 0;
        int run_start = 0;
        float run_value = sorted[0];
        for (int index = 1; index < count; index++)
        {
            float current = sorted[index * stride];
            if (current != run_value)
            {
                long run = index - run_start;
                pairs += (run * (run - 1)) / 2;
                run_start = index;
                run_value = current;
            }
        }
        long last_run = count - run_start;
        return pairs + ((last_run * (last_run - 1)) / 2);
    }

    [CudaDevice]
    private static float* mathblocks_statistics_sort_counting_inversions(
        float* values,
        float* buffer,
        int count,
        int stride,
        long* inversions)
    {
        long count_inversions = 0;
        const int run_width = 8;
        for (int chunk_start = 0; chunk_start < count; chunk_start += run_width)
        {
            int chunk_end = count - chunk_start < run_width ? count : chunk_start + run_width;
            for (int index = chunk_start + 1; index < chunk_end; index++)
            {
                float current = values[index * stride];
                int position = index;
                while (position > chunk_start && current < values[(position - 1) * stride])
                {
                    values[position * stride] = values[(position - 1) * stride];
                    position--;
                }
                values[position * stride] = current;
                count_inversions += index - position;
            }
        }
        if (count <= run_width)
        {
            *inversions = count_inversions;
            return values;
        }
        float* source = values;
        float* target = buffer;
        for (int width = run_width; ; width += width)
        {
            int start = 0;
            while (start < count)
            {
                int remaining = count - start;
                int middle = width < remaining ? start + width : count;
                int pair_width = width > int.MaxValue - width ? int.MaxValue : width + width;
                int end = pair_width < remaining ? start + pair_width : count;
                int left = start;
                int right = middle;
                int position = start;
                while (left < middle && right < end)
                {
                    float left_val = source[left * stride];
                    float right_val = source[right * stride];
                    if (right_val < left_val)
                    {
                        count_inversions += middle - left;
                        target[(position++) * stride] = right_val;
                        right++;
                    }
                    else
                    {
                        target[(position++) * stride] = left_val;
                        left++;
                    }
                }
                while (left < middle)
                    target[(position++) * stride] = source[(left++) * stride];
                while (right < end)
                    target[(position++) * stride] = source[(right++) * stride];
                start = end;
            }
            float* sorted = target;
            target = source;
            source = sorted;
            if (width >= count - width)
                break;
        }
        *inversions = count_inversions;
        return source;
    }

    [CudaDevice]
    private static bool mathblocks_statistics_kendall_value(
        [CudaReadOnly] float* left_values,
        [CudaReadOnly] float* right_values,
        int count,
        float* scratch,
        int stride,
        float* value)
    {
        if (count <= 1)
        {
            *value = mathblocks_quiet_nan();
            return false;
        }
        int* first_half = (int*)scratch;
        int* second_half = first_half + (count * stride);
        int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
        bool ordered_in_first = ordered == first_half;
        float* y_values = ordered_in_first ? (float*)second_half : (float*)first_half;
        float* y_buffer = ordered_in_first ? (float*)first_half : (float*)second_half;

        long left_group_pairs = 0;
        long joint_ties = 0;
        int x_run_start = 0;
        int joint_run_start = 0;
        int first_item = ordered[0];
        float x_run_value = left_values[first_item];
        float y_joint_value = right_values[first_item];
        y_values[0] = y_joint_value;
        for (int index = 1; index < count; index++)
        {
            int item = ordered[index * stride];
            float current_x = left_values[item];
            float current_y = right_values[item];
            y_values[index * stride] = current_y;
            if (current_x != x_run_value)
            {
                long x_run = index - x_run_start;
                left_group_pairs += (x_run * (x_run - 1)) / 2;
                x_run_start = index;
                x_run_value = current_x;
                long joint_run = index - joint_run_start;
                joint_ties += (joint_run * (joint_run - 1)) / 2;
                joint_run_start = index;
                y_joint_value = current_y;
            }
            else if (current_y != y_joint_value)
            {
                long joint_run = index - joint_run_start;
                joint_ties += (joint_run * (joint_run - 1)) / 2;
                joint_run_start = index;
                y_joint_value = current_y;
            }
        }
        long last_x_run = count - x_run_start;
        left_group_pairs += (last_x_run * (last_x_run - 1)) / 2;
        long last_joint_run = count - joint_run_start;
        joint_ties += (last_joint_run * (last_joint_run - 1)) / 2;
        long left_ties = left_group_pairs - joint_ties;

        long discordant = 0;
        float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, &discordant);
        long right_ties = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride) - joint_ties;
        long total_pairs = ((long)count * (count - 1)) / 2;
        long concordant = total_pairs - joint_ties - left_ties - right_ties - discordant;
        *value = (float)(concordant - discordant) /
            mathblocks_square_root(
                (float)(concordant + discordant + left_ties) *
                (float)(concordant + discordant + right_ties));
        return float.IsFinite(*value);
    }

    [CudaDevice]
    private static bool mathblocks_statistics_shape_moment_value(
        [CudaReadOnly] float* values,
        int count,
        bool kurtosis,
        float* value)
    {
        if (count <= 0)
            return false;
        // The ratio does not depend on the scale, so nothing is scaled back.
        float scale = mathblocks_square_values_scale(values, count, 16);
        float mean = mathblocks_scaled_sum(values, count, scale) / count;
        float second_moment = 0.0f;
        float higher_moment = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float difference = values[index] * scale - mean;
            float square = difference * difference;
            second_moment += square;
            higher_moment += kurtosis ? square * square : square * difference;
        }
        second_moment /= count;
        higher_moment /= count;
        *value = kurtosis
            ? higher_moment / (second_moment * second_moment) - 3.0f
            : higher_moment / mathblocks_power(second_moment, 1.5f);
        return float.IsFinite(*value);
    }

    // The weighted mean of the scaled values: the compensated sum of the products over the sum of the scaled weights.
    [CudaDevice]
    private static float mathblocks_statistics_scaled_weighted_mean(
        [CudaReadOnly] float* values,
        [CudaReadOnly] float* weights,
        int count,
        float value_scale,
        float weight_scale,
        float weight_sum)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float product = weights[index] != 0.0f ? values[index] * value_scale * (weights[index] * weight_scale) : 0.0f;
            float next = sum + product;
            correction += MathF.Abs(sum) >= MathF.Abs(product) ? sum - next + product : product - next + sum;
            sum = next;
        }
        return (sum + correction) / weight_sum;
    }

    [CudaDevice]
    private static bool mathblocks_statistics_weighted_value(
        [CudaReadOnly] float* values,
        [CudaReadOnly] float* weights,
        int count,
        int weight_count,
        bool variance,
        float* value)
    {
        // MathBlockStatistics.WeightedMeanSpan and WeightedPopulationVarianceSpan: a value without a weight adds nothing and sets no scale.
        float largest = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float magnitude = MathF.Abs(values[index]);
            largest = weights[index] != 0.0f && magnitude > largest ? magnitude : largest;
        }
        float value_scale = mathblocks_square_scale(largest, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        float weight_scale = mathblocks_square_values_scale(weights, weight_count, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        float weight_sum = mathblocks_scaled_sum(weights, weight_count, weight_scale);
        float mean = mathblocks_statistics_scaled_weighted_mean(values, weights, count, value_scale, weight_scale, weight_sum);
        if (!variance)
        {
            *value = mean / value_scale;
        }
        else
        {
            float numerator = 0.0f;
            for (int index = 0; index < count; index++)
            {
                float difference = values[index] * value_scale - mean;
                numerator += weights[index] != 0.0f ? weights[index] * weight_scale * difference * difference : 0.0f;
            }
            *value = numerator / weight_sum / value_scale / value_scale;
        }
        return float.IsFinite(*value);
    }

    // How many numbers mathblocks_window_pair_series keeps of one window of one series: its largest and its smallest nonzero magnitude, its
    // compensated sum, its mean, and with the scale of the weighted statistics the sum of its values, that scale, or 0 if the scaled sums
    // do not serve the series, its variance, and the square of how much larger the scale of a part of the series can be.
    private const int WindowPairKeptCount = 8;

    // What mathblocks_window_pair_values needs of one series in one window of count rows. Returns how many numbers that is, and writes
    // them to kept if capacity, the room of kept in numbers, is at least that many. With less room nothing is written.
    // Ask for the number first, with a capacity of 0, and give each window of each series that much memory: a later version may keep more
    // numbers, and what they are is not part of the contract. A caller that pairs one series with many others calls this once a window.
    [CudaDevice]
    private static int mathblocks_window_pair_series(
        [CudaReadOnly] float* values,
        int count,
        float* kept,
        int capacity)
    {
        if (capacity >= WindowPairKeptCount)
        {
            float largest = 0.0f;
            float smallest = 0.0f;
            float sum = 0.0f;
            Supprocom.MathBlocks.MathBlockPairMoments.LargestAndSum(values, count, &largest, &smallest, &sum);
            float scale = mathblocks_square_scale(largest, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
            kept[0] = largest;
            kept[1] = smallest;
            kept[2] = sum;
            kept[3] = Supprocom.MathBlocks.MathBlockPairMoments.Mean(values, count, largest, sum);
            kept[4] = scale == 1.0f ? sum : mathblocks_scaled_sum(values, count, scale);
            float mean = kept[3] * scale;
            float squares = 0.0f;
            for (int index = 0; index < count; index++)
            {
                float deviation = values[index] * scale - mean;
                squares += deviation * deviation;
            }
            float variance = squares / count;
            float scaled_smallest = smallest * scale;
            bool fits = largest >= WindowPairSmallestLargest && largest < WindowPairLargest
                && scaled_smallest >= WindowPairSmallest && scaled_smallest >= largest * scale * WindowPairSpread
                && mathblocks_statistics_zero_or_from(mean, WindowPairSmallest)
                && mathblocks_statistics_zero_or_from(variance, WindowPairSmallestMoment);
            float growth = mathblocks_square_scale(smallest, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent) / scale;
            kept[5] = fits ? scale : 0.0f;
            kept[6] = variance;
            kept[7] = growth * growth;
        }
        return WindowPairKeptCount;
    }

    // The twelve two-series statistics of one window of count rows. Each is the value, bit for bit, that
    // mathblocks_window_value gives for its source on the same window, and NaN where mathblocks_window_value gives no valid result.
    // a_kept and b_kept are the numbers that mathblocks_window_pair_series wrote for the window of each series, and capacity is the room,
    // in numbers, that both were filled with. If that room is less than mathblocks_window_pair_series needs, or count is below 1, all
    // twelve are NaN and neither a_kept nor b_kept is read. A capacity larger than the room they were filled with cannot be noticed here.
    // values receives twelve numbers, in this order:
    //    0  statistics.pearson-correlation(a, b)
    //    1  statistics.linear-r-squared(a, b)
    //    2  statistics.population-covariance(a, b)
    //    3  statistics.sample-covariance(a, b)
    //    4  statistics.linear-slope(a, b)
    //    5  statistics.linear-intercept(a, b)
    //    6  statistics.weighted-mean(a, b), with b the weights
    //    7  statistics.weighted-population-variance(a, b), with b the weights
    //    8  statistics.linear-slope(b, a)
    //    9  statistics.linear-intercept(b, a)
    //   10  statistics.weighted-mean(b, a), with a the weights
    //   11  statistics.weighted-population-variance(b, a), with a the weights
    [CudaDevice]
    private static void mathblocks_window_pair_values(
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        [CudaReadOnly] float* a_kept,
        [CudaReadOnly] float* b_kept,
        int capacity,
        float* values)
    {
        if (capacity < WindowPairKeptCount || count < 1)
        {
            for (int index = 0; index < 12; index++)
                values[index] = mathblocks_quiet_nan();
            return;
        }
        if (!mathblocks_statistics_pair_scaled(a, b, count, a_kept, b_kept, values))
        {
            mathblocks_statistics_pair_moments(a, b, count, a_kept, b_kept, values);
            mathblocks_statistics_pair_weighted(a, b, count, a_kept, b_kept, values);
        }
        for (int index = 0; index < 12; index++)
            if (!float.IsFinite(values[index]))
                values[index] = mathblocks_quiet_nan();
    }

    // UGG override: UGG7001
    // Why: 2^-40 and 2^87: the scale of a largest magnitude in between, its inverse and the squares of both are normal numbers.
    private const float WindowPairSmallestLargest = 9.09494702e-13f, WindowPairLargest = 1.54742505e26f;

    // UGG override: UGG7001
    // Why: 2^-26 and 2^-50. With every scaled nonzero value, mean and weighted mean from 2^-26 up, a deviation is 0 or at least 2^-49, so a
    // product of two of them and one with a weight are normal numbers of at least 2^-124. 2^-50 keeps the smallest value of a series whole
    // in the scales of the single statistics too.
    private const float WindowPairSmallest = 1.49011612e-08f, WindowPairSpread = 8.8817842e-16f;

    // UGG override: UGG7001
    // Why: 2^-60 and 2^-125. Quotients of variances and covariances from 2^-60 up are normal numbers here and in the scales of the single
    // statistics, and a rounded number of at least 2^-125 was rounded as a normal one.
    private const float WindowPairSmallestMoment = 8.67361738e-19f, WindowPairSmallestResult = 2.3509887e-38f;

    // UGG override: UGG7001
    // Why: 2^90: 2^31 products of a weight and the square of a deviation from a weighted mean below this add up to less than 2^126.
    private const float WindowPairRoom = 1.23794004e27f;

    // Whether value is 0 or has at least the magnitude smallest.
    [CudaDevice]
    private static bool mathblocks_statistics_zero_or_from(float value, float smallest) => value == 0.0f || MathF.Abs(value) >= smallest;

    // Whether result, which is 0 only if source is, is finite and was rounded as a normal number.
    [CudaDevice]
    private static bool mathblocks_statistics_result_holds(float result, float source) =>
        source == 0.0f || (MathF.Abs(result) >= WindowPairSmallestResult && float.IsFinite(result));

    // Whether a weighted mean at the scale of its series holds, and leaves room for the squares of the deviations from it. If a weight of 0
    // leaves the largest values out, the single statistic scales by the largest of the others: growth is the square of the most that this adds.
    [CudaDevice]
    private static bool mathblocks_statistics_weighted_mean_holds(float mean, float largest_weight, float growth) =>
        mathblocks_statistics_zero_or_from(mean, WindowPairSmallest) && largest_weight * mean * mean * growth < WindowPairRoom;

    // The twelve values in two passes, each series times its scale. Returns false where a number lies outside the ranges above; the
    // values are then not the ones to use. The powers of two come out at the end and change no other bit.
    [CudaDevice]
    private static bool mathblocks_statistics_pair_scaled(
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        [CudaReadOnly] float* a_kept,
        [CudaReadOnly] float* b_kept,
        float* values)
    {
        float a_scale = a_kept[5];
        float b_scale = b_kept[5];
        if (a_scale == 0.0f || b_scale == 0.0f)
            return false;
        float a_mean = a_kept[3] * a_scale;
        float b_mean = b_kept[3] * b_scale;
        float a_sum = a_kept[4];
        float b_sum = b_kept[4];
        float a_variance = a_kept[6];
        float b_variance = b_kept[6];
        // The first pass: the centred products of the covariance, and the compensated sum of the products, which both weighted means divide.
        float centred = 0.0f;
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float left = a[index] * a_scale;
            float right = b[index] * b_scale;
            centred += (left - a_mean) * (right - b_mean);
            float product = left * right;
            float next = sum + product;
            correction += MathF.Abs(sum) >= MathF.Abs(product) ? sum - next + product : product - next + sum;
            sum = next;
        }
        float covariance = centred / count;
        float a_weighted_mean = (sum + correction) / b_sum;
        float b_weighted_mean = (sum + correction) / a_sum;
        // Weights that add up to 0 give no weighted mean and no weighted variance on any way.
        if (!(mathblocks_statistics_zero_or_from(covariance, WindowPairSmallestMoment)
            && (b_sum == 0.0f || mathblocks_statistics_weighted_mean_holds(a_weighted_mean, b_kept[0] * b_scale, a_kept[7]))
            && (a_sum == 0.0f || mathblocks_statistics_weighted_mean_holds(b_weighted_mean, a_kept[0] * a_scale, b_kept[7]))))
            return false;
        // The second pass: each weighted variance needs its weighted mean.
        float a_numerator = 0.0f;
        float b_numerator = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float left = a[index] * a_scale;
            float right = b[index] * b_scale;
            float a_difference = left - a_weighted_mean;
            float b_difference = right - b_weighted_mean;
            a_numerator += right * a_difference * a_difference;
            b_numerator += left * b_difference * b_difference;
        }
        float a_inverse = 1.0f / a_scale;
        float b_inverse = 1.0f / b_scale;
        float a_slope = covariance / a_variance;
        float b_slope = covariance / b_variance;
        float a_product = a_slope * a_mean;
        float b_product = b_slope * b_mean;
        float a_rise = a_product * b_inverse;
        float b_rise = b_product * a_inverse;
        float correlation = covariance / (mathblocks_square_root(a_variance) * mathblocks_square_root(b_variance));
        values[0] = correlation;
        values[1] = correlation * correlation;
        values[2] = covariance * a_inverse * b_inverse;
        values[3] = values[2] * count / (count - 1.0f);
        values[4] = a_slope * (a_scale * b_inverse);
        values[5] = b_kept[3] - a_rise;
        values[6] = a_weighted_mean * a_inverse;
        values[7] = a_numerator / b_sum * a_inverse * a_inverse;
        values[8] = b_slope * (b_scale * a_inverse);
        values[9] = a_kept[3] - b_rise;
        values[10] = b_weighted_mean * b_inverse;
        values[11] = b_numerator / a_sum * b_inverse * b_inverse;
        // A series without deviations has no slope and no correlation on any way.
        return mathblocks_statistics_result_holds(values[2], covariance)
            && (b_sum == 0.0f || mathblocks_statistics_result_holds(values[7], a_numerator))
            && (a_sum == 0.0f || mathblocks_statistics_result_holds(values[11], b_numerator))
            && (a_variance == 0.0f || (mathblocks_statistics_result_holds(values[4], covariance)
                && (a_mean == 0.0f || (mathblocks_statistics_result_holds(a_product, covariance) && mathblocks_statistics_result_holds(a_rise, covariance)))))
            && (b_variance == 0.0f || (mathblocks_statistics_result_holds(values[8], covariance)
                && (b_mean == 0.0f || (mathblocks_statistics_result_holds(b_product, covariance) && mathblocks_statistics_result_holds(b_rise, covariance)))));
    }

    // The values 0 to 5, 8 and 9: the kept numbers stand for the first pass over each series, and one second pass serves all eight.
    [CudaDevice]
    private static void mathblocks_statistics_pair_moments(
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        [CudaReadOnly] float* a_kept,
        [CudaReadOnly] float* b_kept,
        float* values)
    {
        Supprocom.MathBlocks.MathBlockPairMoments.MathBlockPairSums sums = default;
        sums.XLargest = a_kept[0];
        sums.XSmallest = a_kept[1];
        sums.XSum = a_kept[2];
        sums.XMean = a_kept[3];
        sums.YLargest = b_kept[0];
        sums.YSmallest = b_kept[1];
        sums.YSum = b_kept[2];
        sums.YMean = b_kept[3];
        Supprocom.MathBlocks.MathBlockPairMoments.AddSecondPass(a, b, count, &sums);
        float correlation = Supprocom.MathBlocks.MathBlockPairMoments.Correlation(a, b, count, &sums);
        float covariance = Supprocom.MathBlocks.MathBlockPairMoments.Covariance(a, b, count, &sums);
        values[0] = correlation;
        values[1] = correlation * correlation;
        values[2] = covariance;
        values[3] = covariance * count / (count - 1.0f);
        values[4] = Supprocom.MathBlocks.MathBlockPairMoments.Slope(a, b, count, &sums);
        values[5] = Supprocom.MathBlocks.MathBlockPairMoments.Intercept(a, b, count, &sums);

        // The same sums with the series exchanged. The conditions on them do not depend on the order.
        Supprocom.MathBlocks.MathBlockPairMoments.MathBlockPairSums exchanged = default;
        exchanged.XLargest = sums.YLargest;
        exchanged.XSmallest = sums.YSmallest;
        exchanged.XSum = sums.YSum;
        exchanged.XMean = sums.YMean;
        exchanged.XPower = sums.YPower;
        exchanged.XVariance = sums.YVariance;
        exchanged.YLargest = sums.XLargest;
        exchanged.YSmallest = sums.XSmallest;
        exchanged.YSum = sums.XSum;
        exchanged.YMean = sums.XMean;
        exchanged.YPower = sums.XPower;
        exchanged.YVariance = sums.XVariance;
        exchanged.Covariance = sums.Covariance;
        exchanged.Holds = sums.Holds;
        values[8] = Supprocom.MathBlocks.MathBlockPairMoments.Slope(b, a, count, &exchanged);
        values[9] = Supprocom.MathBlocks.MathBlockPairMoments.Intercept(b, a, count, &exchanged);
    }

    // The values 6, 7, 10 and 11, as mathblocks_statistics_weighted_value gives them: one pass for both means and one for both variances.
    // The scale of the values follows the largest one with a weight. It is the scale of the whole series, which the kept numbers give,
    // unless a weight of 0 leaves the larger values out. Then, or where a sum is not finite, each mean takes a pass of its own.
    [CudaDevice]
    private static void mathblocks_statistics_pair_weighted(
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        [CudaReadOnly] float* a_kept,
        [CudaReadOnly] float* b_kept,
        float* values)
    {
        float a_scale = mathblocks_square_scale(a_kept[0], Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        float b_scale = mathblocks_square_scale(b_kept[0], Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        float a_sum = a_kept[4];
        float b_sum = b_kept[4];
        float a_largest = 0.0f;
        float b_largest = 0.0f;
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float a_magnitude = MathF.Abs(a[index]);
            float b_magnitude = MathF.Abs(b[index]);
            a_largest = b[index] != 0.0f && a_magnitude > a_largest ? a_magnitude : a_largest;
            b_largest = a[index] != 0.0f && b_magnitude > b_largest ? b_magnitude : b_largest;
            float product = a[index] * a_scale * (b[index] * b_scale);
            float next = sum + product;
            correction += MathF.Abs(sum) >= MathF.Abs(product) ? sum - next + product : product - next + sum;
            sum = next;
        }
        // The products are the same in both orders, and a zero adds nothing; a number that is not finite would, times a weight of 0.
        float a_value_scale = mathblocks_square_scale(a_largest, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        float b_value_scale = mathblocks_square_scale(b_largest, Supprocom.MathBlocks.MathBlockScale.WeightedHighExponent);
        bool shared = a_value_scale == a_scale && b_value_scale == b_scale && float.IsFinite(a_sum) && float.IsFinite(b_sum);
        float a_mean = shared
            ? (sum + correction) / b_sum
            : mathblocks_statistics_scaled_weighted_mean(a, b, count, a_value_scale, b_scale, b_sum);
        float b_mean = shared
            ? (sum + correction) / a_sum
            : mathblocks_statistics_scaled_weighted_mean(b, a, count, b_value_scale, a_scale, a_sum);
        float a_numerator = 0.0f;
        float b_numerator = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float a_difference = a[index] * a_value_scale - a_mean;
            float b_difference = b[index] * b_value_scale - b_mean;
            a_numerator += b[index] != 0.0f ? b[index] * b_scale * a_difference * a_difference : 0.0f;
            b_numerator += a[index] != 0.0f ? a[index] * a_scale * b_difference * b_difference : 0.0f;
        }
        values[6] = a_mean / a_value_scale;
        values[7] = a_numerator / b_sum / a_value_scale / a_value_scale;
        values[10] = b_mean / b_value_scale;
        values[11] = b_numerator / a_sum / b_value_scale / b_value_scale;
    }

    // statistics.pseudomedian: the values sorted with zeros held as +0, the merge sort's buffer the second half of the
    // scratch; the samples and their pair averages are the Window unit's, which holds the core (MathBlockPseudomedian).
    [CudaDevice]
    private static float mathblocks_statistics_pseudomedian(
        [CudaReadOnly] float* values,
        int count,
        float* scratch)
    {
        for (int index = 0; index < count; index++)
            scratch[index] = values[index] + 0.0f;
        return mathblocks_pseudomedian_of_sorted(mathblocks_stable_merge_sort(scratch, scratch + count, count, false), count);
    }

    // Writes the pair slopes of the Theil-Sen estimator for left < right with distinct x in row order and
    // returns their count, or -1 when a difference, rise or slope overflows.
    [CudaDevice]
    private static int mathblocks_statistics_pair_slopes(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        float* slopes)
    {
        int slope_count = 0;
        for (int left = 0; left < count; left++)
        {
            for (int right = left + 1; right < count; right++)
            {
                float difference = x[right] - x[left];
                // An overflowing difference, rise or slope would divide by an infinity or put an infinity in the median: -1.
                if (!float.IsFinite(difference))
                    return -1;
                if (difference != 0.0f)
                {
                    float rise = y[right] - y[left];
                    float slope = rise / difference;
                    if (!float.IsFinite(rise) || !float.IsFinite(slope))
                        return -1;
                    slopes[slope_count++] = slope;
                }
            }
        }
        return slope_count;
    }

    [CudaDevice(Name = "mathblocks_statistics_dispatch")]
    private static void mathblocks_statistics(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        MathBlockSlot* first = Cuda.ReadOnly(input_count > 0 ? inputs[0] : null);
        MathBlockSlot* second = Cuda.ReadOnly(input_count > 1 ? inputs[1] : null);
        if (thread == 0)
        {
            output->scalar_value = 0.0f;
            output->boolean_value = 0;
            output->rows = 0;
            output->count = 0;
            output->valid = first == null || first->valid;
            if (second != null)
                output->valid = output->valid && second->valid;
        }
        Cuda.SyncThreads();
        if (!output->valid)
            return;

        float* a = Cuda.ReadOnly(first == null ? null : (float*)first->data_pointer);
        float* b = Cuda.ReadOnly(second == null ? null : (float*)second->data_pointer);
        float* result = (float*)output->data_pointer;
        float* scratch = (float*)output->scratch_pointer;

        // Distance correlation: the block builds both distance matrices by rows, then centres them. Every sum keeps the
        // order of the one thread: a row sum runs over its row's columns, each of the two matrix totals and each of
        // the three moments is one serial sum over the matrix in index order by a single thread. The totals and the
        // moments are handed between threads through output->scalar_value and the scratch, between barriers.
        // The condition is the one of the case below.
        bool distance_parallel = opcode == 3 && first->count > 0 && first->count == second->count && scratch != null;
        if (distance_parallel)
        {
            int distance_count = first->count;
            int distance_cells = distance_count * distance_count;
            float* left_distances = scratch;
            float* right_distances = scratch + distance_cells;
            float* row_means = right_distances + distance_cells;
            int second_owner = 1 % Cuda.BlockDim.X;
            int third_owner = 2 % Cuda.BlockDim.X;
            // Each side has its own scale, as in MathBlockStatistics.DistanceCorrelation; every thread finds both.
            float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
            float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
            for (int row = thread; row < distance_count; row += Cuda.BlockDim.X)
            {
                row_means[row] = 0.0f;
                for (int column = 0; column < distance_count; column++)
                {
                    float distance = MathF.Abs(a[row] * left_scale - a[column] * left_scale);
                    left_distances[row * distance_count + column] = distance;
                    row_means[row] += distance;
                    right_distances[row * distance_count + column] = MathF.Abs(b[row] * right_scale - b[column] * right_scale);
                }
                row_means[row] /= distance_count;
            }
            Cuda.SyncThreads();
            float left_total = 0.0f;
            float right_total = 0.0f;
            if (thread == 0)
            {
                for (int index = 0; index < distance_cells; index++)
                    left_total += left_distances[index];
                left_total /= distance_count * distance_count;
                output->scalar_value = left_total;
            }
            if (thread == second_owner)
            {
                for (int index = 0; index < distance_cells; index++)
                    right_total += right_distances[index];
                right_total /= distance_count * distance_count;
            }
            Cuda.SyncThreads();
            float left_mean = output->scalar_value;
            for (int row = thread; row < distance_count; row += Cuda.BlockDim.X)
                for (int column = 0; column < distance_count; column++)
                    left_distances[row * distance_count + column] -=
                        row_means[row] + row_means[column] - left_mean;
            Cuda.SyncThreads();
            if (thread == second_owner)
                output->scalar_value = right_total;
            for (int row = thread; row < distance_count; row += Cuda.BlockDim.X)
            {
                row_means[row] = 0.0f;
                for (int column = 0; column < distance_count; column++)
                    row_means[row] += right_distances[row * distance_count + column];
                row_means[row] /= distance_count;
            }
            Cuda.SyncThreads();
            float right_mean = output->scalar_value;
            for (int row = thread; row < distance_count; row += Cuda.BlockDim.X)
                for (int column = 0; column < distance_count; column++)
                    right_distances[row * distance_count + column] -=
                        row_means[row] + row_means[column] - right_mean;
            Cuda.SyncThreads();
            float covariance_moment = 0.0f;
            float left_moment = 0.0f;
            float right_moment = 0.0f;
            if (thread == 0)
                for (int index = 0; index < distance_cells; index++)
                    covariance_moment += left_distances[index] * right_distances[index];
            if (thread == second_owner)
                for (int index = 0; index < distance_cells; index++)
                    left_moment += left_distances[index] * left_distances[index];
            if (thread == third_owner)
                for (int index = 0; index < distance_cells; index++)
                    right_moment += right_distances[index] * right_distances[index];
            Cuda.SyncThreads();
            if (thread == 0)
                scratch[0] = covariance_moment;
            if (thread == second_owner)
                scratch[1] = left_moment;
            if (thread == third_owner)
                scratch[2] = right_moment;
            Cuda.SyncThreads();
        }

        if (thread == 0)
        {
            switch (opcode)
            {
                case 0:
                {
                    int lag = 0;
                    if (!mathblocks_sequence_positive_integer(second->scalar_value, &lag) || lag >= first->count)
                    {
                        output->valid = 0;
                        break;
                    }
                    int count = first->count - lag;
                    output->scalar_value = mathblocks_statistics_pearson(a, a + lag, count);
                    break;
                }
                case 1:
                case 18:
                    if (!mathblocks_statistics_moment_value(
                            a,
                            first->count,
                            second->scalar_value,
                            opcode == 1,
                            &output->scalar_value))
                        output->valid = 0;
                    break;
                case 2:
                {
                    int rows = first->rows;
                    int columns = first->columns;
                    if (!mathblocks_sequence_set_matrix_shape(output, columns, columns))
                        break;
                    // Observations without columns have an empty covariance matrix, with or without rows.
                    if (columns > 0 && (rows <= 0 || scratch == null))
                    {
                        output->valid = 0;
                        break;
                    }
                    for (int column = 0; column < columns; column++)
                        scratch[column] = Supprocom.MathBlocks.MathBlockPairMoments.MeanColumn(a, rows, columns, column);
                    for (int left = 0; left < columns; left++)
                    {
                        for (int right = left; right < columns; right++)
                        {
                            float covariance = Supprocom.MathBlocks.MathBlockPairMoments.ScaledCovarianceAbout(
                                a + left, a + right, rows, columns, scratch[left], scratch[right]);
                            result[left * columns + right] = covariance;
                            result[right * columns + left] = covariance;
                            if (!float.IsFinite(covariance)) output->valid = 0;
                        }
                    }
                    break;
                }
                case 3:
                {
                    int count = first->count;
                    if (count <= 0 || count != second->count || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    float covariance_square = scratch[0];
                    float left_variance_square = scratch[1];
                    float right_variance_square = scratch[2];
                    covariance_square /= count * count;
                    left_variance_square /= count * count;
                    right_variance_square /= count * count;
                    output->scalar_value = mathblocks_statistics_distance_correlation_value(
                        covariance_square, left_variance_square, right_variance_square);
                    break;
                }
                case 4:
                {
                    if (!mathblocks_sequence_set_vector_shape(output, second->count + 1))
                        break;
                    for (int index = 1; index < second->count; index++)
                    {
                        if (b[index] <= b[index - 1])
                        {
                            output->valid = 0;
                            break;
                        }
                    }
                    for (int index = 0; output->valid && index < output->count; index++)
                        result[index] = 0.0f;
                    for (int value_index = 0; output->valid && value_index < first->count; value_index++)
                    {
                        int lower = 0;
                        int upper = second->count;
                        while (lower < upper)
                        {
                            int middle = lower + (upper - lower) / 2;
                            if (a[value_index] <= b[middle])
                                upper = middle;
                            else
                                lower = middle + 1;
                        }
                        result[lower] += 1.0f;
                    }
                    break;
                }
                case 5:
                {
                    if (first->count <= 0 || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    mathblocks_statistics_sort_copy(a, first->count, scratch, false);
                    output->scalar_value =
                        mathblocks_statistics_sorted_quantile(scratch, first->count, 0.75f) -
                        mathblocks_statistics_sorted_quantile(scratch, first->count, 0.25f);
                    break;
                }
                case 6:
                {
                    if (first->count != second->count || (first->count > 24 && scratch == null))
                    {
                        output->valid = 0;
                        break;
                    }
                    bool finite_operands = true;
                    for (int index = 0; index < first->count; index++)
                        finite_operands = finite_operands && float.IsFinite(a[index]) && float.IsFinite(b[index]);
                    if (!finite_operands ||
                        !mathblocks_statistics_kendall_value(a, b, first->count, scratch, 1, &output->scalar_value))
                        output->valid = 0;
                    break;
                }
                case 7:
                case 8:
                case 9:
                case 11:
                case 12:
                case 20:
                {
                    if (first->count <= 0 || first->count != second->count)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (opcode == 12 || opcode == 20)
                    {
                        float covariance = mathblocks_statistics_population_covariance(a, b, first->count);
                        output->scalar_value = opcode == 12
                            ? covariance
                            : covariance * first->count / (first->count - 1.0f);
                    }
                    else if (opcode == 9)
                    {
                        output->scalar_value = mathblocks_statistics_linear_slope(a, b, first->count);
                    }
                    else if (opcode == 7)
                    {
                        output->scalar_value = mathblocks_statistics_linear_intercept(a, b, first->count);
                    }
                    else
                    {
                        float correlation = mathblocks_statistics_pearson(a, b, first->count);
                        output->scalar_value = opcode == 8 ? correlation * correlation : correlation;
                    }
                    break;
                }
                case 10:
                {
                    if (first->count <= 0 || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    float* sorted = scratch;
                    float* deviations = scratch + first->count;
                    mathblocks_statistics_sort_copy(a, first->count, sorted, false);
                    float median = mathblocks_statistics_sorted_quantile(sorted, first->count, 0.5f);
                    for (int index = 0; index < first->count; index++)
                        deviations[index] = MathF.Abs(a[index] - median);
                    mathblocks_statistics_sort_copy(deviations, first->count, sorted, false);
                    output->scalar_value = mathblocks_statistics_sorted_quantile(sorted, first->count, 0.5f);
                    break;
                }
                case 13:
                case 14:
                    if (!mathblocks_statistics_shape_moment_value(
                            a,
                            first->count,
                            opcode == 13,
                            &output->scalar_value))
                        output->valid = 0;
                    break;
                case 15:
                case 16:
                case 21:
                case 22:
                {
                    if (first->count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (opcode == 15 || opcode == 21)
                    {
                        output->scalar_value = mathblocks_statistics_standard_deviation(a, first->count, opcode == 21);
                        break;
                    }
                    output->scalar_value = mathblocks_statistics_variance(a, first->count, opcode == 22);
                    break;
                }
                case 17:
                {
                    if (first->count <= 0 || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    output->scalar_value = mathblocks_statistics_pseudomedian(a, first->count, scratch);
                    break;
                }
                case 19:
                    output->scalar_value = mathblocks_root_mean_square(a, first->count);
                    break;
                case 23:
                {
                    if (first->count <= 0 || first->count != second->count || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    // Two rank vectors, then the two index arrays of the sort.
                    float* left_ranks = scratch;
                    float* right_ranks = scratch + first->count;
                    int* order = (int*)(scratch + 2 * first->count);
                    mathblocks_statistics_sorted_ranks(a, first->count, left_ranks, order, order + first->count);
                    mathblocks_statistics_sorted_ranks(b, first->count, right_ranks, order, order + first->count);
                    output->scalar_value = mathblocks_statistics_pearson(
                        left_ranks,
                        right_ranks,
                        first->count);
                    break;
                }
                case 24:
                {
                    if (first->count != second->count || scratch == null)
                    {
                        output->valid = 0;
                        break;
                    }
                    int count = mathblocks_statistics_pair_slopes(a, b, first->count, scratch);
                    if (count <= 0)
                        output->valid = 0;
                    else
                        output->scalar_value = mathblocks_statistics_median(scratch, count);
                    break;
                }
                case 25:
                case 26:
                    if (first->count != second->count ||
                        !mathblocks_statistics_weighted_value(
                            a,
                            b,
                            first->count,
                            second->count,
                            opcode == 26,
                            &output->scalar_value))
                        output->valid = 0;
                    break;
            }
            if (output->valid && opcode != 2 && opcode != 4 && !float.IsFinite(output->scalar_value))
                output->valid = 0;
        }
    }
}
