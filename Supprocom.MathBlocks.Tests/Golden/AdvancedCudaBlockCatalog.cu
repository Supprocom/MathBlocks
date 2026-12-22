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
#line 206 "AdvancedModule.cs"
#line 206 "AdvancedModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
#line 206 "AdvancedModule.cs"
                bool csharp2cuda_temp_52;
#line 206 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_51) <= (0))))
                {
#line 206 "AdvancedModule.cs"
                    int csharp2cuda_temp_53 = (first)->count;
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_52 = ((csharp2cuda_temp_53) > (mathblocks_limit_choquet_player_count()));
                }
                else
                {
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_52 = true;
                }
#line 206 "AdvancedModule.cs"
                bool csharp2cuda_temp_54;
#line 206 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_52))
                {
#line 207 "AdvancedModule.cs"
                    int csharp2cuda_temp_55 = (second)->count;
#line 207 "AdvancedModule.cs"
                    int csharp2cuda_temp_56 = (first)->count;
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_54 = ((csharp2cuda_temp_55) != (csharp2cuda_i32_shl(1, csharp2cuda_temp_56)));
                }
                else
                {
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_54 = true;
                }
#line 206 "AdvancedModule.cs"
                bool csharp2cuda_temp_57;
#line 206 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_54))
                {
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_57 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 206 "AdvancedModule.cs"
                    csharp2cuda_temp_57 = true;
                }
                if (csharp2cuda_temp_57)
#line 208 "AdvancedModule.cs"
                {
#line 209 "AdvancedModule.cs"
#line 209 "AdvancedModule.cs"
                    int* csharp2cuda_temp_58 = &((output)->valid);
                    (*(csharp2cuda_temp_58) = 0);
#line 210 "AdvancedModule.cs"
                    break;
                }
#line 212 "AdvancedModule.cs"
                {
#line 212 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 212 "AdvancedModule.cs"
                        int csharp2cuda_temp_60 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_60))))
                            break;
#line 213 "AdvancedModule.cs"
                        {
#line 214 "AdvancedModule.cs"
#line 214 "AdvancedModule.cs"
                            float csharp2cuda_temp_61 = (a)[index];
                            if (((csharp2cuda_temp_61) < (0.0f)))
#line 215 "AdvancedModule.cs"
                            {
#line 216 "AdvancedModule.cs"
#line 216 "AdvancedModule.cs"
                                int* csharp2cuda_temp_62 = &((output)->valid);
                                (*(csharp2cuda_temp_62) = 0);
#line 217 "AdvancedModule.cs"
                                break;
                            }
#line 219 "AdvancedModule.cs"
                            int position = index;
#line 220 "AdvancedModule.cs"
                            while (true)
                            {
#line 220 "AdvancedModule.cs"
                                bool csharp2cuda_temp_63;
#line 220 "AdvancedModule.cs"
                                if (((position) > (0)))
                                {
#line 220 "AdvancedModule.cs"
                                    float csharp2cuda_temp_64 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 220 "AdvancedModule.cs"
                                    float csharp2cuda_temp_65 = (a)[csharp2cuda_f64_to_i32(csharp2cuda_temp_64)];
#line 220 "AdvancedModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 220 "AdvancedModule.cs"
                                    csharp2cuda_temp_63 = ((csharp2cuda_temp_65) > (csharp2cuda_temp_66));
                                }
                                else
                                {
#line 220 "AdvancedModule.cs"
                                    csharp2cuda_temp_63 = false;
                                }
                                if (!(csharp2cuda_temp_63))
                                    break;
#line 221 "AdvancedModule.cs"
                                {
#line 222 "AdvancedModule.cs"
#line 222 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_67 = &((scratch)[position]);
#line 222 "AdvancedModule.cs"
                                    float csharp2cuda_temp_68 = (scratch)[csharp2cuda_i32_sub(position, 1)];
                                    (*(csharp2cuda_temp_67) = csharp2cuda_temp_68);
#line 223 "AdvancedModule.cs"
#line 223 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_69 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_69));
                                }
                            }
#line 225 "AdvancedModule.cs"
#line 225 "AdvancedModule.cs"
                            float* csharp2cuda_temp_70 = &((scratch)[position]);
                            (*(csharp2cuda_temp_70) = ((float)(index)));
                        }
#line 212 "AdvancedModule.cs"
                        int* csharp2cuda_temp_59 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
#line 227 "AdvancedModule.cs"
                if ((output)->valid)
#line 228 "AdvancedModule.cs"
                {
#line 229 "AdvancedModule.cs"
                    float total = 0.0f;
#line 230 "AdvancedModule.cs"
                    float previous = 0.0f;
#line 231 "AdvancedModule.cs"
                    {
#line 231 "AdvancedModule.cs"
                        int position = 0;
                        while (true)
                        {
#line 231 "AdvancedModule.cs"
                            int csharp2cuda_temp_72 = (first)->count;
                            if (!(((position) < (csharp2cuda_temp_72))))
                                break;
#line 232 "AdvancedModule.cs"
                            {
#line 233 "AdvancedModule.cs"
                                int coalition = 0;
#line 234 "AdvancedModule.cs"
                                {
#line 234 "AdvancedModule.cs"
                                    int index = position;
                                    while (true)
                                    {
#line 234 "AdvancedModule.cs"
                                        int csharp2cuda_temp_74 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_74))))
                                            break;
#line 235 "AdvancedModule.cs"
#line 235 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_75 = &(coalition);
#line 235 "AdvancedModule.cs"
                                        int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
#line 235 "AdvancedModule.cs"
                                        float csharp2cuda_temp_77 = (scratch)[index];
                                        (*(csharp2cuda_temp_75) = csharp2cuda_i32_or(csharp2cuda_temp_76, csharp2cuda_i32_shl(1, csharp2cuda_f64_to_i32(csharp2cuda_temp_77))));
#line 234 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_73 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_73));
                                    }
                                }
#line 236 "AdvancedModule.cs"
                                float csharp2cuda_temp_78 = (scratch)[position];
#line 236 "AdvancedModule.cs"
                                int ordered = csharp2cuda_f64_to_i32(csharp2cuda_temp_78);
#line 237 "AdvancedModule.cs"
#line 237 "AdvancedModule.cs"
                                float* csharp2cuda_temp_79 = &(total);
#line 237 "AdvancedModule.cs"
                                float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 237 "AdvancedModule.cs"
                                float csharp2cuda_temp_81 = (a)[ordered];
#line 237 "AdvancedModule.cs"
                                float csharp2cuda_temp_82 = (b)[coalition];
                                (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, __fmul_rn(__fsub_rn(csharp2cuda_temp_81, previous), csharp2cuda_temp_82)));
#line 238 "AdvancedModule.cs"
#line 238 "AdvancedModule.cs"
                                float* csharp2cuda_temp_83 = &(previous);
#line 238 "AdvancedModule.cs"
                                float csharp2cuda_temp_84 = (a)[ordered];
                                (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
                            }
#line 231 "AdvancedModule.cs"
                            int* csharp2cuda_temp_71 = &(position);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                        }
                    }
#line 240 "AdvancedModule.cs"
#line 240 "AdvancedModule.cs"
                    float* csharp2cuda_temp_85 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_85) = total);
                }
#line 242 "AdvancedModule.cs"
                break;
#line 243 "AdvancedModule.cs"
            case 1:
#line 244 "AdvancedModule.cs"
#line 244 "AdvancedModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 244 "AdvancedModule.cs"
                bool csharp2cuda_temp_87;
#line 244 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_86)))))
                {
#line 244 "AdvancedModule.cs"
                    int csharp2cuda_temp_88 = (first)->count;
#line 244 "AdvancedModule.cs"
                    csharp2cuda_temp_87 = ((csharp2cuda_temp_88) > (mathblocks_limit_submodular_set_function_values()));
                }
                else
                {
#line 244 "AdvancedModule.cs"
                    csharp2cuda_temp_87 = true;
                }
                if (csharp2cuda_temp_87)
#line 245 "AdvancedModule.cs"
                {
#line 246 "AdvancedModule.cs"
#line 246 "AdvancedModule.cs"
                    int* csharp2cuda_temp_89 = &((output)->valid);
                    (*(csharp2cuda_temp_89) = 0);
#line 247 "AdvancedModule.cs"
                    break;
                }
#line 249 "AdvancedModule.cs"
#line 249 "AdvancedModule.cs"
                int* csharp2cuda_temp_90 = &((output)->boolean_value);
                (*(csharp2cuda_temp_90) = 1);
#line 250 "AdvancedModule.cs"
                {
#line 250 "AdvancedModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 250 "AdvancedModule.cs"
                        int csharp2cuda_temp_92 = (first)->count;
#line 250 "AdvancedModule.cs"
                        bool csharp2cuda_temp_93;
#line 250 "AdvancedModule.cs"
                        if (((left) < (csharp2cuda_temp_92)))
                        {
#line 250 "AdvancedModule.cs"
                            csharp2cuda_temp_93 = (output)->boolean_value;
                        }
                        else
                        {
#line 250 "AdvancedModule.cs"
                            csharp2cuda_temp_93 = false;
                        }
                        if (!(csharp2cuda_temp_93))
                            break;
#line 251 "AdvancedModule.cs"
                        {
#line 251 "AdvancedModule.cs"
                            int right = 0;
                            while (true)
                            {
#line 251 "AdvancedModule.cs"
                                int csharp2cuda_temp_95 = (first)->count;
                                if (!(((right) < (csharp2cuda_temp_95))))
                                    break;
#line 252 "AdvancedModule.cs"
#line 252 "AdvancedModule.cs"
                                float csharp2cuda_temp_96 = (a)[left];
#line 252 "AdvancedModule.cs"
                                float csharp2cuda_temp_97 = (a)[right];
#line 252 "AdvancedModule.cs"
                                float csharp2cuda_temp_98 = (a)[csharp2cuda_i32_or(left, right)];
#line 252 "AdvancedModule.cs"
                                float csharp2cuda_temp_99 = (a)[csharp2cuda_i32_and(left, right)];
                                if (((__fadd_rn(csharp2cuda_temp_96, csharp2cuda_temp_97)) < (__fadd_rn(csharp2cuda_temp_98, csharp2cuda_temp_99))))
#line 253 "AdvancedModule.cs"
                                {
#line 254 "AdvancedModule.cs"
#line 254 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_100 = &((output)->boolean_value);
                                    (*(csharp2cuda_temp_100) = 0);
#line 255 "AdvancedModule.cs"
                                    break;
                                }
#line 251 "AdvancedModule.cs"
                                int* csharp2cuda_temp_94 = &(right);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_94));
                            }
                        }
