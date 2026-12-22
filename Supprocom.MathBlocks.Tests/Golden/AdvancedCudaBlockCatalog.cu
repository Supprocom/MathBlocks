#ifndef CSHARP2CUDA_INTEGER_SEMANTICS_0_1
#define CSHARP2CUDA_INTEGER_SEMANTICS_0_1
static_assert(sizeof(unsigned short) == 2, "C# char requires 16 bits");
static_assert(sizeof(int) == 4, "CSharp2CUDA requires a 32-bit CUDA int.");
static_assert(sizeof(long long) == 8, "CSharp2CUDA requires a 64-bit CUDA long long.");

static __device__ __forceinline__ int csharp2cuda_index_from_end(
    int length,
    int value)
{
    if (value < 0) __trap();
    return length - value;
}

static __device__ __forceinline__ int csharp2cuda_i32_from_bits(unsigned int bits)
{
    return bits <= 0x7fffffffu ? (int)bits : -1 - (int)(~bits);
}

static __device__ __forceinline__ signed char csharp2cuda_i8_from_bits(
    unsigned int bits)
{
    unsigned int value = bits & 0xffu;
    return value <= 0x7fu
        ? (signed char)value
        : (signed char)(-1 - (int)((~value) & 0xffu));
}

static __device__ __forceinline__ short csharp2cuda_i16_from_bits(
    unsigned int bits)
{
    unsigned int value = bits & 0xffffu;
    return value <= 0x7fffu
        ? (short)value
        : (short)(-1 - (int)((~value) & 0xffffu));
}

static __device__ __forceinline__ long long csharp2cuda_i64_from_bits(unsigned long long bits)
{
    return bits <= 0x7fffffffffffffffull ? (long long)bits : -1LL - (long long)(~bits);
}

static __device__ __forceinline__ int csharp2cuda_f64_to_i32(double value)
{
    if (isnan(value)) return 0;
    if (value >= 2147483648.0) return 2147483647;
    if (value <= -2147483648.0) return (-2147483647 - 1);
    return (int)value;
}

static __device__ __forceinline__ unsigned int csharp2cuda_f64_to_u32(double value)
{
    if (isnan(value) || value <= 0.0) return 0u;
    if (value >= 4294967296.0) return 0xffffffffu;
    return (unsigned int)value;
}

static __device__ __forceinline__ long long csharp2cuda_f64_to_i64(double value)
{
    if (isnan(value)) return 0LL;
    if (value >= 9223372036854775808.0) return 9223372036854775807LL;
    if (value <= -9223372036854775808.0) return (-9223372036854775807LL - 1LL);
    return (long long)value;
}

static __device__ __forceinline__ unsigned long long csharp2cuda_f64_to_u64(
    double value)
{
    if (isnan(value) || value <= 0.0) return 0ull;
    if (value >= 18446744073709551616.0) return 0xffffffffffffffffull;
    return (unsigned long long)value;
}

static __device__ __forceinline__ signed char csharp2cuda_f64_to_i8(double value)
{
    return csharp2cuda_i8_from_bits((unsigned int)csharp2cuda_f64_to_i32(value));
}

static __device__ __forceinline__ unsigned char csharp2cuda_f64_to_u8(double value)
{
    return (unsigned char)csharp2cuda_f64_to_i32(value);
}

static __device__ __forceinline__ short csharp2cuda_f64_to_i16(double value)
{
    return csharp2cuda_i16_from_bits((unsigned int)csharp2cuda_f64_to_i32(value));
}

static __device__ __forceinline__ unsigned short csharp2cuda_f64_to_u16(double value)
{
    return (unsigned short)csharp2cuda_f64_to_i32(value);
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

static __device__ __forceinline__ float csharp2cuda_f32_maximum(float left, float right)
{
    if (left != right)
    {
        if (!isnan(left))
            return right < left ? left : right;
        return left;
    }
    return signbit(right) ? left : right;
}

static __device__ __forceinline__ float csharp2cuda_f32_minimum(float left, float right)
{
    if (left != right)
    {
        if (!isnan(left))
            return left < right ? left : right;
        return left;
    }
    return signbit(left) ? left : right;
}

static __device__ __forceinline__ double csharp2cuda_f64_clamp(
    double value,
    double minimum,
    double maximum)
{
    if (minimum > maximum)
    {
        __trap();
        return 0.0;
    }
    return value < minimum ? minimum : value > maximum ? maximum : value;
}

static __device__ __forceinline__ float csharp2cuda_f32_clamp(
    float value,
    float minimum,
    float maximum)
{
    if (minimum > maximum)
    {
        __trap();
        return 0.0f;
    }
    return value < minimum ? minimum : value > maximum ? maximum : value;
}

static __device__ __forceinline__ int csharp2cuda_f64_sign(double value)
{
    if (isnan(value))
    {
        __trap();
        return 0;
    }
    return value > 0.0 ? 1 : value < 0.0 ? -1 : 0;
}

static __device__ __forceinline__ int csharp2cuda_f32_sign(float value)
{
    if (isnan(value))
    {
        __trap();
        return 0;
    }
    return value > 0.0f ? 1 : value < 0.0f ? -1 : 0;
}

static __device__ __forceinline__ signed char csharp2cuda_integral_abs(
    signed char value)
{
    if (value == (signed char)-128)
    {
        __trap();
        return 0;
    }
    return value < 0 ? (signed char)(-(int)value) : value;
}

static __device__ __forceinline__ short csharp2cuda_integral_abs(short value)
{
    if (value == (short)-32768)
    {
        __trap();
        return 0;
    }
    return value < 0 ? (short)(-(int)value) : value;
}

static __device__ __forceinline__ int csharp2cuda_integral_abs(int value)
{
    if (value == (-2147483647 - 1))
    {
        __trap();
        return 0;
    }
    return value < 0 ? -value : value;
}

static __device__ __forceinline__ long long csharp2cuda_integral_abs(
    long long value)
{
    if (value == (-9223372036854775807LL - 1LL))
    {
        __trap();
        return 0LL;
    }
    return value < 0LL ? -value : value;
}

template <typename T>
static __device__ __forceinline__ int csharp2cuda_integral_sign(T value)
{
    return value > (T)0 ? 1 : value < (T)0 ? -1 : 0;
}

template <typename T>
static __device__ __forceinline__ T csharp2cuda_integral_minimum(T left, T right)
{
    return left < right ? left : right;
}

template <typename T>
static __device__ __forceinline__ T csharp2cuda_integral_maximum(T left, T right)
{
    return left > right ? left : right;
}

template <typename T>
static __device__ __forceinline__ T csharp2cuda_integral_clamp(
    T value,
    T minimum,
    T maximum)
{
    if (minimum > maximum)
    {
        __trap();
        return (T)0;
    }
    return value < minimum ? minimum : value > maximum ? maximum : value;
}

template <typename T>
static __device__ __forceinline__ bool csharp2cuda_is_pow2(T value)
{
    return value > (T)0 && (value & (value - (T)1)) == (T)0;
}

static __device__ __forceinline__ unsigned int
csharp2cuda_u32_round_up_to_power_of_two(unsigned int value)
{
    value--;
    value |= value >> 1;
    value |= value >> 2;
    value |= value >> 4;
    value |= value >> 8;
    value |= value >> 16;
    return value + 1u;
}

static __device__ __forceinline__ unsigned long long
csharp2cuda_u64_round_up_to_power_of_two(unsigned long long value)
{
    value--;
    value |= value >> 1;
    value |= value >> 2;
    value |= value >> 4;
    value |= value >> 8;
    value |= value >> 16;
    value |= value >> 32;
    return value + 1ull;
}

static __device__ __forceinline__ int csharp2cuda_u32_trailing_zero_count(
    unsigned int value)
{
    return value == 0u ? 32 : __ffs(value) - 1;
}

static __device__ __forceinline__ int csharp2cuda_u64_trailing_zero_count(
    unsigned long long value)
{
    return value == 0ull ? 64 : __ffsll(value) - 1;
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_rotate_left(
    unsigned int value,
    int count)
{
    unsigned int shift = (unsigned int)count & 31u;
    return shift == 0u ? value : (value << shift) | (value >> (32u - shift));
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_rotate_left(
    unsigned long long value,
    int count)
{
    unsigned int shift = (unsigned int)count & 63u;
    return shift == 0u ? value : (value << shift) | (value >> (64u - shift));
}

static __device__ __forceinline__ unsigned int csharp2cuda_u32_rotate_right(
    unsigned int value,
    int count)
{
    unsigned int shift = (unsigned int)count & 31u;
    return shift == 0u ? value : (value >> shift) | (value << (32u - shift));
}

static __device__ __forceinline__ unsigned long long csharp2cuda_u64_rotate_right(
    unsigned long long value,
    int count)
{
    unsigned int shift = (unsigned int)count & 63u;
    return shift == 0u ? value : (value >> shift) | (value << (64u - shift));
}

static __device__ __forceinline__ int csharp2cuda_u32_log2(unsigned int value)
{
    return value == 0u ? 0 : 31 - __clz(value);
}

static __device__ __forceinline__ int csharp2cuda_u64_log2(unsigned long long value)
{
    return value == 0ull ? 0 : 63 - __clzll(value);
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

static __device__ __forceinline__ int csharp2cuda_i32_ushr(int value, int count)
{
    unsigned int shift = (unsigned int)count & 31u;
    return csharp2cuda_i32_from_bits((unsigned int)value >> shift);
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

static __device__ __forceinline__ long long csharp2cuda_i64_ushr(
    long long value,
    int count)
{
    unsigned int shift = (unsigned int)count & 63u;
    return csharp2cuda_i64_from_bits((unsigned long long)value >> shift);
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
static __device__ __forceinline__ signed char csharp2cuda_i8_pre_increment(signed char& target) { return target = csharp2cuda_i8_from_bits((unsigned int)(int)target + 1u); }
static __device__ __forceinline__ signed char csharp2cuda_i8_post_increment(signed char& target) { signed char result = target; target = csharp2cuda_i8_from_bits((unsigned int)(int)target + 1u); return result; }
static __device__ __forceinline__ signed char csharp2cuda_i8_pre_decrement(signed char& target) { return target = csharp2cuda_i8_from_bits((unsigned int)(int)target - 1u); }
static __device__ __forceinline__ signed char csharp2cuda_i8_post_decrement(signed char& target) { signed char result = target; target = csharp2cuda_i8_from_bits((unsigned int)(int)target - 1u); return result; }
static __device__ __forceinline__ short csharp2cuda_i16_pre_increment(short& target) { return target = csharp2cuda_i16_from_bits((unsigned int)(int)target + 1u); }
static __device__ __forceinline__ short csharp2cuda_i16_post_increment(short& target) { short result = target; target = csharp2cuda_i16_from_bits((unsigned int)(int)target + 1u); return result; }
static __device__ __forceinline__ short csharp2cuda_i16_pre_decrement(short& target) { return target = csharp2cuda_i16_from_bits((unsigned int)(int)target - 1u); }
static __device__ __forceinline__ short csharp2cuda_i16_post_decrement(short& target) { short result = target; target = csharp2cuda_i16_from_bits((unsigned int)(int)target - 1u); return result; }
#endif

#line 131 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 82 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const double* values, int count);

#line 73 "AdvancedModule.cs"
__device__ double mathblocks_advanced_factorial(int value);

#line 49 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value);

#line 61 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value);

#line 43 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value);

#line 112 "AdvancedModule.cs"
__device__ void mathblocks_advanced_sort_descending(
    const double* values,
    int count,
    double* result);

#line 88 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const double* values,
    int rows,
    int columns);

#line 131 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 137 "AdvancedModule.cs"
{
#line 138 "AdvancedModule.cs"
    int thread = threadIdx.x;
#line 139 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 139 "AdvancedModule.cs"
    if (((input_count) > (0)))
    {
#line 139 "AdvancedModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 139 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 139 "AdvancedModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 140 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 140 "AdvancedModule.cs"
    if (((input_count) > (1)))
    {
#line 140 "AdvancedModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 140 "AdvancedModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 140 "AdvancedModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 141 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 141 "AdvancedModule.cs"
    if (((input_count) > (2)))
    {
#line 141 "AdvancedModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 141 "AdvancedModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 141 "AdvancedModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 142 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 142 "AdvancedModule.cs"
    if (((input_count) > (3)))
    {
#line 142 "AdvancedModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 142 "AdvancedModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 142 "AdvancedModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 143 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 144 "AdvancedModule.cs"
    {
#line 145 "AdvancedModule.cs"
#line 145 "AdvancedModule.cs"
        double* csharp2cuda_temp_4 = &((output)->scalar_value);
        (*(csharp2cuda_temp_4) = 0.0);
#line 146 "AdvancedModule.cs"
#line 146 "AdvancedModule.cs"
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
        (*(csharp2cuda_temp_5) = 0);
#line 147 "AdvancedModule.cs"
#line 147 "AdvancedModule.cs"
        int* csharp2cuda_temp_6 = &((output)->rows);
        (*(csharp2cuda_temp_6) = 0);
#line 148 "AdvancedModule.cs"
#line 148 "AdvancedModule.cs"
        int* csharp2cuda_temp_7 = &((output)->columns);
        (*(csharp2cuda_temp_7) = 0);
#line 149 "AdvancedModule.cs"
#line 149 "AdvancedModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 150 "AdvancedModule.cs"
#line 150 "AdvancedModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
        (*(csharp2cuda_temp_9) = 1);
#line 151 "AdvancedModule.cs"
        {
#line 151 "AdvancedModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 152 "AdvancedModule.cs"
#line 152 "AdvancedModule.cs"
                MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 152 "AdvancedModule.cs"
                bool csharp2cuda_temp_12;
#line 152 "AdvancedModule.cs"
                if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
                {
#line 152 "AdvancedModule.cs"
                    MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 152 "AdvancedModule.cs"
                    bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 152 "AdvancedModule.cs"
                    csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
                }
                else
                {
#line 152 "AdvancedModule.cs"
                    csharp2cuda_temp_12 = true;
                }
                if (csharp2cuda_temp_12)
                {
#line 152 "AdvancedModule.cs"
#line 152 "AdvancedModule.cs"
                    int* csharp2cuda_temp_15 = &((output)->valid);
                    (*(csharp2cuda_temp_15) = 0);
                }
#line 151 "AdvancedModule.cs"
                int* csharp2cuda_temp_10 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
            }
        }
    }
#line 154 "AdvancedModule.cs"
    __syncthreads();
#line 155 "AdvancedModule.cs"
#line 155 "AdvancedModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 156 "AdvancedModule.cs"
        return;
    }
#line 158 "AdvancedModule.cs"
    double* csharp2cuda_temp_17;
#line 158 "AdvancedModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 158 "AdvancedModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 158 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 158 "AdvancedModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 158 "AdvancedModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 159 "AdvancedModule.cs"
    double* csharp2cuda_temp_19;
#line 159 "AdvancedModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 159 "AdvancedModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 159 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 159 "AdvancedModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 159 "AdvancedModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 160 "AdvancedModule.cs"
    double* csharp2cuda_temp_21;
#line 160 "AdvancedModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 160 "AdvancedModule.cs"
        csharp2cuda_temp_21 = ((double*)(nullptr));
    }
    else
    {
#line 160 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 160 "AdvancedModule.cs"
        csharp2cuda_temp_21 = ((double*)(csharp2cuda_temp_22));
    }
#line 160 "AdvancedModule.cs"
    const double* c = csharp2cuda_temp_21;
#line 161 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->data_pointer;
#line 161 "AdvancedModule.cs"
    double* result = ((double*)(csharp2cuda_temp_23));
#line 162 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->scratch_pointer;
#line 162 "AdvancedModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_24));
#line 164 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 165 "AdvancedModule.cs"
    {
#line 166 "AdvancedModule.cs"
        switch (opcode)
        {
#line 168 "AdvancedModule.cs"
            case 0:
#line 169 "AdvancedModule.cs"
#line 169 "AdvancedModule.cs"
                int csharp2cuda_temp_25 = (first)->count;
#line 169 "AdvancedModule.cs"
                bool csharp2cuda_temp_26;
#line 169 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_25) <= (0))))
                {
#line 169 "AdvancedModule.cs"
                    int csharp2cuda_temp_27 = (first)->count;
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_26 = ((csharp2cuda_temp_27) >= (31));
                }
                else
                {
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_26 = true;
                }
#line 169 "AdvancedModule.cs"
                bool csharp2cuda_temp_28;
#line 169 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_26))
                {
#line 170 "AdvancedModule.cs"
                    int csharp2cuda_temp_29 = (second)->count;
#line 170 "AdvancedModule.cs"
                    int csharp2cuda_temp_30 = (first)->count;
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_28 = ((csharp2cuda_temp_29) != (csharp2cuda_i32_shl(1, csharp2cuda_temp_30)));
                }
                else
                {
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_28 = true;
                }
#line 169 "AdvancedModule.cs"
                bool csharp2cuda_temp_31;
#line 169 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_28))
                {
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_31 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 169 "AdvancedModule.cs"
                    csharp2cuda_temp_31 = true;
                }
                if (csharp2cuda_temp_31)
#line 171 "AdvancedModule.cs"
                {
#line 172 "AdvancedModule.cs"
#line 172 "AdvancedModule.cs"
                    int* csharp2cuda_temp_32 = &((output)->valid);
                    (*(csharp2cuda_temp_32) = 0);
#line 173 "AdvancedModule.cs"
                    break;
                }
#line 175 "AdvancedModule.cs"
                {
#line 175 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 175 "AdvancedModule.cs"
                        int csharp2cuda_temp_34 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_34))))
                            break;
#line 176 "AdvancedModule.cs"
                        {
#line 177 "AdvancedModule.cs"
#line 177 "AdvancedModule.cs"
                            double csharp2cuda_temp_35 = (a)[index];
                            if (((csharp2cuda_temp_35) < (0.0)))
#line 178 "AdvancedModule.cs"
                            {
#line 179 "AdvancedModule.cs"
#line 179 "AdvancedModule.cs"
                                int* csharp2cuda_temp_36 = &((output)->valid);
                                (*(csharp2cuda_temp_36) = 0);
#line 180 "AdvancedModule.cs"
                                break;
                            }
#line 182 "AdvancedModule.cs"
                            int position = index;
#line 183 "AdvancedModule.cs"
                            while (true)
                            {
#line 183 "AdvancedModule.cs"
                                bool csharp2cuda_temp_37;
#line 183 "AdvancedModule.cs"
                                if (((position) > (0)))
                                {
#line 183 "AdvancedModule.cs"
                                    double csharp2cuda_temp_38 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 183 "AdvancedModule.cs"
                                    double csharp2cuda_temp_39 = (a)[csharp2cuda_f64_to_i32(csharp2cuda_temp_38)];
#line 183 "AdvancedModule.cs"
                                    double csharp2cuda_temp_40 = (a)[index];
#line 183 "AdvancedModule.cs"
                                    csharp2cuda_temp_37 = ((csharp2cuda_temp_39) > (csharp2cuda_temp_40));
                                }
                                else
                                {
#line 183 "AdvancedModule.cs"
                                    csharp2cuda_temp_37 = false;
                                }
                                if (!(csharp2cuda_temp_37))
                                    break;
#line 184 "AdvancedModule.cs"
                                {
#line 185 "AdvancedModule.cs"
#line 185 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_41 = &((scratch)[position]);
#line 185 "AdvancedModule.cs"
                                    double csharp2cuda_temp_42 = (scratch)[csharp2cuda_i32_sub(position, 1)];
                                    (*(csharp2cuda_temp_41) = csharp2cuda_temp_42);
#line 186 "AdvancedModule.cs"
#line 186 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_43 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_43));
                                }
                            }
#line 188 "AdvancedModule.cs"
#line 188 "AdvancedModule.cs"
                            double* csharp2cuda_temp_44 = &((scratch)[position]);
                            (*(csharp2cuda_temp_44) = ((double)(index)));
                        }
#line 175 "AdvancedModule.cs"
                        int* csharp2cuda_temp_33 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
                    }
                }
#line 190 "AdvancedModule.cs"
                if ((output)->valid)
#line 191 "AdvancedModule.cs"
                {
#line 192 "AdvancedModule.cs"
                    double total = 0.0;
#line 193 "AdvancedModule.cs"
                    double previous = 0.0;
#line 194 "AdvancedModule.cs"
                    {
#line 194 "AdvancedModule.cs"
                        int position = 0;
                        while (true)
                        {
#line 194 "AdvancedModule.cs"
                            int csharp2cuda_temp_46 = (first)->count;
                            if (!(((position) < (csharp2cuda_temp_46))))
                                break;
#line 195 "AdvancedModule.cs"
                            {
#line 196 "AdvancedModule.cs"
                                int coalition = 0;
#line 197 "AdvancedModule.cs"
                                {
#line 197 "AdvancedModule.cs"
                                    int index = position;
                                    while (true)
                                    {
#line 197 "AdvancedModule.cs"
                                        int csharp2cuda_temp_48 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_48))))
                                            break;
#line 198 "AdvancedModule.cs"
#line 198 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_49 = &(coalition);
#line 198 "AdvancedModule.cs"
                                        int csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 198 "AdvancedModule.cs"
                                        double csharp2cuda_temp_51 = (scratch)[index];
                                        (*(csharp2cuda_temp_49) = csharp2cuda_i32_or(csharp2cuda_temp_50, csharp2cuda_i32_shl(1, csharp2cuda_f64_to_i32(csharp2cuda_temp_51))));
#line 197 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_47 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_47));
                                    }
                                }
#line 199 "AdvancedModule.cs"
                                double csharp2cuda_temp_52 = (scratch)[position];
#line 199 "AdvancedModule.cs"
                                int ordered = csharp2cuda_f64_to_i32(csharp2cuda_temp_52);
#line 200 "AdvancedModule.cs"
#line 200 "AdvancedModule.cs"
                                double* csharp2cuda_temp_53 = &(total);
#line 200 "AdvancedModule.cs"
                                double csharp2cuda_temp_54 = *(csharp2cuda_temp_53);
#line 200 "AdvancedModule.cs"
                                double csharp2cuda_temp_55 = (a)[ordered];
#line 200 "AdvancedModule.cs"
                                double csharp2cuda_temp_56 = (b)[coalition];
                                (*(csharp2cuda_temp_53) = __dadd_rn(csharp2cuda_temp_54, __dmul_rn(__dsub_rn(csharp2cuda_temp_55, previous), csharp2cuda_temp_56)));
#line 201 "AdvancedModule.cs"
#line 201 "AdvancedModule.cs"
                                double* csharp2cuda_temp_57 = &(previous);
#line 201 "AdvancedModule.cs"
                                double csharp2cuda_temp_58 = (a)[ordered];
                                (*(csharp2cuda_temp_57) = csharp2cuda_temp_58);
                            }
#line 194 "AdvancedModule.cs"
                            int* csharp2cuda_temp_45 = &(position);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
                        }
                    }
#line 203 "AdvancedModule.cs"
#line 203 "AdvancedModule.cs"
                    double* csharp2cuda_temp_59 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_59) = total);
                }
