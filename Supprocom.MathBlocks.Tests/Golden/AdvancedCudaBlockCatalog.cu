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

#line 137 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 101 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const float* values, int count);

#line 92 "AdvancedModule.cs"
__device__ float mathblocks_advanced_factorial(int value);

#line 68 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value);

#line 80 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value);

#line 62 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value);

#line 107 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const float* values,
    int rows,
    int columns);

#line 137 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 143 "AdvancedModule.cs"
{
#line 144 "AdvancedModule.cs"
    int thread = threadIdx.x;
#line 145 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 145 "AdvancedModule.cs"
    if (((input_count) > (0)))
    {
#line 145 "AdvancedModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 145 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 145 "AdvancedModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 146 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 146 "AdvancedModule.cs"
    if (((input_count) > (1)))
    {
#line 146 "AdvancedModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 146 "AdvancedModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 146 "AdvancedModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 147 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 147 "AdvancedModule.cs"
    if (((input_count) > (2)))
    {
#line 147 "AdvancedModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 147 "AdvancedModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 147 "AdvancedModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 148 "AdvancedModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 148 "AdvancedModule.cs"
    if (((input_count) > (3)))
    {
#line 148 "AdvancedModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 148 "AdvancedModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 148 "AdvancedModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 149 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 150 "AdvancedModule.cs"
    {
#line 151 "AdvancedModule.cs"
#line 151 "AdvancedModule.cs"
        float* csharp2cuda_temp_4 = &((output)->scalar_value);
        (*(csharp2cuda_temp_4) = 0.0f);
#line 152 "AdvancedModule.cs"
#line 152 "AdvancedModule.cs"
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
        (*(csharp2cuda_temp_5) = 0);
#line 153 "AdvancedModule.cs"
#line 153 "AdvancedModule.cs"
        int* csharp2cuda_temp_6 = &((output)->rows);
        (*(csharp2cuda_temp_6) = 0);
#line 154 "AdvancedModule.cs"
#line 154 "AdvancedModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 155 "AdvancedModule.cs"
#line 155 "AdvancedModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
        (*(csharp2cuda_temp_8) = 1);
#line 156 "AdvancedModule.cs"
        {
#line 156 "AdvancedModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 157 "AdvancedModule.cs"
#line 157 "AdvancedModule.cs"
                MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 157 "AdvancedModule.cs"
                bool csharp2cuda_temp_11;
#line 157 "AdvancedModule.cs"
                if (!(((((void*)(csharp2cuda_temp_10))) == (((void*)(nullptr))))))
                {
#line 157 "AdvancedModule.cs"
                    MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 157 "AdvancedModule.cs"
                    bool csharp2cuda_temp_13 = (csharp2cuda_temp_12)->valid;
#line 157 "AdvancedModule.cs"
                    csharp2cuda_temp_11 = (!(csharp2cuda_temp_13));
                }
                else
                {
#line 157 "AdvancedModule.cs"
                    csharp2cuda_temp_11 = true;
                }
                if (csharp2cuda_temp_11)
                {
#line 157 "AdvancedModule.cs"
#line 157 "AdvancedModule.cs"
                    int* csharp2cuda_temp_14 = &((output)->valid);
                    (*(csharp2cuda_temp_14) = 0);
                }
#line 156 "AdvancedModule.cs"
                int* csharp2cuda_temp_9 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
            }
        }
    }
#line 159 "AdvancedModule.cs"
    __syncthreads();
#line 160 "AdvancedModule.cs"
#line 160 "AdvancedModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 161 "AdvancedModule.cs"
        return;
    }
#line 163 "AdvancedModule.cs"
    float* csharp2cuda_temp_16;
#line 163 "AdvancedModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 163 "AdvancedModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 163 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 163 "AdvancedModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 163 "AdvancedModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 164 "AdvancedModule.cs"
    float* csharp2cuda_temp_18;
#line 164 "AdvancedModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 164 "AdvancedModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 164 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 164 "AdvancedModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 164 "AdvancedModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 165 "AdvancedModule.cs"
    float* csharp2cuda_temp_20;
#line 165 "AdvancedModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 165 "AdvancedModule.cs"
        csharp2cuda_temp_20 = ((float*)(nullptr));
    }
    else
    {
#line 165 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_21 = (third)->data_pointer;
#line 165 "AdvancedModule.cs"
        csharp2cuda_temp_20 = ((float*)(csharp2cuda_temp_21));
    }
#line 165 "AdvancedModule.cs"
    const float* c = csharp2cuda_temp_20;
#line 166 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 166 "AdvancedModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 167 "AdvancedModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 167 "AdvancedModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 174 "AdvancedModule.cs"
#line 174 "AdvancedModule.cs"
    bool csharp2cuda_temp_24;
#line 174 "AdvancedModule.cs"
    if (!(((opcode) == (4))))
    {
#line 174 "AdvancedModule.cs"
        csharp2cuda_temp_24 = ((opcode) == (5));
    }
    else
    {
#line 174 "AdvancedModule.cs"
        csharp2cuda_temp_24 = true;
    }
    if (csharp2cuda_temp_24)
#line 175 "AdvancedModule.cs"
    {
#line 176 "AdvancedModule.cs"
        int csharp2cuda_temp_25 = (first)->count;
#line 176 "AdvancedModule.cs"
        bool csharp2cuda_temp_26;
#line 176 "AdvancedModule.cs"
        if (!(((csharp2cuda_temp_25) <= (0))))
        {
#line 176 "AdvancedModule.cs"
            int csharp2cuda_temp_27 = (first)->count;
#line 176 "AdvancedModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_26 = ((csharp2cuda_temp_27) != (csharp2cuda_temp_28));
        }
        else
        {
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_26 = true;
        }
#line 176 "AdvancedModule.cs"
        bool csharp2cuda_temp_29;
#line 176 "AdvancedModule.cs"
        if (!(csharp2cuda_temp_26))
        {
#line 176 "AdvancedModule.cs"
            float csharp2cuda_temp_30 = (fourth)->scalar_value;
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_29 = ((csharp2cuda_temp_30) < (0.0f));
        }
        else
        {
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_29 = true;
        }
#line 176 "AdvancedModule.cs"
        bool lipschitz_invalid = csharp2cuda_temp_29;
#line 177 "AdvancedModule.cs"
#line 177 "AdvancedModule.cs"
        bool csharp2cuda_temp_31;
#line 177 "AdvancedModule.cs"
        if ((!(lipschitz_invalid)))
        {
#line 177 "AdvancedModule.cs"
            int csharp2cuda_temp_32 = (third)->count;
#line 177 "AdvancedModule.cs"
            csharp2cuda_temp_31 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_32)));
        }
        else
        {
#line 177 "AdvancedModule.cs"
            csharp2cuda_temp_31 = false;
        }
        if (csharp2cuda_temp_31)
#line 178 "AdvancedModule.cs"
        {
#line 179 "AdvancedModule.cs"
            {
#line 179 "AdvancedModule.cs"
                int query = thread;
                while (true)
                {
#line 179 "AdvancedModule.cs"
                    int csharp2cuda_temp_35 = (third)->count;
                    if (!(((query) < (csharp2cuda_temp_35))))
                        break;
#line 180 "AdvancedModule.cs"
                    {
#line 181 "AdvancedModule.cs"
                        float csharp2cuda_temp_36;
#line 181 "AdvancedModule.cs"
                        if (((opcode) == (4)))
                        {
#line 181 "AdvancedModule.cs"
                            csharp2cuda_temp_36 = mathblocks_positive_infinity();
                        }
                        else
                        {
#line 181 "AdvancedModule.cs"
                            csharp2cuda_temp_36 = (-(mathblocks_positive_infinity()));
                        }
#line 181 "AdvancedModule.cs"
                        float selected = csharp2cuda_temp_36;
#line 184 "AdvancedModule.cs"
                        {
#line 184 "AdvancedModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 184 "AdvancedModule.cs"
                                int csharp2cuda_temp_38 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_38))))
                                    break;
#line 185 "AdvancedModule.cs"
                                {
#line 186 "AdvancedModule.cs"
                                    float csharp2cuda_temp_39;
#line 186 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
                                    {
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_40 = (b)[index];
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_41 = (fourth)->scalar_value;
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_42 = (c)[query];
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_43 = (a)[index];
#line 186 "AdvancedModule.cs"
                                        csharp2cuda_temp_39 = __fadd_rn(csharp2cuda_temp_40, __fmul_rn(csharp2cuda_temp_41, fabsf(__fsub_rn(csharp2cuda_temp_42, csharp2cuda_temp_43))));
                                    }
                                    else
                                    {
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_44 = (b)[index];
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_45 = (fourth)->scalar_value;
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_46 = (c)[query];
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_47 = (a)[index];
#line 186 "AdvancedModule.cs"
                                        csharp2cuda_temp_39 = __fsub_rn(csharp2cuda_temp_44, __fmul_rn(csharp2cuda_temp_45, fabsf(__fsub_rn(csharp2cuda_temp_46, csharp2cuda_temp_47))));
                                    }
#line 186 "AdvancedModule.cs"
                                    float candidate = csharp2cuda_temp_39;
#line 191 "AdvancedModule.cs"
#line 191 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_48 = &(selected);
#line 191 "AdvancedModule.cs"
                                    float csharp2cuda_temp_49;
#line 191 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
                                    {
#line 191 "AdvancedModule.cs"
                                        csharp2cuda_temp_49 = mathblocks_minimum(selected, candidate);
                                    }
                                    else
                                    {
#line 191 "AdvancedModule.cs"
                                        csharp2cuda_temp_49 = mathblocks_maximum(selected, candidate);
                                    }
                                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
                                }
#line 184 "AdvancedModule.cs"
                                int* csharp2cuda_temp_37 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
                            }
                        }
#line 195 "AdvancedModule.cs"
#line 195 "AdvancedModule.cs"
                        float* csharp2cuda_temp_50 = &((result)[query]);
                        (*(csharp2cuda_temp_50) = selected);
                    }
#line 179 "AdvancedModule.cs"
                    int* csharp2cuda_temp_33 = &(query);
#line 179 "AdvancedModule.cs"
                    int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
                    (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, blockDim.x));
                }
            }
        }
#line 198 "AdvancedModule.cs"
        __syncthreads();
    }
#line 201 "AdvancedModule.cs"
    if (((thread) == (0)))
#line 202 "AdvancedModule.cs"
    {
#line 203 "AdvancedModule.cs"
        switch (opcode)
        {
#line 205 "AdvancedModule.cs"
            case 0:
#line 207 "AdvancedModule.cs"
#line 207 "AdvancedModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
#line 207 "AdvancedModule.cs"
                bool csharp2cuda_temp_52;
#line 207 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_51) > (mathblocks_limit_choquet_player_count()))))
                {
#line 208 "AdvancedModule.cs"
                    int csharp2cuda_temp_53 = (second)->count;
#line 208 "AdvancedModule.cs"
                    int csharp2cuda_temp_54 = (first)->count;
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_52 = ((csharp2cuda_temp_53) != (csharp2cuda_i32_shl(1, csharp2cuda_temp_54)));
                }
                else
                {
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_52 = true;
                }
#line 207 "AdvancedModule.cs"
                bool csharp2cuda_temp_55;
#line 207 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_52))
                {
#line 208 "AdvancedModule.cs"
                    bool csharp2cuda_temp_56;
#line 208 "AdvancedModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
                    {
#line 208 "AdvancedModule.cs"
                        int csharp2cuda_temp_57 = (first)->count;
#line 208 "AdvancedModule.cs"
                        csharp2cuda_temp_56 = ((csharp2cuda_temp_57) > (0));
                    }
                    else
                    {
#line 208 "AdvancedModule.cs"
                        csharp2cuda_temp_56 = false;
                    }
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_55 = csharp2cuda_temp_56;
                }
                else
                {
#line 207 "AdvancedModule.cs"
                    csharp2cuda_temp_55 = true;
                }
                if (csharp2cuda_temp_55)
#line 209 "AdvancedModule.cs"
                {
#line 210 "AdvancedModule.cs"
#line 210 "AdvancedModule.cs"
                    int* csharp2cuda_temp_58 = &((output)->valid);
                    (*(csharp2cuda_temp_58) = 0);
#line 211 "AdvancedModule.cs"
                    break;
                }
#line 213 "AdvancedModule.cs"
                {
#line 213 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 213 "AdvancedModule.cs"
                        int csharp2cuda_temp_60 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_60))))
                            break;
