#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

[TranspileToCUDA]
internal static unsafe class VectorModule
{
    [CudaExternal(IsPure = true)]
    private static int mathblocks_limit_generated_vector_length() => throw new NotSupportedException();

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
    private static float mathblocks_exponential(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_natural_logarithm(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_power(float value, float exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_quiet_nan() => throw new NotSupportedException();

    // IEEE 754-2019 minimum and maximum, as MathBlockPrimitives.Min and Max: a NaN operand gives NaN, and -0 is less than +0.
    [CudaDevice]
    private static float mathblocks_minimum(float first, float second)
    {
        if (float.IsNaN(first) || float.IsNaN(second))
            return mathblocks_quiet_nan();
        if (first < second)
            return first;
        if (second < first)
            return second;
        if (first == 0.0f)
            return Cuda.SignBit(first) ? first : second;
        return first;
    }

    [CudaDevice]
    private static float mathblocks_maximum(float first, float second)
    {
        if (float.IsNaN(first) || float.IsNaN(second))
            return mathblocks_quiet_nan();
        if (first > second)
            return first;
        if (second > first)
            return second;
        if (first == 0.0f)
            return Cuda.SignBit(first) ? second : first;
        return first;
    }

    [CudaDevice]
    private static bool mathblocks_nonnegative_integer(float value, int* result)
    {
        if (value < 0.0f || value > 2147483647.0f || value != MathF.Truncate(value))
            return false;
        *result = (int)value;
        return true;
    }

    [CudaDevice]
    private static float mathblocks_compensated_sum([CudaReadOnly] float* values, int count)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = values[index];
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
    }

    [CudaDevice]
    private static float mathblocks_compensated_product_sum(
        [CudaReadOnly] float* first,
        [CudaReadOnly] float* second,
        int count)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = first[index] * second[index];
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
    }

    // The device copy of MathBlockSquareScale.Of: the power of two of a sum of squares or of fourth powers for a largest
    // magnitude; 1 for ordinary data and for a NaN or infinite largest magnitude. high_exponent is 16 for sums of squares and
    // of fourth powers and 47 for the x of a regression slope (MathBlockSquareScale.SlopeHighExponent).
    [CudaDevice]
    private static float mathblocks_square_scale(float largest, int high_exponent)
    {
        // The device copies of MathBlockBits32.ExponentShift and Bias and of the exponents of MathBlockSquareScale.
        const int ExponentShift = 23, Bias = 127, LowExponent = -7;
        int exponent = (BitConverter.SingleToInt32Bits(largest) >> ExponentShift) - Bias;
        int power = exponent > Bias ? 0 : exponent >= high_exponent ? high_exponent - 1 - exponent : exponent < LowExponent ? -exponent : 0;
        return BitConverter.Int32BitsToSingle((Bias + power) << ExponentShift);
    }

    // MathBlockSquareScale.EvenOf.
    [CudaDevice]
    private static float mathblocks_even_scale(float largest, int high_exponent)
    {
        float scale = mathblocks_square_scale(largest, high_exponent);
        return ((BitConverter.SingleToInt32Bits(scale) >> 23) & 1) == 0 ? scale * 0.5f : scale;
    }

    // MathBlockSquareScale.ScaleByPowerOfTwo.
    [CudaDevice]
    private static float mathblocks_scale_power(float value, int power)
    {
        if (power == 0 || value == 0.0f || !float.IsFinite(value))
            return value;
        int step = power > 0 ? 100 : -100;
        float step_scale = BitConverter.Int32BitsToSingle((127 + step) << 23);
        int remaining = power;
        while (remaining > 100 || remaining < -100)
        {
            value *= step_scale;
            if (value == 0.0f || !float.IsFinite(value))
                return value;
            remaining -= step;
        }
        return value * BitConverter.Int32BitsToSingle((127 + remaining) << 23);
    }

    // Unbiased binary exponent of a finite single (subnormals included).
    [CudaDevice]
    private static int mathblocks_binary_exponent(float value)
    {
        uint bits = (uint)BitConverter.SingleToInt32Bits(value) & 0x7fffffffu;
        int field = (int)(bits >> 23);
        if (field == 0xff)
            return 2147483647;
        if (field != 0)
            return field - 127;
        if (bits == 0u)
            return -2147483647 - 1;
        int shift = 0;
        while ((bits & 0x00800000u) == 0u)
        {
            bits <<= 1;
            shift++;
        }
        return 1 - 127 - shift;
    }

    // MathBlockSquareScale.PairProductShift.
    [CudaDevice]
    private static int mathblocks_pair_product_shift(int max_product_exponent)
    {
        return max_product_exponent >= 93 ? 93 - max_product_exponent
            : max_product_exponent < -14 ? -max_product_exponent
            : 0;
    }

    // MathBlockSquareScale.ScalePairProduct: 2^shift goes onto the larger operand first, then any remainder onto the smaller operand.
    [CudaDevice]
    private static float mathblocks_scale_pair_product(float first, float second, int shift)
    {
        if (shift == 0 || first == 0.0f || second == 0.0f)
            return first * second;
        if (MathF.Abs(first) < MathF.Abs(second))
        {
            float swap = first;
            first = second;
            second = swap;
        }
        if (shift > 0)
        {
            int headroom = 126 - mathblocks_binary_exponent(first);
            int first_shift = shift < headroom ? shift : headroom;
            first_shift = first_shift < 0 ? 0 : first_shift;
            return mathblocks_scale_power(first, first_shift) * mathblocks_scale_power(second, shift - first_shift);
        }
        int down_first = shift > -126 ? shift : -126;
        return mathblocks_scale_power(first, down_first) * mathblocks_scale_power(second, shift - down_first);
    }

    // The scale for the largest magnitude of all values.
    [CudaDevice]
    private static float mathblocks_square_values_scale([CudaReadOnly] float* values, int count, int high_exponent)
    {
        float largest = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float magnitude = MathF.Abs(values[index]);
            largest = magnitude > largest ? magnitude : largest;
        }
        return mathblocks_square_scale(largest, high_exponent);
    }