#line 205 "AdvancedModule.cs"
                break;
#line 206 "AdvancedModule.cs"
            case 1:
#line 207 "AdvancedModule.cs"
#line 207 "AdvancedModule.cs"
                int csharp2cuda_temp_60 = (first)->count;
#line 207 "AdvancedModule.cs"
                bool csharp2cuda_temp_61;
#line 207 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_60)))))
                {
#line 207 "AdvancedModule.cs"
                    int csharp2cuda_temp_62 = (first)->count;
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_61 = ((csharp2cuda_temp_62) > (csharp2cuda_i32_shl(1, 12)));
                }
                else
                {
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_61 = true;
                }
                if (csharp2cuda_temp_61)
#line 208 "AdvancedModule.cs"
                {
#line 209 "AdvancedModule.cs"
#line 209 "AdvancedModule.cs"
                    int* csharp2cuda_temp_63 = &((output)->valid);
                    (*(csharp2cuda_temp_63) = 0);
#line 210 "AdvancedModule.cs"
                    break;
                }
#line 212 "AdvancedModule.cs"
#line 212 "AdvancedModule.cs"
                int* csharp2cuda_temp_64 = &((output)->boolean_value);
                (*(csharp2cuda_temp_64) = 1);
#line 213 "AdvancedModule.cs"
                {
#line 213 "AdvancedModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 213 "AdvancedModule.cs"
                        int csharp2cuda_temp_66 = (first)->count;
#line 213 "AdvancedModule.cs"
                        bool csharp2cuda_temp_67;
#line 213 "AdvancedModule.cs"
                        if (((left) < (csharp2cuda_temp_66)))
                        {
#line 213 "AdvancedModule.cs"
                            csharp2cuda_temp_67 = (output)->boolean_value;
                        }
                        else
                        {
#line 213 "AdvancedModule.cs"
                            csharp2cuda_temp_67 = false;
                        }
                        if (!(csharp2cuda_temp_67))
                            break;
#line 214 "AdvancedModule.cs"
                        {
#line 214 "AdvancedModule.cs"
                            int right = 0;
                            while (true)
                            {
#line 214 "AdvancedModule.cs"
                                int csharp2cuda_temp_69 = (first)->count;
                                if (!(((right) < (csharp2cuda_temp_69))))
                                    break;
#line 215 "AdvancedModule.cs"
#line 215 "AdvancedModule.cs"
                                double csharp2cuda_temp_70 = (a)[left];
#line 215 "AdvancedModule.cs"
                                double csharp2cuda_temp_71 = (a)[right];
#line 215 "AdvancedModule.cs"
                                double csharp2cuda_temp_72 = (a)[csharp2cuda_i32_or(left, right)];
#line 215 "AdvancedModule.cs"
                                double csharp2cuda_temp_73 = (a)[csharp2cuda_i32_and(left, right)];
                                if (((__dadd_rn(csharp2cuda_temp_70, csharp2cuda_temp_71)) < (__dadd_rn(csharp2cuda_temp_72, csharp2cuda_temp_73))))
#line 216 "AdvancedModule.cs"
                                {
#line 217 "AdvancedModule.cs"
#line 217 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_74 = &((output)->boolean_value);
                                    (*(csharp2cuda_temp_74) = 0);
#line 218 "AdvancedModule.cs"
                                    break;
                                }
#line 214 "AdvancedModule.cs"
                                int* csharp2cuda_temp_68 = &(right);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_68));
                            }
                        }
#line 213 "AdvancedModule.cs"
                        int* csharp2cuda_temp_65 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_65));
                    }
                }
#line 220 "AdvancedModule.cs"
                break;
#line 221 "AdvancedModule.cs"
            case 2:
#line 222 "AdvancedModule.cs"
#line 222 "AdvancedModule.cs"
                int csharp2cuda_temp_75 = (first)->count;
