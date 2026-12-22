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

struct MathBlockComplexValue;

#line 44 "ComplexModule.cs"
struct MathBlockComplexValue
{
    float real;
    float imaginary;
};

#line 59 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 99 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value);

#line 189 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 85 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 128 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value);

#line 173 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value);

#line 165 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase);

#line 137 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value);

#line 105 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value);

#line 50 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary);

#line 75 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 122 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value);

#line 156 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent);

#line 179 "ComplexModule.cs"
__device__ void mathblocks_complex_shape(MathBlockSlot* output, int count);

#line 145 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value);

#line 67 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 59 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 63 "ComplexModule.cs"
{
#line 64 "ComplexModule.cs"
#line 64 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 64 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 64 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 64 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
    return mathblocks_complex_make(__fadd_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
}

#line 99 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value)
#line 101 "ComplexModule.cs"
{
#line 102 "ComplexModule.cs"
#line 102 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 102 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
    return mathblocks_complex_make(csharp2cuda_temp_0, (-(csharp2cuda_temp_1)));
}

#line 189 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 195 "ComplexModule.cs"
{
#line 196 "ComplexModule.cs"
    int thread = threadIdx.x;
#line 197 "ComplexModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 197 "ComplexModule.cs"
    if (((input_count) > (0)))
    {
#line 197 "ComplexModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 197 "ComplexModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 197 "ComplexModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 198 "ComplexModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 198 "ComplexModule.cs"
    if (((input_count) > (1)))
    {
#line 198 "ComplexModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 198 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 198 "ComplexModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 199 "ComplexModule.cs"
    if (((thread) == (0)))
#line 200 "ComplexModule.cs"
    {
#line 201 "ComplexModule.cs"
#line 201 "ComplexModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 202 "ComplexModule.cs"
#line 202 "ComplexModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 203 "ComplexModule.cs"
#line 203 "ComplexModule.cs"
        int* csharp2cuda_temp_4 = &((output)->valid);
        (*(csharp2cuda_temp_4) = 1);
#line 204 "ComplexModule.cs"
        {
#line 204 "ComplexModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 205 "ComplexModule.cs"
#line 205 "ComplexModule.cs"
                MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 205 "ComplexModule.cs"
                bool csharp2cuda_temp_7;
#line 205 "ComplexModule.cs"
                if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
                {
#line 205 "ComplexModule.cs"
                    MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 205 "ComplexModule.cs"
                    bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 205 "ComplexModule.cs"
                    csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
                }
                else
                {
#line 205 "ComplexModule.cs"
                    csharp2cuda_temp_7 = true;
                }
                if (csharp2cuda_temp_7)
                {
#line 205 "ComplexModule.cs"
#line 205 "ComplexModule.cs"
                    int* csharp2cuda_temp_10 = &((output)->valid);
                    (*(csharp2cuda_temp_10) = 0);
                }
#line 204 "ComplexModule.cs"
                int* csharp2cuda_temp_5 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
        }
    }
#line 207 "ComplexModule.cs"
    __syncthreads();
#line 208 "ComplexModule.cs"
#line 208 "ComplexModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 209 "ComplexModule.cs"
        return;
    }
#line 211 "ComplexModule.cs"
    unsigned long long csharp2cuda_temp_12 = (output)->data_pointer;
#line 211 "ComplexModule.cs"
    MathBlockComplexValue* result = ((MathBlockComplexValue*)(csharp2cuda_temp_12));
#line 213 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_13;
#line 213 "ComplexModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 213 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(nullptr));
    }
    else
    {
#line 213 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 213 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(csharp2cuda_temp_14));
    }
#line 212 "ComplexModule.cs"
    const MathBlockComplexValue* complex_first = csharp2cuda_temp_13;
#line 215 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_15;
#line 215 "ComplexModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 215 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(nullptr));
    }
    else
    {
#line 215 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 215 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(csharp2cuda_temp_16));
    }
#line 214 "ComplexModule.cs"
    const MathBlockComplexValue* complex_second = csharp2cuda_temp_15;
#line 217 "ComplexModule.cs"
    if (((opcode) <= (13)))
#line 218 "ComplexModule.cs"
    {
#line 219 "ComplexModule.cs"
        if (((thread) != (0)))
        {
#line 220 "ComplexModule.cs"
            return;
        }
#line 221 "ComplexModule.cs"
        MathBlockComplexValue value = mathblocks_complex_make(0.0f, 0.0f);
#line 222 "ComplexModule.cs"
        switch (opcode)
        {
#line 224 "ComplexModule.cs"
            case 0:
#line 225 "ComplexModule.cs"
#line 225 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_17 = &(value);
#line 225 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_18 = (complex_first)[0];
#line 225 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_19 = (complex_second)[0];
                (*(csharp2cuda_temp_17) = mathblocks_complex_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
#line 226 "ComplexModule.cs"
                break;
#line 227 "ComplexModule.cs"
            case 1:
#line 228 "ComplexModule.cs"
#line 228 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_20 = &(value);
#line 228 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_21 = (complex_first)[0];
                (*(csharp2cuda_temp_20) = mathblocks_complex_conjugate(csharp2cuda_temp_21));
#line 229 "ComplexModule.cs"
                break;
#line 230 "ComplexModule.cs"
            case 2:
#line 231 "ComplexModule.cs"
#line 231 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_22 = &(value);
#line 231 "ComplexModule.cs"
                float csharp2cuda_temp_23 = (first)->scalar_value;
#line 231 "ComplexModule.cs"
                float csharp2cuda_temp_24 = (second)->scalar_value;
                (*(csharp2cuda_temp_22) = mathblocks_complex_make(csharp2cuda_temp_23, csharp2cuda_temp_24));
#line 232 "ComplexModule.cs"
                break;
#line 233 "ComplexModule.cs"
            case 3:
#line 234 "ComplexModule.cs"
#line 234 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_25 = &(value);
#line 234 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_26 = (complex_first)[0];
#line 234 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_27 = (complex_second)[0];
                (*(csharp2cuda_temp_25) = mathblocks_complex_divide(csharp2cuda_temp_26, csharp2cuda_temp_27));
#line 235 "ComplexModule.cs"
                break;
#line 236 "ComplexModule.cs"
            case 4:
#line 237 "ComplexModule.cs"
#line 237 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_28 = &(value);
#line 237 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_29 = (complex_first)[0];
                (*(csharp2cuda_temp_28) = mathblocks_complex_exponential(csharp2cuda_temp_29));
#line 238 "ComplexModule.cs"
                break;
#line 239 "ComplexModule.cs"
            case 5:
#line 240 "ComplexModule.cs"
#line 240 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_30 = &(value);
#line 240 "ComplexModule.cs"
                float csharp2cuda_temp_31 = (first)->scalar_value;
#line 240 "ComplexModule.cs"
                float csharp2cuda_temp_32 = (second)->scalar_value;
                (*(csharp2cuda_temp_30) = mathblocks_complex_from_polar(csharp2cuda_temp_31, csharp2cuda_temp_32));
#line 241 "ComplexModule.cs"
                break;
#line 242 "ComplexModule.cs"
            case 6:
#line 243 "ComplexModule.cs"
#line 243 "ComplexModule.cs"
                float* csharp2cuda_temp_33 = &((output)->scalar_value);
#line 243 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_34 = (complex_first)[0];
                (*(csharp2cuda_temp_33) = mathblocks_complex_magnitude(csharp2cuda_temp_34));
#line 244 "ComplexModule.cs"
#line 244 "ComplexModule.cs"
                float csharp2cuda_temp_35 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_35))))
                {
#line 244 "ComplexModule.cs"
#line 244 "ComplexModule.cs"
                    int* csharp2cuda_temp_36 = &((output)->valid);
                    (*(csharp2cuda_temp_36) = 0);
                }