#line 214 "AdvancedModule.cs"
                        {
#line 215 "AdvancedModule.cs"
#line 215 "AdvancedModule.cs"
                            float csharp2cuda_temp_61 = (a)[index];
                            if (((csharp2cuda_temp_61) < (0.0f)))
#line 216 "AdvancedModule.cs"
                            {
#line 217 "AdvancedModule.cs"
#line 217 "AdvancedModule.cs"
                                int* csharp2cuda_temp_62 = &((output)->valid);
                                (*(csharp2cuda_temp_62) = 0);
#line 218 "AdvancedModule.cs"
                                break;
                            }
#line 220 "AdvancedModule.cs"
                            int position = index;
#line 221 "AdvancedModule.cs"
                            while (true)
                            {
#line 221 "AdvancedModule.cs"
                                bool csharp2cuda_temp_63;
#line 221 "AdvancedModule.cs"
                                if (((position) > (0)))
                                {
#line 221 "AdvancedModule.cs"
                                    float csharp2cuda_temp_64 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 221 "AdvancedModule.cs"
                                    float csharp2cuda_temp_65 = (a)[csharp2cuda_f64_to_i32(csharp2cuda_temp_64)];
#line 221 "AdvancedModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 221 "AdvancedModule.cs"
                                    csharp2cuda_temp_63 = ((csharp2cuda_temp_65) > (csharp2cuda_temp_66));
                                }
                                else
                                {
#line 221 "AdvancedModule.cs"
                                    csharp2cuda_temp_63 = false;
                                }
                                if (!(csharp2cuda_temp_63))
                                    break;
#line 222 "AdvancedModule.cs"
                                {
#line 223 "AdvancedModule.cs"
#line 223 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_67 = &((scratch)[position]);
#line 223 "AdvancedModule.cs"
                                    float csharp2cuda_temp_68 = (scratch)[csharp2cuda_i32_sub(position, 1)];
                                    (*(csharp2cuda_temp_67) = csharp2cuda_temp_68);
#line 224 "AdvancedModule.cs"
#line 224 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_69 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_69));
                                }
                            }
#line 226 "AdvancedModule.cs"
#line 226 "AdvancedModule.cs"
                            float* csharp2cuda_temp_70 = &((scratch)[position]);
                            (*(csharp2cuda_temp_70) = ((float)(index)));
                        }
#line 213 "AdvancedModule.cs"
                        int* csharp2cuda_temp_59 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
#line 228 "AdvancedModule.cs"
                if ((output)->valid)
#line 229 "AdvancedModule.cs"
                {
#line 230 "AdvancedModule.cs"
                    float total = 0.0f;
#line 231 "AdvancedModule.cs"
                    float previous = 0.0f;
#line 232 "AdvancedModule.cs"
                    {
#line 232 "AdvancedModule.cs"
                        int position = 0;
                        while (true)
                        {
#line 232 "AdvancedModule.cs"
                            int csharp2cuda_temp_72 = (first)->count;
                            if (!(((position) < (csharp2cuda_temp_72))))
                                break;
#line 233 "AdvancedModule.cs"
                            {
#line 234 "AdvancedModule.cs"
                                int coalition = 0;
#line 235 "AdvancedModule.cs"
                                {
#line 235 "AdvancedModule.cs"
                                    int index = position;
                                    while (true)
                                    {
#line 235 "AdvancedModule.cs"
                                        int csharp2cuda_temp_74 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_74))))
                                            break;
#line 236 "AdvancedModule.cs"
#line 236 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_75 = &(coalition);
#line 236 "AdvancedModule.cs"
                                        int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
#line 236 "AdvancedModule.cs"
                                        float csharp2cuda_temp_77 = (scratch)[index];
                                        (*(csharp2cuda_temp_75) = csharp2cuda_i32_or(csharp2cuda_temp_76, csharp2cuda_i32_shl(1, csharp2cuda_f64_to_i32(csharp2cuda_temp_77))));
#line 235 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_73 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_73));
                                    }
                                }
#line 237 "AdvancedModule.cs"
                                float csharp2cuda_temp_78 = (scratch)[position];
#line 237 "AdvancedModule.cs"
                                int ordered = csharp2cuda_f64_to_i32(csharp2cuda_temp_78);
#line 238 "AdvancedModule.cs"
#line 238 "AdvancedModule.cs"
                                float* csharp2cuda_temp_79 = &(total);
#line 238 "AdvancedModule.cs"
                                float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 238 "AdvancedModule.cs"
                                float csharp2cuda_temp_81 = (a)[ordered];
#line 238 "AdvancedModule.cs"
                                float csharp2cuda_temp_82 = (b)[coalition];
                                (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, __fmul_rn(__fsub_rn(csharp2cuda_temp_81, previous), csharp2cuda_temp_82)));
#line 239 "AdvancedModule.cs"
#line 239 "AdvancedModule.cs"
                                float* csharp2cuda_temp_83 = &(previous);
#line 239 "AdvancedModule.cs"
                                float csharp2cuda_temp_84 = (a)[ordered];
                                (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
                            }
#line 232 "AdvancedModule.cs"
                            int* csharp2cuda_temp_71 = &(position);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                        }
                    }
#line 241 "AdvancedModule.cs"
#line 241 "AdvancedModule.cs"
                    float* csharp2cuda_temp_85 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_85) = total);
                }
#line 243 "AdvancedModule.cs"
                break;
#line 244 "AdvancedModule.cs"
            case 1:
#line 245 "AdvancedModule.cs"
#line 245 "AdvancedModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 245 "AdvancedModule.cs"
                bool csharp2cuda_temp_87;
#line 245 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_86)))))
                {
#line 245 "AdvancedModule.cs"
                    int csharp2cuda_temp_88 = (first)->count;
#line 245 "AdvancedModule.cs"
                    csharp2cuda_temp_87 = ((csharp2cuda_temp_88) > (mathblocks_limit_submodular_set_function_values()));
                }
                else
                {
#line 245 "AdvancedModule.cs"
                    csharp2cuda_temp_87 = true;
                }
                if (csharp2cuda_temp_87)
#line 246 "AdvancedModule.cs"
                {
#line 247 "AdvancedModule.cs"
#line 247 "AdvancedModule.cs"
                    int* csharp2cuda_temp_89 = &((output)->valid);
                    (*(csharp2cuda_temp_89) = 0);
#line 248 "AdvancedModule.cs"
                    break;
                }
#line 250 "AdvancedModule.cs"
#line 250 "AdvancedModule.cs"
                int* csharp2cuda_temp_90 = &((output)->boolean_value);
                (*(csharp2cuda_temp_90) = 1);
#line 251 "AdvancedModule.cs"
                {
#line 251 "AdvancedModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 251 "AdvancedModule.cs"
                        int csharp2cuda_temp_92 = (first)->count;
#line 251 "AdvancedModule.cs"
                        bool csharp2cuda_temp_93;
#line 251 "AdvancedModule.cs"
                        if (((left) < (csharp2cuda_temp_92)))
                        {
#line 251 "AdvancedModule.cs"
                            csharp2cuda_temp_93 = (output)->boolean_value;
                        }
                        else
                        {
#line 251 "AdvancedModule.cs"
                            csharp2cuda_temp_93 = false;
                        }
                        if (!(csharp2cuda_temp_93))
                            break;
#line 252 "AdvancedModule.cs"
                        {
#line 252 "AdvancedModule.cs"
                            int right = 0;
                            while (true)
                            {
#line 252 "AdvancedModule.cs"
                                int csharp2cuda_temp_95 = (first)->count;
                                if (!(((right) < (csharp2cuda_temp_95))))
                                    break;
#line 253 "AdvancedModule.cs"
#line 253 "AdvancedModule.cs"
                                float csharp2cuda_temp_96 = (a)[left];
#line 253 "AdvancedModule.cs"
                                float csharp2cuda_temp_97 = (a)[right];
#line 253 "AdvancedModule.cs"
                                float csharp2cuda_temp_98 = (a)[csharp2cuda_i32_or(left, right)];
#line 253 "AdvancedModule.cs"
                                float csharp2cuda_temp_99 = (a)[csharp2cuda_i32_and(left, right)];
                                if (((__fadd_rn(csharp2cuda_temp_96, csharp2cuda_temp_97)) < (__fadd_rn(csharp2cuda_temp_98, csharp2cuda_temp_99))))
#line 254 "AdvancedModule.cs"
                                {
#line 255 "AdvancedModule.cs"
#line 255 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_100 = &((output)->boolean_value);
                                    (*(csharp2cuda_temp_100) = 0);
#line 256 "AdvancedModule.cs"
                                    break;
                                }
#line 252 "AdvancedModule.cs"
                                int* csharp2cuda_temp_94 = &(right);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_94));
                            }
                        }
#line 251 "AdvancedModule.cs"
                        int* csharp2cuda_temp_91 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                    }
                }
#line 258 "AdvancedModule.cs"
                break;
#line 259 "AdvancedModule.cs"
            case 2:
#line 260 "AdvancedModule.cs"
#line 260 "AdvancedModule.cs"
                int csharp2cuda_temp_101 = (first)->count;
                if ((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_101))))
#line 261 "AdvancedModule.cs"
                {
#line 262 "AdvancedModule.cs"
#line 262 "AdvancedModule.cs"
                    int* csharp2cuda_temp_102 = &((output)->valid);
                    (*(csharp2cuda_temp_102) = 0);
#line 263 "AdvancedModule.cs"
                    break;
                }
#line 265 "AdvancedModule.cs"
#line 265 "AdvancedModule.cs"
                int csharp2cuda_temp_103 = (first)->count;
#line 265 "AdvancedModule.cs"
                bool csharp2cuda_temp_104 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_103);
                if ((!(csharp2cuda_temp_104)))
                {
#line 266 "AdvancedModule.cs"
                    break;
                }
#line 267 "AdvancedModule.cs"
                {
#line 267 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 267 "AdvancedModule.cs"
                        int csharp2cuda_temp_106 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_106))))
                            break;
#line 268 "AdvancedModule.cs"
#line 268 "AdvancedModule.cs"
                        float* csharp2cuda_temp_107 = &((result)[index]);
#line 268 "AdvancedModule.cs"
                        float csharp2cuda_temp_108 = (a)[index];
                        (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
#line 267 "AdvancedModule.cs"
                        int* csharp2cuda_temp_105 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_105));
                    }
                }