#line 250 "AdvancedModule.cs"
                        int* csharp2cuda_temp_91 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                    }
                }
#line 257 "AdvancedModule.cs"
                break;
#line 258 "AdvancedModule.cs"
            case 2:
#line 259 "AdvancedModule.cs"
#line 259 "AdvancedModule.cs"
                int csharp2cuda_temp_101 = (first)->count;
#line 259 "AdvancedModule.cs"
                bool csharp2cuda_temp_102 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_101);
                if ((!(csharp2cuda_temp_102)))
                {
#line 260 "AdvancedModule.cs"
                    break;
                }
#line 261 "AdvancedModule.cs"
#line 261 "AdvancedModule.cs"
                int csharp2cuda_temp_103 = (first)->count;
                if ((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_103))))
#line 262 "AdvancedModule.cs"
                {
#line 263 "AdvancedModule.cs"
#line 263 "AdvancedModule.cs"
                    int* csharp2cuda_temp_104 = &((output)->valid);
                    (*(csharp2cuda_temp_104) = 0);
#line 264 "AdvancedModule.cs"
                    break;
                }
#line 266 "AdvancedModule.cs"
                {
#line 266 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 266 "AdvancedModule.cs"
                        int csharp2cuda_temp_106 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_106))))
                            break;
#line 267 "AdvancedModule.cs"
#line 267 "AdvancedModule.cs"
                        float* csharp2cuda_temp_107 = &((result)[index]);
#line 267 "AdvancedModule.cs"
                        float csharp2cuda_temp_108 = (a)[index];
                        (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
#line 266 "AdvancedModule.cs"
                        int* csharp2cuda_temp_105 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_105));
                    }
                }
#line 268 "AdvancedModule.cs"
                {
#line 268 "AdvancedModule.cs"
                    int bit = 0;
                    while (true)
                    {
#line 268 "AdvancedModule.cs"
                        int csharp2cuda_temp_110 = (first)->count;
                        if (!(((bit) < (mathblocks_advanced_log_two(csharp2cuda_temp_110)))))
                            break;
#line 269 "AdvancedModule.cs"
                        {
#line 269 "AdvancedModule.cs"
                            int mask = 0;
                            while (true)
                            {
#line 269 "AdvancedModule.cs"
                                int csharp2cuda_temp_112 = (first)->count;
                                if (!(((mask) < (csharp2cuda_temp_112))))
                                    break;
#line 270 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, bit))) != (0)))
                                {
#line 271 "AdvancedModule.cs"
#line 271 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_113 = &((result)[mask]);
#line 271 "AdvancedModule.cs"
                                    float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 271 "AdvancedModule.cs"
                                    float csharp2cuda_temp_115 = (result)[csharp2cuda_i32_xor(mask, csharp2cuda_i32_shl(1, bit))];
                                    (*(csharp2cuda_temp_113) = __fsub_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
                                }
#line 269 "AdvancedModule.cs"
                                int* csharp2cuda_temp_111 = &(mask);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
                            }
                        }
#line 268 "AdvancedModule.cs"
                        int* csharp2cuda_temp_109 = &(bit);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
#line 272 "AdvancedModule.cs"
                break;
#line 273 "AdvancedModule.cs"
            case 3:
#line 274 "AdvancedModule.cs"
#line 274 "AdvancedModule.cs"
                int csharp2cuda_temp_116 = (first)->count;
#line 274 "AdvancedModule.cs"
                bool csharp2cuda_temp_117;
#line 274 "AdvancedModule.cs"
                if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_116)))))
                {
#line 274 "AdvancedModule.cs"
                    int csharp2cuda_temp_118 = (first)->count;
#line 274 "AdvancedModule.cs"
                    csharp2cuda_temp_117 = ((csharp2cuda_temp_118) > (mathblocks_limit_shapley_coalition_values()));
                }
                else
                {
#line 274 "AdvancedModule.cs"
                    csharp2cuda_temp_117 = true;
                }
                if (csharp2cuda_temp_117)
#line 275 "AdvancedModule.cs"
                {
#line 276 "AdvancedModule.cs"
#line 276 "AdvancedModule.cs"
                    int* csharp2cuda_temp_119 = &((output)->valid);
                    (*(csharp2cuda_temp_119) = 0);
#line 277 "AdvancedModule.cs"
                    break;
                }
#line 279 "AdvancedModule.cs"
                {
#line 280 "AdvancedModule.cs"
                    int csharp2cuda_temp_120 = (first)->count;
#line 280 "AdvancedModule.cs"
                    int player_count = mathblocks_advanced_log_two(csharp2cuda_temp_120);
#line 281 "AdvancedModule.cs"
#line 281 "AdvancedModule.cs"
                    bool csharp2cuda_temp_121 = mathblocks_sequence_set_vector_shape(output, player_count);
                    if ((!(csharp2cuda_temp_121)))
                    {
#line 282 "AdvancedModule.cs"
                        break;
                    }
#line 283 "AdvancedModule.cs"
                    float denominator = mathblocks_advanced_factorial(player_count);
#line 284 "AdvancedModule.cs"
                    {
#line 284 "AdvancedModule.cs"
                        int player = 0;
                        while (true)
                        {
                            if (!(((player) < (player_count))))
                                break;
#line 285 "AdvancedModule.cs"
                            {
#line 286 "AdvancedModule.cs"
#line 286 "AdvancedModule.cs"
                                float* csharp2cuda_temp_123 = &((result)[player]);
                                (*(csharp2cuda_temp_123) = 0.0f);
#line 287 "AdvancedModule.cs"
                                {
#line 287 "AdvancedModule.cs"
                                    int coalition = 0;
                                    while (true)
                                    {
#line 287 "AdvancedModule.cs"
                                        int csharp2cuda_temp_125 = (first)->count;
                                        if (!(((coalition) < (csharp2cuda_temp_125))))
                                            break;
#line 288 "AdvancedModule.cs"
                                        {
#line 289 "AdvancedModule.cs"
                                            if (((csharp2cuda_i32_and(coalition, csharp2cuda_i32_shl(1, player))) != (0)))
                                            {
#line 290 "AdvancedModule.cs"
                                                goto csharp2cuda_for_continue_11;
                                            }
#line 291 "AdvancedModule.cs"
                                            int size = mathblocks_advanced_popcount(coalition);
#line 292 "AdvancedModule.cs"
                                            float weight = __fdiv_rn(__fmul_rn(mathblocks_advanced_factorial(size), mathblocks_advanced_factorial(csharp2cuda_i32_sub(csharp2cuda_i32_sub(player_count, size), 1))), denominator);
#line 295 "AdvancedModule.cs"
#line 295 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_126 = &((result)[player]);
#line 295 "AdvancedModule.cs"
                                            float csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 296 "AdvancedModule.cs"
                                            float csharp2cuda_temp_128 = (a)[csharp2cuda_i32_or(coalition, csharp2cuda_i32_shl(1, player))];
#line 296 "AdvancedModule.cs"
                                            float csharp2cuda_temp_129 = (a)[coalition];
                                            (*(csharp2cuda_temp_126) = __fadd_rn(csharp2cuda_temp_127, __fmul_rn(weight, __fsub_rn(csharp2cuda_temp_128, csharp2cuda_temp_129))));
                                        }
                                        csharp2cuda_for_continue_11:
#line 287 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_124 = &(coalition);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                                    }
                                }
                            }
#line 284 "AdvancedModule.cs"
                            int* csharp2cuda_temp_122 = &(player);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_122));
                        }
                    }
#line 299 "AdvancedModule.cs"
                    break;
                }
#line 301 "AdvancedModule.cs"
            case 4:
            case 5:
#line 303 "AdvancedModule.cs"
#line 303 "AdvancedModule.cs"
                int csharp2cuda_temp_130 = (third)->count;
#line 303 "AdvancedModule.cs"
                bool csharp2cuda_temp_131 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_130);
                if ((!(csharp2cuda_temp_131)))
                {
#line 304 "AdvancedModule.cs"
                    break;
                }
#line 305 "AdvancedModule.cs"
#line 305 "AdvancedModule.cs"
                int csharp2cuda_temp_132 = (first)->count;
#line 305 "AdvancedModule.cs"
                bool csharp2cuda_temp_133;
#line 305 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_132) <= (0))))
                {
#line 305 "AdvancedModule.cs"
                    int csharp2cuda_temp_134 = (first)->count;
#line 305 "AdvancedModule.cs"
                    int csharp2cuda_temp_135 = (second)->count;
#line 305 "AdvancedModule.cs"
                    csharp2cuda_temp_133 = ((csharp2cuda_temp_134) != (csharp2cuda_temp_135));
                }
                else
                {
#line 305 "AdvancedModule.cs"
                    csharp2cuda_temp_133 = true;
                }
#line 305 "AdvancedModule.cs"
                bool csharp2cuda_temp_136;
#line 305 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_133))
                {
#line 305 "AdvancedModule.cs"
                    float csharp2cuda_temp_137 = (fourth)->scalar_value;
#line 305 "AdvancedModule.cs"
                    csharp2cuda_temp_136 = ((csharp2cuda_temp_137) < (0.0f));
                }
                else
                {
#line 305 "AdvancedModule.cs"
                    csharp2cuda_temp_136 = true;
                }
                if (csharp2cuda_temp_136)
#line 306 "AdvancedModule.cs"
                {
#line 307 "AdvancedModule.cs"
#line 307 "AdvancedModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
#line 308 "AdvancedModule.cs"
                    break;
                }
#line 310 "AdvancedModule.cs"
                break;
#line 311 "AdvancedModule.cs"
            case 6:
#line 312 "AdvancedModule.cs"
#line 312 "AdvancedModule.cs"
                int csharp2cuda_temp_139 = (first)->count;
                if (((csharp2cuda_temp_139) <= (0)))
#line 313 "AdvancedModule.cs"
                {
#line 314 "AdvancedModule.cs"
#line 314 "AdvancedModule.cs"
                    int* csharp2cuda_temp_140 = &((output)->valid);
                    (*(csharp2cuda_temp_140) = 0);
#line 315 "AdvancedModule.cs"
                    break;
                }