#line 245 "ComplexModule.cs"
#line 245 "ComplexModule.cs"
                int* csharp2cuda_temp_37 = &((output)->count);
                (*(csharp2cuda_temp_37) = 0);
#line 246 "ComplexModule.cs"
                return;
#line 247 "ComplexModule.cs"
            case 7:
#line 248 "ComplexModule.cs"
#line 248 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_38 = &(value);
#line 248 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_39 = (complex_first)[0];
#line 248 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_40 = (complex_second)[0];
                (*(csharp2cuda_temp_38) = mathblocks_complex_multiply(csharp2cuda_temp_39, csharp2cuda_temp_40));
#line 249 "ComplexModule.cs"
                break;
#line 250 "ComplexModule.cs"
            case 8:
#line 251 "ComplexModule.cs"
#line 251 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_41 = &(value);
#line 251 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_42 = (complex_first)[0];
                (*(csharp2cuda_temp_41) = mathblocks_complex_logarithm(csharp2cuda_temp_42));
#line 252 "ComplexModule.cs"
                break;
#line 253 "ComplexModule.cs"
            case 9:
#line 254 "ComplexModule.cs"
#line 254 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_43 = &(value);
#line 254 "ComplexModule.cs"
                float csharp2cuda_temp_44 = ((complex_first)[0]).real;
#line 254 "ComplexModule.cs"
                float csharp2cuda_temp_45 = ((complex_first)[0]).imaginary;
                (*(csharp2cuda_temp_43) = mathblocks_complex_make((-(csharp2cuda_temp_44)), (-(csharp2cuda_temp_45))));
#line 255 "ComplexModule.cs"
                break;
#line 256 "ComplexModule.cs"
            case 10:
#line 257 "ComplexModule.cs"
#line 257 "ComplexModule.cs"
                float* csharp2cuda_temp_46 = &((output)->scalar_value);
#line 257 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_47 = (complex_first)[0];
                (*(csharp2cuda_temp_46) = mathblocks_complex_phase(csharp2cuda_temp_47));
#line 258 "ComplexModule.cs"
#line 258 "ComplexModule.cs"
                int* csharp2cuda_temp_48 = &((output)->count);
                (*(csharp2cuda_temp_48) = 0);
#line 259 "ComplexModule.cs"
                return;
#line 260 "ComplexModule.cs"
            case 11:
#line 261 "ComplexModule.cs"
#line 261 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_49 = &(value);
#line 261 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_50 = (complex_first)[0];
#line 261 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_51 = (complex_second)[0];
                (*(csharp2cuda_temp_49) = mathblocks_complex_power(csharp2cuda_temp_50, csharp2cuda_temp_51));
#line 262 "ComplexModule.cs"
                break;
#line 263 "ComplexModule.cs"
            case 12:
#line 264 "ComplexModule.cs"
#line 264 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_52 = &(value);
#line 264 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_53 = (complex_first)[0];
                (*(csharp2cuda_temp_52) = mathblocks_complex_square_root(csharp2cuda_temp_53));
#line 265 "ComplexModule.cs"
                break;
#line 266 "ComplexModule.cs"
            case 13:
#line 267 "ComplexModule.cs"
#line 267 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_54 = &(value);
#line 267 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_55 = (complex_first)[0];
#line 267 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_56 = (complex_second)[0];
                (*(csharp2cuda_temp_54) = mathblocks_complex_subtract(csharp2cuda_temp_55, csharp2cuda_temp_56));
#line 268 "ComplexModule.cs"
                break;
        }
#line 270 "ComplexModule.cs"
#line 270 "ComplexModule.cs"
        int* csharp2cuda_temp_57 = &((output)->rows);
        (*(csharp2cuda_temp_57) = 0);
#line 271 "ComplexModule.cs"
#line 271 "ComplexModule.cs"
        int* csharp2cuda_temp_58 = &((output)->columns);
        (*(csharp2cuda_temp_58) = 0);
#line 272 "ComplexModule.cs"
#line 272 "ComplexModule.cs"
        int* csharp2cuda_temp_59 = &((output)->count);
        (*(csharp2cuda_temp_59) = 1);
#line 273 "ComplexModule.cs"
#line 273 "ComplexModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_60 = &((result)[0]);
        (*(csharp2cuda_temp_60) = value);
#line 274 "ComplexModule.cs"
        if ((!(mathblocks_complex_finite(value))))
        {
#line 274 "ComplexModule.cs"
#line 274 "ComplexModule.cs"
            int* csharp2cuda_temp_61 = &((output)->valid);
            (*(csharp2cuda_temp_61) = 0);
        }
#line 275 "ComplexModule.cs"
        return;
    }
#line 278 "ComplexModule.cs"
    if (((opcode) == (14)))
#line 279 "ComplexModule.cs"
    {
#line 280 "ComplexModule.cs"
        if (((thread) == (0)))
#line 281 "ComplexModule.cs"
        {
#line 282 "ComplexModule.cs"
#line 282 "ComplexModule.cs"
            int csharp2cuda_temp_62 = (first)->count;
            mathblocks_complex_shape(output, csharp2cuda_temp_62);
#line 283 "ComplexModule.cs"
#line 283 "ComplexModule.cs"
            int csharp2cuda_temp_63 = (first)->count;
#line 283 "ComplexModule.cs"
            int csharp2cuda_temp_64 = (second)->count;
            if (((csharp2cuda_temp_63) != (csharp2cuda_temp_64)))
            {
#line 283 "ComplexModule.cs"
#line 283 "ComplexModule.cs"
                int* csharp2cuda_temp_65 = &((output)->valid);
                (*(csharp2cuda_temp_65) = 0);
            }
        }
#line 285 "ComplexModule.cs"
        __syncthreads();
#line 286 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_66 = (first)->data_pointer;
#line 286 "ComplexModule.cs"
        const float* real = ((float*)(csharp2cuda_temp_66));
#line 287 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_67 = (second)->data_pointer;
#line 287 "ComplexModule.cs"
        const float* imaginary = ((float*)(csharp2cuda_temp_67));
#line 288 "ComplexModule.cs"
        {
#line 288 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 288 "ComplexModule.cs"
                bool csharp2cuda_temp_70 = (output)->valid;
#line 288 "ComplexModule.cs"
                bool csharp2cuda_temp_71;
#line 288 "ComplexModule.cs"
                if (csharp2cuda_temp_70)
                {
#line 288 "ComplexModule.cs"
                    int csharp2cuda_temp_72 = (first)->count;
#line 288 "ComplexModule.cs"
                    csharp2cuda_temp_71 = ((index) < (csharp2cuda_temp_72));
                }
                else
                {
#line 288 "ComplexModule.cs"
                    csharp2cuda_temp_71 = false;
                }
                if (!(csharp2cuda_temp_71))
                    break;
#line 289 "ComplexModule.cs"
#line 289 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_73 = &((result)[index]);
#line 289 "ComplexModule.cs"
                float csharp2cuda_temp_74 = (real)[index];
#line 289 "ComplexModule.cs"
                float csharp2cuda_temp_75 = (imaginary)[index];
                (*(csharp2cuda_temp_73) = mathblocks_complex_make(csharp2cuda_temp_74, csharp2cuda_temp_75));
#line 288 "ComplexModule.cs"
                int* csharp2cuda_temp_68 = &(index);
#line 288 "ComplexModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
            }
        }
#line 290 "ComplexModule.cs"
        return;
    }
#line 293 "ComplexModule.cs"
#line 293 "ComplexModule.cs"
    bool csharp2cuda_temp_76;
#line 293 "ComplexModule.cs"
    if (((opcode) >= (15)))
    {
#line 293 "ComplexModule.cs"
        csharp2cuda_temp_76 = ((opcode) <= (17));
    }
    else
    {
#line 293 "ComplexModule.cs"
        csharp2cuda_temp_76 = false;
    }
    if (csharp2cuda_temp_76)
