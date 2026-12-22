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

#line 124 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 88 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const double* values, int count);

#line 79 "AdvancedModule.cs"
__device__ double mathblocks_advanced_factorial(int value);

#line 55 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value);

#line 67 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value);

#line 49 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value);

#line 94 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const double* values,
    int rows,
    int columns);

#line 124 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 130 "AdvancedModule.cs"
{
#line 131 "AdvancedModule.cs"
    int thread = threadIdx.x;
#line 132 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 132 "AdvancedModule.cs"
    if (((input_count) > (0)))
    {
#line 132 "AdvancedModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 132 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 132 "AdvancedModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 133 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 133 "AdvancedModule.cs"
    if (((input_count) > (1)))
    {
#line 133 "AdvancedModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 133 "AdvancedModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 133 "AdvancedModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 134 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 134 "AdvancedModule.cs"
    if (((input_count) > (2)))
    {
#line 134 "AdvancedModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 134 "AdvancedModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 134 "AdvancedModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 135 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 135 "AdvancedModule.cs"
    if (((input_count) > (3)))
    {
#line 135 "AdvancedModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 135 "AdvancedModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 135 "AdvancedModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 136 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 137 "AdvancedModule.cs"
    {
#line 138 "AdvancedModule.cs"
#line 138 "AdvancedModule.cs"
        double* csharp2cuda_temp_4 = &((output)->scalar_value);
        (*(csharp2cuda_temp_4) = 0.0);
#line 139 "AdvancedModule.cs"
#line 139 "AdvancedModule.cs"
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
        (*(csharp2cuda_temp_5) = 0);
#line 140 "AdvancedModule.cs"
#line 140 "AdvancedModule.cs"
        int* csharp2cuda_temp_6 = &((output)->rows);
        (*(csharp2cuda_temp_6) = 0);
#line 141 "AdvancedModule.cs"
#line 141 "AdvancedModule.cs"
        int* csharp2cuda_temp_7 = &((output)->columns);
        (*(csharp2cuda_temp_7) = 0);
#line 142 "AdvancedModule.cs"
#line 142 "AdvancedModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 143 "AdvancedModule.cs"
#line 143 "AdvancedModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
        (*(csharp2cuda_temp_9) = 1);
#line 144 "AdvancedModule.cs"
        {
#line 144 "AdvancedModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 145 "AdvancedModule.cs"
#line 145 "AdvancedModule.cs"
                MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 145 "AdvancedModule.cs"
                bool csharp2cuda_temp_12;
#line 145 "AdvancedModule.cs"
                if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
                {
#line 145 "AdvancedModule.cs"
                    MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 145 "AdvancedModule.cs"
                    bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 145 "AdvancedModule.cs"
                    csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
                }
                else
                {
#line 145 "AdvancedModule.cs"
                    csharp2cuda_temp_12 = true;
                }
                if (csharp2cuda_temp_12)
                {
#line 145 "AdvancedModule.cs"
#line 145 "AdvancedModule.cs"
                    int* csharp2cuda_temp_15 = &((output)->valid);
                    (*(csharp2cuda_temp_15) = 0);
                }
#line 144 "AdvancedModule.cs"
                int* csharp2cuda_temp_10 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
            }
        }
    }
#line 147 "AdvancedModule.cs"
    __syncthreads();
#line 148 "AdvancedModule.cs"
#line 148 "AdvancedModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 149 "AdvancedModule.cs"
        return;
    }
#line 151 "AdvancedModule.cs"
    double* csharp2cuda_temp_17;
#line 151 "AdvancedModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 151 "AdvancedModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 151 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 151 "AdvancedModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 151 "AdvancedModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 152 "AdvancedModule.cs"
    double* csharp2cuda_temp_19;
#line 152 "AdvancedModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 152 "AdvancedModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 152 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 152 "AdvancedModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 152 "AdvancedModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 153 "AdvancedModule.cs"
    double* csharp2cuda_temp_21;
#line 153 "AdvancedModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 153 "AdvancedModule.cs"
        csharp2cuda_temp_21 = ((double*)(nullptr));
    }
    else
    {
#line 153 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 153 "AdvancedModule.cs"
        csharp2cuda_temp_21 = ((double*)(csharp2cuda_temp_22));
    }
#line 153 "AdvancedModule.cs"
    const double* c = csharp2cuda_temp_21;
#line 154 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->data_pointer;
#line 154 "AdvancedModule.cs"
    double* result = ((double*)(csharp2cuda_temp_23));
#line 155 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->scratch_pointer;
#line 155 "AdvancedModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_24));
#line 162 "AdvancedModule.cs"
#line 162 "AdvancedModule.cs"
    bool csharp2cuda_temp_25;
#line 162 "AdvancedModule.cs"
    if (!(((opcode) == (4))))
    {
#line 162 "AdvancedModule.cs"
        csharp2cuda_temp_25 = ((opcode) == (5));
    }
    else
    {
#line 162 "AdvancedModule.cs"
        csharp2cuda_temp_25 = true;
    }
    if (csharp2cuda_temp_25)
#line 163 "AdvancedModule.cs"
    {
#line 164 "AdvancedModule.cs"
        int csharp2cuda_temp_26 = (first)->count;
#line 164 "AdvancedModule.cs"
        bool csharp2cuda_temp_27;
#line 164 "AdvancedModule.cs"
        if (!(((csharp2cuda_temp_26) <= (0))))
        {
#line 164 "AdvancedModule.cs"
            int csharp2cuda_temp_28 = (first)->count;
#line 164 "AdvancedModule.cs"
            int csharp2cuda_temp_29 = (second)->count;
#line 164 "AdvancedModule.cs"
            csharp2cuda_temp_27 = ((csharp2cuda_temp_28) != (csharp2cuda_temp_29));
        }
        else
        {
#line 164 "AdvancedModule.cs"
            csharp2cuda_temp_27 = true;
        }
#line 164 "AdvancedModule.cs"
        bool csharp2cuda_temp_30;
#line 164 "AdvancedModule.cs"
        if (!(csharp2cuda_temp_27))
        {
#line 164 "AdvancedModule.cs"
            double csharp2cuda_temp_31 = (fourth)->scalar_value;
#line 164 "AdvancedModule.cs"
            csharp2cuda_temp_30 = ((csharp2cuda_temp_31) < (0.0));
        }
        else
        {
#line 164 "AdvancedModule.cs"
            csharp2cuda_temp_30 = true;
        }
#line 164 "AdvancedModule.cs"
        bool lipschitz_invalid = csharp2cuda_temp_30;
#line 165 "AdvancedModule.cs"
#line 165 "AdvancedModule.cs"
        bool csharp2cuda_temp_32;
#line 165 "AdvancedModule.cs"
        if ((!(lipschitz_invalid)))
        {
#line 165 "AdvancedModule.cs"
            int csharp2cuda_temp_33 = (third)->count;
#line 165 "AdvancedModule.cs"
            csharp2cuda_temp_32 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_33)));
        }
        else
        {
#line 165 "AdvancedModule.cs"
            csharp2cuda_temp_32 = false;
        }
        if (csharp2cuda_temp_32)
#line 166 "AdvancedModule.cs"
        {
#line 167 "AdvancedModule.cs"
            {
#line 167 "AdvancedModule.cs"
                int query = thread;
                while (true)
                {
#line 167 "AdvancedModule.cs"
                    int csharp2cuda_temp_36 = (third)->count;
                    if (!(((query) < (csharp2cuda_temp_36))))
                        break;
#line 168 "AdvancedModule.cs"
                    {
#line 169 "AdvancedModule.cs"
                        double csharp2cuda_temp_37;
#line 169 "AdvancedModule.cs"
                        if (((opcode) == (4)))
                        {
#line 169 "AdvancedModule.cs"
                            csharp2cuda_temp_37 = mathblocks_positive_infinity();
                        }
                        else
                        {
#line 169 "AdvancedModule.cs"
                            csharp2cuda_temp_37 = (-(mathblocks_positive_infinity()));
                        }
#line 169 "AdvancedModule.cs"
                        double selected = csharp2cuda_temp_37;
#line 172 "AdvancedModule.cs"
                        {
#line 172 "AdvancedModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 172 "AdvancedModule.cs"
                                int csharp2cuda_temp_39 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_39))))
                                    break;
#line 173 "AdvancedModule.cs"
                                {
#line 174 "AdvancedModule.cs"
                                    double csharp2cuda_temp_40;
#line 174 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
                                    {
#line 175 "AdvancedModule.cs"
                                        double csharp2cuda_temp_41 = (b)[index];
#line 175 "AdvancedModule.cs"
                                        double csharp2cuda_temp_42 = (fourth)->scalar_value;
#line 175 "AdvancedModule.cs"
                                        double csharp2cuda_temp_43 = (c)[query];
#line 175 "AdvancedModule.cs"
                                        double csharp2cuda_temp_44 = (a)[index];
#line 174 "AdvancedModule.cs"
                                        csharp2cuda_temp_40 = __dadd_rn(csharp2cuda_temp_41, __dmul_rn(csharp2cuda_temp_42, fabs(__dsub_rn(csharp2cuda_temp_43, csharp2cuda_temp_44))));
                                    }
                                    else
                                    {
#line 176 "AdvancedModule.cs"
                                        double csharp2cuda_temp_45 = (b)[index];
#line 176 "AdvancedModule.cs"
                                        double csharp2cuda_temp_46 = (fourth)->scalar_value;
#line 176 "AdvancedModule.cs"
                                        double csharp2cuda_temp_47 = (c)[query];
#line 176 "AdvancedModule.cs"
                                        double csharp2cuda_temp_48 = (a)[index];
#line 174 "AdvancedModule.cs"
                                        csharp2cuda_temp_40 = __dsub_rn(csharp2cuda_temp_45, __dmul_rn(csharp2cuda_temp_46, fabs(__dsub_rn(csharp2cuda_temp_47, csharp2cuda_temp_48))));
                                    }
#line 174 "AdvancedModule.cs"
                                    double candidate = csharp2cuda_temp_40;
#line 179 "AdvancedModule.cs"
#line 179 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_49 = &(selected);
#line 179 "AdvancedModule.cs"
                                    double csharp2cuda_temp_50;
#line 179 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
                                    {
#line 179 "AdvancedModule.cs"
                                        csharp2cuda_temp_50 = mathblocks_minimum(selected, candidate);
                                    }
                                    else
                                    {
#line 179 "AdvancedModule.cs"
                                        csharp2cuda_temp_50 = mathblocks_maximum(selected, candidate);
                                    }
                                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                                }
#line 172 "AdvancedModule.cs"
                                int* csharp2cuda_temp_38 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                            }
                        }
#line 183 "AdvancedModule.cs"
#line 183 "AdvancedModule.cs"
                        double* csharp2cuda_temp_51 = &((result)[query]);
                        (*(csharp2cuda_temp_51) = selected);
                    }
#line 167 "AdvancedModule.cs"
                    int* csharp2cuda_temp_34 = &(query);
#line 167 "AdvancedModule.cs"
                    int csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
                    (*(csharp2cuda_temp_34) = csharp2cuda_i32_add(csharp2cuda_temp_35, blockDim.x));
                }
            }
        }
#line 186 "AdvancedModule.cs"
        __syncthreads();
    }
#line 189 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 190 "AdvancedModule.cs"
    {
#line 191 "AdvancedModule.cs"
        switch (opcode)
        {
#line 193 "AdvancedModule.cs"
            case 0:
#line 194 "AdvancedModule.cs"
#line 194 "AdvancedModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 194 "AdvancedModule.cs"
                bool csharp2cuda_temp_53;
#line 194 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_52) <= (0))))
                {
#line 194 "AdvancedModule.cs"
                    int csharp2cuda_temp_54 = (first)->count;
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_53 = ((csharp2cuda_temp_54) >= (31));
                }
                else
                {
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_53 = true;
                }
#line 194 "AdvancedModule.cs"
                bool csharp2cuda_temp_55;
#line 194 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_53))
                {
#line 195 "AdvancedModule.cs"
                    int csharp2cuda_temp_56 = (second)->count;
#line 195 "AdvancedModule.cs"
                    int csharp2cuda_temp_57 = (first)->count;
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_55 = ((csharp2cuda_temp_56) != (csharp2cuda_i32_shl(1, csharp2cuda_temp_57)));
                }
                else
                {
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_55 = true;
                }
#line 194 "AdvancedModule.cs"
                bool csharp2cuda_temp_58;
#line 194 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_55))
                {
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_58 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 194 "AdvancedModule.cs"
                    csharp2cuda_temp_58 = true;
                }
                if (csharp2cuda_temp_58)
#line 196 "AdvancedModule.cs"
                {
#line 197 "AdvancedModule.cs"
#line 197 "AdvancedModule.cs"
                    int* csharp2cuda_temp_59 = &((output)->valid);
                    (*(csharp2cuda_temp_59) = 0);
#line 198 "AdvancedModule.cs"
                    break;
                }
#line 200 "AdvancedModule.cs"
                {
#line 200 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 200 "AdvancedModule.cs"
                        int csharp2cuda_temp_61 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_61))))
                            break;
