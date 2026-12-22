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

#line 46 "GeometryModule.cs"
struct MathBlockGeometryEdge
{
    int from;
    int to;
    double weight;
};

#line 146 "GeometryModule.cs"
__device__ void mathblocks_geometry_barycentric(
    double point_x,
    double point_y,
    double first_x,
    double first_y,
    double second_x,
    double second_y,
    double third_x,
    double third_y,
    double* result);

#line 133 "GeometryModule.cs"
__device__ double mathblocks_geometry_barycentric_denominator(
    double first_x,
    double first_y,
    double second_x,
    double second_y,
    double third_x,
    double third_y);

#line 96 "GeometryModule.cs"
__device__ double mathblocks_geometry_cross(
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y);

#line 393 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 65 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance(
    const double* left,
    int left_index,
    const double* right,
    int right_index);

#line 53 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance_coordinates(
    double left_x,
    double left_y,
    double right_x,
    double right_y);

#line 340 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right);

#line 329 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value);

#line 240 "GeometryModule.cs"
__device__ void mathblocks_geometry_index_order(
    const double* points,
    int count,
    int* order,
    int* buffer);

#line 80 "GeometryModule.cs"
__device__ bool mathblocks_geometry_not_left_turn(
    int* overflow,
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y);

#line 218 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const double* points,
    int left,
    int right);

#line 109 "GeometryModule.cs"
__device__ double mathblocks_geometry_point_to_segment(
    double point_x,
    double point_y,
    double start_x,
    double start_y,
    double end_x,
    double end_y);

#line 358 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count);

#line 282 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(double* points, double* buffer, int count);

#line 177 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const double* points,
    int first,
    int second,
    int third,
    double* center_x,
    double* center_y,
    double* radius_square);

#line 146 "GeometryModule.cs"
__device__ void mathblocks_geometry_barycentric(
    double point_x,
    double point_y,
    double first_x,
    double first_y,
    double second_x,
    double second_y,
    double third_x,
    double third_y,
    double* result)
#line 157 "GeometryModule.cs"
{
#line 158 "GeometryModule.cs"
    double denominator = mathblocks_geometry_barycentric_denominator(first_x, first_y, second_x, second_y, third_x, third_y);
#line 161 "GeometryModule.cs"
    if ((!(isfinite(denominator))))
#line 162 "GeometryModule.cs"
    {
#line 163 "GeometryModule.cs"
#line 163 "GeometryModule.cs"
        double* csharp2cuda_temp_0 = &((result)[0]);
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 164 "GeometryModule.cs"
#line 164 "GeometryModule.cs"
        double* csharp2cuda_temp_1 = &((result)[1]);
        (*(csharp2cuda_temp_1) = mathblocks_quiet_nan());
#line 165 "GeometryModule.cs"
#line 165 "GeometryModule.cs"
        double* csharp2cuda_temp_2 = &((result)[2]);
        (*(csharp2cuda_temp_2) = mathblocks_quiet_nan());
#line 166 "GeometryModule.cs"
        return;
    }
#line 168 "GeometryModule.cs"
    double first_weight = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(second_y, third_y), __dsub_rn(point_x, third_x)), __dmul_rn(__dsub_rn(third_x, second_x), __dsub_rn(point_y, third_y))), denominator);
#line 170 "GeometryModule.cs"
    double second_weight = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(third_y, first_y), __dsub_rn(point_x, third_x)), __dmul_rn(__dsub_rn(first_x, third_x), __dsub_rn(point_y, third_y))), denominator);
#line 172 "GeometryModule.cs"
#line 172 "GeometryModule.cs"
    double* csharp2cuda_temp_3 = &((result)[0]);
    (*(csharp2cuda_temp_3) = first_weight);
#line 173 "GeometryModule.cs"
#line 173 "GeometryModule.cs"
    double* csharp2cuda_temp_4 = &((result)[1]);
    (*(csharp2cuda_temp_4) = second_weight);
#line 174 "GeometryModule.cs"
#line 174 "GeometryModule.cs"
    double* csharp2cuda_temp_5 = &((result)[2]);
    (*(csharp2cuda_temp_5) = __dsub_rn(__dsub_rn(1.0, first_weight), second_weight));
}

#line 133 "GeometryModule.cs"
__device__ double mathblocks_geometry_barycentric_denominator(
    double first_x,
    double first_y,
    double second_x,
    double second_y,
    double third_x,
    double third_y)
#line 141 "GeometryModule.cs"
{
#line 142 "GeometryModule.cs"
    return __dadd_rn(__dmul_rn(__dsub_rn(second_y, third_y), __dsub_rn(first_x, third_x)), __dmul_rn(__dsub_rn(third_x, second_x), __dsub_rn(first_y, third_y)));
}

#line 96 "GeometryModule.cs"
__device__ double mathblocks_geometry_cross(
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y)
#line 104 "GeometryModule.cs"
{
#line 105 "GeometryModule.cs"
    return __dsub_rn(__dmul_rn(__dsub_rn(left_x, origin_x), __dsub_rn(right_y, origin_y)), __dmul_rn(__dsub_rn(left_y, origin_y), __dsub_rn(right_x, origin_x)));
}

#line 393 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 399 "GeometryModule.cs"
{
#line 400 "GeometryModule.cs"
    int thread = threadIdx.x;
#line 401 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 401 "GeometryModule.cs"
    if (((input_count) > (0)))
    {
#line 401 "GeometryModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 401 "GeometryModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 401 "GeometryModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 402 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 402 "GeometryModule.cs"
    if (((input_count) > (1)))
    {
#line 402 "GeometryModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 402 "GeometryModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 402 "GeometryModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 403 "GeometryModule.cs"
    if (((thread) == (0)))
#line 404 "GeometryModule.cs"
    {
#line 405 "GeometryModule.cs"
#line 405 "GeometryModule.cs"
        double* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0);
#line 406 "GeometryModule.cs"
#line 406 "GeometryModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 407 "GeometryModule.cs"
#line 407 "GeometryModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 408 "GeometryModule.cs"
#line 408 "GeometryModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 409 "GeometryModule.cs"
#line 409 "GeometryModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 410 "GeometryModule.cs"
#line 410 "GeometryModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 410 "GeometryModule.cs"
        bool csharp2cuda_temp_8;
#line 410 "GeometryModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 410 "GeometryModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 410 "GeometryModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 411 "GeometryModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 412 "GeometryModule.cs"
#line 412 "GeometryModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 412 "GeometryModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 412 "GeometryModule.cs"
            bool csharp2cuda_temp_11;
#line 412 "GeometryModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 412 "GeometryModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 412 "GeometryModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 414 "GeometryModule.cs"
    __syncthreads();
#line 415 "GeometryModule.cs"
#line 415 "GeometryModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 416 "GeometryModule.cs"
        return;
    }
#line 418 "GeometryModule.cs"
    double* csharp2cuda_temp_13;
#line 418 "GeometryModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 418 "GeometryModule.cs"
        csharp2cuda_temp_13 = ((double*)(nullptr));
    }
    else
    {
#line 418 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 418 "GeometryModule.cs"
        csharp2cuda_temp_13 = ((double*)(csharp2cuda_temp_14));
    }
#line 418 "GeometryModule.cs"
    const double* a = csharp2cuda_temp_13;
#line 419 "GeometryModule.cs"
    double* csharp2cuda_temp_15;
#line 419 "GeometryModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 419 "GeometryModule.cs"
        csharp2cuda_temp_15 = ((double*)(nullptr));
    }
    else
    {
#line 419 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 419 "GeometryModule.cs"
        csharp2cuda_temp_15 = ((double*)(csharp2cuda_temp_16));
    }
#line 419 "GeometryModule.cs"
    const double* b = csharp2cuda_temp_15;
#line 420 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 420 "GeometryModule.cs"
    double* result = ((double*)(csharp2cuda_temp_17));
#line 421 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 421 "GeometryModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_18));
#line 423 "GeometryModule.cs"
    if (((thread) == (0)))
#line 424 "GeometryModule.cs"
    {
#line 425 "GeometryModule.cs"
        switch (opcode)
        {
#line 427 "GeometryModule.cs"
            case 0:
#line 428 "GeometryModule.cs"
#line 428 "GeometryModule.cs"
                bool csharp2cuda_temp_19 = mathblocks_sequence_set_vector_shape(output, 3);
                if ((!(csharp2cuda_temp_19)))
                {
#line 429 "GeometryModule.cs"
                    break;
                }
#line 430 "GeometryModule.cs"
#line 430 "GeometryModule.cs"
                int csharp2cuda_temp_20 = (first)->count;
#line 430 "GeometryModule.cs"
                bool csharp2cuda_temp_21;
#line 430 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_20) != (1))))
                {
#line 430 "GeometryModule.cs"
                    int csharp2cuda_temp_22 = (second)->count;
#line 430 "GeometryModule.cs"
                    csharp2cuda_temp_21 = ((csharp2cuda_temp_22) != (3));
                }
                else
                {
#line 430 "GeometryModule.cs"
                    csharp2cuda_temp_21 = true;
                }
                if (csharp2cuda_temp_21)
#line 431 "GeometryModule.cs"
                {
#line 432 "GeometryModule.cs"
#line 432 "GeometryModule.cs"
                    int* csharp2cuda_temp_23 = &((output)->valid);
                    (*(csharp2cuda_temp_23) = 0);
#line 433 "GeometryModule.cs"
                    break;
                }
#line 435 "GeometryModule.cs"
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_24 = (a)[0];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_25 = (a)[1];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_26 = (b)[0];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_27 = (b)[1];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_28 = (b)[2];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_29 = (b)[3];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_30 = (b)[4];
#line 436 "GeometryModule.cs"
                double csharp2cuda_temp_31 = (b)[5];
                mathblocks_geometry_barycentric(csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_temp_27, csharp2cuda_temp_28, csharp2cuda_temp_29, csharp2cuda_temp_30, csharp2cuda_temp_31, result);
#line 437 "GeometryModule.cs"
                {
#line 437 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (3))))
                            break;
#line 438 "GeometryModule.cs"
#line 438 "GeometryModule.cs"
                        double csharp2cuda_temp_33 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_33))))
                        {
#line 438 "GeometryModule.cs"
#line 438 "GeometryModule.cs"
                            int* csharp2cuda_temp_34 = &((output)->valid);
                            (*(csharp2cuda_temp_34) = 0);
                        }
#line 437 "GeometryModule.cs"
                        int* csharp2cuda_temp_32 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                    }
                }
#line 439 "GeometryModule.cs"
                break;
#line 440 "GeometryModule.cs"
            case 1:
#line 441 "GeometryModule.cs"
#line 441 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &((output)->rows);
                (*(csharp2cuda_temp_35) = 1);
#line 442 "GeometryModule.cs"
#line 442 "GeometryModule.cs"
                int* csharp2cuda_temp_36 = &((output)->count);
                (*(csharp2cuda_temp_36) = 1);
#line 443 "GeometryModule.cs"
#line 443 "GeometryModule.cs"
                int csharp2cuda_temp_37 = (first)->count;
#line 443 "GeometryModule.cs"
                bool csharp2cuda_temp_38;
#line 443 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_37) <= (0))))
                {
#line 443 "GeometryModule.cs"
                    bool csharp2cuda_temp_39 = mathblocks_result_fits(output, ((long long)(1)));
#line 443 "GeometryModule.cs"
                    csharp2cuda_temp_38 = (!(csharp2cuda_temp_39));
                }
                else
                {
#line 443 "GeometryModule.cs"
                    csharp2cuda_temp_38 = true;
                }
                if (csharp2cuda_temp_38)
#line 444 "GeometryModule.cs"
                {
#line 445 "GeometryModule.cs"
#line 445 "GeometryModule.cs"
                    int* csharp2cuda_temp_40 = &((output)->valid);
                    (*(csharp2cuda_temp_40) = 0);
#line 446 "GeometryModule.cs"
                    break;
                }
#line 448 "GeometryModule.cs"
#line 448 "GeometryModule.cs"
                double* csharp2cuda_temp_41 = &((result)[0]);
                (*(csharp2cuda_temp_41) = 0.0);
#line 449 "GeometryModule.cs"
#line 449 "GeometryModule.cs"
                double* csharp2cuda_temp_42 = &((result)[1]);
                (*(csharp2cuda_temp_42) = 0.0);
#line 450 "GeometryModule.cs"
                {
#line 450 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 450 "GeometryModule.cs"
                        int csharp2cuda_temp_44 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_44))))
                            break;
#line 451 "GeometryModule.cs"
                        {
#line 452 "GeometryModule.cs"
#line 452 "GeometryModule.cs"
                            double* csharp2cuda_temp_45 = &((result)[0]);
#line 452 "GeometryModule.cs"
                            double csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
#line 452 "GeometryModule.cs"
                            double csharp2cuda_temp_47 = (a)[csharp2cuda_i32_mul(2, index)];
                            (*(csharp2cuda_temp_45) = __dadd_rn(csharp2cuda_temp_46, csharp2cuda_temp_47));
#line 453 "GeometryModule.cs"
#line 453 "GeometryModule.cs"
                            double* csharp2cuda_temp_48 = &((result)[1]);
#line 453 "GeometryModule.cs"
                            double csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
#line 453 "GeometryModule.cs"
                            double csharp2cuda_temp_50 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                            (*(csharp2cuda_temp_48) = __dadd_rn(csharp2cuda_temp_49, csharp2cuda_temp_50));
                        }
#line 450 "GeometryModule.cs"
                        int* csharp2cuda_temp_43 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_43));
                    }
                }
#line 455 "GeometryModule.cs"
#line 455 "GeometryModule.cs"
                double* csharp2cuda_temp_51 = &((result)[0]);
#line 455 "GeometryModule.cs"
                double csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 455 "GeometryModule.cs"
                int csharp2cuda_temp_53 = (first)->count;
                (*(csharp2cuda_temp_51) = __ddiv_rn(csharp2cuda_temp_52, ((double)(csharp2cuda_temp_53))));
#line 456 "GeometryModule.cs"
#line 456 "GeometryModule.cs"
                double* csharp2cuda_temp_54 = &((result)[1]);
#line 456 "GeometryModule.cs"
                double csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
#line 456 "GeometryModule.cs"
                int csharp2cuda_temp_56 = (first)->count;
                (*(csharp2cuda_temp_54) = __ddiv_rn(csharp2cuda_temp_55, ((double)(csharp2cuda_temp_56))));
#line 457 "GeometryModule.cs"
#line 457 "GeometryModule.cs"
                double csharp2cuda_temp_57 = (result)[0];
#line 457 "GeometryModule.cs"
                bool csharp2cuda_temp_58;
#line 457 "GeometryModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_57)))))
                {
#line 457 "GeometryModule.cs"
                    double csharp2cuda_temp_59 = (result)[1];
#line 457 "GeometryModule.cs"
                    csharp2cuda_temp_58 = (!(isfinite(csharp2cuda_temp_59)));
                }
                else
                {
#line 457 "GeometryModule.cs"
                    csharp2cuda_temp_58 = true;
                }
                if (csharp2cuda_temp_58)
                {
#line 457 "GeometryModule.cs"
#line 457 "GeometryModule.cs"
                    int* csharp2cuda_temp_60 = &((output)->valid);
                    (*(csharp2cuda_temp_60) = 0);
                }
#line 458 "GeometryModule.cs"
                break;
#line 459 "GeometryModule.cs"
            case 2:
#line 460 "GeometryModule.cs"
#line 460 "GeometryModule.cs"
                int csharp2cuda_temp_61 = (first)->count;
                if (((csharp2cuda_temp_61) != (3)))
#line 461 "GeometryModule.cs"
                {
#line 462 "GeometryModule.cs"
#line 462 "GeometryModule.cs"
                    int* csharp2cuda_temp_62 = &((output)->valid);
                    (*(csharp2cuda_temp_62) = 0);
#line 463 "GeometryModule.cs"
                    break;
                }
#line 465 "GeometryModule.cs"
                {
#line 466 "GeometryModule.cs"
                    double first_length = mathblocks_geometry_distance(a, 1, a, 2);
#line 467 "GeometryModule.cs"
                    double second_length = mathblocks_geometry_distance(a, 0, a, 2);
#line 468 "GeometryModule.cs"
                    double third_length = mathblocks_geometry_distance(a, 0, a, 1);
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_63 = (a)[0];
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_64 = (a)[1];
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_65 = (a)[2];
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_66 = (a)[3];
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_67 = (a)[4];
#line 470 "GeometryModule.cs"
                    double csharp2cuda_temp_68 = (a)[5];
#line 469 "GeometryModule.cs"
                    double cross = mathblocks_geometry_cross(csharp2cuda_temp_63, csharp2cuda_temp_64, csharp2cuda_temp_65, csharp2cuda_temp_66, csharp2cuda_temp_67, csharp2cuda_temp_68);
#line 471 "GeometryModule.cs"
#line 471 "GeometryModule.cs"
                    double* csharp2cuda_temp_69 = &((output)->scalar_value);
#line 471 "GeometryModule.cs"
                    double csharp2cuda_temp_70 = __ddiv_rn(__dmul_rn(__dmul_rn(first_length, second_length), third_length), __dmul_rn(2.0, fabs(cross)));
                    (*(csharp2cuda_temp_69) = csharp2cuda_temp_70);
#line 473 "GeometryModule.cs"
                    break;
                }
#line 475 "GeometryModule.cs"
            case 3:
#line 476 "GeometryModule.cs"
#line 476 "GeometryModule.cs"
                int csharp2cuda_temp_71 = (first)->count;
#line 476 "GeometryModule.cs"
                bool csharp2cuda_temp_72;
#line 476 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_71) < (3))))
                {
#line 476 "GeometryModule.cs"
                    int csharp2cuda_temp_73 = (second)->count;
#line 476 "GeometryModule.cs"
                    csharp2cuda_temp_72 = ((csharp2cuda_temp_73) != (1));
                }
                else
                {
#line 476 "GeometryModule.cs"
                    csharp2cuda_temp_72 = true;
                }
                if (csharp2cuda_temp_72)