#line 269 "AdvancedModule.cs"
                {
#line 269 "AdvancedModule.cs"
                    int bit = 0;
                    while (true)
                    {
#line 269 "AdvancedModule.cs"
                        int csharp2cuda_temp_110 = (first)->count;
                        if (!(((bit) < (mathblocks_advanced_log_two(csharp2cuda_temp_110)))))
                            break;
#line 270 "AdvancedModule.cs"
                        {
#line 270 "AdvancedModule.cs"
                            int mask = 0;
                            while (true)
                            {
#line 270 "AdvancedModule.cs"
                                int csharp2cuda_temp_112 = (first)->count;
                                if (!(((mask) < (csharp2cuda_temp_112))))
                                    break;
#line 271 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, bit))) != (0)))
                                {
#line 272 "AdvancedModule.cs"
#line 272 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_113 = &((result)[mask]);
#line 272 "AdvancedModule.cs"
                                    float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 272 "AdvancedModule.cs"
                                    float csharp2cuda_temp_115 = (result)[csharp2cuda_i32_xor(mask, csharp2cuda_i32_shl(1, bit))];
                                    (*(csharp2cuda_temp_113) = __fsub_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
                                }
#line 270 "AdvancedModule.cs"
                                int* csharp2cuda_temp_111 = &(mask);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
                            }
                        }
#line 269 "AdvancedModule.cs"
                        int* csharp2cuda_temp_109 = &(bit);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
#line 273 "AdvancedModule.cs"
                break;
#line 274 "AdvancedModule.cs"
            case 3:
#line 275 "AdvancedModule.cs"
#line 275 "AdvancedModule.cs"
                int csharp2cuda_temp_116 = (first)->count;
#line 275 "AdvancedModule.cs"
                bool csharp2cuda_temp_117;
#line 275 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_116)))))
                {
#line 275 "AdvancedModule.cs"
                    int csharp2cuda_temp_118 = (first)->count;
#line 275 "AdvancedModule.cs"
                    csharp2cuda_temp_117 = ((csharp2cuda_temp_118) > (mathblocks_limit_shapley_coalition_values()));
                }
                else
                {
#line 275 "AdvancedModule.cs"
                    csharp2cuda_temp_117 = true;
                }
                if (csharp2cuda_temp_117)
#line 276 "AdvancedModule.cs"
                {
#line 277 "AdvancedModule.cs"
#line 277 "AdvancedModule.cs"
                    int* csharp2cuda_temp_119 = &((output)->valid);
                    (*(csharp2cuda_temp_119) = 0);
#line 278 "AdvancedModule.cs"
                    break;
                }
#line 280 "AdvancedModule.cs"
                {
#line 281 "AdvancedModule.cs"
                    int csharp2cuda_temp_120 = (first)->count;
#line 281 "AdvancedModule.cs"
                    int player_count = mathblocks_advanced_log_two(csharp2cuda_temp_120);
#line 282 "AdvancedModule.cs"
#line 282 "AdvancedModule.cs"
                    bool csharp2cuda_temp_121 = mathblocks_sequence_set_vector_shape(output, player_count);
                    if ((!(csharp2cuda_temp_121)))
                    {
#line 283 "AdvancedModule.cs"
                        break;
                    }
#line 284 "AdvancedModule.cs"
                    float denominator = mathblocks_advanced_factorial(player_count);
#line 285 "AdvancedModule.cs"
                    {
#line 285 "AdvancedModule.cs"
                        int player = 0;
                        while (true)
                        {
                            if (!(((player) < (player_count))))
                                break;
#line 286 "AdvancedModule.cs"
                            {
#line 287 "AdvancedModule.cs"
#line 287 "AdvancedModule.cs"
                                float* csharp2cuda_temp_123 = &((result)[player]);
                                (*(csharp2cuda_temp_123) = 0.0f);
#line 288 "AdvancedModule.cs"
                                {
#line 288 "AdvancedModule.cs"
                                    int coalition = 0;
                                    while (true)
                                    {
#line 288 "AdvancedModule.cs"
                                        int csharp2cuda_temp_125 = (first)->count;
                                        if (!(((coalition) < (csharp2cuda_temp_125))))
                                            break;
#line 289 "AdvancedModule.cs"
                                        {
#line 290 "AdvancedModule.cs"
                                            if (((csharp2cuda_i32_and(coalition, csharp2cuda_i32_shl(1, player))) != (0)))
                                            {
#line 291 "AdvancedModule.cs"
                                                goto csharp2cuda_for_continue_11;
                                            }
#line 292 "AdvancedModule.cs"
                                            int size = mathblocks_advanced_popcount(coalition);
#line 293 "AdvancedModule.cs"
                                            float weight = __fdiv_rn(__fmul_rn(mathblocks_advanced_factorial(size), mathblocks_advanced_factorial(csharp2cuda_i32_sub(csharp2cuda_i32_sub(player_count, size), 1))), denominator);
#line 296 "AdvancedModule.cs"
#line 296 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_126 = &((result)[player]);
#line 296 "AdvancedModule.cs"
                                            float csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 297 "AdvancedModule.cs"
                                            float csharp2cuda_temp_128 = (a)[csharp2cuda_i32_or(coalition, csharp2cuda_i32_shl(1, player))];
#line 297 "AdvancedModule.cs"
                                            float csharp2cuda_temp_129 = (a)[coalition];
                                            (*(csharp2cuda_temp_126) = __fadd_rn(csharp2cuda_temp_127, __fmul_rn(weight, __fsub_rn(csharp2cuda_temp_128, csharp2cuda_temp_129))));
                                        }
                                        csharp2cuda_for_continue_11:
#line 288 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_124 = &(coalition);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                                    }
                                }
                            }
#line 285 "AdvancedModule.cs"
                            int* csharp2cuda_temp_122 = &(player);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_122));
                        }
                    }
#line 300 "AdvancedModule.cs"
                    break;
                }
#line 302 "AdvancedModule.cs"
            case 4:
            case 5:
#line 304 "AdvancedModule.cs"
#line 304 "AdvancedModule.cs"
                int csharp2cuda_temp_130 = (first)->count;
#line 304 "AdvancedModule.cs"
                bool csharp2cuda_temp_131;
#line 304 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_130) <= (0))))
                {
#line 304 "AdvancedModule.cs"
                    int csharp2cuda_temp_132 = (first)->count;
#line 304 "AdvancedModule.cs"
                    int csharp2cuda_temp_133 = (second)->count;
#line 304 "AdvancedModule.cs"
                    csharp2cuda_temp_131 = ((csharp2cuda_temp_132) != (csharp2cuda_temp_133));
                }
                else
                {
#line 304 "AdvancedModule.cs"
                    csharp2cuda_temp_131 = true;
                }
#line 304 "AdvancedModule.cs"
                bool csharp2cuda_temp_134;
#line 304 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_131))
                {
#line 304 "AdvancedModule.cs"
                    float csharp2cuda_temp_135 = (fourth)->scalar_value;
#line 304 "AdvancedModule.cs"
                    csharp2cuda_temp_134 = ((csharp2cuda_temp_135) < (0.0f));
                }
                else
                {
#line 304 "AdvancedModule.cs"
                    csharp2cuda_temp_134 = true;
                }
                if (csharp2cuda_temp_134)
#line 305 "AdvancedModule.cs"
                {
#line 306 "AdvancedModule.cs"
#line 306 "AdvancedModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
                    (*(csharp2cuda_temp_136) = 0);
#line 307 "AdvancedModule.cs"
                    break;
                }
#line 309 "AdvancedModule.cs"
#line 309 "AdvancedModule.cs"
                int csharp2cuda_temp_137 = (third)->count;
#line 309 "AdvancedModule.cs"
                bool csharp2cuda_temp_138 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_137);
                if ((!(csharp2cuda_temp_138)))
                {
#line 310 "AdvancedModule.cs"
                    break;
                }
#line 311 "AdvancedModule.cs"
                break;
#line 312 "AdvancedModule.cs"
            case 6:
#line 313 "AdvancedModule.cs"
#line 313 "AdvancedModule.cs"
                int csharp2cuda_temp_139 = (first)->count;
                if (((csharp2cuda_temp_139) <= (0)))
#line 314 "AdvancedModule.cs"
                {
#line 315 "AdvancedModule.cs"
#line 315 "AdvancedModule.cs"
                    int* csharp2cuda_temp_140 = &((output)->valid);
                    (*(csharp2cuda_temp_140) = 0);
#line 316 "AdvancedModule.cs"
                    break;
                }
#line 318 "AdvancedModule.cs"
                {
#line 319 "AdvancedModule.cs"
                    float sum = 0.0f;
#line 320 "AdvancedModule.cs"
                    {
#line 320 "AdvancedModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 320 "AdvancedModule.cs"
                            int csharp2cuda_temp_142 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_142))))
                                break;
#line 321 "AdvancedModule.cs"
                            {
#line 321 "AdvancedModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 321 "AdvancedModule.cs"
                                    int csharp2cuda_temp_144 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_144))))
                                        break;
#line 322 "AdvancedModule.cs"
#line 322 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_145 = &(sum);
#line 322 "AdvancedModule.cs"
                                    float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 322 "AdvancedModule.cs"
                                    float csharp2cuda_temp_147 = (a)[left];
#line 322 "AdvancedModule.cs"
                                    float csharp2cuda_temp_148 = (a)[right];
                                    (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, fabsf(__fsub_rn(csharp2cuda_temp_147, csharp2cuda_temp_148))));
#line 321 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_143 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                                }
                            }
#line 320 "AdvancedModule.cs"
                            int* csharp2cuda_temp_141 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_141));
                        }
                    }
#line 323 "AdvancedModule.cs"
#line 323 "AdvancedModule.cs"
                    float* csharp2cuda_temp_149 = &((output)->scalar_value);
#line 324 "AdvancedModule.cs"
                    int csharp2cuda_temp_150 = (first)->count;
#line 324 "AdvancedModule.cs"
                    int csharp2cuda_temp_151 = (first)->count;
#line 323 "AdvancedModule.cs"
                    float csharp2cuda_temp_152 = __fdiv_rn(sum, __fmul_rn(__fmul_rn(2.0f, ((float)(csharp2cuda_temp_150))), mathblocks_compensated_sum(a, csharp2cuda_temp_151)));
                    (*(csharp2cuda_temp_149) = csharp2cuda_temp_152);
#line 325 "AdvancedModule.cs"
                    break;
                }
#line 327 "AdvancedModule.cs"
            case 7:
#line 328 "AdvancedModule.cs"
#line 328 "AdvancedModule.cs"
                int csharp2cuda_temp_153 = (first)->count;
                if (((csharp2cuda_temp_153) <= (0)))
#line 329 "AdvancedModule.cs"
                {
#line 330 "AdvancedModule.cs"
#line 330 "AdvancedModule.cs"
                    int* csharp2cuda_temp_154 = &((output)->valid);
                    (*(csharp2cuda_temp_154) = 0);
#line 331 "AdvancedModule.cs"
                    break;
                }
#line 333 "AdvancedModule.cs"
#line 333 "AdvancedModule.cs"
                int csharp2cuda_temp_155 = (first)->count;
#line 333 "AdvancedModule.cs"
                bool csharp2cuda_temp_156 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_155, 1));
                if ((!(csharp2cuda_temp_156)))
                {
#line 334 "AdvancedModule.cs"
                    break;
                }
#line 335 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 336 "AdvancedModule.cs"
                {
#line 337 "AdvancedModule.cs"
#line 337 "AdvancedModule.cs"
                    int* csharp2cuda_temp_157 = &((output)->valid);
                    (*(csharp2cuda_temp_157) = 0);
#line 338 "AdvancedModule.cs"
                    break;
                }
#line 340 "AdvancedModule.cs"
#line 340 "AdvancedModule.cs"
                float* csharp2cuda_temp_158 = &((result)[0]);
                (*(csharp2cuda_temp_158) = 0.0f);
#line 341 "AdvancedModule.cs"
                {
#line 341 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 341 "AdvancedModule.cs"
                        int csharp2cuda_temp_160 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_160))))
                            break;
#line 342 "AdvancedModule.cs"
#line 342 "AdvancedModule.cs"
                        float* csharp2cuda_temp_161 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 342 "AdvancedModule.cs"
                        float csharp2cuda_temp_162 = (a)[index];
                        (*(csharp2cuda_temp_161) = csharp2cuda_temp_162);
#line 341 "AdvancedModule.cs"
                        int* csharp2cuda_temp_159 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                    }
                }
#line 343 "AdvancedModule.cs"
                {
#line 344 "AdvancedModule.cs"
                    int csharp2cuda_temp_163 = (first)->count;
#line 344 "AdvancedModule.cs"
                    float* sorted = mathblocks_stable_merge_sort(csharp2cuda_pointer_add(result, 1), scratch, csharp2cuda_temp_163, false);
#line 345 "AdvancedModule.cs"
                    if (((((void*)(sorted))) != (((void*)(csharp2cuda_pointer_add(result, 1))))))
                    {
#line 346 "AdvancedModule.cs"
                        {
#line 346 "AdvancedModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 346 "AdvancedModule.cs"
                                int csharp2cuda_temp_165 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_165))))
                                    break;
#line 347 "AdvancedModule.cs"
#line 347 "AdvancedModule.cs"
                                float* csharp2cuda_temp_166 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 347 "AdvancedModule.cs"
                                float csharp2cuda_temp_167 = (sorted)[index];
                                (*(csharp2cuda_temp_166) = csharp2cuda_temp_167);
#line 346 "AdvancedModule.cs"
                                int* csharp2cuda_temp_164 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
                            }
                        }
                    }
                }
#line 349 "AdvancedModule.cs"
                {
#line 350 "AdvancedModule.cs"
                    int csharp2cuda_temp_168 = (first)->count;
#line 350 "AdvancedModule.cs"
                    float total = mathblocks_compensated_sum(csharp2cuda_pointer_add(result, 1), csharp2cuda_temp_168);
#line 351 "AdvancedModule.cs"
                    {
#line 351 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 351 "AdvancedModule.cs"
                            int csharp2cuda_temp_170 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_170))))
                                break;
#line 352 "AdvancedModule.cs"
#line 352 "AdvancedModule.cs"
                            float* csharp2cuda_temp_171 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 352 "AdvancedModule.cs"
                            float csharp2cuda_temp_172 = (result)[index];
#line 352 "AdvancedModule.cs"
                            float csharp2cuda_temp_173 = (result)[csharp2cuda_i32_add(index, 1)];
