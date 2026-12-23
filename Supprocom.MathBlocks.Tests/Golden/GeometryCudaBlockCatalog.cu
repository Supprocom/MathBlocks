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

struct MathBlockGeometryEdge;

#line 50 "GeometryModule.cs"
struct MathBlockGeometryEdge
{
    int from;
    int to;
    float weight;
};

#line 167 "GeometryModule.cs"
__device__ void mathblocks_geometry_barycentric(
    float point_x,
    float point_y,
    float first_x,
    float first_y,
    float second_x,
    float second_y,
    float third_x,
    float third_y,
    float* result);

#line 154 "GeometryModule.cs"
__device__ float mathblocks_geometry_barycentric_denominator(
    float first_x,
    float first_y,
    float second_x,
    float second_y,
    float third_x,
    float third_y);

#line 111 "GeometryModule.cs"
__device__ float mathblocks_geometry_cross(
    float origin_x,
    float origin_y,
    float left_x,
    float left_y,
    float right_x,
    float right_y);

#line 414 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 80 "GeometryModule.cs"
__device__ float mathblocks_geometry_distance(
    const float* left,
    int left_index,
    const float* right,
    int right_index);

#line 65 "GeometryModule.cs"
__device__ float mathblocks_geometry_distance_coordinates(
    float left_x,
    float left_y,
    float right_x,
    float right_y);

#line 361 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right);

#line 350 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value);

#line 261 "GeometryModule.cs"
__device__ void mathblocks_geometry_index_order(
    const float* points,
    int count,
    int* order,
    int* buffer);

#line 58 "GeometryModule.cs"
__device__ float mathblocks_geometry_larger(float largest, float value);

#line 95 "GeometryModule.cs"
__device__ bool mathblocks_geometry_not_left_turn(
    int* overflow,
    float origin_x,
    float origin_y,
    float left_x,
    float left_y,
    float right_x,
    float right_y);

#line 239 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const float* points,
    int left,
    int right);

#line 124 "GeometryModule.cs"
__device__ float mathblocks_geometry_point_to_segment(
    float point_x,
    float point_y,
    float start_x,
    float start_y,
    float end_x,
    float end_y);

#line 379 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count);

#line 303 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(float* points, float* buffer, int count);

#line 198 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const float* points,
    int first,
    int second,
    int third,
    float* center_x,
    float* center_y,
    float* radius_square);

#line 167 "GeometryModule.cs"
__device__ void mathblocks_geometry_barycentric(
    float point_x,
    float point_y,
    float first_x,
    float first_y,
    float second_x,
    float second_y,
    float third_x,
    float third_y,
    float* result)
#line 178 "GeometryModule.cs"
{
#line 179 "GeometryModule.cs"
    float denominator = mathblocks_geometry_barycentric_denominator(first_x, first_y, second_x, second_y, third_x, third_y);
#line 182 "GeometryModule.cs"
    if ((!(isfinite(denominator))))
#line 183 "GeometryModule.cs"
    {
#line 184 "GeometryModule.cs"
#line 184 "GeometryModule.cs"
        float* csharp2cuda_temp_0 = &((result)[0]);
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 185 "GeometryModule.cs"
#line 185 "GeometryModule.cs"
        float* csharp2cuda_temp_1 = &((result)[1]);
        (*(csharp2cuda_temp_1) = mathblocks_quiet_nan());
#line 186 "GeometryModule.cs"
#line 186 "GeometryModule.cs"
        float* csharp2cuda_temp_2 = &((result)[2]);
        (*(csharp2cuda_temp_2) = mathblocks_quiet_nan());
#line 187 "GeometryModule.cs"
        return;
    }
#line 189 "GeometryModule.cs"
    float first_weight = __fdiv_rn(__fadd_rn(__fmul_rn(__fsub_rn(second_y, third_y), __fsub_rn(point_x, third_x)), __fmul_rn(__fsub_rn(third_x, second_x), __fsub_rn(point_y, third_y))), denominator);
#line 191 "GeometryModule.cs"
    float second_weight = __fdiv_rn(__fadd_rn(__fmul_rn(__fsub_rn(third_y, first_y), __fsub_rn(point_x, third_x)), __fmul_rn(__fsub_rn(first_x, third_x), __fsub_rn(point_y, third_y))), denominator);
#line 193 "GeometryModule.cs"
#line 193 "GeometryModule.cs"
    float* csharp2cuda_temp_3 = &((result)[0]);
    (*(csharp2cuda_temp_3) = first_weight);
#line 194 "GeometryModule.cs"
#line 194 "GeometryModule.cs"
    float* csharp2cuda_temp_4 = &((result)[1]);
    (*(csharp2cuda_temp_4) = second_weight);
#line 195 "GeometryModule.cs"
#line 195 "GeometryModule.cs"
    float* csharp2cuda_temp_5 = &((result)[2]);
    (*(csharp2cuda_temp_5) = __fsub_rn(__fsub_rn(1.0f, first_weight), second_weight));
}

#line 154 "GeometryModule.cs"
__device__ float mathblocks_geometry_barycentric_denominator(
    float first_x,
    float first_y,
    float second_x,
    float second_y,
    float third_x,
    float third_y)
#line 162 "GeometryModule.cs"
{
#line 163 "GeometryModule.cs"
    return __fadd_rn(__fmul_rn(__fsub_rn(second_y, third_y), __fsub_rn(first_x, third_x)), __fmul_rn(__fsub_rn(third_x, second_x), __fsub_rn(first_y, third_y)));
}

#line 111 "GeometryModule.cs"
__device__ float mathblocks_geometry_cross(
    float origin_x,
    float origin_y,
    float left_x,
    float left_y,
    float right_x,
    float right_y)
#line 119 "GeometryModule.cs"
{
#line 120 "GeometryModule.cs"
    return __fsub_rn(__fmul_rn(__fsub_rn(left_x, origin_x), __fsub_rn(right_y, origin_y)), __fmul_rn(__fsub_rn(left_y, origin_y), __fsub_rn(right_x, origin_x)));
}

#line 414 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 420 "GeometryModule.cs"
{
#line 421 "GeometryModule.cs"
    int thread = threadIdx.x;
#line 422 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 422 "GeometryModule.cs"
    if (((input_count) > (0)))
    {
#line 422 "GeometryModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 422 "GeometryModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 422 "GeometryModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 423 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 423 "GeometryModule.cs"
    if (((input_count) > (1)))
    {
#line 423 "GeometryModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 423 "GeometryModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 423 "GeometryModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 424 "GeometryModule.cs"
    if (((thread) == (0)))
#line 425 "GeometryModule.cs"
    {
#line 426 "GeometryModule.cs"
#line 426 "GeometryModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 427 "GeometryModule.cs"
#line 427 "GeometryModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 428 "GeometryModule.cs"
#line 428 "GeometryModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 429 "GeometryModule.cs"
#line 429 "GeometryModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 430 "GeometryModule.cs"
#line 430 "GeometryModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 430 "GeometryModule.cs"
        bool csharp2cuda_temp_7;
#line 430 "GeometryModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 430 "GeometryModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 430 "GeometryModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 431 "GeometryModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 432 "GeometryModule.cs"
#line 432 "GeometryModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 432 "GeometryModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 432 "GeometryModule.cs"
            bool csharp2cuda_temp_10;
#line 432 "GeometryModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 432 "GeometryModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 432 "GeometryModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 434 "GeometryModule.cs"
    __syncthreads();
#line 435 "GeometryModule.cs"
#line 435 "GeometryModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 436 "GeometryModule.cs"
        return;
    }
#line 438 "GeometryModule.cs"
    float* csharp2cuda_temp_12;
#line 438 "GeometryModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 438 "GeometryModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 438 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 438 "GeometryModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 438 "GeometryModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 439 "GeometryModule.cs"
    float* csharp2cuda_temp_14;
#line 439 "GeometryModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 439 "GeometryModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 439 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 439 "GeometryModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 439 "GeometryModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 440 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 440 "GeometryModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 441 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 441 "GeometryModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 443 "GeometryModule.cs"
    if (((thread) == (0)))
#line 444 "GeometryModule.cs"
    {
#line 445 "GeometryModule.cs"
        switch (opcode)
        {
#line 447 "GeometryModule.cs"
            case 0:
#line 448 "GeometryModule.cs"
#line 448 "GeometryModule.cs"
                bool csharp2cuda_temp_18 = mathblocks_sequence_set_vector_shape(output, 3);
                if ((!(csharp2cuda_temp_18)))
                {
#line 449 "GeometryModule.cs"
                    break;
                }
#line 450 "GeometryModule.cs"
#line 450 "GeometryModule.cs"
                int csharp2cuda_temp_19 = (first)->count;
#line 450 "GeometryModule.cs"
                bool csharp2cuda_temp_20;
#line 450 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_19) != (1))))
                {
#line 450 "GeometryModule.cs"
                    int csharp2cuda_temp_21 = (second)->count;
#line 450 "GeometryModule.cs"
                    csharp2cuda_temp_20 = ((csharp2cuda_temp_21) != (3));
                }
                else
                {
#line 450 "GeometryModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
#line 451 "GeometryModule.cs"
                {
#line 452 "GeometryModule.cs"
#line 452 "GeometryModule.cs"
                    int* csharp2cuda_temp_22 = &((output)->valid);
                    (*(csharp2cuda_temp_22) = 0);
#line 453 "GeometryModule.cs"
                    break;
                }
#line 455 "GeometryModule.cs"
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_23 = (a)[0];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_24 = (a)[1];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_25 = (b)[0];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_26 = (b)[1];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_27 = (b)[2];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_28 = (b)[3];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_29 = (b)[4];
#line 456 "GeometryModule.cs"
                float csharp2cuda_temp_30 = (b)[5];
                mathblocks_geometry_barycentric(csharp2cuda_temp_23, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_temp_27, csharp2cuda_temp_28, csharp2cuda_temp_29, csharp2cuda_temp_30, result);
#line 457 "GeometryModule.cs"
                {
#line 457 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (3))))
                            break;
#line 458 "GeometryModule.cs"
#line 458 "GeometryModule.cs"
                        float csharp2cuda_temp_32 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_32))))
                        {
#line 458 "GeometryModule.cs"
#line 458 "GeometryModule.cs"
                            int* csharp2cuda_temp_33 = &((output)->valid);
                            (*(csharp2cuda_temp_33) = 0);
                        }
#line 457 "GeometryModule.cs"
                        int* csharp2cuda_temp_31 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                    }
                }
#line 459 "GeometryModule.cs"
                break;
#line 460 "GeometryModule.cs"
            case 1:
#line 461 "GeometryModule.cs"
#line 461 "GeometryModule.cs"
                int* csharp2cuda_temp_34 = &((output)->rows);
                (*(csharp2cuda_temp_34) = 1);
#line 462 "GeometryModule.cs"
#line 462 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &((output)->count);
                (*(csharp2cuda_temp_35) = 1);
#line 463 "GeometryModule.cs"
#line 463 "GeometryModule.cs"
                int csharp2cuda_temp_36 = (first)->count;
#line 463 "GeometryModule.cs"
                bool csharp2cuda_temp_37;
#line 463 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_36) <= (0))))
                {
#line 463 "GeometryModule.cs"
                    bool csharp2cuda_temp_38 = mathblocks_result_fits(output, ((long long)(1)));
#line 463 "GeometryModule.cs"
                    csharp2cuda_temp_37 = (!(csharp2cuda_temp_38));
                }
                else
                {
#line 463 "GeometryModule.cs"
                    csharp2cuda_temp_37 = true;
                }
                if (csharp2cuda_temp_37)
#line 464 "GeometryModule.cs"
                {
#line 465 "GeometryModule.cs"
#line 465 "GeometryModule.cs"
                    int* csharp2cuda_temp_39 = &((output)->valid);
                    (*(csharp2cuda_temp_39) = 0);
#line 466 "GeometryModule.cs"
                    break;
                }
#line 468 "GeometryModule.cs"
#line 468 "GeometryModule.cs"
                float* csharp2cuda_temp_40 = &((result)[0]);
                (*(csharp2cuda_temp_40) = 0.0f);
#line 469 "GeometryModule.cs"
#line 469 "GeometryModule.cs"
                float* csharp2cuda_temp_41 = &((result)[1]);
                (*(csharp2cuda_temp_41) = 0.0f);
#line 470 "GeometryModule.cs"
                {
#line 470 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 470 "GeometryModule.cs"
                        int csharp2cuda_temp_43 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_43))))
                            break;
#line 471 "GeometryModule.cs"
                        {
#line 472 "GeometryModule.cs"
#line 472 "GeometryModule.cs"
                            float* csharp2cuda_temp_44 = &((result)[0]);
#line 472 "GeometryModule.cs"
                            float csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
#line 472 "GeometryModule.cs"
                            float csharp2cuda_temp_46 = (a)[csharp2cuda_i32_mul(2, index)];
                            (*(csharp2cuda_temp_44) = __fadd_rn(csharp2cuda_temp_45, csharp2cuda_temp_46));
#line 473 "GeometryModule.cs"
#line 473 "GeometryModule.cs"
                            float* csharp2cuda_temp_47 = &((result)[1]);
#line 473 "GeometryModule.cs"
                            float csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 473 "GeometryModule.cs"
                            float csharp2cuda_temp_49 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                            (*(csharp2cuda_temp_47) = __fadd_rn(csharp2cuda_temp_48, csharp2cuda_temp_49));
                        }
#line 470 "GeometryModule.cs"
                        int* csharp2cuda_temp_42 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_42));
                    }
                }
#line 475 "GeometryModule.cs"
#line 475 "GeometryModule.cs"
                float* csharp2cuda_temp_50 = &((result)[0]);
#line 475 "GeometryModule.cs"
                float csharp2cuda_temp_51 = *(csharp2cuda_temp_50);
#line 475 "GeometryModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
                (*(csharp2cuda_temp_50) = __fdiv_rn(csharp2cuda_temp_51, ((float)(csharp2cuda_temp_52))));
#line 476 "GeometryModule.cs"
#line 476 "GeometryModule.cs"
                float* csharp2cuda_temp_53 = &((result)[1]);
#line 476 "GeometryModule.cs"
                float csharp2cuda_temp_54 = *(csharp2cuda_temp_53);
#line 476 "GeometryModule.cs"
                int csharp2cuda_temp_55 = (first)->count;
                (*(csharp2cuda_temp_53) = __fdiv_rn(csharp2cuda_temp_54, ((float)(csharp2cuda_temp_55))));
#line 477 "GeometryModule.cs"
#line 477 "GeometryModule.cs"
                float csharp2cuda_temp_56 = (result)[0];
#line 477 "GeometryModule.cs"
                bool csharp2cuda_temp_57;
#line 477 "GeometryModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_56)))))
                {
#line 477 "GeometryModule.cs"
                    float csharp2cuda_temp_58 = (result)[1];
#line 477 "GeometryModule.cs"
                    csharp2cuda_temp_57 = (!(isfinite(csharp2cuda_temp_58)));
                }
                else
                {
#line 477 "GeometryModule.cs"
                    csharp2cuda_temp_57 = true;
                }
                if (csharp2cuda_temp_57)
                {
#line 477 "GeometryModule.cs"
#line 477 "GeometryModule.cs"
                    int* csharp2cuda_temp_59 = &((output)->valid);
                    (*(csharp2cuda_temp_59) = 0);
                }
#line 478 "GeometryModule.cs"
                break;
#line 479 "GeometryModule.cs"
            case 2:
#line 480 "GeometryModule.cs"
#line 480 "GeometryModule.cs"
                int csharp2cuda_temp_60 = (first)->count;
                if (((csharp2cuda_temp_60) != (3)))
#line 481 "GeometryModule.cs"
                {
#line 482 "GeometryModule.cs"
#line 482 "GeometryModule.cs"
                    int* csharp2cuda_temp_61 = &((output)->valid);
                    (*(csharp2cuda_temp_61) = 0);
#line 483 "GeometryModule.cs"
                    break;
                }
#line 485 "GeometryModule.cs"
                {
#line 487 "GeometryModule.cs"
                    float csharp2cuda_temp_62 = (a)[2];
#line 487 "GeometryModule.cs"
                    float csharp2cuda_temp_63 = (a)[4];
#line 487 "GeometryModule.cs"
                    float opposite_x = __fsub_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
#line 488 "GeometryModule.cs"
                    float csharp2cuda_temp_64 = (a)[3];
#line 488 "GeometryModule.cs"
                    float csharp2cuda_temp_65 = (a)[5];
#line 488 "GeometryModule.cs"
                    float opposite_y = __fsub_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
#line 489 "GeometryModule.cs"
                    float csharp2cuda_temp_66 = (a)[2];
#line 489 "GeometryModule.cs"
                    float csharp2cuda_temp_67 = (a)[0];
#line 489 "GeometryModule.cs"
                    float second_x = __fsub_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
#line 490 "GeometryModule.cs"
                    float csharp2cuda_temp_68 = (a)[3];
#line 490 "GeometryModule.cs"
                    float csharp2cuda_temp_69 = (a)[1];
#line 490 "GeometryModule.cs"
                    float second_y = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
#line 491 "GeometryModule.cs"
                    float csharp2cuda_temp_70 = (a)[4];
#line 491 "GeometryModule.cs"
                    float csharp2cuda_temp_71 = (a)[0];
#line 491 "GeometryModule.cs"
                    float third_x = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
#line 492 "GeometryModule.cs"
                    float csharp2cuda_temp_72 = (a)[5];
#line 492 "GeometryModule.cs"
                    float csharp2cuda_temp_73 = (a)[1];
#line 492 "GeometryModule.cs"
                    float third_y = __fsub_rn(csharp2cuda_temp_72, csharp2cuda_temp_73);
#line 493 "GeometryModule.cs"
                    float largest = mathblocks_geometry_larger(mathblocks_geometry_larger(0.0f, opposite_x), opposite_y);
#line 494 "GeometryModule.cs"
#line 494 "GeometryModule.cs"
                    float* csharp2cuda_temp_74 = &(largest);
                    (*(csharp2cuda_temp_74) = mathblocks_geometry_larger(mathblocks_geometry_larger(largest, second_x), second_y));
#line 495 "GeometryModule.cs"
#line 495 "GeometryModule.cs"
                    float* csharp2cuda_temp_75 = &(largest);
                    (*(csharp2cuda_temp_75) = mathblocks_geometry_larger(mathblocks_geometry_larger(largest, third_x), third_y));
#line 496 "GeometryModule.cs"
                    float scale = mathblocks_square_scale(largest, 16);
#line 497 "GeometryModule.cs"
#line 497 "GeometryModule.cs"
                    float* csharp2cuda_temp_76 = &(opposite_x);
#line 497 "GeometryModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                    (*(csharp2cuda_temp_76) = __fmul_rn(csharp2cuda_temp_77, scale));
#line 498 "GeometryModule.cs"
#line 498 "GeometryModule.cs"
                    float* csharp2cuda_temp_78 = &(opposite_y);
#line 498 "GeometryModule.cs"
                    float csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
                    (*(csharp2cuda_temp_78) = __fmul_rn(csharp2cuda_temp_79, scale));
#line 499 "GeometryModule.cs"
#line 499 "GeometryModule.cs"
                    float* csharp2cuda_temp_80 = &(second_x);
#line 499 "GeometryModule.cs"
                    float csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                    (*(csharp2cuda_temp_80) = __fmul_rn(csharp2cuda_temp_81, scale));
#line 500 "GeometryModule.cs"
#line 500 "GeometryModule.cs"
                    float* csharp2cuda_temp_82 = &(second_y);
#line 500 "GeometryModule.cs"
                    float csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = __fmul_rn(csharp2cuda_temp_83, scale));