#line 477 "GeometryModule.cs"
                {
#line 478 "GeometryModule.cs"
#line 478 "GeometryModule.cs"
                    int* csharp2cuda_temp_74 = &((output)->valid);
                    (*(csharp2cuda_temp_74) = 0);
#line 479 "GeometryModule.cs"
                    break;
                }
#line 481 "GeometryModule.cs"
                {
#line 482 "GeometryModule.cs"
                    bool inside = false;
#line 483 "GeometryModule.cs"
                    double point_x = (b)[0];
#line 484 "GeometryModule.cs"
                    double point_y = (b)[1];
#line 485 "GeometryModule.cs"
                    {
#line 485 "GeometryModule.cs"
                        int current = 0;
                        while (true)
                        {
#line 485 "GeometryModule.cs"
                            int csharp2cuda_temp_76 = (first)->count;
                            if (!(((current) < (csharp2cuda_temp_76))))
                                break;
#line 486 "GeometryModule.cs"
                            {
#line 487 "GeometryModule.cs"
                                int csharp2cuda_temp_77;
#line 487 "GeometryModule.cs"
                                if (((current) == (0)))
                                {
#line 487 "GeometryModule.cs"
                                    int csharp2cuda_temp_78 = (first)->count;
#line 487 "GeometryModule.cs"
                                    csharp2cuda_temp_77 = csharp2cuda_i32_sub(csharp2cuda_temp_78, 1);
                                }
                                else
                                {
#line 487 "GeometryModule.cs"
                                    csharp2cuda_temp_77 = csharp2cuda_i32_sub(current, 1);
                                }
#line 487 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_77;
#line 488 "GeometryModule.cs"
                                double left_x = (a)[csharp2cuda_i32_mul(2, current)];
#line 489 "GeometryModule.cs"
                                double left_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, current), 1)];
#line 490 "GeometryModule.cs"
                                double right_x = (a)[csharp2cuda_i32_mul(2, previous)];
#line 491 "GeometryModule.cs"
                                double right_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, previous), 1)];
#line 492 "GeometryModule.cs"
                                if (((mathblocks_geometry_point_to_segment(point_x, point_y, left_x, left_y, right_x, right_y)) == (0.0)))
#line 494 "GeometryModule.cs"
                                {
#line 495 "GeometryModule.cs"
#line 495 "GeometryModule.cs"
                                    bool* csharp2cuda_temp_79 = &(inside);
                                    (*(csharp2cuda_temp_79) = true);
#line 496 "GeometryModule.cs"
                                    break;
                                }
#line 498 "GeometryModule.cs"
                                if (((((left_y) > (point_y))) != (((right_y) > (point_y)))))
#line 499 "GeometryModule.cs"
                                {
#line 501 "GeometryModule.cs"
                                    double csharp2cuda_temp_80 = __ddiv_rn(__dmul_rn(__dsub_rn(right_x, left_x), __dsub_rn(point_y, left_y)), __dsub_rn(right_y, left_y));
#line 501 "GeometryModule.cs"
                                    double crossing = __dadd_rn(csharp2cuda_temp_80, left_x);
#line 503 "GeometryModule.cs"
                                    if ((!(isfinite(crossing))))
                                    {
#line 504 "GeometryModule.cs"
#line 504 "GeometryModule.cs"
                                        int* csharp2cuda_temp_81 = &((output)->valid);
                                        (*(csharp2cuda_temp_81) = 0);
                                    }
#line 505 "GeometryModule.cs"
                                    if (((point_x) < (crossing)))
                                    {
#line 506 "GeometryModule.cs"
#line 506 "GeometryModule.cs"
                                        bool* csharp2cuda_temp_82 = &(inside);
                                        (*(csharp2cuda_temp_82) = (!(inside)));
                                    }
                                }
                            }
#line 485 "GeometryModule.cs"
                            int* csharp2cuda_temp_75 = &(current);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
                        }
                    }
#line 509 "GeometryModule.cs"
#line 509 "GeometryModule.cs"
                    int* csharp2cuda_temp_83 = &((output)->boolean_value);
#line 509 "GeometryModule.cs"
                    int csharp2cuda_temp_84;
#line 509 "GeometryModule.cs"
                    if (inside)
                    {
#line 509 "GeometryModule.cs"
                        csharp2cuda_temp_84 = 1;
                    }
                    else
                    {
#line 509 "GeometryModule.cs"
                        csharp2cuda_temp_84 = 0;
                    }
                    (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
#line 510 "GeometryModule.cs"
                    break;
                }
#line 512 "GeometryModule.cs"
            case 4:
#line 513 "GeometryModule.cs"
#line 513 "GeometryModule.cs"
                int csharp2cuda_temp_85 = (first)->count;
#line 513 "GeometryModule.cs"
                bool csharp2cuda_temp_86;
#line 513 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_85) <= (0))))
                {
#line 513 "GeometryModule.cs"
                    csharp2cuda_temp_86 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 513 "GeometryModule.cs"
                    csharp2cuda_temp_86 = true;
                }
                if (csharp2cuda_temp_86)
#line 514 "GeometryModule.cs"
                {
#line 515 "GeometryModule.cs"
#line 515 "GeometryModule.cs"
                    int* csharp2cuda_temp_87 = &((output)->valid);
                    (*(csharp2cuda_temp_87) = 0);
#line 516 "GeometryModule.cs"
                    break;
                }
#line 518 "GeometryModule.cs"
                {
#line 519 "GeometryModule.cs"
                    double* sorted = scratch;
#line 520 "GeometryModule.cs"
                    int csharp2cuda_temp_88 = (first)->count;
#line 520 "GeometryModule.cs"
                    double* hull = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_88, 4));
#line 521 "GeometryModule.cs"
                    {
#line 521 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 521 "GeometryModule.cs"
                            int csharp2cuda_temp_90 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_90, 2)))))
                                break;
#line 522 "GeometryModule.cs"
#line 522 "GeometryModule.cs"
                            double* csharp2cuda_temp_91 = &((sorted)[index]);
#line 522 "GeometryModule.cs"
                            double csharp2cuda_temp_92 = (a)[index];
                            (*(csharp2cuda_temp_91) = csharp2cuda_temp_92);
#line 521 "GeometryModule.cs"
                            int* csharp2cuda_temp_89 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_89));
                        }
                    }
#line 523 "GeometryModule.cs"
#line 523 "GeometryModule.cs"
                    int csharp2cuda_temp_93 = (first)->count;
#line 523 "GeometryModule.cs"
                    int csharp2cuda_temp_94 = (first)->count;
                    mathblocks_geometry_sort_points(sorted, csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_93, 2)), csharp2cuda_temp_94);
#line 524 "GeometryModule.cs"
                    int unique_count = 0;
#line 525 "GeometryModule.cs"
                    {
#line 525 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 525 "GeometryModule.cs"
                            int csharp2cuda_temp_96 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_96))))
                                break;
#line 526 "GeometryModule.cs"
                            {
#line 527 "GeometryModule.cs"
                                double x = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 528 "GeometryModule.cs"
                                double y = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 529 "GeometryModule.cs"
#line 529 "GeometryModule.cs"
                                bool csharp2cuda_temp_97;
#line 529 "GeometryModule.cs"
                                if (((unique_count) > (0)))
                                {
#line 529 "GeometryModule.cs"
                                    double csharp2cuda_temp_98 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1))];
#line 529 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = ((csharp2cuda_temp_98) == (x));
                                }
                                else
                                {
#line 529 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = false;
                                }
#line 529 "GeometryModule.cs"
                                bool csharp2cuda_temp_99;
#line 529 "GeometryModule.cs"
                                if (csharp2cuda_temp_97)
                                {
#line 529 "GeometryModule.cs"
                                    double csharp2cuda_temp_100 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1)), 1)];
#line 529 "GeometryModule.cs"
                                    csharp2cuda_temp_99 = ((csharp2cuda_temp_100) == (y));
                                }
                                else
                                {
#line 529 "GeometryModule.cs"
                                    csharp2cuda_temp_99 = false;
                                }
                                if (csharp2cuda_temp_99)
                                {
#line 530 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_4;
                                }
#line 531 "GeometryModule.cs"
#line 531 "GeometryModule.cs"
                                double* csharp2cuda_temp_101 = &((sorted)[csharp2cuda_i32_mul(2, unique_count)]);
                                (*(csharp2cuda_temp_101) = x);
#line 532 "GeometryModule.cs"
#line 532 "GeometryModule.cs"
                                double* csharp2cuda_temp_102 = &((sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, unique_count), 1)]);
                                (*(csharp2cuda_temp_102) = y);
#line 533 "GeometryModule.cs"
#line 533 "GeometryModule.cs"
                                int* csharp2cuda_temp_103 = &(unique_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_103));
                            }
                            csharp2cuda_for_continue_4:
#line 525 "GeometryModule.cs"
                            int* csharp2cuda_temp_95 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_95));
                        }
                    }
#line 535 "GeometryModule.cs"
                    int count = 0;
#line 536 "GeometryModule.cs"
                    int hull_overflow = 0;
#line 537 "GeometryModule.cs"
                    if (((unique_count) <= (1)))
#line 538 "GeometryModule.cs"
                    {
#line 539 "GeometryModule.cs"
#line 539 "GeometryModule.cs"
                        int* csharp2cuda_temp_104 = &(count);
                        (*(csharp2cuda_temp_104) = unique_count);
#line 540 "GeometryModule.cs"
                        if (((count) == (1)))
#line 541 "GeometryModule.cs"
                        {
#line 542 "GeometryModule.cs"
#line 542 "GeometryModule.cs"
                            double* csharp2cuda_temp_105 = &((hull)[0]);
#line 542 "GeometryModule.cs"
                            double csharp2cuda_temp_106 = (sorted)[0];
                            (*(csharp2cuda_temp_105) = csharp2cuda_temp_106);
#line 543 "GeometryModule.cs"
#line 543 "GeometryModule.cs"
                            double* csharp2cuda_temp_107 = &((hull)[1]);
#line 543 "GeometryModule.cs"
                            double csharp2cuda_temp_108 = (sorted)[1];
                            (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
                        }
                    }
                    else
#line 547 "GeometryModule.cs"
                    {
#line 548 "GeometryModule.cs"
                        {
#line 548 "GeometryModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (unique_count))))
                                    break;
#line 549 "GeometryModule.cs"
                                {
#line 550 "GeometryModule.cs"
                                    while (true)
                                    {
#line 550 "GeometryModule.cs"
                                        bool csharp2cuda_temp_110;
#line 550 "GeometryModule.cs"
                                        if (((count) >= (2)))
                                        {
#line 551 "GeometryModule.cs"
                                            int* csharp2cuda_temp_111 = &(hull_overflow);
#line 552 "GeometryModule.cs"
                                            double csharp2cuda_temp_112 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 552 "GeometryModule.cs"
                                            double csharp2cuda_temp_113 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 553 "GeometryModule.cs"
                                            double csharp2cuda_temp_114 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 553 "GeometryModule.cs"
                                            double csharp2cuda_temp_115 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 554 "GeometryModule.cs"
                                            double csharp2cuda_temp_116 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 554 "GeometryModule.cs"
                                            double csharp2cuda_temp_117 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 550 "GeometryModule.cs"
                                            csharp2cuda_temp_110 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_111, csharp2cuda_temp_112, csharp2cuda_temp_113, csharp2cuda_temp_114, csharp2cuda_temp_115, csharp2cuda_temp_116, csharp2cuda_temp_117);
                                        }
                                        else
                                        {
#line 550 "GeometryModule.cs"
                                            csharp2cuda_temp_110 = false;
                                        }
                                        if (!(csharp2cuda_temp_110))
                                            break;
#line 555 "GeometryModule.cs"
                                        {
#line 556 "GeometryModule.cs"
#line 556 "GeometryModule.cs"
                                            int* csharp2cuda_temp_118 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_118));
                                        }
                                    }
#line 558 "GeometryModule.cs"
#line 558 "GeometryModule.cs"
                                    double* csharp2cuda_temp_119 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 558 "GeometryModule.cs"
                                    double csharp2cuda_temp_120 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_119) = csharp2cuda_temp_120);
#line 559 "GeometryModule.cs"
#line 559 "GeometryModule.cs"
                                    double* csharp2cuda_temp_121 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 559 "GeometryModule.cs"
                                    double csharp2cuda_temp_122 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_121) = csharp2cuda_temp_122);
#line 560 "GeometryModule.cs"
#line 560 "GeometryModule.cs"
                                    int* csharp2cuda_temp_123 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                                }
#line 548 "GeometryModule.cs"
                                int* csharp2cuda_temp_109 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                            }
                        }
#line 562 "GeometryModule.cs"
                        int lower_count = count;
#line 563 "GeometryModule.cs"
                        {
#line 563 "GeometryModule.cs"
                            int index = csharp2cuda_i32_sub(unique_count, 2);
                            while (true)
                            {
                                if (!(((index) >= (0))))
                                    break;
#line 564 "GeometryModule.cs"
                                {
#line 565 "GeometryModule.cs"
                                    while (true)
                                    {
#line 565 "GeometryModule.cs"
                                        bool csharp2cuda_temp_125;
#line 565 "GeometryModule.cs"
                                        if (((count) > (lower_count)))
                                        {
#line 566 "GeometryModule.cs"
                                            int* csharp2cuda_temp_126 = &(hull_overflow);
#line 567 "GeometryModule.cs"
                                            double csharp2cuda_temp_127 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 567 "GeometryModule.cs"
                                            double csharp2cuda_temp_128 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 568 "GeometryModule.cs"
                                            double csharp2cuda_temp_129 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 568 "GeometryModule.cs"
                                            double csharp2cuda_temp_130 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 569 "GeometryModule.cs"
                                            double csharp2cuda_temp_131 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 569 "GeometryModule.cs"
                                            double csharp2cuda_temp_132 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 565 "GeometryModule.cs"
                                            csharp2cuda_temp_125 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_126, csharp2cuda_temp_127, csharp2cuda_temp_128, csharp2cuda_temp_129, csharp2cuda_temp_130, csharp2cuda_temp_131, csharp2cuda_temp_132);
                                        }
                                        else
                                        {
#line 565 "GeometryModule.cs"
                                            csharp2cuda_temp_125 = false;
                                        }
                                        if (!(csharp2cuda_temp_125))
                                            break;
#line 570 "GeometryModule.cs"
                                        {
#line 571 "GeometryModule.cs"
#line 571 "GeometryModule.cs"
                                            int* csharp2cuda_temp_133 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_133));
                                        }
                                    }
#line 573 "GeometryModule.cs"
#line 573 "GeometryModule.cs"
                                    double* csharp2cuda_temp_134 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 573 "GeometryModule.cs"
                                    double csharp2cuda_temp_135 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_134) = csharp2cuda_temp_135);
#line 574 "GeometryModule.cs"
#line 574 "GeometryModule.cs"
                                    double* csharp2cuda_temp_136 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 574 "GeometryModule.cs"
                                    double csharp2cuda_temp_137 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_136) = csharp2cuda_temp_137);
#line 575 "GeometryModule.cs"
#line 575 "GeometryModule.cs"
                                    int* csharp2cuda_temp_138 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_138));
                                }
#line 563 "GeometryModule.cs"
                                int* csharp2cuda_temp_124 = &(index);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_124));
                            }
                        }
#line 577 "GeometryModule.cs"
#line 577 "GeometryModule.cs"
                        int* csharp2cuda_temp_139 = &(count);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_139));
                    }
#line 579 "GeometryModule.cs"
                    if (((hull_overflow) != (0)))
                    {
#line 580 "GeometryModule.cs"
#line 580 "GeometryModule.cs"
                        int* csharp2cuda_temp_140 = &((output)->valid);
                        (*(csharp2cuda_temp_140) = 0);
                    }
#line 581 "GeometryModule.cs"
#line 581 "GeometryModule.cs"
                    int* csharp2cuda_temp_141 = &((output)->rows);
                    (*(csharp2cuda_temp_141) = count);
#line 582 "GeometryModule.cs"
#line 582 "GeometryModule.cs"
                    int* csharp2cuda_temp_142 = &((output)->count);
                    (*(csharp2cuda_temp_142) = count);
#line 583 "GeometryModule.cs"
#line 583 "GeometryModule.cs"
                    bool csharp2cuda_temp_143 = mathblocks_result_fits(output, ((long long)(count)));
                    if ((!(csharp2cuda_temp_143)))
#line 584 "GeometryModule.cs"
                    {
#line 585 "GeometryModule.cs"
#line 585 "GeometryModule.cs"
                        int* csharp2cuda_temp_144 = &((output)->valid);
                        (*(csharp2cuda_temp_144) = 0);
#line 586 "GeometryModule.cs"
                        break;
                    }
#line 588 "GeometryModule.cs"
                    {
#line 588 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, 2)))))
                                break;
#line 589 "GeometryModule.cs"
#line 589 "GeometryModule.cs"
                            double* csharp2cuda_temp_146 = &((result)[index]);
#line 589 "GeometryModule.cs"
                            double csharp2cuda_temp_147 = (hull)[index];
                            (*(csharp2cuda_temp_146) = csharp2cuda_temp_147);
#line 588 "GeometryModule.cs"
                            int* csharp2cuda_temp_145 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_145));
                        }
                    }
#line 590 "GeometryModule.cs"
                    break;
                }
#line 592 "GeometryModule.cs"
            case 5:
#line 593 "GeometryModule.cs"
#line 593 "GeometryModule.cs"
                int csharp2cuda_temp_148 = (first)->count;
#line 593 "GeometryModule.cs"
                bool csharp2cuda_temp_149;
#line 593 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_148) < (2))))
                {
#line 593 "GeometryModule.cs"
                    csharp2cuda_temp_149 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 593 "GeometryModule.cs"
                    csharp2cuda_temp_149 = true;
                }
                if (csharp2cuda_temp_149)
#line 594 "GeometryModule.cs"
                {
#line 595 "GeometryModule.cs"
#line 595 "GeometryModule.cs"
                    int* csharp2cuda_temp_150 = &((output)->valid);
                    (*(csharp2cuda_temp_150) = 0);
#line 596 "GeometryModule.cs"
                    break;
                }