#line 352 "AdvancedModule.cs"
                            float csharp2cuda_temp_174 = __fdiv_rn(csharp2cuda_temp_173, total);
                            (*(csharp2cuda_temp_171) = __fadd_rn(csharp2cuda_temp_172, csharp2cuda_temp_174));
#line 351 "AdvancedModule.cs"
                            int* csharp2cuda_temp_169 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                        }
                    }
#line 353 "AdvancedModule.cs"
                    break;
                }
#line 355 "AdvancedModule.cs"
            case 8:
#line 356 "AdvancedModule.cs"
#line 356 "AdvancedModule.cs"
                int csharp2cuda_temp_175 = (first)->rows;
#line 356 "AdvancedModule.cs"
                int csharp2cuda_temp_176 = (first)->columns;
#line 356 "AdvancedModule.cs"
                bool csharp2cuda_temp_177;
#line 356 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_175) != (csharp2cuda_temp_176))))
                {
#line 356 "AdvancedModule.cs"
                    int csharp2cuda_temp_178 = (first)->rows;
#line 356 "AdvancedModule.cs"
                    int csharp2cuda_temp_179 = (second)->count;
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_177 = ((csharp2cuda_temp_178) != (csharp2cuda_temp_179));
                }
                else
                {
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_177 = true;
                }
#line 356 "AdvancedModule.cs"
                bool csharp2cuda_temp_180;
#line 356 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_177))
                {
#line 357 "AdvancedModule.cs"
                    int csharp2cuda_temp_181 = (first)->rows;
#line 357 "AdvancedModule.cs"
                    int csharp2cuda_temp_182 = (first)->columns;
#line 357 "AdvancedModule.cs"
                    bool csharp2cuda_temp_183 = mathblocks_advanced_transition(a, csharp2cuda_temp_181, csharp2cuda_temp_182);
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_180 = (!(csharp2cuda_temp_183));
                }
                else
                {
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_180 = true;
                }
#line 356 "AdvancedModule.cs"
                bool csharp2cuda_temp_184;
#line 356 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_180))
                {
#line 358 "AdvancedModule.cs"
                    int csharp2cuda_temp_185 = (second)->count;
#line 358 "AdvancedModule.cs"
                    bool csharp2cuda_temp_186 = mathblocks_advanced_distribution(b, csharp2cuda_temp_185);
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_184 = (!(csharp2cuda_temp_186));
                }
                else
                {
#line 356 "AdvancedModule.cs"
                    csharp2cuda_temp_184 = true;
                }
                if (csharp2cuda_temp_184)
#line 359 "AdvancedModule.cs"
                {
#line 360 "AdvancedModule.cs"
#line 360 "AdvancedModule.cs"
                    int* csharp2cuda_temp_187 = &((output)->valid);
                    (*(csharp2cuda_temp_187) = 0);
#line 361 "AdvancedModule.cs"
                    break;
                }
#line 363 "AdvancedModule.cs"
                {
#line 364 "AdvancedModule.cs"
                    float total = 0.0f;
#line 365 "AdvancedModule.cs"
                    {
#line 365 "AdvancedModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 365 "AdvancedModule.cs"
                            int csharp2cuda_temp_189 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_189))))
                                break;
#line 366 "AdvancedModule.cs"
                            {
#line 366 "AdvancedModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 366 "AdvancedModule.cs"
                                    int csharp2cuda_temp_191 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_191))))
                                        break;
#line 367 "AdvancedModule.cs"
                                    {
#line 368 "AdvancedModule.cs"
                                        float csharp2cuda_temp_192 = (b)[row];
#line 368 "AdvancedModule.cs"
                                        int csharp2cuda_temp_193 = (first)->columns;
#line 368 "AdvancedModule.cs"
                                        float csharp2cuda_temp_194 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_193), column)];
#line 368 "AdvancedModule.cs"
                                        float forward = __fmul_rn(csharp2cuda_temp_192, csharp2cuda_temp_194);
#line 369 "AdvancedModule.cs"
                                        float csharp2cuda_temp_195 = (b)[column];
#line 369 "AdvancedModule.cs"
                                        int csharp2cuda_temp_196 = (first)->columns;
#line 369 "AdvancedModule.cs"
                                        float csharp2cuda_temp_197 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_196), row)];
#line 369 "AdvancedModule.cs"
                                        float reverse = __fmul_rn(csharp2cuda_temp_195, csharp2cuda_temp_197);
#line 370 "AdvancedModule.cs"
#line 370 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_198;
#line 370 "AdvancedModule.cs"
                                        if (((forward) > (0.0f)))
                                        {
#line 370 "AdvancedModule.cs"
                                            csharp2cuda_temp_198 = ((reverse) == (0.0f));
                                        }
                                        else
                                        {
#line 370 "AdvancedModule.cs"
                                            csharp2cuda_temp_198 = false;
                                        }
                                        if (csharp2cuda_temp_198)
#line 371 "AdvancedModule.cs"
                                        {
#line 372 "AdvancedModule.cs"
#line 372 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_199 = &((output)->valid);
                                            (*(csharp2cuda_temp_199) = 0);
#line 373 "AdvancedModule.cs"
                                            break;
                                        }
#line 375 "AdvancedModule.cs"
#line 375 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_200;
#line 375 "AdvancedModule.cs"
                                        if (((forward) > (0.0f)))
                                        {
#line 375 "AdvancedModule.cs"
                                            csharp2cuda_temp_200 = ((reverse) > (0.0f));
                                        }
                                        else
                                        {
#line 375 "AdvancedModule.cs"
                                            csharp2cuda_temp_200 = false;
                                        }
                                        if (csharp2cuda_temp_200)
                                        {
#line 376 "AdvancedModule.cs"
#line 376 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_201 = &(total);
#line 376 "AdvancedModule.cs"
                                            float csharp2cuda_temp_202 = *(csharp2cuda_temp_201);
#line 376 "AdvancedModule.cs"
                                            float csharp2cuda_temp_203 = __fdiv_rn(forward, reverse);
                                            (*(csharp2cuda_temp_201) = __fadd_rn(csharp2cuda_temp_202, __fmul_rn(forward, mathblocks_natural_logarithm(csharp2cuda_temp_203))));
                                        }
                                    }
#line 366 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_190 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
                                }
                            }
#line 365 "AdvancedModule.cs"
                            int* csharp2cuda_temp_188 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
                        }
                    }
#line 378 "AdvancedModule.cs"
#line 378 "AdvancedModule.cs"
                    float* csharp2cuda_temp_204 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_204) = total);
#line 379 "AdvancedModule.cs"
                    break;
                }
#line 381 "AdvancedModule.cs"
            case 9:
#line 382 "AdvancedModule.cs"
#line 382 "AdvancedModule.cs"
                int csharp2cuda_temp_205 = (first)->rows;
#line 382 "AdvancedModule.cs"
                int csharp2cuda_temp_206 = (first)->columns;
#line 382 "AdvancedModule.cs"
                bool csharp2cuda_temp_207 = mathblocks_advanced_transition(a, csharp2cuda_temp_205, csharp2cuda_temp_206);
                if ((!(csharp2cuda_temp_207)))
#line 383 "AdvancedModule.cs"
                {
#line 384 "AdvancedModule.cs"
#line 384 "AdvancedModule.cs"
                    int* csharp2cuda_temp_208 = &((output)->valid);
                    (*(csharp2cuda_temp_208) = 0);
#line 385 "AdvancedModule.cs"
                    break;
                }
#line 387 "AdvancedModule.cs"
#line 387 "AdvancedModule.cs"
                int csharp2cuda_temp_209 = (first)->rows;
#line 387 "AdvancedModule.cs"
                bool csharp2cuda_temp_210 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_209);
                if ((!(csharp2cuda_temp_210)))
                {
#line 388 "AdvancedModule.cs"
                    break;
                }
#line 389 "AdvancedModule.cs"
#line 389 "AdvancedModule.cs"
                bool csharp2cuda_temp_211;
#line 389 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
#line 389 "AdvancedModule.cs"
                    int csharp2cuda_temp_212 = (first)->rows;
#line 389 "AdvancedModule.cs"
                    csharp2cuda_temp_211 = ((csharp2cuda_temp_212) > (0));
                }
                else
                {
#line 389 "AdvancedModule.cs"
                    csharp2cuda_temp_211 = false;
                }
                if (csharp2cuda_temp_211)
#line 390 "AdvancedModule.cs"
                {
#line 391 "AdvancedModule.cs"
#line 391 "AdvancedModule.cs"
                    int* csharp2cuda_temp_213 = &((output)->valid);
                    (*(csharp2cuda_temp_213) = 0);
#line 392 "AdvancedModule.cs"
                    break;
                }
#line 394 "AdvancedModule.cs"
                {
#line 395 "AdvancedModule.cs"
                    int iterations = 0;
#line 396 "AdvancedModule.cs"
#line 396 "AdvancedModule.cs"
                    float csharp2cuda_temp_214 = (second)->scalar_value;
#line 396 "AdvancedModule.cs"
                    int* csharp2cuda_temp_215 = &(iterations);
#line 396 "AdvancedModule.cs"
                    bool csharp2cuda_temp_216 = mathblocks_sequence_positive_integer(csharp2cuda_temp_214, csharp2cuda_temp_215);
#line 396 "AdvancedModule.cs"
                    bool csharp2cuda_temp_217;
#line 396 "AdvancedModule.cs"
                    if (!((!(csharp2cuda_temp_216))))
                    {
#line 396 "AdvancedModule.cs"
                        csharp2cuda_temp_217 = ((iterations) > (mathblocks_limit_iteration_count()));
                    }
                    else
                    {
#line 396 "AdvancedModule.cs"
                        csharp2cuda_temp_217 = true;
                    }
                    if (csharp2cuda_temp_217)
#line 397 "AdvancedModule.cs"
                    {
#line 398 "AdvancedModule.cs"
#line 398 "AdvancedModule.cs"
                        int* csharp2cuda_temp_218 = &((output)->valid);
                        (*(csharp2cuda_temp_218) = 0);
#line 399 "AdvancedModule.cs"
                        break;
                    }
#line 401 "AdvancedModule.cs"
                    {
#line 401 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 401 "AdvancedModule.cs"
                            int csharp2cuda_temp_220 = (first)->rows;
                            if (!(((index) < (csharp2cuda_temp_220))))
                                break;
#line 402 "AdvancedModule.cs"
#line 402 "AdvancedModule.cs"
                            float* csharp2cuda_temp_221 = &((result)[index]);
#line 402 "AdvancedModule.cs"
                            int csharp2cuda_temp_222 = (first)->rows;
#line 402 "AdvancedModule.cs"
                            float csharp2cuda_temp_223 = __fdiv_rn(1.0f, ((float)(csharp2cuda_temp_222)));
                            (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
#line 401 "AdvancedModule.cs"
                            int* csharp2cuda_temp_219 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_219));
                        }
                    }
#line 403 "AdvancedModule.cs"
                    {
#line 403 "AdvancedModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 404 "AdvancedModule.cs"
                            {
#line 405 "AdvancedModule.cs"
                                {
#line 405 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 405 "AdvancedModule.cs"
                                        int csharp2cuda_temp_226 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_226))))
                                            break;
#line 406 "AdvancedModule.cs"
#line 406 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_227 = &((scratch)[index]);
                                        (*(csharp2cuda_temp_227) = 0.0f);
#line 405 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_225 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
                                    }
                                }
#line 407 "AdvancedModule.cs"
                                {
#line 407 "AdvancedModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 407 "AdvancedModule.cs"
                                        int csharp2cuda_temp_229 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_229))))
                                            break;
#line 408 "AdvancedModule.cs"
                                        {
#line 408 "AdvancedModule.cs"
                                            int column = 0;
                                            while (true)
                                            {
#line 408 "AdvancedModule.cs"
                                                int csharp2cuda_temp_231 = (first)->columns;
                                                if (!(((column) < (csharp2cuda_temp_231))))
                                                    break;
#line 409 "AdvancedModule.cs"
#line 409 "AdvancedModule.cs"
                                                float* csharp2cuda_temp_232 = &((scratch)[column]);
#line 409 "AdvancedModule.cs"
                                                float csharp2cuda_temp_233 = *(csharp2cuda_temp_232);
#line 409 "AdvancedModule.cs"
                                                float csharp2cuda_temp_234 = (result)[row];
#line 409 "AdvancedModule.cs"
                                                int csharp2cuda_temp_235 = (first)->columns;
#line 409 "AdvancedModule.cs"
                                                float csharp2cuda_temp_236 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_235), column)];
                                                (*(csharp2cuda_temp_232) = __fadd_rn(csharp2cuda_temp_233, __fmul_rn(csharp2cuda_temp_234, csharp2cuda_temp_236)));