#line 222 "AdvancedModule.cs"
                bool csharp2cuda_temp_76 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_75);
                if ((!(csharp2cuda_temp_76)))
                {
#line 223 "AdvancedModule.cs"
                    break;
                }
#line 224 "AdvancedModule.cs"
#line 224 "AdvancedModule.cs"
                int csharp2cuda_temp_77 = (first)->count;
                if ((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_77))))
#line 225 "AdvancedModule.cs"
                {
#line 226 "AdvancedModule.cs"
#line 226 "AdvancedModule.cs"
                    int* csharp2cuda_temp_78 = &((output)->valid);
                    (*(csharp2cuda_temp_78) = 0);
#line 227 "AdvancedModule.cs"
                    break;
                }
#line 229 "AdvancedModule.cs"
                {
#line 229 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 229 "AdvancedModule.cs"
                        int csharp2cuda_temp_80 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_80))))
                            break;
#line 230 "AdvancedModule.cs"
#line 230 "AdvancedModule.cs"
                        double* csharp2cuda_temp_81 = &((result)[index]);
#line 230 "AdvancedModule.cs"
                        double csharp2cuda_temp_82 = (a)[index];
                        (*(csharp2cuda_temp_81) = csharp2cuda_temp_82);
#line 229 "AdvancedModule.cs"
                        int* csharp2cuda_temp_79 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_79));
                    }
                }
#line 231 "AdvancedModule.cs"
                {
#line 231 "AdvancedModule.cs"
                    int bit = 0;
                    while (true)
                    {
#line 231 "AdvancedModule.cs"
                        int csharp2cuda_temp_84 = (first)->count;
                        if (!(((bit) < (mathblocks_advanced_log_two(csharp2cuda_temp_84)))))
                            break;
#line 232 "AdvancedModule.cs"
                        {
#line 232 "AdvancedModule.cs"
                            int mask = 0;
                            while (true)
                            {
#line 232 "AdvancedModule.cs"
                                int csharp2cuda_temp_86 = (first)->count;
                                if (!(((mask) < (csharp2cuda_temp_86))))
                                    break;
#line 233 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, bit))) != (0)))
                                {
#line 234 "AdvancedModule.cs"
#line 234 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_87 = &((result)[mask]);
#line 234 "AdvancedModule.cs"
                                    double csharp2cuda_temp_88 = *(csharp2cuda_temp_87);
#line 234 "AdvancedModule.cs"
                                    double csharp2cuda_temp_89 = (result)[csharp2cuda_i32_xor(mask, csharp2cuda_i32_shl(1, bit))];
                                    (*(csharp2cuda_temp_87) = __dsub_rn(csharp2cuda_temp_88, csharp2cuda_temp_89));
                                }
#line 232 "AdvancedModule.cs"
                                int* csharp2cuda_temp_85 = &(mask);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                            }
                        }
#line 231 "AdvancedModule.cs"
                        int* csharp2cuda_temp_83 = &(bit);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_83));
                    }
                }
#line 235 "AdvancedModule.cs"
                break;
#line 236 "AdvancedModule.cs"
            case 3:
#line 237 "AdvancedModule.cs"
#line 237 "AdvancedModule.cs"
                int csharp2cuda_temp_90 = (first)->count;
#line 237 "AdvancedModule.cs"
                bool csharp2cuda_temp_91;
#line 237 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_90)))))
                {
#line 237 "AdvancedModule.cs"
                    int csharp2cuda_temp_92 = (first)->count;
#line 237 "AdvancedModule.cs"
                    csharp2cuda_temp_91 = ((csharp2cuda_temp_92) > (csharp2cuda_i32_shl(1, 20)));
                }
                else
                {
#line 237 "AdvancedModule.cs"
                    csharp2cuda_temp_91 = true;
                }
                if (csharp2cuda_temp_91)
#line 238 "AdvancedModule.cs"
                {
#line 239 "AdvancedModule.cs"
#line 239 "AdvancedModule.cs"
                    int* csharp2cuda_temp_93 = &((output)->valid);
                    (*(csharp2cuda_temp_93) = 0);
#line 240 "AdvancedModule.cs"
                    break;
                }
#line 242 "AdvancedModule.cs"
                {
#line 243 "AdvancedModule.cs"
                    int csharp2cuda_temp_94 = (first)->count;
#line 243 "AdvancedModule.cs"
                    int player_count = mathblocks_advanced_log_two(csharp2cuda_temp_94);
#line 244 "AdvancedModule.cs"
#line 244 "AdvancedModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_set_vector_shape(output, player_count);
                    if ((!(csharp2cuda_temp_95)))
                    {
#line 245 "AdvancedModule.cs"
                        break;
                    }
#line 246 "AdvancedModule.cs"
                    double denominator = mathblocks_advanced_factorial(player_count);
#line 247 "AdvancedModule.cs"
                    {
#line 247 "AdvancedModule.cs"
                        int player = 0;
                        while (true)
                        {
                            if (!(((player) < (player_count))))
                                break;
#line 248 "AdvancedModule.cs"
                            {
#line 249 "AdvancedModule.cs"
#line 249 "AdvancedModule.cs"
                                double* csharp2cuda_temp_97 = &((result)[player]);
                                (*(csharp2cuda_temp_97) = 0.0);
#line 250 "AdvancedModule.cs"
                                {
#line 250 "AdvancedModule.cs"
                                    int coalition = 0;
                                    while (true)
                                    {
#line 250 "AdvancedModule.cs"
                                        int csharp2cuda_temp_99 = (first)->count;
                                        if (!(((coalition) < (csharp2cuda_temp_99))))
                                            break;
#line 251 "AdvancedModule.cs"
                                        {
#line 252 "AdvancedModule.cs"
                                            if (((csharp2cuda_i32_and(coalition, csharp2cuda_i32_shl(1, player))) != (0)))
                                            {
#line 253 "AdvancedModule.cs"
                                                goto csharp2cuda_for_continue_9;
                                            }
#line 254 "AdvancedModule.cs"
                                            int size = mathblocks_advanced_popcount(coalition);
#line 255 "AdvancedModule.cs"
                                            double weight = __ddiv_rn(__dmul_rn(mathblocks_advanced_factorial(size), mathblocks_advanced_factorial(csharp2cuda_i32_sub(csharp2cuda_i32_sub(player_count, size), 1))), denominator);
#line 258 "AdvancedModule.cs"
#line 258 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_100 = &((result)[player]);
#line 258 "AdvancedModule.cs"
                                            double csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
#line 259 "AdvancedModule.cs"
                                            double csharp2cuda_temp_102 = (a)[csharp2cuda_i32_or(coalition, csharp2cuda_i32_shl(1, player))];
#line 259 "AdvancedModule.cs"
                                            double csharp2cuda_temp_103 = (a)[coalition];
                                            (*(csharp2cuda_temp_100) = __dadd_rn(csharp2cuda_temp_101, __dmul_rn(weight, __dsub_rn(csharp2cuda_temp_102, csharp2cuda_temp_103))));
                                        }
                                        csharp2cuda_for_continue_9:
#line 250 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_98 = &(coalition);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_98));
                                    }
                                }
                            }
#line 247 "AdvancedModule.cs"
                            int* csharp2cuda_temp_96 = &(player);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_96));
                        }
                    }
#line 262 "AdvancedModule.cs"
                    break;
                }
#line 264 "AdvancedModule.cs"
            case 4:
            case 5:
#line 266 "AdvancedModule.cs"
#line 266 "AdvancedModule.cs"
                int csharp2cuda_temp_104 = (third)->count;
#line 266 "AdvancedModule.cs"
                bool csharp2cuda_temp_105 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_104);
                if ((!(csharp2cuda_temp_105)))
                {
#line 267 "AdvancedModule.cs"
                    break;
                }
#line 268 "AdvancedModule.cs"
#line 268 "AdvancedModule.cs"
                int csharp2cuda_temp_106 = (first)->count;
#line 268 "AdvancedModule.cs"
                bool csharp2cuda_temp_107;
#line 268 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_106) <= (0))))
                {
#line 268 "AdvancedModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 268 "AdvancedModule.cs"
                    int csharp2cuda_temp_109 = (second)->count;
#line 268 "AdvancedModule.cs"
                    csharp2cuda_temp_107 = ((csharp2cuda_temp_108) != (csharp2cuda_temp_109));
                }
                else
                {
#line 268 "AdvancedModule.cs"
                    csharp2cuda_temp_107 = true;
                }
#line 268 "AdvancedModule.cs"
                bool csharp2cuda_temp_110;
#line 268 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_107))
                {
#line 268 "AdvancedModule.cs"
                    double csharp2cuda_temp_111 = (fourth)->scalar_value;
#line 268 "AdvancedModule.cs"
                    csharp2cuda_temp_110 = ((csharp2cuda_temp_111) < (0.0));
                }
                else
                {
#line 268 "AdvancedModule.cs"
                    csharp2cuda_temp_110 = true;
                }
                if (csharp2cuda_temp_110)
#line 269 "AdvancedModule.cs"
                {
#line 270 "AdvancedModule.cs"
#line 270 "AdvancedModule.cs"
                    int* csharp2cuda_temp_112 = &((output)->valid);
                    (*(csharp2cuda_temp_112) = 0);
#line 271 "AdvancedModule.cs"
                    break;
                }
#line 273 "AdvancedModule.cs"
                {
#line 273 "AdvancedModule.cs"
                    int query = 0;
                    while (true)
                    {
#line 273 "AdvancedModule.cs"
                        int csharp2cuda_temp_114 = (third)->count;
                        if (!(((query) < (csharp2cuda_temp_114))))
                            break;
#line 274 "AdvancedModule.cs"
                        {
#line 275 "AdvancedModule.cs"
                            double csharp2cuda_temp_115;
#line 275 "AdvancedModule.cs"
                            if (((opcode) == (4)))
                            {
#line 275 "AdvancedModule.cs"
                                csharp2cuda_temp_115 = mathblocks_positive_infinity();
                            }
                            else
                            {
#line 275 "AdvancedModule.cs"
                                csharp2cuda_temp_115 = (-(mathblocks_positive_infinity()));
                            }
#line 275 "AdvancedModule.cs"
                            double selected = csharp2cuda_temp_115;
#line 278 "AdvancedModule.cs"
                            {
#line 278 "AdvancedModule.cs"
                                int index = 0;
                                while (true)
                                {
#line 278 "AdvancedModule.cs"
                                    int csharp2cuda_temp_117 = (first)->count;
                                    if (!(((index) < (csharp2cuda_temp_117))))
                                        break;
#line 279 "AdvancedModule.cs"
                                    {
#line 280 "AdvancedModule.cs"
                                        double csharp2cuda_temp_118;
#line 280 "AdvancedModule.cs"
                                        if (((opcode) == (4)))
                                        {
#line 281 "AdvancedModule.cs"
                                            double csharp2cuda_temp_119 = (b)[index];
#line 281 "AdvancedModule.cs"
                                            double csharp2cuda_temp_120 = (fourth)->scalar_value;
#line 281 "AdvancedModule.cs"
                                            double csharp2cuda_temp_121 = (c)[query];
#line 281 "AdvancedModule.cs"
                                            double csharp2cuda_temp_122 = (a)[index];
#line 280 "AdvancedModule.cs"
                                            csharp2cuda_temp_118 = __dadd_rn(csharp2cuda_temp_119, __dmul_rn(csharp2cuda_temp_120, fabs(__dsub_rn(csharp2cuda_temp_121, csharp2cuda_temp_122))));
                                        }
                                        else
                                        {
#line 282 "AdvancedModule.cs"
                                            double csharp2cuda_temp_123 = (b)[index];
#line 282 "AdvancedModule.cs"
                                            double csharp2cuda_temp_124 = (fourth)->scalar_value;
#line 282 "AdvancedModule.cs"
                                            double csharp2cuda_temp_125 = (c)[query];
#line 282 "AdvancedModule.cs"
                                            double csharp2cuda_temp_126 = (a)[index];
#line 280 "AdvancedModule.cs"
                                            csharp2cuda_temp_118 = __dsub_rn(csharp2cuda_temp_123, __dmul_rn(csharp2cuda_temp_124, fabs(__dsub_rn(csharp2cuda_temp_125, csharp2cuda_temp_126))));
                                        }
#line 280 "AdvancedModule.cs"
                                        double candidate = csharp2cuda_temp_118;
#line 283 "AdvancedModule.cs"
#line 283 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_127 = &(selected);
#line 283 "AdvancedModule.cs"
                                        double csharp2cuda_temp_128;
#line 283 "AdvancedModule.cs"
                                        if (((opcode) == (4)))
                                        {
#line 284 "AdvancedModule.cs"
                                            double csharp2cuda_temp_129;
#line 284 "AdvancedModule.cs"
                                            if (((selected) < (candidate)))
                                            {
#line 284 "AdvancedModule.cs"
                                                csharp2cuda_temp_129 = selected;
                                            }
                                            else
                                            {
#line 284 "AdvancedModule.cs"
                                                csharp2cuda_temp_129 = candidate;
                                            }
#line 283 "AdvancedModule.cs"
                                            csharp2cuda_temp_128 = csharp2cuda_temp_129;
                                        }
                                        else
                                        {
#line 285 "AdvancedModule.cs"
                                            double csharp2cuda_temp_130;
#line 285 "AdvancedModule.cs"
                                            if (((selected) > (candidate)))
                                            {
#line 285 "AdvancedModule.cs"
                                                csharp2cuda_temp_130 = selected;
                                            }
                                            else
                                            {
#line 285 "AdvancedModule.cs"
                                                csharp2cuda_temp_130 = candidate;
                                            }
#line 283 "AdvancedModule.cs"
                                            csharp2cuda_temp_128 = csharp2cuda_temp_130;
                                        }
                                        (*(csharp2cuda_temp_127) = csharp2cuda_temp_128);
                                    }
#line 278 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_116 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                                }
                            }
#line 287 "AdvancedModule.cs"
#line 287 "AdvancedModule.cs"
                            double* csharp2cuda_temp_131 = &((result)[query]);
                            (*(csharp2cuda_temp_131) = selected);
                        }
#line 273 "AdvancedModule.cs"
                        int* csharp2cuda_temp_113 = &(query);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                    }
                }
#line 289 "AdvancedModule.cs"
                break;
#line 290 "AdvancedModule.cs"
            case 6:
#line 291 "AdvancedModule.cs"
#line 291 "AdvancedModule.cs"
                int csharp2cuda_temp_132 = (first)->count;
                if (((csharp2cuda_temp_132) <= (0)))
#line 292 "AdvancedModule.cs"
                {
#line 293 "AdvancedModule.cs"
#line 293 "AdvancedModule.cs"
                    int* csharp2cuda_temp_133 = &((output)->valid);
                    (*(csharp2cuda_temp_133) = 0);
#line 294 "AdvancedModule.cs"
                    break;
                }
#line 296 "AdvancedModule.cs"
                {
#line 297 "AdvancedModule.cs"
                    double sum = 0.0;
#line 298 "AdvancedModule.cs"
                    {
#line 298 "AdvancedModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 298 "AdvancedModule.cs"
                            int csharp2cuda_temp_135 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_135))))
                                break;