#line 201 "AdvancedModule.cs"
                        {
#line 202 "AdvancedModule.cs"
#line 202 "AdvancedModule.cs"
                            double csharp2cuda_temp_62 = (a)[index];
                            if (((csharp2cuda_temp_62) < (0.0)))
#line 203 "AdvancedModule.cs"
                            {
#line 204 "AdvancedModule.cs"
#line 204 "AdvancedModule.cs"
                                int* csharp2cuda_temp_63 = &((output)->valid);
                                (*(csharp2cuda_temp_63) = 0);
#line 205 "AdvancedModule.cs"
                                break;
                            }
#line 207 "AdvancedModule.cs"
                            int position = index;
#line 208 "AdvancedModule.cs"
                            while (true)
                            {
#line 208 "AdvancedModule.cs"
                                bool csharp2cuda_temp_64;
#line 208 "AdvancedModule.cs"
                                if (((position) > (0)))
                                {
#line 208 "AdvancedModule.cs"
                                    double csharp2cuda_temp_65 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 208 "AdvancedModule.cs"
                                    double csharp2cuda_temp_66 = (a)[csharp2cuda_f64_to_i32(csharp2cuda_temp_65)];
#line 208 "AdvancedModule.cs"
                                    double csharp2cuda_temp_67 = (a)[index];
#line 208 "AdvancedModule.cs"
                                    csharp2cuda_temp_64 = ((csharp2cuda_temp_66) > (csharp2cuda_temp_67));
                                }
                                else
                                {
#line 208 "AdvancedModule.cs"
                                    csharp2cuda_temp_64 = false;
                                }
                                if (!(csharp2cuda_temp_64))
                                    break;
#line 209 "AdvancedModule.cs"
                                {
#line 210 "AdvancedModule.cs"
#line 210 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_68 = &((scratch)[position]);
#line 210 "AdvancedModule.cs"
                                    double csharp2cuda_temp_69 = (scratch)[csharp2cuda_i32_sub(position, 1)];
                                    (*(csharp2cuda_temp_68) = csharp2cuda_temp_69);
#line 211 "AdvancedModule.cs"
#line 211 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_70 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_70));
                                }
                            }
#line 213 "AdvancedModule.cs"
#line 213 "AdvancedModule.cs"
                            double* csharp2cuda_temp_71 = &((scratch)[position]);
                            (*(csharp2cuda_temp_71) = ((double)(index)));
                        }
#line 200 "AdvancedModule.cs"
                        int* csharp2cuda_temp_60 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_60));
                    }
                }
#line 215 "AdvancedModule.cs"
                if ((output)->valid)
#line 216 "AdvancedModule.cs"
                {
#line 217 "AdvancedModule.cs"
                    double total = 0.0;
#line 218 "AdvancedModule.cs"
                    double previous = 0.0;
#line 219 "AdvancedModule.cs"
                    {
#line 219 "AdvancedModule.cs"
                        int position = 0;
                        while (true)
                        {
#line 219 "AdvancedModule.cs"
                            int csharp2cuda_temp_73 = (first)->count;
                            if (!(((position) < (csharp2cuda_temp_73))))
                                break;
#line 220 "AdvancedModule.cs"
                            {
#line 221 "AdvancedModule.cs"
                                int coalition = 0;
#line 222 "AdvancedModule.cs"
                                {
#line 222 "AdvancedModule.cs"
                                    int index = position;
                                    while (true)
                                    {
#line 222 "AdvancedModule.cs"
                                        int csharp2cuda_temp_75 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_75))))
                                            break;
#line 223 "AdvancedModule.cs"
#line 223 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_76 = &(coalition);
#line 223 "AdvancedModule.cs"
                                        int csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 223 "AdvancedModule.cs"
                                        double csharp2cuda_temp_78 = (scratch)[index];
                                        (*(csharp2cuda_temp_76) = csharp2cuda_i32_or(csharp2cuda_temp_77, csharp2cuda_i32_shl(1, csharp2cuda_f64_to_i32(csharp2cuda_temp_78))));
#line 222 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_74 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_74));
                                    }
                                }
#line 224 "AdvancedModule.cs"
                                double csharp2cuda_temp_79 = (scratch)[position];
#line 224 "AdvancedModule.cs"
                                int ordered = csharp2cuda_f64_to_i32(csharp2cuda_temp_79);
#line 225 "AdvancedModule.cs"
#line 225 "AdvancedModule.cs"
                                double* csharp2cuda_temp_80 = &(total);
#line 225 "AdvancedModule.cs"
                                double csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
#line 225 "AdvancedModule.cs"
                                double csharp2cuda_temp_82 = (a)[ordered];
#line 225 "AdvancedModule.cs"
                                double csharp2cuda_temp_83 = (b)[coalition];
                                (*(csharp2cuda_temp_80) = __dadd_rn(csharp2cuda_temp_81, __dmul_rn(__dsub_rn(csharp2cuda_temp_82, previous), csharp2cuda_temp_83)));
#line 226 "AdvancedModule.cs"
#line 226 "AdvancedModule.cs"
                                double* csharp2cuda_temp_84 = &(previous);
#line 226 "AdvancedModule.cs"
                                double csharp2cuda_temp_85 = (a)[ordered];
                                (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
                            }
#line 219 "AdvancedModule.cs"
                            int* csharp2cuda_temp_72 = &(position);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_72));
                        }
                    }
#line 228 "AdvancedModule.cs"
#line 228 "AdvancedModule.cs"
                    double* csharp2cuda_temp_86 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_86) = total);
                }
#line 230 "AdvancedModule.cs"
                break;
#line 231 "AdvancedModule.cs"
            case 1:
#line 232 "AdvancedModule.cs"
#line 232 "AdvancedModule.cs"
                int csharp2cuda_temp_87 = (first)->count;
#line 232 "AdvancedModule.cs"
                bool csharp2cuda_temp_88;
#line 232 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_87)))))
                {
#line 232 "AdvancedModule.cs"
                    int csharp2cuda_temp_89 = (first)->count;
#line 232 "AdvancedModule.cs"
                    csharp2cuda_temp_88 = ((csharp2cuda_temp_89) > (csharp2cuda_i32_shl(1, 12)));
                }
                else
                {
#line 232 "AdvancedModule.cs"
                    csharp2cuda_temp_88 = true;
                }
                if (csharp2cuda_temp_88)
#line 233 "AdvancedModule.cs"
                {
#line 234 "AdvancedModule.cs"
#line 234 "AdvancedModule.cs"
                    int* csharp2cuda_temp_90 = &((output)->valid);
                    (*(csharp2cuda_temp_90) = 0);
#line 235 "AdvancedModule.cs"
                    break;
                }
#line 237 "AdvancedModule.cs"
#line 237 "AdvancedModule.cs"
                int* csharp2cuda_temp_91 = &((output)->boolean_value);
                (*(csharp2cuda_temp_91) = 1);
#line 238 "AdvancedModule.cs"
                {
#line 238 "AdvancedModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 238 "AdvancedModule.cs"
                        int csharp2cuda_temp_93 = (first)->count;
#line 238 "AdvancedModule.cs"
                        bool csharp2cuda_temp_94;
#line 238 "AdvancedModule.cs"
                        if (((left) < (csharp2cuda_temp_93)))
                        {
#line 238 "AdvancedModule.cs"
                            csharp2cuda_temp_94 = (output)->boolean_value;
                        }
                        else
                        {
#line 238 "AdvancedModule.cs"
                            csharp2cuda_temp_94 = false;
                        }
                        if (!(csharp2cuda_temp_94))
                            break;
#line 239 "AdvancedModule.cs"
                        {
#line 239 "AdvancedModule.cs"
                            int right = 0;
                            while (true)
                            {
#line 239 "AdvancedModule.cs"
                                int csharp2cuda_temp_96 = (first)->count;
                                if (!(((right) < (csharp2cuda_temp_96))))
                                    break;
#line 240 "AdvancedModule.cs"
#line 240 "AdvancedModule.cs"
                                double csharp2cuda_temp_97 = (a)[left];
#line 240 "AdvancedModule.cs"
                                double csharp2cuda_temp_98 = (a)[right];
#line 240 "AdvancedModule.cs"
                                double csharp2cuda_temp_99 = (a)[csharp2cuda_i32_or(left, right)];
#line 240 "AdvancedModule.cs"
                                double csharp2cuda_temp_100 = (a)[csharp2cuda_i32_and(left, right)];
                                if (((__dadd_rn(csharp2cuda_temp_97, csharp2cuda_temp_98)) < (__dadd_rn(csharp2cuda_temp_99, csharp2cuda_temp_100))))
#line 241 "AdvancedModule.cs"
                                {
#line 242 "AdvancedModule.cs"
#line 242 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_101 = &((output)->boolean_value);
                                    (*(csharp2cuda_temp_101) = 0);
#line 243 "AdvancedModule.cs"
                                    break;
                                }
#line 239 "AdvancedModule.cs"
                                int* csharp2cuda_temp_95 = &(right);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_95));
                            }
                        }
#line 238 "AdvancedModule.cs"
                        int* csharp2cuda_temp_92 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_92));
                    }
                }
#line 245 "AdvancedModule.cs"
                break;
#line 246 "AdvancedModule.cs"
            case 2:
#line 247 "AdvancedModule.cs"
#line 247 "AdvancedModule.cs"
                int csharp2cuda_temp_102 = (first)->count;
#line 247 "AdvancedModule.cs"
                bool csharp2cuda_temp_103 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_102);
                if ((!(csharp2cuda_temp_103)))
                {
#line 248 "AdvancedModule.cs"
                    break;
                }
#line 249 "AdvancedModule.cs"
#line 249 "AdvancedModule.cs"
                int csharp2cuda_temp_104 = (first)->count;
                if ((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_104))))
#line 250 "AdvancedModule.cs"
                {
#line 251 "AdvancedModule.cs"
#line 251 "AdvancedModule.cs"
                    int* csharp2cuda_temp_105 = &((output)->valid);
                    (*(csharp2cuda_temp_105) = 0);
#line 252 "AdvancedModule.cs"
                    break;
                }
#line 254 "AdvancedModule.cs"
                {
#line 254 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 254 "AdvancedModule.cs"
                        int csharp2cuda_temp_107 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_107))))
                            break;
#line 255 "AdvancedModule.cs"
#line 255 "AdvancedModule.cs"
                        double* csharp2cuda_temp_108 = &((result)[index]);
#line 255 "AdvancedModule.cs"
                        double csharp2cuda_temp_109 = (a)[index];
                        (*(csharp2cuda_temp_108) = csharp2cuda_temp_109);
#line 254 "AdvancedModule.cs"
                        int* csharp2cuda_temp_106 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_106));
                    }
                }