#line 598 "GeometryModule.cs"
                {
#line 599 "GeometryModule.cs"
                    int count = (first)->count;
#line 600 "GeometryModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 601 "GeometryModule.cs"
                    int* ordered = csharp2cuda_pointer_add(adjacency, csharp2cuda_i32_mul(count, count));
#line 602 "GeometryModule.cs"
                    {
#line 602 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, count)))))
                                break;
#line 603 "GeometryModule.cs"
#line 603 "GeometryModule.cs"
                            int* csharp2cuda_temp_152 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_152) = 0);
#line 602 "GeometryModule.cs"
                            int* csharp2cuda_temp_151 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_151));
                        }
                    }
#line 604 "GeometryModule.cs"
                    {
#line 604 "GeometryModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (count))))
                                break;
#line 605 "GeometryModule.cs"
                            {
#line 606 "GeometryModule.cs"
                                {
#line 606 "GeometryModule.cs"
                                    int second_index = csharp2cuda_i32_add(first_index, 1);
                                    while (true)
                                    {
                                        if (!(((second_index) < (count))))
                                            break;
#line 607 "GeometryModule.cs"
                                        {
#line 608 "GeometryModule.cs"
                                            {
#line 608 "GeometryModule.cs"
                                                int third_index = csharp2cuda_i32_add(second_index, 1);
                                                while (true)
                                                {
                                                    if (!(((third_index) < (count))))
                                                        break;
#line 609 "GeometryModule.cs"
                                                    {
#line 610 "GeometryModule.cs"
                                                        double center_x;
#line 611 "GeometryModule.cs"
                                                        double center_y;
#line 612 "GeometryModule.cs"
                                                        double radius_square;
#line 613 "GeometryModule.cs"
#line 615 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_156 = &(center_x);
#line 615 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_157 = &(center_y);
#line 615 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_158 = &(radius_square);
#line 613 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_159 = mathblocks_geometry_try_circumcircle(a, first_index, second_index, third_index, csharp2cuda_temp_156, csharp2cuda_temp_157, csharp2cuda_temp_158);
                                                        if ((!(csharp2cuda_temp_159)))
#line 616 "GeometryModule.cs"
                                                        {
#line 617 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 619 "GeometryModule.cs"
                                                        bool empty = true;
#line 620 "GeometryModule.cs"
                                                        {
#line 620 "GeometryModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
                                                                if (!(((index) < (count))))
                                                                    break;
#line 621 "GeometryModule.cs"
                                                                {
#line 622 "GeometryModule.cs"
#line 622 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_161;
#line 622 "GeometryModule.cs"
                                                                    if (!(((index) == (first_index))))
                                                                    {
#line 622 "GeometryModule.cs"
                                                                        csharp2cuda_temp_161 = ((index) == (second_index));
                                                                    }
                                                                    else
                                                                    {
#line 622 "GeometryModule.cs"
                                                                        csharp2cuda_temp_161 = true;
                                                                    }
#line 622 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_162;
#line 622 "GeometryModule.cs"
                                                                    if (!(csharp2cuda_temp_161))
                                                                    {
#line 622 "GeometryModule.cs"
                                                                        csharp2cuda_temp_162 = ((index) == (third_index));
                                                                    }
                                                                    else
                                                                    {
#line 622 "GeometryModule.cs"
                                                                        csharp2cuda_temp_162 = true;
                                                                    }
                                                                    if (csharp2cuda_temp_162)
                                                                    {
#line 623 "GeometryModule.cs"
                                                                        goto csharp2cuda_for_continue_9;
                                                                    }
#line 624 "GeometryModule.cs"
                                                                    double csharp2cuda_temp_163 = (a)[csharp2cuda_i32_mul(2, index)];
#line 624 "GeometryModule.cs"
                                                                    double x = __dsub_rn(csharp2cuda_temp_163, center_x);
#line 625 "GeometryModule.cs"
                                                                    double csharp2cuda_temp_164 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 625 "GeometryModule.cs"
                                                                    double y = __dsub_rn(csharp2cuda_temp_164, center_y);
#line 626 "GeometryModule.cs"
                                                                    if (((__dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y))) < (radius_square)))
#line 627 "GeometryModule.cs"
                                                                    {
#line 628 "GeometryModule.cs"
#line 628 "GeometryModule.cs"
                                                                        bool* csharp2cuda_temp_165 = &(empty);
                                                                        (*(csharp2cuda_temp_165) = false);
#line 629 "GeometryModule.cs"
                                                                        break;
                                                                    }
                                                                }
                                                                csharp2cuda_for_continue_9:
#line 620 "GeometryModule.cs"
                                                                int* csharp2cuda_temp_160 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                                                            }
                                                        }
#line 632 "GeometryModule.cs"
                                                        if ((!(empty)))
                                                        {
#line 633 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 634 "GeometryModule.cs"
#line 634 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_166 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), second_index)]);
                                                        (*(csharp2cuda_temp_166) = 1);
#line 635 "GeometryModule.cs"
#line 635 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_167 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_167) = 1);
#line 636 "GeometryModule.cs"
#line 636 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_168 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_168) = 1);
                                                    }
                                                    csharp2cuda_for_continue_10:
#line 608 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_155 = &(third_index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_155));
                                                }
                                            }
                                        }
#line 606 "GeometryModule.cs"
                                        int* csharp2cuda_temp_154 = &(second_index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_154));
                                    }
                                }
                            }
#line 604 "GeometryModule.cs"
                            int* csharp2cuda_temp_153 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_153));
                        }
                    }
#line 640 "GeometryModule.cs"
                    int edge_count = 0;
#line 641 "GeometryModule.cs"
                    {
#line 641 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 642 "GeometryModule.cs"
                            {
#line 642 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (count))))
                                        break;
#line 643 "GeometryModule.cs"
#line 643 "GeometryModule.cs"
                                    int* csharp2cuda_temp_171 = &(edge_count);
#line 643 "GeometryModule.cs"
                                    int csharp2cuda_temp_172 = *(csharp2cuda_temp_171);
#line 643 "GeometryModule.cs"
                                    int csharp2cuda_temp_173 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                    (*(csharp2cuda_temp_171) = csharp2cuda_i32_add(csharp2cuda_temp_172, csharp2cuda_temp_173));
#line 642 "GeometryModule.cs"
                                    int* csharp2cuda_temp_170 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
                                }
                            }
#line 641 "GeometryModule.cs"
                            int* csharp2cuda_temp_169 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                        }
                    }
#line 644 "GeometryModule.cs"
                    if (((edge_count) == (0)))
#line 645 "GeometryModule.cs"
                    {
#line 646 "GeometryModule.cs"
                        mathblocks_geometry_index_order(a, count, ordered, csharp2cuda_pointer_add(ordered, count));
#line 647 "GeometryModule.cs"
                        {
#line 647 "GeometryModule.cs"
                            int index = 1;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 648 "GeometryModule.cs"
                                {
#line 649 "GeometryModule.cs"
                                    int csharp2cuda_temp_175 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 649 "GeometryModule.cs"
                                    int csharp2cuda_temp_176 = (ordered)[index];
#line 649 "GeometryModule.cs"
                                    int csharp2cuda_temp_177;
#line 649 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_175) < (csharp2cuda_temp_176)))
                                    {
#line 649 "GeometryModule.cs"
                                        csharp2cuda_temp_177 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
                                    else
                                    {
#line 649 "GeometryModule.cs"
                                        csharp2cuda_temp_177 = (ordered)[index];
                                    }
#line 649 "GeometryModule.cs"
                                    int left = csharp2cuda_temp_177;
#line 652 "GeometryModule.cs"
                                    int csharp2cuda_temp_178 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 652 "GeometryModule.cs"
                                    int csharp2cuda_temp_179 = (ordered)[index];
#line 652 "GeometryModule.cs"
                                    int csharp2cuda_temp_180;
#line 652 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_178) < (csharp2cuda_temp_179)))
                                    {
#line 652 "GeometryModule.cs"
                                        csharp2cuda_temp_180 = (ordered)[index];
                                    }
                                    else
                                    {
#line 652 "GeometryModule.cs"
                                        csharp2cuda_temp_180 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
#line 652 "GeometryModule.cs"
                                    int right = csharp2cuda_temp_180;
#line 655 "GeometryModule.cs"
#line 655 "GeometryModule.cs"
                                    int* csharp2cuda_temp_181 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)]);
                                    (*(csharp2cuda_temp_181) = 1);
                                }
#line 647 "GeometryModule.cs"
                                int* csharp2cuda_temp_174 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_174));
                            }
                        }
                    }
#line 658 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_182 = (output)->data_pointer;
#line 658 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_182));
#line 659 "GeometryModule.cs"
#line 659 "GeometryModule.cs"
                    int* csharp2cuda_temp_183 = &(edge_count);
                    (*(csharp2cuda_temp_183) = 0);
#line 660 "GeometryModule.cs"
                    {
#line 660 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 661 "GeometryModule.cs"
                            {
#line 662 "GeometryModule.cs"
                                {
#line 662 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
                                        if (!(((right) < (count))))
                                            break;
#line 663 "GeometryModule.cs"
                                        {
#line 664 "GeometryModule.cs"
#line 664 "GeometryModule.cs"
                                            int csharp2cuda_temp_186 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                            if ((!(((csharp2cuda_temp_186) != 0))))
                                            {
#line 665 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_16;
                                            }
#line 666 "GeometryModule.cs"
#line 666 "GeometryModule.cs"
                                            bool csharp2cuda_temp_187 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_187)))
#line 667 "GeometryModule.cs"
                                            {
#line 668 "GeometryModule.cs"
#line 668 "GeometryModule.cs"
                                                int* csharp2cuda_temp_188 = &((output)->count);
#line 668 "GeometryModule.cs"
                                                int csharp2cuda_temp_189 = (output)->capacity;
#line 668 "GeometryModule.cs"
                                                int csharp2cuda_temp_190;
#line 668 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_189) == (2147483647)))
                                                {
#line 668 "GeometryModule.cs"
                                                    csharp2cuda_temp_190 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 670 "GeometryModule.cs"
                                                    int csharp2cuda_temp_191 = (output)->capacity;
#line 668 "GeometryModule.cs"
                                                    csharp2cuda_temp_190 = csharp2cuda_i32_add(csharp2cuda_temp_191, 1);
                                                }
                                                (*(csharp2cuda_temp_188) = csharp2cuda_temp_190);
#line 671 "GeometryModule.cs"
#line 671 "GeometryModule.cs"
                                                int* csharp2cuda_temp_192 = &((output)->valid);
                                                (*(csharp2cuda_temp_192) = 0);
#line 672 "GeometryModule.cs"
                                                break;
                                            }
#line 674 "GeometryModule.cs"
#line 674 "GeometryModule.cs"
                                            int* csharp2cuda_temp_193 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_193) = left);
#line 675 "GeometryModule.cs"
#line 675 "GeometryModule.cs"
                                            int* csharp2cuda_temp_194 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_194) = right);
#line 676 "GeometryModule.cs"
#line 676 "GeometryModule.cs"
                                            double* csharp2cuda_temp_195 = &(((edges)[edge_count]).weight);
#line 676 "GeometryModule.cs"
                                            double csharp2cuda_temp_196 = mathblocks_geometry_distance(a, left, a, right);
                                            (*(csharp2cuda_temp_195) = csharp2cuda_temp_196);
#line 677 "GeometryModule.cs"
#line 677 "GeometryModule.cs"
                                            double csharp2cuda_temp_197 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_197))))
                                            {
#line 677 "GeometryModule.cs"
#line 677 "GeometryModule.cs"
                                                int* csharp2cuda_temp_198 = &((output)->valid);
                                                (*(csharp2cuda_temp_198) = 0);
                                            }
#line 678 "GeometryModule.cs"
#line 678 "GeometryModule.cs"
                                            int* csharp2cuda_temp_199 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_199));
                                        }
                                        csharp2cuda_for_continue_16:
#line 662 "GeometryModule.cs"
                                        int* csharp2cuda_temp_185 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_185));
                                    }
                                }
                            }
#line 660 "GeometryModule.cs"
                            int* csharp2cuda_temp_184 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_184));
                        }
                    }
#line 681 "GeometryModule.cs"
#line 681 "GeometryModule.cs"
                    int* csharp2cuda_temp_200 = &((output)->rows);
                    (*(csharp2cuda_temp_200) = count);
#line 682 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 683 "GeometryModule.cs"
#line 683 "GeometryModule.cs"
                        int* csharp2cuda_temp_201 = &((output)->count);
                        (*(csharp2cuda_temp_201) = edge_count);
                    }
#line 684 "GeometryModule.cs"
                    break;
                }
#line 686 "GeometryModule.cs"
            case 6:
#line 687 "GeometryModule.cs"
#line 687 "GeometryModule.cs"
                int csharp2cuda_temp_202 = (first)->count;
                if (((csharp2cuda_temp_202) <= (0)))
#line 688 "GeometryModule.cs"
                {
#line 689 "GeometryModule.cs"
#line 689 "GeometryModule.cs"
                    int* csharp2cuda_temp_203 = &((output)->valid);
                    (*(csharp2cuda_temp_203) = 0);
#line 690 "GeometryModule.cs"
                    break;
                }
#line 692 "GeometryModule.cs"
                {
#line 693 "GeometryModule.cs"
                    double maximum = 0.0;
#line 694 "GeometryModule.cs"
                    {
#line 694 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 694 "GeometryModule.cs"
                            int csharp2cuda_temp_205 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_205))))
                                break;
#line 695 "GeometryModule.cs"
                            {
#line 695 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
#line 695 "GeometryModule.cs"
                                    int csharp2cuda_temp_207 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_207))))
                                        break;
#line 696 "GeometryModule.cs"
                                    {
#line 697 "GeometryModule.cs"
                                        double distance = mathblocks_geometry_distance(a, left, a, right);
#line 698 "GeometryModule.cs"
#line 698 "GeometryModule.cs"
                                        double* csharp2cuda_temp_208 = &(maximum);
#line 698 "GeometryModule.cs"
                                        double csharp2cuda_temp_209;
#line 698 "GeometryModule.cs"
                                        if (((maximum) > (distance)))
                                        {
#line 698 "GeometryModule.cs"
                                            csharp2cuda_temp_209 = maximum;
                                        }
                                        else
                                        {
#line 698 "GeometryModule.cs"
                                            csharp2cuda_temp_209 = distance;
                                        }
                                        (*(csharp2cuda_temp_208) = csharp2cuda_temp_209);
                                    }
#line 695 "GeometryModule.cs"
                                    int* csharp2cuda_temp_206 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_206));
                                }
                            }
#line 694 "GeometryModule.cs"
                            int* csharp2cuda_temp_204 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_204));
                        }
                    }
#line 700 "GeometryModule.cs"
#line 700 "GeometryModule.cs"
                    double* csharp2cuda_temp_210 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_210) = maximum);
#line 701 "GeometryModule.cs"
                    break;
                }
#line 703 "GeometryModule.cs"
            case 7:
#line 704 "GeometryModule.cs"
#line 704 "GeometryModule.cs"
                int csharp2cuda_temp_211 = (first)->count;
#line 704 "GeometryModule.cs"
                bool csharp2cuda_temp_212;
#line 704 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_211) <= (0))))
                {
#line 704 "GeometryModule.cs"
                    int csharp2cuda_temp_213 = (second)->count;
#line 704 "GeometryModule.cs"
                    csharp2cuda_temp_212 = ((csharp2cuda_temp_213) <= (0));
                }
                else
                {
#line 704 "GeometryModule.cs"
                    csharp2cuda_temp_212 = true;
                }
#line 704 "GeometryModule.cs"
                bool csharp2cuda_temp_214;
#line 704 "GeometryModule.cs"
                if (!(csharp2cuda_temp_212))
                {
#line 704 "GeometryModule.cs"
                    csharp2cuda_temp_214 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 704 "GeometryModule.cs"
                    csharp2cuda_temp_214 = true;
                }
                if (csharp2cuda_temp_214)
#line 705 "GeometryModule.cs"
                {
#line 706 "GeometryModule.cs"
#line 706 "GeometryModule.cs"
                    int* csharp2cuda_temp_215 = &((output)->valid);
                    (*(csharp2cuda_temp_215) = 0);
#line 707 "GeometryModule.cs"
                    break;
                }
#line 709 "GeometryModule.cs"
                {
#line 710 "GeometryModule.cs"
                    {
#line 710 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 710 "GeometryModule.cs"
                            int csharp2cuda_temp_217 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_217))))
                                break;
#line 711 "GeometryModule.cs"
                            {
#line 712 "GeometryModule.cs"
                                {
#line 712 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 712 "GeometryModule.cs"
                                        int csharp2cuda_temp_219 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_219))))
                                            break;
#line 713 "GeometryModule.cs"
                                        {
#line 714 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(a, left, b, right);
#line 715 "GeometryModule.cs"
                                            int csharp2cuda_temp_220 = (second)->count;
#line 715 "GeometryModule.cs"
                                            int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_220), right);
#line 716 "GeometryModule.cs"
#line 716 "GeometryModule.cs"
                                            bool csharp2cuda_temp_221;
