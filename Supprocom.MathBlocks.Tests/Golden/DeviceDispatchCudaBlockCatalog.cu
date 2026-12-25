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

#line 331 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_advanced(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 77 "DeviceDispatchModule.cs"
__device__ void mathblocks_clear_reserved(MathBlockSlot* output);

#line 237 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_complex(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 84 "DeviceDispatchModule.cs"
__device__ MathBlockSlot** mathblocks_dispatch_inputs(
    const MathBlockSlot* const* inputs);

#line 405 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_elementwise(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 305 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_geometry(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 318 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_graph(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 94 "DeviceDispatchModule.cs"
__device__ bool mathblocks_is_boolean_input(int family, int opcode, int index);

#line 250 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_matrix(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 141 "DeviceDispatchModule.cs"
__device__ void mathblocks_operation_dispatch(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 263 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_probability(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 188 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_scalar(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 109 "DeviceDispatchModule.cs"
__device__ bool mathblocks_scalar_inputs_finite(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 276 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_sequence_path(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 292 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_statistics(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 344 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_transport(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 201 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 216 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector_split(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int phase);

#line 360 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity);

#line 384 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window_head(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity);

#line 331 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_advanced(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 337 "DeviceDispatchModule.cs"
{
#line 338 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 339 "DeviceDispatchModule.cs"
#line 339 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(0, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 340 "DeviceDispatchModule.cs"
        return;
    }
#line 341 "DeviceDispatchModule.cs"
#line 341 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_advanced_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 77 "DeviceDispatchModule.cs"
__device__ void mathblocks_clear_reserved(MathBlockSlot* output)
#line 79 "DeviceDispatchModule.cs"
{
#line 80 "DeviceDispatchModule.cs"
    if (((threadIdx.x) == (0)))
    {
#line 81 "DeviceDispatchModule.cs"
#line 81 "DeviceDispatchModule.cs"
        int* csharp2cuda_temp_0 = &((output)->reserved);
        (*(csharp2cuda_temp_0) = 0);
    }
}

#line 237 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_complex(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 243 "DeviceDispatchModule.cs"
{
#line 244 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 245 "DeviceDispatchModule.cs"
#line 245 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(1, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 246 "DeviceDispatchModule.cs"
        return;
    }
#line 247 "DeviceDispatchModule.cs"
#line 247 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_complex_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 84 "DeviceDispatchModule.cs"
__device__ MathBlockSlot** mathblocks_dispatch_inputs(
    const MathBlockSlot* const* inputs)
#line 87 "DeviceDispatchModule.cs"
{
#line 91 "DeviceDispatchModule.cs"
    return ((MathBlockSlot**)(((unsigned long long)(inputs))));
}

#line 405 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_elementwise(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 411 "DeviceDispatchModule.cs"
{
#line 412 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 413 "DeviceDispatchModule.cs"
#line 413 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(12, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 414 "DeviceDispatchModule.cs"
        return;
    }
#line 415 "DeviceDispatchModule.cs"
#line 417 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_elementwise_run(opcode, csharp2cuda_temp_1, input_count, output, csharp2cuda_i32_add(csharp2cuda_i32_mul(blockIdx.x, blockDim.x), threadIdx.x), csharp2cuda_i32_mul(gridDim.x, blockDim.x));
}

#line 305 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_geometry(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 311 "DeviceDispatchModule.cs"
{
#line 312 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 313 "DeviceDispatchModule.cs"
#line 313 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(2, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 314 "DeviceDispatchModule.cs"
        return;
    }
#line 315 "DeviceDispatchModule.cs"
#line 315 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_geometry_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 318 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_graph(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 324 "DeviceDispatchModule.cs"
{
#line 325 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 326 "DeviceDispatchModule.cs"
#line 326 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(3, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 327 "DeviceDispatchModule.cs"
        return;
    }
#line 328 "DeviceDispatchModule.cs"
#line 328 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_graph_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 94 "DeviceDispatchModule.cs"
__device__ bool mathblocks_is_boolean_input(int family, int opcode, int index)
#line 96 "DeviceDispatchModule.cs"
{
#line 97 "DeviceDispatchModule.cs"
    if (((family) == (6)))
    {
#line 98 "DeviceDispatchModule.cs"
#line 98 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_0;
#line 98 "DeviceDispatchModule.cs"
        if (((opcode) >= (50)))
        {
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_0 = ((opcode) <= (52));
        }
        else
        {
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_0 = false;
        }
#line 98 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_1;
#line 98 "DeviceDispatchModule.cs"
        if (csharp2cuda_temp_0)
        {
#line 98 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_2;
#line 98 "DeviceDispatchModule.cs"
            if (!(((index) == (0))))
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_2 = ((index) == (1));
            }
            else
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_2 = true;
            }
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
        }
        else
        {
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 98 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_3;
#line 98 "DeviceDispatchModule.cs"
        if (!(csharp2cuda_temp_1))
        {
#line 98 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_4;
#line 98 "DeviceDispatchModule.cs"
            if (!(((opcode) == (53))))
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_4 = ((opcode) == (54));
            }
            else
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_4 = true;
            }
#line 98 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_5;
#line 98 "DeviceDispatchModule.cs"
            if (csharp2cuda_temp_4)
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_5 = ((index) == (0));
            }
            else
            {
#line 98 "DeviceDispatchModule.cs"
                csharp2cuda_temp_5 = false;
            }
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_3 = csharp2cuda_temp_5;
        }
        else
        {
#line 98 "DeviceDispatchModule.cs"
            csharp2cuda_temp_3 = true;
        }
        return csharp2cuda_temp_3;
    }
#line 99 "DeviceDispatchModule.cs"
    if (((family) == (7)))
    {
#line 100 "DeviceDispatchModule.cs"
#line 100 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_6;
#line 100 "DeviceDispatchModule.cs"
        if (((opcode) == (15)))
        {
#line 100 "DeviceDispatchModule.cs"
            csharp2cuda_temp_6 = ((index) == (2));
        }
        else
        {
#line 100 "DeviceDispatchModule.cs"
            csharp2cuda_temp_6 = false;
        }
        return csharp2cuda_temp_6;
    }
#line 101 "DeviceDispatchModule.cs"
    if (((family) == (11)))
    {
#line 102 "DeviceDispatchModule.cs"
#line 102 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_7;
#line 102 "DeviceDispatchModule.cs"
        if (!(((opcode) == (68))))
        {
#line 102 "DeviceDispatchModule.cs"
            csharp2cuda_temp_7 = ((opcode) == (69));
        }
        else
        {
#line 102 "DeviceDispatchModule.cs"
            csharp2cuda_temp_7 = true;
        }
#line 102 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_8;
#line 102 "DeviceDispatchModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 102 "DeviceDispatchModule.cs"
            csharp2cuda_temp_8 = ((index) == (2));
        }
        else
        {
#line 102 "DeviceDispatchModule.cs"
            csharp2cuda_temp_8 = false;
        }
        return csharp2cuda_temp_8;
    }
#line 103 "DeviceDispatchModule.cs"
    return false;
}

#line 250 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_matrix(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 256 "DeviceDispatchModule.cs"
{
#line 257 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 258 "DeviceDispatchModule.cs"
#line 258 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(4, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 259 "DeviceDispatchModule.cs"
        return;
    }
#line 260 "DeviceDispatchModule.cs"
#line 260 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_matrix_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 141 "DeviceDispatchModule.cs"
__device__ void mathblocks_operation_dispatch(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 148 "DeviceDispatchModule.cs"
{
#line 149 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 150 "DeviceDispatchModule.cs"
#line 150 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(family, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
#line 151 "DeviceDispatchModule.cs"
    {
#line 152 "DeviceDispatchModule.cs"
        __syncthreads();
#line 153 "DeviceDispatchModule.cs"
        return;
    }
#line 155 "DeviceDispatchModule.cs"
    MathBlockSlot** dispatchInputs = mathblocks_dispatch_inputs(inputs);
#line 156 "DeviceDispatchModule.cs"
    switch (family)
    {
#line 158 "DeviceDispatchModule.cs"
        case 0:
#line 158 "DeviceDispatchModule.cs"
            mathblocks_advanced_dispatch(opcode, dispatchInputs, input_count, output);
#line 158 "DeviceDispatchModule.cs"
            break;
#line 159 "DeviceDispatchModule.cs"
        case 1:
#line 159 "DeviceDispatchModule.cs"
            mathblocks_complex_dispatch(opcode, dispatchInputs, input_count, output);
#line 159 "DeviceDispatchModule.cs"
            break;
#line 160 "DeviceDispatchModule.cs"
        case 2:
#line 160 "DeviceDispatchModule.cs"
            mathblocks_geometry_dispatch(opcode, dispatchInputs, input_count, output);
#line 160 "DeviceDispatchModule.cs"
            break;
#line 161 "DeviceDispatchModule.cs"
        case 3:
#line 161 "DeviceDispatchModule.cs"
            mathblocks_graph_dispatch(opcode, dispatchInputs, input_count, output);
#line 161 "DeviceDispatchModule.cs"
            break;
#line 162 "DeviceDispatchModule.cs"
        case 4:
#line 162 "DeviceDispatchModule.cs"
            mathblocks_matrix_dispatch(opcode, dispatchInputs, input_count, output);
#line 162 "DeviceDispatchModule.cs"
            break;
#line 163 "DeviceDispatchModule.cs"
        case 5:
#line 163 "DeviceDispatchModule.cs"
            mathblocks_probability_dispatch(opcode, dispatchInputs, input_count, output);
#line 163 "DeviceDispatchModule.cs"
            break;
#line 164 "DeviceDispatchModule.cs"
        case 6:
#line 164 "DeviceDispatchModule.cs"
            mathblocks_scalar_dispatch(opcode, dispatchInputs, input_count, output);
#line 164 "DeviceDispatchModule.cs"
            break;
#line 165 "DeviceDispatchModule.cs"
        case 7:
#line 167 "DeviceDispatchModule.cs"
#line 167 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_1;
#line 167 "DeviceDispatchModule.cs"
            if (!(((opcode) == (5))))
            {
#line 167 "DeviceDispatchModule.cs"
                csharp2cuda_temp_1 = ((opcode) == (7));
            }
            else
            {
#line 167 "DeviceDispatchModule.cs"
                csharp2cuda_temp_1 = true;
            }
            if (csharp2cuda_temp_1)
            {
#line 168 "DeviceDispatchModule.cs"
                mathblocks_window_rolling_dispatch(opcode, dispatchInputs, input_count, output);
            }
            else
            {
#line 170 "DeviceDispatchModule.cs"
                mathblocks_sequence_path_dispatch(opcode, dispatchInputs, input_count, output);
            }
#line 171 "DeviceDispatchModule.cs"
            break;
#line 172 "DeviceDispatchModule.cs"
        case 8:
#line 172 "DeviceDispatchModule.cs"
            mathblocks_statistics_dispatch(opcode, dispatchInputs, input_count, output);
#line 172 "DeviceDispatchModule.cs"
            break;
#line 173 "DeviceDispatchModule.cs"
        case 9:
#line 173 "DeviceDispatchModule.cs"
            mathblocks_transport_dispatch(opcode, dispatchInputs, input_count, output);
#line 173 "DeviceDispatchModule.cs"
            break;
#line 174 "DeviceDispatchModule.cs"
        case 10:
#line 174 "DeviceDispatchModule.cs"
            mathblocks_vector_dispatch(opcode, dispatchInputs, input_count, output);
#line 174 "DeviceDispatchModule.cs"
            break;
#line 175 "DeviceDispatchModule.cs"
        case 11:
#line 175 "DeviceDispatchModule.cs"
            mathblocks_window_dispatch(opcode, dispatchInputs, input_count, output);
#line 175 "DeviceDispatchModule.cs"
            break;
#line 176 "DeviceDispatchModule.cs"
        case 12:
#line 176 "DeviceDispatchModule.cs"
            mathblocks_elementwise_dispatch(opcode, dispatchInputs, input_count, output);
#line 176 "DeviceDispatchModule.cs"
            break;
#line 177 "DeviceDispatchModule.cs"
        default:
#line 178 "DeviceDispatchModule.cs"
            if (((threadIdx.x) == (0)))
#line 179 "DeviceDispatchModule.cs"
            {
#line 180 "DeviceDispatchModule.cs"
#line 180 "DeviceDispatchModule.cs"
                int* csharp2cuda_temp_2 = &((output)->valid);
                (*(csharp2cuda_temp_2) = 0);
#line 181 "DeviceDispatchModule.cs"
#line 181 "DeviceDispatchModule.cs"
                int* csharp2cuda_temp_3 = &((output)->count);
                (*(csharp2cuda_temp_3) = 0);
            }
#line 183 "DeviceDispatchModule.cs"
            break;
    }
#line 185 "DeviceDispatchModule.cs"
    __syncthreads();
}

#line 263 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_probability(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 269 "DeviceDispatchModule.cs"
{
#line 270 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 271 "DeviceDispatchModule.cs"
#line 271 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(5, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 272 "DeviceDispatchModule.cs"
        return;
    }
#line 273 "DeviceDispatchModule.cs"
#line 273 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_probability_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 188 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_scalar(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 194 "DeviceDispatchModule.cs"
{
#line 195 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 196 "DeviceDispatchModule.cs"
#line 196 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(6, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 197 "DeviceDispatchModule.cs"
        return;
    }
#line 198 "DeviceDispatchModule.cs"
#line 198 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_scalar_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 109 "DeviceDispatchModule.cs"
__device__ bool mathblocks_scalar_inputs_finite(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 116 "DeviceDispatchModule.cs"
{
#line 117 "DeviceDispatchModule.cs"
    MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
#line 118 "DeviceDispatchModule.cs"
    bool finite = true;
#line 119 "DeviceDispatchModule.cs"
    {
#line 119 "DeviceDispatchModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (input_count))))
                break;
#line 120 "DeviceDispatchModule.cs"
            {
#line 121 "DeviceDispatchModule.cs"
#line 121 "DeviceDispatchModule.cs"
                MathBlockSlot* csharp2cuda_temp_1 = (slots)[index];
#line 121 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_2;
#line 121 "DeviceDispatchModule.cs"
                if (((((void*)(csharp2cuda_temp_1))) != (((void*)(nullptr)))))
                {
#line 122 "DeviceDispatchModule.cs"
                    MathBlockSlot* csharp2cuda_temp_3 = (slots)[index];
#line 122 "DeviceDispatchModule.cs"
                    int csharp2cuda_temp_4 = (csharp2cuda_temp_3)->columns;
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_2 = ((csharp2cuda_temp_4) == (0));
                }
                else
                {
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_2 = false;
                }
#line 121 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_5;
#line 121 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 123 "DeviceDispatchModule.cs"
                    MathBlockSlot* csharp2cuda_temp_6 = (slots)[index];
#line 123 "DeviceDispatchModule.cs"
                    int csharp2cuda_temp_7 = (csharp2cuda_temp_6)->count;
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_5 = ((csharp2cuda_temp_7) == (0));
                }
                else
                {
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_5 = false;
                }
#line 121 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_8;
#line 121 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_5)
                {
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_8 = (!(mathblocks_is_boolean_input(family, opcode, index)));
                }
                else
                {
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_8 = false;
                }
#line 121 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_9;
#line 121 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_8)
                {
#line 125 "DeviceDispatchModule.cs"
                    MathBlockSlot* csharp2cuda_temp_10 = (slots)[index];
#line 125 "DeviceDispatchModule.cs"
                    float csharp2cuda_temp_11 = (csharp2cuda_temp_10)->scalar_value;
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_9 = (!(isfinite(csharp2cuda_temp_11)));
                }
                else
                {
#line 121 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_9 = false;
                }
                if (csharp2cuda_temp_9)
#line 126 "DeviceDispatchModule.cs"
                {
#line 127 "DeviceDispatchModule.cs"
#line 127 "DeviceDispatchModule.cs"
                    bool* csharp2cuda_temp_12 = &(finite);
                    (*(csharp2cuda_temp_12) = false);
                }
            }
#line 119 "DeviceDispatchModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 130 "DeviceDispatchModule.cs"
#line 130 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_13;
#line 130 "DeviceDispatchModule.cs"
    if ((!(finite)))
    {
#line 130 "DeviceDispatchModule.cs"
        csharp2cuda_temp_13 = ((threadIdx.x) == (0));
    }
    else
    {
#line 130 "DeviceDispatchModule.cs"
        csharp2cuda_temp_13 = false;
    }
    if (csharp2cuda_temp_13)
#line 131 "DeviceDispatchModule.cs"
    {
#line 132 "DeviceDispatchModule.cs"
#line 132 "DeviceDispatchModule.cs"
        float* csharp2cuda_temp_14 = &((output)->scalar_value);
        (*(csharp2cuda_temp_14) = 0.0f);
#line 133 "DeviceDispatchModule.cs"
#line 133 "DeviceDispatchModule.cs"
        int* csharp2cuda_temp_15 = &((output)->boolean_value);
        (*(csharp2cuda_temp_15) = 0);
#line 134 "DeviceDispatchModule.cs"
#line 134 "DeviceDispatchModule.cs"
        int* csharp2cuda_temp_16 = &((output)->rows);
        (*(csharp2cuda_temp_16) = 0);
#line 135 "DeviceDispatchModule.cs"
#line 135 "DeviceDispatchModule.cs"
        int* csharp2cuda_temp_17 = &((output)->count);
        (*(csharp2cuda_temp_17) = 0);
#line 136 "DeviceDispatchModule.cs"
#line 136 "DeviceDispatchModule.cs"
        int* csharp2cuda_temp_18 = &((output)->valid);
        (*(csharp2cuda_temp_18) = 0);
    }
#line 138 "DeviceDispatchModule.cs"
    return finite;
}

#line 276 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_sequence_path(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 282 "DeviceDispatchModule.cs"
{
#line 283 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 284 "DeviceDispatchModule.cs"
#line 284 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(7, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 285 "DeviceDispatchModule.cs"
        return;
    }
#line 286 "DeviceDispatchModule.cs"
#line 286 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_1;
#line 286 "DeviceDispatchModule.cs"
    if (!(((opcode) == (5))))
    {
#line 286 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = ((opcode) == (7));
    }
    else
    {
#line 286 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 287 "DeviceDispatchModule.cs"
#line 287 "DeviceDispatchModule.cs"
        MathBlockSlot** csharp2cuda_temp_2 = mathblocks_dispatch_inputs(inputs);
        mathblocks_window_rolling_dispatch(opcode, csharp2cuda_temp_2, input_count, output);
    }
    else
    {
#line 289 "DeviceDispatchModule.cs"
#line 289 "DeviceDispatchModule.cs"
        MathBlockSlot** csharp2cuda_temp_3 = mathblocks_dispatch_inputs(inputs);
        mathblocks_sequence_path_dispatch(opcode, csharp2cuda_temp_3, input_count, output);
    }
}

#line 292 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_statistics(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 298 "DeviceDispatchModule.cs"
{
#line 299 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 300 "DeviceDispatchModule.cs"
#line 300 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(8, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 301 "DeviceDispatchModule.cs"
        return;
    }
#line 302 "DeviceDispatchModule.cs"
#line 302 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_statistics_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 344 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_transport(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 350 "DeviceDispatchModule.cs"
{
#line 351 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 352 "DeviceDispatchModule.cs"
#line 352 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(9, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 353 "DeviceDispatchModule.cs"
        return;
    }
#line 354 "DeviceDispatchModule.cs"
#line 354 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_transport_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 201 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 207 "DeviceDispatchModule.cs"
{
#line 208 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 209 "DeviceDispatchModule.cs"
#line 209 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 210 "DeviceDispatchModule.cs"
        return;
    }
#line 211 "DeviceDispatchModule.cs"
#line 211 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_vector_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
}

#line 216 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector_split(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int phase)
#line 223 "DeviceDispatchModule.cs"
{
#line 225 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_0;
#line 225 "DeviceDispatchModule.cs"
    if (((phase) == (2)))
    {
#line 225 "DeviceDispatchModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(csharp2cuda_i32_mul(blockIdx.x, blockDim.x), threadIdx.x);
    }
    else
    {
#line 225 "DeviceDispatchModule.cs"
        csharp2cuda_temp_0 = 2147483647;
    }
#line 225 "DeviceDispatchModule.cs"
    int row_start = csharp2cuda_temp_0;
#line 228 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_1;
#line 228 "DeviceDispatchModule.cs"
    if (((phase) == (2)))
    {
#line 228 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_mul(gridDim.x, blockDim.x);
    }
    else
    {
#line 228 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = blockDim.x;
    }
#line 228 "DeviceDispatchModule.cs"
    int row_stride = csharp2cuda_temp_1;
#line 231 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 232 "DeviceDispatchModule.cs"
#line 232 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_2 = mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_2)))
    {
#line 233 "DeviceDispatchModule.cs"
        return;
    }
#line 234 "DeviceDispatchModule.cs"
#line 234 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_3 = mathblocks_dispatch_inputs(inputs);
    mathblocks_vector_phase(opcode, csharp2cuda_temp_3, input_count, output, phase, row_start, row_stride);
}

#line 360 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity)
#line 367 "DeviceDispatchModule.cs"
{
#line 368 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 369 "DeviceDispatchModule.cs"
#line 369 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(11, opcode, inputs, input_count, output);
    if ((!(csharp2cuda_temp_0)))
    {
#line 370 "DeviceDispatchModule.cs"
        return;
    }
#line 371 "DeviceDispatchModule.cs"
#line 373 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
    mathblocks_window_run(opcode, csharp2cuda_temp_1, input_count, output, csharp2cuda_i32_add(csharp2cuda_i32_mul(blockIdx.x, blockDim.x), threadIdx.x), csharp2cuda_i32_mul(gridDim.x, blockDim.x), scratch_capacity, 2);
}

#line 384 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window_head(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity)
#line 391 "DeviceDispatchModule.cs"
{
#line 392 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
#line 393 "DeviceDispatchModule.cs"
#line 395 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_0 = mathblocks_dispatch_inputs(inputs);
    mathblocks_window_run(opcode, csharp2cuda_temp_0, input_count, output, threadIdx.x, blockDim.x, scratch_capacity, 1);
}