#line 294 "ComplexModule.cs"
    {
#line 295 "ComplexModule.cs"
        if (((thread) == (0)))
        {
#line 295 "ComplexModule.cs"
#line 295 "ComplexModule.cs"
            int csharp2cuda_temp_77 = (first)->count;
            mathblocks_complex_shape(output, csharp2cuda_temp_77);
        }
#line 296 "ComplexModule.cs"
        __syncthreads();
#line 297 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_78 = (output)->data_pointer;
#line 297 "ComplexModule.cs"
        float* projected = ((float*)(csharp2cuda_temp_78));
#line 298 "ComplexModule.cs"
        {
#line 298 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 298 "ComplexModule.cs"
                bool csharp2cuda_temp_81 = (output)->valid;
#line 298 "ComplexModule.cs"
                bool csharp2cuda_temp_82;
#line 298 "ComplexModule.cs"
                if (csharp2cuda_temp_81)
                {
#line 298 "ComplexModule.cs"
                    int csharp2cuda_temp_83 = (first)->count;
#line 298 "ComplexModule.cs"
                    csharp2cuda_temp_82 = ((index) < (csharp2cuda_temp_83));
                }
                else
                {
#line 298 "ComplexModule.cs"
                    csharp2cuda_temp_82 = false;
                }
                if (!(csharp2cuda_temp_82))
                    break;
#line 299 "ComplexModule.cs"
                {
#line 300 "ComplexModule.cs"
                    if (((opcode) == (15)))
                    {
#line 300 "ComplexModule.cs"
#line 300 "ComplexModule.cs"
                        float* csharp2cuda_temp_84 = &((projected)[index]);
#line 300 "ComplexModule.cs"
                        float csharp2cuda_temp_85 = ((complex_first)[index]).imaginary;
                        (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
                    }
                    else
                    {
#line 301 "ComplexModule.cs"
                        if (((opcode) == (16)))
                        {
#line 301 "ComplexModule.cs"
#line 301 "ComplexModule.cs"
                            float* csharp2cuda_temp_86 = &((projected)[index]);
#line 301 "ComplexModule.cs"
                            MathBlockComplexValue csharp2cuda_temp_87 = (complex_first)[index];
                            (*(csharp2cuda_temp_86) = mathblocks_complex_magnitude(csharp2cuda_temp_87));
                        }
                        else
                        {
#line 302 "ComplexModule.cs"
#line 302 "ComplexModule.cs"
                            float* csharp2cuda_temp_88 = &((projected)[index]);
#line 302 "ComplexModule.cs"
                            float csharp2cuda_temp_89 = ((complex_first)[index]).real;
                            (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
                        }
                    }
#line 303 "ComplexModule.cs"
#line 303 "ComplexModule.cs"
                    float csharp2cuda_temp_90 = (projected)[index];
                    if ((!(isfinite(csharp2cuda_temp_90))))
                    {
#line 303 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 298 "ComplexModule.cs"
                int* csharp2cuda_temp_79 = &(index);
#line 298 "ComplexModule.cs"
                int csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
                (*(csharp2cuda_temp_79) = csharp2cuda_i32_add(csharp2cuda_temp_80, blockDim.x));
            }
        }
#line 305 "ComplexModule.cs"
        return;
    }
#line 308 "ComplexModule.cs"
    if (((opcode) == (18)))
#line 309 "ComplexModule.cs"
    {
#line 310 "ComplexModule.cs"
        int count = (first)->count;
#line 311 "ComplexModule.cs"
        if (((thread) == (0)))
#line 312 "ComplexModule.cs"
        {
#line 313 "ComplexModule.cs"
#line 313 "ComplexModule.cs"
            int* csharp2cuda_temp_91 = &((output)->rows);
            (*(csharp2cuda_temp_91) = count);
#line 314 "ComplexModule.cs"
#line 314 "ComplexModule.cs"
            int* csharp2cuda_temp_92 = &((output)->columns);
            (*(csharp2cuda_temp_92) = count);
#line 315 "ComplexModule.cs"
#line 315 "ComplexModule.cs"
            int* csharp2cuda_temp_93 = &((output)->count);
            (*(csharp2cuda_temp_93) = csharp2cuda_i32_mul(count, count));
#line 316 "ComplexModule.cs"
#line 316 "ComplexModule.cs"
            bool csharp2cuda_temp_94;
#line 316 "ComplexModule.cs"
            if (!(((count) <= (0))))
            {
#line 316 "ComplexModule.cs"
                int csharp2cuda_temp_95 = (second)->count;
#line 316 "ComplexModule.cs"
                csharp2cuda_temp_94 = ((count) != (csharp2cuda_temp_95));
            }
            else
            {
#line 316 "ComplexModule.cs"
                csharp2cuda_temp_94 = true;
            }
#line 316 "ComplexModule.cs"
            bool csharp2cuda_temp_96;
#line 316 "ComplexModule.cs"
            if (!(csharp2cuda_temp_94))
            {
#line 316 "ComplexModule.cs"
                int csharp2cuda_temp_97 = (output)->count;
#line 316 "ComplexModule.cs"
                int csharp2cuda_temp_98 = (output)->capacity;
#line 316 "ComplexModule.cs"
                csharp2cuda_temp_96 = ((csharp2cuda_temp_97) > (csharp2cuda_temp_98));
            }
            else
            {
#line 316 "ComplexModule.cs"
                csharp2cuda_temp_96 = true;
            }
            if (csharp2cuda_temp_96)
            {
#line 317 "ComplexModule.cs"
#line 317 "ComplexModule.cs"
                int* csharp2cuda_temp_99 = &((output)->valid);
                (*(csharp2cuda_temp_99) = 0);
            }
        }
#line 320 "ComplexModule.cs"
        __syncthreads();
#line 321 "ComplexModule.cs"
        {
#line 321 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 321 "ComplexModule.cs"
                bool csharp2cuda_temp_102 = (output)->valid;
#line 321 "ComplexModule.cs"
                bool csharp2cuda_temp_103;
#line 321 "ComplexModule.cs"
                if (csharp2cuda_temp_102)
                {
#line 321 "ComplexModule.cs"
                    csharp2cuda_temp_103 = ((index) < (count));
                }
                else
                {
#line 321 "ComplexModule.cs"
                    csharp2cuda_temp_103 = false;
                }
                if (!(csharp2cuda_temp_103))
                    break;
#line 322 "ComplexModule.cs"
                {
#line 323 "ComplexModule.cs"
#line 323 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_104 = (complex_first)[index];
#line 323 "ComplexModule.cs"
                    bool csharp2cuda_temp_105;
#line 323 "ComplexModule.cs"
                    if (!(((mathblocks_complex_magnitude(csharp2cuda_temp_104)) >= (1.0f))))
                    {
#line 324 "ComplexModule.cs"
                        MathBlockComplexValue csharp2cuda_temp_106 = (complex_second)[index];
#line 323 "ComplexModule.cs"
                        csharp2cuda_temp_105 = ((mathblocks_complex_magnitude(csharp2cuda_temp_106)) > (1.0f));
                    }
                    else
                    {
#line 323 "ComplexModule.cs"
                        csharp2cuda_temp_105 = true;
                    }
                    if (csharp2cuda_temp_105)
#line 325 "ComplexModule.cs"
                    {
#line 326 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 321 "ComplexModule.cs"
                int* csharp2cuda_temp_100 = &(index);
#line 321 "ComplexModule.cs"
                int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, blockDim.x));
            }
        }
#line 329 "ComplexModule.cs"
        __syncthreads();
#line 330 "ComplexModule.cs"
        {
#line 330 "ComplexModule.cs"
            int flat = thread;
            while (true)
            {
#line 330 "ComplexModule.cs"
                bool csharp2cuda_temp_109 = (output)->valid;
#line 330 "ComplexModule.cs"
                bool csharp2cuda_temp_110;
#line 330 "ComplexModule.cs"
                if (csharp2cuda_temp_109)
                {
#line 330 "ComplexModule.cs"
                    csharp2cuda_temp_110 = ((flat) < (csharp2cuda_i32_mul(count, count)));
                }
                else
                {
#line 330 "ComplexModule.cs"
                    csharp2cuda_temp_110 = false;
                }
                if (!(csharp2cuda_temp_110))
                    break;
#line 331 "ComplexModule.cs"
                {
#line 332 "ComplexModule.cs"
                    int row = csharp2cuda_i32_div(flat, count);
#line 333 "ComplexModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, count));
#line 334 "ComplexModule.cs"
                    MathBlockComplexValue one = mathblocks_complex_make(1.0f, 0.0f);
#line 338 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_111 = (complex_second)[row];
#line 339 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_112 = (complex_second)[column];
#line 335 "ComplexModule.cs"
                    MathBlockComplexValue numerator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_111, mathblocks_complex_conjugate(csharp2cuda_temp_112)));
#line 343 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_113 = (complex_first)[row];
#line 344 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_114 = (complex_first)[column];
#line 340 "ComplexModule.cs"
                    MathBlockComplexValue denominator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_113, mathblocks_complex_conjugate(csharp2cuda_temp_114)));
#line 345 "ComplexModule.cs"
#line 345 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_115 = &((result)[flat]);
                    (*(csharp2cuda_temp_115) = mathblocks_complex_divide(numerator, denominator));
#line 346 "ComplexModule.cs"
#line 346 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_116 = (result)[flat];
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_116))))
                    {
#line 346 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 330 "ComplexModule.cs"
                int* csharp2cuda_temp_107 = &(flat);
#line 330 "ComplexModule.cs"
                int csharp2cuda_temp_108 = *(csharp2cuda_temp_107);
                (*(csharp2cuda_temp_107) = csharp2cuda_i32_add(csharp2cuda_temp_108, blockDim.x));
            }
        }