#line 317 "AdvancedModule.cs"
                {
#line 318 "AdvancedModule.cs"
                    float sum = 0.0f;
#line 319 "AdvancedModule.cs"
                    {
#line 319 "AdvancedModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 319 "AdvancedModule.cs"
                            int csharp2cuda_temp_142 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_142))))
                                break;
#line 320 "AdvancedModule.cs"
                            {
#line 320 "AdvancedModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 320 "AdvancedModule.cs"
                                    int csharp2cuda_temp_144 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_144))))
                                        break;
#line 321 "AdvancedModule.cs"
#line 321 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_145 = &(sum);
#line 321 "AdvancedModule.cs"
                                    float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 321 "AdvancedModule.cs"
                                    float csharp2cuda_temp_147 = (a)[left];
#line 321 "AdvancedModule.cs"
                                    float csharp2cuda_temp_148 = (a)[right];
                                    (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, fabsf(__fsub_rn(csharp2cuda_temp_147, csharp2cuda_temp_148))));
#line 320 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_143 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                                }
                            }
#line 319 "AdvancedModule.cs"
                            int* csharp2cuda_temp_141 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_141));
                        }
                    }
#line 322 "AdvancedModule.cs"
#line 322 "AdvancedModule.cs"
                    float* csharp2cuda_temp_149 = &((output)->scalar_value);
#line 323 "AdvancedModule.cs"
                    int csharp2cuda_temp_150 = (first)->count;
#line 323 "AdvancedModule.cs"
                    int csharp2cuda_temp_151 = (first)->count;
#line 322 "AdvancedModule.cs"
                    float csharp2cuda_temp_152 = __fdiv_rn(sum, __fmul_rn(__fmul_rn(2.0f, ((float)(csharp2cuda_temp_150))), mathblocks_compensated_sum(a, csharp2cuda_temp_151)));
                    (*(csharp2cuda_temp_149) = csharp2cuda_temp_152);
#line 324 "AdvancedModule.cs"
                    break;
                }
#line 326 "AdvancedModule.cs"
            case 7:
#line 327 "AdvancedModule.cs"
#line 327 "AdvancedModule.cs"
                int csharp2cuda_temp_153 = (first)->count;
#line 327 "AdvancedModule.cs"
                bool csharp2cuda_temp_154 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_153, 1));
                if ((!(csharp2cuda_temp_154)))
                {
#line 328 "AdvancedModule.cs"
                    break;
                }
#line 329 "AdvancedModule.cs"
#line 329 "AdvancedModule.cs"
                int csharp2cuda_temp_155 = (first)->count;
#line 329 "AdvancedModule.cs"
                bool csharp2cuda_temp_156;
#line 329 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_155) <= (0))))
                {
#line 329 "AdvancedModule.cs"
                    csharp2cuda_temp_156 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 329 "AdvancedModule.cs"
                    csharp2cuda_temp_156 = true;
                }
                if (csharp2cuda_temp_156)
#line 330 "AdvancedModule.cs"
                {
#line 331 "AdvancedModule.cs"
#line 331 "AdvancedModule.cs"
                    int* csharp2cuda_temp_157 = &((output)->valid);
                    (*(csharp2cuda_temp_157) = 0);
#line 332 "AdvancedModule.cs"
                    break;
                }
#line 334 "AdvancedModule.cs"
#line 334 "AdvancedModule.cs"
                float* csharp2cuda_temp_158 = &((result)[0]);
                (*(csharp2cuda_temp_158) = 0.0f);
#line 335 "AdvancedModule.cs"
                {
#line 335 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 335 "AdvancedModule.cs"
                        int csharp2cuda_temp_160 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_160))))
                            break;
#line 336 "AdvancedModule.cs"
#line 336 "AdvancedModule.cs"
                        float* csharp2cuda_temp_161 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 336 "AdvancedModule.cs"
                        float csharp2cuda_temp_162 = (a)[index];
                        (*(csharp2cuda_temp_161) = csharp2cuda_temp_162);
#line 335 "AdvancedModule.cs"
                        int* csharp2cuda_temp_159 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                    }
                }
#line 337 "AdvancedModule.cs"
                {
#line 338 "AdvancedModule.cs"
                    int csharp2cuda_temp_163 = (first)->count;
#line 338 "AdvancedModule.cs"
                    float* sorted = mathblocks_stable_merge_sort(csharp2cuda_pointer_add(result, 1), scratch, csharp2cuda_temp_163, false);
#line 339 "AdvancedModule.cs"
                    if (((((void*)(sorted))) != (((void*)(csharp2cuda_pointer_add(result, 1))))))
                    {
#line 340 "AdvancedModule.cs"
                        {
#line 340 "AdvancedModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 340 "AdvancedModule.cs"
                                int csharp2cuda_temp_165 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_165))))
                                    break;
#line 341 "AdvancedModule.cs"
#line 341 "AdvancedModule.cs"
                                float* csharp2cuda_temp_166 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 341 "AdvancedModule.cs"
                                float csharp2cuda_temp_167 = (sorted)[index];
                                (*(csharp2cuda_temp_166) = csharp2cuda_temp_167);
#line 340 "AdvancedModule.cs"
                                int* csharp2cuda_temp_164 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
                            }
                        }
                    }
                }
#line 343 "AdvancedModule.cs"
                {
#line 344 "AdvancedModule.cs"
                    int csharp2cuda_temp_168 = (first)->count;
#line 344 "AdvancedModule.cs"
                    float total = mathblocks_compensated_sum(csharp2cuda_pointer_add(result, 1), csharp2cuda_temp_168);
#line 345 "AdvancedModule.cs"
                    {
#line 345 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 345 "AdvancedModule.cs"
                            int csharp2cuda_temp_170 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_170))))
                                break;
#line 346 "AdvancedModule.cs"
#line 346 "AdvancedModule.cs"
                            float* csharp2cuda_temp_171 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 346 "AdvancedModule.cs"
                            float csharp2cuda_temp_172 = (result)[index];
#line 346 "AdvancedModule.cs"
                            float csharp2cuda_temp_173 = (result)[csharp2cuda_i32_add(index, 1)];
#line 346 "AdvancedModule.cs"
                            float csharp2cuda_temp_174 = __fdiv_rn(csharp2cuda_temp_173, total);
                            (*(csharp2cuda_temp_171) = __fadd_rn(csharp2cuda_temp_172, csharp2cuda_temp_174));
#line 345 "AdvancedModule.cs"
                            int* csharp2cuda_temp_169 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                        }
                    }
#line 347 "AdvancedModule.cs"
                    break;
                }
#line 349 "AdvancedModule.cs"
            case 8:
#line 350 "AdvancedModule.cs"
#line 350 "AdvancedModule.cs"
                int csharp2cuda_temp_175 = (first)->rows;
#line 350 "AdvancedModule.cs"
                int csharp2cuda_temp_176 = (first)->columns;
#line 350 "AdvancedModule.cs"
                bool csharp2cuda_temp_177;
#line 350 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_175) != (csharp2cuda_temp_176))))
                {
#line 350 "AdvancedModule.cs"
                    int csharp2cuda_temp_178 = (first)->rows;
#line 350 "AdvancedModule.cs"
                    int csharp2cuda_temp_179 = (second)->count;
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_177 = ((csharp2cuda_temp_178) != (csharp2cuda_temp_179));
                }
                else
                {
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_177 = true;
                }
#line 350 "AdvancedModule.cs"
                bool csharp2cuda_temp_180;
#line 350 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_177))
                {
#line 351 "AdvancedModule.cs"
                    int csharp2cuda_temp_181 = (first)->rows;
#line 351 "AdvancedModule.cs"
                    int csharp2cuda_temp_182 = (first)->columns;
#line 351 "AdvancedModule.cs"
                    bool csharp2cuda_temp_183 = mathblocks_advanced_transition(a, csharp2cuda_temp_181, csharp2cuda_temp_182);
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_180 = (!(csharp2cuda_temp_183));
                }
                else
                {
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_180 = true;
                }
#line 350 "AdvancedModule.cs"
                bool csharp2cuda_temp_184;
#line 350 "AdvancedModule.cs"
                if (!(csharp2cuda_temp_180))
                {
#line 352 "AdvancedModule.cs"
                    int csharp2cuda_temp_185 = (second)->count;
#line 352 "AdvancedModule.cs"
                    bool csharp2cuda_temp_186 = mathblocks_advanced_distribution(b, csharp2cuda_temp_185);
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_184 = (!(csharp2cuda_temp_186));
                }
                else
                {
#line 350 "AdvancedModule.cs"
                    csharp2cuda_temp_184 = true;
                }
                if (csharp2cuda_temp_184)
#line 353 "AdvancedModule.cs"
                {
#line 354 "AdvancedModule.cs"
#line 354 "AdvancedModule.cs"
                    int* csharp2cuda_temp_187 = &((output)->valid);
                    (*(csharp2cuda_temp_187) = 0);
#line 355 "AdvancedModule.cs"
                    break;
                }
#line 357 "AdvancedModule.cs"
                {
#line 358 "AdvancedModule.cs"
                    float total = 0.0f;
#line 359 "AdvancedModule.cs"
                    {
#line 359 "AdvancedModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 359 "AdvancedModule.cs"
                            int csharp2cuda_temp_189 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_189))))
                                break;
#line 360 "AdvancedModule.cs"
                            {
#line 360 "AdvancedModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 360 "AdvancedModule.cs"
                                    int csharp2cuda_temp_191 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_191))))
                                        break;
#line 361 "AdvancedModule.cs"
                                    {
#line 362 "AdvancedModule.cs"
                                        float csharp2cuda_temp_192 = (b)[row];
#line 362 "AdvancedModule.cs"
                                        int csharp2cuda_temp_193 = (first)->columns;
#line 362 "AdvancedModule.cs"
                                        float csharp2cuda_temp_194 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_193), column)];
#line 362 "AdvancedModule.cs"
                                        float forward = __fmul_rn(csharp2cuda_temp_192, csharp2cuda_temp_194);
#line 363 "AdvancedModule.cs"
                                        float csharp2cuda_temp_195 = (b)[column];
#line 363 "AdvancedModule.cs"
                                        int csharp2cuda_temp_196 = (first)->columns;
