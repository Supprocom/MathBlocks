#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

[TranspileToCUDA]
internal static unsafe class SequencePathModule
{
    [CudaExternal]
    private static bool mathblocks_result_fits(MathBlockSlot* output, long count) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static int mathblocks_limit_state_count() => throw new NotSupportedException();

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

    [CudaExternal]
    private static bool mathblocks_nonnegative_integer(float value, int* result) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_positive_infinity() => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_power(float value, float exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_root(float value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_square_scale(float largest, int high_exponent) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_maximum(float first, float second) => throw new NotSupportedException();

    public struct MathBlockSequencePathRun
    {
        public int start;
        public int length;
        public float value;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_positive_integer(float value, int* result)
    {
        return mathblocks_nonnegative_integer(value, result) && *result > 0;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
    {
        bool fits = mathblocks_result_fits(output, count);
        if (Cuda.ThreadIdx.X == 0)
        {
            output->rows = count;
            output->count = count;
            if (!fits)
                output->valid = 0;
        }
        return fits;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_set_matrix_shape(
        MathBlockSlot* output,
        int rows,
        int columns)
    {
        long count = (long)rows * columns;
        bool fits = rows >= 0 && columns >= 0 && mathblocks_result_fits(output, count);
        if (Cuda.ThreadIdx.X == 0)
        {
            output->rows = rows;
            output->columns = columns;
            output->count = count > 2147483647L ? 2147483647 : (int)count;
            if (!fits)
                output->valid = 0;
        }
        return fits;
    }

    [CudaDevice]
    private static ulong mathblocks_sequence_order_key(float value)
    {
        ulong bits = (ulong)BitConverter.SingleToInt32Bits(value);
        if (value == 0.0f)
            bits = 0UL;
        return (bits & 0x8000000000000000UL) != 0UL
            ? ~bits
            : bits ^ 0x8000000000000000UL;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_is_power_of_two(int value)
    {
        return value > 0 && (value & (value - 1)) == 0;
    }

    [CudaDevice]
    private static void mathblocks_sequence_prepare_order_ranks(
        [CudaReadOnly] float* values,
        int count,
        byte* scratch,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        ulong* first_keys = (ulong*)scratch;
        ulong* second_keys = first_keys + count;
        int* first_indexes = (int*)(second_keys + count);
        int* second_indexes = first_indexes + count;
        int* ranks = second_indexes + count;
        int* lower_heap = ranks + count;
        int* upper_heap = lower_heap + output->boolean_value;
        int* positions = upper_heap + output->boolean_value;
        int* kinds = positions + count;
        // The radix passes run on a fixed partition of 128 virtual lanes (MathBlockCudaDeviceModule.VirtualLaneCount): a real thread
        // t takes the lanes t, t + block size, ... below 128, so the chunks, the counts and the scratch layout do not depend on
        // the block size, and a block larger than 128 leaves its extra threads idle in the lane phases.
        const int virtual_lanes = 128;
        int* zero_counts = kinds + count;
        int* zero_prefix = zero_counts + virtual_lanes;

        for (int index = thread; index < count; index += Cuda.BlockDim.X)
        {
            if (!float.IsFinite(values[index]))
                Cuda.AtomicExchange(ref output->valid, 0);
            first_keys[index] = mathblocks_sequence_order_key(values[index]);
            first_indexes[index] = index;
        }
        Cuda.SyncThreads();
        if (!output->valid)
            return;

        ulong* source_keys = first_keys;
        ulong* destination_keys = second_keys;
        int* source_indexes = first_indexes;
        int* destination_indexes = second_indexes;
        for (int bit = 0; bit < 64; bit++)
        {
            for (int lane = thread; lane < virtual_lanes; lane += (int)Cuda.BlockDim.X)
            {
                int begin = (int)(((long)count * lane) / virtual_lanes);
                int end = (int)(((long)count * (lane + 1)) / virtual_lanes);
                int zeros = 0;
                for (int index = begin; index < end; index++)
                    if (((source_keys[index] >> bit) & 1UL) == 0UL)
                        zeros++;
                zero_counts[lane] = zeros;
            }
            Cuda.SyncThreads();
            if (thread == 0)
            {
                int prefix = 0;
                for (int lane = 0; lane < virtual_lanes; lane++)
                {
                    zero_prefix[lane] = prefix;
                    prefix += zero_counts[lane];
                }
                output->columns = prefix;
            }
            Cuda.SyncThreads();
            for (int lane = thread; lane < virtual_lanes; lane += (int)Cuda.BlockDim.X)
            {
                int begin = (int)(((long)count * lane) / virtual_lanes);
                int end = (int)(((long)count * (lane + 1)) / virtual_lanes);
                int zero_destination = zero_prefix[lane];
                int one_destination = output->columns + begin - zero_destination;
                for (int index = begin; index < end; index++)
                {
                    ulong key = source_keys[index];
                    int destination = ((key >> bit) & 1UL) == 0UL
                        ? zero_destination++
                        : one_destination++;
                    destination_keys[destination] = key;
                    destination_indexes[destination] = source_indexes[index];
                }
            }
            Cuda.SyncThreads();
            ulong* key_swap = source_keys;
            source_keys = destination_keys;
            destination_keys = key_swap;
            int* index_swap = source_indexes;
            source_indexes = destination_indexes;
            destination_indexes = index_swap;
        }
        for (int index = thread; index < count; index += Cuda.BlockDim.X)
            ranks[source_indexes[index]] = index;
        Cuda.SyncThreads();
    }

    [CudaDevice]
    private static void mathblocks_sequence_heap_swap(
        int* heap,
        int left,
        int right,
        int* positions)
    {
        int value = heap[left];
        heap[left] = heap[right];
        heap[right] = value;
        positions[heap[left]] = left;
        positions[heap[right]] = right;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_heap_precedes(
        int left,
        int right,
        [CudaReadOnly] int* ranks,
        bool maximum)
    {
        return maximum
            ? ranks[left] > ranks[right]
            : ranks[left] < ranks[right];
    }

    [CudaDevice]
    private static void mathblocks_sequence_heap_sift_up(
        int* heap,
        int position,
        int* positions,
        [CudaReadOnly] int* ranks,
        bool maximum)
    {
        while (position > 0)
        {
            int parent = (position - 1) >> 1;
            if (!mathblocks_sequence_heap_precedes(
                    heap[position],
                    heap[parent],
                    ranks,
                    maximum))
            {
                break;
            }
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
            position = parent;
        }
    }

    [CudaDevice]
    private static void mathblocks_sequence_heap_sift_down(
        int* heap,
        int count,
        int position,
        int* positions,
        [CudaReadOnly] int* ranks,
        bool maximum)
    {
        while (true)
        {
            int left = position * 2 + 1;
            if (left >= count)
                return;
            int right = left + 1;
            int selected = right < count && mathblocks_sequence_heap_precedes(
                    heap[right],
                    heap[left],
                    ranks,
                    maximum)
                ? right
                : left;
            if (!mathblocks_sequence_heap_precedes(
                    heap[selected],
                    heap[position],
                    ranks,
                    maximum))
            {
                return;
            }
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
            position = selected;
        }
    }

    [CudaDevice]
    private static void mathblocks_sequence_heap_insert(
        int* heap,
        int* count,
        int item,
        int kind,
        int* positions,
        int* kinds,
        [CudaReadOnly] int* ranks,
        bool maximum)
    {
        int position = (*count)++;
        heap[position] = item;
        positions[item] = position;
        kinds[item] = kind;
        mathblocks_sequence_heap_sift_up(
            heap,
            position,
            positions,
            ranks,
            maximum);
    }

    [CudaDevice]
    private static void mathblocks_sequence_heap_remove(
        int* heap,
        int* count,
        int item,
        int* positions,
        int* kinds,
        [CudaReadOnly] int* ranks,
        bool maximum)
    {
        int position = positions[item];
        int replacement = heap[--(*count)];
        kinds[item] = -1;
        positions[item] = -1;
        if (position >= *count)
            return;
        heap[position] = replacement;
        positions[replacement] = position;
        if (position > 0 && mathblocks_sequence_heap_precedes(
                heap[position],
                heap[(position - 1) >> 1],
                ranks,
                maximum))
        {
            mathblocks_sequence_heap_sift_up(
                heap,
                position,
                positions,
                ranks,
                maximum);
        }
        else
        {
            mathblocks_sequence_heap_sift_down(
                heap,
                *count,
                position,
                positions,
                ranks,
                maximum);
        }
    }

    [CudaDevice]
    private static void mathblocks_sequence_rebalance_heaps(
        int* lower_heap,
        int* lower_count,
        int* upper_heap,
        int* upper_count,
        int target_lower_count,
        int* positions,
        int* kinds,
        [CudaReadOnly] int* ranks)
    {
        while (*lower_count > target_lower_count)
        {
            int item = lower_heap[0];
            mathblocks_sequence_heap_remove(
                lower_heap,
                lower_count,
                item,
                positions,
                kinds,
                ranks,
                true);
            mathblocks_sequence_heap_insert(
                upper_heap,
                upper_count,
                item,
                1,
                positions,
                kinds,
                ranks,
                false);
        }
        while (*lower_count < target_lower_count)
        {
            int item = upper_heap[0];
            mathblocks_sequence_heap_remove(
                upper_heap,
                upper_count,
                item,
                positions,
                kinds,
                ranks,
                false);
            mathblocks_sequence_heap_insert(
                lower_heap,
                lower_count,
                item,
                0,
                positions,
                kinds,
                ranks,
                true);
        }
    }

    [CudaDevice]
    private static void mathblocks_sequence_rolling_extreme(
        [CudaReadOnly] float* values,
        int count,
        int width,
        float* result,
        int* deque,
        bool minimum)
    {
        int head = 0;
        int tail = 0;
        for (int index = 0; index < count; index++)
        {
            while (head < tail && deque[head] <= index - width)
                head++;
            while (head < tail && (minimum
                ? values[deque[tail - 1]] > values[index]
                : values[deque[tail - 1]] < values[index]))
            {
                tail--;
            }
            deque[tail++] = index;
            if (index >= width - 1)
                result[index - width + 1] = values[deque[head]];
        }
    }

    [CudaDevice]
    private static void mathblocks_sequence_rolling_sum(
        [CudaReadOnly] float* values,
        int count,
        int width,
        float* result)
    {
        float sum = 0.0f;
        for (int index = 0; index < width; index++)
            sum += values[index];
        result[0] = sum;
        for (int index = width; index < count; index++)
        {
            sum += values[index] - values[index - width];
            result[index - width + 1] = sum;
        }
    }

    [CudaDevice]
    private static float mathblocks_sequence_first_passage_value(
        [CudaReadOnly] float* values,
        int count,
        float threshold,
        bool at_or_above)
    {
        int result_index = -1;
        for (int index = 0; index < count; index++)
        {
            if (at_or_above ? values[index] >= threshold : values[index] <= threshold)
            {
                result_index = index;
                break;
            }
        }
        return (float)result_index;
    }

    [CudaDevice]
    private static float mathblocks_sequence_longest_run_value(
        [CudaReadOnly] CudaInt32* values,
        int count)
    {
        int maximum = 0;
        int current = 0;
        for (int index = 0; index < count; index++)
        {
            current = values[index] ? current + 1 : 0;
            maximum = maximum > current ? maximum : current;
        }
        return (float)maximum;
    }

    [CudaDevice]
    private static bool mathblocks_sequence_decline_value(
        [CudaReadOnly] float* values,
        int count,
        bool relative,
        float* value)
    {
        if (count <= 0)
            return false;
        float maximum = values[0];
        float decline = 0.0f;
        for (int index = 1; index < count; index++)
        {
            // The owned maximum, as CoreCLR: a NaN candidate (0 / 0 at a zero peak) makes the result NaN (invalid), and -0 is less than +0.
            maximum = mathblocks_maximum(maximum, values[index]);
            float candidate = !relative
                ? maximum - values[index]
                : (maximum - values[index]) / maximum;
            decline = mathblocks_maximum(decline, candidate);
        }
        *value = decline;
        return float.IsFinite(decline);
    }

    // Sums |x[i] - x[i - 1]| (absolute) or its power of the given order.
    [CudaDevice]
    private static bool mathblocks_sequence_variation_value(
        [CudaReadOnly] float* values,
        int count,
        float order,
        bool absolute,
        float* value)
    {
        if (count <= 0)
            return false;
        if (!(order > 0.0f))
            return false;
        float total = 0.0f;
        for (int index = 1; index < count; index++)
        {
            float change = MathF.Abs(values[index] - values[index - 1]);
            total += absolute ? change : mathblocks_power(change, order);
        }
        *value = total;
        return float.IsFinite(total);
    }

    [CudaDevice]
    private static bool mathblocks_sequence_recurrence_value(
        [CudaReadOnly] float* values,
        int count,
        float threshold,
        float* value)
    {
        if (count <= 0 || threshold < 0.0f)
            return false;
        long recurrent = 0;
        long total = (long)count * count;
        for (int left = 0; left < count; left++)
            for (int right = 0; right < count; right++)
                if (MathF.Abs(values[left] - values[right]) <= threshold)
                    recurrent++;
        *value = (float)recurrent / total;
        return true;
    }

    // Counts sign changes of the values, or of their first differences, skipping zeros.
    [CudaDevice]
    private static float mathblocks_sequence_sign_change_value(
        [CudaReadOnly] float* values,
        int count,
        bool differenced)
    {
        int changes = 0;
        int previous = 0;
        int start = differenced ? 1 : 0;
        for (int index = start; index < count; index++)
        {
            float difference = differenced ? values[index] - values[index - 1] : values[index];
            int current = difference > 0.0f ? 1 : difference < 0.0f ? -1 : 0;
            if (current == 0)
                continue;
            if (previous != 0 && current != previous)
                changes++;
            previous = current;
        }
        return (float)changes;
    }

    // An integer offset that fits int32 without its extreme negative value, as MathBlockVectorMath.TryReadOffset accepts.
    [CudaDevice]
    private static bool mathblocks_sequence_offset(float value, int* result)
    {
        if (value != MathF.Truncate(value) || value > 2147483647.0f || value < -2147483647.0f)
            return false;
        *result = (int)value;
        return true;
    }

    // Row row + offset exists and is chained to row: a later row by the counts at that row, an earlier row by the counts at row.
    [CudaDevice]
    private static bool mathblocks_sequence_offset_reachable(
        [CudaReadOnly] float* counts,
        int count,
        int row,
        long offset)
    {
        long target = row + offset;
        if (target < 0 || target >= count)
            return false;
        if (offset < 0)
            return counts[row] >= (float)(-offset);
        return counts[(int)target] >= (float)offset;
    }

    // One row of sequence.first-true-offset (kind 0), sequence.sum-over-offsets (kind 1) or sequence.maximum-over-offsets (kind 2),
    // the loops of MathBlockVectorMath.FirstTrueOffsetRow, SumOverOffsetsRow and MaximumOverOffsetsRow. The maximum starts at the
    // first row of the span, which is what a start at negative infinity gives under Math.Max. Returns the validity of the row.
    [CudaDevice]
    private static bool mathblocks_sequence_offset_row(
        int kind,
        [CudaReadOnly] float* values,
        [CudaReadOnly] CudaInt32* values_valid,
        [CudaReadOnly] float* counts,
        int count,
        int row,
        int start,
        int end,
        float no_match,
        float* result)
    {
        *result = 0.0f;
        if (kind == 0)
        {
            for (long offset = start; offset <= end; offset++)
            {
                if (!mathblocks_sequence_offset_reachable(counts, count, row, offset))
                    return false;
                int target = (int)(row + offset);
                if (!values_valid[target])
                    return false;
                if (values[target] != 0.0f)
                {
                    *result = (float)offset;
                    return true;
                }
            }
            *result = no_match;
            return true;
        }
        long before = 0L;
        if (start < 0)
            before = -(long)start;
        long after = 0L;
        if (end > 0)
            after = (long)end;
        if ((long)row + start < 0 || counts[row] < (float)before)
            return false;
        long last = row + after;
        if (last >= count || counts[(int)last] < (float)after)
            return false;
        long first = (long)row + start;
        float accumulator = 0.0f;
        for (long index = first; index <= (long)row + end; index++)
        {
            if (!values_valid[(int)index])
                return false;
            if (kind == 1)
            {
                accumulator += values[(int)index];
                if (!float.IsFinite(accumulator))
                    return false;
            }
            else if (index == first)
            {
                accumulator = values[(int)index];
            }
            else
            {
                accumulator = MathF.Max(accumulator, values[(int)index]);
            }
        }
        *result = accumulator;
        return true;
    }

    // Opcodes 37 to 42: the value (odd) and validity (even) operations of first-true-offset, sum-over-offsets and
    // maximum-over-offsets. Inputs: the series, its validity (a Boolean vector), the counts, start and end, then for a value
    // operation the fill and, for first-true, the no-match offset before it. Every row is independent, so thread t takes the rows
    // t, t + block size, ...; an input that is not valid, a length that differs, a count that is not a non-negative integer, or an
    // offset that is not an integer or has start above end invalidates the whole call, as on CoreCLR.
    [CudaDevice]
    private static void mathblocks_sequence_offsets(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        MathBlockSlot* series = Cuda.ReadOnly(inputs[0]);
        MathBlockSlot* flags = Cuda.ReadOnly(inputs[1]);
        MathBlockSlot* counts_slot = Cuda.ReadOnly(inputs[2]);
        MathBlockSlot* start_slot = Cuda.ReadOnly(inputs[3]);
        MathBlockSlot* end_slot = Cuda.ReadOnly(inputs[4]);
        int kind = (opcode - 37) / 2;
        bool validity = (opcode & 1) == 0;
        int start = 0;
        int end = 0;
        bool offsets_valid = mathblocks_sequence_offset(start_slot->scalar_value, &start);
        if (offsets_valid)
            offsets_valid = mathblocks_sequence_offset(end_slot->scalar_value, &end);
        if (offsets_valid)
            offsets_valid = start <= end;
        if (thread == 0)
        {
            output->valid = series->valid && flags->valid && counts_slot->valid && start_slot->valid && end_slot->valid;
            for (int index = 5; index < input_count; index++)
            {
                MathBlockSlot* extra = Cuda.ReadOnly(inputs[index]);
                output->valid = output->valid && extra->valid;
            }
        }
        bool mismatch = flags->count != series->count || counts_slot->count != series->count || !offsets_valid ||
            !start_slot->valid || !end_slot->valid;
        for (int index = 5; index < input_count; index++)
            mismatch = mismatch || !Cuda.ReadOnly(inputs[index])->valid;
        if (mismatch)
        {
            if (thread == 0) output->valid = 0;
            return;
        }
        if (!mathblocks_sequence_set_vector_shape(output, series->count))
            return;
        Cuda.SyncThreads();
        float* values = Cuda.ReadOnly((float*)series->data_pointer);
        CudaInt32* values_valid = Cuda.ReadOnly((CudaInt32*)flags->data_pointer);
        float* counts = Cuda.ReadOnly((float*)counts_slot->data_pointer);
        for (int index = thread; output->valid && index < series->count; index += (int)Cuda.BlockDim.X)
        {
            if (!(counts[index] >= 0.0f) || counts[index] != MathF.Truncate(counts[index]))
                Cuda.AtomicExchange(ref output->valid, 0);
        }
        Cuda.SyncThreads();
        if (!output->valid)
            return;

        float no_match = 0.0f;
        float fill = 0.0f;
        if (!validity)
        {
            MathBlockSlot* fill_slot = Cuda.ReadOnly(inputs[input_count - 1]);
            fill = fill_slot->scalar_value;
            if (kind == 0)
            {
                MathBlockSlot* no_match_slot = Cuda.ReadOnly(inputs[5]);
                no_match = no_match_slot->scalar_value;
            }
        }
        float* result = (float*)output->data_pointer;
        CudaInt32* boolean_result = (CudaInt32*)output->data_pointer;
        for (int row = thread; row < series->count; row += (int)Cuda.BlockDim.X)
        {
            float value = 0.0f;
            bool row_valid = mathblocks_sequence_offset_row(
                kind, values, values_valid, counts, series->count, row, start, end, no_match, &value);
            if (validity)
                boolean_result[row] = row_valid;
            else
                result[row] = row_valid ? value : fill;
        }
    }

    // The masked expanding and recursive forms, sequence.exponential-moving-average-masked (45), vector.cumulative-sum-masked (47),
    // path.cumulative-deviation-masked (49), path.hysteresis-masked (51) and path.reflected-cumulative-sum-masked (53), each with its
    // validity sibling at the next opcode. One thread walks the series once through MathBlockMaskedWindow.Expanding, the one source that
    // CoreCLR also runs (Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs, transpiled with this file). Its decay table of
    // K + 2 floats lives in the scratch of the output slot (K + 2 <= count + 2 floats, within the count + 1 eight-byte units that the
    // planner reserves, MathBlocksCUDAProgram.ResolveScratchDoubles). The inputs are the series, its presence, the parameters of the base
    // operation (alpha, none, reference, lower and upper, none), the width W, the maximum missing K and, for the value form, the fill.
    // The whole call is invalid when an input is invalid, the lengths differ, a present value or a present row's result is non-finite (a data
    // error, at any K, as today's operation gives), a parameter leaves the base operation's domain, W is not
    // an integer of at least 1 or K is not an integer with 0 <= K < W. The width is limited to count + 1 and K to count, which changes
    // no row and keeps the arithmetic in int. An absent or non-finite present slot holds the state; a gap of more than K absent slots
    // re-seeds it at the next present slot. Row t is valid when slot t is present, t - seed + 1 >= W and at most K of the W slots
    // ending at t are absent; any other row holds the fill (or false).
    [CudaDevice]
    private static void mathblocks_sequence_masked(
        int opcode,
        MathBlockSlot** inputs,
        int input_count,
        MathBlockSlot* output)
    {
        int thread = (int)Cuda.ThreadIdx.X;
        if (thread == 0)
        {
            int kind = (opcode - 45) / 2;
            bool sibling = (opcode & 1) == 0;
            int parameter_count = kind == 3 ? 2 : (kind == 0 || kind == 2 ? 1 : 0);
            MathBlockSlot* series = Cuda.ReadOnly(inputs[0]);
            MathBlockSlot* presence = Cuda.ReadOnly(inputs[1]);
            int count = series->count;
            if (input_count != (sibling ? 4 : 5) + parameter_count)
                output->valid = 0;
            for (int index = 0; output->valid && index < input_count; index++)
            {
                MathBlockSlot* checked_input = Cuda.ReadOnly(inputs[index]);
                if (!checked_input->valid)
                    output->valid = 0;
            }
            if (output->valid && presence->count != count)
                output->valid = 0;
            float first = 0.0f;
            float second = 0.0f;
            float width_value = 0.0f;
            float missing_value = 0.0f;
            float fill = 0.0f;
            if (output->valid)
            {
                if (parameter_count > 0)
                {
                    MathBlockSlot* first_slot = Cuda.ReadOnly(inputs[2]);
                    first = first_slot->scalar_value;
                }
                if (parameter_count > 1)
                {
                    MathBlockSlot* second_slot = Cuda.ReadOnly(inputs[3]);
                    second = second_slot->scalar_value;
                }
                MathBlockSlot* width_slot = Cuda.ReadOnly(inputs[2 + parameter_count]);
                MathBlockSlot* missing_slot = Cuda.ReadOnly(inputs[3 + parameter_count]);
                width_value = width_slot->scalar_value;
                missing_value = missing_slot->scalar_value;
                if (!sibling)
                {
                    MathBlockSlot* fill_slot = Cuda.ReadOnly(inputs[4 + parameter_count]);
                    fill = fill_slot->scalar_value;
                }
                if (kind == 0 && !(first > 0.0f && first <= 1.0f))
                    output->valid = 0;
                if (kind == 3 && !(first < second))
                    output->valid = 0;
                if (!(width_value - width_value == 0.0f) || !(width_value >= 1.0f) || width_value != MathF.Truncate(width_value))
                    output->valid = 0;
                if (!(missing_value >= 0.0f) || missing_value != MathF.Truncate(missing_value) || !(missing_value < width_value))
                    output->valid = 0;
            }
            if (!output->valid)
                return;
            if (!mathblocks_sequence_set_vector_shape(output, count))
                return;
            if (output->valid)
            {
                int width = width_value < (float)count + 1.0f ? (int)width_value : count + 1;
                int missing = missing_value < (float)count ? (int)missing_value : count;
                int masked_finite = Supprocom.MathBlocks.MathBlockMaskedWindow.Expanding(
                    kind,
                    sibling ? 1 : 0,
                    (float*)series->data_pointer,
                    (int*)presence->data_pointer,
                    count,
                    first,
                    second,
                    width,
                    missing,
                    fill,
                    (float*)output->scratch_pointer,
                    (float*)output->data_pointer,
                    (int*)output->data_pointer);
                if (masked_finite == 0)
                    output->valid = 0;
            }
        }
    }

    [CudaDevice(Name = "mathblocks_sequence_path_dispatch")]
    private static void mathblocks_sequence_path(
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

        float* a = Cuda.ReadOnly(first == null ? null : (float*)first->data_pointer);
        float* b = Cuda.ReadOnly(second == null ? null : (float*)second->data_pointer);
        CudaInt32* boolean_a = Cuda.ReadOnly(first == null ? null : (CudaInt32*)first->data_pointer);
        float* result = (float*)output->data_pointer;
        float* scratch = (float*)output->scratch_pointer;

        // Convolution: every output is an independent sum, formed by one thread over the left index in ascending order, which
        // is the order in which CoreCLR (and the serial loop below) adds to that output; thread t takes the outputs t, t + block
        // size, ... The domain test reads only inputs and no thread writes the output slot before the barrier; thread 0 sets the
        // shape and the validity in the switch below, after the barrier that makes the results visible to it.
        if (opcode == 0)
        {
            long total = (long)first->count + second->count - 1;
            int convolution_count = total > 2147483647L ? 2147483647 : (int)total;
            if (first->count > 0 && second->count > 0 && mathblocks_result_fits(output, convolution_count))
            {
                for (int output_index = thread; output_index < convolution_count; output_index += (int)Cuda.BlockDim.X)
                {
                    int low = output_index - (second->count - 1);
                    int left_start = low > 0 ? low : 0;
                    int left_end = output_index < first->count - 1 ? output_index : first->count - 1;
                    float sum = 0.0f;
                    for (int left = left_start; left <= left_end; left++)
                        sum += a[left] * b[output_index - left];
                    result[output_index] = sum;
                }
            }
            Cuda.SyncThreads();
        }

        switch (opcode)
        {
            case 0:
                if (thread == 0)
                {
                    if (first->count <= 0 || second->count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    long total = (long)first->count + second->count - 1;
                    int count = total > 2147483647L ? 2147483647 : (int)total;
                    if (!mathblocks_sequence_set_vector_shape(output, count))
                        break;
                    // The block-parallel section above filled every output; a non-finite output is absorbing (an infinity or a NaN
                    // stays one under every later addition), so it is non-finite exactly when CoreCLR's running check fired. Only then
                    // is the serial loop below run again, which leaves the partially filled data exactly as it did.
                    bool finite = true;
                    for (int index = 0; output->valid && index < count; index++)
                        if (!float.IsFinite(result[index]))
                            finite = false;
                    if (finite)
                        break;
                    for (int index = 0; output->valid && index < count; index++)
                        result[index] = 0.0f;
                    for (int left = 0; output->valid && left < first->count; left++)
                    {
                        for (int right = 0; right < second->count; right++)
                        {
                            result[left + right] += a[left] * b[right];
                            if (!float.IsFinite(result[left + right]))
                                output->valid = 0;
                        }
                    }
                }
                break;
            case 1:
            {
                int lag = 0;
                if (!mathblocks_sequence_positive_integer(second->scalar_value, &lag) || lag >= first->count)
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_sequence_set_vector_shape(output, first->count - lag))
                    break;
                if (thread == 0) output->scalar_value = (float)lag;
                Cuda.SyncThreads();
                for (int index = thread; output->valid && index < output->count; index += Cuda.BlockDim.X)
                {
                    result[index] = a[index + lag] - a[index];
                    if (!float.IsFinite(result[index])) Cuda.AtomicExchange(ref output->valid, 0);
                }
                break;
            }
            case 2:
                if (thread == 0)
                {
                    float alpha = second->scalar_value;
                    if (first->count <= 0 || !(alpha > 0.0f && alpha <= 1.0f))
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    if (output->valid)
                    {
                        result[0] = a[0];
                        for (int index = 1; index < first->count; index++)
                        {
                            result[index] = alpha * a[index] + (1.0f - alpha) * result[index - 1];
                            if (!float.IsFinite(result[index]))
                                output->valid = 0;
                        }
                    }
                }
                break;
            case 3:
            case 6:
                if (thread == 0)
                {
                    int width = 0;
                    if (!mathblocks_sequence_positive_integer(second->scalar_value, &width) ||
                        width > first->count || scratch == null)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        if (!mathblocks_sequence_set_vector_shape(output, first->count - width + 1))
                            break;
                        int* deque = (int*)scratch;
                        int head = 0;
                        int tail = 0;
                        for (int index = 0; index < first->count; index++)
                        {
                            while (head < tail && deque[head] <= index - width)
                                head++;
                            while (head < tail && (opcode == 6
                                ? a[deque[tail - 1]] >= a[index]
                                : a[deque[tail - 1]] <= a[index]))
                            {
                                tail--;
                            }
                            deque[tail++] = index;
                            if (index >= width - 1)
                                result[index - width + 1] = a[deque[head]];
                        }
                    }
                }
                break;
            case 4:
            case 9:
                if (thread == 0)
                {
                    int width = 0;
                    if (!mathblocks_sequence_positive_integer(second->scalar_value, &width) || width > first->count)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        if (!mathblocks_sequence_set_vector_shape(output, first->count - width + 1))
                            break;
                        mathblocks_sequence_rolling_sum(a, first->count, width, result);
                        if (opcode == 4)
                        {
                            float scale = 1.0f / width;
                            for (int index = 0; index < output->count; index++)
                                result[index] *= scale;
                        }
                        for (int index = 0; index < output->count; index++)
                            if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 5:
            case 7:
            {
                int width = 0;
                float probability = opcode == 5 ? 0.5f : third->scalar_value;
                if (!mathblocks_sequence_positive_integer(second->scalar_value, &width) ||
                    width > first->count || !(probability >= 0.0f && probability <= 1.0f) ||
                    (width > 1 && scratch == null))
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_sequence_set_vector_shape(output, first->count - width + 1))
                    break;
                if (thread == 0)
                {
                    // The order ranks below read the width from the slot; thread 0 then reuses both fields for the work counters.
                    output->scalar_value = probability;
                    output->boolean_value = width;
                }
                Cuda.SyncThreads();
                if (width == 1)
                {
                    for (int index = thread; index < first->count; index += Cuda.BlockDim.X)
                        result[index] = a[index];
                    Cuda.SyncThreads();
                    if (thread == 0)
                    {
                        output->scalar_value = (float)first->count;
                        output->boolean_value = 0;
                    }
                    break;
                }
                if (probability == 0.0f || probability == 1.0f)
                {
                    if (thread == 0)
                    {
                        mathblocks_sequence_rolling_extreme(
                            a,
                            first->count,
                            width,
                            result,
                            (int*)scratch,
                            probability == 0.0f);
                        output->scalar_value = (float)(
                            (long)first->count * 3 + output->count);
                        output->boolean_value = 0;
                    }
                    Cuda.SyncThreads();
                    break;
                }

                byte* order_scratch = (byte*)scratch;
                mathblocks_sequence_prepare_order_ranks(
                    a,
                    first->count,
                    order_scratch,
                    output);
                if (!output->valid)
                    break;
                ulong* first_keys = (ulong*)order_scratch;
                ulong* second_keys = first_keys + first->count;
                int* first_indexes = (int*)(second_keys + first->count);
                int* second_indexes = first_indexes + first->count;
                int* ranks = second_indexes + first->count;
                int* lower_heap = ranks + first->count;
                int* upper_heap = lower_heap + width;
                int* positions = upper_heap + width;
                int* kinds = positions + first->count;
                float quantile_position = probability * (width - 1);
                int lower_index = (int)MathF.Floor(quantile_position);
                int upper_index = (int)MathF.Ceiling(quantile_position);
                float weight = quantile_position - lower_index;

                if (output->count == 1)
                {
                    if (thread == 0)
                    {
                        float lower_value = a[first_indexes[lower_index]];
                        float upper_value = a[first_indexes[upper_index]];
                        result[0] = lower_value * (1.0f - weight) + upper_value * weight;
                        output->valid = float.IsFinite(result[0]);
                        output->scalar_value = (float)((long)first->count * 64 + 2);
                        output->boolean_value = 64;
                    }
                    Cuda.SyncThreads();
                    break;
                }

                for (int index = thread; index < first->count; index += Cuda.BlockDim.X)
                {
                    positions[index] = -1;
                    kinds[index] = -1;
                }
                Cuda.SyncThreads();
                if (thread == 0)
                {
                    int lower_count = 0;
                    int upper_count = 0;
                    int target_lower_count = lower_index + 1;
                    for (int index = 0; index < width; index++)
                    {
                        if (lower_count == 0 && upper_count == 0)
                        {
                            mathblocks_sequence_heap_insert(
                                lower_heap,
                                &lower_count,
                                index,
                                0,
                                positions,
                                kinds,
                                ranks,
                                true);
                        }
                        else if (lower_count == 0)
                        {
                            mathblocks_sequence_heap_insert(
                                upper_heap,
                                &upper_count,
                                index,
                                1,
                                positions,
                                kinds,
                                ranks,
                                false);
                        }
                        else if (ranks[index] <= ranks[lower_heap[0]])
                        {
                            mathblocks_sequence_heap_insert(
                                lower_heap,
                                &lower_count,
                                index,
                                0,
                                positions,
                                kinds,
                                ranks,
                                true);
                        }
                        else
                        {
                            mathblocks_sequence_heap_insert(
                                upper_heap,
                                &upper_count,
                                index,
                                1,
                                positions,
                                kinds,
                                ranks,
                                false);
                        }
                        int active_target = target_lower_count < index + 1
                            ? target_lower_count
                            : index + 1;
                        mathblocks_sequence_rebalance_heaps(
                            lower_heap,
                            &lower_count,
                            upper_heap,
                            &upper_count,
                            active_target,
                            positions,
                            kinds,
                            ranks);
                    }
                    for (int start = 0; start < output->count; start++)
                    {
                        float lower_value = a[lower_heap[0]];
                        float upper_value = lower_index == upper_index
                            ? lower_value
                            : a[upper_heap[0]];
                        result[start] = lower_value * (1.0f - weight) + upper_value * weight;
                        if (!float.IsFinite(result[start]))
                        {
                            output->valid = 0;
                            break;
                        }
                        if (start + 1 == output->count)
                            break;
                        int outgoing = start;
                        int incoming = start + width;
                        if (kinds[outgoing] == 0)
                        {
                            mathblocks_sequence_heap_remove(
                                lower_heap,
                                &lower_count,
                                outgoing,
                                positions,
                                kinds,
                                ranks,
                                true);
                        }
                        else
                        {
                            mathblocks_sequence_heap_remove(
                                upper_heap,
                                &upper_count,
                                outgoing,
                                positions,
                                kinds,
                                ranks,
                                false);
                        }
                        if (lower_count == 0)
                        {
                            mathblocks_sequence_heap_insert(
                                upper_heap,
                                &upper_count,
                                incoming,
                                1,
                                positions,
                                kinds,
                                ranks,
                                false);
                        }
                        else if (ranks[incoming] <= ranks[lower_heap[0]])
                        {
                            mathblocks_sequence_heap_insert(
                                lower_heap,
                                &lower_count,
                                incoming,
                                0,
                                positions,
                                kinds,
                                ranks,
                                true);
                        }
                        else
                        {
                            mathblocks_sequence_heap_insert(
                                upper_heap,
                                &upper_count,
                                incoming,
                                1,
                                positions,
                                kinds,
                                ranks,
                                false);
                        }
                        mathblocks_sequence_rebalance_heaps(
                            lower_heap,
                            &lower_count,
                            upper_heap,
                            &upper_count,
                            target_lower_count,
                            positions,
                            kinds,
                            ranks);
                    }
                    int heap_height = 1;
                    for (int value = width; value > 1; value = (value + 1) >> 1)
                        heap_height++;
                    long heap_bound = ((long)width +
                        2l * (first->count - width)) * heap_height;
                    long selection_bound = (long)output->count * 2;
                    output->scalar_value = (float)(
                        (long)first->count * 64 + heap_bound + selection_bound);
                    output->boolean_value = 64;
                }
                Cuda.SyncThreads();
                break;
            }
            case 8:
            case 10:
                if (thread == 0)
                {
                    int width = 0;
                    if (!mathblocks_sequence_positive_integer(second->scalar_value, &width) || width > first->count)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        if (!mathblocks_sequence_set_vector_shape(output, first->count - width + 1))
                            break;
                        for (int start = 0; start < output->count; start++)
                        {
                            float largest = 0.0f;
                            for (int index = 0; index < width; index++)
                            {
                                float magnitude = MathF.Abs(a[start + index]);
                                if (magnitude > largest || float.IsNaN(magnitude))
                                    largest = magnitude;
                            }
                            float scale = mathblocks_square_scale(largest, 16);
                            float mean = 0.0f;
                            for (int index = 0; index < width; index++)
                                mean += a[start + index] * scale;
                            mean /= width;
                            float sum_squares = 0.0f;
                            for (int index = 0; index < width; index++)
                            {
                                float difference = a[start + index] * scale - mean;
                                sum_squares += difference * difference;
                            }
                            float deviation = mathblocks_square_root(sum_squares / width) / scale;
                            result[start] = opcode == 8 ? deviation : deviation * deviation;
                            if (!float.IsFinite(result[start]))
                                output->valid = 0;
                        }
                    }
                }
                break;
            case 11:
                if (thread == 0)
                {
                    if (!mathblocks_sequence_is_power_of_two(first->count))
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    if (scratch == null)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        for (int index = 0; index < first->count; index++)
                            result[index] = a[index];
                        int length = first->count;
                        float scale = 1.0f / mathblocks_square_root(2.0f);
                        while (length > 1)
                        {
                            int half = length / 2;
                            for (int index = 0; index < half; index++)
                            {
                                scratch[index] = (result[2 * index] + result[2 * index + 1]) * scale;
                                scratch[half + index] = (result[2 * index] - result[2 * index + 1]) * scale;
                            }
                            for (int index = 0; index < length; index++)
                                result[index] = scratch[index];
                            length = half;
                        }
                        for (int index = 0; index < first->count; index++)
                            if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 12:
                if (thread == 0)
                {
                    if (!mathblocks_sequence_is_power_of_two(first->count))
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    for (int index = 0; index < first->count; index++)
                        result[index] = a[index];
                    for (int width = 1; width < first->count; width *= 2)
                    {
                        for (int start = 0; start < first->count; start += 2 * width)
                        {
                            for (int offset = 0; offset < width; offset++)
                            {
                                float left = result[start + offset];
                                float right = result[start + width + offset];
                                result[start + offset] = left + right;
                                result[start + width + offset] = left - right;
                            }
                        }
                    }
                    float scale = 1.0f / mathblocks_square_root((float)first->count);
                    for (int index = 0; index < first->count; index++)
                    {
                        result[index] *= scale;
                        if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 13:
                if (thread == 0)
                {
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    float sum = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        sum += a[index] - second->scalar_value;
                        result[index] = sum;
                        if (!float.IsFinite(sum))
                            output->valid = 0;
                    }
                }
                break;
            case 14:
                {
                    int rows_count = first->count;
                    int columns_count = second->count;
                    if (rows_count <= 0 || columns_count <= 0 || scratch == null)
                    {
                        Cuda.SyncThreads();
                        if (thread == 0)
                            output->valid = 0;
                        break;
                    }

                    float* diagonal_even = scratch;
                    float* diagonal_odd = scratch + (columns_count + 1);
                    for (int diagonal = 2; diagonal <= rows_count + columns_count; diagonal++)
                    {
                        float* older = (diagonal & 1) == 0 ? diagonal_even : diagonal_odd;
                        float* newer = (diagonal & 1) == 0 ? diagonal_odd : diagonal_even;
                        int low = diagonal - rows_count > 1 ? diagonal - rows_count : 1;
                        int high = columns_count < diagonal - 1 ? columns_count : diagonal - 1;
                        for (int top = high; top >= low; top -= Cuda.BlockDim.X)
                        {
                            int right = top - thread;
                            bool active = right >= low;
                            float value = 0.0f;
                            if (active)
                            {
                                int left = diagonal - right;
                                float above = left == 1 ? mathblocks_positive_infinity() : newer[right];
                                float before = right == 1 ? mathblocks_positive_infinity() : newer[right - 1];
                                float corner = left == 1 || right == 1
                                    ? (left == 1 && right == 1 ? 0.0f : mathblocks_positive_infinity())
                                    : older[right - 1];
                                float minimum = above < before ? above : before;
                                minimum = minimum < corner ? minimum : corner;
                                value = MathF.Abs(a[left - 1] - b[right - 1]) + minimum;
                            }
                            Cuda.SyncThreads();
                            if (active)
                                older[right] = value;
                            Cuda.SyncThreads();
                        }
                    }

                    if (thread == 0)
                    {
                        float* last = ((rows_count + columns_count) & 1) == 0 ? diagonal_even : diagonal_odd;
                        output->scalar_value = last[columns_count];
                        if (!float.IsFinite(output->scalar_value))
                            output->valid = 0;
                    }
                }
                break;
            case 15:
                if (thread == 0)
                {
                    output->scalar_value = mathblocks_sequence_first_passage_value(
                        a,
                        first->count,
                        second->scalar_value,
                        third->boolean_value != 0);
                }
                break;
            case 16:
                if (thread == 0)
                {
                    float lower = second->scalar_value;
                    float upper = third->scalar_value;
                    if (!(lower < upper))
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    float state = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        if (a[index] >= upper)
                            state = 1.0f;
                        else if (a[index] <= lower)
                            state = -1.0f;
                        result[index] = state;
                    }
                }
                break;
            case 17:
                if (thread == 0)
                {
                    int rows = first->count == 0 ? 0 : 2 * first->count - 1;
                    if (first->count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_matrix_shape(output, rows, 2))
                        break;
                    result[0] = a[0];
                    result[1] = a[0];
                    int row = 0;
                    for (int index = 1; index < first->count; index++)
                    {
                        row++;
                        result[row * 2] = a[index];
                        result[row * 2 + 1] = a[index - 1];
                        row++;
                        result[row * 2] = a[index];
                        result[row * 2 + 1] = a[index];
                    }
                }
                break;
            case 18:
                if (thread == 0)
                    output->scalar_value = mathblocks_sequence_longest_run_value(boolean_a, first->count);
                break;
            case 19:
            case 20:
                if (thread == 0 &&
                    !mathblocks_sequence_decline_value(a, first->count, opcode == 20, &output->scalar_value))
                    output->valid = 0;
                break;
            case 21:
            case 22:
            case 29:
                if (thread == 0 &&
                    !mathblocks_sequence_variation_value(
                        a,
                        first->count,
                        opcode == 22 ? 2.0f : second == null ? 1.0f : second->scalar_value,
                        opcode == 29,
                        &output->scalar_value))
                    output->valid = 0;
                break;
            case 23:
                if (thread == 0 &&
                    !mathblocks_sequence_recurrence_value(
                        a,
                        first->count,
                        second->scalar_value,
                        &output->scalar_value))
                    output->valid = 0;
                break;
            case 24:
                if (thread == 0)
                {
                    if (first->count <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->count))
                        break;
                    float cumulative = 0.0f;
                    float minimum = 0.0f;
                    for (int index = 0; index < first->count; index++)
                    {
                        cumulative += a[index];
                        minimum = minimum < cumulative ? minimum : cumulative;
                        result[index] = cumulative - minimum;
                        if (!float.IsFinite(result[index]))
                            output->valid = 0;
                    }
                }
                break;
            case 25:
                if (thread == 0)
                {
                    MathBlockSequencePathRun* runs = (MathBlockSequencePathRun*)output->data_pointer;
                    if (first->count == 0)
                    {
                        output->count = 0;
                        output->rows = 0;
                    }
                    else
                    {
                        int start = 0;
                        int count = 0;
                        for (int index = 1; index <= first->count; index++)
                        {
                            if (index < first->count && a[index] == a[start])
                                continue;
                            if (!mathblocks_result_fits(output, (long)count + 1))
                            {
                                output->count = output->capacity == 2147483647
                                    ? -1
                                    : output->capacity + 1;
                                output->rows = output->count;
                                output->valid = 0;
                                break;
                            }
                            runs[count].start = start;
                            runs[count].length = index - start;
                            runs[count].value = a[start];
                            count++;
                            start = index;
                        }
                        if (output->valid)
                        {
                            output->count = count;
                            output->rows = count;
                        }
                    }
                }
                break;
            case 26:
                if (thread == 0)
                {
                    if (first->rows <= 0)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, first->columns))
                        break;
                    for (int column = 0; column < first->columns; column++)
                    {
                        result[column] = a[(first->rows - 1) * first->columns + column] - a[column];
                        if (!float.IsFinite(result[column])) output->valid = 0;
                    }
                }
                break;
            case 27:
                if (thread == 0)
                {
                    int dimension = first->columns;
                    // The size is compared before the products are formed.
                    long square = (long)dimension * dimension;
                    long cells = square > 2147483647L ? square : square * dimension;
                    int count = cells > 2147483647L ? 2147483647 : (int)cells;
                    if (first->rows < 1)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!mathblocks_sequence_set_vector_shape(output, count))
                        break;
                    if (scratch == null && dimension > 0)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        float* level_one = scratch;
                        float* level_two = scratch + dimension;
                        float* increment = level_two + dimension * dimension;
                        for (int index = 0; index < dimension; index++)
                            level_one[index] = 0.0f;
                        for (int index = 0; index < dimension * dimension; index++)
                            level_two[index] = 0.0f;
                        for (int index = 0; index < count; index++)
                            result[index] = 0.0f;
                        for (int row = 1; row < first->rows; row++)
                        {
                            for (int index = 0; index < dimension; index++)
                                increment[index] = a[row * dimension + index] - a[(row - 1) * dimension + index];
                            for (int left = 0; left < dimension; left++)
                            {
                                for (int middle = 0; middle < dimension; middle++)
                                {
                                    for (int right = 0; right < dimension; right++)
                                    {
                                        int target = (left * dimension + middle) * dimension + right;
                                        result[target] +=
                                            level_two[left * dimension + middle] * increment[right] +
                                            level_one[left] * increment[middle] * increment[right] / 2.0f +
                                            increment[left] * increment[middle] * increment[right] / 6.0f;
                                    }
                                    level_two[left * dimension + middle] +=
                                        level_one[left] * increment[middle] +
                                        increment[left] * increment[middle] / 2.0f;
                                }
                                level_one[left] += increment[left];
                            }
                        }
                        for (int index = 0; index < count; index++)
                            if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 28:
                if (thread == 0)
                {
                    int dimension = first->columns;
                    if (!mathblocks_sequence_set_matrix_shape(output, dimension, dimension))
                        break;
                    if (scratch == null && dimension > 0)
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        float* cumulative = scratch;
                        float* increment = scratch + dimension;
                        for (int index = 0; index < dimension; index++)
                            cumulative[index] = 0.0f;
                        for (int index = 0; index < dimension * dimension; index++)
                            result[index] = 0.0f;
                        for (int row = 1; row < first->rows; row++)
                        {
                            for (int column = 0; column < dimension; column++)
                                increment[column] = a[row * dimension + column] - a[(row - 1) * dimension + column];
                            for (int left = 0; left < dimension; left++)
                            {
                                for (int right = 0; right < dimension; right++)
                                {
                                    result[left * dimension + right] +=
                                        cumulative[left] * increment[right] +
                                        0.5f * increment[left] * increment[right];
                                }
                            }
                            for (int column = 0; column < dimension; column++)
                                cumulative[column] += increment[column];
                        }
                        for (int index = 0; index < dimension * dimension; index++)
                            if (!float.IsFinite(result[index])) output->valid = 0;
                    }
                }
                break;
            case 30:
            case 31:
                if (thread == 0)
                {
                    // CoreCLR: the path is empty, invalid.
                    if (first->count <= 0)
                        output->valid = 0;
                    else
                        output->scalar_value = mathblocks_sequence_sign_change_value(a, first->count, opcode == 30);
                }
                break;
            case 32:
                if (thread == 0)
                {
                    int state_count = 0;
                    if (!mathblocks_sequence_positive_integer(second->scalar_value, &state_count) || state_count > mathblocks_limit_state_count())
                    {
                        output->valid = 0;
                    }
                    else
                    {
                        for (int index = 0; output->valid && index < first->count; index++)
                        {
                            int state = 0;
                            if (!mathblocks_nonnegative_integer(a[index], &state) || state >= state_count)
                                output->valid = 0;
                        }
                        if (!output->valid)
                            break;
                        if (!mathblocks_sequence_set_matrix_shape(output, state_count, state_count))
                            break;
                        for (int index = 0; output->valid && index < output->count; index++)
                            result[index] = 0.0f;
                        for (int index = 1; output->valid && index < first->count; index++)
                            result[(int)a[index - 1] * state_count + (int)a[index]] += 1.0f;
                    }
                }
                break;
            // sequence.lead (33), sequence.lead-valid (34), sequence.lag (35) and sequence.lag-valid (36). The inputs are the series,
            // its availability flags, the counts of contiguous steps before each row, the offset and, for the value forms, the fill.
            // The whole call is invalid when the lengths differ, the offset is not an integer of at least 1, or a count is not a
            // non-negative integer. Each row is then independent: it holds the shifted value (or true) when the shifted row exists,
            // the rows between are chained and the shifted row is available, and the fill (or false) otherwise. The offset is limited to
            // the row count, which leaves every row unavailable and keeps the index arithmetic in int, as on CoreCLR.
            case 33:
            case 34:
            case 35:
            case 36:
            {
                bool shift_forward = opcode < 35;
                bool shift_sibling = opcode % 2 == 0;
                MathBlockSlot* shift_offset_input = Cuda.ReadOnly(input_count > 3 ? inputs[3] : null);
                MathBlockSlot* shift_fill_input = Cuda.ReadOnly(input_count > 4 ? inputs[4] : null);
                CudaInt32* shift_flags = Cuda.ReadOnly((CudaInt32*)second->data_pointer);
                float* shift_counts = Cuda.ReadOnly((float*)third->data_pointer);
                CudaInt32* shift_boolean = (CudaInt32*)output->data_pointer;
                int shift_rows = first->count;
                float shift_offset_value = shift_offset_input == null ? 0.0f : shift_offset_input->scalar_value;
                if (input_count != (shift_sibling ? 4 : 5) || !shift_offset_input->valid || (!shift_sibling && !shift_fill_input->valid) ||
                    second->count != shift_rows || third->count != shift_rows ||
                    !(shift_offset_value >= 1.0f) || shift_offset_value != MathF.Truncate(shift_offset_value))
                {
                    if (thread == 0) output->valid = 0;
                    break;
                }
                if (!mathblocks_sequence_set_vector_shape(output, shift_rows))
                    break;
                if (thread == 0)
                {
                    output->scalar_value = shift_offset_value < (float)shift_rows ? shift_offset_value : (float)shift_rows;
                }
                Cuda.SyncThreads();
                for (int shift_index = thread; output->valid && shift_index < shift_rows; shift_index += Cuda.BlockDim.X)
                {
                    float shift_count_value = shift_counts[shift_index];
                    if (!(shift_count_value >= 0.0f) || shift_count_value != MathF.Truncate(shift_count_value) || !float.IsFinite(shift_count_value))
                        Cuda.AtomicExchange(ref output->valid, 0);
                }
                Cuda.SyncThreads();
                int shift_offset = (int)output->scalar_value;
                float shift_fill = 0.0f;
                if (output->valid && !shift_sibling)
                    shift_fill = shift_fill_input->scalar_value;
                for (int shift_index = thread; output->valid && shift_index < shift_rows; shift_index += Cuda.BlockDim.X)
                {
                    bool shift_available = false;
                    int shift_source = 0;
                    if (shift_forward)
                    {
                        if (shift_index < shift_rows - shift_offset)
                        {
                            shift_source = shift_index + shift_offset;
                            shift_available = shift_counts[shift_source] >= (float)shift_offset && shift_flags[shift_source];
                        }
                    }
                    else if (shift_index >= shift_offset)
                    {
                        shift_source = shift_index - shift_offset;
                        shift_available = shift_counts[shift_index] >= (float)shift_offset && shift_flags[shift_source];
                    }
                    if (shift_sibling)
                        shift_boolean[shift_index] = shift_available;
                    else
                        result[shift_index] = shift_available ? a[shift_source] : shift_fill;
                }
                break;
            }
            case 37:
            case 38:
            case 39:
            case 40:
            case 41:
            case 42:
                mathblocks_sequence_offsets(opcode, inputs, input_count, output);
                break;
            // Prefix difference over offsets (43: the values, 44: the validity flags): one thread walks the series once. A segment
            // starts at row 0 and at every row whose count is 0. Inside a segment two running prefixes follow the row index,
            // P[row + start] and P[row + end + 1], each added left to right from the segment start (the sum of the rows before
            // it, an unavailable row adding nothing, which equals adding 0), so every prefix is the sequential sum that CoreCLR
            // forms; both positions only move forward as the row grows. The cost is one pass over the series on one thread, with
            // no scratch. A row is valid when both ends lie in its segment, no unavailable row lies between them and the
            // difference is finite; any other row holds the fill (43) or 0 (44).
            case 43:
            case 44:
            {
                MathBlockSlot* start_slot = Cuda.ReadOnly(input_count > 3 ? inputs[3] : null);
                MathBlockSlot* end_slot = Cuda.ReadOnly(input_count > 4 ? inputs[4] : null);
                MathBlockSlot* fill_slot = Cuda.ReadOnly(input_count > 5 ? inputs[5] : null);
                CudaInt32* available = Cuda.ReadOnly(second == null ? null : (CudaInt32*)second->data_pointer);
                float* counts = Cuda.ReadOnly(third == null ? null : (float*)third->data_pointer);
                CudaInt32* flags = (CudaInt32*)output->data_pointer;
                if (thread == 0)
                {
                    int count = first->count;
                    float start = start_slot->scalar_value;
                    float end = end_slot->scalar_value;
                    float fill = 0.0f;
                    if (opcode == 43)
                        fill = fill_slot->scalar_value;
                    if (!start_slot->valid || !end_slot->valid || (opcode == 43 && !fill_slot->valid) ||
                        second->count != count || third->count != count)
                    {
                        output->valid = 0;
                        break;
                    }
                    if (!float.IsFinite(start) || !float.IsFinite(end) || start != MathF.Floor(start) ||
                        end != MathF.Floor(end) || start > end)
                    {
                        output->valid = 0;
                        break;
                    }
                    for (int row = 0; output->valid && row < count; row++)
                        if (!float.IsFinite(counts[row]) || counts[row] < 0.0f || counts[row] != MathF.Floor(counts[row]))
                            output->valid = 0;
                    if (!output->valid)
                        break;
                    if (!mathblocks_sequence_set_vector_shape(output, count))
                        break;
                    int segment_start = 0;
                    while (output->valid && segment_start < count)
                    {
                        int segment_end = segment_start + 1;
                        while (segment_end < count && counts[segment_end] != 0.0f)
                            segment_end++;
                        int low_position = segment_start;
                        float low_sum = 0.0f;
                        int low_missing = 0;
                        int high_position = segment_start;
                        float high_sum = 0.0f;
                        int high_missing = 0;
                        for (int row = segment_start; row < segment_end; row++)
                        {
                            float low = (float)row + start;
                            float high = (float)row + end;
                            bool row_valid = false;
                            float difference = 0.0f;
                            if (low >= (float)segment_start && high < (float)segment_end)
                            {
                                int low_target = (int)low;
                                int high_target = (int)high + 1;
                                while (low_position < low_target)
                                {
                                    if (available[low_position] != 0)
                                        low_sum += a[low_position];
                                    else
                                        low_missing++;
                                    low_position++;
                                }
                                while (high_position < high_target)
                                {
                                    if (available[high_position] != 0)
                                        high_sum += a[high_position];
                                    else
                                        high_missing++;
                                    high_position++;
                                }
                                difference = high_sum - low_sum;
                                row_valid = low_missing == high_missing && float.IsFinite(difference);
                            }
                            if (opcode == 44)
                                flags[row] = row_valid ? 1 : 0;
                            else
                                result[row] = row_valid ? difference : fill;
                        }
                        segment_start = segment_end;
                    }
                }
                break;
            }
            // The masked expanding and recursive forms and their validity siblings (45 to 54): see mathblocks_sequence_masked.
            case 45:
            case 46:
            case 47:
            case 48:
            case 49:
            case 50:
            case 51:
            case 52:
            case 53:
            case 54:
                mathblocks_sequence_masked(opcode, inputs, input_count, output);
                break;
        }
    }
}