#line 256 "AdvancedModule.cs"
                {
#line 256 "AdvancedModule.cs"
                    int bit = 0;
                    while (true)
                    {
#line 256 "AdvancedModule.cs"
                        int csharp2cuda_temp_111 = (first)->count;
                        if (!(((bit) < (mathblocks_advanced_log_two(csharp2cuda_temp_111)))))
                            break;
#line 257 "AdvancedModule.cs"
                        {
#line 257 "AdvancedModule.cs"
                            int mask = 0;
                            while (true)
                            {
#line 257 "AdvancedModule.cs"
                                int csharp2cuda_temp_113 = (first)->count;
                                if (!(((mask) < (csharp2cuda_temp_113))))
                                    break;
#line 258 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, bit))) != (0)))
                                {
#line 259 "AdvancedModule.cs"
#line 259 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_114 = &((result)[mask]);
#line 259 "AdvancedModule.cs"
                                    double csharp2cuda_temp_115 = *(csharp2cuda_temp_114);
#line 259 "AdvancedModule.cs"
                                    double csharp2cuda_temp_116 = (result)[csharp2cuda_i32_xor(mask, csharp2cuda_i32_shl(1, bit))];
                                    (*(csharp2cuda_temp_114) = __dsub_rn(csharp2cuda_temp_115, csharp2cuda_temp_116));
                                }
#line 257 "AdvancedModule.cs"
                                int* csharp2cuda_temp_112 = &(mask);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
                            }
                        }
#line 256 "AdvancedModule.cs"
                        int* csharp2cuda_temp_110 = &(bit);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_110));
                    }
                }
#line 260 "AdvancedModule.cs"
                break;
#line 261 "AdvancedModule.cs"
            case 3:
#line 262 "AdvancedModule.cs"
#line 262 "AdvancedModule.cs"
                int csharp2cuda_temp_117 = (first)->count;
#line 262 "AdvancedModule.cs"
                bool csharp2cuda_temp_118;
#line 262 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_117)))))
                {
#line 262 "AdvancedModule.cs"
                    int csharp2cuda_temp_119 = (first)->count;
#line 262 "AdvancedModule.cs"
                    csharp2cuda_temp_118 = ((csharp2cuda_temp_119) > (csharp2cuda_i32_shl(1, 20)));
                }
                else
                {
#line 262 "AdvancedModule.cs"
                    csharp2cuda_temp_118 = true;
                }
                if (csharp2cuda_temp_118)
#line 263 "AdvancedModule.cs"
                {
#line 264 "AdvancedModule.cs"
#line 264 "AdvancedModule.cs"
                    int* csharp2cuda_temp_120 = &((output)->valid);
                    (*(csharp2cuda_temp_120) = 0);
#line 265 "AdvancedModule.cs"
                    break;
                }
#line 267 "AdvancedModule.cs"
                {
#line 268 "AdvancedModule.cs"
                    int csharp2cuda_temp_121 = (first)->count;
#line 268 "AdvancedModule.cs"
                    int player_count = mathblocks_advanced_log_two(csharp2cuda_temp_121);
#line 269 "AdvancedModule.cs"
#line 269 "AdvancedModule.cs"
                    bool csharp2cuda_temp_122 = mathblocks_sequence_set_vector_shape(output, player_count);
                    if ((!(csharp2cuda_temp_122)))
                    {
#line 270 "AdvancedModule.cs"
                        break;
                    }
#line 271 "AdvancedModule.cs"
                    double denominator = mathblocks_advanced_factorial(player_count);
#line 272 "AdvancedModule.cs"
                    {
#line 272 "AdvancedModule.cs"
                        int player = 0;
                        while (true)
                        {
                            if (!(((player) < (player_count))))
                                break;
#line 273 "AdvancedModule.cs"
                            {
#line 274 "AdvancedModule.cs"
#line 274 "AdvancedModule.cs"
                                double* csharp2cuda_temp_124 = &((result)[player]);
                                (*(csharp2cuda_temp_124) = 0.0);
#line 275 "AdvancedModule.cs"
                                {
#line 275 "AdvancedModule.cs"
                                    int coalition = 0;
                                    while (true)
                                    {
#line 275 "AdvancedModule.cs"
                                        int csharp2cuda_temp_126 = (first)->count;
                                        if (!(((coalition) < (csharp2cuda_temp_126))))
                                            break;
#line 276 "AdvancedModule.cs"
                                        {
#line 277 "AdvancedModule.cs"
                                            if (((csharp2cuda_i32_and(coalition, csharp2cuda_i32_shl(1, player))) != (0)))
                                            {
#line 278 "AdvancedModule.cs"
                                                goto csharp2cuda_for_continue_11;
                                            }
#line 279 "AdvancedModule.cs"
                                            int size = mathblocks_advanced_popcount(coalition);
#line 280 "AdvancedModule.cs"
                                            double weight = __ddiv_rn(__dmul_rn(mathblocks_advanced_factorial(size), mathblocks_advanced_factorial(csharp2cuda_i32_sub(csharp2cuda_i32_sub(player_count, size), 1))), denominator);
#line 283 "AdvancedModule.cs"
#line 283 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_127 = &((result)[player]);
#line 283 "AdvancedModule.cs"
                                            double csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
#line 284 "AdvancedModule.cs"
                                            double csharp2cuda_temp_129 = (a)[csharp2cuda_i32_or(coalition, csharp2cuda_i32_shl(1, player))];
#line 284 "AdvancedModule.cs"
                                            double csharp2cuda_temp_130 = (a)[coalition];
                                            (*(csharp2cuda_temp_127) = __dadd_rn(csharp2cuda_temp_128, __dmul_rn(weight, __dsub_rn(csharp2cuda_temp_129, csharp2cuda_temp_130))));
                                        }
                                        csharp2cuda_for_continue_11:
#line 275 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_125 = &(coalition);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_125));
                                    }
                                }
                            }
#line 272 "AdvancedModule.cs"
                            int* csharp2cuda_temp_123 = &(player);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                        }
                    }
#line 287 "AdvancedModule.cs"
                    break;
                }
#line 289 "AdvancedModule.cs"
            case 4:
            case 5:
#line 291 "AdvancedModule.cs"
#line 291 "AdvancedModule.cs"
                int csharp2cuda_temp_131 = (third)->count;
#line 291 "AdvancedModule.cs"
                bool csharp2cuda_temp_132 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_131);
                if ((!(csharp2cuda_temp_132)))
                {
#line 292 "AdvancedModule.cs"
                    break;
                }
#line 293 "AdvancedModule.cs"
#line 293 "AdvancedModule.cs"
                int csharp2cuda_temp_133 = (first)->count;
#line 293 "AdvancedModule.cs"
                bool csharp2cuda_temp_134;
#line 293 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_133) <= (0))))
                {
#line 293 "AdvancedModule.cs"
                    int csharp2cuda_temp_135 = (first)->count;
#line 293 "AdvancedModule.cs"
                    int csharp2cuda_temp_136 = (second)->count;
#line 293 "AdvancedModule.cs"
                    csharp2cuda_temp_134 = ((csharp2cuda_temp_135) != (csharp2cuda_temp_136));
                }
                else
                {
#line 293 "AdvancedModule.cs"
                    csharp2cuda_temp_134 = true;
                }
#line 293 "AdvancedModule.cs"
                bool csharp2cuda_temp_137;
#line 293 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_134))
                {
#line 293 "AdvancedModule.cs"
                    double csharp2cuda_temp_138 = (fourth)->scalar_value;
#line 293 "AdvancedModule.cs"
                    csharp2cuda_temp_137 = ((csharp2cuda_temp_138) < (0.0));
                }
                else
                {
#line 293 "AdvancedModule.cs"
                    csharp2cuda_temp_137 = true;
                }
                if (csharp2cuda_temp_137)
#line 294 "AdvancedModule.cs"
                {
#line 295 "AdvancedModule.cs"
#line 295 "AdvancedModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
#line 296 "AdvancedModule.cs"
                    break;
                }
#line 298 "AdvancedModule.cs"
                break;
#line 299 "AdvancedModule.cs"
            case 6:
#line 300 "AdvancedModule.cs"
#line 300 "AdvancedModule.cs"
                int csharp2cuda_temp_140 = (first)->count;
                if (((csharp2cuda_temp_140) <= (0)))
#line 301 "AdvancedModule.cs"
                {
#line 302 "AdvancedModule.cs"
#line 302 "AdvancedModule.cs"
                    int* csharp2cuda_temp_141 = &((output)->valid);
                    (*(csharp2cuda_temp_141) = 0);
#line 303 "AdvancedModule.cs"
                    break;
                }
#line 305 "AdvancedModule.cs"
                {
#line 306 "AdvancedModule.cs"
                    double sum = 0.0;
#line 307 "AdvancedModule.cs"
                    {
#line 307 "AdvancedModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 307 "AdvancedModule.cs"
                            int csharp2cuda_temp_143 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_143))))
                                break;
#line 308 "AdvancedModule.cs"
                            {
#line 308 "AdvancedModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 308 "AdvancedModule.cs"
                                    int csharp2cuda_temp_145 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_145))))
                                        break;
#line 309 "AdvancedModule.cs"
#line 309 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_146 = &(sum);
#line 309 "AdvancedModule.cs"
                                    double csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
#line 309 "AdvancedModule.cs"
                                    double csharp2cuda_temp_148 = (a)[left];
#line 309 "AdvancedModule.cs"
                                    double csharp2cuda_temp_149 = (a)[right];
                                    (*(csharp2cuda_temp_146) = __dadd_rn(csharp2cuda_temp_147, fabs(__dsub_rn(csharp2cuda_temp_148, csharp2cuda_temp_149))));
#line 308 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_144 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
                                }
                            }
#line 307 "AdvancedModule.cs"
                            int* csharp2cuda_temp_142 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                        }
                    }
#line 310 "AdvancedModule.cs"
#line 310 "AdvancedModule.cs"
                    double* csharp2cuda_temp_150 = &((output)->scalar_value);
#line 311 "AdvancedModule.cs"
                    int csharp2cuda_temp_151 = (first)->count;
#line 311 "AdvancedModule.cs"
                    int csharp2cuda_temp_152 = (first)->count;
#line 310 "AdvancedModule.cs"
                    double csharp2cuda_temp_153 = __ddiv_rn(sum, __dmul_rn(__dmul_rn(2.0, ((double)(csharp2cuda_temp_151))), mathblocks_compensated_sum(a, csharp2cuda_temp_152)));
                    (*(csharp2cuda_temp_150) = csharp2cuda_temp_153);
#line 312 "AdvancedModule.cs"
                    break;
                }
#line 314 "AdvancedModule.cs"
            case 7:
#line 315 "AdvancedModule.cs"
#line 315 "AdvancedModule.cs"
                int csharp2cuda_temp_154 = (first)->count;
#line 315 "AdvancedModule.cs"
                bool csharp2cuda_temp_155 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_154, 1));
                if ((!(csharp2cuda_temp_155)))
                {
#line 316 "AdvancedModule.cs"
                    break;
                }
#line 317 "AdvancedModule.cs"
#line 317 "AdvancedModule.cs"
                int csharp2cuda_temp_156 = (first)->count;
#line 317 "AdvancedModule.cs"
                bool csharp2cuda_temp_157;
#line 317 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_156) <= (0))))
                {
#line 317 "AdvancedModule.cs"
                    csharp2cuda_temp_157 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 317 "AdvancedModule.cs"
                    csharp2cuda_temp_157 = true;
                }
                if (csharp2cuda_temp_157)
#line 318 "AdvancedModule.cs"
                {
#line 319 "AdvancedModule.cs"
#line 319 "AdvancedModule.cs"
                    int* csharp2cuda_temp_158 = &((output)->valid);
                    (*(csharp2cuda_temp_158) = 0);
#line 320 "AdvancedModule.cs"
                    break;
                }
#line 322 "AdvancedModule.cs"
#line 322 "AdvancedModule.cs"
                double* csharp2cuda_temp_159 = &((result)[0]);
                (*(csharp2cuda_temp_159) = 0.0);
#line 323 "AdvancedModule.cs"
                {
#line 323 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 323 "AdvancedModule.cs"
                        int csharp2cuda_temp_161 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_161))))
                            break;
#line 324 "AdvancedModule.cs"
#line 324 "AdvancedModule.cs"
                        double* csharp2cuda_temp_162 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 324 "AdvancedModule.cs"
                        double csharp2cuda_temp_163 = (a)[index];
                        (*(csharp2cuda_temp_162) = csharp2cuda_temp_163);
#line 323 "AdvancedModule.cs"
                        int* csharp2cuda_temp_160 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                    }
                }