#line 716 "GeometryModule.cs"
                                            if (((left) == (0)))
                                            {
#line 716 "GeometryModule.cs"
                                                csharp2cuda_temp_221 = ((right) == (0));
                                            }
                                            else
                                            {
#line 716 "GeometryModule.cs"
                                                csharp2cuda_temp_221 = false;
                                            }
                                            if (csharp2cuda_temp_221)
                                            {
#line 717 "GeometryModule.cs"
#line 717 "GeometryModule.cs"
                                                double* csharp2cuda_temp_222 = &((scratch)[0]);
                                                (*(csharp2cuda_temp_222) = distance);
                                            }
                                            else
                                            {
#line 718 "GeometryModule.cs"
                                                if (((left) == (0)))
                                                {
#line 719 "GeometryModule.cs"
#line 719 "GeometryModule.cs"
                                                    double* csharp2cuda_temp_223 = &((scratch)[right]);
#line 719 "GeometryModule.cs"
                                                    double csharp2cuda_temp_224 = (scratch)[csharp2cuda_i32_sub(right, 1)];
#line 719 "GeometryModule.cs"
                                                    double csharp2cuda_temp_225;
#line 719 "GeometryModule.cs"
                                                    if (((csharp2cuda_temp_224) > (distance)))
                                                    {
#line 719 "GeometryModule.cs"
                                                        csharp2cuda_temp_225 = (scratch)[csharp2cuda_i32_sub(right, 1)];
                                                    }
                                                    else
                                                    {
#line 719 "GeometryModule.cs"
                                                        csharp2cuda_temp_225 = distance;
                                                    }
                                                    (*(csharp2cuda_temp_223) = csharp2cuda_temp_225);
                                                }
                                                else
                                                {
#line 722 "GeometryModule.cs"
                                                    if (((right) == (0)))
                                                    {
#line 723 "GeometryModule.cs"
#line 723 "GeometryModule.cs"
                                                        int csharp2cuda_temp_226 = (second)->count;
#line 723 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_227 = &((scratch)[csharp2cuda_i32_mul(left, csharp2cuda_temp_226)]);
#line 723 "GeometryModule.cs"
                                                        int csharp2cuda_temp_228 = (second)->count;
#line 723 "GeometryModule.cs"
                                                        double csharp2cuda_temp_229 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_228)];
#line 723 "GeometryModule.cs"
                                                        double csharp2cuda_temp_230;
#line 723 "GeometryModule.cs"
                                                        if (((csharp2cuda_temp_229) > (distance)))
                                                        {
#line 724 "GeometryModule.cs"
                                                            int csharp2cuda_temp_231 = (second)->count;
#line 723 "GeometryModule.cs"
                                                            csharp2cuda_temp_230 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_231)];
                                                        }
                                                        else
                                                        {
#line 723 "GeometryModule.cs"
                                                            csharp2cuda_temp_230 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_227) = csharp2cuda_temp_230);
                                                    }
                                                    else
#line 727 "GeometryModule.cs"
                                                    {
#line 728 "GeometryModule.cs"
                                                        int csharp2cuda_temp_232 = (second)->count;
#line 728 "GeometryModule.cs"
                                                        double preceding = (scratch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_232), right)];
#line 729 "GeometryModule.cs"
                                                        int csharp2cuda_temp_233 = (second)->count;
#line 729 "GeometryModule.cs"
                                                        double candidate = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_233), right), 1)];
#line 730 "GeometryModule.cs"
#line 730 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_234 = &(preceding);
#line 730 "GeometryModule.cs"
                                                        double csharp2cuda_temp_235;
#line 730 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 730 "GeometryModule.cs"
                                                            csharp2cuda_temp_235 = preceding;
                                                        }
                                                        else
                                                        {
#line 730 "GeometryModule.cs"
                                                            csharp2cuda_temp_235 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_234) = csharp2cuda_temp_235);
#line 731 "GeometryModule.cs"
#line 731 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_236 = &(candidate);
#line 731 "GeometryModule.cs"
                                                        int csharp2cuda_temp_237 = (second)->count;
#line 731 "GeometryModule.cs"
                                                        double csharp2cuda_temp_238 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_237), right), 1)];
                                                        (*(csharp2cuda_temp_236) = csharp2cuda_temp_238);
#line 732 "GeometryModule.cs"
#line 732 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_239 = &(preceding);
#line 732 "GeometryModule.cs"
                                                        double csharp2cuda_temp_240;
#line 732 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 732 "GeometryModule.cs"
                                                            csharp2cuda_temp_240 = preceding;
                                                        }
                                                        else
                                                        {
#line 732 "GeometryModule.cs"
                                                            csharp2cuda_temp_240 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
#line 733 "GeometryModule.cs"
#line 733 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_241 = &((scratch)[target]);
#line 733 "GeometryModule.cs"
                                                        double csharp2cuda_temp_242;
#line 733 "GeometryModule.cs"
                                                        if (((preceding) > (distance)))
                                                        {
#line 733 "GeometryModule.cs"
                                                            csharp2cuda_temp_242 = preceding;
                                                        }
                                                        else
                                                        {
#line 733 "GeometryModule.cs"
                                                            csharp2cuda_temp_242 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_241) = csharp2cuda_temp_242);
                                                    }
                                                }
                                            }
                                        }
#line 712 "GeometryModule.cs"
                                        int* csharp2cuda_temp_218 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_218));
                                    }
                                }
                            }
#line 710 "GeometryModule.cs"
                            int* csharp2cuda_temp_216 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_216));
                        }
                    }
#line 737 "GeometryModule.cs"
#line 737 "GeometryModule.cs"
                    double* csharp2cuda_temp_243 = &((output)->scalar_value);
#line 737 "GeometryModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 737 "GeometryModule.cs"
                    int csharp2cuda_temp_245 = (second)->count;
#line 737 "GeometryModule.cs"
                    double csharp2cuda_temp_246 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(csharp2cuda_temp_244, csharp2cuda_temp_245), 1)];
                    (*(csharp2cuda_temp_243) = csharp2cuda_temp_246);
#line 738 "GeometryModule.cs"
                    break;
                }
#line 740 "GeometryModule.cs"
            case 8:
#line 741 "GeometryModule.cs"
#line 741 "GeometryModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
#line 741 "GeometryModule.cs"
                bool csharp2cuda_temp_248;
#line 741 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_247) <= (0))))
                {
#line 741 "GeometryModule.cs"
                    int csharp2cuda_temp_249 = (second)->count;
#line 741 "GeometryModule.cs"
                    csharp2cuda_temp_248 = ((csharp2cuda_temp_249) <= (0));
                }
                else
                {
#line 741 "GeometryModule.cs"
                    csharp2cuda_temp_248 = true;
                }
                if (csharp2cuda_temp_248)
                {
#line 742 "GeometryModule.cs"
#line 742 "GeometryModule.cs"
                    int* csharp2cuda_temp_250 = &((output)->valid);
                    (*(csharp2cuda_temp_250) = 0);
                }
                else
                {
#line 744 "GeometryModule.cs"
#line 744 "GeometryModule.cs"
                    double* csharp2cuda_temp_251 = &((output)->scalar_value);
#line 744 "GeometryModule.cs"
                    double csharp2cuda_temp_252 = mathblocks_geometry_distance(a, 0, b, 0);
                    (*(csharp2cuda_temp_251) = csharp2cuda_temp_252);
                }
#line 745 "GeometryModule.cs"
                break;
#line 746 "GeometryModule.cs"
            case 9:
#line 747 "GeometryModule.cs"
#line 747 "GeometryModule.cs"
                int csharp2cuda_temp_253 = (first)->count;
#line 747 "GeometryModule.cs"
                bool csharp2cuda_temp_254;
#line 747 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_253) <= (0))))
                {
#line 747 "GeometryModule.cs"
                    int csharp2cuda_temp_255 = (first)->count;
#line 747 "GeometryModule.cs"
                    int csharp2cuda_temp_256 = (second)->count;
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_254 = ((csharp2cuda_temp_255) != (csharp2cuda_temp_256));
                }
                else
                {
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_254 = true;
                }
#line 747 "GeometryModule.cs"
                bool csharp2cuda_temp_257;
#line 747 "GeometryModule.cs"
                if (!(csharp2cuda_temp_254))
                {
#line 748 "GeometryModule.cs"
                    int csharp2cuda_temp_258 = (first)->count;
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_257 = (!(mathblocks_probability_distribution(a, csharp2cuda_temp_258)));
                }
                else
                {
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_257 = true;
                }
#line 747 "GeometryModule.cs"
                bool csharp2cuda_temp_259;
#line 747 "GeometryModule.cs"
                if (!(csharp2cuda_temp_257))
                {
#line 749 "GeometryModule.cs"
                    int csharp2cuda_temp_260 = (second)->count;
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_259 = (!(mathblocks_probability_distribution(b, csharp2cuda_temp_260)));
                }
                else
                {
#line 747 "GeometryModule.cs"
                    csharp2cuda_temp_259 = true;
                }
                if (csharp2cuda_temp_259)
#line 750 "GeometryModule.cs"
                {
#line 751 "GeometryModule.cs"
#line 751 "GeometryModule.cs"
                    int* csharp2cuda_temp_261 = &((output)->valid);
                    (*(csharp2cuda_temp_261) = 0);
#line 752 "GeometryModule.cs"
                    break;
                }
#line 754 "GeometryModule.cs"
                {
#line 755 "GeometryModule.cs"
                    double affinity = 0.0;
#line 756 "GeometryModule.cs"
                    {
#line 756 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 756 "GeometryModule.cs"
                            int csharp2cuda_temp_263 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_263))))
                                break;
#line 757 "GeometryModule.cs"
#line 757 "GeometryModule.cs"
                            double* csharp2cuda_temp_264 = &(affinity);
#line 757 "GeometryModule.cs"
                            double csharp2cuda_temp_265 = *(csharp2cuda_temp_264);
#line 757 "GeometryModule.cs"
                            double csharp2cuda_temp_266 = (a)[index];
#line 757 "GeometryModule.cs"
                            double csharp2cuda_temp_267 = (b)[index];
                            (*(csharp2cuda_temp_264) = __dadd_rn(csharp2cuda_temp_265, mathblocks_square_root(__dmul_rn(csharp2cuda_temp_266, csharp2cuda_temp_267))));
#line 756 "GeometryModule.cs"
                            int* csharp2cuda_temp_262 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_262));
                        }
                    }
#line 758 "GeometryModule.cs"
#line 758 "GeometryModule.cs"
                    double* csharp2cuda_temp_268 = &(affinity);
#line 758 "GeometryModule.cs"
                    double csharp2cuda_temp_269;
#line 758 "GeometryModule.cs"
                    if (((affinity) < ((-(1.0)))))
                    {
#line 758 "GeometryModule.cs"
                        csharp2cuda_temp_269 = (-(1.0));
                    }
                    else
                    {
#line 758 "GeometryModule.cs"
                        double csharp2cuda_temp_270;
#line 758 "GeometryModule.cs"
                        if (((affinity) > (1.0)))
                        {
#line 758 "GeometryModule.cs"
                            csharp2cuda_temp_270 = 1.0;
                        }
                        else
                        {
#line 758 "GeometryModule.cs"
                            csharp2cuda_temp_270 = affinity;
                        }
#line 758 "GeometryModule.cs"
                        csharp2cuda_temp_269 = csharp2cuda_temp_270;
                    }
                    (*(csharp2cuda_temp_268) = csharp2cuda_temp_269);
#line 759 "GeometryModule.cs"
#line 759 "GeometryModule.cs"
                    double* csharp2cuda_temp_271 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_271) = __dmul_rn(2.0, mathblocks_arc_cosine(affinity)));
#line 760 "GeometryModule.cs"
                    break;
                }
#line 762 "GeometryModule.cs"
            case 10:
#line 763 "GeometryModule.cs"
#line 763 "GeometryModule.cs"
                int csharp2cuda_temp_272 = (first)->count;
                if (((csharp2cuda_temp_272) < (2)))
#line 764 "GeometryModule.cs"
                {
#line 765 "GeometryModule.cs"
#line 765 "GeometryModule.cs"
                    int* csharp2cuda_temp_273 = &((output)->valid);
                    (*(csharp2cuda_temp_273) = 0);
#line 766 "GeometryModule.cs"
                    break;
                }
#line 768 "GeometryModule.cs"
                {
#line 769 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_274 = (output)->data_pointer;
#line 769 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_274));
#line 770 "GeometryModule.cs"
                    int edge_count = 0;
#line 771 "GeometryModule.cs"
                    {
#line 771 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 771 "GeometryModule.cs"
                            int csharp2cuda_temp_276 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_276))))
                                break;
#line 772 "GeometryModule.cs"
                            {
#line 773 "GeometryModule.cs"
                                {
#line 773 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
#line 773 "GeometryModule.cs"
                                        int csharp2cuda_temp_278 = (first)->count;
                                        if (!(((right) < (csharp2cuda_temp_278))))
                                            break;
#line 774 "GeometryModule.cs"
                                        {
#line 775 "GeometryModule.cs"
                                            double csharp2cuda_temp_279 = (a)[csharp2cuda_i32_mul(2, left)];
#line 775 "GeometryModule.cs"
                                            double csharp2cuda_temp_280 = (a)[csharp2cuda_i32_mul(2, right)];
#line 775 "GeometryModule.cs"
                                            double center_x = __ddiv_rn(__dadd_rn(csharp2cuda_temp_279, csharp2cuda_temp_280), 2.0);
#line 776 "GeometryModule.cs"
                                            double csharp2cuda_temp_281 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 776 "GeometryModule.cs"
                                            double csharp2cuda_temp_282 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 776 "GeometryModule.cs"
                                            double center_y = __ddiv_rn(__dadd_rn(csharp2cuda_temp_281, csharp2cuda_temp_282), 2.0);
#line 777 "GeometryModule.cs"
                                            double csharp2cuda_temp_283 = mathblocks_geometry_distance(a, left, a, right);
#line 777 "GeometryModule.cs"
                                            double radius = __ddiv_rn(csharp2cuda_temp_283, 2.0);
#line 778 "GeometryModule.cs"
                                            bool empty = true;
#line 779 "GeometryModule.cs"
                                            {
#line 779 "GeometryModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
#line 779 "GeometryModule.cs"
                                                    int csharp2cuda_temp_285 = (first)->count;
                                                    if (!(((index) < (csharp2cuda_temp_285))))
                                                        break;
#line 780 "GeometryModule.cs"
                                                    {
#line 781 "GeometryModule.cs"
#line 781 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_286;
#line 781 "GeometryModule.cs"
                                                        if (((index) != (left)))
                                                        {
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_286 = ((index) != (right));
                                                        }
                                                        else
                                                        {
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_286 = false;
                                                        }
#line 781 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_287;
#line 781 "GeometryModule.cs"
                                                        if (csharp2cuda_temp_286)
                                                        {
#line 783 "GeometryModule.cs"
                                                            double csharp2cuda_temp_288 = (a)[csharp2cuda_i32_mul(2, index)];
#line 783 "GeometryModule.cs"
                                                            double csharp2cuda_temp_289 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_287 = ((mathblocks_geometry_distance_coordinates(csharp2cuda_temp_288, csharp2cuda_temp_289, center_x, center_y)) < (radius));
                                                        }
                                                        else
                                                        {
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_287 = false;
                                                        }
                                                        if (csharp2cuda_temp_287)
#line 784 "GeometryModule.cs"
                                                        {
#line 785 "GeometryModule.cs"
#line 785 "GeometryModule.cs"
                                                            bool* csharp2cuda_temp_290 = &(empty);
                                                            (*(csharp2cuda_temp_290) = false);
#line 786 "GeometryModule.cs"
                                                            break;
                                                        }
                                                    }
#line 779 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_284 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_284));
                                                }
                                            }
#line 789 "GeometryModule.cs"
                                            if ((!(empty)))
                                            {
#line 790 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_24;
                                            }
#line 791 "GeometryModule.cs"
#line 791 "GeometryModule.cs"
                                            bool csharp2cuda_temp_291 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_291)))
#line 792 "GeometryModule.cs"
                                            {
#line 793 "GeometryModule.cs"
#line 793 "GeometryModule.cs"
                                                int* csharp2cuda_temp_292 = &((output)->count);
#line 793 "GeometryModule.cs"
                                                int csharp2cuda_temp_293 = (output)->capacity;
#line 793 "GeometryModule.cs"
                                                int csharp2cuda_temp_294;
#line 793 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_293) == (2147483647)))
                                                {
#line 793 "GeometryModule.cs"
                                                    csharp2cuda_temp_294 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 795 "GeometryModule.cs"
                                                    int csharp2cuda_temp_295 = (output)->capacity;
#line 793 "GeometryModule.cs"
                                                    csharp2cuda_temp_294 = csharp2cuda_i32_add(csharp2cuda_temp_295, 1);
                                                }
                                                (*(csharp2cuda_temp_292) = csharp2cuda_temp_294);
#line 796 "GeometryModule.cs"
#line 796 "GeometryModule.cs"
                                                int* csharp2cuda_temp_296 = &((output)->valid);
                                                (*(csharp2cuda_temp_296) = 0);
#line 797 "GeometryModule.cs"
                                                break;
                                            }
#line 799 "GeometryModule.cs"
#line 799 "GeometryModule.cs"
                                            int* csharp2cuda_temp_297 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_297) = left);
#line 800 "GeometryModule.cs"
#line 800 "GeometryModule.cs"
                                            int* csharp2cuda_temp_298 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_298) = right);
#line 801 "GeometryModule.cs"
#line 801 "GeometryModule.cs"
                                            double* csharp2cuda_temp_299 = &(((edges)[edge_count]).weight);
                                            (*(csharp2cuda_temp_299) = __dmul_rn(2.0, radius));
#line 802 "GeometryModule.cs"
#line 802 "GeometryModule.cs"
                                            double csharp2cuda_temp_300 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_300))))
                                            {
#line 802 "GeometryModule.cs"
#line 802 "GeometryModule.cs"
                                                int* csharp2cuda_temp_301 = &((output)->valid);
                                                (*(csharp2cuda_temp_301) = 0);
                                            }
#line 803 "GeometryModule.cs"
#line 803 "GeometryModule.cs"
                                            int* csharp2cuda_temp_302 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_302));
                                        }
                                        csharp2cuda_for_continue_24:
#line 773 "GeometryModule.cs"
                                        int* csharp2cuda_temp_277 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_277));
                                    }
                                }
                            }
#line 771 "GeometryModule.cs"
                            int* csharp2cuda_temp_275 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                        }
                    }
#line 806 "GeometryModule.cs"
#line 806 "GeometryModule.cs"
                    int* csharp2cuda_temp_303 = &((output)->rows);
#line 806 "GeometryModule.cs"
                    int csharp2cuda_temp_304 = (first)->count;
                    (*(csharp2cuda_temp_303) = csharp2cuda_temp_304);