#line 348 "ComplexModule.cs"
        return;
    }
#line 351 "ComplexModule.cs"
    if (((opcode) == (19)))
#line 352 "ComplexModule.cs"
    {
#line 353 "ComplexModule.cs"
        if (((thread) == (0)))
#line 354 "ComplexModule.cs"
        {
#line 355 "ComplexModule.cs"
#line 355 "ComplexModule.cs"
            int csharp2cuda_temp_117 = (first)->count;
            mathblocks_complex_shape(output, csharp2cuda_temp_117);
#line 356 "ComplexModule.cs"
#line 356 "ComplexModule.cs"
            int csharp2cuda_temp_118 = (first)->count;
            if (((csharp2cuda_temp_118) <= (0)))
            {
#line 356 "ComplexModule.cs"
#line 356 "ComplexModule.cs"
                int* csharp2cuda_temp_119 = &((output)->valid);
                (*(csharp2cuda_temp_119) = 0);
            }
        }
#line 358 "ComplexModule.cs"
        __syncthreads();
#line 359 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_120 = (first)->data_pointer;
#line 359 "ComplexModule.cs"
        const float* source = ((float*)(csharp2cuda_temp_120));
#line 360 "ComplexModule.cs"
        {
#line 360 "ComplexModule.cs"
            int frequency = thread;
            while (true)
            {
#line 360 "ComplexModule.cs"
                bool csharp2cuda_temp_123 = (output)->valid;
#line 360 "ComplexModule.cs"
                bool csharp2cuda_temp_124;
#line 360 "ComplexModule.cs"
                if (csharp2cuda_temp_123)
                {
#line 360 "ComplexModule.cs"
                    int csharp2cuda_temp_125 = (first)->count;
#line 360 "ComplexModule.cs"
                    csharp2cuda_temp_124 = ((frequency) < (csharp2cuda_temp_125));
                }
                else
                {
#line 360 "ComplexModule.cs"
                    csharp2cuda_temp_124 = false;
                }
                if (!(csharp2cuda_temp_124))
                    break;
#line 361 "ComplexModule.cs"
                {
#line 362 "ComplexModule.cs"
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
#line 363 "ComplexModule.cs"
                    {
#line 363 "ComplexModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 363 "ComplexModule.cs"
                            int csharp2cuda_temp_127 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_127))))
                                break;
#line 364 "ComplexModule.cs"
                            {
#line 366 "ComplexModule.cs"
                                int csharp2cuda_temp_128 = (first)->count;
#line 365 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn((-(2.0f)), 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_128)));
#line 367 "ComplexModule.cs"
#line 367 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_129 = &(sum);
#line 370 "ComplexModule.cs"
                                float csharp2cuda_temp_130 = (source)[index];
                                (*(csharp2cuda_temp_129) = mathblocks_complex_add(sum, mathblocks_complex_multiply(mathblocks_complex_make(csharp2cuda_temp_130, 0.0f), mathblocks_complex_from_polar(1.0f, angle))));
                            }
#line 363 "ComplexModule.cs"
                            int* csharp2cuda_temp_126 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_126));
                        }
                    }