#line 408 "AdvancedModule.cs"
                                                int* csharp2cuda_temp_230 = &(column);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_230));
                                            }
                                        }
#line 407 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_228 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
                                    }
                                }
#line 410 "AdvancedModule.cs"
                                {
#line 410 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 410 "AdvancedModule.cs"
                                        int csharp2cuda_temp_238 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_238))))
                                            break;
#line 411 "AdvancedModule.cs"
#line 411 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_239 = &((result)[index]);
#line 411 "AdvancedModule.cs"
                                        float csharp2cuda_temp_240 = (scratch)[index];
                                        (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
#line 410 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_237 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
                                    }
                                }
                            }
#line 403 "AdvancedModule.cs"
                            int* csharp2cuda_temp_224 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_224));
                        }
                    }
#line 413 "AdvancedModule.cs"
                    break;
                }
#line 415 "AdvancedModule.cs"
            case 10:
#line 416 "AdvancedModule.cs"
#line 416 "AdvancedModule.cs"
                int csharp2cuda_temp_241 = (first)->count;
                if (((csharp2cuda_temp_241) <= (0)))
#line 417 "AdvancedModule.cs"
                {
#line 418 "AdvancedModule.cs"
#line 418 "AdvancedModule.cs"
                    int* csharp2cuda_temp_242 = &((output)->valid);
                    (*(csharp2cuda_temp_242) = 0);
#line 419 "AdvancedModule.cs"
                    break;
                }
#line 421 "AdvancedModule.cs"
#line 421 "AdvancedModule.cs"
                int csharp2cuda_temp_243 = (first)->count;
#line 421 "AdvancedModule.cs"
                bool csharp2cuda_temp_244 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_243);
                if ((!(csharp2cuda_temp_244)))
                {
#line 422 "AdvancedModule.cs"
                    break;
                }
#line 423 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 424 "AdvancedModule.cs"
                {
#line 425 "AdvancedModule.cs"
#line 425 "AdvancedModule.cs"
                    int* csharp2cuda_temp_245 = &((output)->valid);
                    (*(csharp2cuda_temp_245) = 0);
#line 426 "AdvancedModule.cs"
                    break;
                }
#line 428 "AdvancedModule.cs"
                {
#line 429 "AdvancedModule.cs"
                    float* means = scratch;
#line 430 "AdvancedModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 430 "AdvancedModule.cs"
                    int* weights = ((int*)(csharp2cuda_pointer_add(means, csharp2cuda_temp_246)));
#line 431 "AdvancedModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
#line 431 "AdvancedModule.cs"
                    int* starts = csharp2cuda_pointer_add(weights, csharp2cuda_temp_247);
#line 432 "AdvancedModule.cs"
                    int block_count = 0;
#line 433 "AdvancedModule.cs"
                    {
#line 433 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 433 "AdvancedModule.cs"
                            int csharp2cuda_temp_249 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_249))))
                                break;
#line 434 "AdvancedModule.cs"
                            {
#line 435 "AdvancedModule.cs"
#line 435 "AdvancedModule.cs"
                                float* csharp2cuda_temp_250 = &((means)[block_count]);
#line 435 "AdvancedModule.cs"
                                float csharp2cuda_temp_251 = (a)[index];
                                (*(csharp2cuda_temp_250) = csharp2cuda_temp_251);
#line 436 "AdvancedModule.cs"
#line 436 "AdvancedModule.cs"
                                int* csharp2cuda_temp_252 = &((weights)[block_count]);
                                (*(csharp2cuda_temp_252) = 1);
#line 437 "AdvancedModule.cs"
#line 437 "AdvancedModule.cs"
                                int* csharp2cuda_temp_253 = &((starts)[block_count]);
                                (*(csharp2cuda_temp_253) = index);
#line 438 "AdvancedModule.cs"
#line 438 "AdvancedModule.cs"
                                int* csharp2cuda_temp_254 = &(block_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_254));
#line 439 "AdvancedModule.cs"
                                while (true)
                                {
#line 439 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_255;
#line 439 "AdvancedModule.cs"
                                    if (((block_count) >= (2)))
                                    {
#line 439 "AdvancedModule.cs"
                                        float csharp2cuda_temp_256 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 439 "AdvancedModule.cs"
                                        float csharp2cuda_temp_257 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 439 "AdvancedModule.cs"
                                        csharp2cuda_temp_255 = ((csharp2cuda_temp_256) > (csharp2cuda_temp_257));
                                    }
                                    else
                                    {
#line 439 "AdvancedModule.cs"
                                        csharp2cuda_temp_255 = false;
                                    }
                                    if (!(csharp2cuda_temp_255))
                                        break;
#line 440 "AdvancedModule.cs"
                                    {
#line 441 "AdvancedModule.cs"
                                        int csharp2cuda_temp_258 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 441 "AdvancedModule.cs"
                                        int csharp2cuda_temp_259 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 441 "AdvancedModule.cs"
                                        int combined_weight = csharp2cuda_i32_add(csharp2cuda_temp_258, csharp2cuda_temp_259);
#line 442 "AdvancedModule.cs"
#line 442 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_260 = &((means)[csharp2cuda_i32_sub(block_count, 2)]);
#line 443 "AdvancedModule.cs"
                                        float csharp2cuda_temp_261 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 443 "AdvancedModule.cs"
                                        int csharp2cuda_temp_262 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 444 "AdvancedModule.cs"
                                        float csharp2cuda_temp_263 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 444 "AdvancedModule.cs"
                                        int csharp2cuda_temp_264 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 443 "AdvancedModule.cs"
                                        float csharp2cuda_temp_265 = __fdiv_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_261, ((float)(csharp2cuda_temp_262))), __fmul_rn(csharp2cuda_temp_263, ((float)(csharp2cuda_temp_264)))), ((float)(combined_weight)));
                                        (*(csharp2cuda_temp_260) = csharp2cuda_temp_265);
#line 446 "AdvancedModule.cs"
#line 446 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_266 = &((weights)[csharp2cuda_i32_sub(block_count, 2)]);
                                        (*(csharp2cuda_temp_266) = combined_weight);
#line 447 "AdvancedModule.cs"
#line 447 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_267 = &(block_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_267));
                                    }
                                }
                            }
#line 433 "AdvancedModule.cs"
                            int* csharp2cuda_temp_248 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
                        }
                    }
#line 450 "AdvancedModule.cs"
                    {
#line 450 "AdvancedModule.cs"
                        int block = 0;
                        while (true)
                        {
                            if (!(((block) < (block_count))))
                                break;
#line 451 "AdvancedModule.cs"
                            {
#line 452 "AdvancedModule.cs"
                                int csharp2cuda_temp_269;
#line 452 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_add(block, 1)) < (block_count)))
                                {
#line 452 "AdvancedModule.cs"
                                    csharp2cuda_temp_269 = (starts)[csharp2cuda_i32_add(block, 1)];
                                }
                                else
                                {
#line 452 "AdvancedModule.cs"
                                    csharp2cuda_temp_269 = (first)->count;
                                }
#line 452 "AdvancedModule.cs"
                                int end = csharp2cuda_temp_269;
#line 453 "AdvancedModule.cs"
                                {
#line 453 "AdvancedModule.cs"
                                    int index = (starts)[block];
                                    while (true)
                                    {
                                        if (!(((index) < (end))))
                                            break;
#line 454 "AdvancedModule.cs"
#line 454 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_271 = &((result)[index]);
#line 454 "AdvancedModule.cs"
                                        float csharp2cuda_temp_272 = (means)[block];
                                        (*(csharp2cuda_temp_271) = csharp2cuda_temp_272);
#line 453 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_270 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
                                    }
                                }
                            }
#line 450 "AdvancedModule.cs"
                            int* csharp2cuda_temp_268 = &(block);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
                        }
                    }
#line 456 "AdvancedModule.cs"
                    break;
                }
#line 458 "AdvancedModule.cs"
            case 11:
#line 459 "AdvancedModule.cs"
#line 459 "AdvancedModule.cs"
                int csharp2cuda_temp_273 = (first)->count;
#line 459 "AdvancedModule.cs"
                int csharp2cuda_temp_274 = (second)->count;
#line 459 "AdvancedModule.cs"
                bool csharp2cuda_temp_275;
#line 459 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_273) != (csharp2cuda_temp_274))))
                {
#line 459 "AdvancedModule.cs"
                    bool csharp2cuda_temp_276;
#line 459 "AdvancedModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
                    {
#line 459 "AdvancedModule.cs"
                        int csharp2cuda_temp_277 = (first)->count;
#line 459 "AdvancedModule.cs"
                        csharp2cuda_temp_276 = ((csharp2cuda_temp_277) > (0));
                    }
                    else
                    {
#line 459 "AdvancedModule.cs"
                        csharp2cuda_temp_276 = false;
                    }
#line 459 "AdvancedModule.cs"
                    csharp2cuda_temp_275 = csharp2cuda_temp_276;
                }
                else
                {
#line 459 "AdvancedModule.cs"
                    csharp2cuda_temp_275 = true;
                }
                if (csharp2cuda_temp_275)
#line 460 "AdvancedModule.cs"
                {
#line 461 "AdvancedModule.cs"
#line 461 "AdvancedModule.cs"
                    int* csharp2cuda_temp_278 = &((output)->valid);
                    (*(csharp2cuda_temp_278) = 0);
#line 462 "AdvancedModule.cs"
                    break;
                }
#line 465 "AdvancedModule.cs"
#line 465 "AdvancedModule.cs"
                int csharp2cuda_temp_279 = (first)->count;
                if (((csharp2cuda_temp_279) == (0)))
#line 466 "AdvancedModule.cs"
                {
#line 467 "AdvancedModule.cs"
#line 467 "AdvancedModule.cs"
                    int* csharp2cuda_temp_280 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_280) = 1);
#line 468 "AdvancedModule.cs"
                    break;
                }
#line 470 "AdvancedModule.cs"
                {
#line 471 "AdvancedModule.cs"
                    float* left_sorted = scratch;
#line 472 "AdvancedModule.cs"
                    int csharp2cuda_temp_281 = (first)->count;
#line 472 "AdvancedModule.cs"
                    float* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_281);
#line 473 "AdvancedModule.cs"
#line 473 "AdvancedModule.cs"
                    int csharp2cuda_temp_282 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_282, left_sorted, true);
#line 474 "AdvancedModule.cs"
#line 474 "AdvancedModule.cs"
                    int csharp2cuda_temp_283 = (first)->count;
                    mathblocks_statistics_sort_copy(b, csharp2cuda_temp_283, right_sorted, true);
#line 475 "AdvancedModule.cs"
                    float left_sum = 0.0f;
#line 476 "AdvancedModule.cs"
                    float right_sum = 0.0f;
#line 477 "AdvancedModule.cs"
                    bool majorizes = true;
#line 478 "AdvancedModule.cs"
                    {
#line 478 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 478 "AdvancedModule.cs"
                            int csharp2cuda_temp_285 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_285))))
                                break;
#line 479 "AdvancedModule.cs"
                            {
#line 480 "AdvancedModule.cs"
#line 480 "AdvancedModule.cs"
                                float* csharp2cuda_temp_286 = &(left_sum);
#line 480 "AdvancedModule.cs"
                                float csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
#line 480 "AdvancedModule.cs"
                                float csharp2cuda_temp_288 = (left_sorted)[index];
                                (*(csharp2cuda_temp_286) = __fadd_rn(csharp2cuda_temp_287, csharp2cuda_temp_288));
#line 481 "AdvancedModule.cs"
#line 481 "AdvancedModule.cs"
                                float* csharp2cuda_temp_289 = &(right_sum);
#line 481 "AdvancedModule.cs"
                                float csharp2cuda_temp_290 = *(csharp2cuda_temp_289);
#line 481 "AdvancedModule.cs"
                                float csharp2cuda_temp_291 = (right_sorted)[index];
                                (*(csharp2cuda_temp_289) = __fadd_rn(csharp2cuda_temp_290, csharp2cuda_temp_291));
#line 482 "AdvancedModule.cs"
#line 482 "AdvancedModule.cs"
                                int csharp2cuda_temp_292 = (first)->count;
#line 482 "AdvancedModule.cs"
                                bool csharp2cuda_temp_293;
#line 482 "AdvancedModule.cs"
                                if (((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_292, 1))))
                                {
#line 482 "AdvancedModule.cs"
                                    csharp2cuda_temp_293 = ((left_sum) < (right_sum));
                                }
                                else
                                {
#line 482 "AdvancedModule.cs"
                                    csharp2cuda_temp_293 = false;
                                }
                                if (csharp2cuda_temp_293)
                                {
#line 483 "AdvancedModule.cs"
#line 483 "AdvancedModule.cs"
                                    bool* csharp2cuda_temp_294 = &(majorizes);
                                    (*(csharp2cuda_temp_294) = false);
                                }
                            }
