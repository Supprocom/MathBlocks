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

#line 47 "ComplexModule.cs"
struct MathBlockComplexValue
{
    double real;
    double imaginary;
};

#line 62 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 102 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value);

#line 197 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 88 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 131 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value);

#line 176 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value);

#line 168 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(double magnitude, double phase);

#line 140 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value);

#line 108 "ComplexModule.cs"
__device__ double mathblocks_complex_magnitude(MathBlockComplexValue value);

#line 53 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(double real, double imaginary);

#line 78 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 125 "ComplexModule.cs"
__device__ double mathblocks_complex_phase(MathBlockComplexValue value);

#line 159 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent);

#line 182 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count);

#line 148 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value);

#line 70 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 62 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 66 "ComplexModule.cs"
{
#line 67 "ComplexModule.cs"
#line 67 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (left).real;
#line 67 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (right).real;
#line 67 "ComplexModule.cs"
    double csharp2cuda_temp_2 = (left).imaginary;
#line 67 "ComplexModule.cs"
    double csharp2cuda_temp_3 = (right).imaginary;
    return mathblocks_complex_make(__dadd_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __dadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
}

#line 102 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value)
#line 104 "ComplexModule.cs"
{
#line 105 "ComplexModule.cs"
#line 105 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 105 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (value).imaginary;
    return mathblocks_complex_make(csharp2cuda_temp_0, (-(csharp2cuda_temp_1)));
}

#line 197 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 203 "ComplexModule.cs"
{
#line 204 "ComplexModule.cs"
    int thread = threadIdx.x;
#line 205 "ComplexModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 205 "ComplexModule.cs"
    if (((input_count) > (0)))
    {
#line 205 "ComplexModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 205 "ComplexModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 205 "ComplexModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 206 "ComplexModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 206 "ComplexModule.cs"
    if (((input_count) > (1)))
    {
#line 206 "ComplexModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 206 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 206 "ComplexModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 207 "ComplexModule.cs"
    if (((thread) == (0)))
#line 208 "ComplexModule.cs"
    {
#line 209 "ComplexModule.cs"
#line 209 "ComplexModule.cs"
        double* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0);
#line 210 "ComplexModule.cs"
#line 210 "ComplexModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 211 "ComplexModule.cs"
#line 211 "ComplexModule.cs"
        int* csharp2cuda_temp_4 = &((output)->valid);
        (*(csharp2cuda_temp_4) = 1);
#line 212 "ComplexModule.cs"
        {
#line 212 "ComplexModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 213 "ComplexModule.cs"
#line 213 "ComplexModule.cs"
                MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 213 "ComplexModule.cs"
                bool csharp2cuda_temp_7;
#line 213 "ComplexModule.cs"
                if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
                {
#line 213 "ComplexModule.cs"
                    MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 213 "ComplexModule.cs"
                    bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 213 "ComplexModule.cs"
                    csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
                }
                else
                {
#line 213 "ComplexModule.cs"
                    csharp2cuda_temp_7 = true;
                }
                if (csharp2cuda_temp_7)
                {
#line 213 "ComplexModule.cs"
#line 213 "ComplexModule.cs"
                    int* csharp2cuda_temp_10 = &((output)->valid);
                    (*(csharp2cuda_temp_10) = 0);
                }
#line 212 "ComplexModule.cs"
                int* csharp2cuda_temp_5 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
        }
    }
#line 215 "ComplexModule.cs"
    __syncthreads();
#line 216 "ComplexModule.cs"
#line 216 "ComplexModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 217 "ComplexModule.cs"
        return;
    }
#line 219 "ComplexModule.cs"
    unsigned long long csharp2cuda_temp_12 = (output)->data_pointer;
#line 219 "ComplexModule.cs"
    MathBlockComplexValue* result = ((MathBlockComplexValue*)(csharp2cuda_temp_12));
#line 221 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_13;
#line 221 "ComplexModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 221 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(nullptr));
    }
    else
    {
#line 221 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 221 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(csharp2cuda_temp_14));
    }
#line 220 "ComplexModule.cs"
    const MathBlockComplexValue* complex_first = csharp2cuda_temp_13;
#line 223 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_15;
#line 223 "ComplexModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 223 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(nullptr));
    }
    else
    {
#line 223 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 223 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(csharp2cuda_temp_16));
    }
#line 222 "ComplexModule.cs"
    const MathBlockComplexValue* complex_second = csharp2cuda_temp_15;
#line 225 "ComplexModule.cs"
    if (((opcode) <= (13)))