#line 363 "AdvancedModule.cs"
                                        float csharp2cuda_temp_197 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_196), row)];
#line 363 "AdvancedModule.cs"
                                        float reverse = __fmul_rn(csharp2cuda_temp_195, csharp2cuda_temp_197);
#line 364 "AdvancedModule.cs"
#line 364 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_198;
#line 364 "AdvancedModule.cs"
                                        if (((forward) > (0.0f)))
                                        {
#line 364 "AdvancedModule.cs"
                                            csharp2cuda_temp_198 = ((reverse) == (0.0f));
                                        }
                                        else
                                        {
#line 364 "AdvancedModule.cs"
                                            csharp2cuda_temp_198 = false;
                                        }
                                        if (csharp2cuda_temp_198)
#line 365 "AdvancedModule.cs"
                                        {
#line 366 "AdvancedModule.cs"
#line 366 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_199 = &((output)->valid);
                                            (*(csharp2cuda_temp_199) = 0);
#line 367 "AdvancedModule.cs"
                                            break;
                                        }
#line 369 "AdvancedModule.cs"
#line 369 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_200;
#line 369 "AdvancedModule.cs"
                                        if (((forward) > (0.0f)))
                                        {
#line 369 "AdvancedModule.cs"
                                            csharp2cuda_temp_200 = ((reverse) > (0.0f));
                                        }
                                        else
                                        {
#line 369 "AdvancedModule.cs"
                                            csharp2cuda_temp_200 = false;
                                        }
                                        if (csharp2cuda_temp_200)
                                        {
#line 370 "AdvancedModule.cs"
#line 370 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_201 = &(total);
#line 370 "AdvancedModule.cs"
                                            float csharp2cuda_temp_202 = *(csharp2cuda_temp_201);
#line 370 "AdvancedModule.cs"
                                            float csharp2cuda_temp_203 = __fdiv_rn(forward, reverse);
                                            (*(csharp2cuda_temp_201) = __fadd_rn(csharp2cuda_temp_202, __fmul_rn(forward, mathblocks_natural_logarithm(csharp2cuda_temp_203))));
                                        }
                                    }
#line 360 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_190 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
                                }
                            }
#line 359 "AdvancedModule.cs"
                            int* csharp2cuda_temp_188 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
                        }
                    }
#line 372 "AdvancedModule.cs"
#line 372 "AdvancedModule.cs"
                    float* csharp2cuda_temp_204 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_204) = total);
#line 373 "AdvancedModule.cs"
                    break;
                }
#line 375 "AdvancedModule.cs"
            case 9:
#line 376 "AdvancedModule.cs"
#line 376 "AdvancedModule.cs"
                int csharp2cuda_temp_205 = (first)->rows;
#line 376 "AdvancedModule.cs"
                bool csharp2cuda_temp_206 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_205);
                if ((!(csharp2cuda_temp_206)))
                {
#line 377 "AdvancedModule.cs"
                    break;
                }
#line 378 "AdvancedModule.cs"
#line 378 "AdvancedModule.cs"
                int csharp2cuda_temp_207 = (first)->rows;
#line 378 "AdvancedModule.cs"
                int csharp2cuda_temp_208 = (first)->columns;
#line 378 "AdvancedModule.cs"
                bool csharp2cuda_temp_209 = mathblocks_advanced_transition(a, csharp2cuda_temp_207, csharp2cuda_temp_208);
#line 378 "AdvancedModule.cs"
                bool csharp2cuda_temp_210;
#line 378 "AdvancedModule.cs"
                if (!((!(csharp2cuda_temp_209))))
                {
#line 378 "AdvancedModule.cs"
                    csharp2cuda_temp_210 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 378 "AdvancedModule.cs"
                    csharp2cuda_temp_210 = true;
                }
                if (csharp2cuda_temp_210)
#line 379 "AdvancedModule.cs"
                {
#line 380 "AdvancedModule.cs"
#line 380 "AdvancedModule.cs"
                    int* csharp2cuda_temp_211 = &((output)->valid);
                    (*(csharp2cuda_temp_211) = 0);
#line 381 "AdvancedModule.cs"
                    break;
                }
#line 383 "AdvancedModule.cs"
                {
#line 384 "AdvancedModule.cs"
                    int iterations = 0;
#line 385 "AdvancedModule.cs"
#line 385 "AdvancedModule.cs"
                    float csharp2cuda_temp_212 = (second)->scalar_value;
#line 385 "AdvancedModule.cs"
                    int* csharp2cuda_temp_213 = &(iterations);
#line 385 "AdvancedModule.cs"
                    bool csharp2cuda_temp_214 = mathblocks_sequence_positive_integer(csharp2cuda_temp_212, csharp2cuda_temp_213);
#line 385 "AdvancedModule.cs"
                    bool csharp2cuda_temp_215;
#line 385 "AdvancedModule.cs"
                    if (!((!(csharp2cuda_temp_214))))
                    {
#line 385 "AdvancedModule.cs"
                        csharp2cuda_temp_215 = ((iterations) > (mathblocks_limit_iteration_count()));
                    }
                    else
                    {
#line 385 "AdvancedModule.cs"
                        csharp2cuda_temp_215 = true;
                    }
                    if (csharp2cuda_temp_215)
#line 386 "AdvancedModule.cs"
                    {
#line 387 "AdvancedModule.cs"
#line 387 "AdvancedModule.cs"
                        int* csharp2cuda_temp_216 = &((output)->valid);
                        (*(csharp2cuda_temp_216) = 0);
#line 388 "AdvancedModule.cs"
                        break;
                    }
#line 390 "AdvancedModule.cs"
                    {
#line 390 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 390 "AdvancedModule.cs"
                            int csharp2cuda_temp_218 = (first)->rows;
                            if (!(((index) < (csharp2cuda_temp_218))))
                                break;
#line 391 "AdvancedModule.cs"
#line 391 "AdvancedModule.cs"
                            float* csharp2cuda_temp_219 = &((result)[index]);
#line 391 "AdvancedModule.cs"
                            int csharp2cuda_temp_220 = (first)->rows;
#line 391 "AdvancedModule.cs"
                            float csharp2cuda_temp_221 = __fdiv_rn(1.0f, ((float)(csharp2cuda_temp_220)));
                            (*(csharp2cuda_temp_219) = csharp2cuda_temp_221);
#line 390 "AdvancedModule.cs"
                            int* csharp2cuda_temp_217 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                        }
                    }
#line 392 "AdvancedModule.cs"
                    {
#line 392 "AdvancedModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 393 "AdvancedModule.cs"
                            {
#line 394 "AdvancedModule.cs"
                                {
#line 394 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 394 "AdvancedModule.cs"
                                        int csharp2cuda_temp_224 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_224))))
                                            break;
#line 395 "AdvancedModule.cs"
#line 395 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_225 = &((scratch)[index]);
                                        (*(csharp2cuda_temp_225) = 0.0f);
#line 394 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_223 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_223));
                                    }
                                }
#line 396 "AdvancedModule.cs"
                                {
#line 396 "AdvancedModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 396 "AdvancedModule.cs"
                                        int csharp2cuda_temp_227 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_227))))
                                            break;
#line 397 "AdvancedModule.cs"
                                        {
#line 397 "AdvancedModule.cs"
                                            int column = 0;
                                            while (true)
                                            {
#line 397 "AdvancedModule.cs"
                                                int csharp2cuda_temp_229 = (first)->columns;
                                                if (!(((column) < (csharp2cuda_temp_229))))
                                                    break;
#line 398 "AdvancedModule.cs"
#line 398 "AdvancedModule.cs"
                                                float* csharp2cuda_temp_230 = &((scratch)[column]);
#line 398 "AdvancedModule.cs"
                                                float csharp2cuda_temp_231 = *(csharp2cuda_temp_230);
#line 398 "AdvancedModule.cs"
                                                float csharp2cuda_temp_232 = (result)[row];
#line 398 "AdvancedModule.cs"
                                                int csharp2cuda_temp_233 = (first)->columns;
#line 398 "AdvancedModule.cs"
                                                float csharp2cuda_temp_234 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_233), column)];
                                                (*(csharp2cuda_temp_230) = __fadd_rn(csharp2cuda_temp_231, __fmul_rn(csharp2cuda_temp_232, csharp2cuda_temp_234)));
#line 397 "AdvancedModule.cs"
                                                int* csharp2cuda_temp_228 = &(column);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
                                            }
                                        }
#line 396 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_226 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_226));
                                    }
                                }
#line 399 "AdvancedModule.cs"
                                {
#line 399 "AdvancedModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 399 "AdvancedModule.cs"
                                        int csharp2cuda_temp_236 = (first)->rows;
                                        if (!(((index) < (csharp2cuda_temp_236))))
                                            break;
#line 400 "AdvancedModule.cs"
#line 400 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_237 = &((result)[index]);
#line 400 "AdvancedModule.cs"
                                        float csharp2cuda_temp_238 = (scratch)[index];
                                        (*(csharp2cuda_temp_237) = csharp2cuda_temp_238);
#line 399 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_235 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_235));
                                    }
                                }
                            }
#line 392 "AdvancedModule.cs"
                            int* csharp2cuda_temp_222 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_222));
                        }
                    }
#line 402 "AdvancedModule.cs"
                    break;
                }
#line 404 "AdvancedModule.cs"
            case 10:
#line 405 "AdvancedModule.cs"
#line 405 "AdvancedModule.cs"
                int csharp2cuda_temp_239 = (first)->count;
#line 405 "AdvancedModule.cs"
                bool csharp2cuda_temp_240 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_239);
                if ((!(csharp2cuda_temp_240)))
                {
#line 406 "AdvancedModule.cs"
                    break;
                }
#line 407 "AdvancedModule.cs"
#line 407 "AdvancedModule.cs"
                int csharp2cuda_temp_241 = (first)->count;
#line 407 "AdvancedModule.cs"
                bool csharp2cuda_temp_242;
#line 407 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_241) <= (0))))
                {
#line 407 "AdvancedModule.cs"
                    csharp2cuda_temp_242 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 407 "AdvancedModule.cs"
                    csharp2cuda_temp_242 = true;
                }
                if (csharp2cuda_temp_242)
#line 408 "AdvancedModule.cs"
                {
#line 409 "AdvancedModule.cs"
#line 409 "AdvancedModule.cs"
                    int* csharp2cuda_temp_243 = &((output)->valid);
                    (*(csharp2cuda_temp_243) = 0);
#line 410 "AdvancedModule.cs"
                    break;
                }