#line 325 "AdvancedModule.cs"
                {
#line 326 "AdvancedModule.cs"
                    int csharp2cuda_temp_164 = (first)->count;
#line 326 "AdvancedModule.cs"
                    double* sorted = mathblocks_stable_merge_sort(csharp2cuda_pointer_add(result, 1), scratch, csharp2cuda_temp_164, false);
#line 327 "AdvancedModule.cs"
                    if (((((void*)(sorted))) != (((void*)(csharp2cuda_pointer_add(result, 1))))))
                    {
#line 328 "AdvancedModule.cs"
                        {
#line 328 "AdvancedModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 328 "AdvancedModule.cs"
                                int csharp2cuda_temp_166 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_166))))
                                    break;
#line 329 "AdvancedModule.cs"
#line 329 "AdvancedModule.cs"
                                double* csharp2cuda_temp_167 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 329 "AdvancedModule.cs"
                                double csharp2cuda_temp_168 = (sorted)[index];
                                (*(csharp2cuda_temp_167) = csharp2cuda_temp_168);
#line 328 "AdvancedModule.cs"
                                int* csharp2cuda_temp_165 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_165));
                            }
                        }
                    }
                }
#line 331 "AdvancedModule.cs"
                {
#line 332 "AdvancedModule.cs"
                    int csharp2cuda_temp_169 = (first)->count;
#line 332 "AdvancedModule.cs"
                    double total = mathblocks_compensated_sum(csharp2cuda_pointer_add(result, 1), csharp2cuda_temp_169);
#line 333 "AdvancedModule.cs"
                    {
#line 333 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 333 "AdvancedModule.cs"
                            int csharp2cuda_temp_171 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_171))))
                                break;
#line 334 "AdvancedModule.cs"
#line 334 "AdvancedModule.cs"
                            double* csharp2cuda_temp_172 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 334 "AdvancedModule.cs"
                            double csharp2cuda_temp_173 = (result)[index];
#line 334 "AdvancedModule.cs"
                            double csharp2cuda_temp_174 = (result)[csharp2cuda_i32_add(index, 1)];
#line 334 "AdvancedModule.cs"
                            double csharp2cuda_temp_175 = __ddiv_rn(csharp2cuda_temp_174, total);
                            (*(csharp2cuda_temp_172) = __dadd_rn(csharp2cuda_temp_173, csharp2cuda_temp_175));
#line 333 "AdvancedModule.cs"
                            int* csharp2cuda_temp_170 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
                        }
                    }
#line 335 "AdvancedModule.cs"
                    break;
                }
#line 337 "AdvancedModule.cs"
            case 8:
#line 338 "AdvancedModule.cs"
#line 338 "AdvancedModule.cs"
                int csharp2cuda_temp_176 = (first)->rows;
#line 338 "AdvancedModule.cs"
                int csharp2cuda_temp_177 = (first)->columns;
#line 338 "AdvancedModule.cs"
                bool csharp2cuda_temp_178;
#line 338 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_176) != (csharp2cuda_temp_177))))
                {
#line 338 "AdvancedModule.cs"
                    int csharp2cuda_temp_179 = (first)->rows;
#line 338 "AdvancedModule.cs"
                    int csharp2cuda_temp_180 = (second)->count;
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_178 = ((csharp2cuda_temp_179) != (csharp2cuda_temp_180));
                }
                else
                {
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_178 = true;
                }
#line 338 "AdvancedModule.cs"
                bool csharp2cuda_temp_181;
#line 338 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_178))
                {
#line 339 "AdvancedModule.cs"
                    int csharp2cuda_temp_182 = (first)->rows;
#line 339 "AdvancedModule.cs"
                    int csharp2cuda_temp_183 = (first)->columns;
#line 339 "AdvancedModule.cs"
                    bool csharp2cuda_temp_184 = mathblocks_advanced_transition(a, csharp2cuda_temp_182, csharp2cuda_temp_183);
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_181 = (!(csharp2cuda_temp_184));
                }
                else
                {
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_181 = true;
                }
#line 338 "AdvancedModule.cs"
                bool csharp2cuda_temp_185;
#line 338 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_181))
                {
#line 340 "AdvancedModule.cs"
                    int csharp2cuda_temp_186 = (second)->count;
#line 340 "AdvancedModule.cs"
                    bool csharp2cuda_temp_187 = mathblocks_advanced_distribution(b, csharp2cuda_temp_186);
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_185 = (!(csharp2cuda_temp_187));
                }
                else
                {
#line 338 "AdvancedModule.cs"
                    csharp2cuda_temp_185 = true;
                }
                if (csharp2cuda_temp_185)
#line 341 "AdvancedModule.cs"
                {
#line 342 "AdvancedModule.cs"
#line 342 "AdvancedModule.cs"
                    int* csharp2cuda_temp_188 = &((output)->valid);
                    (*(csharp2cuda_temp_188) = 0);
#line 343 "AdvancedModule.cs"
                    break;
                }
#line 345 "AdvancedModule.cs"
                {
#line 346 "AdvancedModule.cs"
                    double total = 0.0;
#line 347 "AdvancedModule.cs"
                    {
#line 347 "AdvancedModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 347 "AdvancedModule.cs"
                            int csharp2cuda_temp_190 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_190))))
                                break;
#line 348 "AdvancedModule.cs"
                            {
#line 348 "AdvancedModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 348 "AdvancedModule.cs"
                                    int csharp2cuda_temp_192 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_192))))
                                        break;
#line 349 "AdvancedModule.cs"
                                    {
#line 350 "AdvancedModule.cs"
                                        double csharp2cuda_temp_193 = (b)[row];
#line 350 "AdvancedModule.cs"
                                        int csharp2cuda_temp_194 = (first)->columns;
#line 350 "AdvancedModule.cs"
                                        double csharp2cuda_temp_195 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_194), column)];
#line 350 "AdvancedModule.cs"
                                        double forward = __dmul_rn(csharp2cuda_temp_193, csharp2cuda_temp_195);
#line 351 "AdvancedModule.cs"
                                        double csharp2cuda_temp_196 = (b)[column];
#line 351 "AdvancedModule.cs"
                                        int csharp2cuda_temp_197 = (first)->columns;
#line 351 "AdvancedModule.cs"
                                        double csharp2cuda_temp_198 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_197), row)];
#line 351 "AdvancedModule.cs"
                                        double reverse = __dmul_rn(csharp2cuda_temp_196, csharp2cuda_temp_198);
#line 352 "AdvancedModule.cs"
#line 352 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_199;
#line 352 "AdvancedModule.cs"
                                        if (((forward) > (0.0)))
                                        {
#line 352 "AdvancedModule.cs"
                                            csharp2cuda_temp_199 = ((reverse) == (0.0));
                                        }
                                        else
                                        {
#line 352 "AdvancedModule.cs"
                                            csharp2cuda_temp_199 = false;
                                        }
                                        if (csharp2cuda_temp_199)
#line 353 "AdvancedModule.cs"
                                        {
#line 354 "AdvancedModule.cs"
#line 354 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_200 = &((output)->valid);
                                            (*(csharp2cuda_temp_200) = 0);
#line 355 "AdvancedModule.cs"
                                            break;
                                        }
#line 357 "AdvancedModule.cs"
#line 357 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_201;
#line 357 "AdvancedModule.cs"
                                        if (((forward) > (0.0)))
                                        {
#line 357 "AdvancedModule.cs"
                                            csharp2cuda_temp_201 = ((reverse) > (0.0));
                                        }
                                        else
                                        {
#line 357 "AdvancedModule.cs"
                                            csharp2cuda_temp_201 = false;
                                        }
                                        if (csharp2cuda_temp_201)
                                        {
#line 358 "AdvancedModule.cs"
#line 358 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_202 = &(total);
#line 358 "AdvancedModule.cs"
                                            double csharp2cuda_temp_203 = *(csharp2cuda_temp_202);
#line 358 "AdvancedModule.cs"
                                            double csharp2cuda_temp_204 = __ddiv_rn(forward, reverse);
                                            (*(csharp2cuda_temp_202) = __dadd_rn(csharp2cuda_temp_203, __dmul_rn(forward, mathblocks_natural_logarithm(csharp2cuda_temp_204))));
                                        }
                                    }
#line 348 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_191 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_191));
                                }
                            }
#line 347 "AdvancedModule.cs"
                            int* csharp2cuda_temp_189 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_189));
                        }
                    }
#line 360 "AdvancedModule.cs"
#line 360 "AdvancedModule.cs"
                    double* csharp2cuda_temp_205 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_205) = total);
#line 361 "AdvancedModule.cs"
                    break;
                }
#line 363 "AdvancedModule.cs"
            case 9:
#line 364 "AdvancedModule.cs"
#line 364 "AdvancedModule.cs"
                int csharp2cuda_temp_206 = (first)->rows;
#line 364 "AdvancedModule.cs"
                bool csharp2cuda_temp_207 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_206);
                if ((!(csharp2cuda_temp_207)))
                {
#line 365 "AdvancedModule.cs"
                    break;
                }
#line 366 "AdvancedModule.cs"
#line 366 "AdvancedModule.cs"
                int csharp2cuda_temp_208 = (first)->rows;
#line 366 "AdvancedModule.cs"
                int csharp2cuda_temp_209 = (first)->columns;
#line 366 "AdvancedModule.cs"
                bool csharp2cuda_temp_210 = mathblocks_advanced_transition(a, csharp2cuda_temp_208, csharp2cuda_temp_209);
#line 366 "AdvancedModule.cs"
                bool csharp2cuda_temp_211;
#line 366 "AdvancedModule.cs"
                if (!((!(csharp2cuda_temp_210))))
                {
#line 366 "AdvancedModule.cs"
                    csharp2cuda_temp_211 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 366 "AdvancedModule.cs"
                    csharp2cuda_temp_211 = true;
                }
                if (csharp2cuda_temp_211)
#line 367 "AdvancedModule.cs"
                {
#line 368 "AdvancedModule.cs"
#line 368 "AdvancedModule.cs"
                    int* csharp2cuda_temp_212 = &((output)->valid);
                    (*(csharp2cuda_temp_212) = 0);
#line 369 "AdvancedModule.cs"
                    break;
                }
#line 371 "AdvancedModule.cs"
                {
#line 372 "AdvancedModule.cs"
                    int iterations = 0;
#line 373 "AdvancedModule.cs"
#line 373 "AdvancedModule.cs"
                    double csharp2cuda_temp_213 = (second)->scalar_value;
#line 373 "AdvancedModule.cs"
                    int* csharp2cuda_temp_214 = &(iterations);
#line 373 "AdvancedModule.cs"
                    bool csharp2cuda_temp_215 = mathblocks_sequence_positive_integer(csharp2cuda_temp_213, csharp2cuda_temp_214);
#line 373 "AdvancedModule.cs"
                    bool csharp2cuda_temp_216;
#line 373 "AdvancedModule.cs"
                    if (!((!(csharp2cuda_temp_215))))
                    {
#line 373 "AdvancedModule.cs"
                        csharp2cuda_temp_216 = ((iterations) > (10000));
                    }
                    else
                    {
#line 373 "AdvancedModule.cs"
                        csharp2cuda_temp_216 = true;
                    }
                    if (csharp2cuda_temp_216)
#line 374 "AdvancedModule.cs"
                    {
#line 375 "AdvancedModule.cs"
#line 375 "AdvancedModule.cs"
                        int* csharp2cuda_temp_217 = &((output)->valid);
                        (*(csharp2cuda_temp_217) = 0);
#line 376 "AdvancedModule.cs"
                        break;
                    }
#line 378 "AdvancedModule.cs"
                    {
#line 378 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 378 "AdvancedModule.cs"
                            int csharp2cuda_temp_219 = (first)->rows;
                            if (!(((index) < (csharp2cuda_temp_219))))
                                break;
#line 379 "AdvancedModule.cs"
#line 379 "AdvancedModule.cs"
                            double* csharp2cuda_temp_220 = &((result)[index]);
#line 379 "AdvancedModule.cs"
                            int csharp2cuda_temp_221 = (first)->rows;
#line 379 "AdvancedModule.cs"
                            double csharp2cuda_temp_222 = __ddiv_rn(1.0, ((double)(csharp2cuda_temp_221)));
                            (*(csharp2cuda_temp_220) = csharp2cuda_temp_222);
#line 378 "AdvancedModule.cs"
                            int* csharp2cuda_temp_218 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_218));
                        }
                    }