#line 226 "ComplexModule.cs"
    {
#line 227 "ComplexModule.cs"
        if (((thread) != (0)))
        {
#line 228 "ComplexModule.cs"
            return;
        }
#line 229 "ComplexModule.cs"
        MathBlockComplexValue value = mathblocks_complex_make(0.0, 0.0);
#line 230 "ComplexModule.cs"
        switch (opcode)
        {
#line 232 "ComplexModule.cs"
            case 0:
#line 233 "ComplexModule.cs"
#line 233 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_17 = &(value);
#line 233 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_18 = (complex_first)[0];
#line 233 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_19 = (complex_second)[0];
                (*(csharp2cuda_temp_17) = mathblocks_complex_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
#line 234 "ComplexModule.cs"
                break;
#line 235 "ComplexModule.cs"
            case 1:
#line 236 "ComplexModule.cs"
#line 236 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_20 = &(value);
#line 236 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_21 = (complex_first)[0];
                (*(csharp2cuda_temp_20) = mathblocks_complex_conjugate(csharp2cuda_temp_21));
#line 237 "ComplexModule.cs"
                break;
#line 238 "ComplexModule.cs"
            case 2:
#line 239 "ComplexModule.cs"
#line 239 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_22 = &(value);
#line 239 "ComplexModule.cs"
                double csharp2cuda_temp_23 = (first)->scalar_value;
#line 239 "ComplexModule.cs"
                double csharp2cuda_temp_24 = (second)->scalar_value;
                (*(csharp2cuda_temp_22) = mathblocks_complex_make(csharp2cuda_temp_23, csharp2cuda_temp_24));
#line 240 "ComplexModule.cs"
                break;
#line 241 "ComplexModule.cs"
            case 3:
#line 242 "ComplexModule.cs"
#line 242 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_25 = &(value);
#line 242 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_26 = (complex_first)[0];
#line 242 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_27 = (complex_second)[0];
                (*(csharp2cuda_temp_25) = mathblocks_complex_divide(csharp2cuda_temp_26, csharp2cuda_temp_27));
#line 243 "ComplexModule.cs"
                break;
#line 244 "ComplexModule.cs"
            case 4:
#line 245 "ComplexModule.cs"
#line 245 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_28 = &(value);
#line 245 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_29 = (complex_first)[0];
                (*(csharp2cuda_temp_28) = mathblocks_complex_exponential(csharp2cuda_temp_29));
#line 246 "ComplexModule.cs"
                break;
#line 247 "ComplexModule.cs"
            case 5:
#line 248 "ComplexModule.cs"
#line 248 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_30 = &(value);
#line 248 "ComplexModule.cs"
                double csharp2cuda_temp_31 = (first)->scalar_value;
#line 248 "ComplexModule.cs"
                double csharp2cuda_temp_32 = (second)->scalar_value;
                (*(csharp2cuda_temp_30) = mathblocks_complex_from_polar(csharp2cuda_temp_31, csharp2cuda_temp_32));
#line 249 "ComplexModule.cs"
                break;
#line 250 "ComplexModule.cs"
            case 6:
#line 251 "ComplexModule.cs"
#line 251 "ComplexModule.cs"
                double* csharp2cuda_temp_33 = &((output)->scalar_value);
#line 251 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_34 = (complex_first)[0];
                (*(csharp2cuda_temp_33) = mathblocks_complex_magnitude(csharp2cuda_temp_34));
#line 252 "ComplexModule.cs"
#line 252 "ComplexModule.cs"
                double csharp2cuda_temp_35 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_35))))
                {
#line 252 "ComplexModule.cs"
#line 252 "ComplexModule.cs"
                    int* csharp2cuda_temp_36 = &((output)->valid);
                    (*(csharp2cuda_temp_36) = 0);
                }
#line 253 "ComplexModule.cs"
#line 253 "ComplexModule.cs"
                int* csharp2cuda_temp_37 = &((output)->count);
                (*(csharp2cuda_temp_37) = 0);
#line 254 "ComplexModule.cs"
                return;
#line 255 "ComplexModule.cs"
            case 7:
#line 256 "ComplexModule.cs"
#line 256 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_38 = &(value);
#line 256 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_39 = (complex_first)[0];
#line 256 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_40 = (complex_second)[0];
                (*(csharp2cuda_temp_38) = mathblocks_complex_multiply(csharp2cuda_temp_39, csharp2cuda_temp_40));
#line 257 "ComplexModule.cs"
                break;
#line 258 "ComplexModule.cs"
            case 8:
#line 259 "ComplexModule.cs"
#line 259 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_41 = &(value);
#line 259 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_42 = (complex_first)[0];
                (*(csharp2cuda_temp_41) = mathblocks_complex_logarithm(csharp2cuda_temp_42));
#line 260 "ComplexModule.cs"
                break;
#line 261 "ComplexModule.cs"
            case 9:
#line 262 "ComplexModule.cs"
#line 262 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_43 = &(value);
#line 262 "ComplexModule.cs"
                double csharp2cuda_temp_44 = ((complex_first)[0]).real;
#line 262 "ComplexModule.cs"
                double csharp2cuda_temp_45 = ((complex_first)[0]).imaginary;
                (*(csharp2cuda_temp_43) = mathblocks_complex_make((-(csharp2cuda_temp_44)), (-(csharp2cuda_temp_45))));
#line 263 "ComplexModule.cs"
                break;
#line 264 "ComplexModule.cs"
            case 10:
#line 265 "ComplexModule.cs"
#line 265 "ComplexModule.cs"
                double* csharp2cuda_temp_46 = &((output)->scalar_value);
#line 265 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_47 = (complex_first)[0];
                (*(csharp2cuda_temp_46) = mathblocks_complex_phase(csharp2cuda_temp_47));
#line 266 "ComplexModule.cs"
#line 266 "ComplexModule.cs"
                int* csharp2cuda_temp_48 = &((output)->count);
                (*(csharp2cuda_temp_48) = 0);
#line 267 "ComplexModule.cs"
                return;
#line 268 "ComplexModule.cs"
            case 11:
#line 269 "ComplexModule.cs"
#line 269 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_49 = &(value);
#line 269 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_50 = (complex_first)[0];
#line 269 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_51 = (complex_second)[0];
                (*(csharp2cuda_temp_49) = mathblocks_complex_power(csharp2cuda_temp_50, csharp2cuda_temp_51));
#line 270 "ComplexModule.cs"
                break;
#line 271 "ComplexModule.cs"
            case 12:
#line 272 "ComplexModule.cs"
#line 272 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_52 = &(value);
#line 272 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_53 = (complex_first)[0];
                (*(csharp2cuda_temp_52) = mathblocks_complex_square_root(csharp2cuda_temp_53));
#line 273 "ComplexModule.cs"
                break;
#line 274 "ComplexModule.cs"
            case 13:
#line 275 "ComplexModule.cs"
#line 275 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_54 = &(value);
#line 275 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_55 = (complex_first)[0];
#line 275 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_56 = (complex_second)[0];
                (*(csharp2cuda_temp_54) = mathblocks_complex_subtract(csharp2cuda_temp_55, csharp2cuda_temp_56));