#line 412 "AdvancedModule.cs"
                {
#line 413 "AdvancedModule.cs"
                    float* means = scratch;
#line 414 "AdvancedModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 414 "AdvancedModule.cs"
                    int* weights = ((int*)(csharp2cuda_pointer_add(means, csharp2cuda_temp_244)));
#line 415 "AdvancedModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
#line 415 "AdvancedModule.cs"
                    int* starts = csharp2cuda_pointer_add(weights, csharp2cuda_temp_245);
#line 416 "AdvancedModule.cs"
                    int block_count = 0;
#line 417 "AdvancedModule.cs"
                    {
#line 417 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 417 "AdvancedModule.cs"
                            int csharp2cuda_temp_247 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_247))))
                                break;
#line 418 "AdvancedModule.cs"
                            {
#line 419 "AdvancedModule.cs"
#line 419 "AdvancedModule.cs"
                                float* csharp2cuda_temp_248 = &((means)[block_count]);
#line 419 "AdvancedModule.cs"
                                float csharp2cuda_temp_249 = (a)[index];
                                (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 420 "AdvancedModule.cs"
#line 420 "AdvancedModule.cs"
                                int* csharp2cuda_temp_250 = &((weights)[block_count]);
                                (*(csharp2cuda_temp_250) = 1);
#line 421 "AdvancedModule.cs"
#line 421 "AdvancedModule.cs"
                                int* csharp2cuda_temp_251 = &((starts)[block_count]);
                                (*(csharp2cuda_temp_251) = index);
#line 422 "AdvancedModule.cs"
#line 422 "AdvancedModule.cs"
                                int* csharp2cuda_temp_252 = &(block_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_252));
#line 423 "AdvancedModule.cs"
                                while (true)
                                {
#line 423 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_253;
#line 423 "AdvancedModule.cs"
                                    if (((block_count) >= (2)))
                                    {
#line 423 "AdvancedModule.cs"
                                        float csharp2cuda_temp_254 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 423 "AdvancedModule.cs"
                                        float csharp2cuda_temp_255 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 423 "AdvancedModule.cs"
                                        csharp2cuda_temp_253 = ((csharp2cuda_temp_254) > (csharp2cuda_temp_255));
                                    }
                                    else
                                    {
#line 423 "AdvancedModule.cs"
                                        csharp2cuda_temp_253 = false;
                                    }
                                    if (!(csharp2cuda_temp_253))
                                        break;
#line 424 "AdvancedModule.cs"
                                    {
#line 425 "AdvancedModule.cs"
                                        int csharp2cuda_temp_256 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 425 "AdvancedModule.cs"
                                        int csharp2cuda_temp_257 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 425 "AdvancedModule.cs"
                                        int combined_weight = csharp2cuda_i32_add(csharp2cuda_temp_256, csharp2cuda_temp_257);
#line 426 "AdvancedModule.cs"
#line 426 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_258 = &((means)[csharp2cuda_i32_sub(block_count, 2)]);
#line 427 "AdvancedModule.cs"
                                        float csharp2cuda_temp_259 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 427 "AdvancedModule.cs"
                                        int csharp2cuda_temp_260 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 428 "AdvancedModule.cs"
                                        float csharp2cuda_temp_261 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 428 "AdvancedModule.cs"
                                        int csharp2cuda_temp_262 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 427 "AdvancedModule.cs"
                                        float csharp2cuda_temp_263 = __fdiv_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_259, ((float)(csharp2cuda_temp_260))), __fmul_rn(csharp2cuda_temp_261, ((float)(csharp2cuda_temp_262)))), ((float)(combined_weight)));
                                        (*(csharp2cuda_temp_258) = csharp2cuda_temp_263);
#line 430 "AdvancedModule.cs"
#line 430 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_264 = &((weights)[csharp2cuda_i32_sub(block_count, 2)]);
                                        (*(csharp2cuda_temp_264) = combined_weight);
#line 431 "AdvancedModule.cs"
#line 431 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_265 = &(block_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_265));
                                    }
                                }
                            }
#line 417 "AdvancedModule.cs"
                            int* csharp2cuda_temp_246 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_246));
                        }
                    }
#line 434 "AdvancedModule.cs"
                    {
#line 434 "AdvancedModule.cs"
                        int block = 0;
                        while (true)
                        {
                            if (!(((block) < (block_count))))
                                break;
#line 435 "AdvancedModule.cs"
                            {
#line 436 "AdvancedModule.cs"
                                int csharp2cuda_temp_267;
#line 436 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_add(block, 1)) < (block_count)))
                                {
#line 436 "AdvancedModule.cs"
                                    csharp2cuda_temp_267 = (starts)[csharp2cuda_i32_add(block, 1)];
                                }
                                else
                                {
#line 436 "AdvancedModule.cs"
                                    csharp2cuda_temp_267 = (first)->count;
                                }
#line 436 "AdvancedModule.cs"
                                int end = csharp2cuda_temp_267;
#line 437 "AdvancedModule.cs"
                                {
#line 437 "AdvancedModule.cs"
                                    int index = (starts)[block];
                                    while (true)
                                    {
                                        if (!(((index) < (end))))
                                            break;
#line 438 "AdvancedModule.cs"
#line 438 "AdvancedModule.cs"
                                        float* csharp2cuda_temp_269 = &((result)[index]);
#line 438 "AdvancedModule.cs"
                                        float csharp2cuda_temp_270 = (means)[block];
                                        (*(csharp2cuda_temp_269) = csharp2cuda_temp_270);
#line 437 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_268 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
                                    }
                                }
                            }
#line 434 "AdvancedModule.cs"
                            int* csharp2cuda_temp_266 = &(block);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_266));
                        }
                    }
#line 440 "AdvancedModule.cs"
                    break;
                }
#line 442 "AdvancedModule.cs"
            case 11:
#line 443 "AdvancedModule.cs"
#line 443 "AdvancedModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
#line 443 "AdvancedModule.cs"
                int csharp2cuda_temp_272 = (second)->count;
#line 443 "AdvancedModule.cs"
                bool csharp2cuda_temp_273;
#line 443 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_271) != (csharp2cuda_temp_272))))
                {
#line 443 "AdvancedModule.cs"
                    csharp2cuda_temp_273 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 443 "AdvancedModule.cs"
                    csharp2cuda_temp_273 = true;
                }
                if (csharp2cuda_temp_273)
#line 444 "AdvancedModule.cs"
                {
#line 445 "AdvancedModule.cs"
#line 445 "AdvancedModule.cs"
                    int* csharp2cuda_temp_274 = &((output)->valid);
                    (*(csharp2cuda_temp_274) = 0);
#line 446 "AdvancedModule.cs"
                    break;
                }
#line 448 "AdvancedModule.cs"
                {
#line 449 "AdvancedModule.cs"
                    float* left_sorted = scratch;
#line 450 "AdvancedModule.cs"
                    int csharp2cuda_temp_275 = (first)->count;
#line 450 "AdvancedModule.cs"
                    float* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_275);
#line 451 "AdvancedModule.cs"
#line 451 "AdvancedModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_276, left_sorted, true);
#line 452 "AdvancedModule.cs"
#line 452 "AdvancedModule.cs"
                    int csharp2cuda_temp_277 = (first)->count;
                    mathblocks_statistics_sort_copy(b, csharp2cuda_temp_277, right_sorted, true);
#line 453 "AdvancedModule.cs"
                    float left_sum = 0.0f;
#line 454 "AdvancedModule.cs"
                    float right_sum = 0.0f;
#line 455 "AdvancedModule.cs"
                    bool majorizes = true;
#line 456 "AdvancedModule.cs"
                    {
#line 456 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 456 "AdvancedModule.cs"
                            int csharp2cuda_temp_279 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_279))))
                                break;
#line 457 "AdvancedModule.cs"
                            {
#line 458 "AdvancedModule.cs"
#line 458 "AdvancedModule.cs"
                                float* csharp2cuda_temp_280 = &(left_sum);
#line 458 "AdvancedModule.cs"
                                float csharp2cuda_temp_281 = *(csharp2cuda_temp_280);
#line 458 "AdvancedModule.cs"
                                float csharp2cuda_temp_282 = (left_sorted)[index];
                                (*(csharp2cuda_temp_280) = __fadd_rn(csharp2cuda_temp_281, csharp2cuda_temp_282));
#line 459 "AdvancedModule.cs"
#line 459 "AdvancedModule.cs"
                                float* csharp2cuda_temp_283 = &(right_sum);
#line 459 "AdvancedModule.cs"
                                float csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
#line 459 "AdvancedModule.cs"
                                float csharp2cuda_temp_285 = (right_sorted)[index];
                                (*(csharp2cuda_temp_283) = __fadd_rn(csharp2cuda_temp_284, csharp2cuda_temp_285));
#line 460 "AdvancedModule.cs"
#line 460 "AdvancedModule.cs"
                                int csharp2cuda_temp_286 = (first)->count;
#line 460 "AdvancedModule.cs"
                                bool csharp2cuda_temp_287;
#line 460 "AdvancedModule.cs"
                                if (((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_286, 1))))
                                {
#line 460 "AdvancedModule.cs"
                                    csharp2cuda_temp_287 = ((left_sum) < (right_sum));
                                }
                                else
                                {
#line 460 "AdvancedModule.cs"
                                    csharp2cuda_temp_287 = false;
                                }
                                if (csharp2cuda_temp_287)
                                {
#line 461 "AdvancedModule.cs"
#line 461 "AdvancedModule.cs"
                                    bool* csharp2cuda_temp_288 = &(majorizes);
                                    (*(csharp2cuda_temp_288) = false);
                                }
                            }
#line 456 "AdvancedModule.cs"
                            int* csharp2cuda_temp_278 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_278));
                        }
                    }
#line 463 "AdvancedModule.cs"
#line 463 "AdvancedModule.cs"
                    int* csharp2cuda_temp_289 = &((output)->boolean_value);
#line 463 "AdvancedModule.cs"
                    bool csharp2cuda_temp_290;
#line 463 "AdvancedModule.cs"
                    if (majorizes)
                    {
#line 463 "AdvancedModule.cs"
                        csharp2cuda_temp_290 = ((left_sum) == (right_sum));
                    }
                    else
                    {
#line 463 "AdvancedModule.cs"
                        csharp2cuda_temp_290 = false;
                    }