#line 380 "AdvancedModule.cs"
                    {
#line 380 "AdvancedModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 381 "AdvancedModule.cs"
                            {
#line 382 "AdvancedModule.cs"
                                {
#line 382 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 382 "AdvancedModule.cs"
                                        int csharp2cuda_temp_225 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_225))))
                                            break;
#line 383 "AdvancedModule.cs"
#line 383 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_226 = &((scratch)[index]);
                                        (*(csharp2cuda_temp_226) = 0.0);
#line 382 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_224 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_224));
                                    }
                                }
#line 384 "AdvancedModule.cs"
                                {
#line 384 "AdvancedModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 384 "AdvancedModule.cs"
                                        int csharp2cuda_temp_228 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_228))))
                                            break;
#line 385 "AdvancedModule.cs"
                                        {
#line 385 "AdvancedModule.cs"
                                            int column = 0;
                                            while (true)
                                            {
#line 385 "AdvancedModule.cs"
                                                int csharp2cuda_temp_230 = (first)->columns;
                                                if (!(((column) < (csharp2cuda_temp_230))))
                                                    break;
#line 386 "AdvancedModule.cs"
#line 386 "AdvancedModule.cs"
                                                double* csharp2cuda_temp_231 = &((scratch)[column]);
#line 386 "AdvancedModule.cs"
                                                double csharp2cuda_temp_232 = *(csharp2cuda_temp_231);
#line 386 "AdvancedModule.cs"
                                                double csharp2cuda_temp_233 = (result)[row];
#line 386 "AdvancedModule.cs"
                                                int csharp2cuda_temp_234 = (first)->columns;
#line 386 "AdvancedModule.cs"
                                                double csharp2cuda_temp_235 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_234), column)];
                                                (*(csharp2cuda_temp_231) = __dadd_rn(csharp2cuda_temp_232, __dmul_rn(csharp2cuda_temp_233, csharp2cuda_temp_235)));
#line 385 "AdvancedModule.cs"
                                                int* csharp2cuda_temp_229 = &(column);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
                                            }
                                        }
#line 384 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_227 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
                                    }
                                }
#line 387 "AdvancedModule.cs"
                                {
#line 387 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 387 "AdvancedModule.cs"
                                        int csharp2cuda_temp_237 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_237))))
                                            break;
#line 388 "AdvancedModule.cs"
#line 388 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_238 = &((result)[index]);
#line 388 "AdvancedModule.cs"
                                        double csharp2cuda_temp_239 = (scratch)[index];
                                        (*(csharp2cuda_temp_238) = csharp2cuda_temp_239);
#line 387 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_236 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_236));
                                    }
                                }
                            }
#line 380 "AdvancedModule.cs"
                            int* csharp2cuda_temp_223 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_223));
                        }
                    }
#line 390 "AdvancedModule.cs"
                    break;
                }
#line 392 "AdvancedModule.cs"
            case 10:
#line 393 "AdvancedModule.cs"
#line 393 "AdvancedModule.cs"
                int csharp2cuda_temp_240 = (first)->count;
#line 393 "AdvancedModule.cs"
                bool csharp2cuda_temp_241 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_240);
                if ((!(csharp2cuda_temp_241)))
                {
#line 394 "AdvancedModule.cs"
                    break;
                }
#line 395 "AdvancedModule.cs"
#line 395 "AdvancedModule.cs"
                int csharp2cuda_temp_242 = (first)->count;
#line 395 "AdvancedModule.cs"
                bool csharp2cuda_temp_243;
#line 395 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_242) <= (0))))
                {
#line 395 "AdvancedModule.cs"
                    csharp2cuda_temp_243 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 395 "AdvancedModule.cs"
                    csharp2cuda_temp_243 = true;
                }
                if (csharp2cuda_temp_243)
#line 396 "AdvancedModule.cs"
                {
#line 397 "AdvancedModule.cs"
#line 397 "AdvancedModule.cs"
                    int* csharp2cuda_temp_244 = &((output)->valid);
                    (*(csharp2cuda_temp_244) = 0);
#line 398 "AdvancedModule.cs"
                    break;
                }
#line 400 "AdvancedModule.cs"
                {
#line 401 "AdvancedModule.cs"
                    double* means = scratch;
#line 402 "AdvancedModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
#line 402 "AdvancedModule.cs"
                    int* weights = ((int*)(csharp2cuda_pointer_add(means, csharp2cuda_temp_245)));
#line 403 "AdvancedModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 403 "AdvancedModule.cs"
                    int* starts = csharp2cuda_pointer_add(weights, csharp2cuda_temp_246);
#line 404 "AdvancedModule.cs"
                    int block_count = 0;
#line 405 "AdvancedModule.cs"
                    {
#line 405 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 405 "AdvancedModule.cs"
                            int csharp2cuda_temp_248 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_248))))
                                break;
#line 406 "AdvancedModule.cs"
                            {
#line 407 "AdvancedModule.cs"
#line 407 "AdvancedModule.cs"
                                double* csharp2cuda_temp_249 = &((means)[block_count]);
#line 407 "AdvancedModule.cs"
                                double csharp2cuda_temp_250 = (a)[index];
                                (*(csharp2cuda_temp_249) = csharp2cuda_temp_250);
#line 408 "AdvancedModule.cs"
#line 408 "AdvancedModule.cs"
                                int* csharp2cuda_temp_251 = &((weights)[block_count]);
                                (*(csharp2cuda_temp_251) = 1);
#line 409 "AdvancedModule.cs"
#line 409 "AdvancedModule.cs"
                                int* csharp2cuda_temp_252 = &((starts)[block_count]);
                                (*(csharp2cuda_temp_252) = index);
#line 410 "AdvancedModule.cs"
#line 410 "AdvancedModule.cs"
                                int* csharp2cuda_temp_253 = &(block_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_253));
#line 411 "AdvancedModule.cs"
                                while (true)
                                {
#line 411 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_254;
#line 411 "AdvancedModule.cs"
                                    if (((block_count) >= (2)))
                                    {
#line 411 "AdvancedModule.cs"
                                        double csharp2cuda_temp_255 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 411 "AdvancedModule.cs"
                                        double csharp2cuda_temp_256 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 411 "AdvancedModule.cs"
                                        csharp2cuda_temp_254 = ((csharp2cuda_temp_255) > (csharp2cuda_temp_256));
                                    }
                                    else
                                    {
#line 411 "AdvancedModule.cs"
                                        csharp2cuda_temp_254 = false;
                                    }
                                    if (!(csharp2cuda_temp_254))
                                        break;
#line 412 "AdvancedModule.cs"
                                    {
#line 413 "AdvancedModule.cs"
                                        int csharp2cuda_temp_257 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 413 "AdvancedModule.cs"
                                        int csharp2cuda_temp_258 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 413 "AdvancedModule.cs"
                                        int combined_weight = csharp2cuda_i32_add(csharp2cuda_temp_257, csharp2cuda_temp_258);
#line 414 "AdvancedModule.cs"
#line 414 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_259 = &((means)[csharp2cuda_i32_sub(block_count, 2)]);
#line 415 "AdvancedModule.cs"
                                        double csharp2cuda_temp_260 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 415 "AdvancedModule.cs"
                                        int csharp2cuda_temp_261 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 416 "AdvancedModule.cs"
                                        double csharp2cuda_temp_262 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 416 "AdvancedModule.cs"
                                        int csharp2cuda_temp_263 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 415 "AdvancedModule.cs"
                                        double csharp2cuda_temp_264 = __ddiv_rn(__dadd_rn(__dmul_rn(csharp2cuda_temp_260, ((double)(csharp2cuda_temp_261))), __dmul_rn(csharp2cuda_temp_262, ((double)(csharp2cuda_temp_263)))), ((double)(combined_weight)));
                                        (*(csharp2cuda_temp_259) = csharp2cuda_temp_264);
#line 418 "AdvancedModule.cs"
#line 418 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_265 = &((weights)[csharp2cuda_i32_sub(block_count, 2)]);
                                        (*(csharp2cuda_temp_265) = combined_weight);
#line 419 "AdvancedModule.cs"
#line 419 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_266 = &(block_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_266));
                                    }
                                }
                            }
#line 405 "AdvancedModule.cs"
                            int* csharp2cuda_temp_247 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_247));
                        }
                    }
#line 422 "AdvancedModule.cs"
                    {
#line 422 "AdvancedModule.cs"
                        int block = 0;
                        while (true)
                        {
                            if (!(((block) < (block_count))))
                                break;
#line 423 "AdvancedModule.cs"
                            {
#line 424 "AdvancedModule.cs"
                                int csharp2cuda_temp_268;
#line 424 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_add(block, 1)) < (block_count)))
                                {
#line 424 "AdvancedModule.cs"
                                    csharp2cuda_temp_268 = (starts)[csharp2cuda_i32_add(block, 1)];
                                }
                                else
                                {
#line 424 "AdvancedModule.cs"
                                    csharp2cuda_temp_268 = (first)->count;
                                }
#line 424 "AdvancedModule.cs"
                                int end = csharp2cuda_temp_268;
#line 425 "AdvancedModule.cs"
                                {
#line 425 "AdvancedModule.cs"
                                    int index = (starts)[block];
                                    while (true)
                                    {
                                        if (!(((index) < (end))))
                                            break;
#line 426 "AdvancedModule.cs"
#line 426 "AdvancedModule.cs"
                                        double* csharp2cuda_temp_270 = &((result)[index]);
#line 426 "AdvancedModule.cs"
                                        double csharp2cuda_temp_271 = (means)[block];
                                        (*(csharp2cuda_temp_270) = csharp2cuda_temp_271);
#line 425 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_269 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_269));
                                    }
                                }
                            }
#line 422 "AdvancedModule.cs"
                            int* csharp2cuda_temp_267 = &(block);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_267));
                        }
                    }
#line 428 "AdvancedModule.cs"
                    break;
                }
#line 430 "AdvancedModule.cs"
            case 11:
#line 431 "AdvancedModule.cs"
#line 431 "AdvancedModule.cs"
                int csharp2cuda_temp_272 = (first)->count;
#line 431 "AdvancedModule.cs"
                int csharp2cuda_temp_273 = (second)->count;
#line 431 "AdvancedModule.cs"
                bool csharp2cuda_temp_274;
#line 431 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_272) != (csharp2cuda_temp_273))))
                {
#line 431 "AdvancedModule.cs"
                    csharp2cuda_temp_274 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 431 "AdvancedModule.cs"
                    csharp2cuda_temp_274 = true;
                }
                if (csharp2cuda_temp_274)
#line 432 "AdvancedModule.cs"
                {
#line 433 "AdvancedModule.cs"
#line 433 "AdvancedModule.cs"
                    int* csharp2cuda_temp_275 = &((output)->valid);
                    (*(csharp2cuda_temp_275) = 0);
#line 434 "AdvancedModule.cs"
                    break;
                }
#line 436 "AdvancedModule.cs"
                {
#line 437 "AdvancedModule.cs"
                    double* left_sorted = scratch;
#line 438 "AdvancedModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 438 "AdvancedModule.cs"
                    double* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_276);
#line 439 "AdvancedModule.cs"
#line 439 "AdvancedModule.cs"
                    int csharp2cuda_temp_277 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_277, left_sorted, true);
#line 440 "AdvancedModule.cs"
#line 440 "AdvancedModule.cs"
                    int csharp2cuda_temp_278 = (first)->count;
                    mathblocks_statistics_sort_copy(b, csharp2cuda_temp_278, right_sorted, true);
#line 441 "AdvancedModule.cs"
                    double left_sum = 0.0;
#line 442 "AdvancedModule.cs"
                    double right_sum = 0.0;
#line 443 "AdvancedModule.cs"
                    bool majorizes = true;
#line 444 "AdvancedModule.cs"
                    {
#line 444 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 444 "AdvancedModule.cs"
                            int csharp2cuda_temp_280 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_280))))
                                break;