    // mathblocks_compensated_product_sum of the scaled values with themselves.
    [CudaDevice]
    private static float mathblocks_scaled_square_sum([CudaReadOnly] float* values, int count, float scale)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float scaled = values[index] * scale;
            float value = scaled * scaled;
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
    }

    // mathblocks_compensated_sum of the scaled values.
    [CudaDevice]
    private static float mathblocks_scaled_sum([CudaReadOnly] float* values, int count, float scale)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = values[index] * scale;
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
    }

    [CudaDevice]
    private static float mathblocks_l2_norm([CudaReadOnly] float* values, int count)
    {
        float scale = mathblocks_square_values_scale(values, count, 16);
        return mathblocks_square_root(mathblocks_scaled_square_sum(values, count, scale)) / scale;
    }

    [CudaDevice]
    private static float mathblocks_root_mean_square([CudaReadOnly] float* values, int count)
    {
        float scale = mathblocks_square_values_scale(values, count, 16);
        return mathblocks_square_root(mathblocks_scaled_square_sum(values, count, scale) / count) / scale;
    }

    [CudaDevice]
    private static float mathblocks_compensated_absolute_sum([CudaReadOnly] float* values, int count)
    {
        float sum = 0.0f;
        float correction = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float value = MathF.Abs(values[index]);
            float next = sum + value;
            correction += MathF.Abs(sum) >= MathF.Abs(value)
                ? sum - next + value
                : value - next + sum;
            sum = next;
        }
        return sum + correction;
    }

    // The one comparison of a result size with the capacity of the output slot. It reads nothing a dispatch writes, so every thread
    // gets the same answer. An operation writes its output only after a true answer.
    [CudaDevice]
    private static bool mathblocks_result_fits(MathBlockSlot* output, long count)
    {
        return count >= 0 && count <= output->capacity;
    }

    // The shape helpers: every thread may call one; the thread the caller numbers 0 writes the slot (thread 0 of the one-block
    // phases, no thread of the rows and tail phases), and each caller gets whether the result fits. On false the slot is invalid, holds the size the result needs, and the operation ends without writing its output.
    [CudaDevice]
    private static bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread)
    {
        bool fits = mathblocks_result_fits(output, count);
        if (thread == 0)
        {
            output->rows = count;
            output->count = count;
            if (!fits)
                output->valid = 0;
        }
        return fits;
    }

    // Stable bottom-up merge sort of count values, alternating between values and buffer (count doubles each). Returns
    // the array that holds the sorted values. Equal values, -0.0 and +0.0 among them, keep their input order, so the
    // result is the array the source's stable sort (SortedCopy) produces; descending takes the larger value first
    // and keeps the input order of equal ones. This is the one sort helper of the device source; it sits in the
    // second translation unit so that every later unit can declare it external.
    [CudaDevice]
    private static float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
    {
        float* source = values;
        float* target = buffer;
        for (int width = 1; width < count; width += width)
        {
            for (int start = 0; start < count; start += width + width)
            {
                int middle = start + width < count ? start + width : count;
                int end = middle + width < count ? middle + width : count;
                int left = start;
                int right = middle;
                int position = start;
                while (left < middle && right < end)
                {
                    bool take_right = descending ? source[right] > source[left] : source[right] < source[left];
                    target[position++] = take_right ? source[right++] : source[left++];
                }
                while (left < middle)
                    target[position++] = source[left++];
                while (right < end)
                    target[position++] = source[right++];
            }
            float* sorted = target;
            target = source;
            source = sorted;
        }
        return source;
    }

    // Copies count values into result and sorts them there with the merge sort, using buffer (count doubles) as the
    // other array.
    [CudaDevice]
    private static void mathblocks_stable_sort_into(
        [CudaReadOnly] float* values,
        int count,
        float* result,
        float* buffer,
        bool descending)
    {
        for (int index = 0; index < count; index++)
            result[index] = values[index];
        float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
        if (sorted != result)
            for (int index = 0; index < count; index++)
                result[index] = sorted[index];
    }

    // Stably orders 0 .. count - 1 by values[index], alternating between index_source and index_target (count ints each,
    // laid out at stride elements apart), and returns whichever array holds the sorted permutation.
    [CudaDevice]
    private static int* mathblocks_stable_index_sort(
        [CudaReadOnly] float* values,
        int count,
        int* index_source,
        int* index_target,
        int stride,
        bool descending)
    {
        if (count <= 0)
            return index_source;
        const int run_width = 8;
        for (int chunk_start = 0; chunk_start < count; chunk_start += run_width)
        {
            int chunk_end = count - chunk_start < run_width ? count : chunk_start + run_width;
            index_source[chunk_start * stride] = chunk_start;
            for (int index = chunk_start + 1; index < chunk_end; index++)
            {
                float current = values[index];
                int position = index;
                while (position > chunk_start)
                {
                    int previous_index = index_source[(position - 1) * stride];
                    bool precedes = descending ? current > values[previous_index] : current < values[previous_index];
                    if (!precedes)
                        break;
                    index_source[position * stride] = previous_index;
                    position--;
                }
                index_source[position * stride] = index;
            }
        }
        if (count <= run_width)
            return index_source;
        int* source = index_source;
        int* target = index_target;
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
                    int left_index = source[left * stride];
                    int right_index = source[right * stride];
                    bool take_right = descending
                        ? values[right_index] > values[left_index]
                        : values[right_index] < values[left_index];
                    target[(position++) * stride] = take_right
                        ? source[(right++) * stride]
                        : source[(left++) * stride];
                }
                while (left < middle)
                    target[(position++) * stride] = source[(left++) * stride];
                while (right < end)
                    target[(position++) * stride] = source[(right++) * stride];
                start = end;
            }
            int* sorted = target;
            target = source;
            source = sorted;
            if (width >= count - width)
                break;
        }
        return source;
    }

    // Stably orders 0 .. count - 1 ascending by (left_values[index], right_values[index]), alternating between
    // index_source and index_target (count ints each at stride elements apart), and returns whichever array holds the
    // sorted permutation.
    [CudaDevice]
    private static int* mathblocks_stable_pair_index_sort(
        [CudaReadOnly] float* left_values,
        [CudaReadOnly] float* right_values,
        int count,
        int* index_source,
        int* index_target,
        int stride)
    {
        if (count <= 0)
            return index_source;
        const int run_width = 8;
        for (int chunk_start = 0; chunk_start < count; chunk_start += run_width)
        {
            int chunk_end = count - chunk_start < run_width ? count : chunk_start + run_width;
            index_source[chunk_start * stride] = chunk_start;
            for (int index = chunk_start + 1; index < chunk_end; index++)
            {
                float current_x = left_values[index];
                float current_y = right_values[index];
                int position = index;
                while (position > chunk_start)
                {
                    int previous_index = index_source[(position - 1) * stride];
                    float previous_x = left_values[previous_index];
                    if (current_x < previous_x || (current_x == previous_x && current_y < right_values[previous_index]))
                    {
                        index_source[position * stride] = previous_index;
                        position--;
                    }
                    else
                    {
                        break;
                    }
                }
                index_source[position * stride] = index;
            }
        }
        if (count <= run_width)
            return index_source;
        int* source = index_source;
        int* target = index_target;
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
                    int left_index = source[left * stride];
                    int right_index = source[right * stride];
                    float left_x = left_values[left_index];
                    float right_x = left_values[right_index];
                    bool take_right = right_x < left_x ||
                        (right_x == left_x && right_values[right_index] < right_values[left_index]);
                    target[(position++) * stride] = take_right
                        ? source[(right++) * stride]
                        : source[(left++) * stride];
                }
                while (left < middle)
                    target[(position++) * stride] = source[(left++) * stride];
                while (right < end)
                    target[(position++) * stride] = source[(right++) * stride];
                start = end;
            }
            int* sorted = target;
            target = source;
            source = sorted;
            if (width >= count - width)
                break;
        }
        return source;
    }

    // Stable insertion sort of count values into sorted.
    [CudaDevice]
    private static void mathblocks_sort_copy_values(
        [CudaReadOnly] float* source,
        int count,
        float* sorted)
    {
        for (int index = 0; index < count; index++)
        {
            float value = source[index];
            int position = index;
            while (position > 0 && sorted[position - 1] > value)
            {
                sorted[position] = sorted[position - 1];
                position--;
            }
            sorted[position] = value;
        }
    }

    // The indices 0 .. count - 1 in the stable ascending order of keys (equal keys keep the index order), the order of
    // SortedIndices; buffer holds count ints. The sorted order ends in order.
    [CudaDevice]
    private static void mathblocks_stable_index_order([CudaReadOnly] float* keys, int count, int* order, int* buffer)
    {
        for (int index = 0; index < count; index++)
            order[index] = index;
        int* source = order;
        int* target = buffer;
        for (int width = 1; width < count; width += width)
        {
            for (int start = 0; start < count; start += width + width)
            {
                int middle = start + width < count ? start + width : count;
                int end = middle + width < count ? middle + width : count;
                int left = start;
                int right = middle;
                int position = start;
                while (left < middle && right < end)
                {
                    bool take_right = keys[source[right]] < keys[source[left]];
                    target[position++] = take_right ? source[right++] : source[left++];
                }
                while (left < middle)
                    target[position++] = source[left++];
                while (right < end)
                    target[position++] = source[right++];
            }
            int* sorted = target;
            target = source;
            source = sorted;
        }
        if (source != order)
            for (int index = 0; index < count; index++)
                order[index] = source[index];
    }

    // vector.sort: the stable merge sort of the source's SortedCopy. The sorted values end in the output's data (or in
    // the scratch when the output has no data pointer); the scratch holds 2 * count doubles, the other array of the merge.
    [CudaDevice]
    private static void mathblocks_copy_and_sort(
        [CudaReadOnly] MathBlockSlot* input,
        MathBlockSlot* output)
    {
        float* scratch = (float*)output->scratch_pointer;
        float* source = Cuda.ReadOnly((float*)input->data_pointer);
        if (output->data_pointer != 0)
            mathblocks_stable_sort_into(source, input->count, (float*)output->data_pointer, scratch, false);
        else
            mathblocks_stable_sort_into(source, input->count, scratch, scratch + input->count, false);
    }

    // Sorts count values into sorted and interpolates the quantile at probability.
    [CudaDevice]
    private static float mathblocks_quantile_values(
        [CudaReadOnly] float* values,
        int count,
        float* sorted,
        float probability)
    {
        mathblocks_sort_copy_values(values, count, sorted);
        if (count == 1)
            return sorted[0];
        float position = probability * (count - 1);
        int lower = (int)MathF.Floor(position);
        int upper = (int)MathF.Ceiling(position);
        float weight = position - lower;
        return sorted[lower] * (1.0f - weight) + sorted[upper] * weight;
    }

    // vector.median and vector.quantile: the quantile of the stable merge sort of the input, held in the scratch
    // (2 * count doubles).
    [CudaDevice]
    private static float mathblocks_quantile(
        [CudaReadOnly] MathBlockSlot* input,
        MathBlockSlot* output,
        float probability)
    {
        float* sorted = (float*)output->scratch_pointer;
        float* source = Cuda.ReadOnly((float*)input->data_pointer);
        int count = input->count;
        mathblocks_stable_sort_into(source, count, sorted, sorted + count, false);
        if (count == 1)
            return sorted[0];
        float position = probability * (count - 1);
        int lower = (int)MathF.Floor(position);
        int upper = (int)MathF.Ceiling(position);
        float weight = position - lower;
        return sorted[lower] * (1.0f - weight) + sorted[upper] * weight;
    }

    [CudaDevice]
    private static bool mathblocks_vector_geometric_mean_value(
        [CudaReadOnly] float* values,
        int count,
        float* logarithms,
        float* value)
    {
        if (count <= 0)
            return false;
        bool finite = true;
        for (int index = 0; index < count; index++)
        {
            logarithms[index] = mathblocks_natural_logarithm(values[index]);
            if (!float.IsFinite(logarithms[index]))
                finite = false;
        }
        if (!finite)
            return false;
        *value = mathblocks_exponential(mathblocks_compensated_sum(logarithms, count) / count);
        return float.IsFinite(*value);
    }

    // The first position of the largest (maximum) or smallest value.
    [CudaDevice]
    private static bool mathblocks_vector_arg_extreme_value(
        [CudaReadOnly] float* values,
        int count,
        bool maximum,
        float* value)
    {
        // CoreCLR answers 0, valid, for an empty vector.
        if (count <= 0)
        {
            *value = 0.0f;
            return true;
        }
        int selected = 0;
        for (int index = 1; index < count; index++)
            if (maximum ? values[index] > values[selected] : values[index] < values[selected]) selected = index;
        *value = (float)selected;
        return true;
    }

    // The average rank of values[position]: smaller values, plus the mean position among equal values.
    [CudaDevice]
    private static float mathblocks_vector_rank_at(
        [CudaReadOnly] float* values,
        int count,
        int position)
    {
        int less = 0;
        int equal = 0;
        for (int other = 0; other < count; other++)
        {
            if (values[other] < values[position]) less++;
            else if (values[other] == values[position]) equal++;
        }
        return less + (equal + 1.0f) / 2.0f;
    }

    [CudaDevice]
    private static void mathblocks_vector_standardize_moments(
        [CudaReadOnly] float* values,
        int count,
        float* mean,
        float* deviation,
        float* scale)
    {
        // The moments of the values times *scale; a standardized value has no unit of the values, so nothing is scaled back.
        float power = mathblocks_square_values_scale(values, count, 16);
        float average = mathblocks_scaled_sum(values, count, power) / count;
        float variance = 0.0f;
        for (int index = 0; index < count; index++)
        {
            float difference = values[index] * power - average;
            variance += difference * difference;
        }
        variance /= count;
        *mean = average;
        *scale = power;
        // The scaled values of finite inputs cannot overflow the variance, and an infinite or NaN input makes it NaN.
        *deviation = mathblocks_square_root(variance);
    }

    // Only the one-block phases synchronise: the rows phase (2) runs many blocks, where a block barrier orders nothing
    // between blocks and, after a return taken on a concurrently cleared validity, could be reached by part of a block.
    // The phase is the same for every thread of a launch.
    [CudaDevice]
    private static void mathblocks_vector_sync(int phase)
    {
        if (phase != 2)
            Cuda.SyncThreads();
    }

    // The vector operations in four phases of one body.
    //   0  everything in one block (the dispatch of a consumer's kernel and the graph node of an operation that is not
    //      split): header, shape, row loops with the block's threads, finish.
    //   1  the head of a split operation, one block: the header (outputs, validity of the inputs), the shape and every
    //      single-thread step (checks, sums, copies of single values). No row loop runs.
    //   2  the rows of a split operation, many blocks striping the rows over the grid (block * block size + thread,
    //      stride grid * block size). Row loops only: no header, no shape, no barrier, and validity is only ever
    //      cleared (atomic exchange to 0), never set.
    //   3  the tail of a split operation, one block: the finish that needs every row done (the count of true rows).
    // Ordering: the graph runs phase 1, then 2, then 3 (a dependency edge each), so the header of the output is written
    // exactly once, before any block of phase 2 reads or clears validity, and the finish reads the counter after the
    // last atomic of phase 2. Each row of a split operation is a function of the inputs and of header values written by
    // phase 1 only, so the result is the one the single block gives; the operations that combine rows in an order
    // (sums, products, scans, sorts, norms, ranks of the whole vector, dot products) never run in phase 1, 2 or 3.
    [CudaDevice]
    private static void mathblocks_vector_phase(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output,
        int phase,
        int row_start,
        int row_stride)
    {
        // thread: 0 only for the single thread that runs the head and header steps (phases 0 and 1).
        // row: where this thread's row loops start, passed in by the kernel (grid indexing lives in the dispatch
        // kernels only): the block-local thread in phase 0, the global thread in phase 2, past every count (the
        // largest int) in the phases without row loops (1 and 3).
        // threads: the stride of the row loops, passed in the same way (block size, or grid size in phase 2).
        int thread = phase == 0 || phase == 1 ? (int)Cuda.ThreadIdx.X : -1;
        int row = row_start;
        int threads = row_stride;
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
        mathblocks_vector_sync(phase);
        if (!output->valid)
            return;

        // The input lengths, read once: a row loop that re-read them from the slot on every row could not keep them in
        // a register, as its stores to the result may alias the slot for the compiler. The input slots are never written.
        int first_count = first == null ? 0 : first->count;
        int second_count = second == null ? 0 : second->count;
        float first_scalar = first == null ? 0.0f : first->scalar_value;
        float second_scalar = second == null ? 0.0f : second->scalar_value;
        float* a = Cuda.ReadOnly(first == null ? null : (float*)first->data_pointer);
        float* b = Cuda.ReadOnly(second == null ? null : (float*)second->data_pointer);
        float* c = Cuda.ReadOnly(third == null ? null : (float*)third->data_pointer);
        CudaInt32* boolean_a = Cuda.ReadOnly(first == null ? null : (CudaInt32*)first->data_pointer);
        CudaInt32* boolean_b = Cuda.ReadOnly(second == null ? null : (CudaInt32*)second->data_pointer);
        float* result = (float*)(output->data_pointer != 0
            ? output->data_pointer
            : output->scratch_pointer);
        CudaInt32* boolean_result = (CudaInt32*)output->data_pointer;

        switch (opcode)
        {
            case 0:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    // One rule for every row-parallel vector operation: a row the operation reads or writes that is not
                    // finite makes the result invalid, as on CoreCLR, where a valid vector holds finite rows only.
                    float value = MathF.Abs(a[index]);
                    result[index] = value;
                    if (!float.IsFinite(value)) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 1:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[index] + second_scalar;
                    if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 2:
            case 9:
            case 26:
            case 47:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    if (first->count != second->count) output->valid = 0;
                }
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    float value = opcode == 2 ? a[index] + b[index]
                        : opcode == 9 ? a[index] / b[index]
                        : opcode == 26 ? a[index] * b[index]
                        : a[index] - b[index];
                    result[index] = value;
                    // D5 value-only checks: add, subtract, multiply, add-scalar and scale give a non-finite result for any non-finite operand,
                    // and divide gives a non-finite result whenever the numerator is non-finite; only a non-finite divisor (x / +-inf = +-0) needs an operand check.
                    if ((opcode == 9 && !float.IsFinite(b[index])) || !float.IsFinite(value))
                        Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 3:
                if (!mathblocks_set_vector_shape(output, first->count + 1, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[index];
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                if (thread == 0 && output->valid)
                {
                    result[first->count] = second->scalar_value;
                    if (!float.IsFinite(second->scalar_value)) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 4:
            case 5:
                if (thread == 0 &&
                    !mathblocks_vector_arg_extreme_value(a, first->count, opcode == 4, &output->scalar_value))
                    output->valid = 0;
                break;
            case 6:
                if (!mathblocks_set_vector_shape(output, first->count + second->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[index];
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                for (int index = output->valid ? row : 2147483647; index < second_count; index += threads)
                {
                    result[first_count + index] = b[index];
                    if (!float.IsFinite(b[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 7:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    float product = 1.0f;
                    for (int index = 0; output->valid && index < first->count; index++)
                    {
                        product *= a[index];
                        result[index] = product;
                        if (!float.IsFinite(product)) output->valid = 0;
                    }
                }
                break;
            case 8:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    float sum = 0.0f;
                    for (int index = 0; output->valid && index < first->count; index++)
                    {
                        sum += a[index];
                        result[index] = sum;
                        if (!float.IsFinite(sum)) output->valid = 0;
                    }
                }
                break;
            case 10:
                if (thread == 0)
                {
                    if (first->count != second->count) output->valid = 0;
                    else
                    {
                        output->scalar_value = mathblocks_compensated_product_sum(a, b, first->count);
                        if (!float.IsFinite(output->scalar_value)) output->valid = 0;
                    }
                }
                break;
            case 11:
            case 15:
            case 20:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    if (first->count != second->count) output->valid = 0;
                }
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    // A vector never holds a value that is not finite: a row of NaN or an infinity makes the whole result invalid, as on CoreCLR.
                    if (!float.IsFinite(a[index]) || !float.IsFinite(b[index])) Cuda.AtomicExchange(ref output->valid, 0);
                    boolean_result[index] = opcode == 11 ? a[index] == b[index]
                        : opcode == 15 ? a[index] > b[index]
                        : a[index] < b[index];
                }
                break;
            case 12:
            case 27:
            case 44:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    float value = opcode == 12 ? mathblocks_exponential(a[index])
                        : opcode == 27 ? mathblocks_natural_logarithm(a[index])
                        : mathblocks_square_root(a[index]);
                    result[index] = value;
                    if ((opcode == 12 && !float.IsFinite(a[index])) || !float.IsFinite(value)) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 13:
                if (!mathblocks_set_vector_shape(output, second->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < second_count; index += threads)
                {
                    int source_index = 0;
                    if (!mathblocks_nonnegative_integer(b[index], &source_index) || source_index >= first_count)
                        Cuda.AtomicExchange(ref output->valid, 0);
                    else
                        result[index] = a[source_index];
                }
                // Every row of the value vector, gathered or not (see the slice).
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                break;
            case 14:
                if (thread == 0 &&
                    (output->scratch_pointer == 0 ||
                     !mathblocks_vector_geometric_mean_value(a, first->count, (float*)output->scratch_pointer, &output->scalar_value)))
                    output->valid = 0;
                break;
            case 16:
                if (thread == 0)
                {
                    int index = 0;
                    if (!mathblocks_nonnegative_integer(second->scalar_value, &index) || index >= first->count)
                        output->valid = 0;
                    else
                        output->scalar_value = a[index];
                }
                break;
            case 17:
            case 18:
                if (thread == 0)
                {
                    float norm = opcode == 17
                        ? mathblocks_compensated_absolute_sum(a, first->count)
                        : mathblocks_l2_norm(a, first->count);
                    output->scalar_value = norm;
                    if (!float.IsFinite(norm)) output->valid = 0;
                }
                break;
            case 19:
                if (thread == 0) output->scalar_value = (float)first->count;
                break;
            case 21:
            {
                int count = 0;
                if (!mathblocks_nonnegative_integer(third->scalar_value, &count) || count <= 0 || count > mathblocks_limit_generated_vector_length())
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_set_vector_shape(output, count, thread))
                    break;
                mathblocks_vector_sync(phase);
                if (output->valid)
                {
                    float start = first->scalar_value;
                    float end = second->scalar_value;
                    float step = output->count == 1 ? 0.0f : (end - start) / (output->count - 1);
                    for (int index = row; index < output->count; index += threads)
                    {
                        // As MathBlockVectorMath.Linspace: one element is start; otherwise the last is end.
                        result[index] = output->count == 1 ? start : index == output->count - 1 ? end : start + step * index;
                        if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                    }
                }
                break;
            }
            case 22:
            case 25:
                if (thread == 0)
                {
                    if (first->count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    float selected = a[0];
                    for (int index = 1; index < first->count; index++)
                        selected = opcode == 22
                            ? mathblocks_maximum(selected, a[index])
                            : mathblocks_minimum(selected, a[index]);
                    output->scalar_value = selected;
                }
                break;
            case 23:
            case 48:
                if (thread == 0)
                {
                    float sum = mathblocks_compensated_sum(a, first->count);
                    output->scalar_value = opcode == 23 ? sum / first->count : sum;
                    if (!float.IsFinite(output->scalar_value)) output->valid = 0;
                }
                break;
            case 24:
            case 35:
                if (thread == 0)
                {
                    float probability = opcode == 24 ? 0.5f : second->scalar_value;
                    if (first->count <= 0 || output->scratch_pointer == 0 ||
                        probability < 0.0f || probability > 1.0f)
                        output->valid = 0;
                    else
                    {
                        output->scalar_value = mathblocks_quantile(first, output, probability);
                        if (!float.IsFinite(output->scalar_value)) output->valid = 0;
                    }
                }
                break;
            case 28:
            case 29:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    output->scalar_value = opcode == 28
                        ? mathblocks_compensated_absolute_sum(a, first->count)
                        : mathblocks_l2_norm(a, first->count);
                    // CoreCLR scales by 1 / norm and checks the finite result rows: an empty input gives a valid empty
                    // vector, a zero norm gives an infinity or NaN row (invalid in the row loop), and an infinite
                    // norm scales every row to zero (valid). No validity is decided from the norm here.
                }
                mathblocks_vector_sync(phase);
                float norm_value = output->scalar_value;
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[index] * (1.0f / norm_value);
                    if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 30:
                if (!mathblocks_set_vector_shape(output, 2, thread))
                    break;
                if (thread == 0)
                {
                    result[0] = first->scalar_value;
                    result[1] = second->scalar_value;
                }
                break;
            case 31:
            case 41:
            case 45:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    float value = opcode == 31 ? mathblocks_maximum(a[index], 0.0f)
                        : opcode == 41 ? (float)(Cuda.Int(a[index] > 0.0f) - Cuda.Int(a[index] < 0.0f))
                        : a[index] * a[index];
                    result[index] = value;
                    if ((opcode != 45 && !float.IsFinite(a[index])) || !float.IsFinite(value)) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 32:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = mathblocks_power(a[index], second_scalar);
                    if (!float.IsFinite(a[index]) || !float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 33:
                if (!mathblocks_set_vector_shape(output, first->count + 1, thread))
                    break;
                mathblocks_vector_sync(phase);
                if (thread == 0 && output->valid)
                {
                    result[0] = second->scalar_value;
                    if (!float.IsFinite(second->scalar_value)) Cuda.AtomicExchange(ref output->valid, 0);
                }
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index + 1] = a[index];
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 34:
                if (thread == 0)
                {
                    float product = 1.0f;
                    for (int index = 0; index < first->count; index++) product *= a[index];
                    output->scalar_value = product;
                    if (!float.IsFinite(product)) output->valid = 0;
                }
                break;
            case 36:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    // Every row of the input is read by the rank of each row; each thread checks its own row, and the rows
                    // together cover the vector.
                    result[index] = mathblocks_vector_rank_at(a, first_count, index);
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 37:
            {
                int count = 0;
                if (!mathblocks_nonnegative_integer(second->scalar_value, &count) || count > mathblocks_limit_generated_vector_length())
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_set_vector_shape(output, count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < output->count; index += threads)
                    result[index] = first_scalar;
                break;
            }
            case 38:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[first_count - index - 1];
                    if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 39:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    result[index] = a[index] * second_scalar;
                    if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            case 40:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    if (first->count != second->count || first->count != third->count) output->valid = 0;
                }
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                {
                    // Both branches are checked: an operand vector with a non-finite row is invalid on CoreCLR whichever branch the row takes.
                    if (!float.IsFinite(b[index]) || !float.IsFinite(c[index])) Cuda.AtomicExchange(ref output->valid, 0);
                    result[index] = boolean_a[index] ? b[index] : c[index];
                }
                break;
            case 42:
            {
                int slice_start = 0;
                int length = 0;
                if (!mathblocks_nonnegative_integer(second->scalar_value, &slice_start) ||
                    !mathblocks_nonnegative_integer(third->scalar_value, &length) ||
                    slice_start > first->count || length > first->count - slice_start)
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_set_vector_shape(output, length, thread))
                    break;
                mathblocks_vector_sync(phase);
                if (output->valid)
                {
                    int start = (int)second->scalar_value;
                    for (int index = row; index < output->count; index += threads)
                        result[index] = a[start + index];
                }
                // A vector with any row that is not finite is invalid as a whole on CoreCLR, whether or not the slice
                // reads that row: every row of the operand is checked, in a loop of its own over all its rows.
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                    if (!float.IsFinite(a[index])) Cuda.AtomicExchange(ref output->valid, 0);
                break;
            }
            case 43:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    // An empty vector needs no scratch; every other one merges through it.
                    if (first->count > 0 && output->scratch_pointer == 0)
                        output->valid = 0;
                    else
                        mathblocks_copy_and_sort(first, output);
                }
                break;
            case 46:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    // CoreCLR: an empty vector standardizes to an empty valid vector.
                    if (first->count <= 0)
                        break;
                    float mean = 0.0f;
                    float deviation = 0.0f;
                    float scale = 1.0f;
                    mathblocks_vector_standardize_moments(a, first->count, &mean, &deviation, &scale);
                    for (int index = 0; index < first->count; index++)
                    {
                        result[index] = (a[index] * scale - mean) / deviation;
                        if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 49:
                if (thread == 0)
                {
                    int count = 0;
                    for (int index = 0; index < first->count; index++)
                    {
                        // The count is the size of the whole result.
                        bool stored = mathblocks_result_fits(output, count);
                        int seen_count = stored ? count : index;
                        bool found = false;
                        for (int prior = 0; prior < seen_count; prior++)
                        {
                            float earlier = stored ? result[prior] : a[prior];
                            if (earlier == a[index]) { found = true; break; }
                        }
                        if (found)
                            continue;
                        if (mathblocks_result_fits(output, (long)count + 1))
                            result[count] = a[index];
                        count++;
                    }
                    if (!mathblocks_set_vector_shape(output, count, thread))
                        break;
                }
                break;
            case 50:
            case 52:
            case 55:
            {
                if (thread == 0)
                {
                    output->boolean_value = opcode == 50 ? 1 : 0;
                    output->scalar_value = 0.0f;
                }
                mathblocks_vector_sync(phase);
                int local_count = 0;
                bool local_all = true;
                bool local_any = false;
                for (int index = row; index < first_count; index += threads)
                {
                    bool value = boolean_a[index] != 0;
                    if (value) local_count++;
                    local_all = local_all && value;
                    local_any = local_any || value;
                }
                // One atomic per warp instead of one per thread. A full warp (all 32 lanes are threads of the block)
                // combines in registers with a shuffle over the full mask, the same on every lane that reaches here
                // (no thread of the block has returned): the true-count is an integer sum, all is an AND and any an
                // OR, so the value is the one the per-thread atomics give, whatever the mix of rows in the warp.
                // Only lane 0 then posts. The threads of a partial warp (a block size that is not a multiple of 32)
                // keep posting one atomic each.
                int lane = (int)Cuda.ThreadIdx.X % 32;
                if ((int)Cuda.ThreadIdx.X - lane + 32 <= (int)Cuda.BlockDim.X)
                {
                    int combined = opcode == 55 ? local_count : opcode == 50 ? (local_all ? 1 : 0) : (local_any ? 1 : 0);
                    for (int offset = 16; offset > 0; offset /= 2)
                    {
                        int other = Cuda.ShuffleDownSync(0xFFFFFFFFu, combined, (uint)offset, 32);
                        combined = opcode == 55 ? combined + other : opcode == 50 ? (combined & other) : (combined | other);
                    }
                    local_count = lane == 0 ? combined : 0;
                    local_all = lane != 0 || combined != 0;
                    local_any = lane == 0 && combined != 0;
                }
                if (opcode == 55 && local_count != 0)
                    Cuda.AtomicAdd(ref output->boolean_value, local_count);
                else if (opcode == 50 && !local_all)
                    Cuda.AtomicExchange(ref output->boolean_value, 0);
                else if (opcode == 52 && local_any)
                    Cuda.AtomicExchange(ref output->boolean_value, 1);
                mathblocks_vector_sync(phase);
                if ((phase == 0 || phase == 3) && Cuda.ThreadIdx.X == 0 && opcode == 55)
                {
                    output->scalar_value = (float)output->boolean_value;
                    output->boolean_value = 0;
                }
                break;
            }
            case 51:
            case 54:
            case 57:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                if (thread == 0)
                {
                    if (first->count != second->count) output->valid = 0;
                }
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                    boolean_result[index] = opcode == 51 ? boolean_a[index] && boolean_b[index]
                        : opcode == 54 ? boolean_a[index] || boolean_b[index]
                        : boolean_a[index] != boolean_b[index];
                break;
            case 53:
                if (!mathblocks_set_vector_shape(output, first->count, thread))
                    break;
                mathblocks_vector_sync(phase);
                for (int index = output->valid ? row : 2147483647; index < first_count; index += threads)
                    boolean_result[index] = !boolean_a[index];
                break;
            case 56:
                if (thread == 0)
                {
                    int count = 0;
                    // The count is the size of the whole result.
                    for (int index = 0; index < first->count; index++)
                    {
                        if (!boolean_a[index])
                            continue;
                        if (mathblocks_result_fits(output, (long)count + 1))
                            result[count] = (float)index;
                        count++;
                    }
                    if (!mathblocks_set_vector_shape(output, count, thread))
                        break;
                }
                break;
            default:
                if (thread == 0) output->valid = 0;
                break;
        }
    }

    // The public dispatch of the vector family: one block, every phase in one body.
    [CudaDevice(Name = "mathblocks_vector_dispatch")]
    private static void mathblocks_vector(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        mathblocks_vector_phase(opcode, inputs, input_count, output, 0, (int)Cuda.ThreadIdx.X, (int)Cuda.BlockDim.X);
    }
}