#line 501 "GeometryModule.cs"
#line 501 "GeometryModule.cs"
                    float* csharp2cuda_temp_84 = &(third_x);
#line 501 "GeometryModule.cs"
                    float csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                    (*(csharp2cuda_temp_84) = __fmul_rn(csharp2cuda_temp_85, scale));
#line 502 "GeometryModule.cs"
#line 502 "GeometryModule.cs"
                    float* csharp2cuda_temp_86 = &(third_y);
#line 502 "GeometryModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
                    (*(csharp2cuda_temp_86) = __fmul_rn(csharp2cuda_temp_87, scale));
#line 503 "GeometryModule.cs"
                    float first_length = mathblocks_square_root(__fadd_rn(__fmul_rn(opposite_x, opposite_x), __fmul_rn(opposite_y, opposite_y)));
#line 504 "GeometryModule.cs"
                    float second_length = mathblocks_square_root(__fadd_rn(__fmul_rn(third_x, third_x), __fmul_rn(third_y, third_y)));
#line 505 "GeometryModule.cs"
                    float third_length = mathblocks_square_root(__fadd_rn(__fmul_rn(second_x, second_x), __fmul_rn(second_y, second_y)));
#line 506 "GeometryModule.cs"
                    float cross = mathblocks_geometry_cross(0.0f, 0.0f, second_x, second_y, third_x, third_y);
#line 507 "GeometryModule.cs"
#line 507 "GeometryModule.cs"
                    float* csharp2cuda_temp_88 = &((output)->scalar_value);
#line 507 "GeometryModule.cs"
                    float csharp2cuda_temp_89 = __fdiv_rn(__fmul_rn(__fmul_rn(first_length, second_length), third_length), __fmul_rn(2.0f, fabsf(cross)));
#line 507 "GeometryModule.cs"
                    float csharp2cuda_temp_90 = __fdiv_rn(csharp2cuda_temp_89, scale);
                    (*(csharp2cuda_temp_88) = csharp2cuda_temp_90);
#line 509 "GeometryModule.cs"
                    break;
                }
#line 511 "GeometryModule.cs"
            case 3:
#line 512 "GeometryModule.cs"
#line 512 "GeometryModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 512 "GeometryModule.cs"
                bool csharp2cuda_temp_92;
#line 512 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_91) < (3))))
                {
#line 512 "GeometryModule.cs"
                    int csharp2cuda_temp_93 = (second)->count;
#line 512 "GeometryModule.cs"
                    csharp2cuda_temp_92 = ((csharp2cuda_temp_93) != (1));
                }
                else
                {
#line 512 "GeometryModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
#line 513 "GeometryModule.cs"
                {
#line 514 "GeometryModule.cs"
#line 514 "GeometryModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
#line 515 "GeometryModule.cs"
                    break;
                }
#line 517 "GeometryModule.cs"
                {
#line 518 "GeometryModule.cs"
                    bool inside = false;
#line 519 "GeometryModule.cs"
                    float point_x = (b)[0];
#line 520 "GeometryModule.cs"
                    float point_y = (b)[1];
#line 521 "GeometryModule.cs"
                    {
#line 521 "GeometryModule.cs"
                        int current = 0;
                        while (true)
                        {
#line 521 "GeometryModule.cs"
                            int csharp2cuda_temp_96 = (first)->count;
                            if (!(((current) < (csharp2cuda_temp_96))))
                                break;
#line 522 "GeometryModule.cs"
                            {
#line 523 "GeometryModule.cs"
                                int csharp2cuda_temp_97;
#line 523 "GeometryModule.cs"
                                if (((current) == (0)))
                                {
#line 523 "GeometryModule.cs"
                                    int csharp2cuda_temp_98 = (first)->count;
#line 523 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = csharp2cuda_i32_sub(csharp2cuda_temp_98, 1);
                                }
                                else
                                {
#line 523 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = csharp2cuda_i32_sub(current, 1);
                                }
#line 523 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_97;
#line 524 "GeometryModule.cs"
                                float left_x = (a)[csharp2cuda_i32_mul(2, current)];
#line 525 "GeometryModule.cs"
                                float left_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, current), 1)];
#line 526 "GeometryModule.cs"
                                float right_x = (a)[csharp2cuda_i32_mul(2, previous)];
#line 527 "GeometryModule.cs"
                                float right_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, previous), 1)];
#line 528 "GeometryModule.cs"
                                if (((mathblocks_geometry_point_to_segment(point_x, point_y, left_x, left_y, right_x, right_y)) == (0.0f)))
#line 530 "GeometryModule.cs"
                                {
#line 531 "GeometryModule.cs"
#line 531 "GeometryModule.cs"
                                    bool* csharp2cuda_temp_99 = &(inside);
                                    (*(csharp2cuda_temp_99) = true);
#line 532 "GeometryModule.cs"
                                    break;
                                }
#line 534 "GeometryModule.cs"
                                if (((((left_y) > (point_y))) != (((right_y) > (point_y)))))
#line 535 "GeometryModule.cs"
                                {
#line 537 "GeometryModule.cs"
                                    float csharp2cuda_temp_100 = __fdiv_rn(__fmul_rn(__fsub_rn(right_x, left_x), __fsub_rn(point_y, left_y)), __fsub_rn(right_y, left_y));
#line 537 "GeometryModule.cs"
                                    float crossing = __fadd_rn(csharp2cuda_temp_100, left_x);
#line 539 "GeometryModule.cs"
                                    if ((!(isfinite(crossing))))
                                    {
#line 540 "GeometryModule.cs"
#line 540 "GeometryModule.cs"
                                        int* csharp2cuda_temp_101 = &((output)->valid);
                                        (*(csharp2cuda_temp_101) = 0);
                                    }
#line 541 "GeometryModule.cs"
                                    if (((point_x) < (crossing)))
                                    {
#line 542 "GeometryModule.cs"
#line 542 "GeometryModule.cs"
                                        bool* csharp2cuda_temp_102 = &(inside);
                                        (*(csharp2cuda_temp_102) = (!(inside)));
                                    }
                                }
                            }
#line 521 "GeometryModule.cs"
                            int* csharp2cuda_temp_95 = &(current);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_95));
                        }
                    }
#line 545 "GeometryModule.cs"
#line 545 "GeometryModule.cs"
                    int* csharp2cuda_temp_103 = &((output)->boolean_value);
#line 545 "GeometryModule.cs"
                    int csharp2cuda_temp_104;
#line 545 "GeometryModule.cs"
                    if (inside)
                    {
#line 545 "GeometryModule.cs"
                        csharp2cuda_temp_104 = 1;
                    }
                    else
                    {
#line 545 "GeometryModule.cs"
                        csharp2cuda_temp_104 = 0;
                    }
                    (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 546 "GeometryModule.cs"
                    break;
                }
#line 548 "GeometryModule.cs"
            case 4:
#line 549 "GeometryModule.cs"
#line 549 "GeometryModule.cs"
                int csharp2cuda_temp_105 = (first)->count;
#line 549 "GeometryModule.cs"
                bool csharp2cuda_temp_106;
#line 549 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_105) <= (0))))
                {
#line 549 "GeometryModule.cs"
                    csharp2cuda_temp_106 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 549 "GeometryModule.cs"
                    csharp2cuda_temp_106 = true;
                }
                if (csharp2cuda_temp_106)
#line 550 "GeometryModule.cs"
                {
#line 551 "GeometryModule.cs"
#line 551 "GeometryModule.cs"
                    int* csharp2cuda_temp_107 = &((output)->valid);
                    (*(csharp2cuda_temp_107) = 0);
#line 552 "GeometryModule.cs"
                    break;
                }
#line 554 "GeometryModule.cs"
                {
#line 555 "GeometryModule.cs"
                    float* sorted = scratch;
#line 556 "GeometryModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 556 "GeometryModule.cs"
                    float* hull = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_108, 4));
#line 557 "GeometryModule.cs"
                    {
#line 557 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 557 "GeometryModule.cs"
                            int csharp2cuda_temp_110 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_110, 2)))))
                                break;
#line 558 "GeometryModule.cs"
#line 558 "GeometryModule.cs"
                            float* csharp2cuda_temp_111 = &((sorted)[index]);
#line 558 "GeometryModule.cs"
                            float csharp2cuda_temp_112 = (a)[index];
                            (*(csharp2cuda_temp_111) = csharp2cuda_temp_112);
#line 557 "GeometryModule.cs"
                            int* csharp2cuda_temp_109 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                        }
                    }
#line 559 "GeometryModule.cs"
#line 559 "GeometryModule.cs"
                    int csharp2cuda_temp_113 = (first)->count;
#line 559 "GeometryModule.cs"
                    int csharp2cuda_temp_114 = (first)->count;
                    mathblocks_geometry_sort_points(sorted, csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_113, 2)), csharp2cuda_temp_114);
#line 560 "GeometryModule.cs"
                    int unique_count = 0;
#line 561 "GeometryModule.cs"
                    {
#line 561 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 561 "GeometryModule.cs"
                            int csharp2cuda_temp_116 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_116))))
                                break;
#line 562 "GeometryModule.cs"
                            {
#line 563 "GeometryModule.cs"
                                float x = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 564 "GeometryModule.cs"
                                float y = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 565 "GeometryModule.cs"
#line 565 "GeometryModule.cs"
                                bool csharp2cuda_temp_117;
#line 565 "GeometryModule.cs"
                                if (((unique_count) > (0)))
                                {
#line 565 "GeometryModule.cs"
                                    float csharp2cuda_temp_118 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1))];
#line 565 "GeometryModule.cs"
                                    csharp2cuda_temp_117 = ((csharp2cuda_temp_118) == (x));
                                }
                                else
                                {
#line 565 "GeometryModule.cs"
                                    csharp2cuda_temp_117 = false;
                                }
#line 565 "GeometryModule.cs"
                                bool csharp2cuda_temp_119;
#line 565 "GeometryModule.cs"
                                if (csharp2cuda_temp_117)
                                {
#line 565 "GeometryModule.cs"
                                    float csharp2cuda_temp_120 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1)), 1)];
#line 565 "GeometryModule.cs"
                                    csharp2cuda_temp_119 = ((csharp2cuda_temp_120) == (y));
                                }
                                else
                                {
#line 565 "GeometryModule.cs"
                                    csharp2cuda_temp_119 = false;
                                }
                                if (csharp2cuda_temp_119)
                                {
#line 566 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_4;
                                }
#line 567 "GeometryModule.cs"
#line 567 "GeometryModule.cs"
                                float* csharp2cuda_temp_121 = &((sorted)[csharp2cuda_i32_mul(2, unique_count)]);
                                (*(csharp2cuda_temp_121) = x);
#line 568 "GeometryModule.cs"
#line 568 "GeometryModule.cs"
                                float* csharp2cuda_temp_122 = &((sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, unique_count), 1)]);
                                (*(csharp2cuda_temp_122) = y);
#line 569 "GeometryModule.cs"
#line 569 "GeometryModule.cs"
                                int* csharp2cuda_temp_123 = &(unique_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                            }
                            csharp2cuda_for_continue_4:
#line 561 "GeometryModule.cs"
                            int* csharp2cuda_temp_115 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
                        }
                    }
#line 571 "GeometryModule.cs"
                    int count = 0;
#line 572 "GeometryModule.cs"
                    int hull_overflow = 0;
#line 573 "GeometryModule.cs"
                    if (((unique_count) <= (1)))
#line 574 "GeometryModule.cs"
                    {
#line 575 "GeometryModule.cs"
#line 575 "GeometryModule.cs"
                        int* csharp2cuda_temp_124 = &(count);
                        (*(csharp2cuda_temp_124) = unique_count);
#line 576 "GeometryModule.cs"
                        if (((count) == (1)))
#line 577 "GeometryModule.cs"
                        {
#line 578 "GeometryModule.cs"
#line 578 "GeometryModule.cs"
                            float* csharp2cuda_temp_125 = &((hull)[0]);
#line 578 "GeometryModule.cs"
                            float csharp2cuda_temp_126 = (sorted)[0];
                            (*(csharp2cuda_temp_125) = csharp2cuda_temp_126);
#line 579 "GeometryModule.cs"
#line 579 "GeometryModule.cs"
                            float* csharp2cuda_temp_127 = &((hull)[1]);
#line 579 "GeometryModule.cs"
                            float csharp2cuda_temp_128 = (sorted)[1];
                            (*(csharp2cuda_temp_127) = csharp2cuda_temp_128);
                        }
                    }
                    else
#line 583 "GeometryModule.cs"
                    {
#line 584 "GeometryModule.cs"
                        {
#line 584 "GeometryModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (unique_count))))
                                    break;
#line 585 "GeometryModule.cs"
                                {
#line 586 "GeometryModule.cs"
                                    while (true)
                                    {
#line 586 "GeometryModule.cs"
                                        bool csharp2cuda_temp_130;
#line 586 "GeometryModule.cs"
                                        if (((count) >= (2)))
                                        {
#line 587 "GeometryModule.cs"
                                            int* csharp2cuda_temp_131 = &(hull_overflow);
#line 588 "GeometryModule.cs"
                                            float csharp2cuda_temp_132 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 588 "GeometryModule.cs"
                                            float csharp2cuda_temp_133 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 589 "GeometryModule.cs"
                                            float csharp2cuda_temp_134 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 589 "GeometryModule.cs"
                                            float csharp2cuda_temp_135 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 590 "GeometryModule.cs"
                                            float csharp2cuda_temp_136 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 590 "GeometryModule.cs"
                                            float csharp2cuda_temp_137 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 586 "GeometryModule.cs"
                                            csharp2cuda_temp_130 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_131, csharp2cuda_temp_132, csharp2cuda_temp_133, csharp2cuda_temp_134, csharp2cuda_temp_135, csharp2cuda_temp_136, csharp2cuda_temp_137);
                                        }
                                        else
                                        {
#line 586 "GeometryModule.cs"
                                            csharp2cuda_temp_130 = false;
                                        }
                                        if (!(csharp2cuda_temp_130))
                                            break;
#line 591 "GeometryModule.cs"
                                        {
#line 592 "GeometryModule.cs"
#line 592 "GeometryModule.cs"
                                            int* csharp2cuda_temp_138 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_138));
                                        }
                                    }
#line 594 "GeometryModule.cs"
#line 594 "GeometryModule.cs"
                                    float* csharp2cuda_temp_139 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 594 "GeometryModule.cs"
                                    float csharp2cuda_temp_140 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_139) = csharp2cuda_temp_140);
#line 595 "GeometryModule.cs"
#line 595 "GeometryModule.cs"
                                    float* csharp2cuda_temp_141 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 595 "GeometryModule.cs"
                                    float csharp2cuda_temp_142 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_141) = csharp2cuda_temp_142);
#line 596 "GeometryModule.cs"
#line 596 "GeometryModule.cs"
                                    int* csharp2cuda_temp_143 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                                }
#line 584 "GeometryModule.cs"
                                int* csharp2cuda_temp_129 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
                            }
                        }
#line 598 "GeometryModule.cs"
                        int lower_count = count;
#line 599 "GeometryModule.cs"
                        {
#line 599 "GeometryModule.cs"
                            int index = csharp2cuda_i32_sub(unique_count, 2);
                            while (true)
                            {
                                if (!(((index) >= (0))))
                                    break;
#line 600 "GeometryModule.cs"
                                {
#line 601 "GeometryModule.cs"
                                    while (true)
                                    {
#line 601 "GeometryModule.cs"
                                        bool csharp2cuda_temp_145;
#line 601 "GeometryModule.cs"
                                        if (((count) > (lower_count)))
                                        {
#line 602 "GeometryModule.cs"
                                            int* csharp2cuda_temp_146 = &(hull_overflow);
#line 603 "GeometryModule.cs"
                                            float csharp2cuda_temp_147 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 603 "GeometryModule.cs"
                                            float csharp2cuda_temp_148 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 604 "GeometryModule.cs"
                                            float csharp2cuda_temp_149 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 604 "GeometryModule.cs"
                                            float csharp2cuda_temp_150 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 605 "GeometryModule.cs"
                                            float csharp2cuda_temp_151 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 605 "GeometryModule.cs"
                                            float csharp2cuda_temp_152 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 601 "GeometryModule.cs"
                                            csharp2cuda_temp_145 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_146, csharp2cuda_temp_147, csharp2cuda_temp_148, csharp2cuda_temp_149, csharp2cuda_temp_150, csharp2cuda_temp_151, csharp2cuda_temp_152);
                                        }
                                        else
                                        {
#line 601 "GeometryModule.cs"
                                            csharp2cuda_temp_145 = false;
                                        }
                                        if (!(csharp2cuda_temp_145))
                                            break;
#line 606 "GeometryModule.cs"
                                        {
#line 607 "GeometryModule.cs"
#line 607 "GeometryModule.cs"
                                            int* csharp2cuda_temp_153 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_153));
                                        }
                                    }
#line 609 "GeometryModule.cs"
#line 609 "GeometryModule.cs"
                                    float* csharp2cuda_temp_154 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 609 "GeometryModule.cs"
                                    float csharp2cuda_temp_155 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
#line 610 "GeometryModule.cs"
#line 610 "GeometryModule.cs"
                                    float* csharp2cuda_temp_156 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 610 "GeometryModule.cs"
                                    float csharp2cuda_temp_157 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_156) = csharp2cuda_temp_157);
#line 611 "GeometryModule.cs"
#line 611 "GeometryModule.cs"
                                    int* csharp2cuda_temp_158 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                                }
#line 599 "GeometryModule.cs"
                                int* csharp2cuda_temp_144 = &(index);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_144));
                            }
                        }
#line 613 "GeometryModule.cs"
#line 613 "GeometryModule.cs"
                        int* csharp2cuda_temp_159 = &(count);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_159));
                    }
#line 615 "GeometryModule.cs"
                    if (((hull_overflow) != (0)))
                    {
#line 616 "GeometryModule.cs"
#line 616 "GeometryModule.cs"
                        int* csharp2cuda_temp_160 = &((output)->valid);
                        (*(csharp2cuda_temp_160) = 0);
                    }
#line 617 "GeometryModule.cs"
#line 617 "GeometryModule.cs"
                    int* csharp2cuda_temp_161 = &((output)->rows);
                    (*(csharp2cuda_temp_161) = count);