#line 445 "AdvancedModule.cs"
                            {
#line 446 "AdvancedModule.cs"
#line 446 "AdvancedModule.cs"
                                double* csharp2cuda_temp_281 = &(left_sum);
#line 446 "AdvancedModule.cs"
                                double csharp2cuda_temp_282 = *(csharp2cuda_temp_281);
#line 446 "AdvancedModule.cs"
                                double csharp2cuda_temp_283 = (left_sorted)[index];
                                (*(csharp2cuda_temp_281) = __dadd_rn(csharp2cuda_temp_282, csharp2cuda_temp_283));
#line 447 "AdvancedModule.cs"
#line 447 "AdvancedModule.cs"
                                double* csharp2cuda_temp_284 = &(right_sum);
#line 447 "AdvancedModule.cs"
                                double csharp2cuda_temp_285 = *(csharp2cuda_temp_284);
#line 447 "AdvancedModule.cs"
                                double csharp2cuda_temp_286 = (right_sorted)[index];
                                (*(csharp2cuda_temp_284) = __dadd_rn(csharp2cuda_temp_285, csharp2cuda_temp_286));
#line 448 "AdvancedModule.cs"
#line 448 "AdvancedModule.cs"
                                int csharp2cuda_temp_287 = (first)->count;
#line 448 "AdvancedModule.cs"
                                bool csharp2cuda_temp_288;
#line 448 "AdvancedModule.cs"
                                if (((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_287, 1))))
                                {
#line 448 "AdvancedModule.cs"
                                    csharp2cuda_temp_288 = ((left_sum) < (right_sum));
                                }
                                else
                                {
#line 448 "AdvancedModule.cs"
                                    csharp2cuda_temp_288 = false;
                                }
                                if (csharp2cuda_temp_288)
                                {
#line 449 "AdvancedModule.cs"
#line 449 "AdvancedModule.cs"
                                    bool* csharp2cuda_temp_289 = &(majorizes);
                                    (*(csharp2cuda_temp_289) = false);
                                }
                            }
#line 444 "AdvancedModule.cs"
                            int* csharp2cuda_temp_279 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_279));
                        }
                    }
#line 451 "AdvancedModule.cs"
#line 451 "AdvancedModule.cs"
                    int* csharp2cuda_temp_290 = &((output)->boolean_value);
#line 451 "AdvancedModule.cs"
                    bool csharp2cuda_temp_291;
#line 451 "AdvancedModule.cs"
                    if (majorizes)
                    {
#line 451 "AdvancedModule.cs"
                        csharp2cuda_temp_291 = ((left_sum) == (right_sum));
                    }
                    else
                    {
#line 451 "AdvancedModule.cs"
                        csharp2cuda_temp_291 = false;
                    }
#line 451 "AdvancedModule.cs"
                    int csharp2cuda_temp_292;
#line 451 "AdvancedModule.cs"
                    if (csharp2cuda_temp_291)
                    {
#line 451 "AdvancedModule.cs"
                        csharp2cuda_temp_292 = 1;
                    }
                    else
                    {
#line 451 "AdvancedModule.cs"
                        csharp2cuda_temp_292 = 0;
                    }
                    (*(csharp2cuda_temp_290) = csharp2cuda_temp_292);
#line 452 "AdvancedModule.cs"
                    break;
                }
#line 454 "AdvancedModule.cs"
            case 12:
#line 455 "AdvancedModule.cs"
#line 455 "AdvancedModule.cs"
                int csharp2cuda_temp_293 = (first)->count;
#line 455 "AdvancedModule.cs"
                bool csharp2cuda_temp_294;
#line 455 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_293) <= (0))))
                {
#line 455 "AdvancedModule.cs"
                    int csharp2cuda_temp_295 = (first)->count;
#line 455 "AdvancedModule.cs"
                    int csharp2cuda_temp_296 = (second)->count;
#line 455 "AdvancedModule.cs"
                    csharp2cuda_temp_294 = ((csharp2cuda_temp_295) != (csharp2cuda_temp_296));
                }
                else
                {
#line 455 "AdvancedModule.cs"
                    csharp2cuda_temp_294 = true;
                }
                if (csharp2cuda_temp_294)
#line 456 "AdvancedModule.cs"
                {
#line 457 "AdvancedModule.cs"
#line 457 "AdvancedModule.cs"
                    int* csharp2cuda_temp_297 = &((output)->valid);
                    (*(csharp2cuda_temp_297) = 0);
#line 458 "AdvancedModule.cs"
                    break;
                }
#line 460 "AdvancedModule.cs"
                {
#line 461 "AdvancedModule.cs"
                    double minimum = mathblocks_positive_infinity();
#line 462 "AdvancedModule.cs"
                    double maximum = (-(mathblocks_positive_infinity()));
#line 463 "AdvancedModule.cs"
                    {
#line 463 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 463 "AdvancedModule.cs"
                            int csharp2cuda_temp_299 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_299))))
                                break;
#line 464 "AdvancedModule.cs"
                            {
#line 465 "AdvancedModule.cs"
#line 465 "AdvancedModule.cs"
                                double csharp2cuda_temp_300 = (a)[index];
#line 465 "AdvancedModule.cs"
                                bool csharp2cuda_temp_301;
#line 465 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_300) <= (0.0))))
                                {
#line 465 "AdvancedModule.cs"
                                    double csharp2cuda_temp_302 = (b)[index];
#line 465 "AdvancedModule.cs"
                                    csharp2cuda_temp_301 = ((csharp2cuda_temp_302) <= (0.0));
                                }
                                else
                                {
#line 465 "AdvancedModule.cs"
                                    csharp2cuda_temp_301 = true;
                                }
                                if (csharp2cuda_temp_301)
#line 466 "AdvancedModule.cs"
                                {
#line 467 "AdvancedModule.cs"
#line 467 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_303 = &((output)->valid);
                                    (*(csharp2cuda_temp_303) = 0);
#line 468 "AdvancedModule.cs"
                                    break;
                                }
#line 470 "AdvancedModule.cs"
                                double csharp2cuda_temp_304 = (a)[index];
#line 470 "AdvancedModule.cs"
                                double csharp2cuda_temp_305 = (b)[index];
#line 470 "AdvancedModule.cs"
                                double ratio = __ddiv_rn(csharp2cuda_temp_304, csharp2cuda_temp_305);
#line 471 "AdvancedModule.cs"
#line 471 "AdvancedModule.cs"
                                double* csharp2cuda_temp_306 = &(minimum);
#line 471 "AdvancedModule.cs"
                                double csharp2cuda_temp_307;
#line 471 "AdvancedModule.cs"
                                if (((minimum) < (ratio)))
                                {
#line 471 "AdvancedModule.cs"
                                    csharp2cuda_temp_307 = minimum;
                                }
                                else
                                {
#line 471 "AdvancedModule.cs"
                                    csharp2cuda_temp_307 = ratio;
                                }
                                (*(csharp2cuda_temp_306) = csharp2cuda_temp_307);
#line 472 "AdvancedModule.cs"
#line 472 "AdvancedModule.cs"
                                double* csharp2cuda_temp_308 = &(maximum);
#line 472 "AdvancedModule.cs"
                                double csharp2cuda_temp_309;
#line 472 "AdvancedModule.cs"
                                if (((maximum) > (ratio)))
                                {
#line 472 "AdvancedModule.cs"
                                    csharp2cuda_temp_309 = maximum;
                                }
                                else
                                {
#line 472 "AdvancedModule.cs"
                                    csharp2cuda_temp_309 = ratio;
                                }
                                (*(csharp2cuda_temp_308) = csharp2cuda_temp_309);
                            }
#line 463 "AdvancedModule.cs"
                            int* csharp2cuda_temp_298 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_298));
                        }
                    }
#line 474 "AdvancedModule.cs"
#line 474 "AdvancedModule.cs"
                    double* csharp2cuda_temp_310 = &((output)->scalar_value);
#line 474 "AdvancedModule.cs"
                    double csharp2cuda_temp_311 = __ddiv_rn(maximum, minimum);
                    (*(csharp2cuda_temp_310) = mathblocks_natural_logarithm(csharp2cuda_temp_311));
#line 475 "AdvancedModule.cs"
                    break;
                }
#line 477 "AdvancedModule.cs"
            case 13:
            case 16:
#line 479 "AdvancedModule.cs"
#line 479 "AdvancedModule.cs"
                int csharp2cuda_temp_312 = (first)->count;
#line 479 "AdvancedModule.cs"
                bool csharp2cuda_temp_313 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_312);
                if ((!(csharp2cuda_temp_313)))
                {
#line 480 "AdvancedModule.cs"
                    break;
                }
#line 481 "AdvancedModule.cs"
#line 481 "AdvancedModule.cs"
                int csharp2cuda_temp_314 = (first)->count;
#line 481 "AdvancedModule.cs"
                bool csharp2cuda_temp_315;
#line 481 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_314) <= (0))))
                {
#line 481 "AdvancedModule.cs"
                    csharp2cuda_temp_315 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 481 "AdvancedModule.cs"
                    csharp2cuda_temp_315 = true;
                }
                if (csharp2cuda_temp_315)
#line 482 "AdvancedModule.cs"
                {
#line 483 "AdvancedModule.cs"
#line 483 "AdvancedModule.cs"
                    int* csharp2cuda_temp_316 = &((output)->valid);
                    (*(csharp2cuda_temp_316) = 0);
#line 484 "AdvancedModule.cs"
                    break;
                }
#line 486 "AdvancedModule.cs"
                {
#line 487 "AdvancedModule.cs"
                    int* hull = ((int*)(scratch));
#line 488 "AdvancedModule.cs"
                    int hull_count = 0;
#line 489 "AdvancedModule.cs"
                    bool concave = ((opcode) == (16));
#line 490 "AdvancedModule.cs"
                    {
#line 490 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 490 "AdvancedModule.cs"
                            int csharp2cuda_temp_318 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_318))))
                                break;
#line 491 "AdvancedModule.cs"
                            {
#line 492 "AdvancedModule.cs"
#line 492 "AdvancedModule.cs"
                                int* csharp2cuda_temp_319 = &(hull_count);
#line 492 "AdvancedModule.cs"
                                int csharp2cuda_temp_320 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_319));
#line 492 "AdvancedModule.cs"
                                int* csharp2cuda_temp_321 = &((hull)[csharp2cuda_temp_320]);
                                (*(csharp2cuda_temp_321) = index);
#line 493 "AdvancedModule.cs"
                                while (true)
                                {
                                    if (!(((hull_count) >= (3))))
                                        break;
#line 494 "AdvancedModule.cs"
                                    {
#line 495 "AdvancedModule.cs"
                                        int one = (hull)[csharp2cuda_i32_sub(hull_count, 3)];
#line 496 "AdvancedModule.cs"
                                        int middle = (hull)[csharp2cuda_i32_sub(hull_count, 2)];
#line 497 "AdvancedModule.cs"
                                        int last = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
#line 498 "AdvancedModule.cs"
                                        double csharp2cuda_temp_322 = (a)[middle];
#line 498 "AdvancedModule.cs"
                                        double csharp2cuda_temp_323 = (a)[one];
#line 498 "AdvancedModule.cs"
                                        double first_slope = __ddiv_rn(__dsub_rn(csharp2cuda_temp_322, csharp2cuda_temp_323), ((double)(csharp2cuda_i32_sub(middle, one))));
#line 499 "AdvancedModule.cs"
                                        double csharp2cuda_temp_324 = (a)[last];
#line 499 "AdvancedModule.cs"
                                        double csharp2cuda_temp_325 = (a)[middle];
#line 499 "AdvancedModule.cs"
                                        double second_slope = __ddiv_rn(__dsub_rn(csharp2cuda_temp_324, csharp2cuda_temp_325), ((double)(csharp2cuda_i32_sub(last, middle))));
#line 500 "AdvancedModule.cs"
#line 500 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_326;
#line 500 "AdvancedModule.cs"
                                        if (concave)
                                        {
#line 500 "AdvancedModule.cs"
                                            csharp2cuda_temp_326 = ((first_slope) >= (second_slope));
                                        }
                                        else
                                        {
#line 500 "AdvancedModule.cs"
                                            csharp2cuda_temp_326 = ((first_slope) <= (second_slope));
                                        }
                                        if (csharp2cuda_temp_326)
                                        {
#line 501 "AdvancedModule.cs"
                                            break;
                                        }
#line 502 "AdvancedModule.cs"
#line 502 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_327 = &((hull)[csharp2cuda_i32_sub(hull_count, 2)]);
#line 502 "AdvancedModule.cs"
                                        int csharp2cuda_temp_328 = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
                                        (*(csharp2cuda_temp_327) = csharp2cuda_temp_328);
#line 503 "AdvancedModule.cs"
#line 503 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_329 = &(hull_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_329));
                                    }
                                }
                            }