#line 373 "ComplexModule.cs"
#line 373 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_131 = &((result)[frequency]);
                    (*(csharp2cuda_temp_131) = sum);
#line 374 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(sum))))
                    {
#line 374 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 360 "ComplexModule.cs"
                int* csharp2cuda_temp_121 = &(frequency);
#line 360 "ComplexModule.cs"
                int csharp2cuda_temp_122 = *(csharp2cuda_temp_121);
                (*(csharp2cuda_temp_121) = csharp2cuda_i32_add(csharp2cuda_temp_122, blockDim.x));
            }
        }
#line 376 "ComplexModule.cs"
        return;
    }
#line 379 "ComplexModule.cs"
    if (((opcode) == (20)))
#line 380 "ComplexModule.cs"
    {
#line 381 "ComplexModule.cs"
        if (((thread) == (0)))
#line 382 "ComplexModule.cs"
        {
#line 383 "ComplexModule.cs"
#line 383 "ComplexModule.cs"
            int csharp2cuda_temp_132 = (first)->count;
            mathblocks_complex_shape(output, csharp2cuda_temp_132);
#line 384 "ComplexModule.cs"
#line 384 "ComplexModule.cs"
            int csharp2cuda_temp_133 = (first)->count;
            if (((csharp2cuda_temp_133) <= (0)))
            {
#line 384 "ComplexModule.cs"
#line 384 "ComplexModule.cs"
                int* csharp2cuda_temp_134 = &((output)->valid);
                (*(csharp2cuda_temp_134) = 0);
            }
        }
#line 386 "ComplexModule.cs"
        __syncthreads();
#line 387 "ComplexModule.cs"
        {
#line 387 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 387 "ComplexModule.cs"
                bool csharp2cuda_temp_137 = (output)->valid;
#line 387 "ComplexModule.cs"
                bool csharp2cuda_temp_138;
#line 387 "ComplexModule.cs"
                if (csharp2cuda_temp_137)
                {
#line 387 "ComplexModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 387 "ComplexModule.cs"
                    csharp2cuda_temp_138 = ((index) < (csharp2cuda_temp_139));
                }
                else
                {
#line 387 "ComplexModule.cs"
                    csharp2cuda_temp_138 = false;
                }
                if (!(csharp2cuda_temp_138))
                    break;
#line 388 "ComplexModule.cs"
                {
#line 389 "ComplexModule.cs"
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
#line 390 "ComplexModule.cs"
                    {
#line 390 "ComplexModule.cs"
                        int frequency = 0;
                        while (true)
                        {
#line 390 "ComplexModule.cs"
                            int csharp2cuda_temp_141 = (first)->count;
                            if (!(((frequency) < (csharp2cuda_temp_141))))
                                break;
#line 391 "ComplexModule.cs"
                            {
#line 393 "ComplexModule.cs"
                                int csharp2cuda_temp_142 = (first)->count;
#line 392 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn(2.0f, 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_142)));
#line 394 "ComplexModule.cs"
#line 394 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_143 = &(sum);
#line 397 "ComplexModule.cs"
                                MathBlockComplexValue csharp2cuda_temp_144 = (complex_first)[frequency];
                                (*(csharp2cuda_temp_143) = mathblocks_complex_add(sum, mathblocks_complex_multiply(csharp2cuda_temp_144, mathblocks_complex_from_polar(1.0f, angle))));
                            }
#line 390 "ComplexModule.cs"
                            int* csharp2cuda_temp_140 = &(frequency);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_140));
                        }
                    }
#line 400 "ComplexModule.cs"
#line 400 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_145 = &((result)[index]);
#line 402 "ComplexModule.cs"
                    int csharp2cuda_temp_146 = (first)->count;
                    (*(csharp2cuda_temp_145) = mathblocks_complex_divide(sum, mathblocks_complex_make(((float)(csharp2cuda_temp_146)), 0.0f)));
#line 403 "ComplexModule.cs"
#line 403 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_147 = (result)[index];
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_147))))
                    {
#line 403 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 387 "ComplexModule.cs"
                int* csharp2cuda_temp_135 = &(index);
#line 387 "ComplexModule.cs"
                int csharp2cuda_temp_136 = *(csharp2cuda_temp_135);
                (*(csharp2cuda_temp_135) = csharp2cuda_i32_add(csharp2cuda_temp_136, blockDim.x));
            }
        }
    }
}