#line 276 "ComplexModule.cs"
                break;
        }
#line 278 "ComplexModule.cs"
#line 278 "ComplexModule.cs"
        int* csharp2cuda_temp_57 = &((output)->rows);
        (*(csharp2cuda_temp_57) = 0);
#line 279 "ComplexModule.cs"
#line 279 "ComplexModule.cs"
        int* csharp2cuda_temp_58 = &((output)->columns);
        (*(csharp2cuda_temp_58) = 0);
#line 280 "ComplexModule.cs"
#line 280 "ComplexModule.cs"
        int* csharp2cuda_temp_59 = &((output)->count);
        (*(csharp2cuda_temp_59) = 1);
#line 282 "ComplexModule.cs"
#line 282 "ComplexModule.cs"
        bool csharp2cuda_temp_60 = mathblocks_result_fits(output, ((long long)(1)));
        if ((!(csharp2cuda_temp_60)))
#line 283 "ComplexModule.cs"
        {
#line 284 "ComplexModule.cs"
#line 284 "ComplexModule.cs"
            int* csharp2cuda_temp_61 = &((output)->valid);
            (*(csharp2cuda_temp_61) = 0);
#line 285 "ComplexModule.cs"
            return;
        }
#line 287 "ComplexModule.cs"
#line 287 "ComplexModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_62 = &((result)[0]);
        (*(csharp2cuda_temp_62) = value);
#line 288 "ComplexModule.cs"
        if ((!(mathblocks_complex_finite(value))))
        {
#line 288 "ComplexModule.cs"
#line 288 "ComplexModule.cs"
            int* csharp2cuda_temp_63 = &((output)->valid);
            (*(csharp2cuda_temp_63) = 0);
        }
#line 289 "ComplexModule.cs"
        return;
    }
#line 292 "ComplexModule.cs"
    if (((opcode) == (14)))
#line 293 "ComplexModule.cs"
    {
#line 294 "ComplexModule.cs"
#line 294 "ComplexModule.cs"
        int csharp2cuda_temp_64 = (first)->count;
#line 294 "ComplexModule.cs"
        bool csharp2cuda_temp_65 = mathblocks_complex_shape(output, csharp2cuda_temp_64);
        if ((!(csharp2cuda_temp_65)))
        {
#line 295 "ComplexModule.cs"
            return;
        }
#line 296 "ComplexModule.cs"
        if (((thread) == (0)))
#line 297 "ComplexModule.cs"
        {
#line 298 "ComplexModule.cs"
#line 298 "ComplexModule.cs"
            int csharp2cuda_temp_66 = (first)->count;
#line 298 "ComplexModule.cs"
            int csharp2cuda_temp_67 = (second)->count;
            if (((csharp2cuda_temp_66) != (csharp2cuda_temp_67)))
            {
#line 298 "ComplexModule.cs"
#line 298 "ComplexModule.cs"
                int* csharp2cuda_temp_68 = &((output)->valid);
                (*(csharp2cuda_temp_68) = 0);
            }
        }
#line 300 "ComplexModule.cs"
        __syncthreads();
#line 301 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_69 = (first)->data_pointer;
#line 301 "ComplexModule.cs"
        const double* real = ((double*)(csharp2cuda_temp_69));
#line 302 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_70 = (second)->data_pointer;
#line 302 "ComplexModule.cs"
        const double* imaginary = ((double*)(csharp2cuda_temp_70));
#line 303 "ComplexModule.cs"
        {
#line 303 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 303 "ComplexModule.cs"
                bool csharp2cuda_temp_73 = (output)->valid;
#line 303 "ComplexModule.cs"
                bool csharp2cuda_temp_74;
#line 303 "ComplexModule.cs"
                if (csharp2cuda_temp_73)
                {
#line 303 "ComplexModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 303 "ComplexModule.cs"
                    csharp2cuda_temp_74 = ((index) < (csharp2cuda_temp_75));
                }
                else
                {
#line 303 "ComplexModule.cs"
                    csharp2cuda_temp_74 = false;
                }
                if (!(csharp2cuda_temp_74))
                    break;
#line 304 "ComplexModule.cs"
#line 304 "ComplexModule.cs"
                MathBlockComplexValue* csharp2cuda_temp_76 = &((result)[index]);
#line 304 "ComplexModule.cs"
                double csharp2cuda_temp_77 = (real)[index];
#line 304 "ComplexModule.cs"
                double csharp2cuda_temp_78 = (imaginary)[index];
                (*(csharp2cuda_temp_76) = mathblocks_complex_make(csharp2cuda_temp_77, csharp2cuda_temp_78));
#line 303 "ComplexModule.cs"
                int* csharp2cuda_temp_71 = &(index);
#line 303 "ComplexModule.cs"
                int csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
                (*(csharp2cuda_temp_71) = csharp2cuda_i32_add(csharp2cuda_temp_72, blockDim.x));
            }
        }
#line 305 "ComplexModule.cs"
        return;
    }
#line 308 "ComplexModule.cs"
#line 308 "ComplexModule.cs"
    bool csharp2cuda_temp_79;
#line 308 "ComplexModule.cs"
    if (((opcode) >= (15)))
    {
#line 308 "ComplexModule.cs"
        csharp2cuda_temp_79 = ((opcode) <= (17));
    }
    else
    {
#line 308 "ComplexModule.cs"
        csharp2cuda_temp_79 = false;
    }
    if (csharp2cuda_temp_79)