#line 618 "GeometryModule.cs"
#line 618 "GeometryModule.cs"
                    int* csharp2cuda_temp_162 = &((output)->count);
                    (*(csharp2cuda_temp_162) = count);
#line 619 "GeometryModule.cs"
#line 619 "GeometryModule.cs"
                    bool csharp2cuda_temp_163 = mathblocks_result_fits(output, ((long long)(count)));
                    if ((!(csharp2cuda_temp_163)))
#line 620 "GeometryModule.cs"
                    {
#line 621 "GeometryModule.cs"
#line 621 "GeometryModule.cs"
                        int* csharp2cuda_temp_164 = &((output)->valid);
                        (*(csharp2cuda_temp_164) = 0);
#line 622 "GeometryModule.cs"
                        break;
                    }
#line 624 "GeometryModule.cs"
                    {
#line 624 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, 2)))))
                                break;
#line 625 "GeometryModule.cs"
#line 625 "GeometryModule.cs"
                            float* csharp2cuda_temp_166 = &((result)[index]);
#line 625 "GeometryModule.cs"
                            float csharp2cuda_temp_167 = (hull)[index];
                            (*(csharp2cuda_temp_166) = csharp2cuda_temp_167);
#line 624 "GeometryModule.cs"
                            int* csharp2cuda_temp_165 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_165));
                        }
                    }
#line 626 "GeometryModule.cs"
                    break;
                }
#line 628 "GeometryModule.cs"
            case 5:
#line 629 "GeometryModule.cs"
#line 629 "GeometryModule.cs"
                int csharp2cuda_temp_168 = (first)->count;
#line 629 "GeometryModule.cs"
                bool csharp2cuda_temp_169;
#line 629 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_168) < (2))))
                {
#line 629 "GeometryModule.cs"
                    csharp2cuda_temp_169 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 629 "GeometryModule.cs"
                    csharp2cuda_temp_169 = true;
                }
                if (csharp2cuda_temp_169)
#line 630 "GeometryModule.cs"
                {
#line 631 "GeometryModule.cs"
#line 631 "GeometryModule.cs"
                    int* csharp2cuda_temp_170 = &((output)->valid);
                    (*(csharp2cuda_temp_170) = 0);
#line 632 "GeometryModule.cs"
                    break;
                }
#line 634 "GeometryModule.cs"
                {
#line 635 "GeometryModule.cs"
                    int count = (first)->count;
#line 636 "GeometryModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 637 "GeometryModule.cs"
                    int* ordered = csharp2cuda_pointer_add(adjacency, csharp2cuda_i32_mul(count, count));
#line 638 "GeometryModule.cs"
                    {
#line 638 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, count)))))
                                break;
#line 639 "GeometryModule.cs"
#line 639 "GeometryModule.cs"
                            int* csharp2cuda_temp_172 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_172) = 0);
#line 638 "GeometryModule.cs"
                            int* csharp2cuda_temp_171 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_171));
                        }
                    }
#line 640 "GeometryModule.cs"
                    {
#line 640 "GeometryModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (count))))
                                break;
#line 641 "GeometryModule.cs"
                            {
#line 642 "GeometryModule.cs"
                                {
#line 642 "GeometryModule.cs"
                                    int second_index = csharp2cuda_i32_add(first_index, 1);
                                    while (true)
                                    {
                                        if (!(((second_index) < (count))))
                                            break;
#line 643 "GeometryModule.cs"
                                        {
#line 644 "GeometryModule.cs"
                                            {
#line 644 "GeometryModule.cs"
                                                int third_index = csharp2cuda_i32_add(second_index, 1);
                                                while (true)
                                                {
                                                    if (!(((third_index) < (count))))
                                                        break;
#line 645 "GeometryModule.cs"
                                                    {
#line 646 "GeometryModule.cs"
                                                        float center_x;
#line 647 "GeometryModule.cs"
                                                        float center_y;
#line 648 "GeometryModule.cs"
                                                        float radius_square;
#line 649 "GeometryModule.cs"
#line 651 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_176 = &(center_x);
#line 651 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_177 = &(center_y);
#line 651 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_178 = &(radius_square);
#line 649 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_179 = mathblocks_geometry_try_circumcircle(a, first_index, second_index, third_index, csharp2cuda_temp_176, csharp2cuda_temp_177, csharp2cuda_temp_178);
                                                        if ((!(csharp2cuda_temp_179)))
#line 652 "GeometryModule.cs"
                                                        {
#line 653 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 655 "GeometryModule.cs"
                                                        bool empty = true;
#line 656 "GeometryModule.cs"
                                                        {
#line 656 "GeometryModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
                                                                if (!(((index) < (count))))
                                                                    break;
#line 657 "GeometryModule.cs"
                                                                {
#line 658 "GeometryModule.cs"
#line 658 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_181;
#line 658 "GeometryModule.cs"
                                                                    if (!(((index) == (first_index))))
                                                                    {
#line 658 "GeometryModule.cs"
                                                                        csharp2cuda_temp_181 = ((index) == (second_index));
                                                                    }
                                                                    else
                                                                    {
#line 658 "GeometryModule.cs"
                                                                        csharp2cuda_temp_181 = true;
                                                                    }
#line 658 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_182;
#line 658 "GeometryModule.cs"
                                                                    if (!(csharp2cuda_temp_181))
                                                                    {
#line 658 "GeometryModule.cs"
                                                                        csharp2cuda_temp_182 = ((index) == (third_index));
                                                                    }
                                                                    else
                                                                    {
#line 658 "GeometryModule.cs"
                                                                        csharp2cuda_temp_182 = true;
                                                                    }
                                                                    if (csharp2cuda_temp_182)
                                                                    {
#line 659 "GeometryModule.cs"
                                                                        goto csharp2cuda_for_continue_9;
                                                                    }
#line 660 "GeometryModule.cs"
                                                                    float csharp2cuda_temp_183 = (a)[csharp2cuda_i32_mul(2, index)];
#line 660 "GeometryModule.cs"
                                                                    float x = __fsub_rn(csharp2cuda_temp_183, center_x);
#line 661 "GeometryModule.cs"
                                                                    float csharp2cuda_temp_184 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 661 "GeometryModule.cs"
                                                                    float y = __fsub_rn(csharp2cuda_temp_184, center_y);
#line 662 "GeometryModule.cs"
                                                                    if (((__fadd_rn(__fmul_rn(x, x), __fmul_rn(y, y))) < (radius_square)))
#line 663 "GeometryModule.cs"
                                                                    {
#line 664 "GeometryModule.cs"
#line 664 "GeometryModule.cs"
                                                                        bool* csharp2cuda_temp_185 = &(empty);
                                                                        (*(csharp2cuda_temp_185) = false);
#line 665 "GeometryModule.cs"
                                                                        break;
                                                                    }
                                                                }
                                                                csharp2cuda_for_continue_9:
#line 656 "GeometryModule.cs"
                                                                int* csharp2cuda_temp_180 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_180));
                                                            }
                                                        }
#line 668 "GeometryModule.cs"
                                                        if ((!(empty)))
                                                        {
#line 669 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 670 "GeometryModule.cs"
#line 670 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_186 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), second_index)]);
                                                        (*(csharp2cuda_temp_186) = 1);
#line 671 "GeometryModule.cs"
#line 671 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_187 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_187) = 1);
#line 672 "GeometryModule.cs"
#line 672 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_188 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_188) = 1);
                                                    }
                                                    csharp2cuda_for_continue_10:
#line 644 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_175 = &(third_index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_175));
                                                }
                                            }
                                        }
#line 642 "GeometryModule.cs"
                                        int* csharp2cuda_temp_174 = &(second_index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_174));
                                    }
                                }
                            }
#line 640 "GeometryModule.cs"
                            int* csharp2cuda_temp_173 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_173));
                        }
                    }
#line 676 "GeometryModule.cs"
                    int edge_count = 0;
#line 677 "GeometryModule.cs"
                    {
#line 677 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 678 "GeometryModule.cs"
                            {
#line 678 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (count))))
                                        break;
#line 679 "GeometryModule.cs"
#line 679 "GeometryModule.cs"
                                    int* csharp2cuda_temp_191 = &(edge_count);
#line 679 "GeometryModule.cs"
                                    int csharp2cuda_temp_192 = *(csharp2cuda_temp_191);
#line 679 "GeometryModule.cs"
                                    int csharp2cuda_temp_193 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                    (*(csharp2cuda_temp_191) = csharp2cuda_i32_add(csharp2cuda_temp_192, csharp2cuda_temp_193));
#line 678 "GeometryModule.cs"
                                    int* csharp2cuda_temp_190 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
                                }
                            }
#line 677 "GeometryModule.cs"
                            int* csharp2cuda_temp_189 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_189));
                        }
                    }
#line 680 "GeometryModule.cs"
                    if (((edge_count) == (0)))
#line 681 "GeometryModule.cs"
                    {
#line 682 "GeometryModule.cs"
                        mathblocks_geometry_index_order(a, count, ordered, csharp2cuda_pointer_add(ordered, count));
#line 683 "GeometryModule.cs"
                        {
#line 683 "GeometryModule.cs"
                            int index = 1;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 684 "GeometryModule.cs"
                                {
#line 685 "GeometryModule.cs"
                                    int csharp2cuda_temp_195 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 685 "GeometryModule.cs"
                                    int csharp2cuda_temp_196 = (ordered)[index];
#line 685 "GeometryModule.cs"
                                    int csharp2cuda_temp_197;
#line 685 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_195) < (csharp2cuda_temp_196)))
                                    {
#line 685 "GeometryModule.cs"
                                        csharp2cuda_temp_197 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
                                    else
                                    {
#line 685 "GeometryModule.cs"
                                        csharp2cuda_temp_197 = (ordered)[index];
                                    }
#line 685 "GeometryModule.cs"
                                    int left = csharp2cuda_temp_197;
#line 688 "GeometryModule.cs"
                                    int csharp2cuda_temp_198 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 688 "GeometryModule.cs"
                                    int csharp2cuda_temp_199 = (ordered)[index];
#line 688 "GeometryModule.cs"
                                    int csharp2cuda_temp_200;
#line 688 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_198) < (csharp2cuda_temp_199)))
                                    {
#line 688 "GeometryModule.cs"
                                        csharp2cuda_temp_200 = (ordered)[index];
                                    }
                                    else
                                    {
#line 688 "GeometryModule.cs"
                                        csharp2cuda_temp_200 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
#line 688 "GeometryModule.cs"
                                    int right = csharp2cuda_temp_200;
#line 691 "GeometryModule.cs"
#line 691 "GeometryModule.cs"
                                    int* csharp2cuda_temp_201 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)]);
                                    (*(csharp2cuda_temp_201) = 1);
                                }
#line 683 "GeometryModule.cs"
                                int* csharp2cuda_temp_194 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_194));
                            }
                        }
                    }
#line 694 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_202 = (output)->data_pointer;
#line 694 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_202));
#line 695 "GeometryModule.cs"
#line 695 "GeometryModule.cs"
                    int* csharp2cuda_temp_203 = &(edge_count);
                    (*(csharp2cuda_temp_203) = 0);
#line 696 "GeometryModule.cs"
                    {
#line 696 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 697 "GeometryModule.cs"
                            {
#line 698 "GeometryModule.cs"
                                {
#line 698 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
                                        if (!(((right) < (count))))
                                            break;
#line 699 "GeometryModule.cs"
                                        {
#line 700 "GeometryModule.cs"
#line 700 "GeometryModule.cs"
                                            int csharp2cuda_temp_206 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                            if ((!(((csharp2cuda_temp_206) != 0))))
                                            {
#line 701 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_16;
                                            }
#line 702 "GeometryModule.cs"
#line 702 "GeometryModule.cs"
                                            bool csharp2cuda_temp_207 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_207)))
#line 703 "GeometryModule.cs"
                                            {
#line 704 "GeometryModule.cs"
#line 704 "GeometryModule.cs"
                                                int* csharp2cuda_temp_208 = &((output)->count);
#line 704 "GeometryModule.cs"
                                                int csharp2cuda_temp_209 = (output)->capacity;
#line 704 "GeometryModule.cs"
                                                int csharp2cuda_temp_210;
#line 704 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_209) == (2147483647)))
                                                {
#line 704 "GeometryModule.cs"
                                                    csharp2cuda_temp_210 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 706 "GeometryModule.cs"
                                                    int csharp2cuda_temp_211 = (output)->capacity;
#line 704 "GeometryModule.cs"
                                                    csharp2cuda_temp_210 = csharp2cuda_i32_add(csharp2cuda_temp_211, 1);
                                                }
                                                (*(csharp2cuda_temp_208) = csharp2cuda_temp_210);
#line 707 "GeometryModule.cs"
#line 707 "GeometryModule.cs"
                                                int* csharp2cuda_temp_212 = &((output)->valid);
                                                (*(csharp2cuda_temp_212) = 0);
#line 708 "GeometryModule.cs"
                                                break;
                                            }
#line 710 "GeometryModule.cs"
#line 710 "GeometryModule.cs"
                                            int* csharp2cuda_temp_213 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_213) = left);
#line 711 "GeometryModule.cs"
#line 711 "GeometryModule.cs"
                                            int* csharp2cuda_temp_214 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_214) = right);
#line 712 "GeometryModule.cs"
#line 712 "GeometryModule.cs"
                                            float* csharp2cuda_temp_215 = &(((edges)[edge_count]).weight);
#line 712 "GeometryModule.cs"
                                            float csharp2cuda_temp_216 = mathblocks_geometry_distance(a, left, a, right);
                                            (*(csharp2cuda_temp_215) = csharp2cuda_temp_216);
#line 713 "GeometryModule.cs"
#line 713 "GeometryModule.cs"
                                            float csharp2cuda_temp_217 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_217))))
                                            {
#line 713 "GeometryModule.cs"
#line 713 "GeometryModule.cs"
                                                int* csharp2cuda_temp_218 = &((output)->valid);
                                                (*(csharp2cuda_temp_218) = 0);
                                            }
#line 714 "GeometryModule.cs"
#line 714 "GeometryModule.cs"
                                            int* csharp2cuda_temp_219 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_219));
                                        }
                                        csharp2cuda_for_continue_16:
#line 698 "GeometryModule.cs"
                                        int* csharp2cuda_temp_205 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_205));
                                    }
                                }
                            }
#line 696 "GeometryModule.cs"
                            int* csharp2cuda_temp_204 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_204));
                        }
                    }
#line 717 "GeometryModule.cs"
#line 717 "GeometryModule.cs"
                    int* csharp2cuda_temp_220 = &((output)->rows);
                    (*(csharp2cuda_temp_220) = count);
#line 718 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 719 "GeometryModule.cs"
#line 719 "GeometryModule.cs"
                        int* csharp2cuda_temp_221 = &((output)->count);
                        (*(csharp2cuda_temp_221) = edge_count);
                    }
#line 720 "GeometryModule.cs"
                    break;
                }
#line 722 "GeometryModule.cs"
            case 6:
#line 723 "GeometryModule.cs"
#line 723 "GeometryModule.cs"
                int csharp2cuda_temp_222 = (first)->count;
                if (((csharp2cuda_temp_222) <= (0)))
#line 724 "GeometryModule.cs"
                {
#line 725 "GeometryModule.cs"
#line 725 "GeometryModule.cs"
                    int* csharp2cuda_temp_223 = &((output)->valid);
                    (*(csharp2cuda_temp_223) = 0);
#line 726 "GeometryModule.cs"
                    break;
                }
#line 728 "GeometryModule.cs"
                {
#line 729 "GeometryModule.cs"
                    float maximum = 0.0f;
#line 730 "GeometryModule.cs"
                    {
#line 730 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 730 "GeometryModule.cs"
                            int csharp2cuda_temp_225 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_225))))
                                break;
#line 731 "GeometryModule.cs"
                            {
#line 731 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
#line 731 "GeometryModule.cs"
                                    int csharp2cuda_temp_227 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_227))))
                                        break;
#line 732 "GeometryModule.cs"
                                    {
#line 733 "GeometryModule.cs"
                                        float distance = mathblocks_geometry_distance(a, left, a, right);
#line 734 "GeometryModule.cs"
#line 734 "GeometryModule.cs"
                                        float* csharp2cuda_temp_228 = &(maximum);
#line 734 "GeometryModule.cs"
                                        float csharp2cuda_temp_229;
#line 734 "GeometryModule.cs"
                                        if (((maximum) > (distance)))
                                        {
#line 734 "GeometryModule.cs"
                                            csharp2cuda_temp_229 = maximum;
                                        }
                                        else
                                        {
#line 734 "GeometryModule.cs"
                                            csharp2cuda_temp_229 = distance;
                                        }
                                        (*(csharp2cuda_temp_228) = csharp2cuda_temp_229);
                                    }
#line 731 "GeometryModule.cs"
                                    int* csharp2cuda_temp_226 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_226));
                                }
                            }
#line 730 "GeometryModule.cs"
                            int* csharp2cuda_temp_224 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_224));
                        }
                    }
#line 736 "GeometryModule.cs"
#line 736 "GeometryModule.cs"
                    float* csharp2cuda_temp_230 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_230) = maximum);
#line 737 "GeometryModule.cs"
                    break;
                }
#line 739 "GeometryModule.cs"
            case 7:
#line 740 "GeometryModule.cs"
#line 740 "GeometryModule.cs"
                int csharp2cuda_temp_231 = (first)->count;
#line 740 "GeometryModule.cs"
                bool csharp2cuda_temp_232;
#line 740 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_231) <= (0))))
                {
#line 740 "GeometryModule.cs"
                    int csharp2cuda_temp_233 = (second)->count;
#line 740 "GeometryModule.cs"
                    csharp2cuda_temp_232 = ((csharp2cuda_temp_233) <= (0));
                }
                else
                {
#line 740 "GeometryModule.cs"
                    csharp2cuda_temp_232 = true;
                }
#line 740 "GeometryModule.cs"
                bool csharp2cuda_temp_234;
#line 740 "GeometryModule.cs"
                if (!(csharp2cuda_temp_232))
                {
#line 740 "GeometryModule.cs"
                    csharp2cuda_temp_234 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 740 "GeometryModule.cs"
                    csharp2cuda_temp_234 = true;
                }
                if (csharp2cuda_temp_234)
#line 741 "GeometryModule.cs"
                {
#line 742 "GeometryModule.cs"
#line 742 "GeometryModule.cs"
                    int* csharp2cuda_temp_235 = &((output)->valid);
                    (*(csharp2cuda_temp_235) = 0);
#line 743 "GeometryModule.cs"
                    break;
                }
#line 745 "GeometryModule.cs"
                {
#line 746 "GeometryModule.cs"
                    {
#line 746 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 746 "GeometryModule.cs"
                            int csharp2cuda_temp_237 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_237))))
                                break;
#line 747 "GeometryModule.cs"
                            {
#line 748 "GeometryModule.cs"
                                {
#line 748 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 748 "GeometryModule.cs"
                                        int csharp2cuda_temp_239 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_239))))
                                            break;