#line 807 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 808 "GeometryModule.cs"
#line 808 "GeometryModule.cs"
                        int* csharp2cuda_temp_305 = &((output)->count);
                        (*(csharp2cuda_temp_305) = edge_count);
                    }
#line 809 "GeometryModule.cs"
                    break;
                }
#line 811 "GeometryModule.cs"
            case 11:
#line 812 "GeometryModule.cs"
#line 812 "GeometryModule.cs"
                int csharp2cuda_temp_306 = (first)->count;
#line 812 "GeometryModule.cs"
                bool csharp2cuda_temp_307;
#line 812 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_306) <= (0))))
                {
#line 812 "GeometryModule.cs"
                    int csharp2cuda_temp_308 = (second)->count;
#line 812 "GeometryModule.cs"
                    csharp2cuda_temp_307 = ((csharp2cuda_temp_308) != (1));
                }
                else
                {
#line 812 "GeometryModule.cs"
                    csharp2cuda_temp_307 = true;
                }
                if (csharp2cuda_temp_307)
#line 813 "GeometryModule.cs"
                {
#line 814 "GeometryModule.cs"
#line 814 "GeometryModule.cs"
                    int* csharp2cuda_temp_309 = &((output)->valid);
                    (*(csharp2cuda_temp_309) = 0);
#line 815 "GeometryModule.cs"
                    break;
                }
#line 817 "GeometryModule.cs"
                {
#line 818 "GeometryModule.cs"
                    double point_x = (b)[0];
#line 819 "GeometryModule.cs"
                    double point_y = (b)[1];
#line 820 "GeometryModule.cs"
                    int coincident = 0;
#line 821 "GeometryModule.cs"
                    int vector_count = 0;
#line 822 "GeometryModule.cs"
                    {
#line 822 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 822 "GeometryModule.cs"
                            int csharp2cuda_temp_311 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_311))))
                                break;
#line 823 "GeometryModule.cs"
                            {
#line 824 "GeometryModule.cs"
                                double csharp2cuda_temp_312 = (a)[csharp2cuda_i32_mul(2, index)];
#line 824 "GeometryModule.cs"
                                double x = __dsub_rn(csharp2cuda_temp_312, point_x);
#line 825 "GeometryModule.cs"
                                double csharp2cuda_temp_313 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 825 "GeometryModule.cs"
                                double y = __dsub_rn(csharp2cuda_temp_313, point_y);
#line 826 "GeometryModule.cs"
#line 826 "GeometryModule.cs"
                                bool csharp2cuda_temp_314;
#line 826 "GeometryModule.cs"
                                if (((x) == (0.0)))
                                {
#line 826 "GeometryModule.cs"
                                    csharp2cuda_temp_314 = ((y) == (0.0));
                                }
                                else
                                {
#line 826 "GeometryModule.cs"
                                    csharp2cuda_temp_314 = false;
                                }
                                if (csharp2cuda_temp_314)
                                {
#line 827 "GeometryModule.cs"
#line 827 "GeometryModule.cs"
                                    int* csharp2cuda_temp_315 = &(coincident);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_315));
                                }
                                else
                                {
#line 829 "GeometryModule.cs"
#line 829 "GeometryModule.cs"
                                    int* csharp2cuda_temp_316 = &(vector_count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_316));
                                }
                            }
#line 822 "GeometryModule.cs"
                            int* csharp2cuda_temp_310 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_310));
                        }
                    }
#line 831 "GeometryModule.cs"
                    if (((vector_count) == (0)))
#line 832 "GeometryModule.cs"
                    {
#line 833 "GeometryModule.cs"
#line 833 "GeometryModule.cs"
                        double* csharp2cuda_temp_317 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_317) = 1.0);
#line 834 "GeometryModule.cs"
                        break;
                    }
#line 836 "GeometryModule.cs"
                    int maximum = 0;
#line 837 "GeometryModule.cs"
                    {
#line 837 "GeometryModule.cs"
                        int pivot = 0;
                        while (true)
                        {
#line 837 "GeometryModule.cs"
                            int csharp2cuda_temp_319 = (first)->count;
                            if (!(((pivot) < (csharp2cuda_temp_319))))
                                break;
#line 838 "GeometryModule.cs"
                            {
#line 839 "GeometryModule.cs"
                                double csharp2cuda_temp_320 = (a)[csharp2cuda_i32_mul(2, pivot)];
#line 839 "GeometryModule.cs"
                                double pivot_x = __dsub_rn(csharp2cuda_temp_320, point_x);
#line 840 "GeometryModule.cs"
                                double csharp2cuda_temp_321 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, pivot), 1)];
#line 840 "GeometryModule.cs"
                                double pivot_y = __dsub_rn(csharp2cuda_temp_321, point_y);
#line 841 "GeometryModule.cs"
#line 841 "GeometryModule.cs"
                                bool csharp2cuda_temp_322;
#line 841 "GeometryModule.cs"
                                if (((pivot_x) == (0.0)))
                                {
#line 841 "GeometryModule.cs"
                                    csharp2cuda_temp_322 = ((pivot_y) == (0.0));
                                }
                                else
                                {
#line 841 "GeometryModule.cs"
                                    csharp2cuda_temp_322 = false;
                                }
                                if (csharp2cuda_temp_322)
                                {
#line 842 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_28;
                                }
#line 843 "GeometryModule.cs"
                                int count = 0;
#line 844 "GeometryModule.cs"
                                {
#line 844 "GeometryModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 844 "GeometryModule.cs"
                                        int csharp2cuda_temp_324 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_324))))
                                            break;
#line 845 "GeometryModule.cs"
                                        {
#line 846 "GeometryModule.cs"
                                            double csharp2cuda_temp_325 = (a)[csharp2cuda_i32_mul(2, index)];
#line 846 "GeometryModule.cs"
                                            double x = __dsub_rn(csharp2cuda_temp_325, point_x);
#line 847 "GeometryModule.cs"
                                            double csharp2cuda_temp_326 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 847 "GeometryModule.cs"
                                            double y = __dsub_rn(csharp2cuda_temp_326, point_y);
#line 848 "GeometryModule.cs"
#line 848 "GeometryModule.cs"
                                            bool csharp2cuda_temp_327;
#line 848 "GeometryModule.cs"
                                            if (((x) == (0.0)))
                                            {
#line 848 "GeometryModule.cs"
                                                csharp2cuda_temp_327 = ((y) == (0.0));
                                            }
                                            else
                                            {
#line 848 "GeometryModule.cs"
                                                csharp2cuda_temp_327 = false;
                                            }
                                            if (csharp2cuda_temp_327)
                                            {
#line 849 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_27;
                                            }
#line 850 "GeometryModule.cs"
                                            double cross = __dsub_rn(__dmul_rn(pivot_x, y), __dmul_rn(pivot_y, x));
#line 851 "GeometryModule.cs"
                                            double dot = __dadd_rn(__dmul_rn(pivot_x, x), __dmul_rn(pivot_y, y));
#line 853 "GeometryModule.cs"
#line 853 "GeometryModule.cs"
                                            bool csharp2cuda_temp_328;
#line 853 "GeometryModule.cs"
                                            if (!(isnan(cross)))
                                            {
#line 853 "GeometryModule.cs"
                                                csharp2cuda_temp_328 = isnan(dot);
                                            }
                                            else
                                            {
#line 853 "GeometryModule.cs"
                                                csharp2cuda_temp_328 = true;
                                            }
                                            if (csharp2cuda_temp_328)
                                            {
#line 854 "GeometryModule.cs"
#line 854 "GeometryModule.cs"
                                                int* csharp2cuda_temp_329 = &((output)->valid);
                                                (*(csharp2cuda_temp_329) = 0);
                                            }
#line 855 "GeometryModule.cs"
#line 855 "GeometryModule.cs"
                                            bool csharp2cuda_temp_330;
#line 855 "GeometryModule.cs"
                                            if (!(((cross) > (0.0))))
                                            {
#line 855 "GeometryModule.cs"
                                                bool csharp2cuda_temp_331;
#line 855 "GeometryModule.cs"
                                                if (((cross) == (0.0)))
                                                {
#line 855 "GeometryModule.cs"
                                                    csharp2cuda_temp_331 = ((dot) > (0.0));
                                                }
                                                else
                                                {
#line 855 "GeometryModule.cs"
                                                    csharp2cuda_temp_331 = false;
                                                }
#line 855 "GeometryModule.cs"
                                                csharp2cuda_temp_330 = csharp2cuda_temp_331;
                                            }
                                            else
                                            {
#line 855 "GeometryModule.cs"
                                                csharp2cuda_temp_330 = true;
                                            }
                                            if (csharp2cuda_temp_330)
                                            {
#line 856 "GeometryModule.cs"
#line 856 "GeometryModule.cs"
                                                int* csharp2cuda_temp_332 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_332));
                                            }
                                        }
                                        csharp2cuda_for_continue_27:
#line 844 "GeometryModule.cs"
                                        int* csharp2cuda_temp_323 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_323));
                                    }
                                }
#line 858 "GeometryModule.cs"
#line 858 "GeometryModule.cs"
                                int* csharp2cuda_temp_333 = &(maximum);
#line 858 "GeometryModule.cs"
                                int csharp2cuda_temp_334;
#line 858 "GeometryModule.cs"
                                if (((maximum) > (count)))
                                {
#line 858 "GeometryModule.cs"
                                    csharp2cuda_temp_334 = maximum;
                                }
                                else
                                {
#line 858 "GeometryModule.cs"
                                    csharp2cuda_temp_334 = count;
                                }
                                (*(csharp2cuda_temp_333) = csharp2cuda_temp_334);
                            }
                            csharp2cuda_for_continue_28:
#line 837 "GeometryModule.cs"
                            int* csharp2cuda_temp_318 = &(pivot);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_318));
                        }
                    }
#line 860 "GeometryModule.cs"
#line 860 "GeometryModule.cs"
                    double* csharp2cuda_temp_335 = &((output)->scalar_value);
#line 861 "GeometryModule.cs"
                    int csharp2cuda_temp_336 = (first)->count;
#line 860 "GeometryModule.cs"
                    double csharp2cuda_temp_337 = __ddiv_rn(((double)(csharp2cuda_i32_sub(csharp2cuda_i32_add(coincident, vector_count), maximum))), ((double)(csharp2cuda_temp_336)));
                    (*(csharp2cuda_temp_335) = csharp2cuda_temp_337);
#line 862 "GeometryModule.cs"
                    break;
                }
#line 864 "GeometryModule.cs"
            case 12:
#line 865 "GeometryModule.cs"
#line 865 "GeometryModule.cs"
                int csharp2cuda_temp_338 = (first)->count;
#line 865 "GeometryModule.cs"
                bool csharp2cuda_temp_339;
#line 865 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_338) <= (0))))
                {
#line 865 "GeometryModule.cs"
                    int csharp2cuda_temp_340 = (second)->count;
#line 865 "GeometryModule.cs"
                    csharp2cuda_temp_339 = ((csharp2cuda_temp_340) <= (0));
                }
                else
                {
#line 865 "GeometryModule.cs"
                    csharp2cuda_temp_339 = true;
                }
                if (csharp2cuda_temp_339)
#line 866 "GeometryModule.cs"
                {
#line 867 "GeometryModule.cs"
#line 867 "GeometryModule.cs"
                    int* csharp2cuda_temp_341 = &((output)->valid);
                    (*(csharp2cuda_temp_341) = 0);
#line 868 "GeometryModule.cs"
                    break;
                }
#line 870 "GeometryModule.cs"
                {
#line 871 "GeometryModule.cs"
                    double directed_left = 0.0;
#line 872 "GeometryModule.cs"
                    {
#line 872 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 872 "GeometryModule.cs"
                            int csharp2cuda_temp_343 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_343))))
                                break;
#line 873 "GeometryModule.cs"
                            {
#line 874 "GeometryModule.cs"
                                double minimum = mathblocks_positive_infinity();
#line 875 "GeometryModule.cs"
                                {
#line 875 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 875 "GeometryModule.cs"
                                        int csharp2cuda_temp_345 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_345))))
                                            break;
#line 876 "GeometryModule.cs"
                                        {
#line 877 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(a, left, b, right);
#line 878 "GeometryModule.cs"
#line 878 "GeometryModule.cs"
                                            double* csharp2cuda_temp_346 = &(minimum);
#line 878 "GeometryModule.cs"
                                            double csharp2cuda_temp_347;
#line 878 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 878 "GeometryModule.cs"
                                                csharp2cuda_temp_347 = minimum;
                                            }
                                            else
                                            {
#line 878 "GeometryModule.cs"
                                                csharp2cuda_temp_347 = distance;
                                            }
                                            (*(csharp2cuda_temp_346) = csharp2cuda_temp_347);
                                        }
#line 875 "GeometryModule.cs"
                                        int* csharp2cuda_temp_344 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_344));
                                    }
                                }
#line 880 "GeometryModule.cs"
#line 880 "GeometryModule.cs"
                                double* csharp2cuda_temp_348 = &(directed_left);
#line 880 "GeometryModule.cs"
                                double csharp2cuda_temp_349;
#line 880 "GeometryModule.cs"
                                if (((directed_left) > (minimum)))
                                {
#line 880 "GeometryModule.cs"
                                    csharp2cuda_temp_349 = directed_left;
                                }
                                else
                                {
#line 880 "GeometryModule.cs"
                                    csharp2cuda_temp_349 = minimum;
                                }
                                (*(csharp2cuda_temp_348) = csharp2cuda_temp_349);
                            }
#line 872 "GeometryModule.cs"
                            int* csharp2cuda_temp_342 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_342));
                        }
                    }
#line 882 "GeometryModule.cs"
                    double directed_right = 0.0;
#line 883 "GeometryModule.cs"
                    {
#line 883 "GeometryModule.cs"
                        int right = 0;
                        while (true)
                        {
#line 883 "GeometryModule.cs"
                            int csharp2cuda_temp_351 = (second)->count;
                            if (!(((right) < (csharp2cuda_temp_351))))
                                break;
#line 884 "GeometryModule.cs"
                            {
#line 885 "GeometryModule.cs"
                                double minimum = mathblocks_positive_infinity();
#line 886 "GeometryModule.cs"
                                {
#line 886 "GeometryModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
#line 886 "GeometryModule.cs"
                                        int csharp2cuda_temp_353 = (first)->count;
                                        if (!(((left) < (csharp2cuda_temp_353))))
                                            break;
#line 887 "GeometryModule.cs"
                                        {
#line 888 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(b, right, a, left);
#line 889 "GeometryModule.cs"
#line 889 "GeometryModule.cs"
                                            double* csharp2cuda_temp_354 = &(minimum);
#line 889 "GeometryModule.cs"
                                            double csharp2cuda_temp_355;
#line 889 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 889 "GeometryModule.cs"
                                                csharp2cuda_temp_355 = minimum;
                                            }
                                            else
                                            {
#line 889 "GeometryModule.cs"
                                                csharp2cuda_temp_355 = distance;
                                            }
                                            (*(csharp2cuda_temp_354) = csharp2cuda_temp_355);
                                        }
#line 886 "GeometryModule.cs"
                                        int* csharp2cuda_temp_352 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_352));
                                    }
                                }
#line 891 "GeometryModule.cs"
#line 891 "GeometryModule.cs"
                                double* csharp2cuda_temp_356 = &(directed_right);
#line 891 "GeometryModule.cs"
                                double csharp2cuda_temp_357;
#line 891 "GeometryModule.cs"
                                if (((directed_right) > (minimum)))
                                {
#line 891 "GeometryModule.cs"
                                    csharp2cuda_temp_357 = directed_right;
                                }
                                else
                                {
#line 891 "GeometryModule.cs"
                                    csharp2cuda_temp_357 = minimum;
                                }
                                (*(csharp2cuda_temp_356) = csharp2cuda_temp_357);
                            }
#line 883 "GeometryModule.cs"
                            int* csharp2cuda_temp_350 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_350));
                        }
                    }
#line 893 "GeometryModule.cs"
#line 893 "GeometryModule.cs"
                    double* csharp2cuda_temp_358 = &((output)->scalar_value);
#line 893 "GeometryModule.cs"
                    double csharp2cuda_temp_359;
#line 893 "GeometryModule.cs"
                    if (((directed_left) > (directed_right)))
                    {
#line 893 "GeometryModule.cs"
                        csharp2cuda_temp_359 = directed_left;
                    }
                    else
                    {
#line 893 "GeometryModule.cs"
                        csharp2cuda_temp_359 = directed_right;
                    }
                    (*(csharp2cuda_temp_358) = csharp2cuda_temp_359);
#line 896 "GeometryModule.cs"
                    break;
                }
#line 898 "GeometryModule.cs"
            case 13:
            case 14:
#line 900 "GeometryModule.cs"
#line 900 "GeometryModule.cs"
                int csharp2cuda_temp_360 = (first)->count;
                if (((csharp2cuda_temp_360) <= (0)))
#line 901 "GeometryModule.cs"
                {
#line 902 "GeometryModule.cs"
#line 902 "GeometryModule.cs"
                    int* csharp2cuda_temp_361 = &((output)->valid);
                    (*(csharp2cuda_temp_361) = 0);
#line 903 "GeometryModule.cs"
                    break;
                }
#line 905 "GeometryModule.cs"
                {
#line 906 "GeometryModule.cs"
                    double total = 0.0;
#line 907 "GeometryModule.cs"
                    int csharp2cuda_temp_362;
#line 907 "GeometryModule.cs"
                    if (((opcode) == (13)))
                    {
#line 907 "GeometryModule.cs"
                        csharp2cuda_temp_362 = 1;
                    }
                    else
                    {
#line 907 "GeometryModule.cs"
                        csharp2cuda_temp_362 = 0;
                    }
#line 907 "GeometryModule.cs"
                    int start = csharp2cuda_temp_362;
#line 908 "GeometryModule.cs"
                    {
#line 908 "GeometryModule.cs"
                        int index = start;
                        while (true)
                        {
#line 908 "GeometryModule.cs"
                            int csharp2cuda_temp_364 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_364))))
                                break;