#line 309 "ComplexModule.cs"
    {
#line 310 "ComplexModule.cs"
#line 310 "ComplexModule.cs"
        int csharp2cuda_temp_80 = (first)->count;
#line 310 "ComplexModule.cs"
        bool csharp2cuda_temp_81 = mathblocks_complex_shape(output, csharp2cuda_temp_80);
        if ((!(csharp2cuda_temp_81)))
        {
#line 311 "ComplexModule.cs"
            return;
        }
#line 312 "ComplexModule.cs"
        __syncthreads();
#line 313 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_82 = (output)->data_pointer;
#line 313 "ComplexModule.cs"
        double* projected = ((double*)(csharp2cuda_temp_82));
#line 314 "ComplexModule.cs"
        {
#line 314 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 314 "ComplexModule.cs"
                bool csharp2cuda_temp_85 = (output)->valid;
#line 314 "ComplexModule.cs"
                bool csharp2cuda_temp_86;
#line 314 "ComplexModule.cs"
                if (csharp2cuda_temp_85)
                {
#line 314 "ComplexModule.cs"
                    int csharp2cuda_temp_87 = (first)->count;
#line 314 "ComplexModule.cs"
                    csharp2cuda_temp_86 = ((index) < (csharp2cuda_temp_87));
                }
                else
                {
#line 314 "ComplexModule.cs"
                    csharp2cuda_temp_86 = false;
                }
                if (!(csharp2cuda_temp_86))
                    break;
#line 315 "ComplexModule.cs"
                {
#line 316 "ComplexModule.cs"
                    if (((opcode) == (15)))
                    {
#line 316 "ComplexModule.cs"
#line 316 "ComplexModule.cs"
                        double* csharp2cuda_temp_88 = &((projected)[index]);
#line 316 "ComplexModule.cs"
                        double csharp2cuda_temp_89 = ((complex_first)[index]).imaginary;
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
                    }
                    else
                    {
#line 317 "ComplexModule.cs"
                        if (((opcode) == (16)))
                        {
#line 317 "ComplexModule.cs"
#line 317 "ComplexModule.cs"
                            double* csharp2cuda_temp_90 = &((projected)[index]);
#line 317 "ComplexModule.cs"
                            MathBlockComplexValue csharp2cuda_temp_91 = (complex_first)[index];
                            (*(csharp2cuda_temp_90) = mathblocks_complex_magnitude(csharp2cuda_temp_91));
                        }
                        else
                        {
#line 318 "ComplexModule.cs"
#line 318 "ComplexModule.cs"
                            double* csharp2cuda_temp_92 = &((projected)[index]);
#line 318 "ComplexModule.cs"
                            double csharp2cuda_temp_93 = ((complex_first)[index]).real;
                            (*(csharp2cuda_temp_92) = csharp2cuda_temp_93);
                        }
                    }
#line 319 "ComplexModule.cs"
#line 319 "ComplexModule.cs"
                    double csharp2cuda_temp_94 = (projected)[index];
                    if ((!(isfinite(csharp2cuda_temp_94))))
                    {
#line 319 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 314 "ComplexModule.cs"
                int* csharp2cuda_temp_83 = &(index);
#line 314 "ComplexModule.cs"
                int csharp2cuda_temp_84 = *(csharp2cuda_temp_83);
                (*(csharp2cuda_temp_83) = csharp2cuda_i32_add(csharp2cuda_temp_84, blockDim.x));
            }
        }
#line 321 "ComplexModule.cs"
        return;
    }
#line 324 "ComplexModule.cs"
    if (((opcode) == (18)))
#line 325 "ComplexModule.cs"
    {
#line 326 "ComplexModule.cs"
        int count = (first)->count;
#line 327 "ComplexModule.cs"
        long long cells = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 328 "ComplexModule.cs"
        if (((thread) == (0)))
#line 329 "ComplexModule.cs"
        {
#line 330 "ComplexModule.cs"
#line 330 "ComplexModule.cs"
            int* csharp2cuda_temp_95 = &((output)->rows);
            (*(csharp2cuda_temp_95) = count);
#line 331 "ComplexModule.cs"
#line 331 "ComplexModule.cs"
            int* csharp2cuda_temp_96 = &((output)->columns);
            (*(csharp2cuda_temp_96) = count);
#line 332 "ComplexModule.cs"
#line 332 "ComplexModule.cs"
            int* csharp2cuda_temp_97 = &((output)->count);
#line 332 "ComplexModule.cs"
            int csharp2cuda_temp_98;
#line 332 "ComplexModule.cs"
            if (((cells) > (2147483647LL)))
            {
#line 332 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_neg(1);
            }
            else
            {
#line 332 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_from_bits(cells);
            }
            (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
#line 333 "ComplexModule.cs"
#line 333 "ComplexModule.cs"
            bool csharp2cuda_temp_99;
#line 333 "ComplexModule.cs"
            if (!(((count) <= (0))))
            {
#line 333 "ComplexModule.cs"
                int csharp2cuda_temp_100 = (second)->count;
#line 333 "ComplexModule.cs"
                csharp2cuda_temp_99 = ((count) != (csharp2cuda_temp_100));
            }
            else
            {
#line 333 "ComplexModule.cs"
                csharp2cuda_temp_99 = true;
            }
            if (csharp2cuda_temp_99)
            {
#line 334 "ComplexModule.cs"
#line 334 "ComplexModule.cs"
                int* csharp2cuda_temp_101 = &((output)->valid);
                (*(csharp2cuda_temp_101) = 0);
            }
        }
#line 336 "ComplexModule.cs"
#line 336 "ComplexModule.cs"
        bool csharp2cuda_temp_102 = mathblocks_result_fits(output, cells);
        if ((!(csharp2cuda_temp_102)))
#line 337 "ComplexModule.cs"
        {
#line 338 "ComplexModule.cs"
            if (((thread) == (0)))
            {
#line 338 "ComplexModule.cs"
#line 338 "ComplexModule.cs"
                int* csharp2cuda_temp_103 = &((output)->valid);
                (*(csharp2cuda_temp_103) = 0);
            }
#line 339 "ComplexModule.cs"
            return;
        }
#line 342 "ComplexModule.cs"
        __syncthreads();
#line 343 "ComplexModule.cs"
        {
#line 343 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 343 "ComplexModule.cs"
                bool csharp2cuda_temp_106 = (output)->valid;
#line 343 "ComplexModule.cs"
                bool csharp2cuda_temp_107;
#line 343 "ComplexModule.cs"
                if (csharp2cuda_temp_106)
                {
#line 343 "ComplexModule.cs"
                    csharp2cuda_temp_107 = ((index) < (count));
                }
                else
                {
#line 343 "ComplexModule.cs"
                    csharp2cuda_temp_107 = false;
                }
                if (!(csharp2cuda_temp_107))
                    break;
#line 344 "ComplexModule.cs"
                {
#line 345 "ComplexModule.cs"
#line 345 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_108 = (complex_first)[index];
#line 345 "ComplexModule.cs"
                    bool csharp2cuda_temp_109;
#line 345 "ComplexModule.cs"
                    if (!(((mathblocks_complex_magnitude(csharp2cuda_temp_108)) >= (1.0))))
                    {
#line 346 "ComplexModule.cs"
                        MathBlockComplexValue csharp2cuda_temp_110 = (complex_second)[index];
#line 345 "ComplexModule.cs"
                        csharp2cuda_temp_109 = ((mathblocks_complex_magnitude(csharp2cuda_temp_110)) > (1.0));
                    }
                    else
                    {
#line 345 "ComplexModule.cs"
                        csharp2cuda_temp_109 = true;
                    }
                    if (csharp2cuda_temp_109)
#line 347 "ComplexModule.cs"
                    {
#line 348 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 343 "ComplexModule.cs"
                int* csharp2cuda_temp_104 = &(index);
#line 343 "ComplexModule.cs"
                int csharp2cuda_temp_105 = *(csharp2cuda_temp_104);
                (*(csharp2cuda_temp_104) = csharp2cuda_i32_add(csharp2cuda_temp_105, blockDim.x));
            }
        }
#line 351 "ComplexModule.cs"
        __syncthreads();
#line 352 "ComplexModule.cs"
        {
#line 352 "ComplexModule.cs"
            int flat = thread;
            while (true)
            {
#line 352 "ComplexModule.cs"
                bool csharp2cuda_temp_113 = (output)->valid;
#line 352 "ComplexModule.cs"
                bool csharp2cuda_temp_114;
#line 352 "ComplexModule.cs"
                if (csharp2cuda_temp_113)
                {
#line 352 "ComplexModule.cs"
                    csharp2cuda_temp_114 = ((flat) < (csharp2cuda_i32_mul(count, count)));
                }
                else
                {
#line 352 "ComplexModule.cs"
                    csharp2cuda_temp_114 = false;
                }
                if (!(csharp2cuda_temp_114))
                    break;
#line 353 "ComplexModule.cs"
                {
#line 354 "ComplexModule.cs"
                    int row = csharp2cuda_i32_div(flat, count);
#line 355 "ComplexModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, count));
#line 356 "ComplexModule.cs"
                    MathBlockComplexValue one = mathblocks_complex_make(1.0, 0.0);
#line 360 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_115 = (complex_second)[row];
#line 361 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_116 = (complex_second)[column];
#line 357 "ComplexModule.cs"
                    MathBlockComplexValue numerator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_115, mathblocks_complex_conjugate(csharp2cuda_temp_116)));
#line 365 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_117 = (complex_first)[row];
#line 366 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_118 = (complex_first)[column];
#line 362 "ComplexModule.cs"
                    MathBlockComplexValue denominator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_117, mathblocks_complex_conjugate(csharp2cuda_temp_118)));
#line 367 "ComplexModule.cs"
#line 367 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_119 = &((result)[flat]);
                    (*(csharp2cuda_temp_119) = mathblocks_complex_divide(numerator, denominator));
#line 368 "ComplexModule.cs"
#line 368 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_120 = (result)[flat];
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_120))))
                    {
#line 368 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 352 "ComplexModule.cs"
                int* csharp2cuda_temp_111 = &(flat);
#line 352 "ComplexModule.cs"
                int csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
                (*(csharp2cuda_temp_111) = csharp2cuda_i32_add(csharp2cuda_temp_112, blockDim.x));
            }
        }