#line 749 "GeometryModule.cs"
                                        {
#line 750 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(a, left, b, right);
#line 751 "GeometryModule.cs"
                                            int csharp2cuda_temp_240 = (second)->count;
#line 751 "GeometryModule.cs"
                                            int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_240), right);
#line 752 "GeometryModule.cs"
#line 752 "GeometryModule.cs"
                                            bool csharp2cuda_temp_241;
#line 752 "GeometryModule.cs"
                                            if (((left) == (0)))
                                            {
#line 752 "GeometryModule.cs"
                                                csharp2cuda_temp_241 = ((right) == (0));
                                            }
                                            else
                                            {
#line 752 "GeometryModule.cs"
                                                csharp2cuda_temp_241 = false;
                                            }
                                            if (csharp2cuda_temp_241)
                                            {
#line 753 "GeometryModule.cs"
#line 753 "GeometryModule.cs"
                                                float* csharp2cuda_temp_242 = &((scratch)[0]);
                                                (*(csharp2cuda_temp_242) = distance);
                                            }
                                            else
                                            {
#line 754 "GeometryModule.cs"
                                                if (((left) == (0)))
                                                {
#line 755 "GeometryModule.cs"
#line 755 "GeometryModule.cs"
                                                    float* csharp2cuda_temp_243 = &((scratch)[right]);
#line 755 "GeometryModule.cs"
                                                    float csharp2cuda_temp_244 = (scratch)[csharp2cuda_i32_sub(right, 1)];
#line 755 "GeometryModule.cs"
                                                    float csharp2cuda_temp_245;
#line 755 "GeometryModule.cs"
                                                    if (((csharp2cuda_temp_244) > (distance)))
                                                    {
#line 755 "GeometryModule.cs"
                                                        csharp2cuda_temp_245 = (scratch)[csharp2cuda_i32_sub(right, 1)];
                                                    }
                                                    else
                                                    {
#line 755 "GeometryModule.cs"
                                                        csharp2cuda_temp_245 = distance;
                                                    }
                                                    (*(csharp2cuda_temp_243) = csharp2cuda_temp_245);
                                                }
                                                else
                                                {
#line 758 "GeometryModule.cs"
                                                    if (((right) == (0)))
                                                    {
#line 759 "GeometryModule.cs"
#line 759 "GeometryModule.cs"
                                                        int csharp2cuda_temp_246 = (second)->count;
#line 759 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_247 = &((scratch)[csharp2cuda_i32_mul(left, csharp2cuda_temp_246)]);
#line 759 "GeometryModule.cs"
                                                        int csharp2cuda_temp_248 = (second)->count;
#line 759 "GeometryModule.cs"
                                                        float csharp2cuda_temp_249 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_248)];
#line 759 "GeometryModule.cs"
                                                        float csharp2cuda_temp_250;
#line 759 "GeometryModule.cs"
                                                        if (((csharp2cuda_temp_249) > (distance)))
                                                        {
#line 760 "GeometryModule.cs"
                                                            int csharp2cuda_temp_251 = (second)->count;
#line 759 "GeometryModule.cs"
                                                            csharp2cuda_temp_250 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_251)];
                                                        }
                                                        else
                                                        {
#line 759 "GeometryModule.cs"
                                                            csharp2cuda_temp_250 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_247) = csharp2cuda_temp_250);
                                                    }
                                                    else
#line 763 "GeometryModule.cs"
                                                    {
#line 764 "GeometryModule.cs"
                                                        int csharp2cuda_temp_252 = (second)->count;
#line 764 "GeometryModule.cs"
                                                        float preceding = (scratch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_252), right)];
#line 765 "GeometryModule.cs"
                                                        int csharp2cuda_temp_253 = (second)->count;
#line 765 "GeometryModule.cs"
                                                        float candidate = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_253), right), 1)];
#line 766 "GeometryModule.cs"
#line 766 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_254 = &(preceding);
#line 766 "GeometryModule.cs"
                                                        float csharp2cuda_temp_255;
#line 766 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 766 "GeometryModule.cs"
                                                            csharp2cuda_temp_255 = preceding;
                                                        }
                                                        else
                                                        {
#line 766 "GeometryModule.cs"
                                                            csharp2cuda_temp_255 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
#line 767 "GeometryModule.cs"
#line 767 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_256 = &(candidate);
#line 767 "GeometryModule.cs"
                                                        int csharp2cuda_temp_257 = (second)->count;
#line 767 "GeometryModule.cs"
                                                        float csharp2cuda_temp_258 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_257), right), 1)];
                                                        (*(csharp2cuda_temp_256) = csharp2cuda_temp_258);
#line 768 "GeometryModule.cs"
#line 768 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_259 = &(preceding);
#line 768 "GeometryModule.cs"
                                                        float csharp2cuda_temp_260;
#line 768 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 768 "GeometryModule.cs"
                                                            csharp2cuda_temp_260 = preceding;
                                                        }
                                                        else
                                                        {
#line 768 "GeometryModule.cs"
                                                            csharp2cuda_temp_260 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_259) = csharp2cuda_temp_260);
#line 769 "GeometryModule.cs"
#line 769 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_261 = &((scratch)[target]);
#line 769 "GeometryModule.cs"
                                                        float csharp2cuda_temp_262;
#line 769 "GeometryModule.cs"
                                                        if (((preceding) > (distance)))
                                                        {
#line 769 "GeometryModule.cs"
                                                            csharp2cuda_temp_262 = preceding;
                                                        }
                                                        else
                                                        {
#line 769 "GeometryModule.cs"
                                                            csharp2cuda_temp_262 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_261) = csharp2cuda_temp_262);
                                                    }
                                                }
                                            }
                                        }
#line 748 "GeometryModule.cs"
                                        int* csharp2cuda_temp_238 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_238));
                                    }
                                }
                            }
#line 746 "GeometryModule.cs"
                            int* csharp2cuda_temp_236 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_236));
                        }
                    }
#line 773 "GeometryModule.cs"
#line 773 "GeometryModule.cs"
                    float* csharp2cuda_temp_263 = &((output)->scalar_value);
#line 773 "GeometryModule.cs"
                    int csharp2cuda_temp_264 = (first)->count;
#line 773 "GeometryModule.cs"
                    int csharp2cuda_temp_265 = (second)->count;
#line 773 "GeometryModule.cs"
                    float csharp2cuda_temp_266 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(csharp2cuda_temp_264, csharp2cuda_temp_265), 1)];
                    (*(csharp2cuda_temp_263) = csharp2cuda_temp_266);
#line 774 "GeometryModule.cs"
                    break;
                }
#line 776 "GeometryModule.cs"
            case 8:
#line 777 "GeometryModule.cs"
#line 777 "GeometryModule.cs"
                int csharp2cuda_temp_267 = (first)->count;
#line 777 "GeometryModule.cs"
                bool csharp2cuda_temp_268;
#line 777 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_267) <= (0))))
                {
#line 777 "GeometryModule.cs"
                    int csharp2cuda_temp_269 = (second)->count;
#line 777 "GeometryModule.cs"
                    csharp2cuda_temp_268 = ((csharp2cuda_temp_269) <= (0));
                }
                else
                {
#line 777 "GeometryModule.cs"
                    csharp2cuda_temp_268 = true;
                }
                if (csharp2cuda_temp_268)
                {
#line 778 "GeometryModule.cs"
#line 778 "GeometryModule.cs"
                    int* csharp2cuda_temp_270 = &((output)->valid);
                    (*(csharp2cuda_temp_270) = 0);
                }
                else
                {
#line 780 "GeometryModule.cs"
#line 780 "GeometryModule.cs"
                    float* csharp2cuda_temp_271 = &((output)->scalar_value);
#line 780 "GeometryModule.cs"
                    float csharp2cuda_temp_272 = mathblocks_geometry_distance(a, 0, b, 0);
                    (*(csharp2cuda_temp_271) = csharp2cuda_temp_272);
                }
#line 781 "GeometryModule.cs"
                break;
#line 782 "GeometryModule.cs"
            case 9:
#line 783 "GeometryModule.cs"
#line 783 "GeometryModule.cs"
                int csharp2cuda_temp_273 = (first)->count;
#line 783 "GeometryModule.cs"
                bool csharp2cuda_temp_274;
#line 783 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_273) <= (0))))
                {
#line 783 "GeometryModule.cs"
                    int csharp2cuda_temp_275 = (first)->count;
#line 783 "GeometryModule.cs"
                    int csharp2cuda_temp_276 = (second)->count;
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_274 = ((csharp2cuda_temp_275) != (csharp2cuda_temp_276));
                }
                else
                {
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_274 = true;
                }
#line 783 "GeometryModule.cs"
                bool csharp2cuda_temp_277;
#line 783 "GeometryModule.cs"
                if (!(csharp2cuda_temp_274))
                {
#line 784 "GeometryModule.cs"
                    int csharp2cuda_temp_278 = (first)->count;
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_277 = (!(mathblocks_probability_distribution(a, csharp2cuda_temp_278)));
                }
                else
                {
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_277 = true;
                }
#line 783 "GeometryModule.cs"
                bool csharp2cuda_temp_279;
#line 783 "GeometryModule.cs"
                if (!(csharp2cuda_temp_277))
                {
#line 785 "GeometryModule.cs"
                    int csharp2cuda_temp_280 = (second)->count;
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_279 = (!(mathblocks_probability_distribution(b, csharp2cuda_temp_280)));
                }
                else
                {
#line 783 "GeometryModule.cs"
                    csharp2cuda_temp_279 = true;
                }
                if (csharp2cuda_temp_279)
#line 786 "GeometryModule.cs"
                {
#line 787 "GeometryModule.cs"
#line 787 "GeometryModule.cs"
                    int* csharp2cuda_temp_281 = &((output)->valid);
                    (*(csharp2cuda_temp_281) = 0);
#line 788 "GeometryModule.cs"
                    break;
                }
#line 790 "GeometryModule.cs"
                {
#line 791 "GeometryModule.cs"
                    float affinity = 0.0f;
#line 792 "GeometryModule.cs"
                    {
#line 792 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 792 "GeometryModule.cs"
                            int csharp2cuda_temp_283 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_283))))
                                break;
#line 793 "GeometryModule.cs"
#line 793 "GeometryModule.cs"
                            float* csharp2cuda_temp_284 = &(affinity);
#line 793 "GeometryModule.cs"
                            float csharp2cuda_temp_285 = *(csharp2cuda_temp_284);
#line 793 "GeometryModule.cs"
                            float csharp2cuda_temp_286 = (a)[index];
#line 793 "GeometryModule.cs"
                            float csharp2cuda_temp_287 = (b)[index];
                            (*(csharp2cuda_temp_284) = __fadd_rn(csharp2cuda_temp_285, mathblocks_square_root(__fmul_rn(csharp2cuda_temp_286, csharp2cuda_temp_287))));
#line 792 "GeometryModule.cs"
                            int* csharp2cuda_temp_282 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_282));
                        }
                    }
#line 794 "GeometryModule.cs"
#line 794 "GeometryModule.cs"
                    float* csharp2cuda_temp_288 = &(affinity);
#line 794 "GeometryModule.cs"
                    float csharp2cuda_temp_289;
#line 794 "GeometryModule.cs"
                    if (((affinity) < ((-(1.0f)))))
                    {
#line 794 "GeometryModule.cs"
                        csharp2cuda_temp_289 = (-(1.0f));
                    }
                    else
                    {
#line 794 "GeometryModule.cs"
                        float csharp2cuda_temp_290;
#line 794 "GeometryModule.cs"
                        if (((affinity) > (1.0f)))
                        {
#line 794 "GeometryModule.cs"
                            csharp2cuda_temp_290 = 1.0f;
                        }
                        else
                        {
#line 794 "GeometryModule.cs"
                            csharp2cuda_temp_290 = affinity;
                        }
#line 794 "GeometryModule.cs"
                        csharp2cuda_temp_289 = csharp2cuda_temp_290;
                    }
                    (*(csharp2cuda_temp_288) = csharp2cuda_temp_289);
#line 795 "GeometryModule.cs"
#line 795 "GeometryModule.cs"
                    float* csharp2cuda_temp_291 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_291) = __fmul_rn(2.0f, mathblocks_arc_cosine(affinity)));
#line 796 "GeometryModule.cs"
                    break;
                }
#line 798 "GeometryModule.cs"
            case 10:
#line 799 "GeometryModule.cs"
#line 799 "GeometryModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
                if (((csharp2cuda_temp_292) < (2)))
#line 800 "GeometryModule.cs"
                {
#line 801 "GeometryModule.cs"
#line 801 "GeometryModule.cs"
                    int* csharp2cuda_temp_293 = &((output)->valid);
                    (*(csharp2cuda_temp_293) = 0);
#line 802 "GeometryModule.cs"
                    break;
                }
#line 804 "GeometryModule.cs"
                {
#line 805 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_294 = (output)->data_pointer;
#line 805 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_294));
#line 806 "GeometryModule.cs"
                    int edge_count = 0;
#line 807 "GeometryModule.cs"
                    {
#line 807 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 807 "GeometryModule.cs"
                            int csharp2cuda_temp_296 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_296))))
                                break;
#line 808 "GeometryModule.cs"
                            {
#line 809 "GeometryModule.cs"
                                {
#line 809 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
#line 809 "GeometryModule.cs"
                                        int csharp2cuda_temp_298 = (first)->count;
                                        if (!(((right) < (csharp2cuda_temp_298))))
                                            break;
#line 810 "GeometryModule.cs"
                                        {
#line 811 "GeometryModule.cs"
                                            float csharp2cuda_temp_299 = (a)[csharp2cuda_i32_mul(2, left)];
#line 811 "GeometryModule.cs"
                                            float csharp2cuda_temp_300 = (a)[csharp2cuda_i32_mul(2, right)];
#line 811 "GeometryModule.cs"
                                            float center_x = __fdiv_rn(__fadd_rn(csharp2cuda_temp_299, csharp2cuda_temp_300), 2.0f);
#line 812 "GeometryModule.cs"
                                            float csharp2cuda_temp_301 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 812 "GeometryModule.cs"
                                            float csharp2cuda_temp_302 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 812 "GeometryModule.cs"
                                            float center_y = __fdiv_rn(__fadd_rn(csharp2cuda_temp_301, csharp2cuda_temp_302), 2.0f);
#line 813 "GeometryModule.cs"
                                            float csharp2cuda_temp_303 = mathblocks_geometry_distance(a, left, a, right);
#line 813 "GeometryModule.cs"
                                            float radius = __fdiv_rn(csharp2cuda_temp_303, 2.0f);
#line 814 "GeometryModule.cs"
                                            bool empty = true;
#line 815 "GeometryModule.cs"
                                            {
#line 815 "GeometryModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
#line 815 "GeometryModule.cs"
                                                    int csharp2cuda_temp_305 = (first)->count;
                                                    if (!(((index) < (csharp2cuda_temp_305))))
                                                        break;
#line 816 "GeometryModule.cs"
                                                    {
#line 817 "GeometryModule.cs"
#line 817 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_306;
#line 817 "GeometryModule.cs"
                                                        if (((index) != (left)))
                                                        {
#line 817 "GeometryModule.cs"
                                                            csharp2cuda_temp_306 = ((index) != (right));
                                                        }
                                                        else
                                                        {
#line 817 "GeometryModule.cs"
                                                            csharp2cuda_temp_306 = false;
                                                        }
#line 817 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_307;
#line 817 "GeometryModule.cs"
                                                        if (csharp2cuda_temp_306)
                                                        {
#line 819 "GeometryModule.cs"
                                                            float csharp2cuda_temp_308 = (a)[csharp2cuda_i32_mul(2, index)];
#line 819 "GeometryModule.cs"
                                                            float csharp2cuda_temp_309 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 817 "GeometryModule.cs"
                                                            csharp2cuda_temp_307 = ((mathblocks_geometry_distance_coordinates(csharp2cuda_temp_308, csharp2cuda_temp_309, center_x, center_y)) < (radius));
                                                        }
                                                        else
                                                        {
#line 817 "GeometryModule.cs"
                                                            csharp2cuda_temp_307 = false;
                                                        }
                                                        if (csharp2cuda_temp_307)
#line 820 "GeometryModule.cs"
                                                        {
#line 821 "GeometryModule.cs"
#line 821 "GeometryModule.cs"
                                                            bool* csharp2cuda_temp_310 = &(empty);
                                                            (*(csharp2cuda_temp_310) = false);
#line 822 "GeometryModule.cs"
                                                            break;
                                                        }
                                                    }
#line 815 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_304 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_304));
                                                }
                                            }
#line 825 "GeometryModule.cs"
                                            if ((!(empty)))
                                            {
#line 826 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_24;
                                            }
#line 827 "GeometryModule.cs"
#line 827 "GeometryModule.cs"
                                            bool csharp2cuda_temp_311 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_311)))
#line 828 "GeometryModule.cs"
                                            {
#line 829 "GeometryModule.cs"
#line 829 "GeometryModule.cs"
                                                int* csharp2cuda_temp_312 = &((output)->count);
#line 829 "GeometryModule.cs"
                                                int csharp2cuda_temp_313 = (output)->capacity;
#line 829 "GeometryModule.cs"
                                                int csharp2cuda_temp_314;
#line 829 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_313) == (2147483647)))
                                                {
#line 829 "GeometryModule.cs"
                                                    csharp2cuda_temp_314 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 831 "GeometryModule.cs"
                                                    int csharp2cuda_temp_315 = (output)->capacity;
#line 829 "GeometryModule.cs"
                                                    csharp2cuda_temp_314 = csharp2cuda_i32_add(csharp2cuda_temp_315, 1);
                                                }
                                                (*(csharp2cuda_temp_312) = csharp2cuda_temp_314);
#line 832 "GeometryModule.cs"
#line 832 "GeometryModule.cs"
                                                int* csharp2cuda_temp_316 = &((output)->valid);
                                                (*(csharp2cuda_temp_316) = 0);
#line 833 "GeometryModule.cs"
                                                break;
                                            }
#line 835 "GeometryModule.cs"
#line 835 "GeometryModule.cs"
                                            int* csharp2cuda_temp_317 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_317) = left);
#line 836 "GeometryModule.cs"
#line 836 "GeometryModule.cs"
                                            int* csharp2cuda_temp_318 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_318) = right);
#line 837 "GeometryModule.cs"
#line 837 "GeometryModule.cs"
                                            float* csharp2cuda_temp_319 = &(((edges)[edge_count]).weight);
                                            (*(csharp2cuda_temp_319) = __fmul_rn(2.0f, radius));
#line 838 "GeometryModule.cs"
#line 838 "GeometryModule.cs"
                                            float csharp2cuda_temp_320 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_320))))
                                            {
#line 838 "GeometryModule.cs"
#line 838 "GeometryModule.cs"
                                                int* csharp2cuda_temp_321 = &((output)->valid);
                                                (*(csharp2cuda_temp_321) = 0);
                                            }
#line 839 "GeometryModule.cs"
#line 839 "GeometryModule.cs"
                                            int* csharp2cuda_temp_322 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_322));
                                        }
                                        csharp2cuda_for_continue_24:
#line 809 "GeometryModule.cs"
                                        int* csharp2cuda_temp_297 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_297));
                                    }
                                }
                            }
#line 807 "GeometryModule.cs"
                            int* csharp2cuda_temp_295 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_295));
                        }
                    }
#line 842 "GeometryModule.cs"
#line 842 "GeometryModule.cs"
                    int* csharp2cuda_temp_323 = &((output)->rows);
#line 842 "GeometryModule.cs"
                    int csharp2cuda_temp_324 = (first)->count;
                    (*(csharp2cuda_temp_323) = csharp2cuda_temp_324);
#line 843 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 844 "GeometryModule.cs"
#line 844 "GeometryModule.cs"
                        int* csharp2cuda_temp_325 = &((output)->count);
                        (*(csharp2cuda_temp_325) = edge_count);
                    }
#line 845 "GeometryModule.cs"
                    break;
                }
#line 847 "GeometryModule.cs"
            case 11:
#line 848 "GeometryModule.cs"
#line 848 "GeometryModule.cs"
                int csharp2cuda_temp_326 = (first)->count;
#line 848 "GeometryModule.cs"
                bool csharp2cuda_temp_327;
#line 848 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_326) <= (0))))
                {
#line 848 "GeometryModule.cs"
                    int csharp2cuda_temp_328 = (second)->count;
#line 848 "GeometryModule.cs"
                    csharp2cuda_temp_327 = ((csharp2cuda_temp_328) != (1));
                }
                else
                {
#line 848 "GeometryModule.cs"
                    csharp2cuda_temp_327 = true;
                }
                if (csharp2cuda_temp_327)
#line 849 "GeometryModule.cs"
                {
#line 850 "GeometryModule.cs"
#line 850 "GeometryModule.cs"
                    int* csharp2cuda_temp_329 = &((output)->valid);
                    (*(csharp2cuda_temp_329) = 0);
#line 851 "GeometryModule.cs"
                    break;
                }
#line 853 "GeometryModule.cs"
                {
#line 854 "GeometryModule.cs"
                    float point_x = (b)[0];
#line 855 "GeometryModule.cs"
                    float point_y = (b)[1];
#line 856 "GeometryModule.cs"
                    int coincident = 0;
#line 857 "GeometryModule.cs"
                    int vector_count = 0;
#line 858 "GeometryModule.cs"
                    {
#line 858 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 858 "GeometryModule.cs"
                            int csharp2cuda_temp_331 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_331))))
                                break;
#line 859 "GeometryModule.cs"
                            {
#line 860 "GeometryModule.cs"
                                float csharp2cuda_temp_332 = (a)[csharp2cuda_i32_mul(2, index)];
#line 860 "GeometryModule.cs"
                                float x = __fsub_rn(csharp2cuda_temp_332, point_x);
#line 861 "GeometryModule.cs"
                                float csharp2cuda_temp_333 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 861 "GeometryModule.cs"
                                float y = __fsub_rn(csharp2cuda_temp_333, point_y);
#line 862 "GeometryModule.cs"
#line 862 "GeometryModule.cs"
                                bool csharp2cuda_temp_334;
#line 862 "GeometryModule.cs"
                                if (((x) == (0.0f)))
                                {
#line 862 "GeometryModule.cs"
                                    csharp2cuda_temp_334 = ((y) == (0.0f));
                                }
                                else
                                {
#line 862 "GeometryModule.cs"
                                    csharp2cuda_temp_334 = false;
                                }
                                if (csharp2cuda_temp_334)
                                {
#line 863 "GeometryModule.cs"
#line 863 "GeometryModule.cs"
                                    int* csharp2cuda_temp_335 = &(coincident);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                                }
                                else
                                {
#line 865 "GeometryModule.cs"
#line 865 "GeometryModule.cs"
                                    int* csharp2cuda_temp_336 = &(vector_count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
                                }
                            }
#line 858 "GeometryModule.cs"
                            int* csharp2cuda_temp_330 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                        }
                    }
#line 867 "GeometryModule.cs"
                    if (((vector_count) == (0)))
#line 868 "GeometryModule.cs"
                    {
#line 869 "GeometryModule.cs"
#line 869 "GeometryModule.cs"
                        float* csharp2cuda_temp_337 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_337) = 1.0f);
#line 870 "GeometryModule.cs"
                        break;
                    }
#line 872 "GeometryModule.cs"
                    int maximum = 0;
#line 873 "GeometryModule.cs"
                    {
#line 873 "GeometryModule.cs"
                        int pivot = 0;
                        while (true)
                        {
#line 873 "GeometryModule.cs"
                            int csharp2cuda_temp_339 = (first)->count;
                            if (!(((pivot) < (csharp2cuda_temp_339))))
                                break;
#line 874 "GeometryModule.cs"
                            {
#line 875 "GeometryModule.cs"
                                float csharp2cuda_temp_340 = (a)[csharp2cuda_i32_mul(2, pivot)];
#line 875 "GeometryModule.cs"
                                float pivot_x = __fsub_rn(csharp2cuda_temp_340, point_x);
#line 876 "GeometryModule.cs"
                                float csharp2cuda_temp_341 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, pivot), 1)];
#line 876 "GeometryModule.cs"
                                float pivot_y = __fsub_rn(csharp2cuda_temp_341, point_y);
#line 877 "GeometryModule.cs"
#line 877 "GeometryModule.cs"
                                bool csharp2cuda_temp_342;
#line 877 "GeometryModule.cs"
                                if (((pivot_x) == (0.0f)))
                                {
#line 877 "GeometryModule.cs"
                                    csharp2cuda_temp_342 = ((pivot_y) == (0.0f));
                                }
                                else
                                {
#line 877 "GeometryModule.cs"
                                    csharp2cuda_temp_342 = false;
                                }
                                if (csharp2cuda_temp_342)
                                {
#line 878 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_28;
                                }
#line 879 "GeometryModule.cs"
                                int count = 0;
#line 880 "GeometryModule.cs"
                                {
#line 880 "GeometryModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 880 "GeometryModule.cs"
                                        int csharp2cuda_temp_344 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_344))))
                                            break;
#line 881 "GeometryModule.cs"
                                        {
#line 882 "GeometryModule.cs"
                                            float csharp2cuda_temp_345 = (a)[csharp2cuda_i32_mul(2, index)];
#line 882 "GeometryModule.cs"
                                            float x = __fsub_rn(csharp2cuda_temp_345, point_x);
#line 883 "GeometryModule.cs"
                                            float csharp2cuda_temp_346 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 883 "GeometryModule.cs"
                                            float y = __fsub_rn(csharp2cuda_temp_346, point_y);
#line 884 "GeometryModule.cs"
#line 884 "GeometryModule.cs"
                                            bool csharp2cuda_temp_347;
#line 884 "GeometryModule.cs"
                                            if (((x) == (0.0f)))
                                            {
#line 884 "GeometryModule.cs"
                                                csharp2cuda_temp_347 = ((y) == (0.0f));
                                            }
                                            else
                                            {
#line 884 "GeometryModule.cs"
                                                csharp2cuda_temp_347 = false;
                                            }
                                            if (csharp2cuda_temp_347)
                                            {
#line 885 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_27;
                                            }
#line 886 "GeometryModule.cs"
                                            float cross = __fsub_rn(__fmul_rn(pivot_x, y), __fmul_rn(pivot_y, x));
#line 887 "GeometryModule.cs"
                                            float dot = __fadd_rn(__fmul_rn(pivot_x, x), __fmul_rn(pivot_y, y));
#line 889 "GeometryModule.cs"
#line 889 "GeometryModule.cs"
                                            bool csharp2cuda_temp_348;
#line 889 "GeometryModule.cs"
                                            if (!(isnan(cross)))
                                            {
#line 889 "GeometryModule.cs"
                                                csharp2cuda_temp_348 = isnan(dot);
                                            }
                                            else
                                            {
#line 889 "GeometryModule.cs"
                                                csharp2cuda_temp_348 = true;
                                            }
                                            if (csharp2cuda_temp_348)
                                            {
#line 890 "GeometryModule.cs"
#line 890 "GeometryModule.cs"
                                                int* csharp2cuda_temp_349 = &((output)->valid);
                                                (*(csharp2cuda_temp_349) = 0);
                                            }
#line 891 "GeometryModule.cs"
#line 891 "GeometryModule.cs"
                                            bool csharp2cuda_temp_350;
#line 891 "GeometryModule.cs"
                                            if (!(((cross) > (0.0f))))
                                            {
#line 891 "GeometryModule.cs"
                                                bool csharp2cuda_temp_351;
#line 891 "GeometryModule.cs"
                                                if (((cross) == (0.0f)))
                                                {
#line 891 "GeometryModule.cs"
                                                    csharp2cuda_temp_351 = ((dot) > (0.0f));
                                                }
                                                else
                                                {
#line 891 "GeometryModule.cs"
                                                    csharp2cuda_temp_351 = false;
                                                }
#line 891 "GeometryModule.cs"
                                                csharp2cuda_temp_350 = csharp2cuda_temp_351;
                                            }
                                            else
                                            {
#line 891 "GeometryModule.cs"
                                                csharp2cuda_temp_350 = true;
                                            }
                                            if (csharp2cuda_temp_350)
                                            {
#line 892 "GeometryModule.cs"
#line 892 "GeometryModule.cs"
                                                int* csharp2cuda_temp_352 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_352));
                                            }
                                        }
                                        csharp2cuda_for_continue_27:
#line 880 "GeometryModule.cs"
                                        int* csharp2cuda_temp_343 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_343));
                                    }
                                }
#line 894 "GeometryModule.cs"
#line 894 "GeometryModule.cs"
                                int* csharp2cuda_temp_353 = &(maximum);
#line 894 "GeometryModule.cs"
                                int csharp2cuda_temp_354;
#line 894 "GeometryModule.cs"
                                if (((maximum) > (count)))
                                {
#line 894 "GeometryModule.cs"
                                    csharp2cuda_temp_354 = maximum;
                                }
                                else
                                {
#line 894 "GeometryModule.cs"
                                    csharp2cuda_temp_354 = count;
                                }
                                (*(csharp2cuda_temp_353) = csharp2cuda_temp_354);
                            }
                            csharp2cuda_for_continue_28:
#line 873 "GeometryModule.cs"
                            int* csharp2cuda_temp_338 = &(pivot);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_338));
                        }
                    }
#line 896 "GeometryModule.cs"
#line 896 "GeometryModule.cs"
                    float* csharp2cuda_temp_355 = &((output)->scalar_value);
#line 897 "GeometryModule.cs"
                    int csharp2cuda_temp_356 = (first)->count;
#line 896 "GeometryModule.cs"
                    float csharp2cuda_temp_357 = __fdiv_rn(((float)(csharp2cuda_i32_sub(csharp2cuda_i32_add(coincident, vector_count), maximum))), ((float)(csharp2cuda_temp_356)));
                    (*(csharp2cuda_temp_355) = csharp2cuda_temp_357);
#line 898 "GeometryModule.cs"
                    break;
                }
#line 900 "GeometryModule.cs"
            case 12:
#line 901 "GeometryModule.cs"
#line 901 "GeometryModule.cs"
                int csharp2cuda_temp_358 = (first)->count;
#line 901 "GeometryModule.cs"
                bool csharp2cuda_temp_359;
#line 901 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_358) <= (0))))
                {
#line 901 "GeometryModule.cs"
                    int csharp2cuda_temp_360 = (second)->count;
#line 901 "GeometryModule.cs"
                    csharp2cuda_temp_359 = ((csharp2cuda_temp_360) <= (0));
                }
                else
                {
#line 901 "GeometryModule.cs"
                    csharp2cuda_temp_359 = true;
                }
                if (csharp2cuda_temp_359)
#line 902 "GeometryModule.cs"
                {
#line 903 "GeometryModule.cs"
#line 903 "GeometryModule.cs"
                    int* csharp2cuda_temp_361 = &((output)->valid);
                    (*(csharp2cuda_temp_361) = 0);
#line 904 "GeometryModule.cs"
                    break;
                }
#line 906 "GeometryModule.cs"
                {
#line 907 "GeometryModule.cs"
                    float directed_left = 0.0f;
#line 908 "GeometryModule.cs"
                    {
#line 908 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 908 "GeometryModule.cs"
                            int csharp2cuda_temp_363 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_363))))
                                break;
#line 909 "GeometryModule.cs"
                            {
#line 910 "GeometryModule.cs"
                                float minimum = mathblocks_positive_infinity();
#line 911 "GeometryModule.cs"
                                {
#line 911 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 911 "GeometryModule.cs"
                                        int csharp2cuda_temp_365 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_365))))
                                            break;
#line 912 "GeometryModule.cs"
                                        {
#line 913 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(a, left, b, right);
#line 914 "GeometryModule.cs"
#line 914 "GeometryModule.cs"
                                            float* csharp2cuda_temp_366 = &(minimum);
#line 914 "GeometryModule.cs"
                                            float csharp2cuda_temp_367;
#line 914 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 914 "GeometryModule.cs"
                                                csharp2cuda_temp_367 = minimum;
                                            }
                                            else
                                            {
#line 914 "GeometryModule.cs"
                                                csharp2cuda_temp_367 = distance;
                                            }
                                            (*(csharp2cuda_temp_366) = csharp2cuda_temp_367);
                                        }
#line 911 "GeometryModule.cs"
                                        int* csharp2cuda_temp_364 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_364));
                                    }
                                }
#line 916 "GeometryModule.cs"
#line 916 "GeometryModule.cs"
                                float* csharp2cuda_temp_368 = &(directed_left);
#line 916 "GeometryModule.cs"
                                float csharp2cuda_temp_369;
#line 916 "GeometryModule.cs"
                                if (((directed_left) > (minimum)))
                                {
#line 916 "GeometryModule.cs"
                                    csharp2cuda_temp_369 = directed_left;
                                }
                                else
                                {
#line 916 "GeometryModule.cs"
                                    csharp2cuda_temp_369 = minimum;
                                }
                                (*(csharp2cuda_temp_368) = csharp2cuda_temp_369);
                            }
#line 908 "GeometryModule.cs"
                            int* csharp2cuda_temp_362 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_362));
                        }
                    }
#line 918 "GeometryModule.cs"
                    float directed_right = 0.0f;
#line 919 "GeometryModule.cs"
                    {
#line 919 "GeometryModule.cs"
                        int right = 0;
                        while (true)
                        {
#line 919 "GeometryModule.cs"
                            int csharp2cuda_temp_371 = (second)->count;
                            if (!(((right) < (csharp2cuda_temp_371))))
                                break;
#line 920 "GeometryModule.cs"
                            {
#line 921 "GeometryModule.cs"
                                float minimum = mathblocks_positive_infinity();
#line 922 "GeometryModule.cs"
                                {
#line 922 "GeometryModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
#line 922 "GeometryModule.cs"
                                        int csharp2cuda_temp_373 = (first)->count;
                                        if (!(((left) < (csharp2cuda_temp_373))))
                                            break;
#line 923 "GeometryModule.cs"
                                        {
#line 924 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(b, right, a, left);
#line 925 "GeometryModule.cs"
#line 925 "GeometryModule.cs"
                                            float* csharp2cuda_temp_374 = &(minimum);
#line 925 "GeometryModule.cs"
                                            float csharp2cuda_temp_375;
#line 925 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 925 "GeometryModule.cs"
                                                csharp2cuda_temp_375 = minimum;
                                            }
                                            else
                                            {
#line 925 "GeometryModule.cs"
                                                csharp2cuda_temp_375 = distance;
                                            }
                                            (*(csharp2cuda_temp_374) = csharp2cuda_temp_375);
                                        }
#line 922 "GeometryModule.cs"
                                        int* csharp2cuda_temp_372 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_372));
                                    }
                                }
#line 927 "GeometryModule.cs"
#line 927 "GeometryModule.cs"
                                float* csharp2cuda_temp_376 = &(directed_right);
#line 927 "GeometryModule.cs"
                                float csharp2cuda_temp_377;
#line 927 "GeometryModule.cs"
                                if (((directed_right) > (minimum)))
                                {
#line 927 "GeometryModule.cs"
                                    csharp2cuda_temp_377 = directed_right;
                                }
                                else
                                {
#line 927 "GeometryModule.cs"
                                    csharp2cuda_temp_377 = minimum;
                                }
                                (*(csharp2cuda_temp_376) = csharp2cuda_temp_377);
                            }
#line 919 "GeometryModule.cs"
                            int* csharp2cuda_temp_370 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_370));
                        }
                    }
#line 929 "GeometryModule.cs"
#line 929 "GeometryModule.cs"
                    float* csharp2cuda_temp_378 = &((output)->scalar_value);
#line 929 "GeometryModule.cs"
                    float csharp2cuda_temp_379;
#line 929 "GeometryModule.cs"
                    if (((directed_left) > (directed_right)))
                    {
#line 929 "GeometryModule.cs"
                        csharp2cuda_temp_379 = directed_left;
                    }
                    else
                    {
#line 929 "GeometryModule.cs"
                        csharp2cuda_temp_379 = directed_right;
                    }
                    (*(csharp2cuda_temp_378) = csharp2cuda_temp_379);
#line 932 "GeometryModule.cs"
                    break;
                }
#line 934 "GeometryModule.cs"
            case 13:
            case 14:
#line 936 "GeometryModule.cs"
#line 936 "GeometryModule.cs"
                int csharp2cuda_temp_380 = (first)->count;
                if (((csharp2cuda_temp_380) <= (0)))
#line 937 "GeometryModule.cs"
                {
#line 938 "GeometryModule.cs"
#line 938 "GeometryModule.cs"
                    int* csharp2cuda_temp_381 = &((output)->valid);
                    (*(csharp2cuda_temp_381) = 0);
#line 939 "GeometryModule.cs"
                    break;
                }
#line 941 "GeometryModule.cs"
                {
#line 942 "GeometryModule.cs"
                    float total = 0.0f;
#line 943 "GeometryModule.cs"
                    int csharp2cuda_temp_382;
#line 943 "GeometryModule.cs"
                    if (((opcode) == (13)))
                    {
#line 943 "GeometryModule.cs"
                        csharp2cuda_temp_382 = 1;
                    }
                    else
                    {
#line 943 "GeometryModule.cs"
                        csharp2cuda_temp_382 = 0;
                    }
#line 943 "GeometryModule.cs"
                    int start = csharp2cuda_temp_382;
#line 944 "GeometryModule.cs"
                    {
#line 944 "GeometryModule.cs"
                        int index = start;
                        while (true)
                        {
#line 944 "GeometryModule.cs"
                            int csharp2cuda_temp_384 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_384))))
                                break;
#line 945 "GeometryModule.cs"
                            {
#line 946 "GeometryModule.cs"
                                int csharp2cuda_temp_385;
#line 946 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 946 "GeometryModule.cs"
                                    csharp2cuda_temp_385 = csharp2cuda_i32_sub(index, 1);
                                }
                                else
                                {
#line 946 "GeometryModule.cs"
                                    csharp2cuda_temp_385 = index;
                                }