#line 909 "GeometryModule.cs"
                            {
#line 910 "GeometryModule.cs"
                                int csharp2cuda_temp_365;
#line 910 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 910 "GeometryModule.cs"
                                    csharp2cuda_temp_365 = csharp2cuda_i32_sub(index, 1);
                                }
                                else
                                {
#line 910 "GeometryModule.cs"
                                    csharp2cuda_temp_365 = index;
                                }
#line 910 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_365;
#line 911 "GeometryModule.cs"
                                int csharp2cuda_temp_366;
#line 911 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 911 "GeometryModule.cs"
                                    csharp2cuda_temp_366 = index;
                                }
                                else
                                {
#line 911 "GeometryModule.cs"
                                    int csharp2cuda_temp_367 = (first)->count;
#line 911 "GeometryModule.cs"
                                    csharp2cuda_temp_366 = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_367);
                                }
#line 911 "GeometryModule.cs"
                                int next = csharp2cuda_temp_366;
#line 912 "GeometryModule.cs"
#line 912 "GeometryModule.cs"
                                double* csharp2cuda_temp_368 = &(total);
#line 912 "GeometryModule.cs"
                                double csharp2cuda_temp_369 = *(csharp2cuda_temp_368);
#line 912 "GeometryModule.cs"
                                double csharp2cuda_temp_370 = mathblocks_geometry_distance(a, previous, a, next);
                                (*(csharp2cuda_temp_368) = __dadd_rn(csharp2cuda_temp_369, csharp2cuda_temp_370));
                            }
#line 908 "GeometryModule.cs"
                            int* csharp2cuda_temp_363 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
                        }
                    }
#line 914 "GeometryModule.cs"
#line 914 "GeometryModule.cs"
                    double* csharp2cuda_temp_371 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_371) = total);
#line 915 "GeometryModule.cs"
                    break;
                }
#line 917 "GeometryModule.cs"
            case 15:
#line 918 "GeometryModule.cs"
#line 918 "GeometryModule.cs"
                int csharp2cuda_temp_372 = (first)->count;
#line 918 "GeometryModule.cs"
                bool csharp2cuda_temp_373;
#line 918 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_372) != (1))))
                {
#line 918 "GeometryModule.cs"
                    int csharp2cuda_temp_374 = (second)->count;
#line 918 "GeometryModule.cs"
                    csharp2cuda_temp_373 = ((csharp2cuda_temp_374) != (2));
                }
                else
                {
#line 918 "GeometryModule.cs"
                    csharp2cuda_temp_373 = true;
                }
                if (csharp2cuda_temp_373)
#line 919 "GeometryModule.cs"
                {
#line 920 "GeometryModule.cs"
#line 920 "GeometryModule.cs"
                    int* csharp2cuda_temp_375 = &((output)->valid);
                    (*(csharp2cuda_temp_375) = 0);
#line 921 "GeometryModule.cs"
                    break;
                }
#line 923 "GeometryModule.cs"
#line 923 "GeometryModule.cs"
                double* csharp2cuda_temp_376 = &((output)->scalar_value);
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_377 = (a)[0];
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_378 = (a)[1];
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_379 = (b)[0];
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_380 = (b)[1];
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_381 = (b)[2];
#line 924 "GeometryModule.cs"
                double csharp2cuda_temp_382 = (b)[3];
                (*(csharp2cuda_temp_376) = mathblocks_geometry_point_to_segment(csharp2cuda_temp_377, csharp2cuda_temp_378, csharp2cuda_temp_379, csharp2cuda_temp_380, csharp2cuda_temp_381, csharp2cuda_temp_382));
#line 925 "GeometryModule.cs"
                break;
#line 926 "GeometryModule.cs"
            case 16:
            case 17:
#line 928 "GeometryModule.cs"
#line 928 "GeometryModule.cs"
                int csharp2cuda_temp_383 = (first)->count;
                if (((csharp2cuda_temp_383) <= (0)))
#line 929 "GeometryModule.cs"
                {
#line 930 "GeometryModule.cs"
#line 930 "GeometryModule.cs"
                    int* csharp2cuda_temp_384 = &((output)->valid);
                    (*(csharp2cuda_temp_384) = 0);
#line 931 "GeometryModule.cs"
                    break;
                }
#line 933 "GeometryModule.cs"
                {
#line 934 "GeometryModule.cs"
                    double twice_area = 0.0;
#line 935 "GeometryModule.cs"
                    {
#line 935 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 935 "GeometryModule.cs"
                            int csharp2cuda_temp_386 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_386))))
                                break;
#line 936 "GeometryModule.cs"
                            {
#line 937 "GeometryModule.cs"
                                int csharp2cuda_temp_387 = (first)->count;
#line 937 "GeometryModule.cs"
                                int next = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_387);
#line 938 "GeometryModule.cs"
#line 938 "GeometryModule.cs"
                                double* csharp2cuda_temp_388 = &(twice_area);
#line 938 "GeometryModule.cs"
                                double csharp2cuda_temp_389 = *(csharp2cuda_temp_388);
#line 938 "GeometryModule.cs"
                                double csharp2cuda_temp_390 = (a)[csharp2cuda_i32_mul(2, index)];
#line 938 "GeometryModule.cs"
                                double csharp2cuda_temp_391 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, next), 1)];
#line 939 "GeometryModule.cs"
                                double csharp2cuda_temp_392 = (a)[csharp2cuda_i32_mul(2, next)];
#line 939 "GeometryModule.cs"
                                double csharp2cuda_temp_393 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                (*(csharp2cuda_temp_388) = __dadd_rn(csharp2cuda_temp_389, __dsub_rn(__dmul_rn(csharp2cuda_temp_390, csharp2cuda_temp_391), __dmul_rn(csharp2cuda_temp_392, csharp2cuda_temp_393))));
                            }
#line 935 "GeometryModule.cs"
                            int* csharp2cuda_temp_385 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_385));
                        }
                    }
#line 941 "GeometryModule.cs"
#line 941 "GeometryModule.cs"
                    double* csharp2cuda_temp_394 = &((output)->scalar_value);
#line 941 "GeometryModule.cs"
                    double csharp2cuda_temp_395;
#line 941 "GeometryModule.cs"
                    if (((opcode) == (16)))
                    {
#line 941 "GeometryModule.cs"
                        double csharp2cuda_temp_396 = __ddiv_rn(twice_area, 2.0);
#line 941 "GeometryModule.cs"
                        csharp2cuda_temp_395 = fabs(csharp2cuda_temp_396);
                    }
                    else
                    {
#line 941 "GeometryModule.cs"
                        csharp2cuda_temp_395 = __ddiv_rn(twice_area, 2.0);
                    }
                    (*(csharp2cuda_temp_394) = csharp2cuda_temp_395);
#line 942 "GeometryModule.cs"
                    break;
                }
#line 944 "GeometryModule.cs"
            case 18:
#line 945 "GeometryModule.cs"
#line 945 "GeometryModule.cs"
                int csharp2cuda_temp_397 = (first)->count;
#line 945 "GeometryModule.cs"
                bool csharp2cuda_temp_398;
#line 945 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_397) < (3))))
                {
#line 945 "GeometryModule.cs"
                    int csharp2cuda_temp_399 = (second)->count;
#line 945 "GeometryModule.cs"
                    csharp2cuda_temp_398 = ((csharp2cuda_temp_399) != (1));
                }
                else
                {
#line 945 "GeometryModule.cs"
                    csharp2cuda_temp_398 = true;
                }
                if (csharp2cuda_temp_398)
#line 946 "GeometryModule.cs"
                {
#line 947 "GeometryModule.cs"
#line 947 "GeometryModule.cs"
                    int* csharp2cuda_temp_400 = &((output)->valid);
                    (*(csharp2cuda_temp_400) = 0);
#line 948 "GeometryModule.cs"
                    break;
                }
#line 950 "GeometryModule.cs"
                {
#line 951 "GeometryModule.cs"
                    int containing = 0;
#line 952 "GeometryModule.cs"
                    int total = 0;
#line 953 "GeometryModule.cs"
                    double csharp2cuda_temp_401_storage[3];
                    double* coordinates = csharp2cuda_temp_401_storage;
#line 954 "GeometryModule.cs"
                    {
#line 954 "GeometryModule.cs"
                        int one = 0;
                        while (true)
                        {
#line 954 "GeometryModule.cs"
                            int csharp2cuda_temp_403 = (first)->count;
                            if (!(((one) < (csharp2cuda_temp_403))))
                                break;
#line 955 "GeometryModule.cs"
                            {
#line 955 "GeometryModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
#line 955 "GeometryModule.cs"
                                    int csharp2cuda_temp_405 = (first)->count;
                                    if (!(((two) < (csharp2cuda_temp_405))))
                                        break;
#line 956 "GeometryModule.cs"
                                    {
#line 956 "GeometryModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
#line 956 "GeometryModule.cs"
                                            int csharp2cuda_temp_407 = (first)->count;
                                            if (!(((three) < (csharp2cuda_temp_407))))
                                                break;
#line 957 "GeometryModule.cs"
                                            {
#line 958 "GeometryModule.cs"
#line 958 "GeometryModule.cs"
                                                int* csharp2cuda_temp_408 = &(total);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_408));
#line 960 "GeometryModule.cs"
#line 961 "GeometryModule.cs"
                                                double csharp2cuda_temp_409 = (a)[csharp2cuda_i32_mul(2, one)];
#line 961 "GeometryModule.cs"
                                                double csharp2cuda_temp_410 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 962 "GeometryModule.cs"
                                                double csharp2cuda_temp_411 = (a)[csharp2cuda_i32_mul(2, two)];
#line 962 "GeometryModule.cs"
                                                double csharp2cuda_temp_412 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 963 "GeometryModule.cs"
                                                double csharp2cuda_temp_413 = (a)[csharp2cuda_i32_mul(2, three)];
#line 963 "GeometryModule.cs"
                                                double csharp2cuda_temp_414 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                if (((mathblocks_geometry_barycentric_denominator(csharp2cuda_temp_409, csharp2cuda_temp_410, csharp2cuda_temp_411, csharp2cuda_temp_412, csharp2cuda_temp_413, csharp2cuda_temp_414)) == (0.0)))
                                                {
#line 964 "GeometryModule.cs"
                                                    goto csharp2cuda_for_continue_35;
                                                }
#line 965 "GeometryModule.cs"
#line 966 "GeometryModule.cs"
                                                double csharp2cuda_temp_415 = (b)[0];
#line 966 "GeometryModule.cs"
                                                double csharp2cuda_temp_416 = (b)[1];
#line 967 "GeometryModule.cs"
                                                double csharp2cuda_temp_417 = (a)[csharp2cuda_i32_mul(2, one)];
#line 967 "GeometryModule.cs"
                                                double csharp2cuda_temp_418 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 968 "GeometryModule.cs"
                                                double csharp2cuda_temp_419 = (a)[csharp2cuda_i32_mul(2, two)];
#line 968 "GeometryModule.cs"
                                                double csharp2cuda_temp_420 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 969 "GeometryModule.cs"
                                                double csharp2cuda_temp_421 = (a)[csharp2cuda_i32_mul(2, three)];
#line 969 "GeometryModule.cs"
                                                double csharp2cuda_temp_422 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                mathblocks_geometry_barycentric(csharp2cuda_temp_415, csharp2cuda_temp_416, csharp2cuda_temp_417, csharp2cuda_temp_418, csharp2cuda_temp_419, csharp2cuda_temp_420, csharp2cuda_temp_421, csharp2cuda_temp_422, coordinates);
#line 971 "GeometryModule.cs"
#line 971 "GeometryModule.cs"
                                                double csharp2cuda_temp_423 = (coordinates)[0];
#line 971 "GeometryModule.cs"
                                                bool csharp2cuda_temp_424;
#line 971 "GeometryModule.cs"
                                                if (!((!(isfinite(csharp2cuda_temp_423)))))
                                                {
#line 971 "GeometryModule.cs"
                                                    double csharp2cuda_temp_425 = (coordinates)[1];
#line 971 "GeometryModule.cs"
                                                    csharp2cuda_temp_424 = (!(isfinite(csharp2cuda_temp_425)));
                                                }
                                                else
                                                {
#line 971 "GeometryModule.cs"
                                                    csharp2cuda_temp_424 = true;
                                                }
#line 971 "GeometryModule.cs"
                                                bool csharp2cuda_temp_426;
#line 971 "GeometryModule.cs"
                                                if (!(csharp2cuda_temp_424))
                                                {
#line 972 "GeometryModule.cs"
                                                    double csharp2cuda_temp_427 = (coordinates)[2];
#line 971 "GeometryModule.cs"
                                                    csharp2cuda_temp_426 = (!(isfinite(csharp2cuda_temp_427)));
                                                }
                                                else
                                                {
#line 971 "GeometryModule.cs"
                                                    csharp2cuda_temp_426 = true;
                                                }
                                                if (csharp2cuda_temp_426)
                                                {
#line 973 "GeometryModule.cs"
#line 973 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_428 = &((output)->valid);
                                                    (*(csharp2cuda_temp_428) = 0);
                                                }
#line 974 "GeometryModule.cs"
#line 974 "GeometryModule.cs"
                                                double csharp2cuda_temp_429 = (coordinates)[0];
#line 974 "GeometryModule.cs"
                                                bool csharp2cuda_temp_430;
#line 974 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_429) >= (0.0)))
                                                {
#line 974 "GeometryModule.cs"
                                                    double csharp2cuda_temp_431 = (coordinates)[0];
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_430 = ((csharp2cuda_temp_431) <= (1.0));
                                                }
                                                else
                                                {
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_430 = false;
                                                }
#line 974 "GeometryModule.cs"
                                                bool csharp2cuda_temp_432;
#line 974 "GeometryModule.cs"
                                                if (csharp2cuda_temp_430)
                                                {
#line 975 "GeometryModule.cs"
                                                    double csharp2cuda_temp_433 = (coordinates)[1];
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_432 = ((csharp2cuda_temp_433) >= (0.0));
                                                }
                                                else
                                                {
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_432 = false;
                                                }
#line 974 "GeometryModule.cs"
                                                bool csharp2cuda_temp_434;
#line 974 "GeometryModule.cs"
                                                if (csharp2cuda_temp_432)
                                                {
#line 975 "GeometryModule.cs"
                                                    double csharp2cuda_temp_435 = (coordinates)[1];
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_434 = ((csharp2cuda_temp_435) <= (1.0));
                                                }
                                                else
                                                {
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_434 = false;
                                                }
#line 974 "GeometryModule.cs"
                                                bool csharp2cuda_temp_436;
#line 974 "GeometryModule.cs"
                                                if (csharp2cuda_temp_434)
                                                {
#line 976 "GeometryModule.cs"
                                                    double csharp2cuda_temp_437 = (coordinates)[2];
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_436 = ((csharp2cuda_temp_437) >= (0.0));
                                                }
                                                else
                                                {
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_436 = false;
                                                }
#line 974 "GeometryModule.cs"
                                                bool csharp2cuda_temp_438;
#line 974 "GeometryModule.cs"
                                                if (csharp2cuda_temp_436)
                                                {
#line 976 "GeometryModule.cs"
                                                    double csharp2cuda_temp_439 = (coordinates)[2];
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_438 = ((csharp2cuda_temp_439) <= (1.0));
                                                }
                                                else
                                                {
#line 974 "GeometryModule.cs"
                                                    csharp2cuda_temp_438 = false;
                                                }
                                                if (csharp2cuda_temp_438)
#line 977 "GeometryModule.cs"
                                                {
#line 978 "GeometryModule.cs"
#line 978 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_440 = &(containing);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
                                                }
                                            }
                                            csharp2cuda_for_continue_35:
#line 956 "GeometryModule.cs"
                                            int* csharp2cuda_temp_406 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_406));
                                        }
                                    }
#line 955 "GeometryModule.cs"
                                    int* csharp2cuda_temp_404 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_404));
                                }
                            }
#line 954 "GeometryModule.cs"
                            int* csharp2cuda_temp_402 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_402));
                        }
                    }
#line 981 "GeometryModule.cs"
#line 981 "GeometryModule.cs"
                    double* csharp2cuda_temp_441 = &((output)->scalar_value);
#line 981 "GeometryModule.cs"
                    double csharp2cuda_temp_442 = __ddiv_rn(((double)(containing)), ((double)(total)));
                    (*(csharp2cuda_temp_441) = csharp2cuda_temp_442);
#line 982 "GeometryModule.cs"
                    break;
                }
#line 984 "GeometryModule.cs"
            case 19:
#line 985 "GeometryModule.cs"
#line 985 "GeometryModule.cs"
                int* csharp2cuda_temp_443 = &((output)->rows);
#line 985 "GeometryModule.cs"
                int csharp2cuda_temp_444 = (first)->rows;
                (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
#line 986 "GeometryModule.cs"
#line 986 "GeometryModule.cs"
                int* csharp2cuda_temp_445 = &((output)->count);
#line 986 "GeometryModule.cs"
                int csharp2cuda_temp_446 = (first)->rows;
                (*(csharp2cuda_temp_445) = csharp2cuda_temp_446);
#line 987 "GeometryModule.cs"
#line 987 "GeometryModule.cs"
                int csharp2cuda_temp_447 = (first)->columns;
#line 987 "GeometryModule.cs"
                bool csharp2cuda_temp_448;
#line 987 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_447) != (2))))
                {
#line 987 "GeometryModule.cs"
                    int csharp2cuda_temp_449 = (first)->rows;
#line 987 "GeometryModule.cs"
                    bool csharp2cuda_temp_450 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_449)));
#line 987 "GeometryModule.cs"
                    csharp2cuda_temp_448 = (!(csharp2cuda_temp_450));
                }
                else
                {
#line 987 "GeometryModule.cs"
                    csharp2cuda_temp_448 = true;
                }
                if (csharp2cuda_temp_448)
#line 988 "GeometryModule.cs"
                {
#line 989 "GeometryModule.cs"
#line 989 "GeometryModule.cs"
                    int* csharp2cuda_temp_451 = &((output)->valid);
                    (*(csharp2cuda_temp_451) = 0);
#line 990 "GeometryModule.cs"
                    break;
                }