#line 370 "ComplexModule.cs"
        return;
    }
#line 373 "ComplexModule.cs"
    if (((opcode) == (19)))
#line 374 "ComplexModule.cs"
    {
#line 375 "ComplexModule.cs"
#line 375 "ComplexModule.cs"
        int csharp2cuda_temp_121 = (first)->count;
#line 375 "ComplexModule.cs"
        bool csharp2cuda_temp_122 = mathblocks_complex_shape(output, csharp2cuda_temp_121);
        if ((!(csharp2cuda_temp_122)))
        {
#line 376 "ComplexModule.cs"
            return;
        }
#line 377 "ComplexModule.cs"
        if (((thread) == (0)))
#line 378 "ComplexModule.cs"
        {
#line 379 "ComplexModule.cs"
#line 379 "ComplexModule.cs"
            int csharp2cuda_temp_123 = (first)->count;
            if (((csharp2cuda_temp_123) <= (0)))
            {
#line 379 "ComplexModule.cs"
#line 379 "ComplexModule.cs"
                int* csharp2cuda_temp_124 = &((output)->valid);
                (*(csharp2cuda_temp_124) = 0);
            }
        }
#line 381 "ComplexModule.cs"
        __syncthreads();
#line 382 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_125 = (first)->data_pointer;
#line 382 "ComplexModule.cs"
        const double* source = ((double*)(csharp2cuda_temp_125));
#line 383 "ComplexModule.cs"
        {
#line 383 "ComplexModule.cs"
            int frequency = thread;
            while (true)
            {
#line 383 "ComplexModule.cs"
                bool csharp2cuda_temp_128 = (output)->valid;
#line 383 "ComplexModule.cs"
                bool csharp2cuda_temp_129;
#line 383 "ComplexModule.cs"
                if (csharp2cuda_temp_128)
                {
#line 383 "ComplexModule.cs"
                    int csharp2cuda_temp_130 = (first)->count;
#line 383 "ComplexModule.cs"
                    csharp2cuda_temp_129 = ((frequency) < (csharp2cuda_temp_130));
                }
                else
                {
#line 383 "ComplexModule.cs"
                    csharp2cuda_temp_129 = false;
                }
                if (!(csharp2cuda_temp_129))
                    break;
#line 384 "ComplexModule.cs"
                {
#line 385 "ComplexModule.cs"
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0, 0.0);
#line 386 "ComplexModule.cs"
                    {
#line 386 "ComplexModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 386 "ComplexModule.cs"
                            int csharp2cuda_temp_132 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_132))))
                                break;