#line 299 "AdvancedModule.cs"
                            {
#line 299 "AdvancedModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 299 "AdvancedModule.cs"
                                    int csharp2cuda_temp_137 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_137))))
                                        break;
#line 300 "AdvancedModule.cs"
#line 300 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_138 = &(sum);
#line 300 "AdvancedModule.cs"
                                    double csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
#line 300 "AdvancedModule.cs"
                                    double csharp2cuda_temp_140 = (a)[left];
#line 300 "AdvancedModule.cs"
                                    double csharp2cuda_temp_141 = (a)[right];
                                    (*(csharp2cuda_temp_138) = __dadd_rn(csharp2cuda_temp_139, fabs(__dsub_rn(csharp2cuda_temp_140, csharp2cuda_temp_141))));
#line 299 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_136 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                }
                            }
#line 298 "AdvancedModule.cs"
                            int* csharp2cuda_temp_134 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 301 "AdvancedModule.cs"
#line 301 "AdvancedModule.cs"
                    double* csharp2cuda_temp_142 = &((output)->scalar_value);
#line 302 "AdvancedModule.cs"
                    int csharp2cuda_temp_143 = (first)->count;
#line 302 "AdvancedModule.cs"
                    int csharp2cuda_temp_144 = (first)->count;
#line 301 "AdvancedModule.cs"
                    double csharp2cuda_temp_145 = __ddiv_rn(sum, __dmul_rn(__dmul_rn(2.0, ((double)(csharp2cuda_temp_143))), mathblocks_compensated_sum(a, csharp2cuda_temp_144)));
                    (*(csharp2cuda_temp_142) = csharp2cuda_temp_145);
#line 303 "AdvancedModule.cs"
                    break;
                }
#line 305 "AdvancedModule.cs"
            case 7:
#line 306 "AdvancedModule.cs"
#line 306 "AdvancedModule.cs"
                int csharp2cuda_temp_146 = (first)->count;
#line 306 "AdvancedModule.cs"
                bool csharp2cuda_temp_147 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_146, 1));
                if ((!(csharp2cuda_temp_147)))
                {
#line 307 "AdvancedModule.cs"
                    break;
                }
#line 308 "AdvancedModule.cs"
#line 308 "AdvancedModule.cs"
                int csharp2cuda_temp_148 = (first)->count;
                if (((csharp2cuda_temp_148) <= (0)))
#line 309 "AdvancedModule.cs"
                {
#line 310 "AdvancedModule.cs"
#line 310 "AdvancedModule.cs"
                    int* csharp2cuda_temp_149 = &((output)->valid);
                    (*(csharp2cuda_temp_149) = 0);
#line 311 "AdvancedModule.cs"
                    break;
                }
#line 313 "AdvancedModule.cs"
#line 313 "AdvancedModule.cs"
                double* csharp2cuda_temp_150 = &((result)[0]);
                (*(csharp2cuda_temp_150) = 0.0);
#line 314 "AdvancedModule.cs"
                {
#line 314 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 314 "AdvancedModule.cs"
                        int csharp2cuda_temp_152 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_152))))
                            break;
#line 315 "AdvancedModule.cs"
                        {
#line 316 "AdvancedModule.cs"
                            double value = (a)[index];
#line 317 "AdvancedModule.cs"
                            int position = index;
#line 318 "AdvancedModule.cs"
                            while (true)
                            {
#line 318 "AdvancedModule.cs"
                                bool csharp2cuda_temp_153;
#line 318 "AdvancedModule.cs"
                                if (((position) > (0)))
                                {
#line 318 "AdvancedModule.cs"
                                    double csharp2cuda_temp_154 = (result)[position];
#line 318 "AdvancedModule.cs"
                                    csharp2cuda_temp_153 = ((csharp2cuda_temp_154) > (value));
                                }
                                else
                                {
#line 318 "AdvancedModule.cs"
                                    csharp2cuda_temp_153 = false;
                                }
                                if (!(csharp2cuda_temp_153))
                                    break;
#line 319 "AdvancedModule.cs"
                                {
#line 320 "AdvancedModule.cs"
#line 320 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_155 = &((result)[csharp2cuda_i32_add(position, 1)]);
#line 320 "AdvancedModule.cs"
                                    double csharp2cuda_temp_156 = (result)[position];
                                    (*(csharp2cuda_temp_155) = csharp2cuda_temp_156);
#line 321 "AdvancedModule.cs"
#line 321 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_157 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_157));
                                }
                            }
#line 323 "AdvancedModule.cs"
#line 323 "AdvancedModule.cs"
                            double* csharp2cuda_temp_158 = &((result)[csharp2cuda_i32_add(position, 1)]);
                            (*(csharp2cuda_temp_158) = value);
                        }
#line 314 "AdvancedModule.cs"
                        int* csharp2cuda_temp_151 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_151));
                    }
                }
#line 325 "AdvancedModule.cs"
                {
#line 326 "AdvancedModule.cs"
                    int csharp2cuda_temp_159 = (first)->count;
#line 326 "AdvancedModule.cs"
                    double total = mathblocks_compensated_sum(csharp2cuda_pointer_add(result, 1), csharp2cuda_temp_159);
#line 327 "AdvancedModule.cs"
                    {
#line 327 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 327 "AdvancedModule.cs"
                            int csharp2cuda_temp_161 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_161))))
                                break;
#line 328 "AdvancedModule.cs"
#line 328 "AdvancedModule.cs"
                            double* csharp2cuda_temp_162 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 328 "AdvancedModule.cs"
                            double csharp2cuda_temp_163 = (result)[index];
#line 328 "AdvancedModule.cs"
                            double csharp2cuda_temp_164 = (result)[csharp2cuda_i32_add(index, 1)];
#line 328 "AdvancedModule.cs"
                            double csharp2cuda_temp_165 = __ddiv_rn(csharp2cuda_temp_164, total);
                            (*(csharp2cuda_temp_162) = __dadd_rn(csharp2cuda_temp_163, csharp2cuda_temp_165));
#line 327 "AdvancedModule.cs"
                            int* csharp2cuda_temp_160 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                        }
                    }
#line 329 "AdvancedModule.cs"
                    break;
                }
#line 331 "AdvancedModule.cs"
            case 8:
#line 332 "AdvancedModule.cs"
#line 332 "AdvancedModule.cs"
                int csharp2cuda_temp_166 = (first)->rows;
#line 332 "AdvancedModule.cs"
                int csharp2cuda_temp_167 = (first)->columns;
#line 332 "AdvancedModule.cs"
                bool csharp2cuda_temp_168;
#line 332 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_166) != (csharp2cuda_temp_167))))
                {
#line 332 "AdvancedModule.cs"
                    int csharp2cuda_temp_169 = (first)->rows;
#line 332 "AdvancedModule.cs"
                    int csharp2cuda_temp_170 = (second)->count;
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_168 = ((csharp2cuda_temp_169) != (csharp2cuda_temp_170));
                }
                else
                {
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_168 = true;
                }
#line 332 "AdvancedModule.cs"
                bool csharp2cuda_temp_171;
#line 332 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_168))
                {
#line 333 "AdvancedModule.cs"
                    int csharp2cuda_temp_172 = (first)->rows;
#line 333 "AdvancedModule.cs"
                    int csharp2cuda_temp_173 = (first)->columns;
#line 333 "AdvancedModule.cs"
                    bool csharp2cuda_temp_174 = mathblocks_advanced_transition(a, csharp2cuda_temp_172, csharp2cuda_temp_173);
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_171 = (!(csharp2cuda_temp_174));
                }
                else
                {
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_171 = true;
                }
#line 332 "AdvancedModule.cs"
                bool csharp2cuda_temp_175;
#line 332 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_171))
                {
#line 334 "AdvancedModule.cs"
                    int csharp2cuda_temp_176 = (second)->count;
#line 334 "AdvancedModule.cs"
                    bool csharp2cuda_temp_177 = mathblocks_advanced_distribution(b, csharp2cuda_temp_176);
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_175 = (!(csharp2cuda_temp_177));
                }
                else
                {
#line 332 "AdvancedModule.cs"
                    csharp2cuda_temp_175 = true;
                }
                if (csharp2cuda_temp_175)
#line 335 "AdvancedModule.cs"
                {
#line 336 "AdvancedModule.cs"
#line 336 "AdvancedModule.cs"
                    int* csharp2cuda_temp_178 = &((output)->valid);
                    (*(csharp2cuda_temp_178) = 0);
#line 337 "AdvancedModule.cs"
                    break;
                }
#line 339 "AdvancedModule.cs"
                {
#line 340 "AdvancedModule.cs"
                    double total = 0.0;
#line 341 "AdvancedModule.cs"
                    {
#line 341 "AdvancedModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 341 "AdvancedModule.cs"
                            int csharp2cuda_temp_180 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_180))))
                                break;
#line 342 "AdvancedModule.cs"
                            {
#line 342 "AdvancedModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 342 "AdvancedModule.cs"
                                    int csharp2cuda_temp_182 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_182))))
                                        break;
#line 343 "AdvancedModule.cs"
                                    {
#line 344 "AdvancedModule.cs"
                                        double csharp2cuda_temp_183 = (b)[row];
#line 344 "AdvancedModule.cs"
                                        int csharp2cuda_temp_184 = (first)->columns;
#line 344 "AdvancedModule.cs"
                                        double csharp2cuda_temp_185 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_184), column)];
#line 344 "AdvancedModule.cs"
                                        double forward = __dmul_rn(csharp2cuda_temp_183, csharp2cuda_temp_185);
#line 345 "AdvancedModule.cs"
                                        double csharp2cuda_temp_186 = (b)[column];
#line 345 "AdvancedModule.cs"
                                        int csharp2cuda_temp_187 = (first)->columns;
#line 345 "AdvancedModule.cs"
                                        double csharp2cuda_temp_188 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_187), row)];
#line 345 "AdvancedModule.cs"
                                        double reverse = __dmul_rn(csharp2cuda_temp_186, csharp2cuda_temp_188);
#line 346 "AdvancedModule.cs"
#line 346 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_189;
#line 346 "AdvancedModule.cs"
                                        if (((forward) > (0.0)))
                                        {
#line 346 "AdvancedModule.cs"
                                            csharp2cuda_temp_189 = ((reverse) == (0.0));
                                        }
                                        else
                                        {
#line 346 "AdvancedModule.cs"
                                            csharp2cuda_temp_189 = false;
                                        }
                                        if (csharp2cuda_temp_189)
#line 347 "AdvancedModule.cs"
                                        {
#line 348 "AdvancedModule.cs"
#line 348 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_190 = &((output)->valid);
                                            (*(csharp2cuda_temp_190) = 0);
#line 349 "AdvancedModule.cs"
                                            break;
                                        }
#line 351 "AdvancedModule.cs"
#line 351 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_191;
#line 351 "AdvancedModule.cs"
                                        if (((forward) > (0.0)))
                                        {
#line 351 "AdvancedModule.cs"
                                            csharp2cuda_temp_191 = ((reverse) > (0.0));
                                        }
                                        else
                                        {
#line 351 "AdvancedModule.cs"
                                            csharp2cuda_temp_191 = false;
                                        }
                                        if (csharp2cuda_temp_191)
                                        {
#line 352 "AdvancedModule.cs"
#line 352 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_192 = &(total);
#line 352 "AdvancedModule.cs"
                                            double csharp2cuda_temp_193 = *(csharp2cuda_temp_192);
#line 352 "AdvancedModule.cs"
                                            double csharp2cuda_temp_194 = __ddiv_rn(forward, reverse);
                                            (*(csharp2cuda_temp_192) = __dadd_rn(csharp2cuda_temp_193, __dmul_rn(forward, mathblocks_natural_logarithm(csharp2cuda_temp_194))));
                                        }
                                    }
#line 342 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_181 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_181));
                                }
                            }