#line 85 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 89 "ComplexModule.cs"
{
#line 90 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (right).real;
#line 90 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 90 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (right).imaginary;
#line 90 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 90 "ComplexModule.cs"
    float denominator = __fadd_rn(__fmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 92 "ComplexModule.cs"
    if ((!(isfinite(denominator))))
    {
#line 93 "ComplexModule.cs"
        return mathblocks_complex_make(mathblocks_quiet_nan(), mathblocks_quiet_nan());
    }
#line 94 "ComplexModule.cs"
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_4 = (left).real;
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_5 = (right).real;
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_6 = (left).imaginary;
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_7 = (right).imaginary;
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_8 = __fdiv_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __fmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), denominator);
#line 96 "ComplexModule.cs"
    float csharp2cuda_temp_9 = (left).imaginary;
#line 96 "ComplexModule.cs"
    float csharp2cuda_temp_10 = (right).real;
#line 96 "ComplexModule.cs"
    float csharp2cuda_temp_11 = (left).real;
#line 96 "ComplexModule.cs"
    float csharp2cuda_temp_12 = (right).imaginary;
#line 96 "ComplexModule.cs"
    float csharp2cuda_temp_13 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_9, csharp2cuda_temp_10), __fmul_rn(csharp2cuda_temp_11, csharp2cuda_temp_12)), denominator);
    return mathblocks_complex_make(csharp2cuda_temp_8, csharp2cuda_temp_13);
}

#line 128 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value)
#line 130 "ComplexModule.cs"
{
#line 131 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 131 "ComplexModule.cs"
    float scale = mathblocks_exponential(csharp2cuda_temp_0);
#line 132 "ComplexModule.cs"
#line 133 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
#line 134 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (value).imaginary;
    return mathblocks_complex_make(__fmul_rn(scale, mathblocks_cosine(csharp2cuda_temp_1)), __fmul_rn(scale, mathblocks_sine(csharp2cuda_temp_2)));
}