#line 387 "ComplexModule.cs"
                            {
#line 389 "ComplexModule.cs"
                                int csharp2cuda_temp_133 = (first)->count;
#line 388 "ComplexModule.cs"
                                double angle = __ddiv_rn(__dmul_rn(__dmul_rn(__dmul_rn((-(2.0)), 3.141592653589793), ((double)(frequency))), ((double)(index))), ((double)(csharp2cuda_temp_133)));
#line 390 "ComplexModule.cs"
#line 390 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_134 = &(sum);
#line 393 "ComplexModule.cs"
                                double csharp2cuda_temp_135 = (source)[index];
                                (*(csharp2cuda_temp_134) = mathblocks_complex_add(sum, mathblocks_complex_multiply(mathblocks_complex_make(csharp2cuda_temp_135, 0.0), mathblocks_complex_from_polar(1.0, angle))));
                            }
#line 386 "ComplexModule.cs"
                            int* csharp2cuda_temp_131 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_131));
                        }
                    }
#line 396 "ComplexModule.cs"
#line 396 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_136 = &((result)[frequency]);
                    (*(csharp2cuda_temp_136) = sum);
#line 397 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(sum))))
                    {
#line 397 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 383 "ComplexModule.cs"
                int* csharp2cuda_temp_126 = &(frequency);
#line 383 "ComplexModule.cs"
                int csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
                (*(csharp2cuda_temp_126) = csharp2cuda_i32_add(csharp2cuda_temp_127, blockDim.x));
            }
        }
#line 399 "ComplexModule.cs"
        return;
    }
#line 402 "ComplexModule.cs"
    if (((opcode) == (20)))
#line 403 "ComplexModule.cs"
    {
#line 404 "ComplexModule.cs"
#line 404 "ComplexModule.cs"
        int csharp2cuda_temp_137 = (first)->count;
#line 404 "ComplexModule.cs"
        bool csharp2cuda_temp_138 = mathblocks_complex_shape(output, csharp2cuda_temp_137);
        if ((!(csharp2cuda_temp_138)))
        {
#line 405 "ComplexModule.cs"
            return;
        }
#line 406 "ComplexModule.cs"
        if (((thread) == (0)))
#line 407 "ComplexModule.cs"
        {
#line 408 "ComplexModule.cs"
#line 408 "ComplexModule.cs"
            int csharp2cuda_temp_139 = (first)->count;
            if (((csharp2cuda_temp_139) <= (0)))
            {
#line 408 "ComplexModule.cs"
#line 408 "ComplexModule.cs"
                int* csharp2cuda_temp_140 = &((output)->valid);
                (*(csharp2cuda_temp_140) = 0);
            }
        }
#line 410 "ComplexModule.cs"
        __syncthreads();
#line 411 "ComplexModule.cs"
        {
#line 411 "ComplexModule.cs"
            int index = thread;
            while (true)
            {
#line 411 "ComplexModule.cs"
                bool csharp2cuda_temp_143 = (output)->valid;
#line 411 "ComplexModule.cs"
                bool csharp2cuda_temp_144;
#line 411 "ComplexModule.cs"
                if (csharp2cuda_temp_143)
                {
#line 411 "ComplexModule.cs"
                    int csharp2cuda_temp_145 = (first)->count;
#line 411 "ComplexModule.cs"
                    csharp2cuda_temp_144 = ((index) < (csharp2cuda_temp_145));
                }
                else
                {
#line 411 "ComplexModule.cs"
                    csharp2cuda_temp_144 = false;
                }
                if (!(csharp2cuda_temp_144))
                    break;
#line 412 "ComplexModule.cs"
                {
#line 413 "ComplexModule.cs"
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0, 0.0);
#line 414 "ComplexModule.cs"
                    {
#line 414 "ComplexModule.cs"
                        int frequency = 0;
                        while (true)
                        {
#line 414 "ComplexModule.cs"
                            int csharp2cuda_temp_147 = (first)->count;
                            if (!(((frequency) < (csharp2cuda_temp_147))))
                                break;
#line 415 "ComplexModule.cs"
                            {
#line 417 "ComplexModule.cs"
                                int csharp2cuda_temp_148 = (first)->count;
#line 416 "ComplexModule.cs"
                                double angle = __ddiv_rn(__dmul_rn(__dmul_rn(__dmul_rn(2.0, 3.141592653589793), ((double)(frequency))), ((double)(index))), ((double)(csharp2cuda_temp_148)));
#line 418 "ComplexModule.cs"
#line 418 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_149 = &(sum);
#line 421 "ComplexModule.cs"
                                MathBlockComplexValue csharp2cuda_temp_150 = (complex_first)[frequency];
                                (*(csharp2cuda_temp_149) = mathblocks_complex_add(sum, mathblocks_complex_multiply(csharp2cuda_temp_150, mathblocks_complex_from_polar(1.0, angle))));
                            }
#line 414 "ComplexModule.cs"
                            int* csharp2cuda_temp_146 = &(frequency);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
                        }
                    }
#line 424 "ComplexModule.cs"
#line 424 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_151 = &((result)[index]);
#line 426 "ComplexModule.cs"
                    int csharp2cuda_temp_152 = (first)->count;
                    (*(csharp2cuda_temp_151) = mathblocks_complex_divide(sum, mathblocks_complex_make(((double)(csharp2cuda_temp_152)), 0.0)));
#line 427 "ComplexModule.cs"
#line 427 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_153 = (result)[index];
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_153))))
                    {
#line 427 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 411 "ComplexModule.cs"
                int* csharp2cuda_temp_141 = &(index);
#line 411 "ComplexModule.cs"
                int csharp2cuda_temp_142 = *(csharp2cuda_temp_141);
                (*(csharp2cuda_temp_141) = csharp2cuda_i32_add(csharp2cuda_temp_142, blockDim.x));
            }
        }
    }
}