#line 992 "GeometryModule.cs"
                {
#line 992 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 992 "GeometryModule.cs"
                        int csharp2cuda_temp_453 = (first)->rows;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_453, 2)))))
                            break;
#line 993 "GeometryModule.cs"
#line 993 "GeometryModule.cs"
                        double* csharp2cuda_temp_454 = &((result)[index]);
#line 993 "GeometryModule.cs"
                        double csharp2cuda_temp_455 = (a)[index];
                        (*(csharp2cuda_temp_454) = csharp2cuda_temp_455);
#line 992 "GeometryModule.cs"
                        int* csharp2cuda_temp_452 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_452));
                    }
                }
#line 994 "GeometryModule.cs"
                break;
#line 995 "GeometryModule.cs"
            case 20:
#line 996 "GeometryModule.cs"
#line 996 "GeometryModule.cs"
                int csharp2cuda_temp_456 = (first)->count;
#line 996 "GeometryModule.cs"
                bool csharp2cuda_temp_457 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_456, 2);
                if ((!(csharp2cuda_temp_457)))
                {
#line 997 "GeometryModule.cs"
                    break;
                }
#line 998 "GeometryModule.cs"
#line 998 "GeometryModule.cs"
                int csharp2cuda_temp_458 = (first)->count;
                if (((csharp2cuda_temp_458) <= (0)))
#line 999 "GeometryModule.cs"
                {
#line 1000 "GeometryModule.cs"
#line 1000 "GeometryModule.cs"
                    int* csharp2cuda_temp_459 = &((output)->valid);
                    (*(csharp2cuda_temp_459) = 0);
#line 1001 "GeometryModule.cs"
                    break;
                }
#line 1003 "GeometryModule.cs"
                {
#line 1003 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1003 "GeometryModule.cs"
                        int csharp2cuda_temp_461 = (first)->count;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_461, 2)))))
                            break;
#line 1004 "GeometryModule.cs"
#line 1004 "GeometryModule.cs"
                        double* csharp2cuda_temp_462 = &((result)[index]);
#line 1004 "GeometryModule.cs"
                        double csharp2cuda_temp_463 = (a)[index];
                        (*(csharp2cuda_temp_462) = csharp2cuda_temp_463);
#line 1003 "GeometryModule.cs"
                        int* csharp2cuda_temp_460 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_460));
                    }
                }
#line 1005 "GeometryModule.cs"
                break;
#line 1006 "GeometryModule.cs"
            case 21:
#line 1007 "GeometryModule.cs"
#line 1007 "GeometryModule.cs"
                int csharp2cuda_temp_464 = (first)->count;
#line 1007 "GeometryModule.cs"
                bool csharp2cuda_temp_465;
#line 1007 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_464) <= (0))))
                {
#line 1007 "GeometryModule.cs"
                    csharp2cuda_temp_465 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1007 "GeometryModule.cs"
                    csharp2cuda_temp_465 = true;
                }
                if (csharp2cuda_temp_465)
#line 1008 "GeometryModule.cs"
                {
#line 1009 "GeometryModule.cs"
#line 1009 "GeometryModule.cs"
                    int* csharp2cuda_temp_466 = &((output)->valid);
                    (*(csharp2cuda_temp_466) = 0);
#line 1010 "GeometryModule.cs"
                    break;
                }
#line 1012 "GeometryModule.cs"
#line 1012 "GeometryModule.cs"
                int csharp2cuda_temp_467 = (first)->count;
                if (((csharp2cuda_temp_467) == (1)))
#line 1013 "GeometryModule.cs"
                {
#line 1014 "GeometryModule.cs"
#line 1014 "GeometryModule.cs"
                    bool csharp2cuda_temp_468 = mathblocks_sequence_set_vector_shape(output, 0);
                    if ((!(csharp2cuda_temp_468)))
                    {
#line 1015 "GeometryModule.cs"
                        break;
                    }
#line 1016 "GeometryModule.cs"
                    break;
                }
#line 1018 "GeometryModule.cs"
                {
#line 1019 "GeometryModule.cs"
                    int vertex_count = (first)->count;
#line 1021 "GeometryModule.cs"
#line 1021 "GeometryModule.cs"
                    bool csharp2cuda_temp_469 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(vertex_count, 1));
                    if ((!(csharp2cuda_temp_469)))
                    {
#line 1022 "GeometryModule.cs"
                        break;
                    }
#line 1023 "GeometryModule.cs"
                    int edge_capacity = csharp2cuda_i32_div(csharp2cuda_i32_mul(vertex_count, csharp2cuda_i32_sub(vertex_count, 1)), 2);
#line 1024 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(scratch));
#line 1025 "GeometryModule.cs"
                    int edge_count = 0;
#line 1026 "GeometryModule.cs"
                    {
#line 1026 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (vertex_count))))
                                break;
#line 1027 "GeometryModule.cs"
                            {
#line 1027 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (vertex_count))))
                                        break;
#line 1028 "GeometryModule.cs"
                                    {
#line 1029 "GeometryModule.cs"
#line 1029 "GeometryModule.cs"
                                        int* csharp2cuda_temp_472 = &(((edges)[edge_count]).from);
                                        (*(csharp2cuda_temp_472) = left);
#line 1030 "GeometryModule.cs"
#line 1030 "GeometryModule.cs"
                                        int* csharp2cuda_temp_473 = &(((edges)[edge_count]).to);
                                        (*(csharp2cuda_temp_473) = right);
#line 1031 "GeometryModule.cs"
#line 1031 "GeometryModule.cs"
                                        double* csharp2cuda_temp_474 = &(((edges)[edge_count]).weight);
#line 1031 "GeometryModule.cs"
                                        double csharp2cuda_temp_475 = mathblocks_geometry_distance(a, left, a, right);
                                        (*(csharp2cuda_temp_474) = csharp2cuda_temp_475);
#line 1032 "GeometryModule.cs"
#line 1032 "GeometryModule.cs"
                                        int* csharp2cuda_temp_476 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_476));
                                    }
#line 1027 "GeometryModule.cs"
                                    int* csharp2cuda_temp_471 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_471));
                                }
                            }
#line 1026 "GeometryModule.cs"
                            int* csharp2cuda_temp_470 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_470));
                        }
                    }
#line 1034 "GeometryModule.cs"
                    mathblocks_geometry_sort_edges(edges, csharp2cuda_pointer_add(edges, edge_capacity), edge_count);
#line 1035 "GeometryModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(edges, csharp2cuda_i32_mul(2, edge_capacity))));
#line 1036 "GeometryModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 1037 "GeometryModule.cs"
                    {
#line 1037 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 1038 "GeometryModule.cs"
                            {
#line 1039 "GeometryModule.cs"
#line 1039 "GeometryModule.cs"
                                int* csharp2cuda_temp_478 = &((parent)[index]);
                                (*(csharp2cuda_temp_478) = index);
#line 1040 "GeometryModule.cs"
#line 1040 "GeometryModule.cs"
                                unsigned char* csharp2cuda_temp_479 = &((rank)[index]);
                                (*(csharp2cuda_temp_479) = ((unsigned char)(0)));
                            }
#line 1037 "GeometryModule.cs"
                            int* csharp2cuda_temp_477 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
                        }
                    }
#line 1042 "GeometryModule.cs"
                    int selected = 0;
#line 1043 "GeometryModule.cs"
                    {
#line 1043 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1043 "GeometryModule.cs"
                            bool csharp2cuda_temp_481;
#line 1043 "GeometryModule.cs"
                            if (((index) < (edge_count)))
                            {
#line 1043 "GeometryModule.cs"
                                csharp2cuda_temp_481 = ((selected) < (csharp2cuda_i32_sub(vertex_count, 1)));
                            }
                            else
                            {
#line 1043 "GeometryModule.cs"
                                csharp2cuda_temp_481 = false;
                            }
                            if (!(csharp2cuda_temp_481))
                                break;
#line 1044 "GeometryModule.cs"
                            {
#line 1045 "GeometryModule.cs"
                                int csharp2cuda_temp_482 = ((edges)[index]).from;
#line 1045 "GeometryModule.cs"
                                int left = mathblocks_geometry_find(parent, csharp2cuda_temp_482);
#line 1046 "GeometryModule.cs"
                                int csharp2cuda_temp_483 = ((edges)[index]).to;
#line 1046 "GeometryModule.cs"
                                int right = mathblocks_geometry_find(parent, csharp2cuda_temp_483);
#line 1047 "GeometryModule.cs"
                                if (((left) == (right)))
                                {
#line 1048 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_43;
                                }
#line 1049 "GeometryModule.cs"
#line 1049 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_484 = (rank)[left];
#line 1049 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_485 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_484))) < (((int)(csharp2cuda_temp_485)))))
                                {
#line 1050 "GeometryModule.cs"
#line 1050 "GeometryModule.cs"
                                    int* csharp2cuda_temp_486 = &((parent)[left]);
                                    (*(csharp2cuda_temp_486) = right);
                                }
                                else
                                {
#line 1051 "GeometryModule.cs"
#line 1051 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_487 = (rank)[left];
#line 1051 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_488 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_487))) > (((int)(csharp2cuda_temp_488)))))
                                    {
#line 1052 "GeometryModule.cs"
#line 1052 "GeometryModule.cs"
                                        int* csharp2cuda_temp_489 = &((parent)[right]);
                                        (*(csharp2cuda_temp_489) = left);
                                    }
                                    else
#line 1054 "GeometryModule.cs"
                                    {
#line 1055 "GeometryModule.cs"
#line 1055 "GeometryModule.cs"
                                        int* csharp2cuda_temp_490 = &((parent)[right]);
                                        (*(csharp2cuda_temp_490) = left);
#line 1056 "GeometryModule.cs"
#line 1056 "GeometryModule.cs"
                                        unsigned char* csharp2cuda_temp_491 = &((rank)[left]);
                                        (*(csharp2cuda_temp_491))++;
                                    }
                                }
#line 1058 "GeometryModule.cs"
#line 1058 "GeometryModule.cs"
                                int* csharp2cuda_temp_492 = &(selected);
#line 1058 "GeometryModule.cs"
                                int csharp2cuda_temp_493 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_492));
#line 1058 "GeometryModule.cs"
                                double* csharp2cuda_temp_494 = &((result)[csharp2cuda_temp_493]);
#line 1058 "GeometryModule.cs"
                                double csharp2cuda_temp_495 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_494) = csharp2cuda_temp_495);
                            }
                            csharp2cuda_for_continue_43:
#line 1043 "GeometryModule.cs"
                            int* csharp2cuda_temp_480 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_480));
                        }
                    }
#line 1060 "GeometryModule.cs"
                    {
#line 1060 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (selected))))
                                break;
#line 1061 "GeometryModule.cs"
#line 1061 "GeometryModule.cs"
                            double csharp2cuda_temp_497 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_497))))
                            {
#line 1061 "GeometryModule.cs"
#line 1061 "GeometryModule.cs"
                                int* csharp2cuda_temp_498 = &((output)->valid);
                                (*(csharp2cuda_temp_498) = 0);
                            }
#line 1060 "GeometryModule.cs"
                            int* csharp2cuda_temp_496 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_496));
                        }
                    }
#line 1062 "GeometryModule.cs"
                    break;
                }
        }
#line 1065 "GeometryModule.cs"
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_499 = (output)->valid;
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_500;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_499)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_500 = ((opcode) != (0));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_500 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_501;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_500)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_501 = ((opcode) != (1));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_501 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_502;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_501)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_502 = ((opcode) != (3));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_502 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_503;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_502)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_503 = ((opcode) != (4));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_503 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_504;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_503)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_504 = ((opcode) != (5));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_504 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_505;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_504)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_505 = ((opcode) != (10));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_505 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_506;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_505)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_506 = ((opcode) != (19));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_506 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_507;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_506)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_507 = ((opcode) != (20));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_507 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_508;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_507)
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_508 = ((opcode) != (21));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_508 = false;
        }
#line 1065 "GeometryModule.cs"
        bool csharp2cuda_temp_509;
#line 1065 "GeometryModule.cs"
        if (csharp2cuda_temp_508)
        {
#line 1068 "GeometryModule.cs"
            double csharp2cuda_temp_510 = (output)->scalar_value;
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_509 = (!(isfinite(csharp2cuda_temp_510)));
        }
        else
        {
#line 1065 "GeometryModule.cs"
            csharp2cuda_temp_509 = false;
        }
        if (csharp2cuda_temp_509)
#line 1069 "GeometryModule.cs"
        {
#line 1070 "GeometryModule.cs"
#line 1070 "GeometryModule.cs"
            int* csharp2cuda_temp_511 = &((output)->valid);
            (*(csharp2cuda_temp_511) = 0);
        }
    }
}

#line 65 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance(
    const double* left,
    int left_index,
    const double* right,
    int right_index)
#line 71 "GeometryModule.cs"
{
#line 72 "GeometryModule.cs"
#line 73 "GeometryModule.cs"
    double csharp2cuda_temp_0 = (left)[csharp2cuda_i32_mul(2, left_index)];
#line 74 "GeometryModule.cs"
    double csharp2cuda_temp_1 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left_index), 1)];
#line 75 "GeometryModule.cs"
    double csharp2cuda_temp_2 = (right)[csharp2cuda_i32_mul(2, right_index)];
#line 76 "GeometryModule.cs"
    double csharp2cuda_temp_3 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right_index), 1)];
    return mathblocks_geometry_distance_coordinates(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2, csharp2cuda_temp_3);
}

#line 53 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance_coordinates(
    double left_x,
    double left_y,
    double right_x,
    double right_y)
#line 59 "GeometryModule.cs"
{
#line 60 "GeometryModule.cs"
    double x = __dsub_rn(left_x, right_x);
#line 61 "GeometryModule.cs"
    double y = __dsub_rn(left_y, right_y);
#line 62 "GeometryModule.cs"
    return mathblocks_square_root(__dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y)));
}

#line 340 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right)
#line 344 "GeometryModule.cs"
{
#line 345 "GeometryModule.cs"
#line 345 "GeometryModule.cs"
    double csharp2cuda_temp_0 = (*(left)).weight;
#line 345 "GeometryModule.cs"
    double csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 346 "GeometryModule.cs"
        return true;
    }
#line 347 "GeometryModule.cs"
#line 347 "GeometryModule.cs"
    double csharp2cuda_temp_2 = (*(right)).weight;
#line 347 "GeometryModule.cs"
    double csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 348 "GeometryModule.cs"
        return false;
    }
#line 349 "GeometryModule.cs"
#line 349 "GeometryModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 349 "GeometryModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 350 "GeometryModule.cs"
        return true;
    }
#line 351 "GeometryModule.cs"
#line 351 "GeometryModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 351 "GeometryModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 352 "GeometryModule.cs"
        return false;
    }
#line 353 "GeometryModule.cs"
#line 353 "GeometryModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 353 "GeometryModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 329 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value)
#line 331 "GeometryModule.cs"
{
#line 332 "GeometryModule.cs"
    while (true)
    {
#line 332 "GeometryModule.cs"
        int csharp2cuda_temp_0 = (parent)[value];
        if (!(((csharp2cuda_temp_0) != (value))))
            break;
#line 333 "GeometryModule.cs"
        {
#line 334 "GeometryModule.cs"
#line 334 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[value]);
#line 334 "GeometryModule.cs"
            int csharp2cuda_temp_2 = (parent)[value];
#line 334 "GeometryModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 335 "GeometryModule.cs"
#line 335 "GeometryModule.cs"
            int* csharp2cuda_temp_4 = &(value);
#line 335 "GeometryModule.cs"
            int csharp2cuda_temp_5 = (parent)[value];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 337 "GeometryModule.cs"
    return value;
}

#line 240 "GeometryModule.cs"
__device__ void mathblocks_geometry_index_order(
    const double* points,
    int count,
    int* order,
    int* buffer)
#line 246 "GeometryModule.cs"
{
#line 247 "GeometryModule.cs"
    {
#line 247 "GeometryModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 248 "GeometryModule.cs"
#line 248 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 247 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 249 "GeometryModule.cs"
    int* source = order;
#line 250 "GeometryModule.cs"
    int* target = buffer;
#line 251 "GeometryModule.cs"
    {
#line 251 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 252 "GeometryModule.cs"
            {
#line 253 "GeometryModule.cs"
                {
#line 253 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 254 "GeometryModule.cs"
                        {
#line 255 "GeometryModule.cs"
                            int csharp2cuda_temp_6;
#line 255 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 255 "GeometryModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 255 "GeometryModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 255 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 256 "GeometryModule.cs"
                            int csharp2cuda_temp_7;
#line 256 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 256 "GeometryModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 256 "GeometryModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 256 "GeometryModule.cs"
                            int end = csharp2cuda_temp_7;
#line 257 "GeometryModule.cs"
                            int left = start;
#line 258 "GeometryModule.cs"
                            int right = middle;
#line 259 "GeometryModule.cs"
                            int position = start;
#line 260 "GeometryModule.cs"
                            while (true)
                            {
#line 260 "GeometryModule.cs"
                                bool csharp2cuda_temp_8;
#line 260 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 260 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 260 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 261 "GeometryModule.cs"
                                {
#line 262 "GeometryModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 262 "GeometryModule.cs"
                                    int csharp2cuda_temp_10 = (source)[left];
#line 262 "GeometryModule.cs"
                                    bool take_right = mathblocks_geometry_point_less(points, csharp2cuda_temp_9, csharp2cuda_temp_10);
#line 263 "GeometryModule.cs"
#line 263 "GeometryModule.cs"
                                    int* csharp2cuda_temp_11 = &(position);
#line 263 "GeometryModule.cs"
                                    int csharp2cuda_temp_12 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 263 "GeometryModule.cs"
                                    int* csharp2cuda_temp_13 = &((target)[csharp2cuda_temp_12]);
#line 263 "GeometryModule.cs"
                                    int csharp2cuda_temp_14;
#line 263 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 263 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(right);
#line 263 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 263 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_16];
                                    }
                                    else
                                    {
#line 263 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 263 "GeometryModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 263 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_18];
                                    }
                                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                                }
                            }
#line 265 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 266 "GeometryModule.cs"
#line 266 "GeometryModule.cs"
                                int* csharp2cuda_temp_19 = &(position);
#line 266 "GeometryModule.cs"
                                int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 266 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &((target)[csharp2cuda_temp_20]);
#line 266 "GeometryModule.cs"
                                int* csharp2cuda_temp_22 = &(left);
#line 266 "GeometryModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 266 "GeometryModule.cs"
                                int csharp2cuda_temp_24 = (source)[csharp2cuda_temp_23];
                                (*(csharp2cuda_temp_21) = csharp2cuda_temp_24);
                            }
#line 267 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 268 "GeometryModule.cs"
#line 268 "GeometryModule.cs"
                                int* csharp2cuda_temp_25 = &(position);
#line 268 "GeometryModule.cs"
                                int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 268 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &((target)[csharp2cuda_temp_26]);
#line 268 "GeometryModule.cs"
                                int* csharp2cuda_temp_28 = &(right);
#line 268 "GeometryModule.cs"
                                int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 268 "GeometryModule.cs"
                                int csharp2cuda_temp_30 = (source)[csharp2cuda_temp_29];
                                (*(csharp2cuda_temp_27) = csharp2cuda_temp_30);
                            }
                        }
#line 253 "GeometryModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 253 "GeometryModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 270 "GeometryModule.cs"
                int* sorted = target;
#line 271 "GeometryModule.cs"
#line 271 "GeometryModule.cs"
                int** csharp2cuda_temp_31 = &(target);
                (*(csharp2cuda_temp_31) = source);
#line 272 "GeometryModule.cs"
#line 272 "GeometryModule.cs"
                int** csharp2cuda_temp_32 = &(source);
                (*(csharp2cuda_temp_32) = sorted);
            }
#line 251 "GeometryModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 251 "GeometryModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 274 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 275 "GeometryModule.cs"
        {
#line 275 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 276 "GeometryModule.cs"
#line 276 "GeometryModule.cs"
                int* csharp2cuda_temp_34 = &((order)[index]);
#line 276 "GeometryModule.cs"
                int csharp2cuda_temp_35 = (source)[index];
                (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
#line 275 "GeometryModule.cs"
                int* csharp2cuda_temp_33 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
            }
        }
    }
}

#line 80 "GeometryModule.cs"
__device__ bool mathblocks_geometry_not_left_turn(
    int* overflow,
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y)
#line 89 "GeometryModule.cs"
{
#line 90 "GeometryModule.cs"
    double cross = mathblocks_geometry_cross(origin_x, origin_y, left_x, left_y, right_x, right_y);
#line 91 "GeometryModule.cs"
    if (isnan(cross))
    {
#line 92 "GeometryModule.cs"
#line 92 "GeometryModule.cs"
        int* csharp2cuda_temp_0 = overflow;
        (*(csharp2cuda_temp_0) = 1);
    }
#line 93 "GeometryModule.cs"
    return ((cross) <= (0.0));
}

#line 218 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const double* points,
    int left,
    int right)