#line 463 "AdvancedModule.cs"
                    int csharp2cuda_temp_291;
#line 463 "AdvancedModule.cs"
                    if (csharp2cuda_temp_290)
                    {
#line 463 "AdvancedModule.cs"
                        csharp2cuda_temp_291 = 1;
                    }
                    else
                    {
#line 463 "AdvancedModule.cs"
                        csharp2cuda_temp_291 = 0;
                    }
                    (*(csharp2cuda_temp_289) = csharp2cuda_temp_291);
#line 464 "AdvancedModule.cs"
                    break;
                }
#line 466 "AdvancedModule.cs"
            case 12:
#line 467 "AdvancedModule.cs"
#line 467 "AdvancedModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
#line 467 "AdvancedModule.cs"
                bool csharp2cuda_temp_293;
#line 467 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_292) <= (0))))
                {
#line 467 "AdvancedModule.cs"
                    int csharp2cuda_temp_294 = (first)->count;
#line 467 "AdvancedModule.cs"
                    int csharp2cuda_temp_295 = (second)->count;
#line 467 "AdvancedModule.cs"
                    csharp2cuda_temp_293 = ((csharp2cuda_temp_294) != (csharp2cuda_temp_295));
                }
                else
                {
#line 467 "AdvancedModule.cs"
                    csharp2cuda_temp_293 = true;
                }
                if (csharp2cuda_temp_293)
#line 468 "AdvancedModule.cs"
                {
#line 469 "AdvancedModule.cs"
#line 469 "AdvancedModule.cs"
                    int* csharp2cuda_temp_296 = &((output)->valid);
                    (*(csharp2cuda_temp_296) = 0);
#line 470 "AdvancedModule.cs"
                    break;
                }
#line 472 "AdvancedModule.cs"
                {
#line 473 "AdvancedModule.cs"
                    float minimum = mathblocks_positive_infinity();
#line 474 "AdvancedModule.cs"
                    float maximum = (-(mathblocks_positive_infinity()));
#line 475 "AdvancedModule.cs"
                    {
#line 475 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 475 "AdvancedModule.cs"
                            int csharp2cuda_temp_298 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_298))))
                                break;
#line 476 "AdvancedModule.cs"
                            {
#line 477 "AdvancedModule.cs"
#line 477 "AdvancedModule.cs"
                                float csharp2cuda_temp_299 = (a)[index];
#line 477 "AdvancedModule.cs"
                                bool csharp2cuda_temp_300;
#line 477 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_299) <= (0.0f))))
                                {
#line 477 "AdvancedModule.cs"
                                    float csharp2cuda_temp_301 = (b)[index];
#line 477 "AdvancedModule.cs"
                                    csharp2cuda_temp_300 = ((csharp2cuda_temp_301) <= (0.0f));
                                }
                                else
                                {
#line 477 "AdvancedModule.cs"
                                    csharp2cuda_temp_300 = true;
                                }
                                if (csharp2cuda_temp_300)
#line 478 "AdvancedModule.cs"
                                {
#line 479 "AdvancedModule.cs"
#line 479 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_302 = &((output)->valid);
                                    (*(csharp2cuda_temp_302) = 0);
#line 480 "AdvancedModule.cs"
                                    break;
                                }
#line 482 "AdvancedModule.cs"
                                float csharp2cuda_temp_303 = (a)[index];
#line 482 "AdvancedModule.cs"
                                float csharp2cuda_temp_304 = (b)[index];
#line 482 "AdvancedModule.cs"
                                float ratio = __fdiv_rn(csharp2cuda_temp_303, csharp2cuda_temp_304);
#line 483 "AdvancedModule.cs"
#line 483 "AdvancedModule.cs"
                                float* csharp2cuda_temp_305 = &(minimum);
#line 483 "AdvancedModule.cs"
                                float csharp2cuda_temp_306;
#line 483 "AdvancedModule.cs"
                                if (((minimum) < (ratio)))
                                {
#line 483 "AdvancedModule.cs"
                                    csharp2cuda_temp_306 = minimum;
                                }
                                else
                                {
#line 483 "AdvancedModule.cs"
                                    csharp2cuda_temp_306 = ratio;
                                }
                                (*(csharp2cuda_temp_305) = csharp2cuda_temp_306);
#line 484 "AdvancedModule.cs"
#line 484 "AdvancedModule.cs"
                                float* csharp2cuda_temp_307 = &(maximum);
#line 484 "AdvancedModule.cs"
                                float csharp2cuda_temp_308;
#line 484 "AdvancedModule.cs"
                                if (((maximum) > (ratio)))
                                {
#line 484 "AdvancedModule.cs"
                                    csharp2cuda_temp_308 = maximum;
                                }
                                else
                                {
#line 484 "AdvancedModule.cs"
                                    csharp2cuda_temp_308 = ratio;
                                }
                                (*(csharp2cuda_temp_307) = csharp2cuda_temp_308);
                            }
#line 475 "AdvancedModule.cs"
                            int* csharp2cuda_temp_297 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_297));
                        }
                    }
#line 486 "AdvancedModule.cs"
#line 486 "AdvancedModule.cs"
                    float* csharp2cuda_temp_309 = &((output)->scalar_value);
#line 486 "AdvancedModule.cs"
                    float csharp2cuda_temp_310 = __fdiv_rn(maximum, minimum);
                    (*(csharp2cuda_temp_309) = mathblocks_natural_logarithm(csharp2cuda_temp_310));
#line 487 "AdvancedModule.cs"
                    break;
                }
#line 489 "AdvancedModule.cs"
            case 13:
            case 16:
#line 491 "AdvancedModule.cs"
#line 491 "AdvancedModule.cs"
                int csharp2cuda_temp_311 = (first)->count;
#line 491 "AdvancedModule.cs"
                bool csharp2cuda_temp_312 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_311);
                if ((!(csharp2cuda_temp_312)))
                {
#line 492 "AdvancedModule.cs"
                    break;
                }
#line 493 "AdvancedModule.cs"
#line 493 "AdvancedModule.cs"
                int csharp2cuda_temp_313 = (first)->count;
#line 493 "AdvancedModule.cs"
                bool csharp2cuda_temp_314;
#line 493 "AdvancedModule.cs"
                if (!(((csharp2cuda_temp_313) <= (0))))
                {
#line 493 "AdvancedModule.cs"
                    csharp2cuda_temp_314 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 493 "AdvancedModule.cs"
                    csharp2cuda_temp_314 = true;
                }
                if (csharp2cuda_temp_314)
#line 494 "AdvancedModule.cs"
                {
#line 495 "AdvancedModule.cs"
#line 495 "AdvancedModule.cs"
                    int* csharp2cuda_temp_315 = &((output)->valid);
                    (*(csharp2cuda_temp_315) = 0);
#line 496 "AdvancedModule.cs"
                    break;
                }
#line 498 "AdvancedModule.cs"
                {
#line 499 "AdvancedModule.cs"
                    int* hull = ((int*)(scratch));
#line 500 "AdvancedModule.cs"
                    int hull_count = 0;
#line 501 "AdvancedModule.cs"
                    bool concave = ((opcode) == (16));
#line 502 "AdvancedModule.cs"
                    {
#line 502 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 502 "AdvancedModule.cs"
                            int csharp2cuda_temp_317 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_317))))
                                break;
#line 503 "AdvancedModule.cs"
                            {
#line 504 "AdvancedModule.cs"
#line 504 "AdvancedModule.cs"
                                int* csharp2cuda_temp_318 = &(hull_count);
#line 504 "AdvancedModule.cs"
                                int csharp2cuda_temp_319 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_318));
#line 504 "AdvancedModule.cs"
                                int* csharp2cuda_temp_320 = &((hull)[csharp2cuda_temp_319]);
                                (*(csharp2cuda_temp_320) = index);
#line 505 "AdvancedModule.cs"
                                while (true)
                                {
                                    if (!(((hull_count) >= (3))))
                                        break;
#line 506 "AdvancedModule.cs"
                                    {
#line 507 "AdvancedModule.cs"
                                        int one = (hull)[csharp2cuda_i32_sub(hull_count, 3)];
#line 508 "AdvancedModule.cs"
                                        int middle = (hull)[csharp2cuda_i32_sub(hull_count, 2)];
#line 509 "AdvancedModule.cs"
                                        int last = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
#line 510 "AdvancedModule.cs"
                                        float csharp2cuda_temp_321 = (a)[middle];
#line 510 "AdvancedModule.cs"
                                        float csharp2cuda_temp_322 = (a)[one];
#line 510 "AdvancedModule.cs"
                                        float first_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_321, csharp2cuda_temp_322), ((float)(csharp2cuda_i32_sub(middle, one))));
#line 511 "AdvancedModule.cs"
                                        float csharp2cuda_temp_323 = (a)[last];
#line 511 "AdvancedModule.cs"
                                        float csharp2cuda_temp_324 = (a)[middle];
#line 511 "AdvancedModule.cs"
                                        float second_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_323, csharp2cuda_temp_324), ((float)(csharp2cuda_i32_sub(last, middle))));
#line 512 "AdvancedModule.cs"
#line 512 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_325;
#line 512 "AdvancedModule.cs"
                                        if (concave)
                                        {
#line 512 "AdvancedModule.cs"
                                            csharp2cuda_temp_325 = ((first_slope) >= (second_slope));
                                        }
                                        else
                                        {
#line 512 "AdvancedModule.cs"
                                            csharp2cuda_temp_325 = ((first_slope) <= (second_slope));
                                        }
                                        if (csharp2cuda_temp_325)
                                        {
#line 513 "AdvancedModule.cs"
                                            break;
                                        }
#line 514 "AdvancedModule.cs"
#line 514 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_326 = &((hull)[csharp2cuda_i32_sub(hull_count, 2)]);
#line 514 "AdvancedModule.cs"
                                        int csharp2cuda_temp_327 = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
                                        (*(csharp2cuda_temp_326) = csharp2cuda_temp_327);
#line 515 "AdvancedModule.cs"
#line 515 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_328 = &(hull_count);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_328));
                                    }
                                }
                            }
#line 502 "AdvancedModule.cs"
                            int* csharp2cuda_temp_316 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_316));
                        }
                    }