#line 341 "AdvancedModule.cs"
                            int* csharp2cuda_temp_179 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_179));
                        }
                    }
#line 354 "AdvancedModule.cs"
#line 354 "AdvancedModule.cs"
                    double* csharp2cuda_temp_195 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_195) = total);
#line 355 "AdvancedModule.cs"
                    break;
                }
#line 357 "AdvancedModule.cs"
            case 9:
#line 358 "AdvancedModule.cs"
#line 358 "AdvancedModule.cs"
                int csharp2cuda_temp_196 = (first)->rows;
#line 358 "AdvancedModule.cs"
                bool csharp2cuda_temp_197 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_196);
                if ((!(csharp2cuda_temp_197)))
                {
#line 359 "AdvancedModule.cs"
                    break;
                }
#line 360 "AdvancedModule.cs"
#line 360 "AdvancedModule.cs"
                int csharp2cuda_temp_198 = (first)->rows;
#line 360 "AdvancedModule.cs"
                int csharp2cuda_temp_199 = (first)->columns;
#line 360 "AdvancedModule.cs"
                bool csharp2cuda_temp_200 = mathblocks_advanced_transition(a, csharp2cuda_temp_198, csharp2cuda_temp_199);
#line 360 "AdvancedModule.cs"
                bool csharp2cuda_temp_201;
#line 360 "AdvancedModule.cs"
                if (!((!(csharp2cuda_temp_200))))
                {
#line 360 "AdvancedModule.cs"
                    csharp2cuda_temp_201 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 360 "AdvancedModule.cs"
                    csharp2cuda_temp_201 = true;
                }
                if (csharp2cuda_temp_201)
#line 361 "AdvancedModule.cs"
                {
#line 362 "AdvancedModule.cs"
#line 362 "AdvancedModule.cs"
                    int* csharp2cuda_temp_202 = &((output)->valid);
                    (*(csharp2cuda_temp_202) = 0);
#line 363 "AdvancedModule.cs"
                    break;
                }
#line 365 "AdvancedModule.cs"
                {
#line 366 "AdvancedModule.cs"
                    int iterations = 0;
#line 367 "AdvancedModule.cs"
#line 367 "AdvancedModule.cs"
                    double csharp2cuda_temp_203 = (second)->scalar_value;
#line 367 "AdvancedModule.cs"
                    int* csharp2cuda_temp_204 = &(iterations);
#line 367 "AdvancedModule.cs"
                    bool csharp2cuda_temp_205 = mathblocks_sequence_positive_integer(csharp2cuda_temp_203, csharp2cuda_temp_204);
                    if ((!(csharp2cuda_temp_205)))
#line 368 "AdvancedModule.cs"
                    {
#line 369 "AdvancedModule.cs"
#line 369 "AdvancedModule.cs"
                        int* csharp2cuda_temp_206 = &((output)->valid);
                        (*(csharp2cuda_temp_206) = 0);
#line 370 "AdvancedModule.cs"
                        break;
                    }
#line 372 "AdvancedModule.cs"
                    {
#line 372 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 372 "AdvancedModule.cs"
                            int csharp2cuda_temp_208 = (first)->rows;
                            if (!(((index) < (csharp2cuda_temp_208))))
                                break;
#line 373 "AdvancedModule.cs"
#line 373 "AdvancedModule.cs"
                            double* csharp2cuda_temp_209 = &((result)[index]);
#line 373 "AdvancedModule.cs"
                            int csharp2cuda_temp_210 = (first)->rows;
#line 373 "AdvancedModule.cs"
                            double csharp2cuda_temp_211 = __ddiv_rn(1.0, ((double)(csharp2cuda_temp_210)));
                            (*(csharp2cuda_temp_209) = csharp2cuda_temp_211);
#line 372 "AdvancedModule.cs"
                            int* csharp2cuda_temp_207 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_207));
                        }
                    }
#line 374 "AdvancedModule.cs"
                    {
#line 374 "AdvancedModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 375 "AdvancedModule.cs"
                            {
#line 376 "AdvancedModule.cs"
                                {
#line 376 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 376 "AdvancedModule.cs"
                                        int csharp2cuda_temp_214 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_214))))
                                            break;
#line 377 "AdvancedModule.cs"
#line 377 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_215 = &((scratch)[index]);
                                        (*(csharp2cuda_temp_215) = 0.0);
#line 376 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_213 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_213));
                                    }
                                }
#line 378 "AdvancedModule.cs"
                                {
#line 378 "AdvancedModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 378 "AdvancedModule.cs"
                                        int csharp2cuda_temp_217 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_217))))
                                            break;
#line 379 "AdvancedModule.cs"
                                        {
#line 379 "AdvancedModule.cs"
                                            int column = 0;
                                            while (true)
                                            {
#line 379 "AdvancedModule.cs"
                                                int csharp2cuda_temp_219 = (first)->columns;
                                                if (!(((column) < (csharp2cuda_temp_219))))
                                                    break;
#line 380 "AdvancedModule.cs"
#line 380 "AdvancedModule.cs"
                                                double* csharp2cuda_temp_220 = &((scratch)[column]);
#line 380 "AdvancedModule.cs"
                                                double csharp2cuda_temp_221 = *(csharp2cuda_temp_220);
#line 380 "AdvancedModule.cs"
                                                double csharp2cuda_temp_222 = (result)[row];
#line 380 "AdvancedModule.cs"
                                                int csharp2cuda_temp_223 = (first)->columns;
#line 380 "AdvancedModule.cs"
                                                double csharp2cuda_temp_224 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_223), column)];
                                                (*(csharp2cuda_temp_220) = __dadd_rn(csharp2cuda_temp_221, __dmul_rn(csharp2cuda_temp_222, csharp2cuda_temp_224)));
#line 379 "AdvancedModule.cs"
                                                int* csharp2cuda_temp_218 = &(column);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_218));
                                            }
                                        }
#line 378 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_216 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_216));
                                    }
                                }
#line 381 "AdvancedModule.cs"
                                {
#line 381 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 381 "AdvancedModule.cs"
                                        int csharp2cuda_temp_226 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_226))))
                                            break;
#line 382 "AdvancedModule.cs"
#line 382 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_227 = &((result)[index]);
#line 382 "AdvancedModule.cs"
                                        double csharp2cuda_temp_228 = (scratch)[index];
                                        (*(csharp2cuda_temp_227) = csharp2cuda_temp_228);
#line 381 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_225 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
                                    }
                                }
                            }
#line 374 "AdvancedModule.cs"
                            int* csharp2cuda_temp_212 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_212));
                        }
                    }
#line 384 "AdvancedModule.cs"
                    break;
                }
#line 386 "AdvancedModule.cs"
            case 10:
#line 387 "AdvancedModule.cs"
#line 387 "AdvancedModule.cs"
                int csharp2cuda_temp_229 = (first)->count;
#line 387 "AdvancedModule.cs"
                bool csharp2cuda_temp_230 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_229);
                if ((!(csharp2cuda_temp_230)))
                {
#line 388 "AdvancedModule.cs"
                    break;
                }
#line 389 "AdvancedModule.cs"
#line 389 "AdvancedModule.cs"
                int csharp2cuda_temp_231 = (first)->count;
#line 389 "AdvancedModule.cs"
                bool csharp2cuda_temp_232;
#line 389 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_231) <= (0))))
                {
#line 389 "AdvancedModule.cs"
                    csharp2cuda_temp_232 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 389 "AdvancedModule.cs"
                    csharp2cuda_temp_232 = true;
                }
                if (csharp2cuda_temp_232)
#line 390 "AdvancedModule.cs"
                {
#line 391 "AdvancedModule.cs"
#line 391 "AdvancedModule.cs"
                    int* csharp2cuda_temp_233 = &((output)->valid);
                    (*(csharp2cuda_temp_233) = 0);
#line 392 "AdvancedModule.cs"
                    break;
                }
#line 394 "AdvancedModule.cs"
                {
#line 395 "AdvancedModule.cs"
                    double* means = scratch;
#line 396 "AdvancedModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
#line 396 "AdvancedModule.cs"
                    int* weights = ((int*)(csharp2cuda_pointer_add(means, csharp2cuda_temp_234)));
#line 397 "AdvancedModule.cs"
                    int csharp2cuda_temp_235 = (first)->count;
#line 397 "AdvancedModule.cs"
                    int* starts = csharp2cuda_pointer_add(weights, csharp2cuda_temp_235);
#line 398 "AdvancedModule.cs"
                    int block_count = 0;
#line 399 "AdvancedModule.cs"
                    {
#line 399 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 399 "AdvancedModule.cs"
                            int csharp2cuda_temp_237 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_237))))
                                break;
#line 400 "AdvancedModule.cs"
                            {
#line 401 "AdvancedModule.cs"
#line 401 "AdvancedModule.cs"
                                double* csharp2cuda_temp_238 = &((means)[block_count]);
#line 401 "AdvancedModule.cs"
                                double csharp2cuda_temp_239 = (a)[index];
                                (*(csharp2cuda_temp_238) = csharp2cuda_temp_239);
#line 402 "AdvancedModule.cs"
#line 402 "AdvancedModule.cs"
                                int* csharp2cuda_temp_240 = &((weights)[block_count]);
                                (*(csharp2cuda_temp_240) = 1);
#line 403 "AdvancedModule.cs"
#line 403 "AdvancedModule.cs"
                                int* csharp2cuda_temp_241 = &((starts)[block_count]);
                                (*(csharp2cuda_temp_241) = index);
#line 404 "AdvancedModule.cs"
#line 404 "AdvancedModule.cs"
                                int* csharp2cuda_temp_242 = &(block_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_242));
#line 405 "AdvancedModule.cs"
                                while (true)
                                {
#line 405 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_243;
#line 405 "AdvancedModule.cs"
                                    if (((block_count) >= (2)))
                                    {
#line 405 "AdvancedModule.cs"
                                        double csharp2cuda_temp_244 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 405 "AdvancedModule.cs"
                                        double csharp2cuda_temp_245 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 405 "AdvancedModule.cs"
                                        csharp2cuda_temp_243 = ((csharp2cuda_temp_244) > (csharp2cuda_temp_245));
                                    }
                                    else
                                    {
#line 405 "AdvancedModule.cs"
                                        csharp2cuda_temp_243 = false;
                                    }
                                    if (!(csharp2cuda_temp_243))
                                        break;
#line 406 "AdvancedModule.cs"
                                    {
#line 407 "AdvancedModule.cs"
                                        int csharp2cuda_temp_246 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 407 "AdvancedModule.cs"
                                        int csharp2cuda_temp_247 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 407 "AdvancedModule.cs"
                                        int combined_weight = csharp2cuda_i32_add(csharp2cuda_temp_246, csharp2cuda_temp_247);
#line 408 "AdvancedModule.cs"
#line 408 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_248 = &((means)[csharp2cuda_i32_sub(block_count, 2)]);
#line 409 "AdvancedModule.cs"
                                        double csharp2cuda_temp_249 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 409 "AdvancedModule.cs"
                                        int csharp2cuda_temp_250 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 410 "AdvancedModule.cs"
                                        double csharp2cuda_temp_251 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 410 "AdvancedModule.cs"
                                        int csharp2cuda_temp_252 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 409 "AdvancedModule.cs"
                                        double csharp2cuda_temp_253 = __ddiv_rn(__dadd_rn(__dmul_rn(csharp2cuda_temp_249, ((double)(csharp2cuda_temp_250))), __dmul_rn(csharp2cuda_temp_251, ((double)(csharp2cuda_temp_252)))), ((double)(combined_weight)));
                                        (*(csharp2cuda_temp_248) = csharp2cuda_temp_253);
#line 412 "AdvancedModule.cs"
#line 412 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_254 = &((weights)[csharp2cuda_i32_sub(block_count, 2)]);
                                        (*(csharp2cuda_temp_254) = combined_weight);
#line 413 "AdvancedModule.cs"
#line 413 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_255 = &(block_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_255));
                                    }
                                }
                            }
#line 399 "AdvancedModule.cs"
                            int* csharp2cuda_temp_236 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_236));
                        }
                    }
#line 416 "AdvancedModule.cs"
                    {
#line 416 "AdvancedModule.cs"
                        int block = 0;
                        while (true)
                        {
                            if (!(((block) < (block_count))))
                                break;
#line 417 "AdvancedModule.cs"
                            {
#line 418 "AdvancedModule.cs"
                                int csharp2cuda_temp_257;
#line 418 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_add(block, 1)) < (block_count)))
                                {
#line 418 "AdvancedModule.cs"
                                    csharp2cuda_temp_257 = (starts)[csharp2cuda_i32_add(block, 1)];
                                }
                                else
                                {
#line 418 "AdvancedModule.cs"
                                    csharp2cuda_temp_257 = (first)->count;
                                }
#line 418 "AdvancedModule.cs"
                                int end = csharp2cuda_temp_257;
#line 419 "AdvancedModule.cs"
                                {
#line 419 "AdvancedModule.cs"
                                    int index = (starts)[block];
                                    while (true)
                                    {
                                        if (!(((index) < (end))))
                                            break;
#line 420 "AdvancedModule.cs"
#line 420 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_259 = &((result)[index]);
#line 420 "AdvancedModule.cs"
                                        double csharp2cuda_temp_260 = (means)[block];
                                        (*(csharp2cuda_temp_259) = csharp2cuda_temp_260);
#line 419 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_258 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_258));
                                    }
                                }
                            }
#line 416 "AdvancedModule.cs"
                            int* csharp2cuda_temp_256 = &(block);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_256));
                        }
                    }