#line 223 "GeometryModule.cs"
{
#line 224 "GeometryModule.cs"
    double left_x = (points)[csharp2cuda_i32_mul(2, left)];
#line 225 "GeometryModule.cs"
    double right_x = (points)[csharp2cuda_i32_mul(2, right)];
#line 226 "GeometryModule.cs"
    if (((left_x) < (right_x)))
    {
#line 227 "GeometryModule.cs"
        return true;
    }
#line 228 "GeometryModule.cs"
    if (((right_x) < (left_x)))
    {
#line 229 "GeometryModule.cs"
        return false;
    }
#line 230 "GeometryModule.cs"
    double left_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 231 "GeometryModule.cs"
    double right_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 232 "GeometryModule.cs"
    if (((left_y) < (right_y)))
    {
#line 233 "GeometryModule.cs"
        return true;
    }
#line 234 "GeometryModule.cs"
    if (((right_y) < (left_y)))
    {
#line 235 "GeometryModule.cs"
        return false;
    }
#line 236 "GeometryModule.cs"
    return ((left) < (right));
}

#line 109 "GeometryModule.cs"
__device__ double mathblocks_geometry_point_to_segment(
    double point_x,
    double point_y,
    double start_x,
    double start_y,
    double end_x,
    double end_y)
#line 117 "GeometryModule.cs"
{
#line 118 "GeometryModule.cs"
    double x = __dsub_rn(end_x, start_x);
#line 119 "GeometryModule.cs"
    double y = __dsub_rn(end_y, start_y);
#line 120 "GeometryModule.cs"
    double length_square = __dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y));
#line 121 "GeometryModule.cs"
    if (((length_square) == (0.0)))
    {
#line 122 "GeometryModule.cs"
        return mathblocks_geometry_distance_coordinates(point_x, point_y, start_x, start_y);
    }
#line 123 "GeometryModule.cs"
    double projection = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(point_x, start_x), x), __dmul_rn(__dsub_rn(point_y, start_y), y)), length_square);
#line 125 "GeometryModule.cs"
#line 125 "GeometryModule.cs"
    double* csharp2cuda_temp_0 = &(projection);
#line 125 "GeometryModule.cs"
    double csharp2cuda_temp_1;
#line 125 "GeometryModule.cs"
    if (((projection) < (0.0)))
    {
#line 125 "GeometryModule.cs"
        csharp2cuda_temp_1 = 0.0;
    }
    else
    {
#line 125 "GeometryModule.cs"
        double csharp2cuda_temp_2;
#line 125 "GeometryModule.cs"
        if (((projection) > (1.0)))
        {
#line 125 "GeometryModule.cs"
            csharp2cuda_temp_2 = 1.0;
        }
        else
        {
#line 125 "GeometryModule.cs"
            csharp2cuda_temp_2 = projection;
        }
#line 125 "GeometryModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
    }
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 126 "GeometryModule.cs"
    return mathblocks_geometry_distance_coordinates(point_x, point_y, __dadd_rn(start_x, __dmul_rn(projection, x)), __dadd_rn(start_y, __dmul_rn(projection, y)));
}

#line 358 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count)
#line 360 "GeometryModule.cs"
{
#line 361 "GeometryModule.cs"
    MathBlockGeometryEdge* source = edges;
#line 362 "GeometryModule.cs"
    MathBlockGeometryEdge* target = buffer;
#line 363 "GeometryModule.cs"
    {
#line 363 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 364 "GeometryModule.cs"
            {
#line 365 "GeometryModule.cs"
                {
#line 365 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 366 "GeometryModule.cs"
                        {
#line 367 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 367 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 367 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 367 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 367 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 368 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 368 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 368 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 368 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 368 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 369 "GeometryModule.cs"
                            int left = start;
#line 370 "GeometryModule.cs"
                            int right = middle;
#line 371 "GeometryModule.cs"
                            int position = start;
#line 372 "GeometryModule.cs"
                            while (true)
                            {
#line 372 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 372 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 372 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 372 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 373 "GeometryModule.cs"
                                {
#line 374 "GeometryModule.cs"
#line 374 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 374 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_8 = &((source)[left]);
                                    if (mathblocks_geometry_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
                                    {
#line 375 "GeometryModule.cs"
#line 375 "GeometryModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 375 "GeometryModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 375 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 375 "GeometryModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 375 "GeometryModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 375 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 377 "GeometryModule.cs"
#line 377 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 377 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 377 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 377 "GeometryModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 377 "GeometryModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 377 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 379 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 380 "GeometryModule.cs"
#line 380 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 380 "GeometryModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 380 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 380 "GeometryModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 380 "GeometryModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 380 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 381 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 382 "GeometryModule.cs"
#line 382 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 382 "GeometryModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 382 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 382 "GeometryModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 382 "GeometryModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 382 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 365 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 365 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 384 "GeometryModule.cs"
                MathBlockGeometryEdge* sorted = target;
#line 385 "GeometryModule.cs"
#line 385 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 386 "GeometryModule.cs"
#line 386 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 363 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 363 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 388 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
    {
#line 389 "GeometryModule.cs"
        {
#line 389 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 390 "GeometryModule.cs"
#line 390 "GeometryModule.cs"
                MathBlockGeometryEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 390 "GeometryModule.cs"
                MathBlockGeometryEdge csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 389 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 282 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(double* points, double* buffer, int count)
#line 284 "GeometryModule.cs"
{
#line 285 "GeometryModule.cs"
    double* source = points;
#line 286 "GeometryModule.cs"
    double* target = buffer;
#line 287 "GeometryModule.cs"
    {
#line 287 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 288 "GeometryModule.cs"
            {
#line 289 "GeometryModule.cs"
                {
#line 289 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 290 "GeometryModule.cs"
                        {
#line 291 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 291 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 291 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 291 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 291 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 292 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 292 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 292 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 292 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 292 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 293 "GeometryModule.cs"
                            int left = start;
#line 294 "GeometryModule.cs"
                            int right = middle;
#line 295 "GeometryModule.cs"
                            int position = start;
#line 296 "GeometryModule.cs"
                            while (true)
                            {
#line 296 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 296 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 296 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 296 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 297 "GeometryModule.cs"
                                {
#line 298 "GeometryModule.cs"
                                    double csharp2cuda_temp_7 = (source)[csharp2cuda_i32_mul(2, right)];
#line 298 "GeometryModule.cs"
                                    double csharp2cuda_temp_8 = (source)[csharp2cuda_i32_mul(2, left)];
#line 298 "GeometryModule.cs"
                                    bool csharp2cuda_temp_9;
#line 298 "GeometryModule.cs"
                                    if (!(((csharp2cuda_temp_7) < (csharp2cuda_temp_8))))
                                    {
#line 299 "GeometryModule.cs"
                                        double csharp2cuda_temp_10 = (source)[csharp2cuda_i32_mul(2, right)];
#line 299 "GeometryModule.cs"
                                        double csharp2cuda_temp_11 = (source)[csharp2cuda_i32_mul(2, left)];
#line 299 "GeometryModule.cs"
                                        bool csharp2cuda_temp_12;
#line 299 "GeometryModule.cs"
                                        if (((csharp2cuda_temp_10) == (csharp2cuda_temp_11)))
                                        {
#line 299 "GeometryModule.cs"
                                            double csharp2cuda_temp_13 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 299 "GeometryModule.cs"
                                            double csharp2cuda_temp_14 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 299 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = ((csharp2cuda_temp_13) < (csharp2cuda_temp_14));
                                        }
                                        else
                                        {
#line 299 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = false;
                                        }
#line 298 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = csharp2cuda_temp_12;
                                    }
                                    else
                                    {
#line 298 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = true;
                                    }
#line 298 "GeometryModule.cs"
                                    bool take_right = csharp2cuda_temp_9;
#line 300 "GeometryModule.cs"
                                    int csharp2cuda_temp_15;
#line 300 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 300 "GeometryModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 300 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
                                    else
                                    {
#line 300 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 300 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
                                    }
#line 300 "GeometryModule.cs"
                                    int from = csharp2cuda_temp_15;
#line 301 "GeometryModule.cs"
#line 301 "GeometryModule.cs"
                                    double* csharp2cuda_temp_18 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 301 "GeometryModule.cs"
                                    double csharp2cuda_temp_19 = (source)[csharp2cuda_i32_mul(2, from)];
                                    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
#line 302 "GeometryModule.cs"
#line 302 "GeometryModule.cs"
                                    double* csharp2cuda_temp_20 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 302 "GeometryModule.cs"
                                    double csharp2cuda_temp_21 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, from), 1)];
                                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
#line 303 "GeometryModule.cs"
#line 303 "GeometryModule.cs"
                                    int* csharp2cuda_temp_22 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
                                }
                            }
#line 305 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 306 "GeometryModule.cs"
                                {
#line 307 "GeometryModule.cs"
#line 307 "GeometryModule.cs"
                                    double* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 307 "GeometryModule.cs"
                                    double csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(2, left)];
                                    (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 308 "GeometryModule.cs"
#line 308 "GeometryModule.cs"
                                    double* csharp2cuda_temp_25 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 308 "GeometryModule.cs"
                                    double csharp2cuda_temp_26 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
                                    (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 309 "GeometryModule.cs"
#line 309 "GeometryModule.cs"
                                    int* csharp2cuda_temp_27 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 310 "GeometryModule.cs"
#line 310 "GeometryModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
#line 312 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 313 "GeometryModule.cs"
                                {
#line 314 "GeometryModule.cs"
#line 314 "GeometryModule.cs"
                                    double* csharp2cuda_temp_29 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 314 "GeometryModule.cs"
                                    double csharp2cuda_temp_30 = (source)[csharp2cuda_i32_mul(2, right)];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 315 "GeometryModule.cs"
#line 315 "GeometryModule.cs"
                                    double* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 315 "GeometryModule.cs"
                                    double csharp2cuda_temp_32 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
                                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 316 "GeometryModule.cs"
#line 316 "GeometryModule.cs"
                                    int* csharp2cuda_temp_33 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 317 "GeometryModule.cs"
#line 317 "GeometryModule.cs"
                                    int* csharp2cuda_temp_34 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                                }
                            }
                        }
#line 289 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 289 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 320 "GeometryModule.cs"
                double* sorted = target;
#line 321 "GeometryModule.cs"
#line 321 "GeometryModule.cs"
                double** csharp2cuda_temp_35 = &(target);
                (*(csharp2cuda_temp_35) = source);
#line 322 "GeometryModule.cs"
#line 322 "GeometryModule.cs"
                double** csharp2cuda_temp_36 = &(source);
                (*(csharp2cuda_temp_36) = sorted);
            }
#line 287 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 287 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 324 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(points)))))
    {
#line 325 "GeometryModule.cs"
        {
#line 325 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(2, count)))))
                    break;
#line 326 "GeometryModule.cs"
#line 326 "GeometryModule.cs"
                double* csharp2cuda_temp_38 = &((points)[index]);
#line 326 "GeometryModule.cs"
                double csharp2cuda_temp_39 = (source)[index];
                (*(csharp2cuda_temp_38) = csharp2cuda_temp_39);
#line 325 "GeometryModule.cs"
                int* csharp2cuda_temp_37 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
            }
        }
    }
}

#line 177 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const double* points,
    int first,
    int second,
    int third,
    double* center_x,
    double* center_y,
    double* radius_square)
#line 186 "GeometryModule.cs"
{
#line 187 "GeometryModule.cs"
    double first_x = (points)[csharp2cuda_i32_mul(2, first)];
#line 188 "GeometryModule.cs"
    double first_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, first), 1)];
#line 189 "GeometryModule.cs"
    double second_x = (points)[csharp2cuda_i32_mul(2, second)];
#line 190 "GeometryModule.cs"
    double second_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, second), 1)];
#line 191 "GeometryModule.cs"
    double third_x = (points)[csharp2cuda_i32_mul(2, third)];
#line 192 "GeometryModule.cs"
    double third_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, third), 1)];
#line 193 "GeometryModule.cs"
    double denominator = __dmul_rn(2.0, __dadd_rn(__dadd_rn(__dmul_rn(first_x, __dsub_rn(second_y, third_y)), __dmul_rn(second_x, __dsub_rn(third_y, first_y))), __dmul_rn(third_x, __dsub_rn(first_y, second_y))));
#line 196 "GeometryModule.cs"
    if (((denominator) == (0.0)))
#line 197 "GeometryModule.cs"
    {
#line 198 "GeometryModule.cs"
#line 198 "GeometryModule.cs"
        double* csharp2cuda_temp_0 = center_x;
        (*(csharp2cuda_temp_0) = 0.0);
#line 199 "GeometryModule.cs"
#line 199 "GeometryModule.cs"
        double* csharp2cuda_temp_1 = center_y;
        (*(csharp2cuda_temp_1) = 0.0);
#line 200 "GeometryModule.cs"
#line 200 "GeometryModule.cs"
        double* csharp2cuda_temp_2 = radius_square;
        (*(csharp2cuda_temp_2) = 0.0);
#line 201 "GeometryModule.cs"
        return false;
    }
#line 203 "GeometryModule.cs"
    double first_square = __dadd_rn(__dmul_rn(first_x, first_x), __dmul_rn(first_y, first_y));
#line 204 "GeometryModule.cs"
    double second_square = __dadd_rn(__dmul_rn(second_x, second_x), __dmul_rn(second_y, second_y));
#line 205 "GeometryModule.cs"
    double third_square = __dadd_rn(__dmul_rn(third_x, third_x), __dmul_rn(third_y, third_y));
#line 206 "GeometryModule.cs"
#line 206 "GeometryModule.cs"
    double* csharp2cuda_temp_3 = center_x;
#line 206 "GeometryModule.cs"
    double csharp2cuda_temp_4 = __ddiv_rn(__dadd_rn(__dadd_rn(__dmul_rn(first_square, __dsub_rn(second_y, third_y)), __dmul_rn(second_square, __dsub_rn(third_y, first_y))), __dmul_rn(third_square, __dsub_rn(first_y, second_y))), denominator);
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 209 "GeometryModule.cs"
#line 209 "GeometryModule.cs"
    double* csharp2cuda_temp_5 = center_y;
#line 209 "GeometryModule.cs"
    double csharp2cuda_temp_6 = __ddiv_rn(__dadd_rn(__dadd_rn(__dmul_rn(first_square, __dsub_rn(third_x, second_x)), __dmul_rn(second_square, __dsub_rn(first_x, third_x))), __dmul_rn(third_square, __dsub_rn(second_x, first_x))), denominator);
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 212 "GeometryModule.cs"
    double csharp2cuda_temp_7 = *(center_x);
#line 212 "GeometryModule.cs"
    double x = __dsub_rn(first_x, csharp2cuda_temp_7);
#line 213 "GeometryModule.cs"
    double csharp2cuda_temp_8 = *(center_y);
#line 213 "GeometryModule.cs"
    double y = __dsub_rn(first_y, csharp2cuda_temp_8);
#line 214 "GeometryModule.cs"
#line 214 "GeometryModule.cs"
    double* csharp2cuda_temp_9 = radius_square;
    (*(csharp2cuda_temp_9) = __dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y)));
#line 215 "GeometryModule.cs"
    return true;
}