#line 518 "AdvancedModule.cs"
                    {
#line 518 "AdvancedModule.cs"
                        int segment = 1;
                        while (true)
                        {
                            if (!(((segment) < (hull_count))))
                                break;
#line 519 "AdvancedModule.cs"
                            {
#line 520 "AdvancedModule.cs"
                                int start = (hull)[csharp2cuda_i32_sub(segment, 1)];
#line 521 "AdvancedModule.cs"
                                int end = (hull)[segment];
#line 522 "AdvancedModule.cs"
                                {
#line 522 "AdvancedModule.cs"
                                    int index = start;
                                    while (true)
                                    {
                                        if (!(((index) <= (end))))
                                            break;
#line 523 "AdvancedModule.cs"
                                        {
#line 524 "AdvancedModule.cs"
                                            float weight = __fdiv_rn(((float)(csharp2cuda_i32_sub(index, start))), ((float)(csharp2cuda_i32_sub(end, start))));
#line 525 "AdvancedModule.cs"
#line 525 "AdvancedModule.cs"
                                            float* csharp2cuda_temp_331 = &((result)[index]);
#line 525 "AdvancedModule.cs"
                                            float csharp2cuda_temp_332 = (a)[start];
#line 525 "AdvancedModule.cs"
                                            float csharp2cuda_temp_333 = (a)[end];
                                            (*(csharp2cuda_temp_331) = __fadd_rn(__fmul_rn(csharp2cuda_temp_332, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_333, weight)));
                                        }
#line 522 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_330 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                                    }
                                }
                            }
#line 518 "AdvancedModule.cs"
                            int* csharp2cuda_temp_329 = &(segment);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_329));
                        }
                    }
#line 528 "AdvancedModule.cs"
                    break;
                }
#line 530 "AdvancedModule.cs"
            case 14:
#line 531 "AdvancedModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 532 "AdvancedModule.cs"
                {
#line 533 "AdvancedModule.cs"
#line 533 "AdvancedModule.cs"
                    int* csharp2cuda_temp_334 = &((output)->valid);
                    (*(csharp2cuda_temp_334) = 0);
#line 534 "AdvancedModule.cs"
                    break;
                }
#line 536 "AdvancedModule.cs"
                {
#line 536 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 536 "AdvancedModule.cs"
                        int csharp2cuda_temp_336 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_336))))
                            break;
#line 537 "AdvancedModule.cs"
#line 537 "AdvancedModule.cs"
                        float* csharp2cuda_temp_337 = &((scratch)[index]);
#line 537 "AdvancedModule.cs"
                        float csharp2cuda_temp_338 = (a)[index];
                        (*(csharp2cuda_temp_337) = csharp2cuda_temp_338);
#line 536 "AdvancedModule.cs"
                        int* csharp2cuda_temp_335 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                    }
                }
#line 538 "AdvancedModule.cs"
#line 538 "AdvancedModule.cs"
                int* csharp2cuda_temp_339 = &((output)->boolean_value);
                (*(csharp2cuda_temp_339) = 1);
#line 539 "AdvancedModule.cs"
                {
#line 539 "AdvancedModule.cs"
                    int order = 0;
#line 539 "AdvancedModule.cs"
                    int length = (first)->count;
                    while (true)
                    {
#line 540 "AdvancedModule.cs"
                        int csharp2cuda_temp_342 = (first)->count;
#line 540 "AdvancedModule.cs"
                        bool csharp2cuda_temp_343;
#line 540 "AdvancedModule.cs"
                        if (((order) < (csharp2cuda_temp_342)))
                        {
#line 540 "AdvancedModule.cs"
                            csharp2cuda_temp_343 = (output)->boolean_value;
                        }
                        else
                        {
#line 540 "AdvancedModule.cs"
                            csharp2cuda_temp_343 = false;
                        }
                        if (!(csharp2cuda_temp_343))
                            break;
#line 542 "AdvancedModule.cs"
                        {
#line 543 "AdvancedModule.cs"
                            float csharp2cuda_temp_344;
#line 543 "AdvancedModule.cs"
                            if (((csharp2cuda_i32_and(order, 1)) == (0)))
                            {
#line 543 "AdvancedModule.cs"
                                csharp2cuda_temp_344 = 1.0f;
                            }
                            else
                            {
#line 543 "AdvancedModule.cs"
                                csharp2cuda_temp_344 = (-(1.0f));
                            }
#line 543 "AdvancedModule.cs"
                            float sign = csharp2cuda_temp_344;
#line 544 "AdvancedModule.cs"
                            {
#line 544 "AdvancedModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 545 "AdvancedModule.cs"
#line 545 "AdvancedModule.cs"
                                    float csharp2cuda_temp_346 = (scratch)[index];
                                    if (((__fmul_rn(sign, csharp2cuda_temp_346)) < (0.0f)))
#line 546 "AdvancedModule.cs"
                                    {
#line 547 "AdvancedModule.cs"
#line 547 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_347 = &((output)->boolean_value);
                                        (*(csharp2cuda_temp_347) = 0);
#line 548 "AdvancedModule.cs"
                                        break;
                                    }
#line 544 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_345 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_345));
                                }
                            }
#line 550 "AdvancedModule.cs"
                            {
#line 550 "AdvancedModule.cs"
                                int index = 1;
                                while (true)
                                {
#line 550 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_349 = (output)->boolean_value;
#line 550 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_350;
#line 550 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_349)
                                    {
#line 550 "AdvancedModule.cs"
                                        csharp2cuda_temp_350 = ((index) < (length));
                                    }
                                    else
                                    {
#line 550 "AdvancedModule.cs"
                                        csharp2cuda_temp_350 = false;
                                    }
                                    if (!(csharp2cuda_temp_350))
                                        break;
#line 551 "AdvancedModule.cs"
#line 551 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_351 = &((scratch)[csharp2cuda_i32_sub(index, 1)]);
#line 551 "AdvancedModule.cs"
                                    float csharp2cuda_temp_352 = (scratch)[index];
#line 551 "AdvancedModule.cs"
                                    float csharp2cuda_temp_353 = (scratch)[csharp2cuda_i32_sub(index, 1)];
                                    (*(csharp2cuda_temp_351) = __fsub_rn(csharp2cuda_temp_352, csharp2cuda_temp_353));
#line 550 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_348 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_348));
                                }
                            }
                        }
#line 541 "AdvancedModule.cs"
                        int* csharp2cuda_temp_340 = &(order);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_340));
#line 541 "AdvancedModule.cs"
                        int* csharp2cuda_temp_341 = &(length);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_341));
                    }
                }
#line 553 "AdvancedModule.cs"
                break;
#line 554 "AdvancedModule.cs"
            case 15:
#line 555 "AdvancedModule.cs"
#line 555 "AdvancedModule.cs"
                int* csharp2cuda_temp_354 = &((output)->boolean_value);
                (*(csharp2cuda_temp_354) = 1);
#line 556 "AdvancedModule.cs"
                {
#line 556 "AdvancedModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 556 "AdvancedModule.cs"
                        int csharp2cuda_temp_356 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_356))))
                            break;
#line 557 "AdvancedModule.cs"
#line 557 "AdvancedModule.cs"
                        float csharp2cuda_temp_357 = (a)[index];
                        if (((csharp2cuda_temp_357) < (0.0f)))
                        {
#line 557 "AdvancedModule.cs"
#line 557 "AdvancedModule.cs"
                            int* csharp2cuda_temp_358 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_358) = 0);
                        }
#line 556 "AdvancedModule.cs"
                        int* csharp2cuda_temp_355 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_355));
                    }
                }
#line 558 "AdvancedModule.cs"
                {
#line 558 "AdvancedModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 558 "AdvancedModule.cs"
                        bool csharp2cuda_temp_360 = (output)->boolean_value;
#line 558 "AdvancedModule.cs"
                        bool csharp2cuda_temp_361;
#line 558 "AdvancedModule.cs"
                        if (csharp2cuda_temp_360)
                        {
#line 558 "AdvancedModule.cs"
                            int csharp2cuda_temp_362 = (first)->count;
#line 558 "AdvancedModule.cs"
                            csharp2cuda_temp_361 = ((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_362, 1)));
                        }
                        else
                        {
#line 558 "AdvancedModule.cs"
                            csharp2cuda_temp_361 = false;
                        }
                        if (!(csharp2cuda_temp_361))
                            break;
#line 559 "AdvancedModule.cs"
#line 559 "AdvancedModule.cs"
                        float csharp2cuda_temp_363 = (a)[index];
#line 559 "AdvancedModule.cs"
                        float csharp2cuda_temp_364 = (a)[index];
#line 559 "AdvancedModule.cs"
                        float csharp2cuda_temp_365 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 559 "AdvancedModule.cs"
                        float csharp2cuda_temp_366 = (a)[csharp2cuda_i32_add(index, 1)];
                        if (((__fmul_rn(csharp2cuda_temp_363, csharp2cuda_temp_364)) < (__fmul_rn(csharp2cuda_temp_365, csharp2cuda_temp_366))))
                        {
#line 560 "AdvancedModule.cs"
#line 560 "AdvancedModule.cs"
                            int* csharp2cuda_temp_367 = &((output)->boolean_value);
                            (*(csharp2cuda_temp_367) = 0);
                        }
#line 558 "AdvancedModule.cs"
                        int* csharp2cuda_temp_359 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_359));
                    }
                }
#line 561 "AdvancedModule.cs"
                break;
#line 562 "AdvancedModule.cs"
            case 17:
#line 563 "AdvancedModule.cs"
#line 563 "AdvancedModule.cs"
                int csharp2cuda_temp_368 = (first)->count;
#line 563 "AdvancedModule.cs"
                bool csharp2cuda_temp_369 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_368);
                if ((!(csharp2cuda_temp_369)))
                {
#line 564 "AdvancedModule.cs"
                    break;
                }
#line 565 "AdvancedModule.cs"
#line 565 "AdvancedModule.cs"
                int csharp2cuda_temp_370 = (first)->count;
#line 565 "AdvancedModule.cs"
                bool csharp2cuda_temp_371 = mathblocks_advanced_distribution(a, csharp2cuda_temp_370);
                if ((!(csharp2cuda_temp_371)))