#line 422 "AdvancedModule.cs"
                    break;
                }
#line 424 "AdvancedModule.cs"
            case 11:
#line 425 "AdvancedModule.cs"
#line 425 "AdvancedModule.cs"
                int csharp2cuda_temp_261 = (first)->count;
#line 425 "AdvancedModule.cs"
                int csharp2cuda_temp_262 = (second)->count;
#line 425 "AdvancedModule.cs"
                bool csharp2cuda_temp_263;
#line 425 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_261) != (csharp2cuda_temp_262))))
                {
#line 425 "AdvancedModule.cs"
                    csharp2cuda_temp_263 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 425 "AdvancedModule.cs"
                    csharp2cuda_temp_263 = true;
                }
                if (csharp2cuda_temp_263)
#line 426 "AdvancedModule.cs"
                {
#line 427 "AdvancedModule.cs"
#line 427 "AdvancedModule.cs"
                    int* csharp2cuda_temp_264 = &((output)->valid);
                    (*(csharp2cuda_temp_264) = 0);
#line 428 "AdvancedModule.cs"
                    break;
                }
#line 430 "AdvancedModule.cs"
                {
#line 431 "AdvancedModule.cs"
                    double* left_sorted = scratch;
#line 432 "AdvancedModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 432 "AdvancedModule.cs"
                    double* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_265);
#line 433 "AdvancedModule.cs"
#line 433 "AdvancedModule.cs"
                    int csharp2cuda_temp_266 = (first)->count;
                    mathblocks_advanced_sort_descending(a, csharp2cuda_temp_266, left_sorted);
#line 434 "AdvancedModule.cs"
#line 434 "AdvancedModule.cs"
                    int csharp2cuda_temp_267 = (first)->count;
                    mathblocks_advanced_sort_descending(b, csharp2cuda_temp_267, right_sorted);
#line 435 "AdvancedModule.cs"
                    double left_sum = 0.0;
#line 436 "AdvancedModule.cs"
                    double right_sum = 0.0;
#line 437 "AdvancedModule.cs"
                    bool majorizes = true;
#line 438 "AdvancedModule.cs"
                    {
#line 438 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 438 "AdvancedModule.cs"
                            int csharp2cuda_temp_269 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_269))))
                                break;
#line 439 "AdvancedModule.cs"
                            {
#line 440 "AdvancedModule.cs"
#line 440 "AdvancedModule.cs"
                                double* csharp2cuda_temp_270 = &(left_sum);
#line 440 "AdvancedModule.cs"
                                double csharp2cuda_temp_271 = *(csharp2cuda_temp_270);
#line 440 "AdvancedModule.cs"
                                double csharp2cuda_temp_272 = (left_sorted)[index];
                                (*(csharp2cuda_temp_270) = __dadd_rn(csharp2cuda_temp_271, csharp2cuda_temp_272));
#line 441 "AdvancedModule.cs"
#line 441 "AdvancedModule.cs"
                                double* csharp2cuda_temp_273 = &(right_sum);
#line 441 "AdvancedModule.cs"
                                double csharp2cuda_temp_274 = *(csharp2cuda_temp_273);
#line 441 "AdvancedModule.cs"
                                double csharp2cuda_temp_275 = (right_sorted)[index];
                                (*(csharp2cuda_temp_273) = __dadd_rn(csharp2cuda_temp_274, csharp2cuda_temp_275));
#line 442 "AdvancedModule.cs"
#line 442 "AdvancedModule.cs"
                                int csharp2cuda_temp_276 = (first)->count;
#line 442 "AdvancedModule.cs"
                                bool csharp2cuda_temp_277;
#line 442 "AdvancedModule.cs"
                                if (((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_276, 1))))
                                {
#line 442 "AdvancedModule.cs"
                                    csharp2cuda_temp_277 = ((left_sum) < (right_sum));
                                }
                                else
                                {
#line 442 "AdvancedModule.cs"
                                    csharp2cuda_temp_277 = false;
                                }
                                if (csharp2cuda_temp_277)
                                {
#line 443 "AdvancedModule.cs"
#line 443 "AdvancedModule.cs"
                                    bool* csharp2cuda_temp_278 = &(majorizes);
                                    (*(csharp2cuda_temp_278) = false);
                                }
                            }
#line 438 "AdvancedModule.cs"
                            int* csharp2cuda_temp_268 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
                        }
                    }
#line 445 "AdvancedModule.cs"
#line 445 "AdvancedModule.cs"
                    int* csharp2cuda_temp_279 = &((output)->boolean_value);
#line 445 "AdvancedModule.cs"
                    bool csharp2cuda_temp_280;
#line 445 "AdvancedModule.cs"
                    if (majorizes)
                    {
#line 445 "AdvancedModule.cs"
                        csharp2cuda_temp_280 = ((left_sum) == (right_sum));
                    }
                    else
                    {
#line 445 "AdvancedModule.cs"
                        csharp2cuda_temp_280 = false;
                    }
#line 445 "AdvancedModule.cs"
                    int csharp2cuda_temp_281;
#line 445 "AdvancedModule.cs"
                    if (csharp2cuda_temp_280)
                    {
#line 445 "AdvancedModule.cs"
                        csharp2cuda_temp_281 = 1;
                    }
                    else
                    {
#line 445 "AdvancedModule.cs"
                        csharp2cuda_temp_281 = 0;
                    }
                    (*(csharp2cuda_temp_279) = csharp2cuda_temp_281);
#line 446 "AdvancedModule.cs"
                    break;
                }
#line 448 "AdvancedModule.cs"
            case 12:
#line 449 "AdvancedModule.cs"
#line 449 "AdvancedModule.cs"
                int csharp2cuda_temp_282 = (first)->count;
#line 449 "AdvancedModule.cs"
                bool csharp2cuda_temp_283;
#line 449 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_282) <= (0))))
                {
#line 449 "AdvancedModule.cs"
                    int csharp2cuda_temp_284 = (first)->count;
#line 449 "AdvancedModule.cs"
                    int csharp2cuda_temp_285 = (second)->count;
#line 449 "AdvancedModule.cs"
                    csharp2cuda_temp_283 = ((csharp2cuda_temp_284) != (csharp2cuda_temp_285));
                }
                else
                {
#line 449 "AdvancedModule.cs"
                    csharp2cuda_temp_283 = true;
                }
                if (csharp2cuda_temp_283)
#line 450 "AdvancedModule.cs"
                {
#line 451 "AdvancedModule.cs"
#line 451 "AdvancedModule.cs"
                    int* csharp2cuda_temp_286 = &((output)->valid);
                    (*(csharp2cuda_temp_286) = 0);
#line 452 "AdvancedModule.cs"
                    break;
                }
#line 454 "AdvancedModule.cs"
                {
#line 455 "AdvancedModule.cs"
                    double minimum = mathblocks_positive_infinity();
#line 456 "AdvancedModule.cs"
                    double maximum = (-(mathblocks_positive_infinity()));
#line 457 "AdvancedModule.cs"
                    {
#line 457 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 457 "AdvancedModule.cs"
                            int csharp2cuda_temp_288 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_288))))
                                break;
#line 458 "AdvancedModule.cs"
                            {
#line 459 "AdvancedModule.cs"
#line 459 "AdvancedModule.cs"
                                double csharp2cuda_temp_289 = (a)[index];
#line 459 "AdvancedModule.cs"
                                bool csharp2cuda_temp_290;
#line 459 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_289) <= (0.0))))
                                {
#line 459 "AdvancedModule.cs"
                                    double csharp2cuda_temp_291 = (b)[index];
#line 459 "AdvancedModule.cs"
                                    csharp2cuda_temp_290 = ((csharp2cuda_temp_291) <= (0.0));
                                }
                                else
                                {
#line 459 "AdvancedModule.cs"
                                    csharp2cuda_temp_290 = true;
                                }
                                if (csharp2cuda_temp_290)
#line 460 "AdvancedModule.cs"
                                {
#line 461 "AdvancedModule.cs"
#line 461 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_292 = &((output)->valid);
                                    (*(csharp2cuda_temp_292) = 0);
#line 462 "AdvancedModule.cs"
                                    break;
                                }
#line 464 "AdvancedModule.cs"
                                double csharp2cuda_temp_293 = (a)[index];
#line 464 "AdvancedModule.cs"
                                double csharp2cuda_temp_294 = (b)[index];
#line 464 "AdvancedModule.cs"
                                double ratio = __ddiv_rn(csharp2cuda_temp_293, csharp2cuda_temp_294);
#line 465 "AdvancedModule.cs"
#line 465 "AdvancedModule.cs"
                                double* csharp2cuda_temp_295 = &(minimum);
#line 465 "AdvancedModule.cs"
                                double csharp2cuda_temp_296;
#line 465 "AdvancedModule.cs"
                                if (((minimum) < (ratio)))
                                {
#line 465 "AdvancedModule.cs"
                                    csharp2cuda_temp_296 = minimum;
                                }
                                else
                                {
#line 465 "AdvancedModule.cs"
                                    csharp2cuda_temp_296 = ratio;
                                }
                                (*(csharp2cuda_temp_295) = csharp2cuda_temp_296);
#line 466 "AdvancedModule.cs"
#line 466 "AdvancedModule.cs"
                                double* csharp2cuda_temp_297 = &(maximum);
#line 466 "AdvancedModule.cs"
                                double csharp2cuda_temp_298;
#line 466 "AdvancedModule.cs"
                                if (((maximum) > (ratio)))
                                {
#line 466 "AdvancedModule.cs"
                                    csharp2cuda_temp_298 = maximum;
                                }
                                else
                                {
#line 466 "AdvancedModule.cs"
                                    csharp2cuda_temp_298 = ratio;
                                }
                                (*(csharp2cuda_temp_297) = csharp2cuda_temp_298);
                            }
#line 457 "AdvancedModule.cs"
                            int* csharp2cuda_temp_287 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_287));
                        }
                    }
#line 468 "AdvancedModule.cs"
#line 468 "AdvancedModule.cs"
                    double* csharp2cuda_temp_299 = &((output)->scalar_value);
#line 468 "AdvancedModule.cs"
                    double csharp2cuda_temp_300 = __ddiv_rn(maximum, minimum);
                    (*(csharp2cuda_temp_299) = mathblocks_natural_logarithm(csharp2cuda_temp_300));
#line 469 "AdvancedModule.cs"
                    break;
                }
#line 471 "AdvancedModule.cs"
            case 13:
            case 16:
#line 473 "AdvancedModule.cs"
#line 473 "AdvancedModule.cs"
                int csharp2cuda_temp_301 = (first)->count;
#line 473 "AdvancedModule.cs"
                bool csharp2cuda_temp_302 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_301);
                if ((!(csharp2cuda_temp_302)))
                {
#line 474 "AdvancedModule.cs"
                    break;
                }
#line 475 "AdvancedModule.cs"
#line 475 "AdvancedModule.cs"
                int csharp2cuda_temp_303 = (first)->count;
#line 475 "AdvancedModule.cs"
                bool csharp2cuda_temp_304;
#line 475 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_303) <= (0))))
                {
#line 475 "AdvancedModule.cs"
                    csharp2cuda_temp_304 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 475 "AdvancedModule.cs"
                    csharp2cuda_temp_304 = true;
                }
                if (csharp2cuda_temp_304)
#line 476 "AdvancedModule.cs"
                {
#line 477 "AdvancedModule.cs"
#line 477 "AdvancedModule.cs"
                    int* csharp2cuda_temp_305 = &((output)->valid);
                    (*(csharp2cuda_temp_305) = 0);
#line 478 "AdvancedModule.cs"
                    break;
                }
#line 480 "AdvancedModule.cs"
                {
#line 481 "AdvancedModule.cs"
                    int* hull = ((int*)(scratch));
#line 482 "AdvancedModule.cs"
                    int hull_count = 0;
#line 483 "AdvancedModule.cs"
                    bool concave = ((opcode) == (16));
#line 484 "AdvancedModule.cs"
                    {
#line 484 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 484 "AdvancedModule.cs"
                            int csharp2cuda_temp_307 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_307))))
                                break;
#line 485 "AdvancedModule.cs"
                            {
#line 486 "AdvancedModule.cs"
#line 486 "AdvancedModule.cs"
                                int* csharp2cuda_temp_308 = &(hull_count);
#line 486 "AdvancedModule.cs"
                                int csharp2cuda_temp_309 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_308));
#line 486 "AdvancedModule.cs"
                                int* csharp2cuda_temp_310 = &((hull)[csharp2cuda_temp_309]);
                                (*(csharp2cuda_temp_310) = index);
