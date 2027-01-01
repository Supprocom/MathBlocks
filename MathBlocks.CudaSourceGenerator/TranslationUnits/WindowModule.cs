#pragma warning disable CS0078, CS0649

using System;
using Supprocom.CSharp2CUDA;

// Trailing-window forms. Opcode 2 * source + sibling, with source the index in the window source list (0 .. 52)
// or a window-accurate source (53 .. 58). Every thread checks the inputs itself and then evaluates its rows: the
// window kernel passes the grid-wide thread index and count, the device dispatch path the thread index in the
// block. Most sources take the rows end = thread, thread + threads, ..., and row end >= width - 1 calls the
// source's per-thread function on rows end - width + 1 .. end of each series. The order-statistic sources share a
// block's rows (mathblocks_window_order_rows). Distance correlation gives each warp, and the Theil-Sen slope and the
// window-accurate sources each thread, one block of consecutive rows, and slides the state through it.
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
    private static float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_product_sum([CudaReadOnly] float* first, [CudaReadOnly] float* second, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static float mathblocks_statistics_scale_and_sum([CudaReadOnly] float* values, int count, int high_exponent, float* scale) => throw new NotSupportedException();

    [CudaExternal]
    private static float mathblocks_statistics_centred_products([CudaReadOnly] float* left, [CudaReadOnly] float* right, int count, float left_scale, float right_scale, float left_mean, float right_mean, float* left_squares, float* right_squares) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_compensated_absolute_sum([CudaReadOnly] float* values, int count) => throw new NotSupportedException();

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
    private static float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_statistics_sorted_quantile([CudaReadOnly] float* sorted, int count, float probability) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_shape_moment_value([CudaReadOnly] float* values, int count, bool kurtosis, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_statistics_weighted_value([CudaReadOnly] float* values, [CudaReadOnly] float* weights, int count, int weight_count, bool variance, float* value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_first_passage_value([CudaReadOnly] float* values, int count, float threshold, bool at_or_above) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_longest_run_value([CudaReadOnly] CudaInt32* values, int count) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_decline_value([CudaReadOnly] float* values, int count, bool relative, float* value) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_sequence_variation_value([CudaReadOnly] float* values, int count, float order, bool absolute, float* value) => throw new NotSupportedException();

    [CudaExternal(IsPure = true)]
    private static float mathblocks_sequence_sign_change_value([CudaReadOnly] float* values, int count, bool differenced) => throw new NotSupportedException();

    [CudaExternal]
    private static bool mathblocks_vector_arg_extreme_value([CudaReadOnly] float* values, int count, bool maximum, float* value) => throw new NotSupportedException();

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
            case 2:
                return Supprocom.MathBlocks.MathBlockDistanceWindow.ScratchValues(count, (int)Cuda.BlockDim.X);
            case 21:
                return count * 2;
            case 4:
                return 12;
            case 30:
                return 4;
            case 53:
            case 54:
                return Supprocom.MathBlocks.MathBlockWindowAccurateSegment.ScratchValues(
                    Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Sum, width);
            case 55:
            case 56:
            case 57:
            case 58:
                return Supprocom.MathBlocks.MathBlockWindowAccurateSegment.ScratchValues(
                    Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Moment, width);
            default:
                return 0;
        }
    }

    // The sum of value over the threads of a warp in lane 0, in two halves added with their carry; a thread alone keeps
    // its own.
    [CudaDevice]
    private static long mathblocks_window_warp_sum(long value, int lanes)
    {
        for (int offset = lanes / 2; offset > 0; offset /= 2)
        {
            int low = Cuda.ShuffleDownSync(0xFFFFFFFFu, (int)value, (uint)offset, 32);
            int high = Cuda.ShuffleDownSync(0xFFFFFFFFu, (int)(value >> 32), (uint)offset, 32);
            value += (long)(((ulong)(uint)high << 32) | (uint)low);
        }
        return value;
    }

    [CudaDevice]
    private static float mathblocks_window_warp_shuffle(float value, int offset)
    {
        return BitConverter.Int32BitsToSingle(
            Cuda.ShuffleDownSync(0xFFFFFFFFu, BitConverter.SingleToInt32Bits(value), (uint)offset, 32));
    }

    // The distance-correlation rows first_row .. last_row - 1 of lanes threads that share one window: the threads of a warp
    // (lanes 32), or one thread (lanes 1). Lane l does the slots l, l + lanes, ..., so that a step of the warp reads
    // neighbouring values. state holds q, r, a and b (stride slots each), then the totals of a batch of lanes rows as
    // totals[field * lanes + n], then the units. A shuffle does not order memory, so SyncWarp separates every write from
    // another lane's read or write. Every lane takes the same branches: they depend on the row and on values all lanes read
    // from state. Only lane 0's running numbers are whole.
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
        uint* state,
        int lane,
        int lanes)
    {
        int stride = (width + lanes - 1) / lanes * lanes;
        int* q = (int*)state;
        int* r = q + stride;
        uint* a = state + 2L * stride;
        uint* b = state + 3L * stride;
        long* batch = (long*)(state + 4L * stride);
        int* units = (int*)(state + 4L * stride + 22 * lanes);
        int bits = Supprocom.MathBlocks.MathBlockDistanceWindow.Bits(width);
        float* extremes = stackalloc float[4];
        long* running = stackalloc long[7];
        long* pass = stackalloc long[9];
        long* totals = stackalloc long[11];
        bool held = false;
        int held_x = 0;
        int held_y = 0;
        int n = 0;
        for (int end = first_row; end < last_row; end++)
        {
            int first = end - width + 1;
            bool window = end >= width - 1;
            int exponent_x = 0;
            int exponent_y = 0;
            if (window)
            {
                Supprocom.MathBlocks.MathBlockDistanceWindow.Extremes(x, y, first, lane, lanes, width, extremes);
                for (int offset = lanes / 2; offset > 0; offset /= 2)
                {
                    float low_x = mathblocks_window_warp_shuffle(extremes[0], offset);
                    float high_x = mathblocks_window_warp_shuffle(extremes[1], offset);
                    float low_y = mathblocks_window_warp_shuffle(extremes[2], offset);
                    float high_y = mathblocks_window_warp_shuffle(extremes[3], offset);
                    extremes[0] = low_x < extremes[0] ? low_x : extremes[0];
                    extremes[1] = high_x > extremes[1] ? high_x : extremes[1];
                    extremes[2] = low_y < extremes[2] ? low_y : extremes[2];
                    extremes[3] = high_y > extremes[3] ? high_y : extremes[3];
                }
                if (lane == 0)
                {
                    int unit_x = 0;
                    int unit_y = 0;
                    units[0] = Supprocom.MathBlocks.MathBlockDistanceWindow.Units(extremes, bits, &unit_x, &unit_y) ? 1 : 0;
                    units[1] = unit_x;
                    units[2] = unit_y;
                }
                if (lanes > 1)
                    Cuda.SyncWarp(0xFFFFFFFFu);
                window = units[0] != 0;
                exponent_x = units[1];
                exponent_y = units[2];
            }
            for (int index = 0; index < 9; index++)
                pass[index] = 0L;
            // Every lane has read the units, and what the lanes wrote for the row before is visible to all.
            if (lanes > 1)
                Cuda.SyncWarp(0xFFFFFFFFu);
            if (window && held && exponent_x == held_x && exponent_y == held_y)
            {
                int slot = end % width;
                long new_x = Supprocom.MathBlocks.MathBlockDistanceWindow.Quantise(x[end], exponent_x);
                long new_y = Supprocom.MathBlocks.MathBlockDistanceWindow.Quantise(y[end], exponent_y);
                long old_x = Supprocom.MathBlocks.MathBlockDistanceWindow.Quantise(x[first - 1], exponent_x);
                long old_y = Supprocom.MathBlocks.MathBlockDistanceWindow.Quantise(y[first - 1], exponent_y);
                uint gone_a = a[slot];
                uint gone_b = b[slot];
                if (lanes > 1)
                    Cuda.SyncWarp(0xFFFFFFFFu);
                if (slot % lanes == lane)
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Enter(
                        q, r, a, b, slot, (int)new_x, (int)new_y, (int)old_x, (int)old_y);
                for (int place = lane; place < width; place += lanes)
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Slot(
                        q, r, a, b, place, (int)new_x, (int)new_y, (int)old_x, (int)old_y, pass);
                for (int index = 0; index < 9; index++)
                    pass[index] = mathblocks_window_warp_sum(pass[index], lanes);
                if (lanes > 1)
                    Cuda.SyncWarp(0xFFFFFFFFu);
                if (lane == 0)
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Slid(
                        a, b, slot, new_x, new_y, old_x, old_y, gone_a, gone_b, pass, running);
            }
            else if (window)
            {
                for (int index = 0; index < 7; index++)
                    running[index] = 0L;
                for (int place = lane; place < width; place += lanes)
                {
                    int row = first + (place - first % width + width) % width;
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Place(x, y, row, place, exponent_x, exponent_y, q, r, running);
                }
                if (lanes > 1)
                    Cuda.SyncWarp(0xFFFFFFFFu);
                for (int index = 3; index < 7; index++)
                    running[index] = mathblocks_window_warp_sum(running[index], lanes);
                for (int place = lane; place < width; place += lanes)
                {
                    uint sum_a = 0u;
                    uint sum_b = 0u;
                    long products = Supprocom.MathBlocks.MathBlockDistanceWindow.Distances(q, r, place, 0, width, &sum_a, &sum_b);
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Built(a, b, place, sum_a, sum_b, products, pass);
                }
                for (int index = 0; index < 9; index++)
                    pass[index] = mathblocks_window_warp_sum(pass[index], lanes);
                if (lane == 0)
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Begun(pass, running);
            }
            held = window;
            held_x = exponent_x;
            held_y = exponent_y;
            if (lane == 0)
            {
                if (window)
                {
                    Supprocom.MathBlocks.MathBlockDistanceWindow.Moments(width, running, pass, totals);
                    for (int field = 0; field < 11; field++)
                        batch[field * lanes + n] = totals[field];
                }
                else
                {
                    // Tx is positive for every window with distances: 0 marks a row without them.
                    batch[lanes + n] = 0L;
                }
            }
            n++;
            if (n < lanes && end + 1 < last_row)
                continue;
            // The last operations of a row cost a thread the most, so each lane does one row of the batch.
            if (lanes > 1)
                Cuda.SyncWarp(0xFFFFFFFFu);
            if (lane < n)
            {
                int row = end - n + 1 + lane;
                bool row_valid = false;
                float value = 0.0f;
                if (batch[lanes + lane] != 0L)
                {
                    for (int field = 0; field < 11; field++)
                        totals[field] = batch[field * lanes + lane];
                    value = Supprocom.MathBlocks.MathBlockDistanceWindow.Correlation(totals, width);
                    row_valid = float.IsFinite(value);
                }
                if (sibling)
                    boolean_result[row] = row_valid;
                else
                    result[row] = row_valid ? value : fill;
            }
            // Every lane has read the batch before lane 0 writes the next one.
            if (lanes > 1)
                Cuda.SyncWarp(0xFFFFFFFFu);
            n = 0;
        }
    }

    // The Theil-Sen rows first_row .. last_row - 1 of one thread: the first whole window is built from its pairs, and each
    // later row slides it by one. A window of one value has no pair.
    [CudaDevice]
    private static void mathblocks_window_theil_sen_rows(
        float* x,
        float* y,
        int width,
        int first_row,
        int last_row,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result)
    {
        float* held = stackalloc float[Supprocom.MathBlocks.MathBlockTheilSen.FloatState];
        int* tally = stackalloc int[Supprocom.MathBlocks.MathBlockTheilSen.IntState];
        bool begun = false;
        for (int end = first_row; end < last_row; end++)
        {
            bool row_valid = false;
            float value = 0.0f;
            if (width >= 2 && end >= width - 1)
            {
                if (begun)
                    Supprocom.MathBlocks.MathBlockTheilSen.Advance(x, y, end, width, held, tally);
                else
                    Supprocom.MathBlocks.MathBlockTheilSen.Begin(x, y, end, width, held, tally);
                begun = true;
                row_valid = Supprocom.MathBlocks.MathBlockTheilSen.Value(x, y, end, width, held, tally, &value);
            }
            if (sibling)
                boolean_result[end] = row_valid;
            else
                result[end] = row_valid ? value : fill;
        }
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
        float deviation = mathblocks_square_root(variance);
        bool finite = true;
        for (int index = 0; index < count; index++)
            if (!float.IsFinite((values[index] * scale - mean) / deviation))
                finite = false;
        *value = (values[count - 1] * scale - mean) / deviation;
        return finite;
    }

    // Whether a window walks this row: every row when there is no presence.
    [CudaDevice]
    private static bool mathblocks_window_includes([CudaReadOnly] int* present, int row)
    {
        return present == null || present[row] != 0;
    }

    // The masked sources whose card form takes its own steps on the present values, not those of the unmasked form: the
    // intercept, slope and covariances of unscaled products, the unscaled weighted forms, and the quadratic variation by
    // change * change.
    [CudaDevice]
    private static bool mathblocks_window_keeps_own(int source)
    {
        return source == 5 || source == 7 || source == 10 || source == 18 || source == 23 || source == 24 || source == 29;
    }

    // Those sources on the count present values of a window (the weights of the weighted forms are b).
    [CudaDevice]
    private static bool mathblocks_window_own_value(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        float* value)
    {
        if (source == 29)
        {
            float total = 0.0f;
            for (int index = 1; index < count; index++)
            {
                float change = MathF.Abs(a[index] - a[index - 1]);
                total += change * change;
            }
            *value = total;
        }
        else if (source == 10 || source == 18)
        {
            float left_mean = mathblocks_compensated_sum(a, count) / count;
            float right_mean = mathblocks_compensated_sum(b, count) / count;
            float sum = 0.0f;
            for (int index = 0; index < count; index++)
                sum += (a[index] - left_mean) * (b[index] - right_mean);
            float population = sum / count;
            *value = source == 10 ? population : population * count / (count - 1.0f);
        }
        else if (source == 23 || source == 24)
        {
            float weight_sum = mathblocks_compensated_sum(b, count);
            float mean = mathblocks_compensated_product_sum(a, b, count) / weight_sum;
            *value = mean;
            if (source == 24)
            {
                float numerator = 0.0f;
                for (int index = 0; index < count; index++)
                {
                    float difference = a[index] - mean;
                    numerator += b[index] * difference * difference;
                }
                *value = numerator / weight_sum;
            }
        }
        else
        {
            float scale = 1.0f;
            float left_mean = mathblocks_statistics_scale_and_sum(a, count, 47, &scale) / count;
            float right_mean = mathblocks_compensated_sum(b, count) / count;
            float left_squares = 0.0f;
            float right_squares = 0.0f;
            float products = mathblocks_statistics_centred_products(
                a, b, count, scale, 1.0f, left_mean, right_mean, &left_squares, &right_squares);
            float slope = products / count / (left_squares / count);
            *value = source == 7 ? slope * scale : right_mean - slope * left_mean;
        }
        return float.IsFinite(*value);
    }

    // The present values of each series packed in order, and before[row], the number of present rows before row, for every
    // row and one more entry at the end. Every thread of the block takes part: each counts the present rows of its share,
    // the counts are added up between two barriers, and each writes its share. packed holds count values for each series,
    // then the count + 1 entries of before and the counts of up to 128 threads. path.longest-true-run packs its flags.
    [CudaDevice]
    private static void mathblocks_window_pack(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        [CudaReadOnly] int* present,
        int count,
        float* packed,
        int* before,
        int lane,
        int lanes)
    {
        int* counts = before + count + 1;
        int packers = lanes < 128 ? lanes : 128;
        int share = (int)(((long)count + packers - 1) / packers);
        long begin = (long)lane * share;
        int first = begin < count ? (int)begin : count;
        int last = count - first < share ? count : first + share;
        int held = 0;
        for (int row = first; row < last; row++)
            held += present[row] != 0 ? 1 : 0;
        if (lane < packers)
            counts[lane] = held;
        Cuda.SyncThreads();
        int at = 0;
        for (int other = 0; other < lane && other < packers; other++)
            at += counts[other];
        for (int row = first; row < last; row++)
        {
            before[row] = at;
            if (present[row] == 0)
                continue;
            if (source == 25)
                ((CudaInt32*)packed)[at] = ((CudaInt32*)a)[row];
            else
                packed[at] = a[row];
            if (b != null)
                packed[count + at] = b[row];
            at++;
        }
        if (first < count && last == count)
            before[count] = at;
        Cuda.SyncThreads();
    }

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

    // Evaluates the source on one window of count rows: a and b are the series windows (b is null for a single
    // series), flags is the Boolean series window of path.longest-true-run, and the parameters are the source's
    // scalar inputs. The validity rules are those of the source's dispatcher case. Returns whether the result is
    // valid; value holds the result.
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
            case 17:
                *value = mathblocks_root_mean_square(a, count);
                break;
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
            case 29:
                return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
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
            case 45:
                *value = mathblocks_compensated_absolute_sum(a, count);
                break;
            case 46:
                *value = mathblocks_l2_norm(a, count);
                break;
            case 49:
            case 50:
                return mathblocks_vector_arg_extreme_value(a, count, source == 49, value);
            case 52:
                return mathblocks_window_standardize_last(a, count, value);
            default:
                return false;
        }
        return float.IsFinite(*value);
    }

    // The window-accurate sources (53 sum, 54 mean, 55 population variance, 56 sample variance, 57 population standard
    // deviation, 58 sample standard deviation): the shared core MathBlockWindowAccurateSegment, which CoreCLR runs too.
    // Each segment of width rows is cut into one range of rows for every thread the launch has for it (one when there are
    // fewer threads than segments), at most one for every chunk of the segment; a range after the first starts at a
    // multiple of the chunk minus 1. A thread takes the ranges thread, thread + threads, ...; the core writes their
    // values (NaN for a row that is not computed).
    [CudaDevice]
    private static void mathblocks_window_accurate_rows(
        int source,
        float* x,
        int count,
        int width,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        float* scratch,
        int stride,
        int thread,
        int threads,
        MathBlockSlot* output)
    {
        bool sample = source == 56 || source == 58;
        bool deviation = source >= 57;
        int kind = source == 53
            ? Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Sum
            : (source == 54
                ? Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Mean
                : Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Moment);
        int divisor = sample ? width - 1 : width;
        int chunk = Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Chunk(width);
        int chunks = (width - 1) / chunk + 1;
        long segments = ((long)count + width - 1) / width;
        long wanted = threads / segments;
        int parts = wanted < 1 ? 1 : (wanted < chunks ? (int)wanted : chunks);
        // The rows of one range, in whole chunks; the last range takes the rest of the segment.
        int step = (chunks + parts - 1) / parts * chunk;
        for (long item = thread; item < segments * parts; item += threads)
        {
            long segment = item / parts;
            int part = (int)(item % parts);
            int segment_begin = (int)(segment * width);
            int length = count - segment_begin < width ? count - segment_begin : width;
            int from = part == 0 ? 0 : part * step - 1;
            int to = part == parts - 1 || (part + 1) * step - 1 > length ? length : (part + 1) * step - 1;
            if (from >= to)
                continue;
            Supprocom.MathBlocks.MathBlockWindowAccurateSegment.Run(
                x, count, width, (int)segment, from, to, kind, divisor, scratch, stride, result + segment_begin);
            int begin = segment_begin + from;
            int end = segment_begin + to;
            for (int row = begin; row < end; row++)
            {
                float value = result[row];
                if (deviation)
                    value = mathblocks_square_root(value);
                bool computed = float.IsFinite(value);
                if (sibling)
                    boolean_result[row] = computed;
                else
                    result[row] = computed ? value : fill;
            }
            mathblocks_window_clear_owned(x, begin, end, output);
        }
    }

    // The order-statistic sources (3 interquartile range, 8 median absolute deviation, 15 pseudomedian, 47 median, 48 quantile, 51 rank). A block
    // takes the window ends in groups: the group's values (its rows and the width - 1 before them) are sorted once by all its
    // threads, and each thread slides the window over its run of the group's rows as a set of ranks (MathBlockRankSet,
    // MathBlockOrderStatistic, the core CoreCLR runs too). Their masked forms are the same rows: only present
    // values enter the set.
    [CudaDevice]
    private static bool mathblocks_window_is_order(int source)
    {
        return source == 3 || source == 8 || source == 15 || source == 47 || source == 48 || source == 51;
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
        ulong* local_keys = stackalloc ulong[18];
        int local_count = stop - begin;
        if (local_count <= 18)
        {
            for (int index = 0; index < local_count; index++)
            {
                ulong key = Supprocom.MathBlocks.MathBlockOrderStatistic.Key(group[begin + index], begin + index);
                int insert = index;
                while (insert > 0 && local_keys[insert - 1] > key)
                {
                    local_keys[insert] = local_keys[insert - 1];
                    insert--;
                }
                local_keys[insert] = key;
            }
            for (int index = 0; index < local_count; index++)
                from[begin + index] = local_keys[index];
        }
        else
        {
            for (int position = begin; position < stop; position++)
                from[position] = Supprocom.MathBlocks.MathBlockOrderStatistic.Key(group[position], position);
            mathblocks_window_key_sort(from + begin, local_count);
        }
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
        int* present,
        int missing,
        MathBlockSlot* output)
    {
        int kind = source == 3 ? 1 : (source == 8 ? 2 : (source == 15 ? 3 : (source == 51 ? 4 : 0)));
        bool computable = source == 3 || source == 8 || source == 15 || source == 51 || !(probability < 0.0f || probability > 1.0f);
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
        long group_rows = Supprocom.MathBlocks.MathBlockOrderStatistic.GroupRows(width, lanes);
        long ends = (long)count - width + 1;
        // A grid with more blocks than groups takes smaller groups, one each, down to four widths.
        long fair_rows = (ends + blocks - 1) / blocks;
        long least_rows = 4L * width;
        if (fair_rows < group_rows)
            group_rows = fair_rows > least_rows ? fair_rows : (least_rows < group_rows ? least_rows : group_rows);
        ulong* local_words = stackalloc ulong[18];
        // MathBlockOrderStatistic.Cursors, as a literal: the translated array takes its length from the source text.
        int* cursor = stackalloc int[6];
        bool need_counts = kind == 3 || kind == 4 || first_maximum;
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
            byte* set = pool + (int)(8L * size + lane * Supprocom.MathBlocks.MathBlockOrderStatistic.SetBytes(size));
            int word_count = (size + 63) / 64;
            ulong* words = word_count <= 18 ? local_words : (ulong*)set;
            int* counts = need_counts ? (int*)((ulong*)set + word_count) : null;
            Supprocom.MathBlocks.MathBlockRankSet.Clear(words, counts, size);
            // A masked form's set holds the present values only, so members changes from row to row; without a presence
            // series every value is present.
            int start = (int)first;
            int members = 0;
            for (int position = begin; position < begin + width - 1; position++)
            {
                if (present == null || present[start + position] != 0)
                {
                    Supprocom.MathBlocks.MathBlockRankSet.Add(words, counts, size, rank[position]);
                    members++;
                }
            }
            // The cursors are placed at the thread's first computed row and follow every change of the set from then on.
            bool started = false;
            for (int index = begin; index < stop; index++)
            {
                bool here = present == null || present[start + index + width - 1] != 0;
                if (here)
                {
                    Supprocom.MathBlocks.MathBlockRankSet.Add(words, counts, size, rank[index + width - 1]);
                    members++;
                    if (started)
                        Supprocom.MathBlocks.MathBlockOrderStatistic.Track(cursor, rank[index + width - 1], 1);
                }
                long row = first + offset + index;
                bool computed = false;
                float value = 0.0f;
                // A probability outside [0, 1] places no member.
                bool admissible = computable &&
                    Supprocom.MathBlocks.MathBlockMaskedGather.IsAdmissible(here, width, members, missing);
                if (admissible && kind == 4)
                {
                    value = Supprocom.MathBlocks.MathBlockOrderStatistic.LastRank(
                        words, counts, size, sorted, rank[index + width - 1]);
                    computed = float.IsFinite(value);
                }
                else if (admissible)
                {
                    if (!started)
                        Supprocom.MathBlocks.MathBlockOrderStatistic.Start(
                            kind, words, counts, size, members, probability, cursor);
                    started = true;
                    value = first_maximum
                        ? Supprocom.MathBlocks.MathBlockOrderStatistic.FirstMaximum(words, counts, size, sorted, members)
                        : Supprocom.MathBlocks.MathBlockOrderStatistic.Value(
                            kind, words, counts, size, sorted, members, probability, cursor);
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
                if (present == null || present[start + index] != 0)
                {
                    Supprocom.MathBlocks.MathBlockRankSet.Remove(words, counts, size, rank[index]);
                    members--;
                    if (started)
                        Supprocom.MathBlocks.MathBlockOrderStatistic.Track(cursor, rank[index], -1);
                }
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
            null,
            0,
            output);
    }

    // The sources whose per-value work (a logarithm or a power) depends only on the value: raw moment (16), power
    // variation (28), the Shannon (35), Renyi (36), Tsallis (37) and binary Shannon (39) entropies and the geometric
    // mean (44). The block computes each value's term once into its scratch and the rows add the stored terms in the
    // order of the source. A value outside the source's domain gets a NaN term, which makes its rows invalid.
    [CudaDevice]
    private static bool mathblocks_window_has_terms(int source)
    {
        return source == 16 || source == 28 || (source >= 35 && source <= 39) || source == 44;
    }

    // An absent row's term is 0. The term of power variation is the change from the previous present row, looked for in
    // the width - 1 rows before: a row with none there is the first present row of every window that holds it.
    [CudaDevice]
    private static float mathblocks_window_term(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] int* present,
        int width,
        int row,
        float order)
    {
        if (!mathblocks_window_includes(present, row))
            return 0.0f;
        float current = a[row];
        if (source == 16)
            return mathblocks_power(current, order);
        if (source == 28)
        {
            int previous = row - 1;
            while (previous >= 0 && previous > row - width && !mathblocks_window_includes(present, previous))
                previous--;
            if (previous < 0 || !mathblocks_window_includes(present, previous))
                return 0.0f;
            return mathblocks_power(MathF.Abs(current - a[previous]), order);
        }
        if (source == 44)
        {
            float logarithm = mathblocks_natural_logarithm(current);
            return float.IsFinite(logarithm) ? logarithm : BitConverter.Int32BitsToSingle(0x7fc00000);
        }
        if (current < 0.0f)
            return BitConverter.Int32BitsToSingle(0x7fc00000);
        if (source == 38)
            return current * current;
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
        int* present,
        int count,
        int width,
        int missing,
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
                    terms[row - low] = mathblocks_window_term(source, a, present, width, row, order);
            Cuda.SyncThreads();
            for (int end = tile_first + lane; end < tile_end; end += lanes)
            {
                bool row_valid = false;
                float value = 0.0f;
                if (end >= width - 1 && order_valid)
                {
                    int start = end - width + 1;
                    float* window = terms + (start - low);
                    int* held = present == null ? null : present + start;
                    int rows = width;
                    if (held != null)
                    {
                        rows = 0;
                        for (int index = 0; index < width; index++)
                            rows += held[index] != 0 ? 1 : 0;
                    }
                    bool distribution = source >= 35 && source <= 39;
                    if (mathblocks_window_includes(present, end) && width - rows <= missing)
                    {
                        if (distribution)
                        {
                            float prob_sum = 0.0f;
                            float prob_corr = 0.0f;
                            float term_sum = 0.0f;
                            float term_corr = 0.0f;
                            bool entropy_form = source == 35 || source == 39 || ((source == 36 || source == 37) && order == 1.0f);
                            bool compensated_term = source == 38;
                            for (int index = 0; index < width; index++)
                            {
                                if (mathblocks_window_includes(held, index))
                                {
                                    float probability = a[start + index];
                                    float prob_next = prob_sum + probability;
                                    prob_corr += MathF.Abs(prob_sum) >= MathF.Abs(probability)
                                        ? prob_sum - prob_next + probability
                                        : probability - prob_next + prob_sum;
                                    prob_sum = prob_next;

                                    float term = window[index];
                                    if (compensated_term)
                                    {
                                        float term_next = term_sum + term;
                                        term_corr += MathF.Abs(term_sum) >= MathF.Abs(term)
                                            ? term_sum - term_next + term
                                            : term - term_next + term_sum;
                                        term_sum = term_next;
                                    }
                                    else if (entropy_form)
                                    {
                                        term_sum -= term;
                                    }
                                    else
                                    {
                                        term_sum += term;
                                    }
                                }
                            }
                            if (MathF.Abs((prob_sum + prob_corr) - 1.0f) <= 1e-5f)
                            {
                                if (compensated_term)
                                    value = 1.0f - (term_sum + term_corr);
                                else if (entropy_form)
                                    value = source == 39 ? term_sum / 0.693147182f : term_sum;
                                else if (source == 36)
                                    value = mathblocks_natural_logarithm(term_sum) / (1.0f - order);
                                else
                                    value = (1.0f - term_sum) / (order - 1.0f);
                                row_valid = float.IsFinite(value);
                            }
                        }
                        else if (source == 44)
                        {
                            value = mathblocks_exponential(mathblocks_compensated_sum(window, width) / rows);
                            row_valid = float.IsFinite(value);
                        }
                        else
                        {
                            // Power variation adds the changes between the present rows of the window: the term of
                            // the first of them reaches outside it.
                            int first_term = 0;
                            if (source == 28)
                            {
                                while (!mathblocks_window_includes(held, first_term))
                                    first_term++;
                                first_term++;
                            }
                            float sum = 0.0f;
                            for (int index = first_term; index < width; index++)
                                sum += window[index];
                            value = source == 16 ? sum / rows : sum;
                            row_valid = float.IsFinite(value);
                        }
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

    // The pairs that row t adds and row t - width takes away: window.statistics.kendall-tau-b (source 4: concordant minus
    // discordant, then the ties in x and in y) and window.path.recurrence-rate (source 30:
    // the pairs within the radius). Rows before first are not there yet.
    [CudaDevice]
    private static void mathblocks_window_pair_change(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int width,
        float radius,
        int first,
        int row,
        int* change,
        int* left_ties,
        int* right_ties)
    {
        int sum = 0;
        int ties_a = 0;
        int ties_b = 0;
        int added = row - first < width - 1 ? row - first : width - 1;
        int leaving = row - width;
        int removed = leaving >= first ? width - 1 : 0;
        if (source == 30)
        {
            float x = a[row];
            for (int distance = 1; distance <= added; distance++)
                sum += MathF.Abs(x - a[row - distance]) <= radius ? 1 : 0;
            if (removed > 0)
            {
                float old = a[leaving];
                for (int distance = 1; distance <= removed; distance++)
                    sum -= MathF.Abs(old - a[leaving + distance]) <= radius ? 1 : 0;
            }
        }
        else
        {
            float x = a[row];
            float y = b[row];
            for (int distance = 1; distance <= added; distance++)
            {
                float other_x = a[row - distance];
                float other_y = b[row - distance];
                sum += ((x > other_x ? 1 : 0) - (x < other_x ? 1 : 0)) * ((y > other_y ? 1 : 0) - (y < other_y ? 1 : 0));
                ties_a += x == other_x ? 1 : 0;
                ties_b += y == other_y ? 1 : 0;
            }
            if (removed > 0)
            {
                float old_x = a[leaving];
                float old_y = b[leaving];
                for (int distance = 1; distance <= removed; distance++)
                {
                    float other_x = a[leaving + distance];
                    float other_y = b[leaving + distance];
                    sum -= ((old_x > other_x ? 1 : 0) - (old_x < other_x ? 1 : 0)) * ((old_y > other_y ? 1 : 0) - (old_y < other_y ? 1 : 0));
                    ties_a -= old_x == other_x ? 1 : 0;
                    ties_b -= old_y == other_y ? 1 : 0;
                }
            }
        }
        *change = sum;
        *left_ties = ties_a;
        *right_ties = ties_b;
    }

    // Each block owns one run of consecutive rows and takes it in tiles of one row per thread. The threads find their rows' changes
    // of the counts at once, a scan through the block's shared scratch (2 * counters 64-bit numbers per thread) makes them the changes
    // since the tile's start, and each thread adds that to the counts it holds. The run starts width - 1 rows before its first
    // written row, with no row taking pairs away until the window is full, so no window is counted from scratch.
    [CudaDevice]
    private static void mathblocks_window_pair_count_rows(
        int source,
        [CudaReadOnly] float* a,
        [CudaReadOnly] float* b,
        int count,
        int width,
        float radius,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        float* shared_scratch,
        int thread,
        int threads,
        MathBlockSlot* output)
    {
        int lanes = (int)Cuda.BlockDim.X;
        int lane = thread % lanes;
        int block = thread / lanes;
        int blocks = threads / lanes;
        long rows_per_block = ((long)count + blocks - 1) / blocks;
        long first_row = block * rows_per_block;
        if (first_row >= count)
            return;
        long last_row = count - first_row < rows_per_block ? count : first_row + rows_per_block;
        int begin = (int)first_row - (width - 1);
        if (begin < 0)
            begin = 0;
        int counters = source == 30 ? 1 : 3;
        long* shared = (long*)shared_scratch;
        long total = 0;
        long total_a = 0;
        long total_b = 0;
        long pairs = (long)width * (width - 1) / 2;
        bool finite = true;
        for (int tile = begin; tile < (int)last_row; tile += lanes)
        {
            int row = tile + lane;
            int change = 0;
            int change_a = 0;
            int change_b = 0;
            if (row < (int)last_row)
                mathblocks_window_pair_change(source, a, b, width, radius, begin, row, &change, &change_a, &change_b);
            long* from = shared;
            long* to = shared + counters * lanes;
            from[lane] = change;
            if (counters == 3)
            {
                from[lanes + lane] = change_a;
                from[2 * lanes + lane] = change_b;
            }
            Cuda.SyncThreads();
            for (int offset = 1; offset < lanes; offset *= 2)
            {
                for (int counter = 0; counter < counters; counter++)
                {
                    long sum = from[counter * lanes + lane];
                    if (lane >= offset)
                        sum += from[counter * lanes + lane - offset];
                    to[counter * lanes + lane] = sum;
                }
                Cuda.SyncThreads();
                long* swap = from;
                from = to;
                to = swap;
            }
            long here = total + from[lane];
            long here_a = 0;
            long here_b = 0;
            total += from[lanes - 1];
            if (counters == 3)
            {
                here_a = total_a + from[lanes + lane];
                here_b = total_b + from[2 * lanes + lane];
                total_a += from[2 * lanes - 1];
                total_b += from[3 * lanes - 1];
            }
            // The next tile writes the scratch these totals were read from.
            Cuda.SyncThreads();
            if (row < (int)first_row || row >= (int)last_row)
                continue;
            finite = finite && float.IsFinite(a[row]) && (b == null || float.IsFinite(b[row]));
            bool computed = false;
            float value = 0.0f;
            if (row >= width - 1)
            {
                if (source == 30)
                {
                    computed = radius >= 0.0f;
                    value = (float)(width + 2 * here) / (float)((long)width * width);
                }
                else
                {
                    value = (float)here / mathblocks_square_root((float)(pairs - here_b) * (float)(pairs - here_a));
                    computed = float.IsFinite(value);
                }
            }
            if (sibling)
                boolean_result[row] = computed;
            else
                result[row] = computed ? value : fill;
        }
        if (!finite)
            Cuda.AtomicExchange(ref output->valid, 0);
    }

    // All rows of window.statistics.spearman-correlation (source 21); every thread of the block takes part, one window end each.
    // A block takes a group of lanes window ends at a time, sorts the group of each series and builds the bit rows of its members
    // (MathBlockRankCounts), as many at a time as the scratch holds. Every thread then walks the members of those that lie in
    // its window, reads their two doubled ranks and sums the products of the centred ranks, rank - (width + 1), in whole numbers.
    [CudaDevice]
    private static void mathblocks_window_spearman_block(
        [CudaReadOnly] float* x,
        [CudaReadOnly] float* y,
        int count,
        int width,
        float fill,
        bool sibling,
        float* result,
        CudaInt32* boolean_result,
        uint* pool,
        long pool_words,
        int lane,
        int lanes,
        int block,
        int blocks,
        MathBlockSlot* output)
    {
        for (int row = block * lanes + lane; row < width - 1; row += blocks * lanes)
        {
            if (sibling)
                boolean_result[row] = false;
            else
                result[row] = fill;
        }
        // The rows before the first window end are no thread's row below.
        if (block == 0 && lane == 0)
        {
            mathblocks_window_clear_owned(x, 0, width - 1, output);
            mathblocks_window_clear_owned(y, 0, width - 1, output);
        }
        long ends = (long)count - width + 1;
        int center = width + 1;
        for (long first = (long)block * lanes; first < ends; first += (long)blocks * lanes)
        {
            int rows = (int)(ends - first < lanes ? ends - first : lanes);
            int size = rows + width - 1;
            int* x_rank = (int*)pool;
            float* x_sorted = (float*)(pool + size);
            // The sort of the second series runs behind the ranks and sorted values of the first.
            int* y_rank = (int*)(pool + 2 * size);
            float* y_sorted = (float*)(pool + 3 * size);
            int* x_order = (int*)(pool + 6 * size);
            int* y_order = x_order + size;
            int stored_words = (int)Supprocom.MathBlocks.MathBlockRankCounts.StoredWords(size);
            int fixed_words = (int)Supprocom.MathBlocks.MathBlockRankCounts.FixedWords(size);
            uint* x_stored = pool + 8 * size;
            uint* y_stored = x_stored + stored_words;
            uint* tables = pool + fixed_words;
            // No thread may still read the previous group when its arrays are written again.
            Cuda.SyncThreads();
            mathblocks_window_group_ranks(x + (int)first, size, (byte*)pool, x_rank, x_sorted, lane, lanes);
            mathblocks_window_group_ranks(y + (int)first, size, (byte*)(pool + 2 * size), y_rank, y_sorted, lane, lanes);
            for (int position = lane; position < size; position += lanes)
            {
                x_order[x_rank[position]] = position;
                y_order[y_rank[position]] = position;
            }
            int words = Supprocom.MathBlocks.MathBlockRankCounts.Words(size);
            int stride = Supprocom.MathBlocks.MathBlockRankCounts.Stride(size);
            for (int at = lane; at < stored_words; at += lanes)
            {
                int word = at % words;
                int bound = at / words * stride;
                x_stored[at] = Supprocom.MathBlocks.MathBlockRankCounts.Below(x_rank, size, word, bound);
                y_stored[at] = Supprocom.MathBlocks.MathBlockRankCounts.Below(y_rank, size, word, bound);
            }
            Cuda.SyncThreads();
            int member_words = (int)Supprocom.MathBlocks.MathBlockRankCounts.MemberWords(size);
            int half_member_words = member_words / 2;
            long held = (pool_words - fixed_words) / member_words;
            int members = held < size ? (int)held : size;
            long xy = 0;
            long xx = 0;
            long yy = 0;
            for (int from = 0; from < size; from += members)
            {
                int stop = size - from < members ? size : from + members;
                for (int member = from + lane; member < stop; member += lanes)
                {
                    uint* table = tables + (member - from) * member_words;
                    Supprocom.MathBlocks.MathBlockRankCounts.Member(x_sorted, x_order, x_stored, size, x_rank[member], table);
                    Supprocom.MathBlocks.MathBlockRankCounts.Member(
                        y_sorted, y_order, y_stored, size, y_rank[member], table + half_member_words);
                }
                Cuda.SyncThreads();
                if (lane < rows)
                {
                    int begin = from > lane ? from : lane;
                    int end = stop < lane + width ? stop : lane + width;
                    for (int member = begin; member < end; member++)
                    {
                        uint* table = tables + (member - from) * member_words;
                        long x_centred = Supprocom.MathBlocks.MathBlockRankCounts.DoubledRank(table, lane, width) - center;
                        long y_centred = Supprocom.MathBlocks.MathBlockRankCounts.DoubledRank(
                            table + half_member_words, lane, width) - center;
                        xy += x_centred * y_centred;
                        xx += x_centred * x_centred;
                        yy += y_centred * y_centred;
                    }
                }
                Cuda.SyncThreads();
            }
            if (lane >= rows)
                continue;
            int row_end = (int)first + width - 1 + lane;
            float covariance = (float)xy * 0.25f / width;
            float left_variance = (float)xx * 0.25f / width;
            float right_variance = (float)yy * 0.25f / width;
            float value = covariance / (mathblocks_square_root(left_variance) * mathblocks_square_root(right_variance));
            bool computed = float.IsFinite(value);
            if (sibling)
                boolean_result[row_end] = computed;
            else
                result[row_end] = computed ? value : fill;
            mathblocks_window_clear_owned(x, row_end, row_end + 1, output);
            mathblocks_window_clear_owned(y, row_end, row_end + 1, output);
        }
    }

    // statistics.pseudomedian of count values in ascending order with zeros held as +0, called from the Statistics unit; the
    // generator declares it ahead of the units.
    [CudaDevice]
    private static float mathblocks_pseudomedian_of_sorted(float* sorted, int count)
    {
        int sample_count = Supprocom.MathBlocks.MathBlockPseudomedian.Count(count);
        float* samples = stackalloc float[Supprocom.MathBlocks.MathBlockPseudomedian.Samples];
        for (int index = 0; index < sample_count; index++)
            samples[index] = sorted[Supprocom.MathBlocks.MathBlockPseudomedian.Rank(index, sample_count, count)];
        return Supprocom.MathBlocks.MathBlockPseudomedian.Value(samples, sample_count, count, sorted, null, 0, count - 1);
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
        bool order = mathblocks_window_is_order(source);
        bool terms = mathblocks_window_has_terms(source);
        // The other masked sources run on the present values, packed once for the launch in one scratch shared by all rows.
        bool packs = masked && !order && !terms;
        long required = 0;
        if (valid)
            required = order
                ? Supprocom.MathBlocks.MathBlockOrderStatistic.ScratchValues(count, width, (int)Cuda.BlockDim.X)
                : (source == 21 && !masked
                    ? Supprocom.MathBlocks.MathBlockRankCounts.ScratchValues(count, width, (int)Cuda.BlockDim.X)
                    : (terms
                        ? width
                        : (packs ? (long)count * (1 + series) + 129 : mathblocks_window_scratch_count(source, width))));
        long capacity = scratch_capacity < 0 ? required : scratch_capacity;
        if (required > capacity || (required > 0 && output->scratch_pointer == 0))
            valid = false;
        if (phase != 2)
            mathblocks_window_publish(output, valid, count, thread);
        if (!valid)
            return;
        float* a = (float*)first->data_pointer;
        float* b = second == null ? null : (float*)second->data_pointer;
        int* present = presence == null ? null : (int*)presence->data_pointer;
        float* packed = (float*)output->scratch_pointer;
        int* before = packs ? (int*)(packed + (long)count * series) : null;
        // The block of the header packs (phase 0 and 1); the rows of a launch in two nodes read what the head wrote.
        if (packs && phase != 2)
            mathblocks_window_pack(source, a, b, present, count, packed, before, thread, threads);
        if (phase == 1)
            return;
        // Every thread reaches this barrier (valid and phase are the same for all of them): the write of valid by
        // thread 0 precedes every clear below. In phase 2 the head node has already completed.
        if (phase == 0)
            Cuda.SyncThreads();

        int missing = (int)missing_value;
        float fill = sibling ? 0.0f : fill_input->scalar_value;
        CudaInt32* flags = (CudaInt32*)first->data_pointer;
        float* result = (float*)output->data_pointer;
        CudaInt32* boolean_result = (CudaInt32*)output->data_pointer;
        float* scratch = (float*)output->scratch_pointer + thread * capacity;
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
                present,
                missing,
                output);
            return;
        }
        if (!masked && source == 21)
        {
            int lanes = (int)Cuda.BlockDim.X;
            int block = thread / lanes;
            mathblocks_window_spearman_block(
                a,
                b,
                count,
                width,
                fill,
                sibling,
                result,
                boolean_result,
                (uint*)output->scratch_pointer + (int)((long)block * lanes * capacity),
                (long)lanes * capacity,
                thread % lanes,
                lanes,
                block,
                threads / lanes,
                output);
            return;
        }
        if (!masked && (source == 4 || source == 30))
        {
            mathblocks_window_pair_count_rows(
                source,
                a,
                b,
                count,
                width,
                source == 30 ? first_parameter->scalar_value : 0.0f,
                fill,
                sibling,
                result,
                boolean_result,
                (float*)output->scratch_pointer + (thread - thread % (int)Cuda.BlockDim.X) * (int)capacity,
                thread,
                threads,
                output);
            return;
        }
        if (terms)
        {
            mathblocks_window_term_rows(
                source,
                a,
                present,
                count,
                width,
                missing,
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
        if (!masked && source == 22)
        {
            // The Theil-Sen slope slides its bracket over consecutive rows: one block of rows per thread.
            long share = ((long)count + threads - 1) / threads;
            long begin = thread * share;
            if (begin >= count)
                return;
            long stop = count - begin < share ? count : begin + share;
            mathblocks_window_theil_sen_rows(
                a, b, width, (int)begin, (int)stop, fill, sibling, result, boolean_result);
            mathblocks_window_clear_owned(a, (int)begin, (int)stop, output);
            mathblocks_window_clear_owned(b, (int)begin, (int)stop, output);
            return;
        }
        if (!masked && source == 2)
        {
            // Distance correlation slides a state over consecutive rows too: one block of rows per warp, whose threads share
            // the window, or per thread when the block size leaves a warp incomplete.
            int lanes = (int)Cuda.BlockDim.X % 32 == 0 ? 32 : 1;
            int lane = thread % lanes;
            int windows = threads / lanes;
            long share = ((long)count + windows - 1) / windows;
            long begin = (thread / lanes) * share;
            if (begin >= count)
                return;
            long stop = count - begin < share ? count : begin + share;
            mathblocks_window_distance_rows(
                a, b, width, (int)begin, (int)stop, fill, sibling, result, boolean_result,
                (uint*)(scratch - (long)lane * capacity), lane, lanes);
            if (lane == 0)
            {
                mathblocks_window_clear_owned(a, (int)begin, (int)stop, output);
                mathblocks_window_clear_owned(b, (int)begin, (int)stop, output);
            }
            return;
        }
        if (!masked && source >= 53)
        {
            mathblocks_window_accurate_rows(
                source,
                a,
                count,
                width,
                fill,
                sibling,
                result,
                boolean_result,
                (float*)output->scratch_pointer + thread,
                threads,
                thread,
                threads,
                output);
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
                // A masked window is the present values of its slots, packed from before[start] on.
                int from = masked ? before[start] : start;
                int rows = masked ? before[end + 1] - from : width;
                if (!masked || (present[end] != 0 && width - rows <= missing))
                {
                    float* window_a = (packs ? packed : a) + from;
                    float* window_b = b == null ? window_a : (packs ? packed + count : b) + from;
                    CudaInt32* window_flags = (packs ? (CudaInt32*)packed : flags) + from;
                    row_valid = masked && mathblocks_window_keeps_own(source)
                        ? mathblocks_window_own_value(source, window_a, window_b, rows, &value)
                        : mathblocks_window_value(
                            source,
                            window_a,
                            window_b,
                            window_flags,
                            rows,
                            first_parameter,
                            second_parameter,
                            scratch,
                            &value);
                    // A position (vector.arg-maximum and arg-minimum) is a slot of the window: that of the present value
                    // found, the last slot with at most from + value present rows before it.
                    if (row_valid && masked && (source == 49 || source == 50))
                    {
                        int found = from + (int)value;
                        int low = start;
                        int high = end;
                        while (low < high)
                        {
                            int middle = low + (high - low) / 2;
                            if (before[middle + 1] > found)
                                high = middle;
                            else
                                low = middle + 1;
                        }
                        value = (float)(low - start);
                    }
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