#line 946 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_385;
#line 947 "GeometryModule.cs"
                                int csharp2cuda_temp_386;
#line 947 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 947 "GeometryModule.cs"
                                    csharp2cuda_temp_386 = index;
                                }
                                else
                                {
#line 947 "GeometryModule.cs"
                                    int csharp2cuda_temp_387 = (first)->count;
#line 947 "GeometryModule.cs"
                                    csharp2cuda_temp_386 = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_387);
                                }
#line 947 "GeometryModule.cs"
                                int next = csharp2cuda_temp_386;
#line 948 "GeometryModule.cs"
#line 948 "GeometryModule.cs"
                                float* csharp2cuda_temp_388 = &(total);
#line 948 "GeometryModule.cs"
                                float csharp2cuda_temp_389 = *(csharp2cuda_temp_388);
#line 948 "GeometryModule.cs"
                                float csharp2cuda_temp_390 = mathblocks_geometry_distance(a, previous, a, next);
                                (*(csharp2cuda_temp_388) = __fadd_rn(csharp2cuda_temp_389, csharp2cuda_temp_390));
                            }
#line 944 "GeometryModule.cs"
                            int* csharp2cuda_temp_383 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_383));
                        }
                    }
#line 950 "GeometryModule.cs"
#line 950 "GeometryModule.cs"
                    float* csharp2cuda_temp_391 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_391) = total);
#line 951 "GeometryModule.cs"
                    break;
                }
#line 953 "GeometryModule.cs"
            case 15:
#line 954 "GeometryModule.cs"
#line 954 "GeometryModule.cs"
                int csharp2cuda_temp_392 = (first)->count;
#line 954 "GeometryModule.cs"
                bool csharp2cuda_temp_393;
#line 954 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_392) != (1))))
                {
#line 954 "GeometryModule.cs"
                    int csharp2cuda_temp_394 = (second)->count;
#line 954 "GeometryModule.cs"
                    csharp2cuda_temp_393 = ((csharp2cuda_temp_394) != (2));
                }
                else
                {
#line 954 "GeometryModule.cs"
                    csharp2cuda_temp_393 = true;
                }
                if (csharp2cuda_temp_393)
#line 955 "GeometryModule.cs"
                {
#line 956 "GeometryModule.cs"
#line 956 "GeometryModule.cs"
                    int* csharp2cuda_temp_395 = &((output)->valid);
                    (*(csharp2cuda_temp_395) = 0);
#line 957 "GeometryModule.cs"
                    break;
                }
#line 959 "GeometryModule.cs"
#line 959 "GeometryModule.cs"
                float* csharp2cuda_temp_396 = &((output)->scalar_value);
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_397 = (a)[0];
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_398 = (a)[1];
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_399 = (b)[0];
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_400 = (b)[1];
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_401 = (b)[2];
#line 960 "GeometryModule.cs"
                float csharp2cuda_temp_402 = (b)[3];
                (*(csharp2cuda_temp_396) = mathblocks_geometry_point_to_segment(csharp2cuda_temp_397, csharp2cuda_temp_398, csharp2cuda_temp_399, csharp2cuda_temp_400, csharp2cuda_temp_401, csharp2cuda_temp_402));
#line 961 "GeometryModule.cs"
                break;
#line 962 "GeometryModule.cs"
            case 16:
            case 17:
#line 964 "GeometryModule.cs"
#line 964 "GeometryModule.cs"
                int csharp2cuda_temp_403 = (first)->count;
                if (((csharp2cuda_temp_403) <= (0)))
#line 965 "GeometryModule.cs"
                {
#line 966 "GeometryModule.cs"
#line 966 "GeometryModule.cs"
                    int* csharp2cuda_temp_404 = &((output)->valid);
                    (*(csharp2cuda_temp_404) = 0);
#line 967 "GeometryModule.cs"
                    break;
                }
#line 969 "GeometryModule.cs"
                {
#line 970 "GeometryModule.cs"
                    float twice_area = 0.0f;
#line 971 "GeometryModule.cs"
                    {
#line 971 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 971 "GeometryModule.cs"
                            int csharp2cuda_temp_406 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_406))))
                                break;
#line 972 "GeometryModule.cs"
                            {
#line 973 "GeometryModule.cs"
                                int csharp2cuda_temp_407 = (first)->count;
#line 973 "GeometryModule.cs"
                                int next = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_407);
#line 974 "GeometryModule.cs"
#line 974 "GeometryModule.cs"
                                float* csharp2cuda_temp_408 = &(twice_area);
#line 974 "GeometryModule.cs"
                                float csharp2cuda_temp_409 = *(csharp2cuda_temp_408);
#line 974 "GeometryModule.cs"
                                float csharp2cuda_temp_410 = (a)[csharp2cuda_i32_mul(2, index)];
#line 974 "GeometryModule.cs"
                                float csharp2cuda_temp_411 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, next), 1)];
#line 975 "GeometryModule.cs"
                                float csharp2cuda_temp_412 = (a)[csharp2cuda_i32_mul(2, next)];
#line 975 "GeometryModule.cs"
                                float csharp2cuda_temp_413 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                (*(csharp2cuda_temp_408) = __fadd_rn(csharp2cuda_temp_409, __fsub_rn(__fmul_rn(csharp2cuda_temp_410, csharp2cuda_temp_411), __fmul_rn(csharp2cuda_temp_412, csharp2cuda_temp_413))));
                            }
#line 971 "GeometryModule.cs"
                            int* csharp2cuda_temp_405 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_405));
                        }
                    }
#line 977 "GeometryModule.cs"
#line 977 "GeometryModule.cs"
                    float* csharp2cuda_temp_414 = &((output)->scalar_value);
#line 977 "GeometryModule.cs"
                    float csharp2cuda_temp_415;
#line 977 "GeometryModule.cs"
                    if (((opcode) == (16)))
                    {
#line 977 "GeometryModule.cs"
                        float csharp2cuda_temp_416 = __fdiv_rn(twice_area, 2.0f);
#line 977 "GeometryModule.cs"
                        csharp2cuda_temp_415 = fabsf(csharp2cuda_temp_416);
                    }
                    else
                    {
#line 977 "GeometryModule.cs"
                        csharp2cuda_temp_415 = __fdiv_rn(twice_area, 2.0f);
                    }
                    (*(csharp2cuda_temp_414) = csharp2cuda_temp_415);
#line 978 "GeometryModule.cs"
                    break;
                }
#line 980 "GeometryModule.cs"
            case 18:
#line 981 "GeometryModule.cs"
#line 981 "GeometryModule.cs"
                int csharp2cuda_temp_417 = (first)->count;
#line 981 "GeometryModule.cs"
                bool csharp2cuda_temp_418;
#line 981 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_417) < (3))))
                {
#line 981 "GeometryModule.cs"
                    int csharp2cuda_temp_419 = (second)->count;
#line 981 "GeometryModule.cs"
                    csharp2cuda_temp_418 = ((csharp2cuda_temp_419) != (1));
                }
                else
                {
#line 981 "GeometryModule.cs"
                    csharp2cuda_temp_418 = true;
                }
                if (csharp2cuda_temp_418)
#line 982 "GeometryModule.cs"
                {
#line 983 "GeometryModule.cs"
#line 983 "GeometryModule.cs"
                    int* csharp2cuda_temp_420 = &((output)->valid);
                    (*(csharp2cuda_temp_420) = 0);
#line 984 "GeometryModule.cs"
                    break;
                }
#line 986 "GeometryModule.cs"
                {
#line 987 "GeometryModule.cs"
                    int containing = 0;
#line 988 "GeometryModule.cs"
                    int total = 0;
#line 989 "GeometryModule.cs"
                    float csharp2cuda_temp_421_storage[3];
                    float* coordinates = csharp2cuda_temp_421_storage;
#line 990 "GeometryModule.cs"
                    {
#line 990 "GeometryModule.cs"
                        int one = 0;
                        while (true)
                        {
#line 990 "GeometryModule.cs"
                            int csharp2cuda_temp_423 = (first)->count;
                            if (!(((one) < (csharp2cuda_temp_423))))
                                break;
#line 991 "GeometryModule.cs"
                            {
#line 991 "GeometryModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
#line 991 "GeometryModule.cs"
                                    int csharp2cuda_temp_425 = (first)->count;
                                    if (!(((two) < (csharp2cuda_temp_425))))
                                        break;
#line 992 "GeometryModule.cs"
                                    {
#line 992 "GeometryModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
#line 992 "GeometryModule.cs"
                                            int csharp2cuda_temp_427 = (first)->count;
                                            if (!(((three) < (csharp2cuda_temp_427))))
                                                break;
#line 993 "GeometryModule.cs"
                                            {
#line 994 "GeometryModule.cs"
#line 994 "GeometryModule.cs"
                                                int* csharp2cuda_temp_428 = &(total);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_428));
#line 996 "GeometryModule.cs"
#line 997 "GeometryModule.cs"
                                                float csharp2cuda_temp_429 = (a)[csharp2cuda_i32_mul(2, one)];
#line 997 "GeometryModule.cs"
                                                float csharp2cuda_temp_430 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 998 "GeometryModule.cs"
                                                float csharp2cuda_temp_431 = (a)[csharp2cuda_i32_mul(2, two)];
#line 998 "GeometryModule.cs"
                                                float csharp2cuda_temp_432 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 999 "GeometryModule.cs"
                                                float csharp2cuda_temp_433 = (a)[csharp2cuda_i32_mul(2, three)];
#line 999 "GeometryModule.cs"
                                                float csharp2cuda_temp_434 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                if (((mathblocks_geometry_barycentric_denominator(csharp2cuda_temp_429, csharp2cuda_temp_430, csharp2cuda_temp_431, csharp2cuda_temp_432, csharp2cuda_temp_433, csharp2cuda_temp_434)) == (0.0f)))
                                                {
#line 1000 "GeometryModule.cs"
                                                    goto csharp2cuda_for_continue_35;
                                                }
#line 1001 "GeometryModule.cs"
#line 1002 "GeometryModule.cs"
                                                float csharp2cuda_temp_435 = (b)[0];
#line 1002 "GeometryModule.cs"
                                                float csharp2cuda_temp_436 = (b)[1];
#line 1003 "GeometryModule.cs"
                                                float csharp2cuda_temp_437 = (a)[csharp2cuda_i32_mul(2, one)];
#line 1003 "GeometryModule.cs"
                                                float csharp2cuda_temp_438 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 1004 "GeometryModule.cs"
                                                float csharp2cuda_temp_439 = (a)[csharp2cuda_i32_mul(2, two)];
#line 1004 "GeometryModule.cs"
                                                float csharp2cuda_temp_440 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 1005 "GeometryModule.cs"
                                                float csharp2cuda_temp_441 = (a)[csharp2cuda_i32_mul(2, three)];
#line 1005 "GeometryModule.cs"
                                                float csharp2cuda_temp_442 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                mathblocks_geometry_barycentric(csharp2cuda_temp_435, csharp2cuda_temp_436, csharp2cuda_temp_437, csharp2cuda_temp_438, csharp2cuda_temp_439, csharp2cuda_temp_440, csharp2cuda_temp_441, csharp2cuda_temp_442, coordinates);
#line 1007 "GeometryModule.cs"
#line 1007 "GeometryModule.cs"
                                                float csharp2cuda_temp_443 = (coordinates)[0];
#line 1007 "GeometryModule.cs"
                                                bool csharp2cuda_temp_444;
#line 1007 "GeometryModule.cs"
                                                if (!((!(isfinite(csharp2cuda_temp_443)))))
                                                {
#line 1007 "GeometryModule.cs"
                                                    float csharp2cuda_temp_445 = (coordinates)[1];
#line 1007 "GeometryModule.cs"
                                                    csharp2cuda_temp_444 = (!(isfinite(csharp2cuda_temp_445)));
                                                }
                                                else
                                                {
#line 1007 "GeometryModule.cs"
                                                    csharp2cuda_temp_444 = true;
                                                }
#line 1007 "GeometryModule.cs"
                                                bool csharp2cuda_temp_446;
#line 1007 "GeometryModule.cs"
                                                if (!(csharp2cuda_temp_444))
                                                {
#line 1008 "GeometryModule.cs"
                                                    float csharp2cuda_temp_447 = (coordinates)[2];
#line 1007 "GeometryModule.cs"
                                                    csharp2cuda_temp_446 = (!(isfinite(csharp2cuda_temp_447)));
                                                }
                                                else
                                                {
#line 1007 "GeometryModule.cs"
                                                    csharp2cuda_temp_446 = true;
                                                }
                                                if (csharp2cuda_temp_446)
                                                {
#line 1009 "GeometryModule.cs"
#line 1009 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_448 = &((output)->valid);
                                                    (*(csharp2cuda_temp_448) = 0);
                                                }
#line 1010 "GeometryModule.cs"
#line 1010 "GeometryModule.cs"
                                                float csharp2cuda_temp_449 = (coordinates)[0];
#line 1010 "GeometryModule.cs"
                                                bool csharp2cuda_temp_450;
#line 1010 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_449) >= (0.0f)))
                                                {
#line 1010 "GeometryModule.cs"
                                                    float csharp2cuda_temp_451 = (coordinates)[0];
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_450 = ((csharp2cuda_temp_451) <= (1.0f));
                                                }
                                                else
                                                {
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_450 = false;
                                                }
#line 1010 "GeometryModule.cs"
                                                bool csharp2cuda_temp_452;
#line 1010 "GeometryModule.cs"
                                                if (csharp2cuda_temp_450)
                                                {
#line 1011 "GeometryModule.cs"
                                                    float csharp2cuda_temp_453 = (coordinates)[1];
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_452 = ((csharp2cuda_temp_453) >= (0.0f));
                                                }
                                                else
                                                {
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_452 = false;
                                                }
#line 1010 "GeometryModule.cs"
                                                bool csharp2cuda_temp_454;
#line 1010 "GeometryModule.cs"
                                                if (csharp2cuda_temp_452)
                                                {
#line 1011 "GeometryModule.cs"
                                                    float csharp2cuda_temp_455 = (coordinates)[1];
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_454 = ((csharp2cuda_temp_455) <= (1.0f));
                                                }
                                                else
                                                {
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_454 = false;
                                                }
#line 1010 "GeometryModule.cs"
                                                bool csharp2cuda_temp_456;
#line 1010 "GeometryModule.cs"
                                                if (csharp2cuda_temp_454)
                                                {
#line 1012 "GeometryModule.cs"
                                                    float csharp2cuda_temp_457 = (coordinates)[2];
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_456 = ((csharp2cuda_temp_457) >= (0.0f));
                                                }
                                                else
                                                {
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_456 = false;
                                                }
#line 1010 "GeometryModule.cs"
                                                bool csharp2cuda_temp_458;
#line 1010 "GeometryModule.cs"
                                                if (csharp2cuda_temp_456)
                                                {
#line 1012 "GeometryModule.cs"
                                                    float csharp2cuda_temp_459 = (coordinates)[2];
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_458 = ((csharp2cuda_temp_459) <= (1.0f));
                                                }
                                                else
                                                {
#line 1010 "GeometryModule.cs"
                                                    csharp2cuda_temp_458 = false;
                                                }
                                                if (csharp2cuda_temp_458)
#line 1013 "GeometryModule.cs"
                                                {
#line 1014 "GeometryModule.cs"
#line 1014 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_460 = &(containing);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_460));
                                                }
                                            }
                                            csharp2cuda_for_continue_35:
#line 992 "GeometryModule.cs"
                                            int* csharp2cuda_temp_426 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_426));
                                        }
                                    }
#line 991 "GeometryModule.cs"
                                    int* csharp2cuda_temp_424 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
                                }
                            }
#line 990 "GeometryModule.cs"
                            int* csharp2cuda_temp_422 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_422));
                        }
                    }
#line 1017 "GeometryModule.cs"
#line 1017 "GeometryModule.cs"
                    float* csharp2cuda_temp_461 = &((output)->scalar_value);
#line 1017 "GeometryModule.cs"
                    float csharp2cuda_temp_462 = __fdiv_rn(((float)(containing)), ((float)(total)));
                    (*(csharp2cuda_temp_461) = csharp2cuda_temp_462);
#line 1018 "GeometryModule.cs"
                    break;
                }
#line 1020 "GeometryModule.cs"
            case 19:
#line 1021 "GeometryModule.cs"
#line 1021 "GeometryModule.cs"
                int* csharp2cuda_temp_463 = &((output)->rows);
#line 1021 "GeometryModule.cs"
                int csharp2cuda_temp_464 = (first)->rows;
                (*(csharp2cuda_temp_463) = csharp2cuda_temp_464);
#line 1022 "GeometryModule.cs"
#line 1022 "GeometryModule.cs"
                int* csharp2cuda_temp_465 = &((output)->count);
#line 1022 "GeometryModule.cs"
                int csharp2cuda_temp_466 = (first)->rows;
                (*(csharp2cuda_temp_465) = csharp2cuda_temp_466);
#line 1023 "GeometryModule.cs"
#line 1023 "GeometryModule.cs"
                int csharp2cuda_temp_467 = (first)->columns;
#line 1023 "GeometryModule.cs"
                bool csharp2cuda_temp_468;
#line 1023 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_467) != (2))))
                {
#line 1023 "GeometryModule.cs"
                    int csharp2cuda_temp_469 = (first)->rows;
#line 1023 "GeometryModule.cs"
                    bool csharp2cuda_temp_470 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_469)));
#line 1023 "GeometryModule.cs"
                    csharp2cuda_temp_468 = (!(csharp2cuda_temp_470));
                }
                else
                {
#line 1023 "GeometryModule.cs"
                    csharp2cuda_temp_468 = true;
                }
                if (csharp2cuda_temp_468)
#line 1024 "GeometryModule.cs"
                {
#line 1025 "GeometryModule.cs"
#line 1025 "GeometryModule.cs"
                    int* csharp2cuda_temp_471 = &((output)->valid);
                    (*(csharp2cuda_temp_471) = 0);
#line 1026 "GeometryModule.cs"
                    break;
                }
#line 1028 "GeometryModule.cs"
                {
#line 1028 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1028 "GeometryModule.cs"
                        int csharp2cuda_temp_473 = (first)->rows;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_473, 2)))))
                            break;
#line 1029 "GeometryModule.cs"
#line 1029 "GeometryModule.cs"
                        float* csharp2cuda_temp_474 = &((result)[index]);
#line 1029 "GeometryModule.cs"
                        float csharp2cuda_temp_475 = (a)[index];
                        (*(csharp2cuda_temp_474) = csharp2cuda_temp_475);
#line 1028 "GeometryModule.cs"
                        int* csharp2cuda_temp_472 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_472));
                    }
                }
#line 1030 "GeometryModule.cs"
                break;
#line 1031 "GeometryModule.cs"
            case 20:
#line 1032 "GeometryModule.cs"
#line 1032 "GeometryModule.cs"
                int csharp2cuda_temp_476 = (first)->count;