#line 478 "AdvancedModule.cs"
                            int* csharp2cuda_temp_284 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_284));
                        }
                    }
#line 485 "AdvancedModule.cs"
#line 485 "AdvancedModule.cs"
                    int* csharp2cuda_temp_295 = &((output)->boolean_value);
#line 485 "AdvancedModule.cs"
                    bool csharp2cuda_temp_296;
#line 485 "AdvancedModule.cs"
                    if (majorizes)
                    {
#line 485 "AdvancedModule.cs"
                        csharp2cuda_temp_296 = ((left_sum) == (right_sum));
                    }
                    else
                    {
#line 485 "AdvancedModule.cs"
                        csharp2cuda_temp_296 = false;
                    }
#line 485 "AdvancedModule.cs"
                    int csharp2cuda_temp_297;
#line 485 "AdvancedModule.cs"
                    if (csharp2cuda_temp_296)
                    {
#line 485 "AdvancedModule.cs"
                        csharp2cuda_temp_297 = 1;
                    }
                    else
                    {
#line 485 "AdvancedModule.cs"
                        csharp2cuda_temp_297 = 0;
                    }
                    (*(csharp2cuda_temp_295) = csharp2cuda_temp_297);
#line 486 "AdvancedModule.cs"
                    break;
                }
#line 488 "AdvancedModule.cs"
            case 12:
#line 489 "AdvancedModule.cs"
#line 489 "AdvancedModule.cs"
                int csharp2cuda_temp_298 = (first)->count;
#line 489 "AdvancedModule.cs"
                bool csharp2cuda_temp_299;
#line 489 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_298) <= (0))))
                {
#line 489 "AdvancedModule.cs"
                    int csharp2cuda_temp_300 = (first)->count;
#line 489 "AdvancedModule.cs"
                    int csharp2cuda_temp_301 = (second)->count;
#line 489 "AdvancedModule.cs"
                    csharp2cuda_temp_299 = ((csharp2cuda_temp_300) != (csharp2cuda_temp_301));
                }
                else
                {
#line 489 "AdvancedModule.cs"
                    csharp2cuda_temp_299 = true;
                }
                if (csharp2cuda_temp_299)
#line 490 "AdvancedModule.cs"
                {
#line 491 "AdvancedModule.cs"
#line 491 "AdvancedModule.cs"
                    int* csharp2cuda_temp_302 = &((output)->valid);
                    (*(csharp2cuda_temp_302) = 0);
#line 492 "AdvancedModule.cs"
                    break;
                }
#line 494 "AdvancedModule.cs"
                {
#line 495 "AdvancedModule.cs"
                    float minimum = mathblocks_positive_infinity();
#line 496 "AdvancedModule.cs"
                    float maximum = (-(mathblocks_positive_infinity()));
#line 497 "AdvancedModule.cs"
                    {
#line 497 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 497 "AdvancedModule.cs"
                            int csharp2cuda_temp_304 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_304))))
                                break;
#line 498 "AdvancedModule.cs"
                            {
#line 499 "AdvancedModule.cs"
#line 499 "AdvancedModule.cs"
                                float csharp2cuda_temp_305 = (a)[index];
#line 499 "AdvancedModule.cs"
                                bool csharp2cuda_temp_306;
#line 499 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_305) <= (0.0f))))
                                {
#line 499 "AdvancedModule.cs"
                                    float csharp2cuda_temp_307 = (b)[index];
#line 499 "AdvancedModule.cs"
                                    csharp2cuda_temp_306 = ((csharp2cuda_temp_307) <= (0.0f));
                                }
                                else
                                {
#line 499 "AdvancedModule.cs"
                                    csharp2cuda_temp_306 = true;
                                }
                                if (csharp2cuda_temp_306)
#line 500 "AdvancedModule.cs"
                                {
#line 501 "AdvancedModule.cs"
#line 501 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_308 = &((output)->valid);
                                    (*(csharp2cuda_temp_308) = 0);
#line 502 "AdvancedModule.cs"
                                    break;
                                }
#line 504 "AdvancedModule.cs"
                                float csharp2cuda_temp_309 = (a)[index];
#line 504 "AdvancedModule.cs"
                                float csharp2cuda_temp_310 = (b)[index];
#line 504 "AdvancedModule.cs"
                                float ratio = __fdiv_rn(csharp2cuda_temp_309, csharp2cuda_temp_310);
#line 505 "AdvancedModule.cs"
#line 505 "AdvancedModule.cs"
                                float* csharp2cuda_temp_311 = &(minimum);
#line 505 "AdvancedModule.cs"
                                float csharp2cuda_temp_312;
#line 505 "AdvancedModule.cs"
                                if (((minimum) < (ratio)))
                                {
#line 505 "AdvancedModule.cs"
                                    csharp2cuda_temp_312 = minimum;
                                }
                                else
                                {
#line 505 "AdvancedModule.cs"
                                    csharp2cuda_temp_312 = ratio;
                                }
                                (*(csharp2cuda_temp_311) = csharp2cuda_temp_312);
#line 506 "AdvancedModule.cs"
#line 506 "AdvancedModule.cs"
                                float* csharp2cuda_temp_313 = &(maximum);
#line 506 "AdvancedModule.cs"
                                float csharp2cuda_temp_314;
#line 506 "AdvancedModule.cs"
                                if (((maximum) > (ratio)))
                                {
#line 506 "AdvancedModule.cs"
                                    csharp2cuda_temp_314 = maximum;
                                }
                                else
                                {
#line 506 "AdvancedModule.cs"
                                    csharp2cuda_temp_314 = ratio;
                                }
                                (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
                            }
#line 497 "AdvancedModule.cs"
                            int* csharp2cuda_temp_303 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
                        }
                    }
#line 508 "AdvancedModule.cs"
#line 508 "AdvancedModule.cs"
                    float* csharp2cuda_temp_315 = &((output)->scalar_value);
#line 508 "AdvancedModule.cs"
                    float csharp2cuda_temp_316 = __fdiv_rn(maximum, minimum);
                    (*(csharp2cuda_temp_315) = mathblocks_natural_logarithm(csharp2cuda_temp_316));
#line 509 "AdvancedModule.cs"
                    break;
                }
#line 511 "AdvancedModule.cs"
            case 13:
            case 16:
#line 513 "AdvancedModule.cs"
#line 513 "AdvancedModule.cs"
                int csharp2cuda_temp_317 = (first)->count;
                if (((csharp2cuda_temp_317) <= (0)))
#line 514 "AdvancedModule.cs"
                {
#line 515 "AdvancedModule.cs"
#line 515 "AdvancedModule.cs"
                    int* csharp2cuda_temp_318 = &((output)->valid);
                    (*(csharp2cuda_temp_318) = 0);
#line 516 "AdvancedModule.cs"
                    break;
                }
#line 518 "AdvancedModule.cs"
#line 518 "AdvancedModule.cs"
                int csharp2cuda_temp_319 = (first)->count;
#line 518 "AdvancedModule.cs"
                bool csharp2cuda_temp_320 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_319);
                if ((!(csharp2cuda_temp_320)))
                {
#line 519 "AdvancedModule.cs"
                    break;
                }
#line 520 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 521 "AdvancedModule.cs"
                {
#line 522 "AdvancedModule.cs"
#line 522 "AdvancedModule.cs"
                    int* csharp2cuda_temp_321 = &((output)->valid);
                    (*(csharp2cuda_temp_321) = 0);
#line 523 "AdvancedModule.cs"
                    break;
                }
#line 525 "AdvancedModule.cs"
                {
#line 526 "AdvancedModule.cs"
                    int* hull = ((int*)(scratch));
#line 527 "AdvancedModule.cs"
                    int hull_count = 0;
#line 528 "AdvancedModule.cs"
                    bool concave = ((opcode) == (16));
#line 529 "AdvancedModule.cs"
                    {
#line 529 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 529 "AdvancedModule.cs"
                            int csharp2cuda_temp_323 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_323))))
                                break;
#line 530 "AdvancedModule.cs"
                            {
#line 531 "AdvancedModule.cs"
#line 531 "AdvancedModule.cs"
                                int* csharp2cuda_temp_324 = &(hull_count);
#line 531 "AdvancedModule.cs"
                                int csharp2cuda_temp_325 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_324));
#line 531 "AdvancedModule.cs"
                                int* csharp2cuda_temp_326 = &((hull)[csharp2cuda_temp_325]);
                                (*(csharp2cuda_temp_326) = index);
#line 532 "AdvancedModule.cs"
                                while (true)
                                {
                                    if (!(((hull_count) >= (3))))
                                        break;
#line 533 "AdvancedModule.cs"
                                    {
#line 534 "AdvancedModule.cs"
                                        int one = (hull)[csharp2cuda_i32_sub(hull_count, 3)];
#line 535 "AdvancedModule.cs"
                                        int middle = (hull)[csharp2cuda_i32_sub(hull_count, 2)];
#line 536 "AdvancedModule.cs"
                                        int last = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
#line 537 "AdvancedModule.cs"
                                        float csharp2cuda_temp_327 = (a)[middle];
#line 537 "AdvancedModule.cs"
                                        float csharp2cuda_temp_328 = (a)[one];
#line 537 "AdvancedModule.cs"
                                        float first_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_327, csharp2cuda_temp_328), ((float)(csharp2cuda_i32_sub(middle, one))));
#line 538 "AdvancedModule.cs"
                                        float csharp2cuda_temp_329 = (a)[last];
#line 538 "AdvancedModule.cs"
                                        float csharp2cuda_temp_330 = (a)[middle];
#line 538 "AdvancedModule.cs"
                                        float second_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_329, csharp2cuda_temp_330), ((float)(csharp2cuda_i32_sub(last, middle))));
#line 539 "AdvancedModule.cs"
#line 539 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_331;
#line 539 "AdvancedModule.cs"
                                        if (concave)
                                        {
#line 539 "AdvancedModule.cs"
                                            csharp2cuda_temp_331 = ((first_slope) >= (second_slope));
                                        }
                                        else
                                        {
#line 539 "AdvancedModule.cs"
                                            csharp2cuda_temp_331 = ((first_slope) <= (second_slope));
                                        }
                                        if (csharp2cuda_temp_331)
                                        {
#line 540 "AdvancedModule.cs"
                                            break;
                                        }
#line 541 "AdvancedModule.cs"
#line 541 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_332 = &((hull)[csharp2cuda_i32_sub(hull_count, 2)]);
#line 541 "AdvancedModule.cs"
                                        int csharp2cuda_temp_333 = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
                                        (*(csharp2cuda_temp_332) = csharp2cuda_temp_333);
#line 542 "AdvancedModule.cs"
#line 542 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_334 = &(hull_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_334));
                                    }
                                }
                            }
#line 529 "AdvancedModule.cs"
                            int* csharp2cuda_temp_322 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_322));
                        }
                    }
#line 545 "AdvancedModule.cs"
                    {
#line 545 "AdvancedModule.cs"
                        int segment = 1;
                        while (true)
                        {
                            if (!(((segment) < (hull_count))))
                                break;
#line 546 "AdvancedModule.cs"
                            {
#line 547 "AdvancedModule.cs"
                                int start = (hull)[csharp2cuda_i32_sub(segment, 1)];
#line 548 "AdvancedModule.cs"
                                int end = (hull)[segment];
#line 549 "AdvancedModule.cs"
                                {
#line 549 "AdvancedModule.cs"
                                    int index = start;
                                    while (true)
                                    {
                                        if (!(((index) <= (end))))
                                            break;
#line 550 "AdvancedModule.cs"
                                        {
#line 551 "AdvancedModule.cs"
                                            float weight = __fdiv_rn(((float)(csharp2cuda_i32_sub(index, start))), ((float)(csharp2cuda_i32_sub(end, start))));
#line 552 "AdvancedModule.cs"
#line 552 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_337 = &((result)[index]);
#line 552 "AdvancedModule.cs"
                                            float csharp2cuda_temp_338 = (a)[start];
#line 552 "AdvancedModule.cs"
                                            float csharp2cuda_temp_339 = (a)[end];
                                            (*(csharp2cuda_temp_337) = __fadd_rn(__fmul_rn(csharp2cuda_temp_338, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_339, weight)));
                                        }
#line 549 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_336 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
                                    }
                                }
                            }
#line 545 "AdvancedModule.cs"
                            int* csharp2cuda_temp_335 = &(segment);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                        }
                    }