#line 487 "AdvancedModule.cs"
                                while (true)
                                {
                                    if (!(((hull_count) >= (3))))
                                        break;
#line 488 "AdvancedModule.cs"
                                    {
#line 489 "AdvancedModule.cs"
                                        int one = (hull)[csharp2cuda_i32_sub(hull_count, 3)];
#line 490 "AdvancedModule.cs"
                                        int middle = (hull)[csharp2cuda_i32_sub(hull_count, 2)];
#line 491 "AdvancedModule.cs"
                                        int last = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
#line 492 "AdvancedModule.cs"
                                        double csharp2cuda_temp_311 = (a)[middle];
#line 492 "AdvancedModule.cs"
                                        double csharp2cuda_temp_312 = (a)[one];
#line 492 "AdvancedModule.cs"
                                        double first_slope = __ddiv_rn(__dsub_rn(csharp2cuda_temp_311, csharp2cuda_temp_312), ((double)(csharp2cuda_i32_sub(middle, one))));
#line 493 "AdvancedModule.cs"
                                        double csharp2cuda_temp_313 = (a)[last];
#line 493 "AdvancedModule.cs"
                                        double csharp2cuda_temp_314 = (a)[middle];
#line 493 "AdvancedModule.cs"
                                        double second_slope = __ddiv_rn(__dsub_rn(csharp2cuda_temp_313, csharp2cuda_temp_314), ((double)(csharp2cuda_i32_sub(last, middle))));
#line 494 "AdvancedModule.cs"
#line 494 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_315;
#line 494 "AdvancedModule.cs"
                                        if (concave)
                                        {
#line 494 "AdvancedModule.cs"
                                            csharp2cuda_temp_315 = ((first_slope) >= (second_slope));
                                        }
                                        else
                                        {
#line 494 "AdvancedModule.cs"
                                            csharp2cuda_temp_315 = ((first_slope) <= (second_slope));
                                        }
                                        if (csharp2cuda_temp_315)
                                        {
#line 495 "AdvancedModule.cs"
                                            break;
                                        }
#line 496 "AdvancedModule.cs"
#line 496 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_316 = &((hull)[csharp2cuda_i32_sub(hull_count, 2)]);
#line 496 "AdvancedModule.cs"
                                        int csharp2cuda_temp_317 = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
                                        (*(csharp2cuda_temp_316) = csharp2cuda_temp_317);
#line 497 "AdvancedModule.cs"
#line 497 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_318 = &(hull_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_318));
                                    }
                                }
                            }
#line 484 "AdvancedModule.cs"
                            int* csharp2cuda_temp_306 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_306));
                        }
                    }
#line 500 "AdvancedModule.cs"
                    {
#line 500 "AdvancedModule.cs"
                        int segment = 1;
                        while (true)
                        {
                            if (!(((segment) < (hull_count))))
                                break;
#line 501 "AdvancedModule.cs"
                            {
#line 502 "AdvancedModule.cs"
                                int start = (hull)[csharp2cuda_i32_sub(segment, 1)];
#line 503 "AdvancedModule.cs"
                                int end = (hull)[segment];
#line 504 "AdvancedModule.cs"
                                {
#line 504 "AdvancedModule.cs"
                                    int index = start;
                                    while (true)
                                    {
                                        if (!(((index) <= (end))))
                                            break;
#line 505 "AdvancedModule.cs"
                                        {
#line 506 "AdvancedModule.cs"
                                            double weight = __ddiv_rn(((double)(csharp2cuda_i32_sub(index, start))), ((double)(csharp2cuda_i32_sub(end, start))));
#line 507 "AdvancedModule.cs"
#line 507 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_321 = &((result)[index]);
#line 507 "AdvancedModule.cs"
                                            double csharp2cuda_temp_322 = (a)[start];
#line 507 "AdvancedModule.cs"
                                            double csharp2cuda_temp_323 = (a)[end];
                                            (*(csharp2cuda_temp_321) = __dadd_rn(__dmul_rn(csharp2cuda_temp_322, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_323, weight)));
                                        }
#line 504 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_320 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_320));
                                    }
                                }
                            }
#line 500 "AdvancedModule.cs"
                            int* csharp2cuda_temp_319 = &(segment);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_319));
                        }
                    }
#line 510 "AdvancedModule.cs"
                    break;
                }
#line 512 "AdvancedModule.cs"
            case 14:
#line 513 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 514 "AdvancedModule.cs"
                {
#line 515 "AdvancedModule.cs"
#line 515 "AdvancedModule.cs"
                    int* csharp2cuda_temp_324 = &((output)->valid);
                    (*(csharp2cuda_temp_324) = 0);
#line 516 "AdvancedModule.cs"
                    break;
                }
#line 518 "AdvancedModule.cs"
                {
#line 518 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 518 "AdvancedModule.cs"
                        int csharp2cuda_temp_326 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_326))))
                            break;
#line 519 "AdvancedModule.cs"
#line 519 "AdvancedModule.cs"
                        double* csharp2cuda_temp_327 = &((scratch)[index]);
#line 519 "AdvancedModule.cs"
                        double csharp2cuda_temp_328 = (a)[index];
                        (*(csharp2cuda_temp_327) = csharp2cuda_temp_328);
#line 518 "AdvancedModule.cs"
                        int* csharp2cuda_temp_325 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_325));
                    }
                }
#line 520 "AdvancedModule.cs"
#line 520 "AdvancedModule.cs"
                int* csharp2cuda_temp_329 = &((output)->boolean_value);
                (*(csharp2cuda_temp_329) = 1);
#line 521 "AdvancedModule.cs"
                {
#line 521 "AdvancedModule.cs"
                    int order = 0;
#line 521 "AdvancedModule.cs"
                    int length = (first)->count;
                    while (true)
                    {
#line 522 "AdvancedModule.cs"
                        int csharp2cuda_temp_332 = (first)->count;
#line 522 "AdvancedModule.cs"
                        bool csharp2cuda_temp_333;
#line 522 "AdvancedModule.cs"
                        if (((order) < (csharp2cuda_temp_332)))
                        {
#line 522 "AdvancedModule.cs"
                            csharp2cuda_temp_333 = (output)->boolean_value;
                        }
                        else
                        {
#line 522 "AdvancedModule.cs"
                            csharp2cuda_temp_333 = false;
                        }
                        if (!(csharp2cuda_temp_333))
                            break;
#line 524 "AdvancedModule.cs"
                        {
#line 525 "AdvancedModule.cs"
                            double csharp2cuda_temp_334;
#line 525 "AdvancedModule.cs"
                            if (((csharp2cuda_i32_and(order, 1)) == (0)))
                            {
#line 525 "AdvancedModule.cs"
                                csharp2cuda_temp_334 = 1.0;
                            }
                            else
                            {
#line 525 "AdvancedModule.cs"
                                csharp2cuda_temp_334 = (-(1.0));
                            }
#line 525 "AdvancedModule.cs"
                            double sign = csharp2cuda_temp_334;
#line 526 "AdvancedModule.cs"
                            {
#line 526 "AdvancedModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 527 "AdvancedModule.cs"
#line 527 "AdvancedModule.cs"
                                    double csharp2cuda_temp_336 = (scratch)[index];
                                    if (((__dmul_rn(sign, csharp2cuda_temp_336)) < (0.0)))
#line 528 "AdvancedModule.cs"
                                    {
#line 529 "AdvancedModule.cs"
#line 529 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_337 = &((output)->boolean_value);
                                        (*(csharp2cuda_temp_337) = 0);
#line 530 "AdvancedModule.cs"
                                        break;
                                    }
#line 526 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_335 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                                }
                            }
#line 532 "AdvancedModule.cs"
                            {
#line 532 "AdvancedModule.cs"
                                int index = 1;
                                while (true)
                                {
#line 532 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_339 = (output)->boolean_value;
#line 532 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_340;
#line 532 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_339)
                                    {
#line 532 "AdvancedModule.cs"
                                        csharp2cuda_temp_340 = ((index) < (length));
                                    }
                                    else
                                    {
#line 532 "AdvancedModule.cs"
                                        csharp2cuda_temp_340 = false;
                                    }
                                    if (!(csharp2cuda_temp_340))
                                        break;
#line 533 "AdvancedModule.cs"
#line 533 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_341 = &((scratch)[csharp2cuda_i32_sub(index, 1)]);
#line 533 "AdvancedModule.cs"
                                    double csharp2cuda_temp_342 = (scratch)[index];
#line 533 "AdvancedModule.cs"
                                    double csharp2cuda_temp_343 = (scratch)[csharp2cuda_i32_sub(index, 1)];
                                    (*(csharp2cuda_temp_341) = __dsub_rn(csharp2cuda_temp_342, csharp2cuda_temp_343));
#line 532 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_338 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_338));
                                }
                            }
                        }
#line 523 "AdvancedModule.cs"
                        int* csharp2cuda_temp_330 = &(order);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
#line 523 "AdvancedModule.cs"
                        int* csharp2cuda_temp_331 = &(length);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_331));
                    }
                }
#line 535 "AdvancedModule.cs"
                break;
#line 536 "AdvancedModule.cs"
            case 15:
#line 537 "AdvancedModule.cs"
#line 537 "AdvancedModule.cs"
                int* csharp2cuda_temp_344 = &((output)->boolean_value);
                (*(csharp2cuda_temp_344) = 1);
#line 538 "AdvancedModule.cs"
                {
#line 538 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 538 "AdvancedModule.cs"
                        int csharp2cuda_temp_346 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_346))))
                            break;
#line 539 "AdvancedModule.cs"
#line 539 "AdvancedModule.cs"
                        double csharp2cuda_temp_347 = (a)[index];
                        if (((csharp2cuda_temp_347) < (0.0)))
                        {
#line 539 "AdvancedModule.cs"
#line 539 "AdvancedModule.cs"
                            int* csharp2cuda_temp_348 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_348) = 0);
                        }
#line 538 "AdvancedModule.cs"
                        int* csharp2cuda_temp_345 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_345));
                    }
                }
#line 540 "AdvancedModule.cs"
                {
#line 540 "AdvancedModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 540 "AdvancedModule.cs"
                        bool csharp2cuda_temp_350 = (output)->boolean_value;
#line 540 "AdvancedModule.cs"
                        bool csharp2cuda_temp_351;
#line 540 "AdvancedModule.cs"
                        if (csharp2cuda_temp_350)
                        {
#line 540 "AdvancedModule.cs"
                            int csharp2cuda_temp_352 = (first)->count;
#line 540 "AdvancedModule.cs"
                            csharp2cuda_temp_351 = ((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_352, 1)));
                        }
                        else
                        {
#line 540 "AdvancedModule.cs"
                            csharp2cuda_temp_351 = false;
                        }
                        if (!(csharp2cuda_temp_351))
                            break;
#line 541 "AdvancedModule.cs"
#line 541 "AdvancedModule.cs"
                        double csharp2cuda_temp_353 = (a)[index];
#line 541 "AdvancedModule.cs"
                        double csharp2cuda_temp_354 = (a)[index];
#line 541 "AdvancedModule.cs"
                        double csharp2cuda_temp_355 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 541 "AdvancedModule.cs"
                        double csharp2cuda_temp_356 = (a)[csharp2cuda_i32_add(index, 1)];
                        if (((__dmul_rn(csharp2cuda_temp_353, csharp2cuda_temp_354)) < (__dmul_rn(csharp2cuda_temp_355, csharp2cuda_temp_356))))
                        {
#line 542 "AdvancedModule.cs"
#line 542 "AdvancedModule.cs"
                            int* csharp2cuda_temp_357 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_357) = 0);
                        }
#line 540 "AdvancedModule.cs"
                        int* csharp2cuda_temp_349 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_349));
                    }
                }
#line 543 "AdvancedModule.cs"
                break;
#line 544 "AdvancedModule.cs"
            case 17:
#line 545 "AdvancedModule.cs"
#line 545 "AdvancedModule.cs"
                int csharp2cuda_temp_358 = (first)->count;
#line 545 "AdvancedModule.cs"
                bool csharp2cuda_temp_359 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_358);
                if ((!(csharp2cuda_temp_359)))
                {
#line 546 "AdvancedModule.cs"
                    break;
                }
#line 547 "AdvancedModule.cs"
#line 547 "AdvancedModule.cs"
                int csharp2cuda_temp_360 = (first)->count;
#line 547 "AdvancedModule.cs"
                bool csharp2cuda_temp_361 = mathblocks_advanced_distribution(a, csharp2cuda_temp_360);
                if ((!(csharp2cuda_temp_361)))
#line 548 "AdvancedModule.cs"
                {
#line 549 "AdvancedModule.cs"
#line 549 "AdvancedModule.cs"
                    int* csharp2cuda_temp_362 = &((output)->valid);
                    (*(csharp2cuda_temp_362) = 0);
#line 550 "AdvancedModule.cs"
                    break;
                }
#line 552 "AdvancedModule.cs"
                {
#line 553 "AdvancedModule.cs"
                    double survival = 1.0;
#line 554 "AdvancedModule.cs"
                    {
#line 554 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 554 "AdvancedModule.cs"
                            int csharp2cuda_temp_364 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_364))))
                                break;
#line 555 "AdvancedModule.cs"
                            {
#line 556 "AdvancedModule.cs"
#line 556 "AdvancedModule.cs"
                                double* csharp2cuda_temp_365 = &((result)[index]);
#line 556 "AdvancedModule.cs"
                                double csharp2cuda_temp_366 = (a)[index];
#line 556 "AdvancedModule.cs"
                                double csharp2cuda_temp_367 = __ddiv_rn(csharp2cuda_temp_366, survival);
                                (*(csharp2cuda_temp_365) = csharp2cuda_temp_367);
#line 557 "AdvancedModule.cs"
#line 557 "AdvancedModule.cs"
                                double* csharp2cuda_temp_368 = &(survival);
#line 557 "AdvancedModule.cs"
                                double csharp2cuda_temp_369 = *(csharp2cuda_temp_368);
#line 557 "AdvancedModule.cs"
                                double csharp2cuda_temp_370 = (a)[index];
                                (*(csharp2cuda_temp_368) = __dsub_rn(csharp2cuda_temp_369, csharp2cuda_temp_370));
                            }
#line 554 "AdvancedModule.cs"
                            int* csharp2cuda_temp_363 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
                        }
                    }
#line 559 "AdvancedModule.cs"
                    break;
                }
#line 561 "AdvancedModule.cs"
            case 18:
