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
        public int scratch_bytes;
        public int reserved_after_scratch;
    }

    [CudaExternal(IsPure = true)]
    private static float mathblocks_root_mean_square([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_values_scale([CudaReadOnly] float* values, int count, int high_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_scale(float largest, int high_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scaled_sum([CudaReadOnly] float* values, int count, float scale) => throw new NotSupportedException();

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
    private static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scale_power(float value, int power) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_binary_exponent(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_pair_product_shift(int max_product_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scale_pair_product(float first, float second, int shift) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_quiet_nan() => throw new NotSupportedException();
    [CudaDevice]
    private static float mathblocks_statistics_mean([CudaReadOnly] float* values, int count)
    {
        return mathblocks_compensated_sum(values, count) / count;
    }

    // The population variance of the values times scale, the loop of the variances and the standard deviations.
    [CudaDevice]
    private static float mathblocks_statistics_scaled_variance(
        [CudaReadOnly] float* values,
        int count,
        float scale)
    {
        float mean = mathblocks_scaled_sum(values, count, scale) / count;
        float sum = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float difference = values[index] * scale - mean;
            sum += difference * difference;
        }
        return sum / count;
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

    // The largest magnitude and the compensated sum of each of two series, all read in one pass.
    [CudaDevice]
    private static void mathblocks_statistics_largest_and_sums(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        float* left_largest,
        float* right_largest,
        float* left_sum,
        float* right_sum)
    {
        float first_largest = 0.0f;
        float first_sum = 0.0f;
        float first_correction = 0.0f;
        float second_largest = 0.0f;
        float second_sum = 0.0f;
        float second_correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float first = left[index];
            float first_magnitude = MathF.Abs(first);
            first_largest = first_magnitude > first_largest ? first_magnitude : first_largest;
            float first_next = first_sum + first;
            first_correction += MathF.Abs(first_sum) >= first_magnitude
                ? first_sum - first_next + first
                : first - first_next + first_sum;
            first_sum = first_next;
            float second = right[index];
            float second_magnitude = MathF.Abs(second);
            second_largest = second_magnitude > second_largest ? second_magnitude : second_largest;
            float second_next = second_sum + second;
            second_correction += MathF.Abs(second_sum) >= second_magnitude
                ? second_sum - second_next + second
                : second - second_next + second_sum;
            second_sum = second_next;
        }
        *left_largest = first_largest;
        *right_largest = second_largest;
        *left_sum = first_sum + first_correction;
        *right_sum = second_sum + second_correction;
    }

    // MathBlockSquareScale.Mean: scaled down only when values reach 2^96 so ordinary data keeps its bits and huge data does not overflow.
    // largest and sum are the largest magnitude and the compensated sum of the values.
    [CudaDevice]
    private static float mathblocks_statistics_mean_for_scaling([CudaReadOnly] float* values, int count, float largest, float sum)
    {
        int exponent = (BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
        if (exponent > 127 || exponent < 96)
            return sum / count;
        float scale = BitConverter.Int32BitsToSingle((127 + 95 - exponent) << 23);
        return mathblocks_scaled_sum(values, count, scale) / count / scale;
    }

    // The shift of the largest exponent sum over the pairs with two nonzero deviations: 0 without such a pair or with a
    // deviation that is not finite.
    [CudaDevice]
    private static int mathblocks_statistics_exact_pair_shift(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        int stride,
        float left_mean,
        float right_mean)
    {
        bool has_product = false;
        int max_product_exponent = -2147483647 - 1;
        for (int index = 0; index < count; index++)
        {
            float left_deviation = left[index * stride] - left_mean;
            float right_deviation = right[index * stride] - right_mean;
            if (!float.IsFinite(left_deviation) || !float.IsFinite(right_deviation))
                return 0;
            if (left_deviation == 0.0f || right_deviation == 0.0f)
                continue;
            int product_exponent = mathblocks_binary_exponent(left_deviation) + mathblocks_binary_exponent(right_deviation);
            if (!has_product || product_exponent > max_product_exponent)
            {
                max_product_exponent = product_exponent;
                has_product = true;
            }
        }
        return has_product ? mathblocks_pair_product_shift(max_product_exponent) : 0;
    }

    // Pairwise-scaled covariance over strided vectors (stride 1 for vectors, columns for matrix columns). The plain products
    // are summed with their largest magnitude; only a largest magnitude that does not settle the shift at 0 reads the values
    // again. left_squares receives the sum of the squared left deviations.
    [CudaDevice]
    private static float mathblocks_statistics_pairwise_covariance(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        int stride,
        float left_mean,
        float right_mean,
        int* shift,
        float* left_squares)
    {
        float largest = 0.0f;
        float sum = 0.0f;
        float squares = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float left_deviation = left[index * stride] - left_mean;
            float product = left_deviation * (right[index * stride] - right_mean);
            sum += product;
            squares += left_deviation * left_deviation;
            float magnitude = MathF.Abs(product);
            largest = magnitude > largest ? magnitude : largest;
        }
        // MathBlockSquareScale.PairShiftIsZero, with its PairLowExponent and PairHighExponent.
        const int pair_low_exponent = -14;
        const int pair_high_exponent = 93;
        bool settled = largest >= BitConverter.Int32BitsToSingle((127 + pair_low_exponent + 1) << 23)
            && largest < BitConverter.Int32BitsToSingle((127 + pair_high_exponent) << 23);
        int selected_shift = settled ? 0 : mathblocks_statistics_exact_pair_shift(left, right, count, stride, left_mean, right_mean);
        *shift = selected_shift;
        *left_squares = squares;
        if (selected_shift != 0)
        {
            sum = 0.0f;
            for (int index = 0; index < count; index++)
                sum += mathblocks_scale_pair_product(left[index * stride] - left_mean, right[index * stride] - right_mean, selected_shift);
        }
        return sum / count;
    }

    [CudaDevice]
    private static float mathblocks_statistics_population_covariance(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count)
    {
        float left_largest;
        float right_largest;
        float left_sum;
        float right_sum;
        mathblocks_statistics_largest_and_sums(left, right, count, &left_largest, &right_largest, &left_sum, &right_sum);
        float left_mean = mathblocks_statistics_mean_for_scaling(left, count, left_largest, left_sum);
        float right_mean = mathblocks_statistics_mean_for_scaling(right, count, right_largest, right_sum);
        int shift;
        float left_squares;
        float covariance = mathblocks_statistics_pairwise_covariance(left, right, count, 1, left_mean, right_mean, &shift, &left_squares);
        return mathblocks_scale_power(covariance, -shift);
    }

    // The centred sums of products of the scaled values in one pass: left with right, and left with itself.
    [CudaDevice]
    private static float mathblocks_statistics_centred_products(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        float left_scale,
        float right_scale,
        float left_mean,
        float right_mean,
        float* left_squares,
        float* right_squares)
    {
        float products = 0.0f;
        float left_sum = 0.0f;
        float right_sum = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float left_difference = left[index] * left_scale - left_mean;
            float right_difference = right[index] * right_scale - right_mean;
            products += left_difference * right_difference;
            left_sum += left_difference * left_difference;
            right_sum += right_difference * right_difference;
        }
        *left_squares = left_sum;
        *right_squares = right_sum;
        return products;
    }

    // MathBlockStatistics.LinearSlope: pairwise-scaled covariance over variance of scaled x.
    [CudaDevice]
    private static float mathblocks_statistics_linear_slope(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        float x_largest;
        float y_largest;
        float x_sum;
        float y_sum;
        mathblocks_statistics_largest_and_sums(x, y, count, &x_largest, &y_largest, &x_sum, &y_sum);
        float x_scale = mathblocks_square_scale(x_largest, 47);
        int var_exp = (BitConverter.SingleToInt32Bits(x_scale) >> 23) - 127;
        float x_mean = mathblocks_statistics_mean_for_scaling(x, count, x_largest, x_sum);
        float y_mean = mathblocks_statistics_mean_for_scaling(y, count, y_largest, y_sum);
        int shift;
        float x_squares;
        float covariance = mathblocks_statistics_pairwise_covariance(x, y, count, 1, x_mean, y_mean, &shift, &x_squares);
        // A scale of 1 means the largest |x| is below 2^47 (or not finite), so x_mean is the plain mean and the squares
        // summed with the covariance are those of the variance.
        float variance = x_scale == 1.0f ? x_squares / count : mathblocks_statistics_scaled_variance(x, count, x_scale);
        return mathblocks_scale_power(covariance / variance, 2 * var_exp - shift);
    }

    // MathBlockStatistics.LinearIntercept: pairwise-scaled slope times the mean of x, taken from the mean of y.
    [CudaDevice]
    private static float mathblocks_statistics_linear_intercept(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        float x_largest;
        float y_largest;
        float x_sum;
        float y_sum;
        mathblocks_statistics_largest_and_sums(x, y, count, &x_largest, &y_largest, &x_sum, &y_sum);
        float x_scale = mathblocks_square_scale(x_largest, 47);
        float x_mean_scaled = (x_scale == 1.0f ? x_sum : mathblocks_scaled_sum(x, count, x_scale)) / count;
        int var_exp = (BitConverter.SingleToInt32Bits(x_scale) >> 23) - 127;
        float x_mean = mathblocks_statistics_mean_for_scaling(x, count, x_largest, x_sum);
        float y_mean = mathblocks_statistics_mean_for_scaling(y, count, y_largest, y_sum);
        int shift;
        float x_squares;
        float covariance = mathblocks_statistics_pairwise_covariance(x, y, count, 1, x_mean, y_mean, &shift, &x_squares);
        // A scale of 1 means the largest |x| is below 2^47 (or not finite), so x_mean is the plain mean and the squares
        // summed with the covariance are those of the variance.
        float variance = x_scale == 1.0f ? x_squares / count : mathblocks_statistics_scaled_variance(x, count, x_scale);
        return y_mean - mathblocks_scale_power((covariance / variance) * x_mean_scaled, var_exp - shift);
    }

    // covariance / (sd(left) * sd(right)).
    [CudaDevice]
    private static float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
    {
        float denominator = mathblocks_square_root(left_variance) * mathblocks_square_root(right_variance);
        return covariance / denominator;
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
        // Each side has its own scale, and the ratio does not depend on either.
        float left_largest;
        float right_largest;
        float left_sum;
        float right_sum;
        mathblocks_statistics_largest_and_sums(left, right, count, &left_largest, &right_largest, &left_sum, &right_sum);
        float left_scale = mathblocks_square_scale(left_largest, 16);
        float right_scale = mathblocks_square_scale(right_largest, 16);
        float left_mean = (left_scale == 1.0f ? left_sum : mathblocks_scaled_sum(left, count, left_scale)) / count;
        float right_mean = (right_scale == 1.0f ? right_sum : mathblocks_scaled_sum(right, count, right_scale)) / count;
        float left_squares;
        float right_squares;
        float products = mathblocks_statistics_centred_products(left, right, count, left_scale, right_scale, left_mean, right_mean, &left_squares, &right_squares);
        return mathblocks_statistics_correlation_value(products / count, left_squares / count, right_squares / count);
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
        float value_scale = mathblocks_square_scale(largest, 47);
        float weight_scale = mathblocks_square_values_scale(weights, weight_count, 47);
        float weight_sum = mathblocks_scaled_sum(weights, weight_count, weight_scale);
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float product = weights[index] != 0.0f ? values[index] * value_scale * (weights[index] * weight_scale) : 0.0f;
            float next = sum + product;
            correction += MathF.Abs(sum) >= MathF.Abs(product) ? sum - next + product : product - next + sum;
            sum = next;
        }
        float mean = (sum + correction) / weight_sum;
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
                    // Observations without columns have an empty covariance matrix, with or without rows.
                    if (columns > 0 && rows <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_matrix_shape(output, columns, columns))
                        break;
                    // Observations without columns have an empty covariance matrix, with or without rows.
                    if (columns > 0 && rows <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    for (int column = 0; column < columns; column++)
                    {
                        float largest = 0.0f;
                        for (int row = 0; row < rows; row++)
                        {
                            float magnitude = MathF.Abs(a[row * columns + column]);
                            largest = magnitude > largest ? magnitude : largest;
                        }
                        int exponent = (BitConverter.SingleToInt32Bits(largest) >> 23) - 127;
                        if (exponent > 127 || exponent >= -100)
                        {
                            scratch[column] = 0.0f;
                            for (int row = 0; row < rows; row++)
                                scratch[column] += a[row * columns + column] / rows;
                        }
                        else
                        {
                            float scale = BitConverter.Int32BitsToSingle((127 + 100) << 23);
                            float scaled = 0.0f;
                            for (int row = 0; row < rows; row++)
                                scaled += a[row * columns + column] * scale;
                            scratch[column] = scaled / rows / scale;
                        }
                    }
                    for (int left = 0; left < columns; left++)
                    {
                        for (int right = left; right < columns; right++)
                        {
                            int shift;
                            float left_squares;
                            float scaled = mathblocks_statistics_pairwise_covariance(
                                a + left, a + right, rows, columns, scratch[left], scratch[right], &shift, &left_squares);
                            float covariance = mathblocks_scale_power(scaled, -shift);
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
                    for (int index = 1; index < second->count; index++)
                    {
                        if (b[index] <= b[index - 1])
                        {
                            output->valid = 0;
                            break;
                        }
                    }
                    if (!output->valid)
                        break;
                    if (!mathblocks_sequence_set_vector_shape(output, second->count + 1))
                        break;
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