#line 566 "AdvancedModule.cs"
                {
#line 567 "AdvancedModule.cs"
#line 567 "AdvancedModule.cs"
                    int* csharp2cuda_temp_372 = &((output)->valid);
                    (*(csharp2cuda_temp_372) = 0);
#line 568 "AdvancedModule.cs"
                    break;
                }
#line 570 "AdvancedModule.cs"
                {
#line 571 "AdvancedModule.cs"
                    float survival = 1.0f;
#line 572 "AdvancedModule.cs"
                    {
#line 572 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 572 "AdvancedModule.cs"
                            int csharp2cuda_temp_374 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_374))))
                                break;
#line 573 "AdvancedModule.cs"
                            {
#line 574 "AdvancedModule.cs"
#line 574 "AdvancedModule.cs"
                                float* csharp2cuda_temp_375 = &((result)[index]);
#line 574 "AdvancedModule.cs"
                                float csharp2cuda_temp_376 = (a)[index];
#line 574 "AdvancedModule.cs"
                                float csharp2cuda_temp_377 = __fdiv_rn(csharp2cuda_temp_376, survival);
                                (*(csharp2cuda_temp_375) = csharp2cuda_temp_377);
#line 575 "AdvancedModule.cs"
#line 575 "AdvancedModule.cs"
                                float* csharp2cuda_temp_378 = &(survival);
#line 575 "AdvancedModule.cs"
                                float csharp2cuda_temp_379 = *(csharp2cuda_temp_378);
#line 575 "AdvancedModule.cs"
                                float csharp2cuda_temp_380 = (a)[index];
                                (*(csharp2cuda_temp_378) = __fsub_rn(csharp2cuda_temp_379, csharp2cuda_temp_380));
                            }
#line 572 "AdvancedModule.cs"
                            int* csharp2cuda_temp_373 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_373));
                        }
                    }
#line 577 "AdvancedModule.cs"
                    break;
                }
#line 579 "AdvancedModule.cs"
            case 18:
#line 580 "AdvancedModule.cs"
#line 580 "AdvancedModule.cs"
                int csharp2cuda_temp_381 = (first)->count;
#line 580 "AdvancedModule.cs"
                bool csharp2cuda_temp_382 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_381);
                if ((!(csharp2cuda_temp_382)))
                {
#line 581 "AdvancedModule.cs"
                    break;
                }
#line 582 "AdvancedModule.cs"
#line 582 "AdvancedModule.cs"
                int csharp2cuda_temp_383 = (first)->count;
#line 582 "AdvancedModule.cs"
                int csharp2cuda_temp_384 = (second)->count;
                if (((csharp2cuda_temp_383) != (csharp2cuda_temp_384)))
#line 583 "AdvancedModule.cs"
                {
#line 584 "AdvancedModule.cs"
#line 584 "AdvancedModule.cs"
                    int* csharp2cuda_temp_385 = &((output)->valid);
                    (*(csharp2cuda_temp_385) = 0);
#line 585 "AdvancedModule.cs"
                    break;
                }
#line 587 "AdvancedModule.cs"
                {
#line 588 "AdvancedModule.cs"
                    float survival = 1.0f;
#line 589 "AdvancedModule.cs"
                    {
#line 589 "AdvancedModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 589 "AdvancedModule.cs"
                            int csharp2cuda_temp_387 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_387))))
                                break;
#line 590 "AdvancedModule.cs"
                            {
#line 591 "AdvancedModule.cs"
#line 591 "AdvancedModule.cs"
                                float csharp2cuda_temp_388 = (a)[index];
#line 591 "AdvancedModule.cs"
                                bool csharp2cuda_temp_389;
#line 591 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_388) < (0.0f))))
                                {
#line 591 "AdvancedModule.cs"
                                    float csharp2cuda_temp_390 = (b)[index];
#line 591 "AdvancedModule.cs"
                                    csharp2cuda_temp_389 = ((csharp2cuda_temp_390) <= (0.0f));
                                }
                                else
                                {
#line 591 "AdvancedModule.cs"
                                    csharp2cuda_temp_389 = true;
                                }
#line 591 "AdvancedModule.cs"
                                bool csharp2cuda_temp_391;
#line 591 "AdvancedModule.cs"
                                if (!(csharp2cuda_temp_389))
                                {
#line 591 "AdvancedModule.cs"
                                    float csharp2cuda_temp_392 = (a)[index];
#line 591 "AdvancedModule.cs"
                                    float csharp2cuda_temp_393 = (b)[index];
#line 591 "AdvancedModule.cs"
                                    csharp2cuda_temp_391 = ((csharp2cuda_temp_392) > (csharp2cuda_temp_393));
                                }
                                else
                                {
#line 591 "AdvancedModule.cs"
                                    csharp2cuda_temp_391 = true;
                                }
                                if (csharp2cuda_temp_391)
#line 592 "AdvancedModule.cs"
                                {
#line 593 "AdvancedModule.cs"
#line 593 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_394 = &((output)->valid);
                                    (*(csharp2cuda_temp_394) = 0);
#line 594 "AdvancedModule.cs"
                                    break;
                                }
#line 596 "AdvancedModule.cs"
#line 596 "AdvancedModule.cs"
                                float* csharp2cuda_temp_395 = &(survival);
#line 596 "AdvancedModule.cs"
                                float csharp2cuda_temp_396 = *(csharp2cuda_temp_395);
#line 596 "AdvancedModule.cs"
                                float csharp2cuda_temp_397 = (a)[index];
#line 596 "AdvancedModule.cs"
                                float csharp2cuda_temp_398 = (b)[index];
#line 596 "AdvancedModule.cs"
                                float csharp2cuda_temp_399 = __fdiv_rn(csharp2cuda_temp_397, csharp2cuda_temp_398);
                                (*(csharp2cuda_temp_395) = __fmul_rn(csharp2cuda_temp_396, __fsub_rn(1.0f, csharp2cuda_temp_399)));
#line 597 "AdvancedModule.cs"
#line 597 "AdvancedModule.cs"
                                float* csharp2cuda_temp_400 = &((result)[index]);
                                (*(csharp2cuda_temp_400) = survival);
                            }
#line 589 "AdvancedModule.cs"
                            int* csharp2cuda_temp_386 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_386));
                        }
                    }
#line 599 "AdvancedModule.cs"
                    break;
                }
        }
#line 603 "AdvancedModule.cs"
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_401 = (output)->valid;
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_402;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_401)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_402 = ((opcode) != (1));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_402 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_403;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_402)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_403 = ((opcode) != (2));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_403 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_404;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_403)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_404 = ((opcode) != (3));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_404 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_405;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_404)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_405 = ((opcode) != (4));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_405 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_406;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_405)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_406 = ((opcode) != (5));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_406 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_407;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_406)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_407 = ((opcode) != (7));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_407 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_408;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_407)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_408 = ((opcode) != (9));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_408 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_409;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_408)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_409 = ((opcode) != (10));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_409 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_410;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_409)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_410 = ((opcode) != (11));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_410 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_411;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_410)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_411 = ((opcode) != (13));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_411 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_412;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_411)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_412 = ((opcode) != (14));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_412 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_413;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_412)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_413 = ((opcode) != (15));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_413 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_414;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_413)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_414 = ((opcode) != (16));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_414 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_415;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_414)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_415 = ((opcode) != (17));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_415 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_416;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_415)
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_416 = ((opcode) != (18));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_416 = false;
        }
#line 603 "AdvancedModule.cs"
        bool csharp2cuda_temp_417;
#line 603 "AdvancedModule.cs"
        if (csharp2cuda_temp_416)
        {
#line 607 "AdvancedModule.cs"
            float csharp2cuda_temp_418 = (output)->scalar_value;
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_417 = (!(isfinite(csharp2cuda_temp_418)));
        }
        else
        {
#line 603 "AdvancedModule.cs"
            csharp2cuda_temp_417 = false;
        }
        if (csharp2cuda_temp_417)
#line 608 "AdvancedModule.cs"
        {
#line 609 "AdvancedModule.cs"
#line 609 "AdvancedModule.cs"
            int* csharp2cuda_temp_419 = &((output)->valid);
            (*(csharp2cuda_temp_419) = 0);
        }
#line 611 "AdvancedModule.cs"
#line 611 "AdvancedModule.cs"
        bool csharp2cuda_temp_420 = (output)->valid;
#line 611 "AdvancedModule.cs"
        bool csharp2cuda_temp_421;
#line 611 "AdvancedModule.cs"
        if (csharp2cuda_temp_420)
        {
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_422;
#line 612 "AdvancedModule.cs"
            if (!(((opcode) == (2))))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_422 = ((opcode) == (3));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_422 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_423;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_422))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_423 = ((opcode) == (4));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_423 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_424;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_423))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_424 = ((opcode) == (5));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_424 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_425;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_424))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_425 = ((opcode) == (7));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_425 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_426;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_425))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_426 = ((opcode) == (9));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_426 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_427;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_426))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_427 = ((opcode) == (10));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_427 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_428;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_427))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_428 = ((opcode) == (13));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_428 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_429;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_428))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_429 = ((opcode) == (16));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_429 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_430;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_429))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_430 = ((opcode) == (17));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_430 = true;
            }
#line 612 "AdvancedModule.cs"
            bool csharp2cuda_temp_431;
#line 612 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_430))
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_431 = ((opcode) == (18));
            }
            else
            {
#line 612 "AdvancedModule.cs"
                csharp2cuda_temp_431 = true;
            }
#line 611 "AdvancedModule.cs"
            csharp2cuda_temp_421 = csharp2cuda_temp_431;
        }
        else
        {
#line 611 "AdvancedModule.cs"
            csharp2cuda_temp_421 = false;
        }
        if (csharp2cuda_temp_421)
#line 615 "AdvancedModule.cs"
        {
#line 616 "AdvancedModule.cs"
            {
#line 616 "AdvancedModule.cs"
                int index = 0;
                while (true)
                {
#line 616 "AdvancedModule.cs"
                    int csharp2cuda_temp_433 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_433))))
                        break;
#line 617 "AdvancedModule.cs"
#line 617 "AdvancedModule.cs"
                    float csharp2cuda_temp_434 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_434))))
                    {
#line 617 "AdvancedModule.cs"
#line 617 "AdvancedModule.cs"
                        int* csharp2cuda_temp_435 = &((output)->valid);
                        (*(csharp2cuda_temp_435) = 0);
                    }
#line 616 "AdvancedModule.cs"
                    int* csharp2cuda_temp_432 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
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