#line 88 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 92 "ComplexModule.cs"
{
#line 93 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (right).real;
#line 93 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (right).real;
#line 93 "ComplexModule.cs"
    double csharp2cuda_temp_2 = (right).imaginary;
#line 93 "ComplexModule.cs"
    double csharp2cuda_temp_3 = (right).imaginary;
#line 93 "ComplexModule.cs"
    double denominator = __dadd_rn(__dmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __dmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 95 "ComplexModule.cs"
    if ((!(isfinite(denominator))))
    {
#line 96 "ComplexModule.cs"
        return mathblocks_complex_make(mathblocks_quiet_nan(), mathblocks_quiet_nan());
    }
#line 97 "ComplexModule.cs"
#line 98 "ComplexModule.cs"
    double csharp2cuda_temp_4 = (left).real;
#line 98 "ComplexModule.cs"
    double csharp2cuda_temp_5 = (right).real;
#line 98 "ComplexModule.cs"
    double csharp2cuda_temp_6 = (left).imaginary;
#line 98 "ComplexModule.cs"
    double csharp2cuda_temp_7 = (right).imaginary;
#line 98 "ComplexModule.cs"
    double csharp2cuda_temp_8 = __ddiv_rn(__dadd_rn(__dmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __dmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), denominator);
#line 99 "ComplexModule.cs"
    double csharp2cuda_temp_9 = (left).imaginary;
#line 99 "ComplexModule.cs"
    double csharp2cuda_temp_10 = (right).real;
#line 99 "ComplexModule.cs"
    double csharp2cuda_temp_11 = (left).real;
#line 99 "ComplexModule.cs"
    double csharp2cuda_temp_12 = (right).imaginary;
#line 99 "ComplexModule.cs"
    double csharp2cuda_temp_13 = __ddiv_rn(__dsub_rn(__dmul_rn(csharp2cuda_temp_9, csharp2cuda_temp_10), __dmul_rn(csharp2cuda_temp_11, csharp2cuda_temp_12)), denominator);
    return mathblocks_complex_make(csharp2cuda_temp_8, csharp2cuda_temp_13);
}

#line 131 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value)
#line 133 "ComplexModule.cs"
{
#line 134 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 134 "ComplexModule.cs"
    double scale = mathblocks_exponential(csharp2cuda_temp_0);
#line 135 "ComplexModule.cs"
#line 136 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (value).imaginary;
#line 137 "ComplexModule.cs"
    double csharp2cuda_temp_2 = (value).imaginary;
    return mathblocks_complex_make(__dmul_rn(scale, mathblocks_cosine(csharp2cuda_temp_1)), __dmul_rn(scale, mathblocks_sine(csharp2cuda_temp_2)));
}

#line 176 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value)
#line 178 "ComplexModule.cs"
{
#line 179 "ComplexModule.cs"
#line 179 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 179 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 179 "ComplexModule.cs"
    if (isfinite(csharp2cuda_temp_0))
    {
#line 179 "ComplexModule.cs"
        double csharp2cuda_temp_2 = (value).imaginary;
#line 179 "ComplexModule.cs"
        csharp2cuda_temp_1 = isfinite(csharp2cuda_temp_2);
    }
    else
    {
#line 179 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 168 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(double magnitude, double phase)
#line 170 "ComplexModule.cs"
{
#line 171 "ComplexModule.cs"
    return mathblocks_complex_make(__dmul_rn(magnitude, mathblocks_cosine(phase)), __dmul_rn(magnitude, mathblocks_sine(phase)));
}

#line 140 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value)
#line 142 "ComplexModule.cs"
{
#line 143 "ComplexModule.cs"
    return mathblocks_complex_make(mathblocks_natural_logarithm(mathblocks_complex_magnitude(value)), mathblocks_complex_phase(value));
}

#line 108 "ComplexModule.cs"
__device__ double mathblocks_complex_magnitude(MathBlockComplexValue value)
#line 110 "ComplexModule.cs"
{
#line 111 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 111 "ComplexModule.cs"
    double real = fabs(csharp2cuda_temp_0);
#line 112 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (value).imaginary;
#line 112 "ComplexModule.cs"
    double imaginary = fabs(csharp2cuda_temp_1);
#line 113 "ComplexModule.cs"
    if (((real) < (imaginary)))
#line 114 "ComplexModule.cs"
    {
#line 115 "ComplexModule.cs"
        double temporary = real;
#line 116 "ComplexModule.cs"
#line 116 "ComplexModule.cs"
        double* csharp2cuda_temp_2 = &(real);
        (*(csharp2cuda_temp_2) = imaginary);
#line 117 "ComplexModule.cs"
#line 117 "ComplexModule.cs"
        double* csharp2cuda_temp_3 = &(imaginary);
        (*(csharp2cuda_temp_3) = temporary);
    }
#line 119 "ComplexModule.cs"
    if (((real) == (0.0)))
    {
#line 120 "ComplexModule.cs"
        return 0.0;
    }
#line 121 "ComplexModule.cs"
    double ratio = __ddiv_rn(imaginary, real);
#line 122 "ComplexModule.cs"
    return __dmul_rn(real, mathblocks_square_root(__dadd_rn(1.0, __dmul_rn(ratio, ratio))));
}

#line 53 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(double real, double imaginary)
#line 55 "ComplexModule.cs"
{
#line 56 "ComplexModule.cs"
    MathBlockComplexValue result;
#line 57 "ComplexModule.cs"
#line 57 "ComplexModule.cs"
    double* csharp2cuda_temp_0 = &((result).real);
    (*(csharp2cuda_temp_0) = real);
#line 58 "ComplexModule.cs"
#line 58 "ComplexModule.cs"
    double* csharp2cuda_temp_1 = &((result).imaginary);
    (*(csharp2cuda_temp_1) = imaginary);
#line 59 "ComplexModule.cs"
    return result;
}

#line 78 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 82 "ComplexModule.cs"
{
#line 83 "ComplexModule.cs"
#line 84 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (left).real;
#line 84 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (right).real;
#line 84 "ComplexModule.cs"
    double csharp2cuda_temp_2 = (left).imaginary;
#line 84 "ComplexModule.cs"
    double csharp2cuda_temp_3 = (right).imaginary;
#line 85 "ComplexModule.cs"
    double csharp2cuda_temp_4 = (left).real;
#line 85 "ComplexModule.cs"
    double csharp2cuda_temp_5 = (right).imaginary;
#line 85 "ComplexModule.cs"
    double csharp2cuda_temp_6 = (left).imaginary;
#line 85 "ComplexModule.cs"
    double csharp2cuda_temp_7 = (right).real;
    return mathblocks_complex_make(__dsub_rn(__dmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __dmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __dadd_rn(__dmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __dmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)));
}

#line 125 "ComplexModule.cs"
__device__ double mathblocks_complex_phase(MathBlockComplexValue value)
#line 127 "ComplexModule.cs"
{
#line 128 "ComplexModule.cs"
#line 128 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).imaginary;
#line 128 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (value).real;
    return mathblocks_arc_tangent_2(csharp2cuda_temp_0, csharp2cuda_temp_1);
}

#line 159 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent)
#line 163 "ComplexModule.cs"
{
#line 164 "ComplexModule.cs"
    return mathblocks_complex_exponential(mathblocks_complex_multiply(exponent, mathblocks_complex_logarithm(value)));
}

#line 182 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count)
#line 184 "ComplexModule.cs"
{
#line 185 "ComplexModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 186 "ComplexModule.cs"
    if (((threadIdx.x) == (0)))
#line 187 "ComplexModule.cs"
    {
#line 188 "ComplexModule.cs"
#line 188 "ComplexModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 189 "ComplexModule.cs"
#line 189 "ComplexModule.cs"
        int* csharp2cuda_temp_1 = &((output)->columns);
        (*(csharp2cuda_temp_1) = 0);
#line 190 "ComplexModule.cs"
#line 190 "ComplexModule.cs"
        int* csharp2cuda_temp_2 = &((output)->count);
        (*(csharp2cuda_temp_2) = count);
#line 191 "ComplexModule.cs"
        if ((!(fits)))
        {
#line 192 "ComplexModule.cs"
#line 192 "ComplexModule.cs"
            int* csharp2cuda_temp_3 = &((output)->valid);
            (*(csharp2cuda_temp_3) = 0);
        }
    }
#line 194 "ComplexModule.cs"
    return fits;
}

#line 148 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value)
#line 150 "ComplexModule.cs"
{
#line 151 "ComplexModule.cs"
#line 151 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 151 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 151 "ComplexModule.cs"
    if (((csharp2cuda_temp_0) == (0.0)))
    {
#line 151 "ComplexModule.cs"
        double csharp2cuda_temp_2 = (value).imaginary;
#line 151 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0));
    }
    else
    {
#line 151 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 152 "ComplexModule.cs"
#line 152 "ComplexModule.cs"
        double csharp2cuda_temp_3 = (value).imaginary;
        return mathblocks_complex_make(0.0, csharp2cuda_temp_3);
    }
#line 153 "ComplexModule.cs"
    double magnitude = mathblocks_complex_magnitude(value);
#line 154 "ComplexModule.cs"
#line 155 "ComplexModule.cs"
    double csharp2cuda_temp_4 = (value).real;
#line 155 "ComplexModule.cs"
    double csharp2cuda_temp_5 = __ddiv_rn(__dadd_rn(magnitude, csharp2cuda_temp_4), 2.0);
#line 156 "ComplexModule.cs"
    double csharp2cuda_temp_6 = (value).real;
#line 156 "ComplexModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(__dsub_rn(magnitude, csharp2cuda_temp_6), 2.0);
#line 156 "ComplexModule.cs"
    double csharp2cuda_temp_8 = (value).imaginary;
    return mathblocks_complex_make(mathblocks_square_root(csharp2cuda_temp_5), copysign(mathblocks_square_root(csharp2cuda_temp_7), csharp2cuda_temp_8));
}

#line 70 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 74 "ComplexModule.cs"
{
#line 75 "ComplexModule.cs"
#line 75 "ComplexModule.cs"
    double csharp2cuda_temp_0 = (left).real;
#line 75 "ComplexModule.cs"
    double csharp2cuda_temp_1 = (right).real;
#line 75 "ComplexModule.cs"
    double csharp2cuda_temp_2 = (left).imaginary;
#line 75 "ComplexModule.cs"
    double csharp2cuda_temp_3 = (right).imaginary;
    return mathblocks_complex_make(__dsub_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
}