#line 562 "AdvancedModule.cs"
#line 562 "AdvancedModule.cs"
                int csharp2cuda_temp_371 = (first)->count;
#line 562 "AdvancedModule.cs"
                bool csharp2cuda_temp_372 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_371);
                if ((!(csharp2cuda_temp_372)))
                {
#line 563 "AdvancedModule.cs"
                    break;
                }
#line 564 "AdvancedModule.cs"
#line 564 "AdvancedModule.cs"
                int csharp2cuda_temp_373 = (first)->count;
#line 564 "AdvancedModule.cs"
                int csharp2cuda_temp_374 = (second)->count;
                if (((csharp2cuda_temp_373) != (csharp2cuda_temp_374)))
#line 565 "AdvancedModule.cs"
                {
#line 566 "AdvancedModule.cs"
#line 566 "AdvancedModule.cs"
                    int* csharp2cuda_temp_375 = &((output)->valid);
                    (*(csharp2cuda_temp_375) = 0);
#line 567 "AdvancedModule.cs"
                    break;
                }
#line 569 "AdvancedModule.cs"
                {
#line 570 "AdvancedModule.cs"
                    double survival = 1.0;
#line 571 "AdvancedModule.cs"
                    {
#line 571 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 571 "AdvancedModule.cs"
                            int csharp2cuda_temp_377 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_377))))
                                break;
#line 572 "AdvancedModule.cs"
                            {
#line 573 "AdvancedModule.cs"
#line 573 "AdvancedModule.cs"
                                double csharp2cuda_temp_378 = (a)[index];
#line 573 "AdvancedModule.cs"
                                bool csharp2cuda_temp_379;
#line 573 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_378) < (0.0))))
                                {
#line 573 "AdvancedModule.cs"
                                    double csharp2cuda_temp_380 = (b)[index];
#line 573 "AdvancedModule.cs"
                                    csharp2cuda_temp_379 = ((csharp2cuda_temp_380) <= (0.0));
                                }
                                else
                                {
#line 573 "AdvancedModule.cs"
                                    csharp2cuda_temp_379 = true;
                                }
#line 573 "AdvancedModule.cs"
                                bool csharp2cuda_temp_381;
#line 573 "AdvancedModule.cs"
                                if (!(csharp2cuda_temp_379))
                                {
#line 573 "AdvancedModule.cs"
                                    double csharp2cuda_temp_382 = (a)[index];
#line 573 "AdvancedModule.cs"
                                    double csharp2cuda_temp_383 = (b)[index];
#line 573 "AdvancedModule.cs"
                                    csharp2cuda_temp_381 = ((csharp2cuda_temp_382) > (csharp2cuda_temp_383));
                                }
                                else
                                {
#line 573 "AdvancedModule.cs"
                                    csharp2cuda_temp_381 = true;
                                }
                                if (csharp2cuda_temp_381)
#line 574 "AdvancedModule.cs"
                                {
#line 575 "AdvancedModule.cs"
#line 575 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_384 = &((output)->valid);
                                    (*(csharp2cuda_temp_384) = 0);
#line 576 "AdvancedModule.cs"
                                    break;
                                }
#line 578 "AdvancedModule.cs"
#line 578 "AdvancedModule.cs"
                                double* csharp2cuda_temp_385 = &(survival);
#line 578 "AdvancedModule.cs"
                                double csharp2cuda_temp_386 = *(csharp2cuda_temp_385);
#line 578 "AdvancedModule.cs"
                                double csharp2cuda_temp_387 = (a)[index];
#line 578 "AdvancedModule.cs"
                                double csharp2cuda_temp_388 = (b)[index];
#line 578 "AdvancedModule.cs"
                                double csharp2cuda_temp_389 = __ddiv_rn(csharp2cuda_temp_387, csharp2cuda_temp_388);
                                (*(csharp2cuda_temp_385) = __dmul_rn(csharp2cuda_temp_386, __dsub_rn(1.0, csharp2cuda_temp_389)));
#line 579 "AdvancedModule.cs"
#line 579 "AdvancedModule.cs"
                                double* csharp2cuda_temp_390 = &((result)[index]);
                                (*(csharp2cuda_temp_390) = survival);
                            }
#line 571 "AdvancedModule.cs"
                            int* csharp2cuda_temp_376 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_376));
                        }
                    }
#line 581 "AdvancedModule.cs"
                    break;
                }
        }
#line 585 "AdvancedModule.cs"
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_391 = (output)->valid;
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_392;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_391)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_392 = ((opcode) != (1));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_392 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_393;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_392)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_393 = ((opcode) != (2));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_393 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_394;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_393)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_394 = ((opcode) != (3));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_394 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_395;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_394)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_395 = ((opcode) != (4));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_395 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_396;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_395)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_396 = ((opcode) != (5));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_396 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_397;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_396)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_397 = ((opcode) != (7));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_397 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_398;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_397)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_398 = ((opcode) != (9));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_398 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_399;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_398)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_399 = ((opcode) != (10));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_399 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_400;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_399)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_400 = ((opcode) != (11));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_400 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_401;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_400)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_401 = ((opcode) != (13));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_401 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_402;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_401)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_402 = ((opcode) != (14));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_402 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_403;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_402)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_403 = ((opcode) != (15));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_403 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_404;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_403)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_404 = ((opcode) != (16));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_404 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_405;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_404)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_405 = ((opcode) != (17));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_405 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_406;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_405)
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_406 = ((opcode) != (18));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_406 = false;
        }
#line 585 "AdvancedModule.cs"
        bool csharp2cuda_temp_407;
#line 585 "AdvancedModule.cs"
        if (csharp2cuda_temp_406)
        {
#line 589 "AdvancedModule.cs"
            double csharp2cuda_temp_408 = (output)->scalar_value;
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_407 = (!(isfinite(csharp2cuda_temp_408)));
        }
        else
        {
#line 585 "AdvancedModule.cs"
            csharp2cuda_temp_407 = false;
        }
        if (csharp2cuda_temp_407)
#line 590 "AdvancedModule.cs"
        {
#line 591 "AdvancedModule.cs"
#line 591 "AdvancedModule.cs"
            int* csharp2cuda_temp_409 = &((output)->valid);
            (*(csharp2cuda_temp_409) = 0);
        }
#line 593 "AdvancedModule.cs"
#line 593 "AdvancedModule.cs"
        bool csharp2cuda_temp_410 = (output)->valid;
#line 593 "AdvancedModule.cs"
        bool csharp2cuda_temp_411;
#line 593 "AdvancedModule.cs"
        if (csharp2cuda_temp_410)
        {
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_412;
#line 594 "AdvancedModule.cs"
            if (!(((opcode) == (2))))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_412 = ((opcode) == (3));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_412 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_413;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_412))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_413 = ((opcode) == (4));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_413 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_414;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_413))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_414 = ((opcode) == (5));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_414 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_415;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_414))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_415 = ((opcode) == (7));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_415 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_416;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_415))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_416 = ((opcode) == (9));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_416 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_417;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_416))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_417 = ((opcode) == (10));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_417 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_418;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_417))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_418 = ((opcode) == (13));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_418 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_419;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_418))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_419 = ((opcode) == (16));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_419 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_420;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_419))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_420 = ((opcode) == (17));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_420 = true;
            }
#line 594 "AdvancedModule.cs"
            bool csharp2cuda_temp_421;
#line 594 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_420))
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_421 = ((opcode) == (18));
            }
            else
            {
#line 594 "AdvancedModule.cs"
                csharp2cuda_temp_421 = true;
            }
#line 593 "AdvancedModule.cs"
            csharp2cuda_temp_411 = csharp2cuda_temp_421;
        }
        else
        {
#line 593 "AdvancedModule.cs"
            csharp2cuda_temp_411 = false;
        }
        if (csharp2cuda_temp_411)
#line 597 "AdvancedModule.cs"
        {
#line 598 "AdvancedModule.cs"
            {
#line 598 "AdvancedModule.cs"
                int index = 0;
                while (true)
                {
#line 598 "AdvancedModule.cs"
                    int csharp2cuda_temp_423 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_423))))
                        break;
#line 599 "AdvancedModule.cs"
#line 599 "AdvancedModule.cs"
                    double csharp2cuda_temp_424 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_424))))
                    {
#line 599 "AdvancedModule.cs"
#line 599 "AdvancedModule.cs"
                        int* csharp2cuda_temp_425 = &((output)->valid);
                        (*(csharp2cuda_temp_425) = 0);
                    }
#line 598 "AdvancedModule.cs"
                    int* csharp2cuda_temp_422 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_422));
                }
            }
        }
    }
}

#line 82 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const double* values, int count)
#line 84 "AdvancedModule.cs"
{
#line 85 "AdvancedModule.cs"
    return mathblocks_probability_distribution(values, count);
}

#line 73 "AdvancedModule.cs"
__device__ double mathblocks_advanced_factorial(int value)
#line 75 "AdvancedModule.cs"
{
#line 76 "AdvancedModule.cs"
    double result = 1.0;
#line 77 "AdvancedModule.cs"
    {
#line 77 "AdvancedModule.cs"
        int index = 2;
        while (true)
        {
            if (!(((index) <= (value))))
                break;
#line 78 "AdvancedModule.cs"
#line 78 "AdvancedModule.cs"
            double* csharp2cuda_temp_1 = &(result);
#line 78 "AdvancedModule.cs"
            double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
            (*(csharp2cuda_temp_1) = __dmul_rn(csharp2cuda_temp_2, ((double)(index))));
#line 77 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 79 "AdvancedModule.cs"
    return result;
}

#line 49 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value)
#line 51 "AdvancedModule.cs"
{
#line 52 "AdvancedModule.cs"
    int result = 0;
#line 53 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) > (1))))
            break;
#line 54 "AdvancedModule.cs"
        {
#line 55 "AdvancedModule.cs"
#line 55 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(value);
#line 55 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_shr(csharp2cuda_temp_1, 1));
#line 56 "AdvancedModule.cs"
#line 56 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(result);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 58 "AdvancedModule.cs"
    return result;
}

#line 61 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value)
#line 63 "AdvancedModule.cs"
{
#line 64 "AdvancedModule.cs"
    int result = 0;
#line 65 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 66 "AdvancedModule.cs"
        {
#line 67 "AdvancedModule.cs"
#line 67 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(result);
#line 67 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 68 "AdvancedModule.cs"
#line 68 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 68 "AdvancedModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 70 "AdvancedModule.cs"
    return result;
}

#line 43 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value)
#line 45 "AdvancedModule.cs"
{
#line 46 "AdvancedModule.cs"
#line 46 "AdvancedModule.cs"
    bool csharp2cuda_temp_0;
#line 46 "AdvancedModule.cs"
    if (((value) > (0)))
    {
#line 46 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 46 "AdvancedModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 112 "AdvancedModule.cs"
__device__ void mathblocks_advanced_sort_descending(
    const double* values,
    int count,
    double* result)
#line 117 "AdvancedModule.cs"
{
#line 118 "AdvancedModule.cs"
    {
#line 118 "AdvancedModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 119 "AdvancedModule.cs"
            {
#line 120 "AdvancedModule.cs"
                double value = (values)[index];
#line 121 "AdvancedModule.cs"
                int position = index;
#line 122 "AdvancedModule.cs"
                while (true)
                {
#line 122 "AdvancedModule.cs"
                    bool csharp2cuda_temp_1;
#line 122 "AdvancedModule.cs"
                    if (((position) > (0)))
                    {
#line 122 "AdvancedModule.cs"
                        double csharp2cuda_temp_2 = (result)[csharp2cuda_i32_sub(position, 1)];
#line 122 "AdvancedModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) < (value));
                    }
                    else
                    {
#line 122 "AdvancedModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 123 "AdvancedModule.cs"
                    {
#line 124 "AdvancedModule.cs"
#line 124 "AdvancedModule.cs"
                        double* csharp2cuda_temp_3 = &((result)[position]);
#line 124 "AdvancedModule.cs"
                        double csharp2cuda_temp_4 = (result)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 125 "AdvancedModule.cs"
#line 125 "AdvancedModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 127 "AdvancedModule.cs"
#line 127 "AdvancedModule.cs"
                double* csharp2cuda_temp_6 = &((result)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 118 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 88 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const double* values,
    int rows,
    int columns)
#line 93 "AdvancedModule.cs"
{
#line 94 "AdvancedModule.cs"
    if (((rows) != (columns)))
    {
#line 95 "AdvancedModule.cs"
        return false;
    }
#line 96 "AdvancedModule.cs"
    {
#line 96 "AdvancedModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 97 "AdvancedModule.cs"
            {
#line 98 "AdvancedModule.cs"
                double sum = 0.0;
#line 99 "AdvancedModule.cs"
                {
#line 99 "AdvancedModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (columns))))
                            break;
#line 100 "AdvancedModule.cs"
                        {
#line 101 "AdvancedModule.cs"
                            double value = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 102 "AdvancedModule.cs"
                            if (((value) < (0.0)))
                            {
#line 103 "AdvancedModule.cs"
                                return false;
                            }
#line 104 "AdvancedModule.cs"
#line 104 "AdvancedModule.cs"
                            double* csharp2cuda_temp_2 = &(sum);
#line 104 "AdvancedModule.cs"
                            double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                            (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, value));
                        }
#line 99 "AdvancedModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 106 "AdvancedModule.cs"
                if (((fabs(__dsub_rn(sum, 1.0))) > (1E-10)))
                {
#line 107 "AdvancedModule.cs"
                    return false;
                }
            }
#line 96 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 109 "AdvancedModule.cs"
    return true;
}