#line 173 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value)
#line 175 "ComplexModule.cs"
{
#line 176 "ComplexModule.cs"
#line 176 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 176 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 176 "ComplexModule.cs"
    if (isfinite(csharp2cuda_temp_0))
    {
#line 176 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 176 "ComplexModule.cs"
        csharp2cuda_temp_1 = isfinite(csharp2cuda_temp_2);
    }
    else
    {
#line 176 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 165 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase)
#line 167 "ComplexModule.cs"
{
#line 168 "ComplexModule.cs"
    return mathblocks_complex_make(__fmul_rn(magnitude, mathblocks_cosine(phase)), __fmul_rn(magnitude, mathblocks_sine(phase)));
}

#line 137 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value)
#line 139 "ComplexModule.cs"
{
#line 140 "ComplexModule.cs"
    return mathblocks_complex_make(mathblocks_natural_logarithm(mathblocks_complex_magnitude(value)), mathblocks_complex_phase(value));
}

#line 105 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value)
#line 107 "ComplexModule.cs"
{
#line 108 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 108 "ComplexModule.cs"
    float real = fabsf(csharp2cuda_temp_0);
#line 109 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
#line 109 "ComplexModule.cs"
    float imaginary = fabsf(csharp2cuda_temp_1);
#line 110 "ComplexModule.cs"
    if (((real) < (imaginary)))
#line 111 "ComplexModule.cs"
    {
#line 112 "ComplexModule.cs"
        float temporary = real;
#line 113 "ComplexModule.cs"
#line 113 "ComplexModule.cs"
        float* csharp2cuda_temp_2 = &(real);
        (*(csharp2cuda_temp_2) = imaginary);
#line 114 "ComplexModule.cs"
#line 114 "ComplexModule.cs"
        float* csharp2cuda_temp_3 = &(imaginary);
        (*(csharp2cuda_temp_3) = temporary);
    }
#line 116 "ComplexModule.cs"
    if (((real) == (0.0f)))
    {
#line 117 "ComplexModule.cs"
        return 0.0f;
    }
#line 118 "ComplexModule.cs"
    float ratio = __fdiv_rn(imaginary, real);
#line 119 "ComplexModule.cs"
    return __fmul_rn(real, mathblocks_square_root(__fadd_rn(1.0f, __fmul_rn(ratio, ratio))));
}

#line 50 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary)
#line 52 "ComplexModule.cs"
{
#line 53 "ComplexModule.cs"
    MathBlockComplexValue result;
#line 54 "ComplexModule.cs"
#line 54 "ComplexModule.cs"
    float* csharp2cuda_temp_0 = &((result).real);
    (*(csharp2cuda_temp_0) = real);
#line 55 "ComplexModule.cs"
#line 55 "ComplexModule.cs"
    float* csharp2cuda_temp_1 = &((result).imaginary);
    (*(csharp2cuda_temp_1) = imaginary);
#line 56 "ComplexModule.cs"
    return result;
}

#line 75 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 79 "ComplexModule.cs"
{
#line 80 "ComplexModule.cs"
#line 81 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 81 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 81 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 81 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 82 "ComplexModule.cs"
    float csharp2cuda_temp_4 = (left).real;
#line 82 "ComplexModule.cs"
    float csharp2cuda_temp_5 = (right).imaginary;
#line 82 "ComplexModule.cs"
    float csharp2cuda_temp_6 = (left).imaginary;
#line 82 "ComplexModule.cs"
    float csharp2cuda_temp_7 = (right).real;
    return mathblocks_complex_make(__fsub_rn(__fmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fadd_rn(__fmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __fmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)));
}

#line 122 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value)
#line 124 "ComplexModule.cs"
{
#line 125 "ComplexModule.cs"
#line 125 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).imaginary;
#line 125 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).real;
    return mathblocks_arc_tangent_2(csharp2cuda_temp_0, csharp2cuda_temp_1);
}

#line 156 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent)
#line 160 "ComplexModule.cs"
{
#line 161 "ComplexModule.cs"
    return mathblocks_complex_exponential(mathblocks_complex_multiply(exponent, mathblocks_complex_logarithm(value)));
}

#line 179 "ComplexModule.cs"
__device__ void mathblocks_complex_shape(MathBlockSlot* output, int count)
#line 181 "ComplexModule.cs"
{
#line 182 "ComplexModule.cs"
#line 182 "ComplexModule.cs"
    int* csharp2cuda_temp_0 = &((output)->rows);
    (*(csharp2cuda_temp_0) = count);
#line 183 "ComplexModule.cs"
#line 183 "ComplexModule.cs"
    int* csharp2cuda_temp_1 = &((output)->columns);
    (*(csharp2cuda_temp_1) = 0);
#line 184 "ComplexModule.cs"
#line 184 "ComplexModule.cs"
    int* csharp2cuda_temp_2 = &((output)->count);
    (*(csharp2cuda_temp_2) = count);
#line 185 "ComplexModule.cs"
#line 185 "ComplexModule.cs"
    bool csharp2cuda_temp_3;
#line 185 "ComplexModule.cs"
    if (!(((count) < (0))))
    {
#line 185 "ComplexModule.cs"
        int csharp2cuda_temp_4 = (output)->capacity;
#line 185 "ComplexModule.cs"
        csharp2cuda_temp_3 = ((count) > (csharp2cuda_temp_4));
    }
    else
    {
#line 185 "ComplexModule.cs"
        csharp2cuda_temp_3 = true;
    }
    if (csharp2cuda_temp_3)
    {
#line 186 "ComplexModule.cs"
#line 186 "ComplexModule.cs"
        int* csharp2cuda_temp_5 = &((output)->valid);
        (*(csharp2cuda_temp_5) = 0);
    }
}

#line 145 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value)
#line 147 "ComplexModule.cs"
{
#line 148 "ComplexModule.cs"
#line 148 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 148 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 148 "ComplexModule.cs"
    if (((csharp2cuda_temp_0) == (0.0f)))
    {
#line 148 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 148 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0f));
    }
    else
    {
#line 148 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 149 "ComplexModule.cs"
#line 149 "ComplexModule.cs"
        float csharp2cuda_temp_3 = (value).imaginary;
        return mathblocks_complex_make(0.0f, csharp2cuda_temp_3);
    }
#line 150 "ComplexModule.cs"
    float magnitude = mathblocks_complex_magnitude(value);
#line 151 "ComplexModule.cs"
#line 152 "ComplexModule.cs"
    float csharp2cuda_temp_4 = (value).real;
#line 152 "ComplexModule.cs"
    float csharp2cuda_temp_5 = __fdiv_rn(__fadd_rn(magnitude, csharp2cuda_temp_4), 2.0f);
#line 153 "ComplexModule.cs"
    float csharp2cuda_temp_6 = (value).real;
#line 153 "ComplexModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fsub_rn(magnitude, csharp2cuda_temp_6), 2.0f);
#line 153 "ComplexModule.cs"
    float csharp2cuda_temp_8 = (value).imaginary;
    return mathblocks_complex_make(mathblocks_square_root(csharp2cuda_temp_5), copysignf(mathblocks_square_root(csharp2cuda_temp_7), csharp2cuda_temp_8));
}

#line 67 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 71 "ComplexModule.cs"
{
#line 72 "ComplexModule.cs"
#line 72 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 72 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 72 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 72 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
    return mathblocks_complex_make(__fsub_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
}