#line 490 "AdvancedModule.cs"
                            int* csharp2cuda_temp_317 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_317));
                        }
                    }
#line 506 "AdvancedModule.cs"
                    {
#line 506 "AdvancedModule.cs"
                        int segment = 1;
                        while (true)
                        {
                            if (!(((segment) < (hull_count))))
                                break;
#line 507 "AdvancedModule.cs"
                            {
#line 508 "AdvancedModule.cs"
                                int start = (hull)[csharp2cuda_i32_sub(segment, 1)];
#line 509 "AdvancedModule.cs"
                                int end = (hull)[segment];
#line 510 "AdvancedModule.cs"
                                {
#line 510 "AdvancedModule.cs"
                                    int index = start;
                                    while (true)
                                    {
                                        if (!(((index) <= (end))))
                                            break;
#line 511 "AdvancedModule.cs"
                                        {
#line 512 "AdvancedModule.cs"
                                            double weight = __ddiv_rn(((double)(csharp2cuda_i32_sub(index, start))), ((double)(csharp2cuda_i32_sub(end, start))));
#line 513 "AdvancedModule.cs"
#line 513 "AdvancedModule.cs"
                                            double* csharp2cuda_temp_332 = &((result)[index]);
#line 513 "AdvancedModule.cs"
                                            double csharp2cuda_temp_333 = (a)[start];
#line 513 "AdvancedModule.cs"
                                            double csharp2cuda_temp_334 = (a)[end];
                                            (*(csharp2cuda_temp_332) = __dadd_rn(__dmul_rn(csharp2cuda_temp_333, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_334, weight)));
                                        }
#line 510 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_331 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_331));
                                    }
                                }
                            }
#line 506 "AdvancedModule.cs"
                            int* csharp2cuda_temp_330 = &(segment);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                        }
                    }
#line 516 "AdvancedModule.cs"
                    break;
                }
#line 518 "AdvancedModule.cs"
            case 14:
#line 519 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 520 "AdvancedModule.cs"
                {
#line 521 "AdvancedModule.cs"
#line 521 "AdvancedModule.cs"
                    int* csharp2cuda_temp_335 = &((output)->valid);
                    (*(csharp2cuda_temp_335) = 0);
#line 522 "AdvancedModule.cs"
                    break;
                }
#line 524 "AdvancedModule.cs"
                {
#line 524 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 524 "AdvancedModule.cs"
                        int csharp2cuda_temp_337 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_337))))
                            break;
#line 525 "AdvancedModule.cs"
#line 525 "AdvancedModule.cs"
                        double* csharp2cuda_temp_338 = &((scratch)[index]);
#line 525 "AdvancedModule.cs"
                        double csharp2cuda_temp_339 = (a)[index];
                        (*(csharp2cuda_temp_338) = csharp2cuda_temp_339);
#line 524 "AdvancedModule.cs"
                        int* csharp2cuda_temp_336 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
                    }
                }
#line 526 "AdvancedModule.cs"
#line 526 "AdvancedModule.cs"
                int* csharp2cuda_temp_340 = &((output)->boolean_value);
                (*(csharp2cuda_temp_340) = 1);
#line 527 "AdvancedModule.cs"
                {
#line 527 "AdvancedModule.cs"
                    int order = 0;
#line 527 "AdvancedModule.cs"
                    int length = (first)->count;
                    while (true)
                    {
#line 528 "AdvancedModule.cs"
                        int csharp2cuda_temp_343 = (first)->count;
#line 528 "AdvancedModule.cs"
                        bool csharp2cuda_temp_344;
#line 528 "AdvancedModule.cs"
                        if (((order) < (csharp2cuda_temp_343)))
                        {
#line 528 "AdvancedModule.cs"
                            csharp2cuda_temp_344 = (output)->boolean_value;
                        }
                        else
                        {
#line 528 "AdvancedModule.cs"
                            csharp2cuda_temp_344 = false;
                        }
                        if (!(csharp2cuda_temp_344))
                            break;
#line 530 "AdvancedModule.cs"
                        {
#line 531 "AdvancedModule.cs"
                            double csharp2cuda_temp_345;
#line 531 "AdvancedModule.cs"
                            if (((csharp2cuda_i32_and(order, 1)) == (0)))
                            {
#line 531 "AdvancedModule.cs"
                                csharp2cuda_temp_345 = 1.0;
                            }
                            else
                            {
#line 531 "AdvancedModule.cs"
                                csharp2cuda_temp_345 = (-(1.0));
                            }
#line 531 "AdvancedModule.cs"
                            double sign = csharp2cuda_temp_345;
#line 532 "AdvancedModule.cs"
                            {
#line 532 "AdvancedModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 533 "AdvancedModule.cs"
#line 533 "AdvancedModule.cs"
                                    double csharp2cuda_temp_347 = (scratch)[index];
                                    if (((__dmul_rn(sign, csharp2cuda_temp_347)) < (0.0)))
#line 534 "AdvancedModule.cs"
                                    {
#line 535 "AdvancedModule.cs"
#line 535 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_348 = &((output)->boolean_value);
                                        (*(csharp2cuda_temp_348) = 0);
#line 536 "AdvancedModule.cs"
                                        break;
                                    }
#line 532 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_346 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_346));
                                }
                            }
#line 538 "AdvancedModule.cs"
                            {
#line 538 "AdvancedModule.cs"
                                int index = 1;
                                while (true)
                                {
#line 538 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_350 = (output)->boolean_value;
#line 538 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_351;
#line 538 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_350)
                                    {
#line 538 "AdvancedModule.cs"
                                        csharp2cuda_temp_351 = ((index) < (length));
                                    }
                                    else
                                    {
#line 538 "AdvancedModule.cs"
                                        csharp2cuda_temp_351 = false;
                                    }
                                    if (!(csharp2cuda_temp_351))
                                        break;
#line 539 "AdvancedModule.cs"
#line 539 "AdvancedModule.cs"
                                    double* csharp2cuda_temp_352 = &((scratch)[csharp2cuda_i32_sub(index, 1)]);
#line 539 "AdvancedModule.cs"
                                    double csharp2cuda_temp_353 = (scratch)[index];
#line 539 "AdvancedModule.cs"
                                    double csharp2cuda_temp_354 = (scratch)[csharp2cuda_i32_sub(index, 1)];
                                    (*(csharp2cuda_temp_352) = __dsub_rn(csharp2cuda_temp_353, csharp2cuda_temp_354));
#line 538 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_349 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_349));
                                }
                            }
                        }
#line 529 "AdvancedModule.cs"
                        int* csharp2cuda_temp_341 = &(order);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_341));
#line 529 "AdvancedModule.cs"
                        int* csharp2cuda_temp_342 = &(length);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_342));
                    }
                }
#line 541 "AdvancedModule.cs"
                break;
#line 542 "AdvancedModule.cs"
            case 15:
#line 543 "AdvancedModule.cs"
#line 543 "AdvancedModule.cs"
                int* csharp2cuda_temp_355 = &((output)->boolean_value);
                (*(csharp2cuda_temp_355) = 1);
#line 544 "AdvancedModule.cs"
                {
#line 544 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 544 "AdvancedModule.cs"
                        int csharp2cuda_temp_357 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_357))))
                            break;
#line 545 "AdvancedModule.cs"
#line 545 "AdvancedModule.cs"
                        double csharp2cuda_temp_358 = (a)[index];
                        if (((csharp2cuda_temp_358) < (0.0)))
                        {
#line 545 "AdvancedModule.cs"
#line 545 "AdvancedModule.cs"
                            int* csharp2cuda_temp_359 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_359) = 0);
                        }
#line 544 "AdvancedModule.cs"
                        int* csharp2cuda_temp_356 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_356));
                    }
                }
#line 546 "AdvancedModule.cs"
                {
#line 546 "AdvancedModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 546 "AdvancedModule.cs"
                        bool csharp2cuda_temp_361 = (output)->boolean_value;
#line 546 "AdvancedModule.cs"
                        bool csharp2cuda_temp_362;
#line 546 "AdvancedModule.cs"
                        if (csharp2cuda_temp_361)
                        {
#line 546 "AdvancedModule.cs"
                            int csharp2cuda_temp_363 = (first)->count;
#line 546 "AdvancedModule.cs"
                            csharp2cuda_temp_362 = ((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_363, 1)));
                        }
                        else
                        {
#line 546 "AdvancedModule.cs"
                            csharp2cuda_temp_362 = false;
                        }
                        if (!(csharp2cuda_temp_362))
                            break;
#line 547 "AdvancedModule.cs"
#line 547 "AdvancedModule.cs"
                        double csharp2cuda_temp_364 = (a)[index];
#line 547 "AdvancedModule.cs"
                        double csharp2cuda_temp_365 = (a)[index];
#line 547 "AdvancedModule.cs"
                        double csharp2cuda_temp_366 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 547 "AdvancedModule.cs"
                        double csharp2cuda_temp_367 = (a)[csharp2cuda_i32_add(index, 1)];
                        if (((__dmul_rn(csharp2cuda_temp_364, csharp2cuda_temp_365)) < (__dmul_rn(csharp2cuda_temp_366, csharp2cuda_temp_367))))
                        {
#line 548 "AdvancedModule.cs"
#line 548 "AdvancedModule.cs"
                            int* csharp2cuda_temp_368 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_368) = 0);
                        }
#line 546 "AdvancedModule.cs"
                        int* csharp2cuda_temp_360 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_360));
                    }
                }
#line 549 "AdvancedModule.cs"
                break;
#line 550 "AdvancedModule.cs"
            case 17:
#line 551 "AdvancedModule.cs"
#line 551 "AdvancedModule.cs"
                int csharp2cuda_temp_369 = (first)->count;
#line 551 "AdvancedModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_369);
                if ((!(csharp2cuda_temp_370)))
                {
#line 552 "AdvancedModule.cs"
                    break;
                }
#line 553 "AdvancedModule.cs"
#line 553 "AdvancedModule.cs"
                int csharp2cuda_temp_371 = (first)->count;
#line 553 "AdvancedModule.cs"
                bool csharp2cuda_temp_372 = mathblocks_advanced_distribution(a, csharp2cuda_temp_371);
                if ((!(csharp2cuda_temp_372)))
#line 554 "AdvancedModule.cs"
                {
#line 555 "AdvancedModule.cs"
#line 555 "AdvancedModule.cs"
                    int* csharp2cuda_temp_373 = &((output)->valid);
                    (*(csharp2cuda_temp_373) = 0);
#line 556 "AdvancedModule.cs"
                    break;
                }
#line 558 "AdvancedModule.cs"
                {
#line 559 "AdvancedModule.cs"
                    double survival = 1.0;
#line 560 "AdvancedModule.cs"
                    {
#line 560 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 560 "AdvancedModule.cs"
                            int csharp2cuda_temp_375 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_375))))
                                break;
#line 561 "AdvancedModule.cs"
                            {
#line 562 "AdvancedModule.cs"
#line 562 "AdvancedModule.cs"
                                double* csharp2cuda_temp_376 = &((result)[index]);
#line 562 "AdvancedModule.cs"
                                double csharp2cuda_temp_377 = (a)[index];
#line 562 "AdvancedModule.cs"
                                double csharp2cuda_temp_378 = __ddiv_rn(csharp2cuda_temp_377, survival);
                                (*(csharp2cuda_temp_376) = csharp2cuda_temp_378);
#line 563 "AdvancedModule.cs"
#line 563 "AdvancedModule.cs"
                                double* csharp2cuda_temp_379 = &(survival);
#line 563 "AdvancedModule.cs"
                                double csharp2cuda_temp_380 = *(csharp2cuda_temp_379);
#line 563 "AdvancedModule.cs"
                                double csharp2cuda_temp_381 = (a)[index];
                                (*(csharp2cuda_temp_379) = __dsub_rn(csharp2cuda_temp_380, csharp2cuda_temp_381));
                            }
#line 560 "AdvancedModule.cs"
                            int* csharp2cuda_temp_374 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_374));
                        }
                    }