#line 1032 "GeometryModule.cs"
                bool csharp2cuda_temp_477 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_476, 2);
                if ((!(csharp2cuda_temp_477)))
                {
#line 1033 "GeometryModule.cs"
                    break;
                }
#line 1034 "GeometryModule.cs"
#line 1034 "GeometryModule.cs"
                int csharp2cuda_temp_478 = (first)->count;
                if (((csharp2cuda_temp_478) <= (0)))
#line 1035 "GeometryModule.cs"
                {
#line 1036 "GeometryModule.cs"
#line 1036 "GeometryModule.cs"
                    int* csharp2cuda_temp_479 = &((output)->valid);
                    (*(csharp2cuda_temp_479) = 0);
#line 1037 "GeometryModule.cs"
                    break;
                }
#line 1039 "GeometryModule.cs"
                {
#line 1039 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1039 "GeometryModule.cs"
                        int csharp2cuda_temp_481 = (first)->count;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_481, 2)))))
                            break;
#line 1040 "GeometryModule.cs"
#line 1040 "GeometryModule.cs"
                        float* csharp2cuda_temp_482 = &((result)[index]);
#line 1040 "GeometryModule.cs"
                        float csharp2cuda_temp_483 = (a)[index];
                        (*(csharp2cuda_temp_482) = csharp2cuda_temp_483);
#line 1039 "GeometryModule.cs"
                        int* csharp2cuda_temp_480 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_480));
                    }
                }
#line 1041 "GeometryModule.cs"
                break;
#line 1042 "GeometryModule.cs"
            case 21:
#line 1043 "GeometryModule.cs"
#line 1043 "GeometryModule.cs"
                int csharp2cuda_temp_484 = (first)->count;
#line 1043 "GeometryModule.cs"
                bool csharp2cuda_temp_485;
#line 1043 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_484) <= (0))))
                {
#line 1043 "GeometryModule.cs"
                    csharp2cuda_temp_485 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1043 "GeometryModule.cs"
                    csharp2cuda_temp_485 = true;
                }
                if (csharp2cuda_temp_485)
#line 1044 "GeometryModule.cs"
                {
#line 1045 "GeometryModule.cs"
#line 1045 "GeometryModule.cs"
                    int* csharp2cuda_temp_486 = &((output)->valid);
                    (*(csharp2cuda_temp_486) = 0);
#line 1046 "GeometryModule.cs"
                    break;
                }
#line 1048 "GeometryModule.cs"
#line 1048 "GeometryModule.cs"
                int csharp2cuda_temp_487 = (first)->count;
                if (((csharp2cuda_temp_487) == (1)))
#line 1049 "GeometryModule.cs"
                {
#line 1050 "GeometryModule.cs"
#line 1050 "GeometryModule.cs"
                    bool csharp2cuda_temp_488 = mathblocks_sequence_set_vector_shape(output, 0);
                    if ((!(csharp2cuda_temp_488)))
                    {
#line 1051 "GeometryModule.cs"
                        break;
                    }
#line 1052 "GeometryModule.cs"
                    break;
                }
#line 1054 "GeometryModule.cs"
                {
#line 1055 "GeometryModule.cs"
                    int vertex_count = (first)->count;
#line 1057 "GeometryModule.cs"
#line 1057 "GeometryModule.cs"
                    bool csharp2cuda_temp_489 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(vertex_count, 1));
                    if ((!(csharp2cuda_temp_489)))
                    {
#line 1058 "GeometryModule.cs"
                        break;
                    }
#line 1059 "GeometryModule.cs"
                    int edge_capacity = csharp2cuda_i32_div(csharp2cuda_i32_mul(vertex_count, csharp2cuda_i32_sub(vertex_count, 1)), 2);
#line 1060 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(scratch));
#line 1061 "GeometryModule.cs"
                    int edge_count = 0;
#line 1062 "GeometryModule.cs"
                    {
#line 1062 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (vertex_count))))
                                break;
#line 1063 "GeometryModule.cs"
                            {
#line 1063 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (vertex_count))))
                                        break;
#line 1064 "GeometryModule.cs"
                                    {
#line 1065 "GeometryModule.cs"
#line 1065 "GeometryModule.cs"
                                        int* csharp2cuda_temp_492 = &(((edges)[edge_count]).from);
                                        (*(csharp2cuda_temp_492) = left);
#line 1066 "GeometryModule.cs"
#line 1066 "GeometryModule.cs"
                                        int* csharp2cuda_temp_493 = &(((edges)[edge_count]).to);
                                        (*(csharp2cuda_temp_493) = right);
#line 1067 "GeometryModule.cs"
#line 1067 "GeometryModule.cs"
                                        float* csharp2cuda_temp_494 = &(((edges)[edge_count]).weight);
#line 1067 "GeometryModule.cs"
                                        float csharp2cuda_temp_495 = mathblocks_geometry_distance(a, left, a, right);
                                        (*(csharp2cuda_temp_494) = csharp2cuda_temp_495);
#line 1068 "GeometryModule.cs"
#line 1068 "GeometryModule.cs"
                                        int* csharp2cuda_temp_496 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_496));
                                    }
#line 1063 "GeometryModule.cs"
                                    int* csharp2cuda_temp_491 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_491));
                                }
                            }
#line 1062 "GeometryModule.cs"
                            int* csharp2cuda_temp_490 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_490));
                        }
                    }
#line 1070 "GeometryModule.cs"
                    mathblocks_geometry_sort_edges(edges, csharp2cuda_pointer_add(edges, edge_capacity), edge_count);
#line 1071 "GeometryModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(edges, csharp2cuda_i32_mul(2, edge_capacity))));
#line 1072 "GeometryModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 1073 "GeometryModule.cs"
                    {
#line 1073 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 1074 "GeometryModule.cs"
                            {
#line 1075 "GeometryModule.cs"
#line 1075 "GeometryModule.cs"
                                int* csharp2cuda_temp_498 = &((parent)[index]);
                                (*(csharp2cuda_temp_498) = index);
#line 1076 "GeometryModule.cs"
#line 1076 "GeometryModule.cs"
                                unsigned char* csharp2cuda_temp_499 = &((rank)[index]);
                                (*(csharp2cuda_temp_499) = ((unsigned char)(0)));
                            }
#line 1073 "GeometryModule.cs"
                            int* csharp2cuda_temp_497 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_497));
                        }
                    }
#line 1078 "GeometryModule.cs"
                    int selected = 0;
#line 1079 "GeometryModule.cs"
                    {
#line 1079 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1079 "GeometryModule.cs"
                            bool csharp2cuda_temp_501;
#line 1079 "GeometryModule.cs"
                            if (((index) < (edge_count)))
                            {
#line 1079 "GeometryModule.cs"
                                csharp2cuda_temp_501 = ((selected) < (csharp2cuda_i32_sub(vertex_count, 1)));
                            }
                            else
                            {
#line 1079 "GeometryModule.cs"
                                csharp2cuda_temp_501 = false;
                            }
                            if (!(csharp2cuda_temp_501))
                                break;
#line 1080 "GeometryModule.cs"
                            {
#line 1081 "GeometryModule.cs"
                                int csharp2cuda_temp_502 = ((edges)[index]).from;
#line 1081 "GeometryModule.cs"
                                int left = mathblocks_geometry_find(parent, csharp2cuda_temp_502);
#line 1082 "GeometryModule.cs"
                                int csharp2cuda_temp_503 = ((edges)[index]).to;
#line 1082 "GeometryModule.cs"
                                int right = mathblocks_geometry_find(parent, csharp2cuda_temp_503);
#line 1083 "GeometryModule.cs"
                                if (((left) == (right)))
                                {
#line 1084 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_43;
                                }
#line 1085 "GeometryModule.cs"
#line 1085 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_504 = (rank)[left];
#line 1085 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_505 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_504))) < (((int)(csharp2cuda_temp_505)))))
                                {
#line 1086 "GeometryModule.cs"
#line 1086 "GeometryModule.cs"
                                    int* csharp2cuda_temp_506 = &((parent)[left]);
                                    (*(csharp2cuda_temp_506) = right);
                                }
                                else
                                {
#line 1087 "GeometryModule.cs"
#line 1087 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_507 = (rank)[left];
#line 1087 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_508 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_507))) > (((int)(csharp2cuda_temp_508)))))
                                    {
#line 1088 "GeometryModule.cs"
#line 1088 "GeometryModule.cs"
                                        int* csharp2cuda_temp_509 = &((parent)[right]);
                                        (*(csharp2cuda_temp_509) = left);
                                    }
                                    else
#line 1090 "GeometryModule.cs"
                                    {
#line 1091 "GeometryModule.cs"
#line 1091 "GeometryModule.cs"
                                        int* csharp2cuda_temp_510 = &((parent)[right]);
                                        (*(csharp2cuda_temp_510) = left);
#line 1092 "GeometryModule.cs"
#line 1092 "GeometryModule.cs"
                                        unsigned char* csharp2cuda_temp_511 = &((rank)[left]);
                                        (*(csharp2cuda_temp_511))++;
                                    }
                                }
#line 1094 "GeometryModule.cs"
#line 1094 "GeometryModule.cs"
                                int* csharp2cuda_temp_512 = &(selected);
#line 1094 "GeometryModule.cs"
                                int csharp2cuda_temp_513 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_512));
#line 1094 "GeometryModule.cs"
                                float* csharp2cuda_temp_514 = &((result)[csharp2cuda_temp_513]);
#line 1094 "GeometryModule.cs"
                                float csharp2cuda_temp_515 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_514) = csharp2cuda_temp_515);
                            }
                            csharp2cuda_for_continue_43:
#line 1079 "GeometryModule.cs"
                            int* csharp2cuda_temp_500 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_500));
                        }
                    }
#line 1096 "GeometryModule.cs"
                    {
#line 1096 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (selected))))
                                break;
#line 1097 "GeometryModule.cs"
#line 1097 "GeometryModule.cs"
                            float csharp2cuda_temp_517 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_517))))
                            {
#line 1097 "GeometryModule.cs"
#line 1097 "GeometryModule.cs"
                                int* csharp2cuda_temp_518 = &((output)->valid);
                                (*(csharp2cuda_temp_518) = 0);
                            }
#line 1096 "GeometryModule.cs"
                            int* csharp2cuda_temp_516 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_516));
                        }
                    }
#line 1098 "GeometryModule.cs"
                    break;
                }
        }
#line 1101 "GeometryModule.cs"
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_519 = (output)->valid;
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_520;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_519)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_520 = ((opcode) != (0));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_520 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_521;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_520)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_521 = ((opcode) != (1));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_521 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_522;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_521)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_522 = ((opcode) != (3));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_522 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_523;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_522)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_523 = ((opcode) != (4));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_523 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_524;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_523)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_524 = ((opcode) != (5));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_524 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_525;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_524)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_525 = ((opcode) != (10));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_525 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_526;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_525)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_526 = ((opcode) != (19));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_526 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_527;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_526)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_527 = ((opcode) != (20));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_527 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_528;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_527)
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_528 = ((opcode) != (21));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_528 = false;
        }
#line 1101 "GeometryModule.cs"
        bool csharp2cuda_temp_529;
#line 1101 "GeometryModule.cs"
        if (csharp2cuda_temp_528)
        {
#line 1104 "GeometryModule.cs"
            float csharp2cuda_temp_530 = (output)->scalar_value;
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_529 = (!(isfinite(csharp2cuda_temp_530)));
        }
        else
        {
#line 1101 "GeometryModule.cs"
            csharp2cuda_temp_529 = false;
        }
        if (csharp2cuda_temp_529)
#line 1105 "GeometryModule.cs"
        {
#line 1106 "GeometryModule.cs"
#line 1106 "GeometryModule.cs"
            int* csharp2cuda_temp_531 = &((output)->valid);
            (*(csharp2cuda_temp_531) = 0);
        }
    }
}

#line 80 "GeometryModule.cs"
__device__ float mathblocks_geometry_distance(
    const float* left,
    int left_index,
    const float* right,
    int right_index)
#line 86 "GeometryModule.cs"
{
#line 87 "GeometryModule.cs"
#line 88 "GeometryModule.cs"
    float csharp2cuda_temp_0 = (left)[csharp2cuda_i32_mul(2, left_index)];
#line 89 "GeometryModule.cs"
    float csharp2cuda_temp_1 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left_index), 1)];
#line 90 "GeometryModule.cs"
    float csharp2cuda_temp_2 = (right)[csharp2cuda_i32_mul(2, right_index)];
#line 91 "GeometryModule.cs"
    float csharp2cuda_temp_3 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right_index), 1)];
    return mathblocks_geometry_distance_coordinates(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2, csharp2cuda_temp_3);
}

#line 65 "GeometryModule.cs"
__device__ float mathblocks_geometry_distance_coordinates(
    float left_x,
    float left_y,
    float right_x,
    float right_y)
#line 71 "GeometryModule.cs"
{
#line 72 "GeometryModule.cs"
    float x = __fsub_rn(left_x, right_x);
#line 73 "GeometryModule.cs"
    float y = __fsub_rn(left_y, right_y);
#line 74 "GeometryModule.cs"
    float scale = mathblocks_square_scale(mathblocks_geometry_larger(mathblocks_geometry_larger(0.0f, x), y), 16);
#line 75 "GeometryModule.cs"
#line 75 "GeometryModule.cs"
    float* csharp2cuda_temp_0 = &(x);
#line 75 "GeometryModule.cs"
    float csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
    (*(csharp2cuda_temp_0) = __fmul_rn(csharp2cuda_temp_1, scale));
#line 76 "GeometryModule.cs"
#line 76 "GeometryModule.cs"
    float* csharp2cuda_temp_2 = &(y);
#line 76 "GeometryModule.cs"
    float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
    (*(csharp2cuda_temp_2) = __fmul_rn(csharp2cuda_temp_3, scale));
#line 77 "GeometryModule.cs"
    return __fdiv_rn(mathblocks_square_root(__fadd_rn(__fmul_rn(x, x), __fmul_rn(y, y))), scale);
}

#line 361 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right)
#line 365 "GeometryModule.cs"
{
#line 366 "GeometryModule.cs"
#line 366 "GeometryModule.cs"
    float csharp2cuda_temp_0 = (*(left)).weight;
#line 366 "GeometryModule.cs"
    float csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 367 "GeometryModule.cs"
        return true;
    }
#line 368 "GeometryModule.cs"
#line 368 "GeometryModule.cs"
    float csharp2cuda_temp_2 = (*(right)).weight;
#line 368 "GeometryModule.cs"
    float csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 369 "GeometryModule.cs"
        return false;
    }
#line 370 "GeometryModule.cs"
#line 370 "GeometryModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 370 "GeometryModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 371 "GeometryModule.cs"
        return true;
    }
#line 372 "GeometryModule.cs"
#line 372 "GeometryModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 372 "GeometryModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 373 "GeometryModule.cs"
        return false;
    }
#line 374 "GeometryModule.cs"
#line 374 "GeometryModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 374 "GeometryModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 350 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value)
#line 352 "GeometryModule.cs"
{
#line 353 "GeometryModule.cs"
    while (true)
    {
#line 353 "GeometryModule.cs"
        int csharp2cuda_temp_0 = (parent)[value];
        if (!(((csharp2cuda_temp_0) != (value))))
            break;
#line 354 "GeometryModule.cs"
        {
#line 355 "GeometryModule.cs"
#line 355 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[value]);
#line 355 "GeometryModule.cs"
            int csharp2cuda_temp_2 = (parent)[value];
#line 355 "GeometryModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 356 "GeometryModule.cs"
#line 356 "GeometryModule.cs"
            int* csharp2cuda_temp_4 = &(value);
#line 356 "GeometryModule.cs"
            int csharp2cuda_temp_5 = (parent)[value];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 358 "GeometryModule.cs"
    return value;
}

#line 261 "GeometryModule.cs"
__device__ void mathblocks_geometry_index_order(
    const float* points,
    int count,
    int* order,
    int* buffer)
#line 267 "GeometryModule.cs"
{
#line 268 "GeometryModule.cs"
    {
#line 268 "GeometryModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 269 "GeometryModule.cs"
#line 269 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 268 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 270 "GeometryModule.cs"
    int* source = order;
#line 271 "GeometryModule.cs"
    int* target = buffer;
#line 272 "GeometryModule.cs"
    {
#line 272 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 273 "GeometryModule.cs"
            {
#line 274 "GeometryModule.cs"
                {
#line 274 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 275 "GeometryModule.cs"
                        {
#line 276 "GeometryModule.cs"
                            int csharp2cuda_temp_6;
#line 276 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 276 "GeometryModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 276 "GeometryModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 276 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 277 "GeometryModule.cs"
                            int csharp2cuda_temp_7;
#line 277 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 277 "GeometryModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 277 "GeometryModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 277 "GeometryModule.cs"
                            int end = csharp2cuda_temp_7;
#line 278 "GeometryModule.cs"
                            int left = start;
#line 279 "GeometryModule.cs"
                            int right = middle;
#line 280 "GeometryModule.cs"
                            int position = start;
#line 281 "GeometryModule.cs"
                            while (true)
                            {
#line 281 "GeometryModule.cs"
                                bool csharp2cuda_temp_8;
#line 281 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 281 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 281 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 282 "GeometryModule.cs"
                                {
#line 283 "GeometryModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 283 "GeometryModule.cs"
                                    int csharp2cuda_temp_10 = (source)[left];
#line 283 "GeometryModule.cs"
                                    bool take_right = mathblocks_geometry_point_less(points, csharp2cuda_temp_9, csharp2cuda_temp_10);
#line 284 "GeometryModule.cs"
#line 284 "GeometryModule.cs"
                                    int* csharp2cuda_temp_11 = &(position);
#line 284 "GeometryModule.cs"
                                    int csharp2cuda_temp_12 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 284 "GeometryModule.cs"
                                    int* csharp2cuda_temp_13 = &((target)[csharp2cuda_temp_12]);
#line 284 "GeometryModule.cs"
                                    int csharp2cuda_temp_14;
#line 284 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 284 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(right);
#line 284 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 284 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_16];
                                    }
                                    else
                                    {
#line 284 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 284 "GeometryModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 284 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_18];
                                    }
                                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                                }
                            }
#line 286 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 287 "GeometryModule.cs"
#line 287 "GeometryModule.cs"
                                int* csharp2cuda_temp_19 = &(position);
#line 287 "GeometryModule.cs"
                                int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 287 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &((target)[csharp2cuda_temp_20]);
#line 287 "GeometryModule.cs"
                                int* csharp2cuda_temp_22 = &(left);
#line 287 "GeometryModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 287 "GeometryModule.cs"
                                int csharp2cuda_temp_24 = (source)[csharp2cuda_temp_23];
                                (*(csharp2cuda_temp_21) = csharp2cuda_temp_24);
                            }
#line 288 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 289 "GeometryModule.cs"
#line 289 "GeometryModule.cs"
                                int* csharp2cuda_temp_25 = &(position);
#line 289 "GeometryModule.cs"
                                int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 289 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &((target)[csharp2cuda_temp_26]);
#line 289 "GeometryModule.cs"
                                int* csharp2cuda_temp_28 = &(right);
#line 289 "GeometryModule.cs"
                                int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 289 "GeometryModule.cs"
                                int csharp2cuda_temp_30 = (source)[csharp2cuda_temp_29];
                                (*(csharp2cuda_temp_27) = csharp2cuda_temp_30);
                            }
                        }
#line 274 "GeometryModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 274 "GeometryModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 291 "GeometryModule.cs"
                int* sorted = target;
#line 292 "GeometryModule.cs"
#line 292 "GeometryModule.cs"
                int** csharp2cuda_temp_31 = &(target);
                (*(csharp2cuda_temp_31) = source);
#line 293 "GeometryModule.cs"
#line 293 "GeometryModule.cs"
                int** csharp2cuda_temp_32 = &(source);
                (*(csharp2cuda_temp_32) = sorted);
            }
#line 272 "GeometryModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 272 "GeometryModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 295 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 296 "GeometryModule.cs"
        {
#line 296 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 297 "GeometryModule.cs"
#line 297 "GeometryModule.cs"
                int* csharp2cuda_temp_34 = &((order)[index]);
#line 297 "GeometryModule.cs"
                int csharp2cuda_temp_35 = (source)[index];
                (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
#line 296 "GeometryModule.cs"
                int* csharp2cuda_temp_33 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
            }
        }
    }
}

#line 58 "GeometryModule.cs"
__device__ float mathblocks_geometry_larger(float largest, float value)
#line 60 "GeometryModule.cs"
{
#line 61 "GeometryModule.cs"
    float magnitude = fabsf(value);
#line 62 "GeometryModule.cs"
#line 62 "GeometryModule.cs"
    float csharp2cuda_temp_0;
#line 62 "GeometryModule.cs"
    if (((magnitude) > (largest)))
    {
#line 62 "GeometryModule.cs"
        csharp2cuda_temp_0 = magnitude;
    }
    else
    {
#line 62 "GeometryModule.cs"
        csharp2cuda_temp_0 = largest;
    }
    return csharp2cuda_temp_0;
}

#line 95 "GeometryModule.cs"
__device__ bool mathblocks_geometry_not_left_turn(
    int* overflow,
    float origin_x,
    float origin_y,
    float left_x,
    float left_y,
    float right_x,
    float right_y)
#line 104 "GeometryModule.cs"
{
#line 105 "GeometryModule.cs"
    float cross = mathblocks_geometry_cross(origin_x, origin_y, left_x, left_y, right_x, right_y);
#line 106 "GeometryModule.cs"
    if (isnan(cross))
    {
#line 107 "GeometryModule.cs"
#line 107 "GeometryModule.cs"
        int* csharp2cuda_temp_0 = overflow;
        (*(csharp2cuda_temp_0) = 1);
    }
#line 108 "GeometryModule.cs"
    return ((cross) <= (0.0f));
}

#line 239 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const float* points,
    int left,
    int right)