#line 555 "AdvancedModule.cs"
                    break;
                }
#line 557 "AdvancedModule.cs"
            case 14:
#line 558 "AdvancedModule.cs"
#line 558 "AdvancedModule.cs"
                int csharp2cuda_temp_340 = (first)->count;
#line 558 "AdvancedModule.cs"
                bool csharp2cuda_temp_341;
#line 558 "AdvancedModule.cs"
                if (((csharp2cuda_temp_340) > (0)))
                {
#line 558 "AdvancedModule.cs"
                    csharp2cuda_temp_341 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 558 "AdvancedModule.cs"
                    csharp2cuda_temp_341 = false;
                }
                if (csharp2cuda_temp_341)
#line 559 "AdvancedModule.cs"
                {
#line 560 "AdvancedModule.cs"
#line 560 "AdvancedModule.cs"
                    int* csharp2cuda_temp_342 = &((output)->valid);
                    (*(csharp2cuda_temp_342) = 0);
#line 561 "AdvancedModule.cs"
                    break;
                }
#line 563 "AdvancedModule.cs"
                {
#line 563 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 563 "AdvancedModule.cs"
                        int csharp2cuda_temp_344 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_344))))
                            break;
#line 564 "AdvancedModule.cs"
#line 564 "AdvancedModule.cs"
                        float* csharp2cuda_temp_345 = &((scratch)[index]);
#line 564 "AdvancedModule.cs"
                        float csharp2cuda_temp_346 = (a)[index];
                        (*(csharp2cuda_temp_345) = csharp2cuda_temp_346);
#line 563 "AdvancedModule.cs"
                        int* csharp2cuda_temp_343 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_343));
                    }
                }
#line 565 "AdvancedModule.cs"
#line 565 "AdvancedModule.cs"
                int* csharp2cuda_temp_347 = &((output)->boolean_value);
                (*(csharp2cuda_temp_347) = 1);
#line 566 "AdvancedModule.cs"
                {
#line 566 "AdvancedModule.cs"
                    int order = 0;
#line 566 "AdvancedModule.cs"
                    int length = (first)->count;
                    while (true)
                    {
#line 567 "AdvancedModule.cs"
                        int csharp2cuda_temp_350 = (first)->count;
#line 567 "AdvancedModule.cs"
                        bool csharp2cuda_temp_351;
#line 567 "AdvancedModule.cs"
                        if (((order) < (csharp2cuda_temp_350)))
                        {
#line 567 "AdvancedModule.cs"
                            csharp2cuda_temp_351 = (output)->boolean_value;
                        }
                        else
                        {
#line 567 "AdvancedModule.cs"
                            csharp2cuda_temp_351 = false;
                        }
                        if (!(csharp2cuda_temp_351))
                            break;
#line 569 "AdvancedModule.cs"
                        {
#line 570 "AdvancedModule.cs"
                            float csharp2cuda_temp_352;
#line 570 "AdvancedModule.cs"
                            if (((csharp2cuda_i32_and(order, 1)) == (0)))
                            {
#line 570 "AdvancedModule.cs"
                                csharp2cuda_temp_352 = 1.0f;
                            }
                            else
                            {
#line 570 "AdvancedModule.cs"
                                csharp2cuda_temp_352 = (-(1.0f));
                            }
#line 570 "AdvancedModule.cs"
                            float sign = csharp2cuda_temp_352;
#line 571 "AdvancedModule.cs"
                            {
#line 571 "AdvancedModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 572 "AdvancedModule.cs"
#line 572 "AdvancedModule.cs"
                                    float csharp2cuda_temp_354 = (scratch)[index];
                                    if (((__fmul_rn(sign, csharp2cuda_temp_354)) < (0.0f)))
#line 573 "AdvancedModule.cs"
                                    {
#line 574 "AdvancedModule.cs"
#line 574 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_355 = &((output)->boolean_value);
                                        (*(csharp2cuda_temp_355) = 0);
#line 575 "AdvancedModule.cs"
                                        break;
                                    }
#line 571 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_353 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_353));
                                }
                            }
#line 577 "AdvancedModule.cs"
                            {
#line 577 "AdvancedModule.cs"
                                int index = 1;
                                while (true)
                                {
#line 577 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_357 = (output)->boolean_value;
#line 577 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_358;
#line 577 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_357)
                                    {
#line 577 "AdvancedModule.cs"
                                        csharp2cuda_temp_358 = ((index) < (length));
                                    }
                                    else
                                    {
#line 577 "AdvancedModule.cs"
                                        csharp2cuda_temp_358 = false;
                                    }
                                    if (!(csharp2cuda_temp_358))
                                        break;
#line 578 "AdvancedModule.cs"
#line 578 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_359 = &((scratch)[csharp2cuda_i32_sub(index, 1)]);
#line 578 "AdvancedModule.cs"
                                    float csharp2cuda_temp_360 = (scratch)[index];
#line 578 "AdvancedModule.cs"
                                    float csharp2cuda_temp_361 = (scratch)[csharp2cuda_i32_sub(index, 1)];
                                    (*(csharp2cuda_temp_359) = __fsub_rn(csharp2cuda_temp_360, csharp2cuda_temp_361));
#line 577 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_356 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_356));
                                }
                            }
                        }
#line 568 "AdvancedModule.cs"
                        int* csharp2cuda_temp_348 = &(order);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_348));
#line 568 "AdvancedModule.cs"
                        int* csharp2cuda_temp_349 = &(length);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_349));
                    }
                }
#line 580 "AdvancedModule.cs"
                break;
#line 581 "AdvancedModule.cs"
            case 15:
#line 582 "AdvancedModule.cs"
#line 582 "AdvancedModule.cs"
                int* csharp2cuda_temp_362 = &((output)->boolean_value);
                (*(csharp2cuda_temp_362) = 1);
#line 583 "AdvancedModule.cs"
                {
#line 583 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 583 "AdvancedModule.cs"
                        int csharp2cuda_temp_364 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_364))))
                            break;
#line 584 "AdvancedModule.cs"
#line 584 "AdvancedModule.cs"
                        float csharp2cuda_temp_365 = (a)[index];
                        if (((csharp2cuda_temp_365) < (0.0f)))
                        {
#line 584 "AdvancedModule.cs"
#line 584 "AdvancedModule.cs"
                            int* csharp2cuda_temp_366 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_366) = 0);
                        }
#line 583 "AdvancedModule.cs"
                        int* csharp2cuda_temp_363 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
                    }
                }
#line 585 "AdvancedModule.cs"
                {
#line 585 "AdvancedModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 585 "AdvancedModule.cs"
                        bool csharp2cuda_temp_368 = (output)->boolean_value;
#line 585 "AdvancedModule.cs"
                        bool csharp2cuda_temp_369;
#line 585 "AdvancedModule.cs"
                        if (csharp2cuda_temp_368)
                        {
#line 585 "AdvancedModule.cs"
                            int csharp2cuda_temp_370 = (first)->count;
#line 585 "AdvancedModule.cs"
                            csharp2cuda_temp_369 = ((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_370, 1)));
                        }
                        else
                        {
#line 585 "AdvancedModule.cs"
                            csharp2cuda_temp_369 = false;
                        }
                        if (!(csharp2cuda_temp_369))
                            break;
#line 586 "AdvancedModule.cs"
#line 586 "AdvancedModule.cs"
                        float csharp2cuda_temp_371 = (a)[index];
#line 586 "AdvancedModule.cs"
                        float csharp2cuda_temp_372 = (a)[index];
#line 586 "AdvancedModule.cs"
                        float csharp2cuda_temp_373 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 586 "AdvancedModule.cs"
                        float csharp2cuda_temp_374 = (a)[csharp2cuda_i32_add(index, 1)];
                        if (((__fmul_rn(csharp2cuda_temp_371, csharp2cuda_temp_372)) < (__fmul_rn(csharp2cuda_temp_373, csharp2cuda_temp_374))))
                        {
#line 587 "AdvancedModule.cs"
#line 587 "AdvancedModule.cs"
                            int* csharp2cuda_temp_375 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_375) = 0);
                        }
#line 585 "AdvancedModule.cs"
                        int* csharp2cuda_temp_367 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_367));
                    }
                }
#line 588 "AdvancedModule.cs"
                break;
#line 589 "AdvancedModule.cs"
            case 17:
#line 590 "AdvancedModule.cs"
#line 590 "AdvancedModule.cs"
                int csharp2cuda_temp_376 = (first)->count;
#line 590 "AdvancedModule.cs"
                bool csharp2cuda_temp_377 = mathblocks_advanced_distribution(a, csharp2cuda_temp_376);
                if ((!(csharp2cuda_temp_377)))
#line 591 "AdvancedModule.cs"
                {
#line 592 "AdvancedModule.cs"
#line 592 "AdvancedModule.cs"
                    int* csharp2cuda_temp_378 = &((output)->valid);
                    (*(csharp2cuda_temp_378) = 0);
#line 593 "AdvancedModule.cs"
                    break;
                }
#line 595 "AdvancedModule.cs"
#line 595 "AdvancedModule.cs"
                int csharp2cuda_temp_379 = (first)->count;
#line 595 "AdvancedModule.cs"
                bool csharp2cuda_temp_380 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_379);
                if ((!(csharp2cuda_temp_380)))
                {
#line 596 "AdvancedModule.cs"
                    break;
                }
#line 597 "AdvancedModule.cs"
                {
#line 598 "AdvancedModule.cs"
                    float survival = 1.0f;
#line 599 "AdvancedModule.cs"
                    {
#line 599 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 599 "AdvancedModule.cs"
                            int csharp2cuda_temp_382 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_382))))
                                break;
#line 600 "AdvancedModule.cs"
                            {
#line 601 "AdvancedModule.cs"
#line 601 "AdvancedModule.cs"
                                float* csharp2cuda_temp_383 = &((result)[index]);
#line 601 "AdvancedModule.cs"
                                float csharp2cuda_temp_384 = (a)[index];
#line 601 "AdvancedModule.cs"
                                float csharp2cuda_temp_385 = __fdiv_rn(csharp2cuda_temp_384, survival);
                                (*(csharp2cuda_temp_383) = csharp2cuda_temp_385);
#line 602 "AdvancedModule.cs"
#line 602 "AdvancedModule.cs"
                                float* csharp2cuda_temp_386 = &(survival);
#line 602 "AdvancedModule.cs"
                                float csharp2cuda_temp_387 = *(csharp2cuda_temp_386);
#line 602 "AdvancedModule.cs"
                                float csharp2cuda_temp_388 = (a)[index];
                                (*(csharp2cuda_temp_386) = __fsub_rn(csharp2cuda_temp_387, csharp2cuda_temp_388));
                            }
#line 599 "AdvancedModule.cs"
                            int* csharp2cuda_temp_381 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_381));
                        }
                    }
#line 604 "AdvancedModule.cs"
                    break;
                }
#line 606 "AdvancedModule.cs"
            case 18:
#line 607 "AdvancedModule.cs"
#line 607 "AdvancedModule.cs"
                int csharp2cuda_temp_389 = (first)->count;
#line 607 "AdvancedModule.cs"
                int csharp2cuda_temp_390 = (second)->count;
                if (((csharp2cuda_temp_389) != (csharp2cuda_temp_390)))
#line 608 "AdvancedModule.cs"
                {
#line 609 "AdvancedModule.cs"
#line 609 "AdvancedModule.cs"
                    int* csharp2cuda_temp_391 = &((output)->valid);
                    (*(csharp2cuda_temp_391) = 0);
#line 610 "AdvancedModule.cs"
                    break;
                }