#line 565 "AdvancedModule.cs"
                    break;
                }
#line 567 "AdvancedModule.cs"
            case 18:
#line 568 "AdvancedModule.cs"
#line 568 "AdvancedModule.cs"
                int csharp2cuda_temp_382 = (first)->count;
#line 568 "AdvancedModule.cs"
                bool csharp2cuda_temp_383 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_382);
                if ((!(csharp2cuda_temp_383)))
                {
#line 569 "AdvancedModule.cs"
                    break;
                }
#line 570 "AdvancedModule.cs"
#line 570 "AdvancedModule.cs"
                int csharp2cuda_temp_384 = (first)->count;
#line 570 "AdvancedModule.cs"
                int csharp2cuda_temp_385 = (second)->count;
                if (((csharp2cuda_temp_384) != (csharp2cuda_temp_385)))
#line 571 "AdvancedModule.cs"
                {
#line 572 "AdvancedModule.cs"
#line 572 "AdvancedModule.cs"
                    int* csharp2cuda_temp_386 = &((output)->valid);
                    (*(csharp2cuda_temp_386) = 0);
#line 573 "AdvancedModule.cs"
                    break;
                }
#line 575 "AdvancedModule.cs"
                {
#line 576 "AdvancedModule.cs"
                    double survival = 1.0;
#line 577 "AdvancedModule.cs"
                    {
#line 577 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 577 "AdvancedModule.cs"
                            int csharp2cuda_temp_388 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_388))))
                                break;
#line 578 "AdvancedModule.cs"
                            {
#line 579 "AdvancedModule.cs"
#line 579 "AdvancedModule.cs"
                                double csharp2cuda_temp_389 = (a)[index];
#line 579 "AdvancedModule.cs"
                                bool csharp2cuda_temp_390;
#line 579 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_389) < (0.0))))
                                {
#line 579 "AdvancedModule.cs"
                                    double csharp2cuda_temp_391 = (b)[index];
#line 579 "AdvancedModule.cs"
                                    csharp2cuda_temp_390 = ((csharp2cuda_temp_391) <= (0.0));
                                }
                                else
                                {
#line 579 "AdvancedModule.cs"
                                    csharp2cuda_temp_390 = true;
                                }
#line 579 "AdvancedModule.cs"
                                bool csharp2cuda_temp_392;
#line 579 "AdvancedModule.cs"
                                if (!(csharp2cuda_temp_390))
                                {
#line 579 "AdvancedModule.cs"
                                    double csharp2cuda_temp_393 = (a)[index];
#line 579 "AdvancedModule.cs"
                                    double csharp2cuda_temp_394 = (b)[index];
#line 579 "AdvancedModule.cs"
                                    csharp2cuda_temp_392 = ((csharp2cuda_temp_393) > (csharp2cuda_temp_394));
                                }
                                else
                                {
#line 579 "AdvancedModule.cs"
                                    csharp2cuda_temp_392 = true;
                                }
                                if (csharp2cuda_temp_392)
#line 580 "AdvancedModule.cs"
                                {
#line 581 "AdvancedModule.cs"
#line 581 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_395 = &((output)->valid);
                                    (*(csharp2cuda_temp_395) = 0);
#line 582 "AdvancedModule.cs"
                                    break;
                                }
#line 584 "AdvancedModule.cs"
#line 584 "AdvancedModule.cs"
                                double* csharp2cuda_temp_396 = &(survival);
#line 584 "AdvancedModule.cs"
                                double csharp2cuda_temp_397 = *(csharp2cuda_temp_396);
#line 584 "AdvancedModule.cs"
                                double csharp2cuda_temp_398 = (a)[index];
#line 584 "AdvancedModule.cs"
                                double csharp2cuda_temp_399 = (b)[index];
#line 584 "AdvancedModule.cs"
                                double csharp2cuda_temp_400 = __ddiv_rn(csharp2cuda_temp_398, csharp2cuda_temp_399);
                                (*(csharp2cuda_temp_396) = __dmul_rn(csharp2cuda_temp_397, __dsub_rn(1.0, csharp2cuda_temp_400)));
#line 585 "AdvancedModule.cs"
#line 585 "AdvancedModule.cs"
                                double* csharp2cuda_temp_401 = &((result)[index]);
                                (*(csharp2cuda_temp_401) = survival);
                            }
#line 577 "AdvancedModule.cs"
                            int* csharp2cuda_temp_387 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_387));
                        }
                    }
#line 587 "AdvancedModule.cs"
                    break;
                }
        }
#line 591 "AdvancedModule.cs"
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_402 = (output)->valid;
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_403;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_402)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_403 = ((opcode) != (1));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_403 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_404;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_403)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_404 = ((opcode) != (2));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_404 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_405;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_404)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_405 = ((opcode) != (3));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_405 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_406;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_405)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_406 = ((opcode) != (4));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_406 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_407;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_406)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_407 = ((opcode) != (5));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_407 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_408;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_407)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_408 = ((opcode) != (7));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_408 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_409;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_408)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_409 = ((opcode) != (9));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_409 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_410;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_409)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_410 = ((opcode) != (10));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_410 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_411;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_410)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_411 = ((opcode) != (11));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_411 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_412;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_411)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_412 = ((opcode) != (13));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_412 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_413;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_412)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_413 = ((opcode) != (14));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_413 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_414;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_413)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_414 = ((opcode) != (15));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_414 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_415;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_414)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_415 = ((opcode) != (16));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_415 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_416;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_415)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_416 = ((opcode) != (17));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_416 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_417;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_416)
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_417 = ((opcode) != (18));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_417 = false;
        }
#line 591 "AdvancedModule.cs"
        bool csharp2cuda_temp_418;
#line 591 "AdvancedModule.cs"
        if (csharp2cuda_temp_417)
        {
#line 595 "AdvancedModule.cs"
            double csharp2cuda_temp_419 = (output)->scalar_value;
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_418 = (!(isfinite(csharp2cuda_temp_419)));
        }
        else
        {
#line 591 "AdvancedModule.cs"
            csharp2cuda_temp_418 = false;
        }
        if (csharp2cuda_temp_418)
#line 596 "AdvancedModule.cs"
        {
#line 597 "AdvancedModule.cs"
#line 597 "AdvancedModule.cs"
            int* csharp2cuda_temp_420 = &((output)->valid);
            (*(csharp2cuda_temp_420) = 0);
        }
#line 599 "AdvancedModule.cs"
#line 599 "AdvancedModule.cs"
        bool csharp2cuda_temp_421 = (output)->valid;
#line 599 "AdvancedModule.cs"
        bool csharp2cuda_temp_422;
#line 599 "AdvancedModule.cs"
        if (csharp2cuda_temp_421)
        {
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_423;
#line 600 "AdvancedModule.cs"
            if (!(((opcode) == (2))))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_423 = ((opcode) == (3));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_423 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_424;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_423))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_424 = ((opcode) == (4));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_424 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_425;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_424))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_425 = ((opcode) == (5));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_425 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_426;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_425))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_426 = ((opcode) == (7));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_426 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_427;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_426))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_427 = ((opcode) == (9));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_427 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_428;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_427))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_428 = ((opcode) == (10));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_428 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_429;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_428))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_429 = ((opcode) == (13));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_429 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_430;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_429))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_430 = ((opcode) == (16));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_430 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_431;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_430))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_431 = ((opcode) == (17));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_431 = true;
            }
#line 600 "AdvancedModule.cs"
            bool csharp2cuda_temp_432;
#line 600 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_431))
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_432 = ((opcode) == (18));
            }
            else
            {
#line 600 "AdvancedModule.cs"
                csharp2cuda_temp_432 = true;
            }
#line 599 "AdvancedModule.cs"
            csharp2cuda_temp_422 = csharp2cuda_temp_432;
        }
        else
        {
#line 599 "AdvancedModule.cs"
            csharp2cuda_temp_422 = false;
        }
        if (csharp2cuda_temp_422)
#line 603 "AdvancedModule.cs"
        {
#line 604 "AdvancedModule.cs"
            {
#line 604 "AdvancedModule.cs"
                int index = 0;
                while (true)
                {
#line 604 "AdvancedModule.cs"
                    int csharp2cuda_temp_434 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_434))))
                        break;
#line 605 "AdvancedModule.cs"
#line 605 "AdvancedModule.cs"
                    double csharp2cuda_temp_435 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_435))))
                    {
#line 605 "AdvancedModule.cs"
#line 605 "AdvancedModule.cs"
                        int* csharp2cuda_temp_436 = &((output)->valid);
                        (*(csharp2cuda_temp_436) = 0);
                    }
#line 604 "AdvancedModule.cs"
                    int* csharp2cuda_temp_433 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_433));
                }
            }
        }
    }
}

#line 88 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const double* values, int count)
#line 90 "AdvancedModule.cs"
{
#line 91 "AdvancedModule.cs"
    return mathblocks_probability_distribution(values, count);
}

#line 79 "AdvancedModule.cs"
__device__ double mathblocks_advanced_factorial(int value)
#line 81 "AdvancedModule.cs"
{
#line 82 "AdvancedModule.cs"
    double result = 1.0;
#line 83 "AdvancedModule.cs"
    {
#line 83 "AdvancedModule.cs"
        int index = 2;
        while (true)
        {
            if (!(((index) <= (value))))
                break;
#line 84 "AdvancedModule.cs"
#line 84 "AdvancedModule.cs"
            double* csharp2cuda_temp_1 = &(result);
#line 84 "AdvancedModule.cs"
            double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
            (*(csharp2cuda_temp_1) = __dmul_rn(csharp2cuda_temp_2, ((double)(index))));
#line 83 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 85 "AdvancedModule.cs"
    return result;
}

#line 55 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value)
#line 57 "AdvancedModule.cs"
{
#line 58 "AdvancedModule.cs"
    int result = 0;
#line 59 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) > (1))))
            break;
#line 60 "AdvancedModule.cs"
        {
#line 61 "AdvancedModule.cs"
#line 61 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(value);
#line 61 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_shr(csharp2cuda_temp_1, 1));
#line 62 "AdvancedModule.cs"
#line 62 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(result);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 64 "AdvancedModule.cs"
    return result;
}

#line 67 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value)
#line 69 "AdvancedModule.cs"
{
#line 70 "AdvancedModule.cs"
    int result = 0;
#line 71 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 72 "AdvancedModule.cs"
        {
#line 73 "AdvancedModule.cs"
#line 73 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(result);
#line 73 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 74 "AdvancedModule.cs"
#line 74 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 74 "AdvancedModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 76 "AdvancedModule.cs"
    return result;
}

#line 49 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value)
#line 51 "AdvancedModule.cs"
{
#line 52 "AdvancedModule.cs"
#line 52 "AdvancedModule.cs"
    bool csharp2cuda_temp_0;
#line 52 "AdvancedModule.cs"
    if (((value) > (0)))
    {
#line 52 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 52 "AdvancedModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 94 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const double* values,
    int rows,
    int columns)
#line 99 "AdvancedModule.cs"
{
#line 100 "AdvancedModule.cs"
    if (((rows) != (columns)))
    {
#line 101 "AdvancedModule.cs"
        return false;
    }
#line 102 "AdvancedModule.cs"
    {
#line 102 "AdvancedModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 103 "AdvancedModule.cs"
            {
#line 104 "AdvancedModule.cs"
                double sum = 0.0;
#line 105 "AdvancedModule.cs"
                {
#line 105 "AdvancedModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (columns))))
                            break;
#line 106 "AdvancedModule.cs"
                        {
#line 107 "AdvancedModule.cs"
                            double value = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 108 "AdvancedModule.cs"
                            if (((value) < (0.0)))
                            {
#line 109 "AdvancedModule.cs"
                                return false;
                            }
#line 110 "AdvancedModule.cs"
#line 110 "AdvancedModule.cs"
                            double* csharp2cuda_temp_2 = &(sum);
#line 110 "AdvancedModule.cs"
                            double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                            (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, value));
                        }
#line 105 "AdvancedModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 112 "AdvancedModule.cs"
                if (((fabs(__dsub_rn(sum, 1.0))) > (1E-10)))
                {
#line 113 "AdvancedModule.cs"
                    return false;
                }
            }
#line 102 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 115 "AdvancedModule.cs"
    return true;
}