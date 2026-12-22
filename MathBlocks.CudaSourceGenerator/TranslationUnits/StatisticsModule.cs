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
    private static float mathblocks_compensated_product_sum([CudaReadOnly] float* first, [CudaReadOnly] float* second, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_root_mean_square([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_square_power(float largest) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_power_of_two(int power) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_square_values_power([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_scale_binary(float value, int exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_values_scale([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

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
        float scale = mathblocks_square_values_scale(values, count);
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
        float scale = mathblocks_square_values_scale(values, count);
        float variance = mathblocks_statistics_scaled_variance(values, count, scale);
        if (sample)
            variance = variance * count / (count - 1.0f);
        return mathblocks_square_root(variance) / scale;
    }

    // The population covariance of the left values times left_scale and the right values times right_scale.
    [CudaDevice]
    private static float mathblocks_statistics_scaled_covariance(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        float left_scale,
        float right_scale)
    {
        float left_mean = mathblocks_scaled_sum(left, count, left_scale) / count;
        float right_mean = mathblocks_scaled_sum(right, count, right_scale) / count;
        float sum = 0.0f;
        for (int index = 0; index < count; index++)
            sum += (left[index] * left_scale - left_mean) * (right[index] * right_scale - right_mean);
        return sum / count;
    }

    // The population or sample covariance: each side has its own scale, and both are taken out in one rounding.
    [CudaDevice]
    private static float mathblocks_statistics_covariance(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count,
        bool sample)
    {
        int left_power = mathblocks_square_values_power(left, count);
        int right_power = mathblocks_square_values_power(right, count);
        float covariance = mathblocks_statistics_scaled_covariance(
            left, right, count, mathblocks_square_power_of_two(left_power), mathblocks_square_power_of_two(right_power));
        if (sample)
            covariance = covariance * count / (count - 1.0f);
        return mathblocks_scale_binary(covariance, -(left_power + right_power));
    }

    // covariance / variance, or NaN (invalid) when the variance overflowed: dividing by an infinity would give a finite zero.
    [CudaDevice]
    private static float mathblocks_statistics_quotient_by_variance(float covariance, float variance)
    {
        if (!float.IsFinite(variance))
            return mathblocks_quiet_nan();
        return covariance / variance;
    }

    // The slope of x times x_scale and y times y_scale.
    [CudaDevice]
    private static float mathblocks_statistics_scaled_slope(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        float x_scale,
        float y_scale)
    {
        return mathblocks_statistics_quotient_by_variance(
            mathblocks_statistics_scaled_covariance(x, y, count, x_scale, y_scale),
            mathblocks_statistics_scaled_variance(x, count, x_scale));
    }

    // MathBlockStatistics.LinearSlope: the slope of the scaled values, moved by the difference of the two exponents.
    [CudaDevice]
    private static float mathblocks_statistics_linear_slope(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        int x_power = mathblocks_square_values_power(x, count);
        int y_power = mathblocks_square_values_power(y, count);
        float slope = mathblocks_statistics_scaled_slope(
            x, y, count, mathblocks_square_power_of_two(x_power), mathblocks_square_power_of_two(y_power));
        return mathblocks_scale_binary(slope, x_power - y_power);
    }

    // MathBlockStatistics.LinearIntercept: the intercept of the scaled values, divided by the scale of y.
    [CudaDevice]
    private static float mathblocks_statistics_linear_intercept(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count)
    {
        float x_scale = mathblocks_square_values_scale(x, count);
        float y_scale = mathblocks_square_values_scale(y, count);
        float slope = mathblocks_statistics_scaled_slope(x, y, count, x_scale, y_scale);
        float x_mean = mathblocks_scaled_sum(x, count, x_scale) / count;
        float y_mean = mathblocks_scaled_sum(y, count, y_scale) / count;
        return (y_mean - slope * x_mean) / y_scale;
    }

    // covariance / (sd(left) * sd(right)), or NaN (invalid) when a variance or the product of the two standard deviations overflowed.
    [CudaDevice]
    private static float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
    {
        if (!float.IsFinite(left_variance) || !float.IsFinite(right_variance))
            return mathblocks_quiet_nan();
        float denominator = mathblocks_square_root(left_variance) * mathblocks_square_root(right_variance);
        if (!float.IsFinite(denominator))
            return mathblocks_quiet_nan();
        return covariance / denominator;
    }

    // The distance correlation from the three moments, or NaN (invalid) when a moment or the product of the two variances overflowed.
    [CudaDevice]
    private static float mathblocks_statistics_distance_correlation_value(
        float covariance_square,
        float left_variance_square,
        float right_variance_square)
    {
        float denominator = mathblocks_square_root(left_variance_square * right_variance_square);
        if (!float.IsFinite(covariance_square) || !float.IsFinite(left_variance_square) ||
            !float.IsFinite(right_variance_square) || !float.IsFinite(denominator))
            return mathblocks_quiet_nan();
        return mathblocks_square_root(covariance_square / denominator);
    }

    [CudaDevice]
    private static float mathblocks_statistics_pearson(
        [CudaReadOnly] float* left,
        [CudaReadOnly] float* right,
        int count)
    {
        // Each side has its own scale, and the ratio does not depend on either.
        float left_scale = mathblocks_square_values_scale(left, count);
        float right_scale = mathblocks_square_values_scale(right, count);
        return mathblocks_statistics_correlation_value(
            mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale),
            mathblocks_statistics_scaled_variance(left, count, left_scale),
            mathblocks_statistics_scaled_variance(right, count, right_scale));
    }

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

    // The average rank of values[index]: the values below it plus half of the equal ones (itself included) plus a half.
    // Both counts are exact integers; a NaN value counts nothing, so its rank is 0.5.
    [CudaDevice]
    private static float mathblocks_statistics_rank_at(
        [CudaReadOnly] float* values,
        int count,
        int index)
    {
        int lower = 0;
        int equal = 0;
        for (int candidate = 0; candidate < count; candidate++)
        {
            if (values[candidate] < values[index])
                lower++;
            else if (values[candidate] == values[index])
                equal++;
        }
        return lower + (equal + 1.0f) / 2.0f;
    }

    [CudaDevice]
    private static void mathblocks_statistics_rank(
        [CudaReadOnly] float* values,
        int count,
        float* result)
    {
        for (int index = 0; index < count; index++)
            result[index] = mathblocks_statistics_rank_at(values, count, index);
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
        if (count <= 24)
        {
            long concordant_small = 0;
            long discordant_small = 0;
            long left_ties_small = 0;
            long right_ties_small = 0;
            for (int first = 0; first < count - 1; first++)
            {
                float x_first = left_values[first];
                float y_first = right_values[first];
                for (int second = first + 1; second < count; second++)
                {
                    float x_second = left_values[second];
                    float y_second = right_values[second];
                    if (x_first == x_second)
                    {
                        if (y_first != y_second)
                            left_ties_small++;
                    }
                    else if (y_first == y_second)
                    {
                        right_ties_small++;
                    }
                    else if ((x_first < x_second) == (y_first < y_second))
                    {
                        concordant_small++;
                    }
                    else
                    {
                        discordant_small++;
                    }
                }
            }
            *value = (float)(concordant_small - discordant_small) /
                mathblocks_square_root(
                    (float)(concordant_small + discordant_small + left_ties_small) *
                    (float)(concordant_small + discordant_small + right_ties_small));
            return float.IsFinite(*value);
        }
        int* first_half = (int*)scratch;
        int* second_half = first_half + (count * stride);
        int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
        float* y_values = ordered == first_half ? (float*)second_half : (float*)first_half;
        float* y_buffer = (float*)ordered;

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
        float scale = mathblocks_square_values_scale(values, count);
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

    // mathblocks_compensated_product_sum of the values times scale and the weights.
    [CudaDevice]
    private static float mathblocks_statistics_scaled_product_sum(
        [CudaReadOnly] float* values,
        [CudaReadOnly] float* weights,
        int count,
        float scale)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = values[index] * scale * weights[index];
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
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
        float weight_sum = mathblocks_compensated_sum(weights, weight_count);
        if (!variance)
        {
            *value = mathblocks_compensated_product_sum(values, weights, count) / weight_sum;
        }
        else
        {
            float scale = mathblocks_square_values_scale(values, count);
            float mean = mathblocks_statistics_scaled_product_sum(values, weights, count, scale) / weight_sum;
            float numerator = 0.0f;
            for (int index = 0; index < count; index++)
            {
                float difference = values[index] * scale - mean;
                numerator += weights[index] * difference * difference;
            }
            *value = numerator / weight_sum / scale / scale;
        }
        return float.IsFinite(*value);
    }

    // Writes the pair averages (values[left] + values[right]) / 2 for left <= right in row order and returns
    // their count.
    [CudaDevice]
    private static int mathblocks_statistics_pair_averages(
        [CudaReadOnly] float* values,
        int count,
        float* averages)
    {
        int average_count = 0;
        for (int left = 0; left < count; left++)
            for (int right = left; right < count; right++)
                averages[average_count++] = (values[left] + values[right]) / 2.0f;
        return average_count;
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

    // The scale power of one column of a row-major matrix.
    [CudaDevice]
    private static int mathblocks_statistics_column_power(
        [CudaReadOnly] float* values,
        int rows,
        int columns,
        int column)
    {
        float largest = 0.0f;
        for (int row = 0; row < rows; row++)
        {
            float magnitude = MathF.Abs(values[row * columns + column]);
            largest = magnitude > largest ? magnitude : largest;
        }
        return mathblocks_square_power(largest);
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

        // Spearman: the threads of the block count the ranks by index; each rank is an exact integer count, so the
        // values are those of one thread counting them all. The condition is the one of the case below.
        if (opcode == 23 && first->count > 0 && first->count == second->count && scratch != null)
        {
            for (int index = thread; index < first->count; index += Cuda.BlockDim.X)
            {
                scratch[index] = mathblocks_statistics_rank_at(a, first->count, index);
                scratch[first->count + index] = mathblocks_statistics_rank_at(b, first->count, index);
            }
            Cuda.SyncThreads();
        }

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
            float left_scale = mathblocks_square_values_scale(a, distance_count);
            float right_scale = mathblocks_square_values_scale(b, distance_count);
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
                    {
                        float scale = mathblocks_square_power_of_two(mathblocks_statistics_column_power(a, rows, columns, column));
                        scratch[column] = 0.0f;
                        for (int row = 0; row < rows; row++)
                            scratch[column] += a[row * columns + column] * scale / rows;
                    }
                    for (int left = 0; left < columns; left++)
                    {
                        int left_power = mathblocks_statistics_column_power(a, rows, columns, left);
                        float left_scale = mathblocks_square_power_of_two(left_power);
                        for (int right = left; right < columns; right++)
                        {
                            int right_power = mathblocks_statistics_column_power(a, rows, columns, right);
                            float right_scale = mathblocks_square_power_of_two(right_power);
                            float sum = 0.0f;
                            for (int row = 0; row < rows; row++)
                            {
                                sum += (a[row * columns + left] * left_scale - scratch[left]) *
                                       (a[row * columns + right] * right_scale - scratch[right]);
                            }
                            float covariance = mathblocks_scale_binary(sum / rows, -(left_power + right_power));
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
                        output->scalar_value = mathblocks_statistics_covariance(a, b, first->count, opcode == 20);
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
                    int count = mathblocks_statistics_pair_averages(a, first->count, scratch);
                    output->scalar_value = mathblocks_statistics_median(scratch, count);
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
                    // The ranks were counted by the whole block before this switch.
                    float* left_ranks = scratch;
                    float* right_ranks = scratch + first->count;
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