#line 612 "AdvancedModule.cs"
                {
#line 612 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 612 "AdvancedModule.cs"
                        bool csharp2cuda_temp_393 = (output)->valid;
#line 612 "AdvancedModule.cs"
                        bool csharp2cuda_temp_394;
#line 612 "AdvancedModule.cs"
                        if (csharp2cuda_temp_393)
                        {
#line 612 "AdvancedModule.cs"
                            int csharp2cuda_temp_395 = (first)->count;
#line 612 "AdvancedModule.cs"
                            csharp2cuda_temp_394 = ((index) < (csharp2cuda_temp_395));
                        }
                        else
                        {
#line 612 "AdvancedModule.cs"
                            csharp2cuda_temp_394 = false;
                        }
                        if (!(csharp2cuda_temp_394))
                            break;
#line 613 "AdvancedModule.cs"
#line 613 "AdvancedModule.cs"
                        float csharp2cuda_temp_396 = (a)[index];
#line 613 "AdvancedModule.cs"
                        bool csharp2cuda_temp_397;
#line 613 "AdvancedModule.cs"
                        if (!(((csharp2cuda_temp_396) < (0.0f))))
                        {
#line 613 "AdvancedModule.cs"
                            float csharp2cuda_temp_398 = (b)[index];
#line 613 "AdvancedModule.cs"
                            csharp2cuda_temp_397 = ((csharp2cuda_temp_398) <= (0.0f));
                        }
                        else
                        {
#line 613 "AdvancedModule.cs"
                            csharp2cuda_temp_397 = true;
                        }
#line 613 "AdvancedModule.cs"
                        bool csharp2cuda_temp_399;
#line 613 "AdvancedModule.cs"
                        if (!(csharp2cuda_temp_397))
                        {
#line 613 "AdvancedModule.cs"
                            float csharp2cuda_temp_400 = (a)[index];
#line 613 "AdvancedModule.cs"
                            float csharp2cuda_temp_401 = (b)[index];
#line 613 "AdvancedModule.cs"
                            csharp2cuda_temp_399 = ((csharp2cuda_temp_400) > (csharp2cuda_temp_401));
                        }
                        else
                        {
#line 613 "AdvancedModule.cs"
                            csharp2cuda_temp_399 = true;
                        }
                        if (csharp2cuda_temp_399)
                        {
#line 613 "AdvancedModule.cs"
#line 613 "AdvancedModule.cs"
                            int* csharp2cuda_temp_402 = &((output)->valid);
                            (*(csharp2cuda_temp_402) = 0);
                        }
#line 612 "AdvancedModule.cs"
                        int* csharp2cuda_temp_392 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_392));
                    }
                }
#line 614 "AdvancedModule.cs"
#line 614 "AdvancedModule.cs"
                bool csharp2cuda_temp_403 = (output)->valid;
                if ((!(csharp2cuda_temp_403)))
                {
#line 615 "AdvancedModule.cs"
                    break;
                }
#line 616 "AdvancedModule.cs"
#line 616 "AdvancedModule.cs"
                int csharp2cuda_temp_404 = (first)->count;
#line 616 "AdvancedModule.cs"
                bool csharp2cuda_temp_405 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_404);
                if ((!(csharp2cuda_temp_405)))
                {
#line 617 "AdvancedModule.cs"
                    break;
                }
#line 618 "AdvancedModule.cs"
                {
#line 619 "AdvancedModule.cs"
                    float survival = 1.0f;
#line 620 "AdvancedModule.cs"
                    {
#line 620 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 620 "AdvancedModule.cs"
                            int csharp2cuda_temp_407 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_407))))
                                break;
#line 621 "AdvancedModule.cs"
                            {
#line 622 "AdvancedModule.cs"
#line 622 "AdvancedModule.cs"
                                float* csharp2cuda_temp_408 = &(survival);
#line 622 "AdvancedModule.cs"
                                float csharp2cuda_temp_409 = *(csharp2cuda_temp_408);
#line 622 "AdvancedModule.cs"
                                float csharp2cuda_temp_410 = (a)[index];
#line 622 "AdvancedModule.cs"
                                float csharp2cuda_temp_411 = (b)[index];
#line 622 "AdvancedModule.cs"
                                float csharp2cuda_temp_412 = __fdiv_rn(csharp2cuda_temp_410, csharp2cuda_temp_411);
                                (*(csharp2cuda_temp_408) = __fmul_rn(csharp2cuda_temp_409, __fsub_rn(1.0f, csharp2cuda_temp_412)));
#line 623 "AdvancedModule.cs"
#line 623 "AdvancedModule.cs"
                                float* csharp2cuda_temp_413 = &((result)[index]);
                                (*(csharp2cuda_temp_413) = survival);
                            }
#line 620 "AdvancedModule.cs"
                            int* csharp2cuda_temp_406 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_406));
                        }
                    }
#line 625 "AdvancedModule.cs"
                    break;
                }
        }
#line 629 "AdvancedModule.cs"
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_414 = (output)->valid;
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_415;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_414)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_415 = ((opcode) != (1));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_415 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_416;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_415)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_416 = ((opcode) != (2));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_416 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_417;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_416)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_417 = ((opcode) != (3));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_417 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_418;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_417)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_418 = ((opcode) != (4));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_418 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_419;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_418)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_419 = ((opcode) != (5));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_419 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_420;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_419)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_420 = ((opcode) != (7));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_420 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_421;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_420)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_421 = ((opcode) != (9));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_421 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_422;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_421)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_422 = ((opcode) != (10));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_422 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_423;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_422)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_423 = ((opcode) != (11));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_423 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_424;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_423)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_424 = ((opcode) != (13));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_424 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_425;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_424)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_425 = ((opcode) != (14));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_425 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_426;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_425)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_426 = ((opcode) != (15));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_426 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_427;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_426)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_427 = ((opcode) != (16));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_427 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_428;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_427)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_428 = ((opcode) != (17));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_428 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_429;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_428)
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_429 = ((opcode) != (18));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_429 = false;
        }
#line 629 "AdvancedModule.cs"
        bool csharp2cuda_temp_430;
#line 629 "AdvancedModule.cs"
        if (csharp2cuda_temp_429)
        {
#line 633 "AdvancedModule.cs"
            float csharp2cuda_temp_431 = (output)->scalar_value;
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_430 = (!(isfinite(csharp2cuda_temp_431)));
        }
        else
        {
#line 629 "AdvancedModule.cs"
            csharp2cuda_temp_430 = false;
        }
        if (csharp2cuda_temp_430)
#line 634 "AdvancedModule.cs"
        {
#line 635 "AdvancedModule.cs"
#line 635 "AdvancedModule.cs"
            int* csharp2cuda_temp_432 = &((output)->valid);
            (*(csharp2cuda_temp_432) = 0);
        }
#line 637 "AdvancedModule.cs"
#line 637 "AdvancedModule.cs"
        bool csharp2cuda_temp_433 = (output)->valid;
#line 637 "AdvancedModule.cs"
        bool csharp2cuda_temp_434;
#line 637 "AdvancedModule.cs"
        if (csharp2cuda_temp_433)
        {
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_435;
#line 638 "AdvancedModule.cs"
            if (!(((opcode) == (2))))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_435 = ((opcode) == (3));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_435 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_436;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_435))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_436 = ((opcode) == (4));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_436 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_437;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_436))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_437 = ((opcode) == (5));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_437 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_438;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_437))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_438 = ((opcode) == (7));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_438 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_439;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_438))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_439 = ((opcode) == (9));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_439 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_440;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_439))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_440 = ((opcode) == (10));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_440 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_441;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_440))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_441 = ((opcode) == (13));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_441 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_442;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_441))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_442 = ((opcode) == (16));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_442 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_443;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_442))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_443 = ((opcode) == (17));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_443 = true;
            }
#line 638 "AdvancedModule.cs"
            bool csharp2cuda_temp_444;
#line 638 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_443))
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_444 = ((opcode) == (18));
            }
            else
            {
#line 638 "AdvancedModule.cs"
                csharp2cuda_temp_444 = true;
            }
#line 637 "AdvancedModule.cs"
            csharp2cuda_temp_434 = csharp2cuda_temp_444;
        }
        else
        {
#line 637 "AdvancedModule.cs"
            csharp2cuda_temp_434 = false;
        }
        if (csharp2cuda_temp_434)
#line 641 "AdvancedModule.cs"
        {
#line 642 "AdvancedModule.cs"
            {
#line 642 "AdvancedModule.cs"
                int index = 0;
                while (true)
                {
#line 642 "AdvancedModule.cs"
                    int csharp2cuda_temp_446 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_446))))
                        break;
#line 643 "AdvancedModule.cs"
#line 643 "AdvancedModule.cs"
                    float csharp2cuda_temp_447 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_447))))
                    {
#line 643 "AdvancedModule.cs"
#line 643 "AdvancedModule.cs"
                        int* csharp2cuda_temp_448 = &((output)->valid);
                        (*(csharp2cuda_temp_448) = 0);
                    }
#line 642 "AdvancedModule.cs"
                    int* csharp2cuda_temp_445 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_445));
                }
            }
        }
    }
}

#line 101 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const float* values, int count)
#line 103 "AdvancedModule.cs"
{
#line 104 "AdvancedModule.cs"
    return mathblocks_probability_distribution(values, count);
}

#line 92 "AdvancedModule.cs"
__device__ float mathblocks_advanced_factorial(int value)
#line 94 "AdvancedModule.cs"
{
#line 95 "AdvancedModule.cs"
    float result = 1.0f;
#line 96 "AdvancedModule.cs"
    {
#line 96 "AdvancedModule.cs"
        int index = 2;
        while (true)
        {
            if (!(((index) <= (value))))
                break;
#line 97 "AdvancedModule.cs"
#line 97 "AdvancedModule.cs"
            float* csharp2cuda_temp_1 = &(result);
#line 97 "AdvancedModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
            (*(csharp2cuda_temp_1) = __fmul_rn(csharp2cuda_temp_2, ((float)(index))));
#line 96 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 98 "AdvancedModule.cs"
    return result;
}

#line 68 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value)
#line 70 "AdvancedModule.cs"
{
#line 71 "AdvancedModule.cs"
    int result = 0;
#line 72 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) > (1))))
            break;
#line 73 "AdvancedModule.cs"
        {
#line 74 "AdvancedModule.cs"
#line 74 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(value);
#line 74 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_shr(csharp2cuda_temp_1, 1));
#line 75 "AdvancedModule.cs"
#line 75 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(result);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 77 "AdvancedModule.cs"
    return result;
}

#line 80 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value)
#line 82 "AdvancedModule.cs"
{
#line 83 "AdvancedModule.cs"
    int result = 0;
#line 84 "AdvancedModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 85 "AdvancedModule.cs"
        {
#line 86 "AdvancedModule.cs"
#line 86 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(result);
#line 86 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 87 "AdvancedModule.cs"
#line 87 "AdvancedModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 87 "AdvancedModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 89 "AdvancedModule.cs"
    return result;
}

#line 62 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value)
#line 64 "AdvancedModule.cs"
{
#line 65 "AdvancedModule.cs"
#line 65 "AdvancedModule.cs"
    bool csharp2cuda_temp_0;
#line 65 "AdvancedModule.cs"
    if (((value) > (0)))
    {
#line 65 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 65 "AdvancedModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 107 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const float* values,
    int rows,
    int columns)
#line 112 "AdvancedModule.cs"
{
#line 113 "AdvancedModule.cs"
    if (((rows) != (columns)))
    {
#line 114 "AdvancedModule.cs"
        return false;
    }
#line 115 "AdvancedModule.cs"
    {
#line 115 "AdvancedModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 116 "AdvancedModule.cs"
            {
#line 117 "AdvancedModule.cs"
                float sum = 0.0f;
#line 118 "AdvancedModule.cs"
                {
#line 118 "AdvancedModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (columns))))
                            break;
#line 119 "AdvancedModule.cs"
                        {
#line 120 "AdvancedModule.cs"
                            float value = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 121 "AdvancedModule.cs"
                            if (((value) < (0.0f)))
                            {
#line 122 "AdvancedModule.cs"
                                return false;
                            }
#line 123 "AdvancedModule.cs"
#line 123 "AdvancedModule.cs"
                            float* csharp2cuda_temp_2 = &(sum);
#line 123 "AdvancedModule.cs"
                            float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                            (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, value));
                        }
#line 118 "AdvancedModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 125 "AdvancedModule.cs"
                if (((fabsf(__fsub_rn(sum, 1.0f))) > (1E-05f)))
                {
#line 126 "AdvancedModule.cs"
                    return false;
                }
            }
#line 115 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 128 "AdvancedModule.cs"
    return true;
}