#ifndef CSHARP2CUDA_INTEGER_SEMANTICS_0_1
#define CSHARP2CUDA_INTEGER_SEMANTICS_0_1
static_assert(sizeof(int) == 4, "CSharp2CUDA requires a 32-bit CUDA int.");
static_assert(sizeof(long long) == 8, "CSharp2CUDA requires a 64-bit CUDA long long.");

static __device__ __forceinline__ int csharp2cuda_i32_from_bits(unsigned int bits)
{
    return bits <= 0x7fffffffu ? (int)bits : -1 - (int)(~bits);
}

static __device__ __forceinline__ long long csharp2cuda_i64_from_bits(unsigned long long bits)
{
    return bits <= 0x7fffffffffffffffull ? (long long)bits : -1LL - (long long)(~bits);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_add(T* pointer, int offset)
{
    unsigned long long address = (unsigned long long)pointer;
    unsigned long long displacement =
        (unsigned long long)(long long)offset * (unsigned long long)sizeof(T);
    return (T*)(address + displacement);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_add_reverse(int offset, T* pointer)
{
    return csharp2cuda_pointer_add(pointer, offset);
}

static __device__ __forceinline__ double csharp2cuda_f64_maximum(double left, double right)
{
    if (left != right)
    {
        if (!isnan(left))
            return right < left ? left : right;
        return left;
    }
    return signbit(right) ? left : right;
}

static __device__ __forceinline__ double csharp2cuda_f64_minimum(double left, double right)
{
    if (left != right)
    {
        if (!isnan(left))
            return left < right ? left : right;
        return left;
    }
    return signbit(left) ? left : right;
}

static __device__ __forceinline__ int csharp2cuda_i32_add(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left + (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_sub(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left - (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_mul(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left * (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_div(int left, int right)
{
    if (right == 0 || (left == (-2147483647 - 1) && right == -1))
    {
        __trap();
        return 0;
    }
    return left / right;
}

static __device__ __forceinline__ int csharp2cuda_i32_rem(int left, int right)
{
    if (right == 0)
    {
        __trap();
        return 0;
    }
    if (left == (-2147483647 - 1) && right == -1)
        return 0;
    return left % right;
}

static __device__ __forceinline__ int csharp2cuda_i32_and(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left & (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_or(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left | (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_xor(int left, int right)
{
    return csharp2cuda_i32_from_bits((unsigned int)left ^ (unsigned int)right);
}

static __device__ __forceinline__ int csharp2cuda_i32_not(int value)
{
    return csharp2cuda_i32_from_bits(~(unsigned int)value);
}

static __device__ __forceinline__ int csharp2cuda_i32_neg(int value)
{
    return csharp2cuda_i32_from_bits(0u - (unsigned int)value);
}

static __device__ __forceinline__ int csharp2cuda_i32_shl(int value, int count)
{
    unsigned int shift = (unsigned int)count & 31u;
    return csharp2cuda_i32_from_bits((unsigned int)value << shift);
}

static __device__ __forceinline__ int csharp2cuda_i32_shr(int value, int count)
{
    unsigned int shift = (unsigned int)count & 31u;
    if (shift == 0u)
        return value;
    unsigned int bits = (unsigned int)value >> shift;
    if (value < 0)
        bits |= ~0u << (32u - shift);
    return csharp2cuda_i32_from_bits(bits);
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_div(unsigned int left, unsigned int right)
{
    if (right == 0u)
    {
        __trap();
        return 0u;
    }
    return left / right;
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_rem(unsigned int left, unsigned int right)
{
    if (right == 0u)
    {
        __trap();
        return 0u;
    }
    return left % right;
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_shl(unsigned int value, int count)
{
    return value << ((unsigned int)count & 31u);
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_shr(unsigned int value, int count)
{
    return value >> ((unsigned int)count & 31u);
}

static __device__ __forceinline__ long long csharp2cuda_i64_add(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left + (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_sub(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left - (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_mul(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left * (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_div(long long left, long long right)
{
    if (right == 0LL ||
        (left == (-9223372036854775807LL - 1LL) && right == -1LL))
    {
        __trap();
        return 0LL;
    }
    return left / right;
}

static __device__ __forceinline__ long long csharp2cuda_i64_rem(long long left, long long right)
{
    if (right == 0LL)
    {
        __trap();
        return 0LL;
    }
    if (left == (-9223372036854775807LL - 1LL) && right == -1LL)
        return 0LL;
    return left % right;
}

static __device__ __forceinline__ long long csharp2cuda_i64_and(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left & (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_or(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left | (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_xor(long long left, long long right)
{
    return csharp2cuda_i64_from_bits((unsigned long long)left ^ (unsigned long long)right);
}

static __device__ __forceinline__ long long csharp2cuda_i64_not(long long value)
{
    return csharp2cuda_i64_from_bits(~(unsigned long long)value);
}

static __device__ __forceinline__ long long csharp2cuda_i64_neg(long long value)
{
    return csharp2cuda_i64_from_bits(0ull - (unsigned long long)value);
}

static __device__ __forceinline__ long long csharp2cuda_i64_shl(long long value, int count)
{
    unsigned int shift = (unsigned int)count & 63u;
    return csharp2cuda_i64_from_bits((unsigned long long)value << shift);
}

static __device__ __forceinline__ long long csharp2cuda_i64_shr(long long value, int count)
{
    unsigned int shift = (unsigned int)count & 63u;
    if (shift == 0u)
        return value;
    unsigned long long bits = (unsigned long long)value >> shift;
    if (value < 0LL)
        bits |= ~0ull << (64u - shift);
    return csharp2cuda_i64_from_bits(bits);
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_div(unsigned long long left, unsigned long long right)
{
    if (right == 0ull)
    {
        __trap();
        return 0ull;
    }
    return left / right;
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_rem(unsigned long long left, unsigned long long right)
{
    if (right == 0ull)
    {
        __trap();
        return 0ull;
    }
    return left % right;
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_shl(unsigned long long value, int count)
{
    return value << ((unsigned int)count & 63u);
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_shr(unsigned long long value, int count)
{
    return value >> ((unsigned int)count & 63u);
}

static __device__ __forceinline__ int csharp2cuda_i32_add_assign(int& target, int value) { return target = csharp2cuda_i32_add(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_sub_assign(int& target, int value) { return target = csharp2cuda_i32_sub(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_mul_assign(int& target, int value) { return target = csharp2cuda_i32_mul(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_div_assign(int& target, int value) { return target = csharp2cuda_i32_div(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_rem_assign(int& target, int value) { return target = csharp2cuda_i32_rem(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_and_assign(int& target, int value) { return target = csharp2cuda_i32_and(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_or_assign(int& target, int value) { return target = csharp2cuda_i32_or(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_xor_assign(int& target, int value) { return target = csharp2cuda_i32_xor(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_shl_assign(int& target, int value) { return target = csharp2cuda_i32_shl(target, value); }
static __device__ __forceinline__ int csharp2cuda_i32_shr_assign(int& target, int value) { return target = csharp2cuda_i32_shr(target, value); }

static __device__ __forceinline__ long long csharp2cuda_i64_add_assign(long long& target, long long value) { return target = csharp2cuda_i64_add(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_sub_assign(long long& target, long long value) { return target = csharp2cuda_i64_sub(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_mul_assign(long long& target, long long value) { return target = csharp2cuda_i64_mul(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_div_assign(long long& target, long long value) { return target = csharp2cuda_i64_div(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_rem_assign(long long& target, long long value) { return target = csharp2cuda_i64_rem(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_and_assign(long long& target, long long value) { return target = csharp2cuda_i64_and(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_or_assign(long long& target, long long value) { return target = csharp2cuda_i64_or(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_xor_assign(long long& target, long long value) { return target = csharp2cuda_i64_xor(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_shl_assign(long long& target, int value) { return target = csharp2cuda_i64_shl(target, value); }
static __device__ __forceinline__ long long csharp2cuda_i64_shr_assign(long long& target, int value) { return target = csharp2cuda_i64_shr(target, value); }

static __device__ __forceinline__ unsigned int csharp2cuda_u32_div_assign(unsigned int& target, unsigned int value) { return target = csharp2cuda_u32_div(target, value); }
static __device__ __forceinline__ unsigned int csharp2cuda_u32_rem_assign(unsigned int& target, unsigned int value) { return target = csharp2cuda_u32_rem(target, value); }
static __device__ __forceinline__ unsigned int csharp2cuda_u32_shl_assign(unsigned int& target, int value) { return target = csharp2cuda_u32_shl(target, value); }
static __device__ __forceinline__ unsigned int csharp2cuda_u32_shr_assign(unsigned int& target, int value) { return target = csharp2cuda_u32_shr(target, value); }

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_div_assign(unsigned long long& target, unsigned long long value) { return target = csharp2cuda_u64_div(target, value); }
static __device__ __forceinline__ unsigned long long csharp2cuda_u64_rem_assign(unsigned long long& target, unsigned long long value) { return target = csharp2cuda_u64_rem(target, value); }
static __device__ __forceinline__ unsigned long long csharp2cuda_u64_shl_assign(unsigned long long& target, int value) { return target = csharp2cuda_u64_shl(target, value); }
static __device__ __forceinline__ unsigned long long csharp2cuda_u64_shr_assign(unsigned long long& target, int value) { return target = csharp2cuda_u64_shr(target, value); }

static __device__ __forceinline__ int csharp2cuda_i32_pre_increment(int& target) { return target = csharp2cuda_i32_add(target, 1); }
static __device__ __forceinline__ int csharp2cuda_i32_post_increment(int& target) { int result = target; target = csharp2cuda_i32_add(target, 1); return result; }
static __device__ __forceinline__ int csharp2cuda_i32_pre_decrement(int& target) { return target = csharp2cuda_i32_sub(target, 1); }
static __device__ __forceinline__ int csharp2cuda_i32_post_decrement(int& target) { int result = target; target = csharp2cuda_i32_sub(target, 1); return result; }
static __device__ __forceinline__ long long csharp2cuda_i64_pre_increment(long long& target) { return target = csharp2cuda_i64_add(target, 1LL); }
static __device__ __forceinline__ long long csharp2cuda_i64_post_increment(long long& target) { long long result = target; target = csharp2cuda_i64_add(target, 1LL); return result; }
static __device__ __forceinline__ long long csharp2cuda_i64_pre_decrement(long long& target) { return target = csharp2cuda_i64_sub(target, 1LL); }
static __device__ __forceinline__ long long csharp2cuda_i64_post_decrement(long long& target) { long long result = target; target = csharp2cuda_i64_sub(target, 1LL); return result; }
#endif

__device__ double mathblocks_minimum(double first, double second);
__device__ double mathblocks_maximum(double first, double second);
__device__ bool mathblocks_nonnegative_integer(double value, int* result);
__device__ double mathblocks_compensated_sum(const double* values, int count);
__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count);
__device__ double mathblocks_compensated_absolute_sum(const double* values, int count);
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count);
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    double* scratch);
__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability);
__device__ void mathblocks_vector_dispatch(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

__device__ double mathblocks_minimum(double first, double second)
{
    if (first < second)
        return first;
    if (second < first)
        return second;
    if (first == 0.0)
        return signbit(first) ? first : second;
    return first;
}

__device__ double mathblocks_maximum(double first, double second)
{
    if (first > second)
        return first;
    if (second > first)
        return second;
    if (first == 0.0)
        return signbit(first) ? second : first;
    return first;
}

__device__ bool mathblocks_nonnegative_integer(double value, int* result)
{
    if (value < 0.0 || value > 2147483647.0 || value != trunc(value))
        return false;
    *result = (int)value;
    return true;
}

__device__ double mathblocks_compensated_sum(const double* values, int count)
{
    double sum = 0.0;
    double correction = 0.0;
    for (int index = 0; index < count; csharp2cuda_i32_post_increment(index))
    {
        double value = values[index];
        double next = sum + value;
        correction += fabs(sum) >= fabs(value)
            ? sum - next + value
            : value - next + sum;
        sum = next;
    }
    return sum + correction;
}

__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count)
{
    double sum = 0.0;
    double correction = 0.0;
    for (int index = 0; index < count; csharp2cuda_i32_post_increment(index))
    {
        double value = first[index] * second[index];
        double next = sum + value;
        correction += fabs(sum) >= fabs(value)
            ? sum - next + value
            : value - next + sum;
        sum = next;
    }
    return sum + correction;
}

__device__ double mathblocks_compensated_absolute_sum(const double* values, int count)
{
    double sum = 0.0;
    double correction = 0.0;
    for (int index = 0; index < count; csharp2cuda_i32_post_increment(index))
    {
        double value = fabs(values[index]);
        double next = sum + value;
        correction += fabs(sum) >= fabs(value)
            ? sum - next + value
            : value - next + sum;
        sum = next;
    }
    return sum + correction;
}

__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
{
    return count >= (long long)(0) && count <= (long long)(output->capacity);
}

__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count)
{
    bool fits = mathblocks_result_fits(output, count);
    if (threadIdx.x == 0)
    {
        output->rows = count;
        output->columns = 0;
        output->count = count;
        if (!fits)
            output->valid = 0;
    }
    return fits;
}

__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    double* scratch)
{
    const double* source = (double*)input->data_pointer;
    for (int index = 0; index < input->count; csharp2cuda_i32_post_increment(index))
    {
        double value = source[index];
        int position = index;
        while (position > 0 && scratch[csharp2cuda_i32_sub(position, 1)] > value)
        {
            scratch[position] = scratch[csharp2cuda_i32_sub(position, 1)];
            csharp2cuda_i32_post_decrement(position);
        }
        scratch[position] = value;
    }
}

__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability)
{
    // The result is a scalar: the sorted copy goes into the scratch, never into the output payload.
    double* scratch = (double*)output->scratch_pointer;
    mathblocks_copy_and_sort(input, scratch);
    if (input->count == 1)
        return scratch[0];
    double position = probability * (csharp2cuda_i32_sub(input->count, 1));
    int lower = (int)floor(position);
    int upper = (int)ceil(position);
    double weight = position - lower;
    return scratch[lower] * (1.0 - weight) + scratch[upper] * weight;
}

__device__ void mathblocks_vector_dispatch(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
{
    int thread = (int)threadIdx.x;
    const MathBlockSlot* first = input_count > 0 ? inputs[0] : nullptr;
    const MathBlockSlot* second = input_count > 1 ? inputs[1] : nullptr;
    const MathBlockSlot* third = input_count > 2 ? inputs[2] : nullptr;

    if (thread == 0)
    {
        output->scalar_value = 0.0;
        output->boolean_value = 0;
        output->rows = 0;
        output->columns = 0;
        output->count = 0;
        output->valid = first == nullptr || first->valid;
        if (second != nullptr)
            output->valid = output->valid && second->valid;
        if (third != nullptr)
            output->valid = output->valid && third->valid;
    }
    __syncthreads();
    if (!output->valid)
        return;

    const double* a = first == nullptr ? nullptr : (double*)first->data_pointer;
    const double* b = second == nullptr ? nullptr : (double*)second->data_pointer;
    const double* c = third == nullptr ? nullptr : (double*)third->data_pointer;
    const int* boolean_a = first == nullptr ? nullptr : (int*)first->data_pointer;
    const int* boolean_b = second == nullptr ? nullptr : (int*)second->data_pointer;
    double* result = (double*)(output->data_pointer != (unsigned long long)(0)
        ? output->data_pointer
        : output->scratch_pointer);
    int* boolean_result = (int*)output->data_pointer;

    switch (opcode)
    {
        case 0:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = fabs(a[index]);
            break;
        case 1:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                result[index] = a[index] + second->scalar_value;
                if (!isfinite(result[index])) atomicExch(&output->valid, 0);
            }
            break;
        case 2:
        case 9:
        case 26:
        case 47:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                if (first->count != second->count) output->valid = 0;
            }
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                double value = opcode == 2 ? a[index] + b[index]
                    : opcode == 9 ? a[index] / b[index]
                    : opcode == 26 ? a[index] * b[index]
                    : a[index] - b[index];
                result[index] = value;
                if (!isfinite(value)) atomicExch(&output->valid, 0);
            }
            break;
        case 3:
            if (!mathblocks_set_vector_shape(output, csharp2cuda_i32_add(first->count, 1)))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = a[index];
            if (thread == 0 && output->valid) result[first->count] = second->scalar_value;
            break;
        case 4:
        case 5:
            if (thread == 0)
            {
                if (first->count <= 0)
                {
                    output->valid = 0;
                    break;
                }
                int selected = 0;
                for (int index = 1; index < first->count; csharp2cuda_i32_post_increment(index))
                    if (opcode == 4 ? a[index] > a[selected] : a[index] < a[selected]) selected = index;
                output->scalar_value = (double)selected;
            }
            break;
        case 6:
            if (!mathblocks_set_vector_shape(output, csharp2cuda_i32_add(first->count, second->count)))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = a[index];
            for (int index = thread; output->valid && index < second->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[csharp2cuda_i32_add(first->count, index)] = b[index];
            break;
        case 7:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                double product = 1.0;
                for (int index = 0; output->valid && index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    product *= a[index];
                    result[index] = product;
                    if (!isfinite(product)) output->valid = 0;
                }
            }
            break;
        case 8:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                double sum = 0.0;
                for (int index = 0; output->valid && index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    sum += a[index];
                    result[index] = sum;
                    if (!isfinite(sum)) output->valid = 0;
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
                    if (!isfinite(output->scalar_value)) output->valid = 0;
                }
            }
            break;
        case 11:
        case 15:
        case 20:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                if (first->count != second->count) output->valid = 0;
            }
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                boolean_result[index] = opcode == 11 ? a[index] == b[index]
                    : opcode == 15 ? a[index] > b[index]
                    : a[index] < b[index];
            break;
        case 12:
        case 27:
        case 44:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                double value = opcode == 12 ? mathblocks_exponential(a[index])
                    : opcode == 27 ? mathblocks_natural_logarithm(a[index])
                    : mathblocks_square_root(a[index]);
                result[index] = value;
                if (!isfinite(value)) atomicExch(&output->valid, 0);
            }
            break;
        case 13:
            if (!mathblocks_set_vector_shape(output, second->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < second->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                int source_index = 0;
                if (!mathblocks_nonnegative_integer(b[index], &source_index) || source_index >= first->count)
                    atomicExch(&output->valid, 0);
                else
                    result[index] = a[source_index];
            }
            break;
        case 14:
            if (thread == 0)
            {
                if (first->count <= 0 || output->scratch_pointer == (unsigned long long)(0))
                {
                    output->valid = 0;
                    break;
                }
                // The result is a scalar: the logarithms go into the scratch, never into the output payload.
                double* logarithms = (double*)output->scratch_pointer;
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    logarithms[index] = mathblocks_natural_logarithm(a[index]);
                    if (!isfinite(logarithms[index])) output->valid = 0;
                }
                if (output->valid)
                {
                    output->scalar_value = mathblocks_exponential(
                        mathblocks_compensated_sum(logarithms, first->count) / first->count);
                    if (!isfinite(output->scalar_value)) output->valid = 0;
                }
            }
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
                double norm = opcode == 17
                    ? mathblocks_compensated_absolute_sum(a, first->count)
                    : mathblocks_square_root(mathblocks_compensated_product_sum(a, a, first->count));
                output->scalar_value = norm;
                if (!isfinite(norm)) output->valid = 0;
            }
            break;
        case 19:
            if (thread == 0) output->scalar_value = (double)first->count;
            break;
        case 21:
        {
            int count = 0;
            if (!mathblocks_nonnegative_integer(third->scalar_value, &count) || count <= 0 || count > 1000000)
            {
                if (thread == 0) output->valid = 0;
                break;
            }
            if (!mathblocks_set_vector_shape(output, count))
                break;
            __syncthreads();
            if (output->valid)
            {
                double start = first->scalar_value;
                double end = second->scalar_value;
                double step = output->count == 1 ? 0.0 : (end - start) / (csharp2cuda_i32_sub(output->count, 1));
                for (int index = thread; index < output->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                    result[index] = index == csharp2cuda_i32_sub(output->count, 1) ? end : start + step * index;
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
                double selected = a[0];
                for (int index = 1; index < first->count; csharp2cuda_i32_post_increment(index))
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
                double sum = mathblocks_compensated_sum(a, first->count);
                output->scalar_value = opcode == 23 ? sum / first->count : sum;
                if (!isfinite(output->scalar_value)) output->valid = 0;
            }
            break;
        case 24:
        case 35:
            if (thread == 0)
            {
                double probability = opcode == 24 ? 0.5 : second->scalar_value;
                if (first->count <= 0 || output->scratch_pointer == (unsigned long long)(0) ||
                    probability < 0.0 || probability > 1.0)
                    output->valid = 0;
                else
                {
                    output->scalar_value = mathblocks_quantile(first, output, probability);
                    if (!isfinite(output->scalar_value)) output->valid = 0;
                }
            }
            break;
        case 28:
        case 29:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                output->scalar_value = opcode == 28
                    ? mathblocks_compensated_absolute_sum(a, first->count)
                    : mathblocks_square_root(mathblocks_compensated_product_sum(a, a, first->count));
                if (!isfinite(output->scalar_value) || output->scalar_value == 0.0) output->valid = 0;
            }
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                result[index] = a[index] * (1.0 / output->scalar_value);
                if (!isfinite(result[index])) atomicExch(&output->valid, 0);
            }
            break;
        case 30:
            if (!mathblocks_set_vector_shape(output, 2))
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
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                double value = opcode == 31 ? mathblocks_maximum(a[index], 0.0)
                    : opcode == 41 ? (double)(csharp2cuda_i32_sub(((a[index] > 0.0)?1:0), ((a[index] < 0.0)?1:0)))
                    : a[index] * a[index];
                result[index] = value;
                if (!isfinite(value)) atomicExch(&output->valid, 0);
            }
            break;
        case 32:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                result[index] = mathblocks_power(a[index], second->scalar_value);
                if (!isfinite(result[index])) atomicExch(&output->valid, 0);
            }
            break;
        case 33:
            if (!mathblocks_set_vector_shape(output, csharp2cuda_i32_add(first->count, 1)))
                break;
            __syncthreads();
            if (thread == 0 && output->valid) result[0] = second->scalar_value;
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[csharp2cuda_i32_add(index, 1)] = a[index];
            break;
        case 34:
            if (thread == 0)
            {
                double product = 1.0;
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index)) product *= a[index];
                output->scalar_value = product;
                if (!isfinite(product)) output->valid = 0;
            }
            break;
        case 36:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                int less = 0;
                int equal = 0;
                for (int other = 0; other < first->count; csharp2cuda_i32_post_increment(other))
                {
                    if (a[other] < a[index]) csharp2cuda_i32_post_increment(less);
                    else if (a[other] == a[index]) csharp2cuda_i32_post_increment(equal);
                }
                result[index] = less + (equal + 1.0) / 2.0;
            }
            break;
        case 37:
        {
            int count = 0;
            if (!mathblocks_nonnegative_integer(second->scalar_value, &count) || count > 1000000)
            {
                if (thread == 0) output->valid = 0;
                break;
            }
            if (!mathblocks_set_vector_shape(output, count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < output->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = first->scalar_value;
            break;
        }
        case 38:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = a[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first->count, index), 1)];
            break;
        case 39:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                result[index] = a[index] * second->scalar_value;
                if (!isfinite(result[index])) atomicExch(&output->valid, 0);
            }
            break;
        case 40:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                if (first->count != second->count || first->count != third->count) output->valid = 0;
            }
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                result[index] = boolean_a[index] ? b[index] : c[index];
            break;
        case 42:
        {
            int slice_start = 0;
            int length = 0;
            if (!mathblocks_nonnegative_integer(second->scalar_value, &slice_start) ||
                !mathblocks_nonnegative_integer(third->scalar_value, &length) ||
                slice_start > first->count || length > csharp2cuda_i32_sub(first->count, slice_start))
            {
                if (thread == 0) output->valid = 0;
                break;
            }
            if (!mathblocks_set_vector_shape(output, length))
                break;
            __syncthreads();
            if (output->valid)
            {
                int start = (int)second->scalar_value;
                for (int index = thread; index < output->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                    result[index] = a[csharp2cuda_i32_add(start, index)];
            }
            break;
        }
        case 43:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
                mathblocks_copy_and_sort(first, result);
            break;
        case 46:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                if (first->count <= 0)
                {
                    output->valid = 0;
                    break;
                }
                double mean = mathblocks_compensated_sum(a, first->count) / first->count;
                double variance = 0.0;
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    double difference = a[index] - mean;
                    variance += difference * difference;
                }
                variance /= first->count;
                double deviation = mathblocks_square_root(variance);
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    result[index] = (a[index] - mean) / deviation;
                    if (!isfinite(result[index])) output->valid = 0;
                }
            }
            break;
        case 49:
            if (thread == 0)
            {
                int count = 0;
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    // The count is the size of the whole result.
                    bool stored = mathblocks_result_fits(output, count);
                    int seen_count = stored ? count : index;
                    bool found = false;
                    for (int prior = 0; prior < seen_count; csharp2cuda_i32_post_increment(prior))
                    {
                        double earlier = stored ? result[prior] : a[prior];
                        if (earlier == a[index]) { found = true; break; }
                    }
                    if (found)
                        continue;
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add((long long)count, 1)))
                        result[count] = a[index];
                    csharp2cuda_i32_post_increment(count);
                }
                if (!mathblocks_set_vector_shape(output, count))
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
                output->scalar_value = 0.0;
            }
            __syncthreads();
            int local_count = 0;
            bool local_all = true;
            bool local_any = false;
            for (int index = thread; index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
            {
                bool value = boolean_a[index] != 0;
                if (value) csharp2cuda_i32_post_increment(local_count);
                local_all = local_all && value;
                local_any = local_any || value;
            }
            if (opcode == 55 && local_count != 0)
                atomicAdd(&output->boolean_value, local_count);
            else if (opcode == 50 && !local_all)
                atomicExch(&output->boolean_value, 0);
            else if (opcode == 52 && local_any)
                atomicExch(&output->boolean_value, 1);
            __syncthreads();
            if (thread == 0 && opcode == 55)
            {
                output->scalar_value = (double)output->boolean_value;
                output->boolean_value = 0;
            }
            break;
        }
        case 51:
        case 54:
        case 57:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            if (thread == 0)
            {
                if (first->count != second->count) output->valid = 0;
            }
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                boolean_result[index] = opcode == 51 ? boolean_a[index] && boolean_b[index]
                    : opcode == 54 ? boolean_a[index] || boolean_b[index]
                    : boolean_a[index] != boolean_b[index];
            break;
        case 53:
            if (!mathblocks_set_vector_shape(output, first->count))
                break;
            __syncthreads();
            for (int index = thread; output->valid && index < first->count; csharp2cuda_i32_add_assign(index, blockDim.x))
                boolean_result[index] = !boolean_a[index];
            break;
        case 56:
            if (thread == 0)
            {
                int count = 0;
                // The count is the size of the whole result.
                for (int index = 0; index < first->count; csharp2cuda_i32_post_increment(index))
                {
                    if (!boolean_a[index])
                        continue;
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add((long long)count, 1)))
                        result[count] = (double)index;
                    csharp2cuda_i32_post_increment(count);
                }
                if (!mathblocks_set_vector_shape(output, count))
                    break;
            }
            break;
        default:
            if (thread == 0) output->valid = 0;
            break;
    }
}