#line 244 "GeometryModule.cs"
{
#line 245 "GeometryModule.cs"
    float left_x = (points)[csharp2cuda_i32_mul(2, left)];
#line 246 "GeometryModule.cs"
    float right_x = (points)[csharp2cuda_i32_mul(2, right)];
#line 247 "GeometryModule.cs"
    if (((left_x) < (right_x)))
    {
#line 248 "GeometryModule.cs"
        return true;
    }
#line 249 "GeometryModule.cs"
    if (((right_x) < (left_x)))
    {
#line 250 "GeometryModule.cs"
        return false;
    }
#line 251 "GeometryModule.cs"
    float left_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 252 "GeometryModule.cs"
    float right_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 253 "GeometryModule.cs"
    if (((left_y) < (right_y)))
    {
#line 254 "GeometryModule.cs"
        return true;
    }
#line 255 "GeometryModule.cs"
    if (((right_y) < (left_y)))
    {
#line 256 "GeometryModule.cs"
        return false;
    }
#line 257 "GeometryModule.cs"
    return ((left) < (right));
}

#line 124 "GeometryModule.cs"
__device__ float mathblocks_geometry_point_to_segment(
    float point_x,
    float point_y,
    float start_x,
    float start_y,
    float end_x,
    float end_y)
#line 132 "GeometryModule.cs"
{
#line 133 "GeometryModule.cs"
    float x = __fsub_rn(end_x, start_x);
#line 134 "GeometryModule.cs"
    float y = __fsub_rn(end_y, start_y);
#line 135 "GeometryModule.cs"
    float to_x = __fsub_rn(point_x, start_x);
#line 136 "GeometryModule.cs"
    float to_y = __fsub_rn(point_y, start_y);
#line 138 "GeometryModule.cs"
    float largest = mathblocks_geometry_larger(mathblocks_geometry_larger(0.0f, x), y);
#line 139 "GeometryModule.cs"
    float scale = mathblocks_square_scale(mathblocks_geometry_larger(mathblocks_geometry_larger(largest, to_x), to_y), 16);
#line 140 "GeometryModule.cs"
    float scaled_x = __fmul_rn(x, scale);
#line 141 "GeometryModule.cs"
    float scaled_y = __fmul_rn(y, scale);
#line 142 "GeometryModule.cs"
    float length_square = __fadd_rn(__fmul_rn(scaled_x, scaled_x), __fmul_rn(scaled_y, scaled_y));
#line 143 "GeometryModule.cs"
    if (((length_square) == (0.0f)))
    {
#line 144 "GeometryModule.cs"
        return mathblocks_geometry_distance_coordinates(point_x, point_y, start_x, start_y);
    }
#line 145 "GeometryModule.cs"
    float projection = __fdiv_rn(__fadd_rn(__fmul_rn(__fmul_rn(to_x, scale), scaled_x), __fmul_rn(__fmul_rn(to_y, scale), scaled_y)), length_square);
#line 146 "GeometryModule.cs"
#line 146 "GeometryModule.cs"
    float* csharp2cuda_temp_0 = &(projection);
#line 146 "GeometryModule.cs"
    float csharp2cuda_temp_1;
#line 146 "GeometryModule.cs"
    if (((projection) < (0.0f)))
    {
#line 146 "GeometryModule.cs"
        csharp2cuda_temp_1 = 0.0f;
    }
    else
    {
#line 146 "GeometryModule.cs"
        float csharp2cuda_temp_2;
#line 146 "GeometryModule.cs"
        if (((projection) > (1.0f)))
        {
#line 146 "GeometryModule.cs"
            csharp2cuda_temp_2 = 1.0f;
        }
        else
        {
#line 146 "GeometryModule.cs"
            csharp2cuda_temp_2 = projection;
        }
#line 146 "GeometryModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
    }
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 147 "GeometryModule.cs"
    return mathblocks_geometry_distance_coordinates(point_x, point_y, __fadd_rn(start_x, __fmul_rn(projection, x)), __fadd_rn(start_y, __fmul_rn(projection, y)));
}

#line 379 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count)
#line 381 "GeometryModule.cs"
{
#line 382 "GeometryModule.cs"
    MathBlockGeometryEdge* source = edges;
#line 383 "GeometryModule.cs"
    MathBlockGeometryEdge* target = buffer;
#line 384 "GeometryModule.cs"
    {
#line 384 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 385 "GeometryModule.cs"
            {
#line 386 "GeometryModule.cs"
                {
#line 386 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 387 "GeometryModule.cs"
                        {
#line 388 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 388 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 388 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 388 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 388 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 389 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 389 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 389 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 389 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 389 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 390 "GeometryModule.cs"
                            int left = start;
#line 391 "GeometryModule.cs"
                            int right = middle;
#line 392 "GeometryModule.cs"
                            int position = start;
#line 393 "GeometryModule.cs"
                            while (true)
                            {
#line 393 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 393 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 393 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 393 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 394 "GeometryModule.cs"
                                {
#line 395 "GeometryModule.cs"
#line 395 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 395 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_8 = &((source)[left]);
                                    if (mathblocks_geometry_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
                                    {
#line 396 "GeometryModule.cs"
#line 396 "GeometryModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 396 "GeometryModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 396 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 396 "GeometryModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 396 "GeometryModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 396 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 398 "GeometryModule.cs"
#line 398 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 398 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 398 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 398 "GeometryModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 398 "GeometryModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 398 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 400 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 401 "GeometryModule.cs"
#line 401 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 401 "GeometryModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 401 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 401 "GeometryModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 401 "GeometryModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 401 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 402 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 403 "GeometryModule.cs"
#line 403 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 403 "GeometryModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 403 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 403 "GeometryModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 403 "GeometryModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 403 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 386 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 386 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 405 "GeometryModule.cs"
                MathBlockGeometryEdge* sorted = target;
#line 406 "GeometryModule.cs"
#line 406 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 407 "GeometryModule.cs"
#line 407 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 384 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 384 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 409 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
    {
#line 410 "GeometryModule.cs"
        {
#line 410 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 411 "GeometryModule.cs"
#line 411 "GeometryModule.cs"
                MathBlockGeometryEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 411 "GeometryModule.cs"
                MathBlockGeometryEdge csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 410 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 303 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(float* points, float* buffer, int count)
#line 305 "GeometryModule.cs"
{
#line 306 "GeometryModule.cs"
    float* source = points;
#line 307 "GeometryModule.cs"
    float* target = buffer;
#line 308 "GeometryModule.cs"
    {
#line 308 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 309 "GeometryModule.cs"
            {
#line 310 "GeometryModule.cs"
                {
#line 310 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 311 "GeometryModule.cs"
                        {
#line 312 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 312 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 312 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 312 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 312 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 313 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 313 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 313 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 313 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 313 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 314 "GeometryModule.cs"
                            int left = start;
#line 315 "GeometryModule.cs"
                            int right = middle;
#line 316 "GeometryModule.cs"
                            int position = start;
#line 317 "GeometryModule.cs"
                            while (true)
                            {
#line 317 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 317 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 317 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 317 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 318 "GeometryModule.cs"
                                {
#line 319 "GeometryModule.cs"
                                    float csharp2cuda_temp_7 = (source)[csharp2cuda_i32_mul(2, right)];
#line 319 "GeometryModule.cs"
                                    float csharp2cuda_temp_8 = (source)[csharp2cuda_i32_mul(2, left)];
#line 319 "GeometryModule.cs"
                                    bool csharp2cuda_temp_9;
#line 319 "GeometryModule.cs"
                                    if (!(((csharp2cuda_temp_7) < (csharp2cuda_temp_8))))
                                    {
#line 320 "GeometryModule.cs"
                                        float csharp2cuda_temp_10 = (source)[csharp2cuda_i32_mul(2, right)];
#line 320 "GeometryModule.cs"
                                        float csharp2cuda_temp_11 = (source)[csharp2cuda_i32_mul(2, left)];
#line 320 "GeometryModule.cs"
                                        bool csharp2cuda_temp_12;
#line 320 "GeometryModule.cs"
                                        if (((csharp2cuda_temp_10) == (csharp2cuda_temp_11)))
                                        {
#line 320 "GeometryModule.cs"
                                            float csharp2cuda_temp_13 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 320 "GeometryModule.cs"
                                            float csharp2cuda_temp_14 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 320 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = ((csharp2cuda_temp_13) < (csharp2cuda_temp_14));
                                        }
                                        else
                                        {
#line 320 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = false;
                                        }
#line 319 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = csharp2cuda_temp_12;
                                    }
                                    else
                                    {
#line 319 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = true;
                                    }
#line 319 "GeometryModule.cs"
                                    bool take_right = csharp2cuda_temp_9;
#line 321 "GeometryModule.cs"
                                    int csharp2cuda_temp_15;
#line 321 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 321 "GeometryModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 321 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
                                    else
                                    {
#line 321 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 321 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
                                    }
#line 321 "GeometryModule.cs"
                                    int from = csharp2cuda_temp_15;
#line 322 "GeometryModule.cs"
#line 322 "GeometryModule.cs"
                                    float* csharp2cuda_temp_18 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 322 "GeometryModule.cs"
                                    float csharp2cuda_temp_19 = (source)[csharp2cuda_i32_mul(2, from)];
                                    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
#line 323 "GeometryModule.cs"
#line 323 "GeometryModule.cs"
                                    float* csharp2cuda_temp_20 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 323 "GeometryModule.cs"
                                    float csharp2cuda_temp_21 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, from), 1)];
                                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
#line 324 "GeometryModule.cs"
#line 324 "GeometryModule.cs"
                                    int* csharp2cuda_temp_22 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
                                }
                            }
#line 326 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 327 "GeometryModule.cs"
                                {
#line 328 "GeometryModule.cs"
#line 328 "GeometryModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 328 "GeometryModule.cs"
                                    float csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(2, left)];
                                    (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 329 "GeometryModule.cs"
#line 329 "GeometryModule.cs"
                                    float* csharp2cuda_temp_25 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 329 "GeometryModule.cs"
                                    float csharp2cuda_temp_26 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
                                    (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 330 "GeometryModule.cs"
#line 330 "GeometryModule.cs"
                                    int* csharp2cuda_temp_27 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 331 "GeometryModule.cs"
#line 331 "GeometryModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
#line 333 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 334 "GeometryModule.cs"
                                {
#line 335 "GeometryModule.cs"
#line 335 "GeometryModule.cs"
                                    float* csharp2cuda_temp_29 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 335 "GeometryModule.cs"
                                    float csharp2cuda_temp_30 = (source)[csharp2cuda_i32_mul(2, right)];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 336 "GeometryModule.cs"
#line 336 "GeometryModule.cs"
                                    float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 336 "GeometryModule.cs"
                                    float csharp2cuda_temp_32 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
                                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 337 "GeometryModule.cs"
#line 337 "GeometryModule.cs"
                                    int* csharp2cuda_temp_33 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 338 "GeometryModule.cs"
#line 338 "GeometryModule.cs"
                                    int* csharp2cuda_temp_34 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                                }
                            }
                        }
#line 310 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 310 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 341 "GeometryModule.cs"
                float* sorted = target;
#line 342 "GeometryModule.cs"
#line 342 "GeometryModule.cs"
                float** csharp2cuda_temp_35 = &(target);
                (*(csharp2cuda_temp_35) = source);
#line 343 "GeometryModule.cs"
#line 343 "GeometryModule.cs"
                float** csharp2cuda_temp_36 = &(source);
                (*(csharp2cuda_temp_36) = sorted);
            }
#line 308 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 308 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 345 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(points)))))
    {
#line 346 "GeometryModule.cs"
        {
#line 346 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(2, count)))))
                    break;
#line 347 "GeometryModule.cs"
#line 347 "GeometryModule.cs"
                float* csharp2cuda_temp_38 = &((points)[index]);
#line 347 "GeometryModule.cs"
                float csharp2cuda_temp_39 = (source)[index];
                (*(csharp2cuda_temp_38) = csharp2cuda_temp_39);
#line 346 "GeometryModule.cs"
                int* csharp2cuda_temp_37 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
            }
        }
    }
}

#line 198 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const float* points,
    int first,
    int second,
    int third,
    float* center_x,
    float* center_y,
    float* radius_square)
#line 207 "GeometryModule.cs"
{
#line 208 "GeometryModule.cs"
    float first_x = (points)[csharp2cuda_i32_mul(2, first)];
#line 209 "GeometryModule.cs"
    float first_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, first), 1)];
#line 210 "GeometryModule.cs"
    float second_x = (points)[csharp2cuda_i32_mul(2, second)];
#line 211 "GeometryModule.cs"
    float second_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, second), 1)];
#line 212 "GeometryModule.cs"
    float third_x = (points)[csharp2cuda_i32_mul(2, third)];
#line 213 "GeometryModule.cs"
    float third_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, third), 1)];
#line 214 "GeometryModule.cs"
    float denominator = __fmul_rn(2.0f, __fadd_rn(__fadd_rn(__fmul_rn(first_x, __fsub_rn(second_y, third_y)), __fmul_rn(second_x, __fsub_rn(third_y, first_y))), __fmul_rn(third_x, __fsub_rn(first_y, second_y))));
#line 217 "GeometryModule.cs"
    if (((denominator) == (0.0f)))
#line 218 "GeometryModule.cs"
    {
#line 219 "GeometryModule.cs"
#line 219 "GeometryModule.cs"
        float* csharp2cuda_temp_0 = center_x;
        (*(csharp2cuda_temp_0) = 0.0f);
#line 220 "GeometryModule.cs"
#line 220 "GeometryModule.cs"
        float* csharp2cuda_temp_1 = center_y;
        (*(csharp2cuda_temp_1) = 0.0f);
#line 221 "GeometryModule.cs"
#line 221 "GeometryModule.cs"
        float* csharp2cuda_temp_2 = radius_square;
        (*(csharp2cuda_temp_2) = 0.0f);
#line 222 "GeometryModule.cs"
        return false;
    }
#line 224 "GeometryModule.cs"
    float first_square = __fadd_rn(__fmul_rn(first_x, first_x), __fmul_rn(first_y, first_y));
#line 225 "GeometryModule.cs"
    float second_square = __fadd_rn(__fmul_rn(second_x, second_x), __fmul_rn(second_y, second_y));
#line 226 "GeometryModule.cs"
    float third_square = __fadd_rn(__fmul_rn(third_x, third_x), __fmul_rn(third_y, third_y));
#line 227 "GeometryModule.cs"
#line 227 "GeometryModule.cs"
    float* csharp2cuda_temp_3 = center_x;
#line 227 "GeometryModule.cs"
    float csharp2cuda_temp_4 = __fdiv_rn(__fadd_rn(__fadd_rn(__fmul_rn(first_square, __fsub_rn(second_y, third_y)), __fmul_rn(second_square, __fsub_rn(third_y, first_y))), __fmul_rn(third_square, __fsub_rn(first_y, second_y))), denominator);
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 230 "GeometryModule.cs"
#line 230 "GeometryModule.cs"
    float* csharp2cuda_temp_5 = center_y;
#line 230 "GeometryModule.cs"
    float csharp2cuda_temp_6 = __fdiv_rn(__fadd_rn(__fadd_rn(__fmul_rn(first_square, __fsub_rn(third_x, second_x)), __fmul_rn(second_square, __fsub_rn(first_x, third_x))), __fmul_rn(third_square, __fsub_rn(second_x, first_x))), denominator);
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 233 "GeometryModule.cs"
    float csharp2cuda_temp_7 = *(center_x);
#line 233 "GeometryModule.cs"
    float x = __fsub_rn(first_x, csharp2cuda_temp_7);
#line 234 "GeometryModule.cs"
    float csharp2cuda_temp_8 = *(center_y);
#line 234 "GeometryModule.cs"
    float y = __fsub_rn(first_y, csharp2cuda_temp_8);
#line 235 "GeometryModule.cs"
#line 235 "GeometryModule.cs"
    float* csharp2cuda_temp_9 = radius_square;
    (*(csharp2cuda_temp_9) = __fadd_rn(__fmul_rn(x, x), __fmul_rn(y, y)));
#line 236 "GeometryModule.cs"
    return true;
}