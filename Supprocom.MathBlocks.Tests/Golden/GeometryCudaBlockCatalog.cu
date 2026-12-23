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

#line 425 "GeometryModule.cs"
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

#line 372 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right);

#line 361 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value);

#line 272 "GeometryModule.cs"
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

#line 250 "GeometryModule.cs"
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

#line 390 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count);

#line 314 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(float* points, float* buffer, int count);

#line 198 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const float* points,
    int first,
    int second,
    int third,
    float* center_x,
    float* center_y,
    float* radius_square,
    float* scale);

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

#line 425 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 431 "GeometryModule.cs"
{
#line 432 "GeometryModule.cs"
    int thread = threadIdx.x;
#line 433 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 433 "GeometryModule.cs"
    if (((input_count) > (0)))
    {
#line 433 "GeometryModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 433 "GeometryModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 433 "GeometryModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 434 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 434 "GeometryModule.cs"
    if (((input_count) > (1)))
    {
#line 434 "GeometryModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 434 "GeometryModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 434 "GeometryModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 435 "GeometryModule.cs"
    if (((thread) == (0)))
#line 436 "GeometryModule.cs"
    {
#line 437 "GeometryModule.cs"
#line 437 "GeometryModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 438 "GeometryModule.cs"
#line 438 "GeometryModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 439 "GeometryModule.cs"
#line 439 "GeometryModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 440 "GeometryModule.cs"
#line 440 "GeometryModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 441 "GeometryModule.cs"
#line 441 "GeometryModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 441 "GeometryModule.cs"
        bool csharp2cuda_temp_7;
#line 441 "GeometryModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 441 "GeometryModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 441 "GeometryModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 442 "GeometryModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 443 "GeometryModule.cs"
#line 443 "GeometryModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 443 "GeometryModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 443 "GeometryModule.cs"
            bool csharp2cuda_temp_10;
#line 443 "GeometryModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 443 "GeometryModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 443 "GeometryModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 445 "GeometryModule.cs"
    __syncthreads();
#line 446 "GeometryModule.cs"
#line 446 "GeometryModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 447 "GeometryModule.cs"
        return;
    }
#line 449 "GeometryModule.cs"
    float* csharp2cuda_temp_12;
#line 449 "GeometryModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 449 "GeometryModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 449 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 449 "GeometryModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 449 "GeometryModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 450 "GeometryModule.cs"
    float* csharp2cuda_temp_14;
#line 450 "GeometryModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 450 "GeometryModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 450 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 450 "GeometryModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 450 "GeometryModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 451 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 451 "GeometryModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 452 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 452 "GeometryModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 454 "GeometryModule.cs"
    if (((thread) == (0)))
#line 455 "GeometryModule.cs"
    {
#line 456 "GeometryModule.cs"
        switch (opcode)
        {
#line 458 "GeometryModule.cs"
            case 0:
#line 459 "GeometryModule.cs"
#line 459 "GeometryModule.cs"
                bool csharp2cuda_temp_18 = mathblocks_sequence_set_vector_shape(output, 3);
                if ((!(csharp2cuda_temp_18)))
                {
#line 460 "GeometryModule.cs"
                    break;
                }
#line 461 "GeometryModule.cs"
#line 461 "GeometryModule.cs"
                int csharp2cuda_temp_19 = (first)->count;
#line 461 "GeometryModule.cs"
                bool csharp2cuda_temp_20;
#line 461 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_19) != (1))))
                {
#line 461 "GeometryModule.cs"
                    int csharp2cuda_temp_21 = (second)->count;
#line 461 "GeometryModule.cs"
                    csharp2cuda_temp_20 = ((csharp2cuda_temp_21) != (3));
                }
                else
                {
#line 461 "GeometryModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
#line 462 "GeometryModule.cs"
                {
#line 463 "GeometryModule.cs"
#line 463 "GeometryModule.cs"
                    int* csharp2cuda_temp_22 = &((output)->valid);
                    (*(csharp2cuda_temp_22) = 0);
#line 464 "GeometryModule.cs"
                    break;
                }
#line 466 "GeometryModule.cs"
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_23 = (a)[0];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_24 = (a)[1];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_25 = (b)[0];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_26 = (b)[1];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_27 = (b)[2];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_28 = (b)[3];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_29 = (b)[4];
#line 467 "GeometryModule.cs"
                float csharp2cuda_temp_30 = (b)[5];
                mathblocks_geometry_barycentric(csharp2cuda_temp_23, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_temp_27, csharp2cuda_temp_28, csharp2cuda_temp_29, csharp2cuda_temp_30, result);
#line 468 "GeometryModule.cs"
                {
#line 468 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (3))))
                            break;
#line 469 "GeometryModule.cs"
#line 469 "GeometryModule.cs"
                        float csharp2cuda_temp_32 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_32))))
                        {
#line 469 "GeometryModule.cs"
#line 469 "GeometryModule.cs"
                            int* csharp2cuda_temp_33 = &((output)->valid);
                            (*(csharp2cuda_temp_33) = 0);
                        }
#line 468 "GeometryModule.cs"
                        int* csharp2cuda_temp_31 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                    }
                }
#line 470 "GeometryModule.cs"
                break;
#line 471 "GeometryModule.cs"
            case 1:
#line 472 "GeometryModule.cs"
#line 472 "GeometryModule.cs"
                int* csharp2cuda_temp_34 = &((output)->rows);
                (*(csharp2cuda_temp_34) = 1);
#line 473 "GeometryModule.cs"
#line 473 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &((output)->count);
                (*(csharp2cuda_temp_35) = 1);
#line 474 "GeometryModule.cs"
#line 474 "GeometryModule.cs"
                int csharp2cuda_temp_36 = (first)->count;
#line 474 "GeometryModule.cs"
                bool csharp2cuda_temp_37;
#line 474 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_36) <= (0))))
                {
#line 474 "GeometryModule.cs"
                    bool csharp2cuda_temp_38 = mathblocks_result_fits(output, ((long long)(1)));
#line 474 "GeometryModule.cs"
                    csharp2cuda_temp_37 = (!(csharp2cuda_temp_38));
                }
                else
                {
#line 474 "GeometryModule.cs"
                    csharp2cuda_temp_37 = true;
                }
                if (csharp2cuda_temp_37)
#line 475 "GeometryModule.cs"
                {
#line 476 "GeometryModule.cs"
#line 476 "GeometryModule.cs"
                    int* csharp2cuda_temp_39 = &((output)->valid);
                    (*(csharp2cuda_temp_39) = 0);
#line 477 "GeometryModule.cs"
                    break;
                }
#line 479 "GeometryModule.cs"
#line 479 "GeometryModule.cs"
                float* csharp2cuda_temp_40 = &((result)[0]);
                (*(csharp2cuda_temp_40) = 0.0f);
#line 480 "GeometryModule.cs"
#line 480 "GeometryModule.cs"
                float* csharp2cuda_temp_41 = &((result)[1]);
                (*(csharp2cuda_temp_41) = 0.0f);
#line 481 "GeometryModule.cs"
                {
#line 481 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 481 "GeometryModule.cs"
                        int csharp2cuda_temp_43 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_43))))
                            break;
#line 482 "GeometryModule.cs"
                        {
#line 483 "GeometryModule.cs"
#line 483 "GeometryModule.cs"
                            float* csharp2cuda_temp_44 = &((result)[0]);
#line 483 "GeometryModule.cs"
                            float csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
#line 483 "GeometryModule.cs"
                            float csharp2cuda_temp_46 = (a)[csharp2cuda_i32_mul(2, index)];
                            (*(csharp2cuda_temp_44) = __fadd_rn(csharp2cuda_temp_45, csharp2cuda_temp_46));
#line 484 "GeometryModule.cs"
#line 484 "GeometryModule.cs"
                            float* csharp2cuda_temp_47 = &((result)[1]);
#line 484 "GeometryModule.cs"
                            float csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 484 "GeometryModule.cs"
                            float csharp2cuda_temp_49 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                            (*(csharp2cuda_temp_47) = __fadd_rn(csharp2cuda_temp_48, csharp2cuda_temp_49));
                        }
#line 481 "GeometryModule.cs"
                        int* csharp2cuda_temp_42 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_42));
                    }
                }
#line 486 "GeometryModule.cs"
#line 486 "GeometryModule.cs"
                float* csharp2cuda_temp_50 = &((result)[0]);
#line 486 "GeometryModule.cs"
                float csharp2cuda_temp_51 = *(csharp2cuda_temp_50);
#line 486 "GeometryModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
                (*(csharp2cuda_temp_50) = __fdiv_rn(csharp2cuda_temp_51, ((float)(csharp2cuda_temp_52))));
#line 487 "GeometryModule.cs"
#line 487 "GeometryModule.cs"
                float* csharp2cuda_temp_53 = &((result)[1]);
#line 487 "GeometryModule.cs"
                float csharp2cuda_temp_54 = *(csharp2cuda_temp_53);
#line 487 "GeometryModule.cs"
                int csharp2cuda_temp_55 = (first)->count;
                (*(csharp2cuda_temp_53) = __fdiv_rn(csharp2cuda_temp_54, ((float)(csharp2cuda_temp_55))));
#line 488 "GeometryModule.cs"
#line 488 "GeometryModule.cs"
                float csharp2cuda_temp_56 = (result)[0];
#line 488 "GeometryModule.cs"
                bool csharp2cuda_temp_57;
#line 488 "GeometryModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_56)))))
                {
#line 488 "GeometryModule.cs"
                    float csharp2cuda_temp_58 = (result)[1];
#line 488 "GeometryModule.cs"
                    csharp2cuda_temp_57 = (!(isfinite(csharp2cuda_temp_58)));
                }
                else
                {
#line 488 "GeometryModule.cs"
                    csharp2cuda_temp_57 = true;
                }
                if (csharp2cuda_temp_57)
                {
#line 488 "GeometryModule.cs"
#line 488 "GeometryModule.cs"
                    int* csharp2cuda_temp_59 = &((output)->valid);
                    (*(csharp2cuda_temp_59) = 0);
                }
#line 489 "GeometryModule.cs"
                break;
#line 490 "GeometryModule.cs"
            case 2:
#line 491 "GeometryModule.cs"
#line 491 "GeometryModule.cs"
                int csharp2cuda_temp_60 = (first)->count;
                if (((csharp2cuda_temp_60) != (3)))
#line 492 "GeometryModule.cs"
                {
#line 493 "GeometryModule.cs"
#line 493 "GeometryModule.cs"
                    int* csharp2cuda_temp_61 = &((output)->valid);
                    (*(csharp2cuda_temp_61) = 0);
#line 494 "GeometryModule.cs"
                    break;
                }
#line 496 "GeometryModule.cs"
                {
#line 498 "GeometryModule.cs"
                    float csharp2cuda_temp_62 = (a)[2];
#line 498 "GeometryModule.cs"
                    float csharp2cuda_temp_63 = (a)[4];
#line 498 "GeometryModule.cs"
                    float opposite_x = __fsub_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
#line 499 "GeometryModule.cs"
                    float csharp2cuda_temp_64 = (a)[3];
#line 499 "GeometryModule.cs"
                    float csharp2cuda_temp_65 = (a)[5];
#line 499 "GeometryModule.cs"
                    float opposite_y = __fsub_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
#line 500 "GeometryModule.cs"
                    float csharp2cuda_temp_66 = (a)[2];
#line 500 "GeometryModule.cs"
                    float csharp2cuda_temp_67 = (a)[0];
#line 500 "GeometryModule.cs"
                    float second_x = __fsub_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
#line 501 "GeometryModule.cs"
                    float csharp2cuda_temp_68 = (a)[3];
#line 501 "GeometryModule.cs"
                    float csharp2cuda_temp_69 = (a)[1];
#line 501 "GeometryModule.cs"
                    float second_y = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
#line 502 "GeometryModule.cs"
                    float csharp2cuda_temp_70 = (a)[4];
#line 502 "GeometryModule.cs"
                    float csharp2cuda_temp_71 = (a)[0];
#line 502 "GeometryModule.cs"
                    float third_x = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
#line 503 "GeometryModule.cs"
                    float csharp2cuda_temp_72 = (a)[5];
#line 503 "GeometryModule.cs"
                    float csharp2cuda_temp_73 = (a)[1];
#line 503 "GeometryModule.cs"
                    float third_y = __fsub_rn(csharp2cuda_temp_72, csharp2cuda_temp_73);
#line 504 "GeometryModule.cs"
                    float largest = mathblocks_geometry_larger(mathblocks_geometry_larger(0.0f, opposite_x), opposite_y);
#line 505 "GeometryModule.cs"
#line 505 "GeometryModule.cs"
                    float* csharp2cuda_temp_74 = &(largest);
                    (*(csharp2cuda_temp_74) = mathblocks_geometry_larger(mathblocks_geometry_larger(largest, second_x), second_y));
#line 506 "GeometryModule.cs"
#line 506 "GeometryModule.cs"
                    float* csharp2cuda_temp_75 = &(largest);
                    (*(csharp2cuda_temp_75) = mathblocks_geometry_larger(mathblocks_geometry_larger(largest, third_x), third_y));
#line 507 "GeometryModule.cs"
                    float scale = mathblocks_square_scale(largest, 16);
#line 508 "GeometryModule.cs"
#line 508 "GeometryModule.cs"
                    float* csharp2cuda_temp_76 = &(opposite_x);
#line 508 "GeometryModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                    (*(csharp2cuda_temp_76) = __fmul_rn(csharp2cuda_temp_77, scale));
#line 509 "GeometryModule.cs"
#line 509 "GeometryModule.cs"
                    float* csharp2cuda_temp_78 = &(opposite_y);
#line 509 "GeometryModule.cs"
                    float csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
                    (*(csharp2cuda_temp_78) = __fmul_rn(csharp2cuda_temp_79, scale));
#line 510 "GeometryModule.cs"
#line 510 "GeometryModule.cs"
                    float* csharp2cuda_temp_80 = &(second_x);
#line 510 "GeometryModule.cs"
                    float csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                    (*(csharp2cuda_temp_80) = __fmul_rn(csharp2cuda_temp_81, scale));
#line 511 "GeometryModule.cs"
#line 511 "GeometryModule.cs"
                    float* csharp2cuda_temp_82 = &(second_y);
#line 511 "GeometryModule.cs"
                    float csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = __fmul_rn(csharp2cuda_temp_83, scale));
#line 512 "GeometryModule.cs"
#line 512 "GeometryModule.cs"
                    float* csharp2cuda_temp_84 = &(third_x);
#line 512 "GeometryModule.cs"
                    float csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                    (*(csharp2cuda_temp_84) = __fmul_rn(csharp2cuda_temp_85, scale));
#line 513 "GeometryModule.cs"
#line 513 "GeometryModule.cs"
                    float* csharp2cuda_temp_86 = &(third_y);
#line 513 "GeometryModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
                    (*(csharp2cuda_temp_86) = __fmul_rn(csharp2cuda_temp_87, scale));
#line 514 "GeometryModule.cs"
                    float first_length = mathblocks_square_root(__fadd_rn(__fmul_rn(opposite_x, opposite_x), __fmul_rn(opposite_y, opposite_y)));
#line 515 "GeometryModule.cs"
                    float second_length = mathblocks_square_root(__fadd_rn(__fmul_rn(third_x, third_x), __fmul_rn(third_y, third_y)));
#line 516 "GeometryModule.cs"
                    float third_length = mathblocks_square_root(__fadd_rn(__fmul_rn(second_x, second_x), __fmul_rn(second_y, second_y)));
#line 517 "GeometryModule.cs"
                    float cross = mathblocks_geometry_cross(0.0f, 0.0f, second_x, second_y, third_x, third_y);
#line 518 "GeometryModule.cs"
#line 518 "GeometryModule.cs"
                    float* csharp2cuda_temp_88 = &((output)->scalar_value);
#line 518 "GeometryModule.cs"
                    float csharp2cuda_temp_89 = __fdiv_rn(__fmul_rn(__fmul_rn(first_length, second_length), third_length), __fmul_rn(2.0f, fabsf(cross)));
#line 518 "GeometryModule.cs"
                    float csharp2cuda_temp_90 = __fdiv_rn(csharp2cuda_temp_89, scale);
                    (*(csharp2cuda_temp_88) = csharp2cuda_temp_90);
#line 520 "GeometryModule.cs"
                    break;
                }
#line 522 "GeometryModule.cs"
            case 3:
#line 523 "GeometryModule.cs"
#line 523 "GeometryModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 523 "GeometryModule.cs"
                bool csharp2cuda_temp_92;
#line 523 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_91) < (3))))
                {
#line 523 "GeometryModule.cs"
                    int csharp2cuda_temp_93 = (second)->count;
#line 523 "GeometryModule.cs"
                    csharp2cuda_temp_92 = ((csharp2cuda_temp_93) != (1));
                }
                else
                {
#line 523 "GeometryModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
#line 524 "GeometryModule.cs"
                {
#line 525 "GeometryModule.cs"
#line 525 "GeometryModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
#line 526 "GeometryModule.cs"
                    break;
                }
#line 528 "GeometryModule.cs"
                {
#line 529 "GeometryModule.cs"
                    bool inside = false;
#line 530 "GeometryModule.cs"
                    float point_x = (b)[0];
#line 531 "GeometryModule.cs"
                    float point_y = (b)[1];
#line 532 "GeometryModule.cs"
                    {
#line 532 "GeometryModule.cs"
                        int current = 0;
                        while (true)
                        {
#line 532 "GeometryModule.cs"
                            int csharp2cuda_temp_96 = (first)->count;
                            if (!(((current) < (csharp2cuda_temp_96))))
                                break;
#line 533 "GeometryModule.cs"
                            {
#line 534 "GeometryModule.cs"
                                int csharp2cuda_temp_97;
#line 534 "GeometryModule.cs"
                                if (((current) == (0)))
                                {
#line 534 "GeometryModule.cs"
                                    int csharp2cuda_temp_98 = (first)->count;
#line 534 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = csharp2cuda_i32_sub(csharp2cuda_temp_98, 1);
                                }
                                else
                                {
#line 534 "GeometryModule.cs"
                                    csharp2cuda_temp_97 = csharp2cuda_i32_sub(current, 1);
                                }
#line 534 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_97;
#line 535 "GeometryModule.cs"
                                float left_x = (a)[csharp2cuda_i32_mul(2, current)];
#line 536 "GeometryModule.cs"
                                float left_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, current), 1)];
#line 537 "GeometryModule.cs"
                                float right_x = (a)[csharp2cuda_i32_mul(2, previous)];
#line 538 "GeometryModule.cs"
                                float right_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, previous), 1)];
#line 539 "GeometryModule.cs"
                                if (((mathblocks_geometry_point_to_segment(point_x, point_y, left_x, left_y, right_x, right_y)) == (0.0f)))
#line 541 "GeometryModule.cs"
                                {
#line 542 "GeometryModule.cs"
#line 542 "GeometryModule.cs"
                                    bool* csharp2cuda_temp_99 = &(inside);
                                    (*(csharp2cuda_temp_99) = true);
#line 543 "GeometryModule.cs"
                                    break;
                                }
#line 545 "GeometryModule.cs"
                                if (((((left_y) > (point_y))) != (((right_y) > (point_y)))))
#line 546 "GeometryModule.cs"
                                {
#line 548 "GeometryModule.cs"
                                    float csharp2cuda_temp_100 = __fdiv_rn(__fmul_rn(__fsub_rn(right_x, left_x), __fsub_rn(point_y, left_y)), __fsub_rn(right_y, left_y));
#line 548 "GeometryModule.cs"
                                    float crossing = __fadd_rn(csharp2cuda_temp_100, left_x);
#line 550 "GeometryModule.cs"
                                    if ((!(isfinite(crossing))))
                                    {
#line 551 "GeometryModule.cs"
#line 551 "GeometryModule.cs"
                                        int* csharp2cuda_temp_101 = &((output)->valid);
                                        (*(csharp2cuda_temp_101) = 0);
                                    }
#line 552 "GeometryModule.cs"
                                    if (((point_x) < (crossing)))
                                    {
#line 553 "GeometryModule.cs"
#line 553 "GeometryModule.cs"
                                        bool* csharp2cuda_temp_102 = &(inside);
                                        (*(csharp2cuda_temp_102) = (!(inside)));
                                    }
                                }
                            }
#line 532 "GeometryModule.cs"
                            int* csharp2cuda_temp_95 = &(current);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_95));
                        }
                    }
#line 556 "GeometryModule.cs"
#line 556 "GeometryModule.cs"
                    int* csharp2cuda_temp_103 = &((output)->boolean_value);
#line 556 "GeometryModule.cs"
                    int csharp2cuda_temp_104;
#line 556 "GeometryModule.cs"
                    if (inside)
                    {
#line 556 "GeometryModule.cs"
                        csharp2cuda_temp_104 = 1;
                    }
                    else
                    {
#line 556 "GeometryModule.cs"
                        csharp2cuda_temp_104 = 0;
                    }
                    (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 557 "GeometryModule.cs"
                    break;
                }
#line 559 "GeometryModule.cs"
            case 4:
#line 560 "GeometryModule.cs"
#line 560 "GeometryModule.cs"
                int csharp2cuda_temp_105 = (first)->count;
#line 560 "GeometryModule.cs"
                bool csharp2cuda_temp_106;
#line 560 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_105) <= (0))))
                {
#line 560 "GeometryModule.cs"
                    csharp2cuda_temp_106 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 560 "GeometryModule.cs"
                    csharp2cuda_temp_106 = true;
                }
                if (csharp2cuda_temp_106)
#line 561 "GeometryModule.cs"
                {
#line 562 "GeometryModule.cs"
#line 562 "GeometryModule.cs"
                    int* csharp2cuda_temp_107 = &((output)->valid);
                    (*(csharp2cuda_temp_107) = 0);
#line 563 "GeometryModule.cs"
                    break;
                }
#line 565 "GeometryModule.cs"
                {
#line 566 "GeometryModule.cs"
                    float* sorted = scratch;
#line 567 "GeometryModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 567 "GeometryModule.cs"
                    float* hull = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_108, 4));
#line 568 "GeometryModule.cs"
                    {
#line 568 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 568 "GeometryModule.cs"
                            int csharp2cuda_temp_110 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_110, 2)))))
                                break;
#line 569 "GeometryModule.cs"
#line 569 "GeometryModule.cs"
                            float* csharp2cuda_temp_111 = &((sorted)[index]);
#line 569 "GeometryModule.cs"
                            float csharp2cuda_temp_112 = (a)[index];
                            (*(csharp2cuda_temp_111) = csharp2cuda_temp_112);
#line 568 "GeometryModule.cs"
                            int* csharp2cuda_temp_109 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                        }
                    }
#line 570 "GeometryModule.cs"
#line 570 "GeometryModule.cs"
                    int csharp2cuda_temp_113 = (first)->count;
#line 570 "GeometryModule.cs"
                    int csharp2cuda_temp_114 = (first)->count;
                    mathblocks_geometry_sort_points(sorted, csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_113, 2)), csharp2cuda_temp_114);
#line 571 "GeometryModule.cs"
                    int unique_count = 0;
#line 572 "GeometryModule.cs"
                    {
#line 572 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 572 "GeometryModule.cs"
                            int csharp2cuda_temp_116 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_116))))
                                break;
#line 573 "GeometryModule.cs"
                            {
#line 574 "GeometryModule.cs"
                                float x = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 575 "GeometryModule.cs"
                                float y = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 576 "GeometryModule.cs"
#line 576 "GeometryModule.cs"
                                bool csharp2cuda_temp_117;
#line 576 "GeometryModule.cs"
                                if (((unique_count) > (0)))
                                {
#line 576 "GeometryModule.cs"
                                    float csharp2cuda_temp_118 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1))];
#line 576 "GeometryModule.cs"
                                    csharp2cuda_temp_117 = ((csharp2cuda_temp_118) == (x));
                                }
                                else
                                {
#line 576 "GeometryModule.cs"
                                    csharp2cuda_temp_117 = false;
                                }
#line 576 "GeometryModule.cs"
                                bool csharp2cuda_temp_119;
#line 576 "GeometryModule.cs"
                                if (csharp2cuda_temp_117)
                                {
#line 576 "GeometryModule.cs"
                                    float csharp2cuda_temp_120 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(unique_count, 1)), 1)];
#line 576 "GeometryModule.cs"
                                    csharp2cuda_temp_119 = ((csharp2cuda_temp_120) == (y));
                                }
                                else
                                {
#line 576 "GeometryModule.cs"
                                    csharp2cuda_temp_119 = false;
                                }
                                if (csharp2cuda_temp_119)
                                {
#line 577 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_4;
                                }
#line 578 "GeometryModule.cs"
#line 578 "GeometryModule.cs"
                                float* csharp2cuda_temp_121 = &((sorted)[csharp2cuda_i32_mul(2, unique_count)]);
                                (*(csharp2cuda_temp_121) = x);
#line 579 "GeometryModule.cs"
#line 579 "GeometryModule.cs"
                                float* csharp2cuda_temp_122 = &((sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, unique_count), 1)]);
                                (*(csharp2cuda_temp_122) = y);
#line 580 "GeometryModule.cs"
#line 580 "GeometryModule.cs"
                                int* csharp2cuda_temp_123 = &(unique_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                            }
                            csharp2cuda_for_continue_4:
#line 572 "GeometryModule.cs"
                            int* csharp2cuda_temp_115 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
                        }
                    }
#line 582 "GeometryModule.cs"
                    int count = 0;
#line 583 "GeometryModule.cs"
                    int hull_overflow = 0;
#line 584 "GeometryModule.cs"
                    if (((unique_count) <= (1)))
#line 585 "GeometryModule.cs"
                    {
#line 586 "GeometryModule.cs"
#line 586 "GeometryModule.cs"
                        int* csharp2cuda_temp_124 = &(count);
                        (*(csharp2cuda_temp_124) = unique_count);
#line 587 "GeometryModule.cs"
                        if (((count) == (1)))
#line 588 "GeometryModule.cs"
                        {
#line 589 "GeometryModule.cs"
#line 589 "GeometryModule.cs"
                            float* csharp2cuda_temp_125 = &((hull)[0]);
#line 589 "GeometryModule.cs"
                            float csharp2cuda_temp_126 = (sorted)[0];
                            (*(csharp2cuda_temp_125) = csharp2cuda_temp_126);
#line 590 "GeometryModule.cs"
#line 590 "GeometryModule.cs"
                            float* csharp2cuda_temp_127 = &((hull)[1]);
#line 590 "GeometryModule.cs"
                            float csharp2cuda_temp_128 = (sorted)[1];
                            (*(csharp2cuda_temp_127) = csharp2cuda_temp_128);
                        }
                    }
                    else
#line 594 "GeometryModule.cs"
                    {
#line 595 "GeometryModule.cs"
                        {
#line 595 "GeometryModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (unique_count))))
                                    break;
#line 596 "GeometryModule.cs"
                                {
#line 597 "GeometryModule.cs"
                                    while (true)
                                    {
#line 597 "GeometryModule.cs"
                                        bool csharp2cuda_temp_130;
#line 597 "GeometryModule.cs"
                                        if (((count) >= (2)))
                                        {
#line 598 "GeometryModule.cs"
                                            int* csharp2cuda_temp_131 = &(hull_overflow);
#line 599 "GeometryModule.cs"
                                            float csharp2cuda_temp_132 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 599 "GeometryModule.cs"
                                            float csharp2cuda_temp_133 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 600 "GeometryModule.cs"
                                            float csharp2cuda_temp_134 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 600 "GeometryModule.cs"
                                            float csharp2cuda_temp_135 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 601 "GeometryModule.cs"
                                            float csharp2cuda_temp_136 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 601 "GeometryModule.cs"
                                            float csharp2cuda_temp_137 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 597 "GeometryModule.cs"
                                            csharp2cuda_temp_130 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_131, csharp2cuda_temp_132, csharp2cuda_temp_133, csharp2cuda_temp_134, csharp2cuda_temp_135, csharp2cuda_temp_136, csharp2cuda_temp_137);
                                        }
                                        else
                                        {
#line 597 "GeometryModule.cs"
                                            csharp2cuda_temp_130 = false;
                                        }
                                        if (!(csharp2cuda_temp_130))
                                            break;
#line 602 "GeometryModule.cs"
                                        {
#line 603 "GeometryModule.cs"
#line 603 "GeometryModule.cs"
                                            int* csharp2cuda_temp_138 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_138));
                                        }
                                    }
#line 605 "GeometryModule.cs"
#line 605 "GeometryModule.cs"
                                    float* csharp2cuda_temp_139 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 605 "GeometryModule.cs"
                                    float csharp2cuda_temp_140 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_139) = csharp2cuda_temp_140);
#line 606 "GeometryModule.cs"
#line 606 "GeometryModule.cs"
                                    float* csharp2cuda_temp_141 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 606 "GeometryModule.cs"
                                    float csharp2cuda_temp_142 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_141) = csharp2cuda_temp_142);
#line 607 "GeometryModule.cs"
#line 607 "GeometryModule.cs"
                                    int* csharp2cuda_temp_143 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                                }
#line 595 "GeometryModule.cs"
                                int* csharp2cuda_temp_129 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
                            }
                        }
#line 609 "GeometryModule.cs"
                        int lower_count = count;
#line 610 "GeometryModule.cs"
                        {
#line 610 "GeometryModule.cs"
                            int index = csharp2cuda_i32_sub(unique_count, 2);
                            while (true)
                            {
                                if (!(((index) >= (0))))
                                    break;
#line 611 "GeometryModule.cs"
                                {
#line 612 "GeometryModule.cs"
                                    while (true)
                                    {
#line 612 "GeometryModule.cs"
                                        bool csharp2cuda_temp_145;
#line 612 "GeometryModule.cs"
                                        if (((count) > (lower_count)))
                                        {
#line 613 "GeometryModule.cs"
                                            int* csharp2cuda_temp_146 = &(hull_overflow);
#line 614 "GeometryModule.cs"
                                            float csharp2cuda_temp_147 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 614 "GeometryModule.cs"
                                            float csharp2cuda_temp_148 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 615 "GeometryModule.cs"
                                            float csharp2cuda_temp_149 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 615 "GeometryModule.cs"
                                            float csharp2cuda_temp_150 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 616 "GeometryModule.cs"
                                            float csharp2cuda_temp_151 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 616 "GeometryModule.cs"
                                            float csharp2cuda_temp_152 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 612 "GeometryModule.cs"
                                            csharp2cuda_temp_145 = mathblocks_geometry_not_left_turn(csharp2cuda_temp_146, csharp2cuda_temp_147, csharp2cuda_temp_148, csharp2cuda_temp_149, csharp2cuda_temp_150, csharp2cuda_temp_151, csharp2cuda_temp_152);
                                        }
                                        else
                                        {
#line 612 "GeometryModule.cs"
                                            csharp2cuda_temp_145 = false;
                                        }
                                        if (!(csharp2cuda_temp_145))
                                            break;
#line 617 "GeometryModule.cs"
                                        {
#line 618 "GeometryModule.cs"
#line 618 "GeometryModule.cs"
                                            int* csharp2cuda_temp_153 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_153));
                                        }
                                    }
#line 620 "GeometryModule.cs"
#line 620 "GeometryModule.cs"
                                    float* csharp2cuda_temp_154 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 620 "GeometryModule.cs"
                                    float csharp2cuda_temp_155 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
#line 621 "GeometryModule.cs"
#line 621 "GeometryModule.cs"
                                    float* csharp2cuda_temp_156 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 621 "GeometryModule.cs"
                                    float csharp2cuda_temp_157 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_156) = csharp2cuda_temp_157);
#line 622 "GeometryModule.cs"
#line 622 "GeometryModule.cs"
                                    int* csharp2cuda_temp_158 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                                }
#line 610 "GeometryModule.cs"
                                int* csharp2cuda_temp_144 = &(index);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_144));
                            }
                        }
#line 624 "GeometryModule.cs"
#line 624 "GeometryModule.cs"
                        int* csharp2cuda_temp_159 = &(count);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_159));
                    }
#line 626 "GeometryModule.cs"
                    if (((hull_overflow) != (0)))
                    {
#line 627 "GeometryModule.cs"
#line 627 "GeometryModule.cs"
                        int* csharp2cuda_temp_160 = &((output)->valid);
                        (*(csharp2cuda_temp_160) = 0);
                    }
#line 628 "GeometryModule.cs"
#line 628 "GeometryModule.cs"
                    int* csharp2cuda_temp_161 = &((output)->rows);
                    (*(csharp2cuda_temp_161) = count);
#line 629 "GeometryModule.cs"
#line 629 "GeometryModule.cs"
                    int* csharp2cuda_temp_162 = &((output)->count);
                    (*(csharp2cuda_temp_162) = count);
#line 630 "GeometryModule.cs"
#line 630 "GeometryModule.cs"
                    bool csharp2cuda_temp_163 = mathblocks_result_fits(output, ((long long)(count)));
                    if ((!(csharp2cuda_temp_163)))
#line 631 "GeometryModule.cs"
                    {
#line 632 "GeometryModule.cs"
#line 632 "GeometryModule.cs"
                        int* csharp2cuda_temp_164 = &((output)->valid);
                        (*(csharp2cuda_temp_164) = 0);
#line 633 "GeometryModule.cs"
                        break;
                    }
#line 635 "GeometryModule.cs"
                    {
#line 635 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, 2)))))
                                break;
#line 636 "GeometryModule.cs"
#line 636 "GeometryModule.cs"
                            float* csharp2cuda_temp_166 = &((result)[index]);
#line 636 "GeometryModule.cs"
                            float csharp2cuda_temp_167 = (hull)[index];
                            (*(csharp2cuda_temp_166) = csharp2cuda_temp_167);
#line 635 "GeometryModule.cs"
                            int* csharp2cuda_temp_165 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_165));
                        }
                    }
#line 637 "GeometryModule.cs"
                    break;
                }
#line 639 "GeometryModule.cs"
            case 5:
#line 640 "GeometryModule.cs"
#line 640 "GeometryModule.cs"
                int csharp2cuda_temp_168 = (first)->count;
#line 640 "GeometryModule.cs"
                bool csharp2cuda_temp_169;
#line 640 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_168) < (2))))
                {
#line 640 "GeometryModule.cs"
                    csharp2cuda_temp_169 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 640 "GeometryModule.cs"
                    csharp2cuda_temp_169 = true;
                }
                if (csharp2cuda_temp_169)
#line 641 "GeometryModule.cs"
                {
#line 642 "GeometryModule.cs"
#line 642 "GeometryModule.cs"
                    int* csharp2cuda_temp_170 = &((output)->valid);
                    (*(csharp2cuda_temp_170) = 0);
#line 643 "GeometryModule.cs"
                    break;
                }
#line 645 "GeometryModule.cs"
                {
#line 646 "GeometryModule.cs"
                    int count = (first)->count;
#line 647 "GeometryModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 648 "GeometryModule.cs"
                    int* ordered = csharp2cuda_pointer_add(adjacency, csharp2cuda_i32_mul(count, count));
#line 649 "GeometryModule.cs"
                    {
#line 649 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, count)))))
                                break;
#line 650 "GeometryModule.cs"
#line 650 "GeometryModule.cs"
                            int* csharp2cuda_temp_172 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_172) = 0);
#line 649 "GeometryModule.cs"
                            int* csharp2cuda_temp_171 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_171));
                        }
                    }
#line 651 "GeometryModule.cs"
                    {
#line 651 "GeometryModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (count))))
                                break;
#line 652 "GeometryModule.cs"
                            {
#line 653 "GeometryModule.cs"
                                {
#line 653 "GeometryModule.cs"
                                    int second_index = csharp2cuda_i32_add(first_index, 1);
                                    while (true)
                                    {
                                        if (!(((second_index) < (count))))
                                            break;
#line 654 "GeometryModule.cs"
                                        {
#line 655 "GeometryModule.cs"
                                            {
#line 655 "GeometryModule.cs"
                                                int third_index = csharp2cuda_i32_add(second_index, 1);
                                                while (true)
                                                {
                                                    if (!(((third_index) < (count))))
                                                        break;
#line 656 "GeometryModule.cs"
                                                    {
#line 657 "GeometryModule.cs"
                                                        float center_x;
#line 658 "GeometryModule.cs"
                                                        float center_y;
#line 659 "GeometryModule.cs"
                                                        float radius_square;
#line 660 "GeometryModule.cs"
                                                        float scale;
#line 661 "GeometryModule.cs"
#line 663 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_176 = &(center_x);
#line 663 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_177 = &(center_y);
#line 663 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_178 = &(radius_square);
#line 663 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_179 = &(scale);
#line 661 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_180 = mathblocks_geometry_try_circumcircle(a, first_index, second_index, third_index, csharp2cuda_temp_176, csharp2cuda_temp_177, csharp2cuda_temp_178, csharp2cuda_temp_179);
                                                        if ((!(csharp2cuda_temp_180)))
#line 664 "GeometryModule.cs"
                                                        {
#line 665 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 667 "GeometryModule.cs"
                                                        bool empty = true;
#line 668 "GeometryModule.cs"
                                                        {
#line 668 "GeometryModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
                                                                if (!(((index) < (count))))
                                                                    break;
#line 669 "GeometryModule.cs"
                                                                {
#line 670 "GeometryModule.cs"
#line 670 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_182;
#line 670 "GeometryModule.cs"
                                                                    if (!(((index) == (first_index))))
                                                                    {
#line 670 "GeometryModule.cs"
                                                                        csharp2cuda_temp_182 = ((index) == (second_index));
                                                                    }
                                                                    else
                                                                    {
#line 670 "GeometryModule.cs"
                                                                        csharp2cuda_temp_182 = true;
                                                                    }
#line 670 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_183;
#line 670 "GeometryModule.cs"
                                                                    if (!(csharp2cuda_temp_182))
                                                                    {
#line 670 "GeometryModule.cs"
                                                                        csharp2cuda_temp_183 = ((index) == (third_index));
                                                                    }
                                                                    else
                                                                    {
#line 670 "GeometryModule.cs"
                                                                        csharp2cuda_temp_183 = true;
                                                                    }
                                                                    if (csharp2cuda_temp_183)
                                                                    {
#line 671 "GeometryModule.cs"
                                                                        goto csharp2cuda_for_continue_9;
                                                                    }
#line 672 "GeometryModule.cs"
                                                                    float csharp2cuda_temp_184 = (a)[csharp2cuda_i32_mul(2, index)];
#line 672 "GeometryModule.cs"
                                                                    float x = __fsub_rn(__fmul_rn(csharp2cuda_temp_184, scale), center_x);
#line 673 "GeometryModule.cs"
                                                                    float csharp2cuda_temp_185 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 673 "GeometryModule.cs"
                                                                    float y = __fsub_rn(__fmul_rn(csharp2cuda_temp_185, scale), center_y);
#line 674 "GeometryModule.cs"
                                                                    if (((__fadd_rn(__fmul_rn(x, x), __fmul_rn(y, y))) < (radius_square)))
#line 675 "GeometryModule.cs"
                                                                    {
#line 676 "GeometryModule.cs"
#line 676 "GeometryModule.cs"
                                                                        bool* csharp2cuda_temp_186 = &(empty);
                                                                        (*(csharp2cuda_temp_186) = false);
#line 677 "GeometryModule.cs"
                                                                        break;
                                                                    }
                                                                }
                                                                csharp2cuda_for_continue_9:
#line 668 "GeometryModule.cs"
                                                                int* csharp2cuda_temp_181 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_181));
                                                            }
                                                        }
#line 680 "GeometryModule.cs"
                                                        if ((!(empty)))
                                                        {
#line 681 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 682 "GeometryModule.cs"
#line 682 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_187 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), second_index)]);
                                                        (*(csharp2cuda_temp_187) = 1);
#line 683 "GeometryModule.cs"
#line 683 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_188 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_188) = 1);
#line 684 "GeometryModule.cs"
#line 684 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_189 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_189) = 1);
                                                    }
                                                    csharp2cuda_for_continue_10:
#line 655 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_175 = &(third_index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_175));
                                                }
                                            }
                                        }
#line 653 "GeometryModule.cs"
                                        int* csharp2cuda_temp_174 = &(second_index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_174));
                                    }
                                }
                            }
#line 651 "GeometryModule.cs"
                            int* csharp2cuda_temp_173 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_173));
                        }
                    }
#line 688 "GeometryModule.cs"
                    int edge_count = 0;
#line 689 "GeometryModule.cs"
                    {
#line 689 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 690 "GeometryModule.cs"
                            {
#line 690 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (count))))
                                        break;
#line 691 "GeometryModule.cs"
#line 691 "GeometryModule.cs"
                                    int* csharp2cuda_temp_192 = &(edge_count);
#line 691 "GeometryModule.cs"
                                    int csharp2cuda_temp_193 = *(csharp2cuda_temp_192);
#line 691 "GeometryModule.cs"
                                    int csharp2cuda_temp_194 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                    (*(csharp2cuda_temp_192) = csharp2cuda_i32_add(csharp2cuda_temp_193, csharp2cuda_temp_194));
#line 690 "GeometryModule.cs"
                                    int* csharp2cuda_temp_191 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_191));
                                }
                            }
#line 689 "GeometryModule.cs"
                            int* csharp2cuda_temp_190 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
                        }
                    }
#line 692 "GeometryModule.cs"
                    if (((edge_count) == (0)))
#line 693 "GeometryModule.cs"
                    {
#line 694 "GeometryModule.cs"
                        mathblocks_geometry_index_order(a, count, ordered, csharp2cuda_pointer_add(ordered, count));
#line 695 "GeometryModule.cs"
                        {
#line 695 "GeometryModule.cs"
                            int index = 1;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 696 "GeometryModule.cs"
                                {
#line 697 "GeometryModule.cs"
                                    int csharp2cuda_temp_196 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 697 "GeometryModule.cs"
                                    int csharp2cuda_temp_197 = (ordered)[index];
#line 697 "GeometryModule.cs"
                                    int csharp2cuda_temp_198;
#line 697 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_196) < (csharp2cuda_temp_197)))
                                    {
#line 697 "GeometryModule.cs"
                                        csharp2cuda_temp_198 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
                                    else
                                    {
#line 697 "GeometryModule.cs"
                                        csharp2cuda_temp_198 = (ordered)[index];
                                    }
#line 697 "GeometryModule.cs"
                                    int left = csharp2cuda_temp_198;
#line 700 "GeometryModule.cs"
                                    int csharp2cuda_temp_199 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 700 "GeometryModule.cs"
                                    int csharp2cuda_temp_200 = (ordered)[index];
#line 700 "GeometryModule.cs"
                                    int csharp2cuda_temp_201;
#line 700 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_199) < (csharp2cuda_temp_200)))
                                    {
#line 700 "GeometryModule.cs"
                                        csharp2cuda_temp_201 = (ordered)[index];
                                    }
                                    else
                                    {
#line 700 "GeometryModule.cs"
                                        csharp2cuda_temp_201 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
#line 700 "GeometryModule.cs"
                                    int right = csharp2cuda_temp_201;
#line 703 "GeometryModule.cs"
#line 703 "GeometryModule.cs"
                                    int* csharp2cuda_temp_202 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)]);
                                    (*(csharp2cuda_temp_202) = 1);
                                }
#line 695 "GeometryModule.cs"
                                int* csharp2cuda_temp_195 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_195));
                            }
                        }
                    }
#line 706 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_203 = (output)->data_pointer;
#line 706 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_203));
#line 707 "GeometryModule.cs"
#line 707 "GeometryModule.cs"
                    int* csharp2cuda_temp_204 = &(edge_count);
                    (*(csharp2cuda_temp_204) = 0);
#line 708 "GeometryModule.cs"
                    {
#line 708 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 709 "GeometryModule.cs"
                            {
#line 710 "GeometryModule.cs"
                                {
#line 710 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
                                        if (!(((right) < (count))))
                                            break;
#line 711 "GeometryModule.cs"
                                        {
#line 712 "GeometryModule.cs"
#line 712 "GeometryModule.cs"
                                            int csharp2cuda_temp_207 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                            if ((!(((csharp2cuda_temp_207) != 0))))
                                            {
#line 713 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_16;
                                            }
#line 714 "GeometryModule.cs"
#line 714 "GeometryModule.cs"
                                            bool csharp2cuda_temp_208 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_208)))
#line 715 "GeometryModule.cs"
                                            {
#line 716 "GeometryModule.cs"
#line 716 "GeometryModule.cs"
                                                int* csharp2cuda_temp_209 = &((output)->count);
#line 716 "GeometryModule.cs"
                                                int csharp2cuda_temp_210 = (output)->capacity;
#line 716 "GeometryModule.cs"
                                                int csharp2cuda_temp_211;
#line 716 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_210) == (2147483647)))
                                                {
#line 716 "GeometryModule.cs"
                                                    csharp2cuda_temp_211 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 718 "GeometryModule.cs"
                                                    int csharp2cuda_temp_212 = (output)->capacity;
#line 716 "GeometryModule.cs"
                                                    csharp2cuda_temp_211 = csharp2cuda_i32_add(csharp2cuda_temp_212, 1);
                                                }
                                                (*(csharp2cuda_temp_209) = csharp2cuda_temp_211);
#line 719 "GeometryModule.cs"
#line 719 "GeometryModule.cs"
                                                int* csharp2cuda_temp_213 = &((output)->valid);
                                                (*(csharp2cuda_temp_213) = 0);
#line 720 "GeometryModule.cs"
                                                break;
                                            }
#line 722 "GeometryModule.cs"
#line 722 "GeometryModule.cs"
                                            int* csharp2cuda_temp_214 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_214) = left);
#line 723 "GeometryModule.cs"
#line 723 "GeometryModule.cs"
                                            int* csharp2cuda_temp_215 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_215) = right);
#line 724 "GeometryModule.cs"
#line 724 "GeometryModule.cs"
                                            float* csharp2cuda_temp_216 = &(((edges)[edge_count]).weight);
#line 724 "GeometryModule.cs"
                                            float csharp2cuda_temp_217 = mathblocks_geometry_distance(a, left, a, right);
                                            (*(csharp2cuda_temp_216) = csharp2cuda_temp_217);
#line 725 "GeometryModule.cs"
#line 725 "GeometryModule.cs"
                                            float csharp2cuda_temp_218 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_218))))
                                            {
#line 725 "GeometryModule.cs"
#line 725 "GeometryModule.cs"
                                                int* csharp2cuda_temp_219 = &((output)->valid);
                                                (*(csharp2cuda_temp_219) = 0);
                                            }
#line 726 "GeometryModule.cs"
#line 726 "GeometryModule.cs"
                                            int* csharp2cuda_temp_220 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_220));
                                        }
                                        csharp2cuda_for_continue_16:
#line 710 "GeometryModule.cs"
                                        int* csharp2cuda_temp_206 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_206));
                                    }
                                }
                            }
#line 708 "GeometryModule.cs"
                            int* csharp2cuda_temp_205 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_205));
                        }
                    }
#line 729 "GeometryModule.cs"
#line 729 "GeometryModule.cs"
                    int* csharp2cuda_temp_221 = &((output)->rows);
                    (*(csharp2cuda_temp_221) = count);
#line 730 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 731 "GeometryModule.cs"
#line 731 "GeometryModule.cs"
                        int* csharp2cuda_temp_222 = &((output)->count);
                        (*(csharp2cuda_temp_222) = edge_count);
                    }
#line 732 "GeometryModule.cs"
                    break;
                }
#line 734 "GeometryModule.cs"
            case 6:
#line 735 "GeometryModule.cs"
#line 735 "GeometryModule.cs"
                int csharp2cuda_temp_223 = (first)->count;
                if (((csharp2cuda_temp_223) <= (0)))
#line 736 "GeometryModule.cs"
                {
#line 737 "GeometryModule.cs"
#line 737 "GeometryModule.cs"
                    int* csharp2cuda_temp_224 = &((output)->valid);
                    (*(csharp2cuda_temp_224) = 0);
#line 738 "GeometryModule.cs"
                    break;
                }
#line 740 "GeometryModule.cs"
                {
#line 741 "GeometryModule.cs"
                    float maximum = 0.0f;
#line 742 "GeometryModule.cs"
                    {
#line 742 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 742 "GeometryModule.cs"
                            int csharp2cuda_temp_226 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_226))))
                                break;
#line 743 "GeometryModule.cs"
                            {
#line 743 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
#line 743 "GeometryModule.cs"
                                    int csharp2cuda_temp_228 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_228))))
                                        break;
#line 744 "GeometryModule.cs"
                                    {
#line 745 "GeometryModule.cs"
                                        float distance = mathblocks_geometry_distance(a, left, a, right);
#line 746 "GeometryModule.cs"
#line 746 "GeometryModule.cs"
                                        float* csharp2cuda_temp_229 = &(maximum);
#line 746 "GeometryModule.cs"
                                        float csharp2cuda_temp_230;
#line 746 "GeometryModule.cs"
                                        if (((maximum) > (distance)))
                                        {
#line 746 "GeometryModule.cs"
                                            csharp2cuda_temp_230 = maximum;
                                        }
                                        else
                                        {
#line 746 "GeometryModule.cs"
                                            csharp2cuda_temp_230 = distance;
                                        }
                                        (*(csharp2cuda_temp_229) = csharp2cuda_temp_230);
                                    }
#line 743 "GeometryModule.cs"
                                    int* csharp2cuda_temp_227 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
                                }
                            }
#line 742 "GeometryModule.cs"
                            int* csharp2cuda_temp_225 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
                        }
                    }
#line 748 "GeometryModule.cs"
#line 748 "GeometryModule.cs"
                    float* csharp2cuda_temp_231 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_231) = maximum);
#line 749 "GeometryModule.cs"
                    break;
                }
#line 751 "GeometryModule.cs"
            case 7:
#line 752 "GeometryModule.cs"
#line 752 "GeometryModule.cs"
                int csharp2cuda_temp_232 = (first)->count;
#line 752 "GeometryModule.cs"
                bool csharp2cuda_temp_233;
#line 752 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_232) <= (0))))
                {
#line 752 "GeometryModule.cs"
                    int csharp2cuda_temp_234 = (second)->count;
#line 752 "GeometryModule.cs"
                    csharp2cuda_temp_233 = ((csharp2cuda_temp_234) <= (0));
                }
                else
                {
#line 752 "GeometryModule.cs"
                    csharp2cuda_temp_233 = true;
                }
#line 752 "GeometryModule.cs"
                bool csharp2cuda_temp_235;
#line 752 "GeometryModule.cs"
                if (!(csharp2cuda_temp_233))
                {
#line 752 "GeometryModule.cs"
                    csharp2cuda_temp_235 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 752 "GeometryModule.cs"
                    csharp2cuda_temp_235 = true;
                }
                if (csharp2cuda_temp_235)
#line 753 "GeometryModule.cs"
                {
#line 754 "GeometryModule.cs"
#line 754 "GeometryModule.cs"
                    int* csharp2cuda_temp_236 = &((output)->valid);
                    (*(csharp2cuda_temp_236) = 0);
#line 755 "GeometryModule.cs"
                    break;
                }
#line 757 "GeometryModule.cs"
                {
#line 758 "GeometryModule.cs"
                    {
#line 758 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 758 "GeometryModule.cs"
                            int csharp2cuda_temp_238 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_238))))
                                break;
#line 759 "GeometryModule.cs"
                            {
#line 760 "GeometryModule.cs"
                                {
#line 760 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 760 "GeometryModule.cs"
                                        int csharp2cuda_temp_240 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_240))))
                                            break;
#line 761 "GeometryModule.cs"
                                        {
#line 762 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(a, left, b, right);
#line 763 "GeometryModule.cs"
                                            int csharp2cuda_temp_241 = (second)->count;
#line 763 "GeometryModule.cs"
                                            int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_241), right);
#line 764 "GeometryModule.cs"
#line 764 "GeometryModule.cs"
                                            bool csharp2cuda_temp_242;
#line 764 "GeometryModule.cs"
                                            if (((left) == (0)))
                                            {
#line 764 "GeometryModule.cs"
                                                csharp2cuda_temp_242 = ((right) == (0));
                                            }
                                            else
                                            {
#line 764 "GeometryModule.cs"
                                                csharp2cuda_temp_242 = false;
                                            }
                                            if (csharp2cuda_temp_242)
                                            {
#line 765 "GeometryModule.cs"
#line 765 "GeometryModule.cs"
                                                float* csharp2cuda_temp_243 = &((scratch)[0]);
                                                (*(csharp2cuda_temp_243) = distance);
                                            }
                                            else
                                            {
#line 766 "GeometryModule.cs"
                                                if (((left) == (0)))
                                                {
#line 767 "GeometryModule.cs"
#line 767 "GeometryModule.cs"
                                                    float* csharp2cuda_temp_244 = &((scratch)[right]);
#line 767 "GeometryModule.cs"
                                                    float csharp2cuda_temp_245 = (scratch)[csharp2cuda_i32_sub(right, 1)];
#line 767 "GeometryModule.cs"
                                                    float csharp2cuda_temp_246;
#line 767 "GeometryModule.cs"
                                                    if (((csharp2cuda_temp_245) > (distance)))
                                                    {
#line 767 "GeometryModule.cs"
                                                        csharp2cuda_temp_246 = (scratch)[csharp2cuda_i32_sub(right, 1)];
                                                    }
                                                    else
                                                    {
#line 767 "GeometryModule.cs"
                                                        csharp2cuda_temp_246 = distance;
                                                    }
                                                    (*(csharp2cuda_temp_244) = csharp2cuda_temp_246);
                                                }
                                                else
                                                {
#line 770 "GeometryModule.cs"
                                                    if (((right) == (0)))
                                                    {
#line 771 "GeometryModule.cs"
#line 771 "GeometryModule.cs"
                                                        int csharp2cuda_temp_247 = (second)->count;
#line 771 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_248 = &((scratch)[csharp2cuda_i32_mul(left, csharp2cuda_temp_247)]);
#line 771 "GeometryModule.cs"
                                                        int csharp2cuda_temp_249 = (second)->count;
#line 771 "GeometryModule.cs"
                                                        float csharp2cuda_temp_250 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_249)];
#line 771 "GeometryModule.cs"
                                                        float csharp2cuda_temp_251;
#line 771 "GeometryModule.cs"
                                                        if (((csharp2cuda_temp_250) > (distance)))
                                                        {
#line 772 "GeometryModule.cs"
                                                            int csharp2cuda_temp_252 = (second)->count;
#line 771 "GeometryModule.cs"
                                                            csharp2cuda_temp_251 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_252)];
                                                        }
                                                        else
                                                        {
#line 771 "GeometryModule.cs"
                                                            csharp2cuda_temp_251 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_248) = csharp2cuda_temp_251);
                                                    }
                                                    else
#line 775 "GeometryModule.cs"
                                                    {
#line 776 "GeometryModule.cs"
                                                        int csharp2cuda_temp_253 = (second)->count;
#line 776 "GeometryModule.cs"
                                                        float preceding = (scratch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_253), right)];
#line 777 "GeometryModule.cs"
                                                        int csharp2cuda_temp_254 = (second)->count;
#line 777 "GeometryModule.cs"
                                                        float candidate = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_254), right), 1)];
#line 778 "GeometryModule.cs"
#line 778 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_255 = &(preceding);
#line 778 "GeometryModule.cs"
                                                        float csharp2cuda_temp_256;
#line 778 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 778 "GeometryModule.cs"
                                                            csharp2cuda_temp_256 = preceding;
                                                        }
                                                        else
                                                        {
#line 778 "GeometryModule.cs"
                                                            csharp2cuda_temp_256 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_255) = csharp2cuda_temp_256);
#line 779 "GeometryModule.cs"
#line 779 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_257 = &(candidate);
#line 779 "GeometryModule.cs"
                                                        int csharp2cuda_temp_258 = (second)->count;
#line 779 "GeometryModule.cs"
                                                        float csharp2cuda_temp_259 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_258), right), 1)];
                                                        (*(csharp2cuda_temp_257) = csharp2cuda_temp_259);
#line 780 "GeometryModule.cs"
#line 780 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_260 = &(preceding);
#line 780 "GeometryModule.cs"
                                                        float csharp2cuda_temp_261;
#line 780 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 780 "GeometryModule.cs"
                                                            csharp2cuda_temp_261 = preceding;
                                                        }
                                                        else
                                                        {
#line 780 "GeometryModule.cs"
                                                            csharp2cuda_temp_261 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_260) = csharp2cuda_temp_261);
#line 781 "GeometryModule.cs"
#line 781 "GeometryModule.cs"
                                                        float* csharp2cuda_temp_262 = &((scratch)[target]);
#line 781 "GeometryModule.cs"
                                                        float csharp2cuda_temp_263;
#line 781 "GeometryModule.cs"
                                                        if (((preceding) > (distance)))
                                                        {
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_263 = preceding;
                                                        }
                                                        else
                                                        {
#line 781 "GeometryModule.cs"
                                                            csharp2cuda_temp_263 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_262) = csharp2cuda_temp_263);
                                                    }
                                                }
                                            }
                                        }
#line 760 "GeometryModule.cs"
                                        int* csharp2cuda_temp_239 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_239));
                                    }
                                }
                            }
#line 758 "GeometryModule.cs"
                            int* csharp2cuda_temp_237 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
                        }
                    }
#line 785 "GeometryModule.cs"
#line 785 "GeometryModule.cs"
                    float* csharp2cuda_temp_264 = &((output)->scalar_value);
#line 785 "GeometryModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 785 "GeometryModule.cs"
                    int csharp2cuda_temp_266 = (second)->count;
#line 785 "GeometryModule.cs"
                    float csharp2cuda_temp_267 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(csharp2cuda_temp_265, csharp2cuda_temp_266), 1)];
                    (*(csharp2cuda_temp_264) = csharp2cuda_temp_267);
#line 786 "GeometryModule.cs"
                    break;
                }
#line 788 "GeometryModule.cs"
            case 8:
#line 789 "GeometryModule.cs"
#line 789 "GeometryModule.cs"
                int csharp2cuda_temp_268 = (first)->count;
#line 789 "GeometryModule.cs"
                bool csharp2cuda_temp_269;
#line 789 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_268) <= (0))))
                {
#line 789 "GeometryModule.cs"
                    int csharp2cuda_temp_270 = (second)->count;
#line 789 "GeometryModule.cs"
                    csharp2cuda_temp_269 = ((csharp2cuda_temp_270) <= (0));
                }
                else
                {
#line 789 "GeometryModule.cs"
                    csharp2cuda_temp_269 = true;
                }
                if (csharp2cuda_temp_269)
                {
#line 790 "GeometryModule.cs"
#line 790 "GeometryModule.cs"
                    int* csharp2cuda_temp_271 = &((output)->valid);
                    (*(csharp2cuda_temp_271) = 0);
                }
                else
                {
#line 792 "GeometryModule.cs"
#line 792 "GeometryModule.cs"
                    float* csharp2cuda_temp_272 = &((output)->scalar_value);
#line 792 "GeometryModule.cs"
                    float csharp2cuda_temp_273 = mathblocks_geometry_distance(a, 0, b, 0);
                    (*(csharp2cuda_temp_272) = csharp2cuda_temp_273);
                }
#line 793 "GeometryModule.cs"
                break;
#line 794 "GeometryModule.cs"
            case 9:
#line 795 "GeometryModule.cs"
#line 795 "GeometryModule.cs"
                int csharp2cuda_temp_274 = (first)->count;
#line 795 "GeometryModule.cs"
                bool csharp2cuda_temp_275;
#line 795 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_274) <= (0))))
                {
#line 795 "GeometryModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 795 "GeometryModule.cs"
                    int csharp2cuda_temp_277 = (second)->count;
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_275 = ((csharp2cuda_temp_276) != (csharp2cuda_temp_277));
                }
                else
                {
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_275 = true;
                }
#line 795 "GeometryModule.cs"
                bool csharp2cuda_temp_278;
#line 795 "GeometryModule.cs"
                if (!(csharp2cuda_temp_275))
                {
#line 796 "GeometryModule.cs"
                    int csharp2cuda_temp_279 = (first)->count;
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_278 = (!(mathblocks_probability_distribution(a, csharp2cuda_temp_279)));
                }
                else
                {
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_278 = true;
                }
#line 795 "GeometryModule.cs"
                bool csharp2cuda_temp_280;
#line 795 "GeometryModule.cs"
                if (!(csharp2cuda_temp_278))
                {
#line 797 "GeometryModule.cs"
                    int csharp2cuda_temp_281 = (second)->count;
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_280 = (!(mathblocks_probability_distribution(b, csharp2cuda_temp_281)));
                }
                else
                {
#line 795 "GeometryModule.cs"
                    csharp2cuda_temp_280 = true;
                }
                if (csharp2cuda_temp_280)
#line 798 "GeometryModule.cs"
                {
#line 799 "GeometryModule.cs"
#line 799 "GeometryModule.cs"
                    int* csharp2cuda_temp_282 = &((output)->valid);
                    (*(csharp2cuda_temp_282) = 0);
#line 800 "GeometryModule.cs"
                    break;
                }
#line 802 "GeometryModule.cs"
                {
#line 803 "GeometryModule.cs"
                    float affinity = 0.0f;
#line 804 "GeometryModule.cs"
                    {
#line 804 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 804 "GeometryModule.cs"
                            int csharp2cuda_temp_284 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_284))))
                                break;
#line 805 "GeometryModule.cs"
#line 805 "GeometryModule.cs"
                            float* csharp2cuda_temp_285 = &(affinity);
#line 805 "GeometryModule.cs"
                            float csharp2cuda_temp_286 = *(csharp2cuda_temp_285);
#line 805 "GeometryModule.cs"
                            float csharp2cuda_temp_287 = (a)[index];
#line 805 "GeometryModule.cs"
                            float csharp2cuda_temp_288 = (b)[index];
                            (*(csharp2cuda_temp_285) = __fadd_rn(csharp2cuda_temp_286, mathblocks_square_root(__fmul_rn(csharp2cuda_temp_287, csharp2cuda_temp_288))));
#line 804 "GeometryModule.cs"
                            int* csharp2cuda_temp_283 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_283));
                        }
                    }
#line 806 "GeometryModule.cs"
#line 806 "GeometryModule.cs"
                    float* csharp2cuda_temp_289 = &(affinity);
#line 806 "GeometryModule.cs"
                    float csharp2cuda_temp_290;
#line 806 "GeometryModule.cs"
                    if (((affinity) < ((-(1.0f)))))
                    {
#line 806 "GeometryModule.cs"
                        csharp2cuda_temp_290 = (-(1.0f));
                    }
                    else
                    {
#line 806 "GeometryModule.cs"
                        float csharp2cuda_temp_291;
#line 806 "GeometryModule.cs"
                        if (((affinity) > (1.0f)))
                        {
#line 806 "GeometryModule.cs"
                            csharp2cuda_temp_291 = 1.0f;
                        }
                        else
                        {
#line 806 "GeometryModule.cs"
                            csharp2cuda_temp_291 = affinity;
                        }
#line 806 "GeometryModule.cs"
                        csharp2cuda_temp_290 = csharp2cuda_temp_291;
                    }
                    (*(csharp2cuda_temp_289) = csharp2cuda_temp_290);
#line 807 "GeometryModule.cs"
#line 807 "GeometryModule.cs"
                    float* csharp2cuda_temp_292 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_292) = __fmul_rn(2.0f, mathblocks_arc_cosine(affinity)));
#line 808 "GeometryModule.cs"
                    break;
                }
#line 810 "GeometryModule.cs"
            case 10:
#line 811 "GeometryModule.cs"
#line 811 "GeometryModule.cs"
                int csharp2cuda_temp_293 = (first)->count;
                if (((csharp2cuda_temp_293) < (2)))
#line 812 "GeometryModule.cs"
                {
#line 813 "GeometryModule.cs"
#line 813 "GeometryModule.cs"
                    int* csharp2cuda_temp_294 = &((output)->valid);
                    (*(csharp2cuda_temp_294) = 0);
#line 814 "GeometryModule.cs"
                    break;
                }
#line 816 "GeometryModule.cs"
                {
#line 817 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_295 = (output)->data_pointer;
#line 817 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_295));
#line 818 "GeometryModule.cs"
                    int edge_count = 0;
#line 819 "GeometryModule.cs"
                    {
#line 819 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 819 "GeometryModule.cs"
                            int csharp2cuda_temp_297 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_297))))
                                break;
#line 820 "GeometryModule.cs"
                            {
#line 821 "GeometryModule.cs"
                                {
#line 821 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
#line 821 "GeometryModule.cs"
                                        int csharp2cuda_temp_299 = (first)->count;
                                        if (!(((right) < (csharp2cuda_temp_299))))
                                            break;
#line 822 "GeometryModule.cs"
                                        {
#line 823 "GeometryModule.cs"
                                            float csharp2cuda_temp_300 = (a)[csharp2cuda_i32_mul(2, left)];
#line 823 "GeometryModule.cs"
                                            float csharp2cuda_temp_301 = (a)[csharp2cuda_i32_mul(2, right)];
#line 823 "GeometryModule.cs"
                                            float center_x = __fdiv_rn(__fadd_rn(csharp2cuda_temp_300, csharp2cuda_temp_301), 2.0f);
#line 824 "GeometryModule.cs"
                                            float csharp2cuda_temp_302 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 824 "GeometryModule.cs"
                                            float csharp2cuda_temp_303 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 824 "GeometryModule.cs"
                                            float center_y = __fdiv_rn(__fadd_rn(csharp2cuda_temp_302, csharp2cuda_temp_303), 2.0f);
#line 825 "GeometryModule.cs"
                                            float csharp2cuda_temp_304 = mathblocks_geometry_distance(a, left, a, right);
#line 825 "GeometryModule.cs"
                                            float radius = __fdiv_rn(csharp2cuda_temp_304, 2.0f);
#line 826 "GeometryModule.cs"
                                            bool empty = true;
#line 827 "GeometryModule.cs"
                                            {
#line 827 "GeometryModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
#line 827 "GeometryModule.cs"
                                                    int csharp2cuda_temp_306 = (first)->count;
                                                    if (!(((index) < (csharp2cuda_temp_306))))
                                                        break;
#line 828 "GeometryModule.cs"
                                                    {
#line 829 "GeometryModule.cs"
#line 829 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_307;
#line 829 "GeometryModule.cs"
                                                        if (((index) != (left)))
                                                        {
#line 829 "GeometryModule.cs"
                                                            csharp2cuda_temp_307 = ((index) != (right));
                                                        }
                                                        else
                                                        {
#line 829 "GeometryModule.cs"
                                                            csharp2cuda_temp_307 = false;
                                                        }
#line 829 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_308;
#line 829 "GeometryModule.cs"
                                                        if (csharp2cuda_temp_307)
                                                        {
#line 831 "GeometryModule.cs"
                                                            float csharp2cuda_temp_309 = (a)[csharp2cuda_i32_mul(2, index)];
#line 831 "GeometryModule.cs"
                                                            float csharp2cuda_temp_310 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 829 "GeometryModule.cs"
                                                            csharp2cuda_temp_308 = ((mathblocks_geometry_distance_coordinates(csharp2cuda_temp_309, csharp2cuda_temp_310, center_x, center_y)) < (radius));
                                                        }
                                                        else
                                                        {
#line 829 "GeometryModule.cs"
                                                            csharp2cuda_temp_308 = false;
                                                        }
                                                        if (csharp2cuda_temp_308)
#line 832 "GeometryModule.cs"
                                                        {
#line 833 "GeometryModule.cs"
#line 833 "GeometryModule.cs"
                                                            bool* csharp2cuda_temp_311 = &(empty);
                                                            (*(csharp2cuda_temp_311) = false);
#line 834 "GeometryModule.cs"
                                                            break;
                                                        }
                                                    }
#line 827 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_305 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_305));
                                                }
                                            }
#line 837 "GeometryModule.cs"
                                            if ((!(empty)))
                                            {
#line 838 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_24;
                                            }
#line 839 "GeometryModule.cs"
#line 839 "GeometryModule.cs"
                                            bool csharp2cuda_temp_312 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_312)))
#line 840 "GeometryModule.cs"
                                            {
#line 841 "GeometryModule.cs"
#line 841 "GeometryModule.cs"
                                                int* csharp2cuda_temp_313 = &((output)->count);
#line 841 "GeometryModule.cs"
                                                int csharp2cuda_temp_314 = (output)->capacity;
#line 841 "GeometryModule.cs"
                                                int csharp2cuda_temp_315;
#line 841 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_314) == (2147483647)))
                                                {
#line 841 "GeometryModule.cs"
                                                    csharp2cuda_temp_315 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 843 "GeometryModule.cs"
                                                    int csharp2cuda_temp_316 = (output)->capacity;
#line 841 "GeometryModule.cs"
                                                    csharp2cuda_temp_315 = csharp2cuda_i32_add(csharp2cuda_temp_316, 1);
                                                }
                                                (*(csharp2cuda_temp_313) = csharp2cuda_temp_315);
#line 844 "GeometryModule.cs"
#line 844 "GeometryModule.cs"
                                                int* csharp2cuda_temp_317 = &((output)->valid);
                                                (*(csharp2cuda_temp_317) = 0);
#line 845 "GeometryModule.cs"
                                                break;
                                            }
#line 847 "GeometryModule.cs"
#line 847 "GeometryModule.cs"
                                            int* csharp2cuda_temp_318 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_318) = left);
#line 848 "GeometryModule.cs"
#line 848 "GeometryModule.cs"
                                            int* csharp2cuda_temp_319 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_319) = right);
#line 849 "GeometryModule.cs"
#line 849 "GeometryModule.cs"
                                            float* csharp2cuda_temp_320 = &(((edges)[edge_count]).weight);
                                            (*(csharp2cuda_temp_320) = __fmul_rn(2.0f, radius));
#line 850 "GeometryModule.cs"
#line 850 "GeometryModule.cs"
                                            float csharp2cuda_temp_321 = ((edges)[edge_count]).weight;
                                            if ((!(isfinite(csharp2cuda_temp_321))))
                                            {
#line 850 "GeometryModule.cs"
#line 850 "GeometryModule.cs"
                                                int* csharp2cuda_temp_322 = &((output)->valid);
                                                (*(csharp2cuda_temp_322) = 0);
                                            }
#line 851 "GeometryModule.cs"
#line 851 "GeometryModule.cs"
                                            int* csharp2cuda_temp_323 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_323));
                                        }
                                        csharp2cuda_for_continue_24:
#line 821 "GeometryModule.cs"
                                        int* csharp2cuda_temp_298 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_298));
                                    }
                                }
                            }
#line 819 "GeometryModule.cs"
                            int* csharp2cuda_temp_296 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_296));
                        }
                    }
#line 854 "GeometryModule.cs"
#line 854 "GeometryModule.cs"
                    int* csharp2cuda_temp_324 = &((output)->rows);
#line 854 "GeometryModule.cs"
                    int csharp2cuda_temp_325 = (first)->count;
                    (*(csharp2cuda_temp_324) = csharp2cuda_temp_325);
#line 855 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 856 "GeometryModule.cs"
#line 856 "GeometryModule.cs"
                        int* csharp2cuda_temp_326 = &((output)->count);
                        (*(csharp2cuda_temp_326) = edge_count);
                    }
#line 857 "GeometryModule.cs"
                    break;
                }
#line 859 "GeometryModule.cs"
            case 11:
#line 860 "GeometryModule.cs"
#line 860 "GeometryModule.cs"
                int csharp2cuda_temp_327 = (first)->count;
#line 860 "GeometryModule.cs"
                bool csharp2cuda_temp_328;
#line 860 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_327) <= (0))))
                {
#line 860 "GeometryModule.cs"
                    int csharp2cuda_temp_329 = (second)->count;
#line 860 "GeometryModule.cs"
                    csharp2cuda_temp_328 = ((csharp2cuda_temp_329) != (1));
                }
                else
                {
#line 860 "GeometryModule.cs"
                    csharp2cuda_temp_328 = true;
                }
                if (csharp2cuda_temp_328)
#line 861 "GeometryModule.cs"
                {
#line 862 "GeometryModule.cs"
#line 862 "GeometryModule.cs"
                    int* csharp2cuda_temp_330 = &((output)->valid);
                    (*(csharp2cuda_temp_330) = 0);
#line 863 "GeometryModule.cs"
                    break;
                }
#line 865 "GeometryModule.cs"
                {
#line 866 "GeometryModule.cs"
                    float point_x = (b)[0];
#line 867 "GeometryModule.cs"
                    float point_y = (b)[1];
#line 868 "GeometryModule.cs"
                    int coincident = 0;
#line 869 "GeometryModule.cs"
                    int vector_count = 0;
#line 870 "GeometryModule.cs"
                    {
#line 870 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 870 "GeometryModule.cs"
                            int csharp2cuda_temp_332 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_332))))
                                break;
#line 871 "GeometryModule.cs"
                            {
#line 872 "GeometryModule.cs"
                                float csharp2cuda_temp_333 = (a)[csharp2cuda_i32_mul(2, index)];
#line 872 "GeometryModule.cs"
                                float x = __fsub_rn(csharp2cuda_temp_333, point_x);
#line 873 "GeometryModule.cs"
                                float csharp2cuda_temp_334 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 873 "GeometryModule.cs"
                                float y = __fsub_rn(csharp2cuda_temp_334, point_y);
#line 874 "GeometryModule.cs"
#line 874 "GeometryModule.cs"
                                bool csharp2cuda_temp_335;
#line 874 "GeometryModule.cs"
                                if (((x) == (0.0f)))
                                {
#line 874 "GeometryModule.cs"
                                    csharp2cuda_temp_335 = ((y) == (0.0f));
                                }
                                else
                                {
#line 874 "GeometryModule.cs"
                                    csharp2cuda_temp_335 = false;
                                }
                                if (csharp2cuda_temp_335)
                                {
#line 875 "GeometryModule.cs"
#line 875 "GeometryModule.cs"
                                    int* csharp2cuda_temp_336 = &(coincident);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
                                }
                                else
                                {
#line 877 "GeometryModule.cs"
#line 877 "GeometryModule.cs"
                                    int* csharp2cuda_temp_337 = &(vector_count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_337));
                                }
                            }
#line 870 "GeometryModule.cs"
                            int* csharp2cuda_temp_331 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_331));
                        }
                    }
#line 879 "GeometryModule.cs"
                    if (((vector_count) == (0)))
#line 880 "GeometryModule.cs"
                    {
#line 881 "GeometryModule.cs"
#line 881 "GeometryModule.cs"
                        float* csharp2cuda_temp_338 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_338) = 1.0f);
#line 882 "GeometryModule.cs"
                        break;
                    }
#line 884 "GeometryModule.cs"
                    int maximum = 0;
#line 885 "GeometryModule.cs"
                    {
#line 885 "GeometryModule.cs"
                        int pivot = 0;
                        while (true)
                        {
#line 885 "GeometryModule.cs"
                            int csharp2cuda_temp_340 = (first)->count;
                            if (!(((pivot) < (csharp2cuda_temp_340))))
                                break;
#line 886 "GeometryModule.cs"
                            {
#line 887 "GeometryModule.cs"
                                float csharp2cuda_temp_341 = (a)[csharp2cuda_i32_mul(2, pivot)];
#line 887 "GeometryModule.cs"
                                float pivot_x = __fsub_rn(csharp2cuda_temp_341, point_x);
#line 888 "GeometryModule.cs"
                                float csharp2cuda_temp_342 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, pivot), 1)];
#line 888 "GeometryModule.cs"
                                float pivot_y = __fsub_rn(csharp2cuda_temp_342, point_y);
#line 889 "GeometryModule.cs"
#line 889 "GeometryModule.cs"
                                bool csharp2cuda_temp_343;
#line 889 "GeometryModule.cs"
                                if (((pivot_x) == (0.0f)))
                                {
#line 889 "GeometryModule.cs"
                                    csharp2cuda_temp_343 = ((pivot_y) == (0.0f));
                                }
                                else
                                {
#line 889 "GeometryModule.cs"
                                    csharp2cuda_temp_343 = false;
                                }
                                if (csharp2cuda_temp_343)
                                {
#line 890 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_28;
                                }
#line 891 "GeometryModule.cs"
                                int count = 0;
#line 892 "GeometryModule.cs"
                                {
#line 892 "GeometryModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 892 "GeometryModule.cs"
                                        int csharp2cuda_temp_345 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_345))))
                                            break;
#line 893 "GeometryModule.cs"
                                        {
#line 894 "GeometryModule.cs"
                                            float csharp2cuda_temp_346 = (a)[csharp2cuda_i32_mul(2, index)];
#line 894 "GeometryModule.cs"
                                            float x = __fsub_rn(csharp2cuda_temp_346, point_x);
#line 895 "GeometryModule.cs"
                                            float csharp2cuda_temp_347 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 895 "GeometryModule.cs"
                                            float y = __fsub_rn(csharp2cuda_temp_347, point_y);
#line 896 "GeometryModule.cs"
#line 896 "GeometryModule.cs"
                                            bool csharp2cuda_temp_348;
#line 896 "GeometryModule.cs"
                                            if (((x) == (0.0f)))
                                            {
#line 896 "GeometryModule.cs"
                                                csharp2cuda_temp_348 = ((y) == (0.0f));
                                            }
                                            else
                                            {
#line 896 "GeometryModule.cs"
                                                csharp2cuda_temp_348 = false;
                                            }
                                            if (csharp2cuda_temp_348)
                                            {
#line 897 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_27;
                                            }
#line 898 "GeometryModule.cs"
                                            float cross = __fsub_rn(__fmul_rn(pivot_x, y), __fmul_rn(pivot_y, x));
#line 899 "GeometryModule.cs"
                                            float dot = __fadd_rn(__fmul_rn(pivot_x, x), __fmul_rn(pivot_y, y));
#line 901 "GeometryModule.cs"
#line 901 "GeometryModule.cs"
                                            bool csharp2cuda_temp_349;
#line 901 "GeometryModule.cs"
                                            if (!(isnan(cross)))
                                            {
#line 901 "GeometryModule.cs"
                                                csharp2cuda_temp_349 = isnan(dot);
                                            }
                                            else
                                            {
#line 901 "GeometryModule.cs"
                                                csharp2cuda_temp_349 = true;
                                            }
                                            if (csharp2cuda_temp_349)
                                            {
#line 902 "GeometryModule.cs"
#line 902 "GeometryModule.cs"
                                                int* csharp2cuda_temp_350 = &((output)->valid);
                                                (*(csharp2cuda_temp_350) = 0);
                                            }
#line 903 "GeometryModule.cs"
#line 903 "GeometryModule.cs"
                                            bool csharp2cuda_temp_351;
#line 903 "GeometryModule.cs"
                                            if (!(((cross) > (0.0f))))
                                            {
#line 903 "GeometryModule.cs"
                                                bool csharp2cuda_temp_352;
#line 903 "GeometryModule.cs"
                                                if (((cross) == (0.0f)))
                                                {
#line 903 "GeometryModule.cs"
                                                    csharp2cuda_temp_352 = ((dot) > (0.0f));
                                                }
                                                else
                                                {
#line 903 "GeometryModule.cs"
                                                    csharp2cuda_temp_352 = false;
                                                }
#line 903 "GeometryModule.cs"
                                                csharp2cuda_temp_351 = csharp2cuda_temp_352;
                                            }
                                            else
                                            {
#line 903 "GeometryModule.cs"
                                                csharp2cuda_temp_351 = true;
                                            }
                                            if (csharp2cuda_temp_351)
                                            {
#line 904 "GeometryModule.cs"
#line 904 "GeometryModule.cs"
                                                int* csharp2cuda_temp_353 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_353));
                                            }
                                        }
                                        csharp2cuda_for_continue_27:
#line 892 "GeometryModule.cs"
                                        int* csharp2cuda_temp_344 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_344));
                                    }
                                }
#line 906 "GeometryModule.cs"
#line 906 "GeometryModule.cs"
                                int* csharp2cuda_temp_354 = &(maximum);
#line 906 "GeometryModule.cs"
                                int csharp2cuda_temp_355;
#line 906 "GeometryModule.cs"
                                if (((maximum) > (count)))
                                {
#line 906 "GeometryModule.cs"
                                    csharp2cuda_temp_355 = maximum;
                                }
                                else
                                {
#line 906 "GeometryModule.cs"
                                    csharp2cuda_temp_355 = count;
                                }
                                (*(csharp2cuda_temp_354) = csharp2cuda_temp_355);
                            }
                            csharp2cuda_for_continue_28:
#line 885 "GeometryModule.cs"
                            int* csharp2cuda_temp_339 = &(pivot);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_339));
                        }
                    }
#line 908 "GeometryModule.cs"
#line 908 "GeometryModule.cs"
                    float* csharp2cuda_temp_356 = &((output)->scalar_value);
#line 909 "GeometryModule.cs"
                    int csharp2cuda_temp_357 = (first)->count;
#line 908 "GeometryModule.cs"
                    float csharp2cuda_temp_358 = __fdiv_rn(((float)(csharp2cuda_i32_sub(csharp2cuda_i32_add(coincident, vector_count), maximum))), ((float)(csharp2cuda_temp_357)));
                    (*(csharp2cuda_temp_356) = csharp2cuda_temp_358);
#line 910 "GeometryModule.cs"
                    break;
                }
#line 912 "GeometryModule.cs"
            case 12:
#line 913 "GeometryModule.cs"
#line 913 "GeometryModule.cs"
                int csharp2cuda_temp_359 = (first)->count;
#line 913 "GeometryModule.cs"
                bool csharp2cuda_temp_360;
#line 913 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_359) <= (0))))
                {
#line 913 "GeometryModule.cs"
                    int csharp2cuda_temp_361 = (second)->count;
#line 913 "GeometryModule.cs"
                    csharp2cuda_temp_360 = ((csharp2cuda_temp_361) <= (0));
                }
                else
                {
#line 913 "GeometryModule.cs"
                    csharp2cuda_temp_360 = true;
                }
                if (csharp2cuda_temp_360)
#line 914 "GeometryModule.cs"
                {
#line 915 "GeometryModule.cs"
#line 915 "GeometryModule.cs"
                    int* csharp2cuda_temp_362 = &((output)->valid);
                    (*(csharp2cuda_temp_362) = 0);
#line 916 "GeometryModule.cs"
                    break;
                }
#line 918 "GeometryModule.cs"
                {
#line 919 "GeometryModule.cs"
                    float directed_left = 0.0f;
#line 920 "GeometryModule.cs"
                    {
#line 920 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 920 "GeometryModule.cs"
                            int csharp2cuda_temp_364 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_364))))
                                break;
#line 921 "GeometryModule.cs"
                            {
#line 922 "GeometryModule.cs"
                                float minimum = mathblocks_positive_infinity();
#line 923 "GeometryModule.cs"
                                {
#line 923 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 923 "GeometryModule.cs"
                                        int csharp2cuda_temp_366 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_366))))
                                            break;
#line 924 "GeometryModule.cs"
                                        {
#line 925 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(a, left, b, right);
#line 926 "GeometryModule.cs"
#line 926 "GeometryModule.cs"
                                            float* csharp2cuda_temp_367 = &(minimum);
#line 926 "GeometryModule.cs"
                                            float csharp2cuda_temp_368;
#line 926 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 926 "GeometryModule.cs"
                                                csharp2cuda_temp_368 = minimum;
                                            }
                                            else
                                            {
#line 926 "GeometryModule.cs"
                                                csharp2cuda_temp_368 = distance;
                                            }
                                            (*(csharp2cuda_temp_367) = csharp2cuda_temp_368);
                                        }
#line 923 "GeometryModule.cs"
                                        int* csharp2cuda_temp_365 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_365));
                                    }
                                }
#line 928 "GeometryModule.cs"
#line 928 "GeometryModule.cs"
                                float* csharp2cuda_temp_369 = &(directed_left);
#line 928 "GeometryModule.cs"
                                float csharp2cuda_temp_370;
#line 928 "GeometryModule.cs"
                                if (((directed_left) > (minimum)))
                                {
#line 928 "GeometryModule.cs"
                                    csharp2cuda_temp_370 = directed_left;
                                }
                                else
                                {
#line 928 "GeometryModule.cs"
                                    csharp2cuda_temp_370 = minimum;
                                }
                                (*(csharp2cuda_temp_369) = csharp2cuda_temp_370);
                            }
#line 920 "GeometryModule.cs"
                            int* csharp2cuda_temp_363 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
                        }
                    }
#line 930 "GeometryModule.cs"
                    float directed_right = 0.0f;
#line 931 "GeometryModule.cs"
                    {
#line 931 "GeometryModule.cs"
                        int right = 0;
                        while (true)
                        {
#line 931 "GeometryModule.cs"
                            int csharp2cuda_temp_372 = (second)->count;
                            if (!(((right) < (csharp2cuda_temp_372))))
                                break;
#line 932 "GeometryModule.cs"
                            {
#line 933 "GeometryModule.cs"
                                float minimum = mathblocks_positive_infinity();
#line 934 "GeometryModule.cs"
                                {
#line 934 "GeometryModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
#line 934 "GeometryModule.cs"
                                        int csharp2cuda_temp_374 = (first)->count;
                                        if (!(((left) < (csharp2cuda_temp_374))))
                                            break;
#line 935 "GeometryModule.cs"
                                        {
#line 936 "GeometryModule.cs"
                                            float distance = mathblocks_geometry_distance(b, right, a, left);
#line 937 "GeometryModule.cs"
#line 937 "GeometryModule.cs"
                                            float* csharp2cuda_temp_375 = &(minimum);
#line 937 "GeometryModule.cs"
                                            float csharp2cuda_temp_376;
#line 937 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 937 "GeometryModule.cs"
                                                csharp2cuda_temp_376 = minimum;
                                            }
                                            else
                                            {
#line 937 "GeometryModule.cs"
                                                csharp2cuda_temp_376 = distance;
                                            }
                                            (*(csharp2cuda_temp_375) = csharp2cuda_temp_376);
                                        }
#line 934 "GeometryModule.cs"
                                        int* csharp2cuda_temp_373 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_373));
                                    }
                                }
#line 939 "GeometryModule.cs"
#line 939 "GeometryModule.cs"
                                float* csharp2cuda_temp_377 = &(directed_right);
#line 939 "GeometryModule.cs"
                                float csharp2cuda_temp_378;
#line 939 "GeometryModule.cs"
                                if (((directed_right) > (minimum)))
                                {
#line 939 "GeometryModule.cs"
                                    csharp2cuda_temp_378 = directed_right;
                                }
                                else
                                {
#line 939 "GeometryModule.cs"
                                    csharp2cuda_temp_378 = minimum;
                                }
                                (*(csharp2cuda_temp_377) = csharp2cuda_temp_378);
                            }
#line 931 "GeometryModule.cs"
                            int* csharp2cuda_temp_371 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_371));
                        }
                    }
#line 941 "GeometryModule.cs"
#line 941 "GeometryModule.cs"
                    float* csharp2cuda_temp_379 = &((output)->scalar_value);
#line 941 "GeometryModule.cs"
                    float csharp2cuda_temp_380;
#line 941 "GeometryModule.cs"
                    if (((directed_left) > (directed_right)))
                    {
#line 941 "GeometryModule.cs"
                        csharp2cuda_temp_380 = directed_left;
                    }
                    else
                    {
#line 941 "GeometryModule.cs"
                        csharp2cuda_temp_380 = directed_right;
                    }
                    (*(csharp2cuda_temp_379) = csharp2cuda_temp_380);
#line 944 "GeometryModule.cs"
                    break;
                }
#line 946 "GeometryModule.cs"
            case 13:
            case 14:
#line 948 "GeometryModule.cs"
#line 948 "GeometryModule.cs"
                int csharp2cuda_temp_381 = (first)->count;
                if (((csharp2cuda_temp_381) <= (0)))
#line 949 "GeometryModule.cs"
                {
#line 950 "GeometryModule.cs"
#line 950 "GeometryModule.cs"
                    int* csharp2cuda_temp_382 = &((output)->valid);
                    (*(csharp2cuda_temp_382) = 0);
#line 951 "GeometryModule.cs"
                    break;
                }
#line 953 "GeometryModule.cs"
                {
#line 954 "GeometryModule.cs"
                    float total = 0.0f;
#line 955 "GeometryModule.cs"
                    int csharp2cuda_temp_383;
#line 955 "GeometryModule.cs"
                    if (((opcode) == (13)))
                    {
#line 955 "GeometryModule.cs"
                        csharp2cuda_temp_383 = 1;
                    }
                    else
                    {
#line 955 "GeometryModule.cs"
                        csharp2cuda_temp_383 = 0;
                    }
#line 955 "GeometryModule.cs"
                    int start = csharp2cuda_temp_383;
#line 956 "GeometryModule.cs"
                    {
#line 956 "GeometryModule.cs"
                        int index = start;
                        while (true)
                        {
#line 956 "GeometryModule.cs"
                            int csharp2cuda_temp_385 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_385))))
                                break;
#line 957 "GeometryModule.cs"
                            {
#line 958 "GeometryModule.cs"
                                int csharp2cuda_temp_386;
#line 958 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 958 "GeometryModule.cs"
                                    csharp2cuda_temp_386 = csharp2cuda_i32_sub(index, 1);
                                }
                                else
                                {
#line 958 "GeometryModule.cs"
                                    csharp2cuda_temp_386 = index;
                                }
#line 958 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_386;
#line 959 "GeometryModule.cs"
                                int csharp2cuda_temp_387;
#line 959 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 959 "GeometryModule.cs"
                                    csharp2cuda_temp_387 = index;
                                }
                                else
                                {
#line 959 "GeometryModule.cs"
                                    int csharp2cuda_temp_388 = (first)->count;
#line 959 "GeometryModule.cs"
                                    csharp2cuda_temp_387 = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_388);
                                }
#line 959 "GeometryModule.cs"
                                int next = csharp2cuda_temp_387;
#line 960 "GeometryModule.cs"
#line 960 "GeometryModule.cs"
                                float* csharp2cuda_temp_389 = &(total);
#line 960 "GeometryModule.cs"
                                float csharp2cuda_temp_390 = *(csharp2cuda_temp_389);
#line 960 "GeometryModule.cs"
                                float csharp2cuda_temp_391 = mathblocks_geometry_distance(a, previous, a, next);
                                (*(csharp2cuda_temp_389) = __fadd_rn(csharp2cuda_temp_390, csharp2cuda_temp_391));
                            }
#line 956 "GeometryModule.cs"
                            int* csharp2cuda_temp_384 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_384));
                        }
                    }
#line 962 "GeometryModule.cs"
#line 962 "GeometryModule.cs"
                    float* csharp2cuda_temp_392 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_392) = total);
#line 963 "GeometryModule.cs"
                    break;
                }
#line 965 "GeometryModule.cs"
            case 15:
#line 966 "GeometryModule.cs"
#line 966 "GeometryModule.cs"
                int csharp2cuda_temp_393 = (first)->count;
#line 966 "GeometryModule.cs"
                bool csharp2cuda_temp_394;
#line 966 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_393) != (1))))
                {
#line 966 "GeometryModule.cs"
                    int csharp2cuda_temp_395 = (second)->count;
#line 966 "GeometryModule.cs"
                    csharp2cuda_temp_394 = ((csharp2cuda_temp_395) != (2));
                }
                else
                {
#line 966 "GeometryModule.cs"
                    csharp2cuda_temp_394 = true;
                }
                if (csharp2cuda_temp_394)
#line 967 "GeometryModule.cs"
                {
#line 968 "GeometryModule.cs"
#line 968 "GeometryModule.cs"
                    int* csharp2cuda_temp_396 = &((output)->valid);
                    (*(csharp2cuda_temp_396) = 0);
#line 969 "GeometryModule.cs"
                    break;
                }
#line 971 "GeometryModule.cs"
#line 971 "GeometryModule.cs"
                float* csharp2cuda_temp_397 = &((output)->scalar_value);
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_398 = (a)[0];
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_399 = (a)[1];
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_400 = (b)[0];
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_401 = (b)[1];
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_402 = (b)[2];
#line 972 "GeometryModule.cs"
                float csharp2cuda_temp_403 = (b)[3];
                (*(csharp2cuda_temp_397) = mathblocks_geometry_point_to_segment(csharp2cuda_temp_398, csharp2cuda_temp_399, csharp2cuda_temp_400, csharp2cuda_temp_401, csharp2cuda_temp_402, csharp2cuda_temp_403));
#line 973 "GeometryModule.cs"
                break;
#line 974 "GeometryModule.cs"
            case 16:
            case 17:
#line 976 "GeometryModule.cs"
#line 976 "GeometryModule.cs"
                int csharp2cuda_temp_404 = (first)->count;
                if (((csharp2cuda_temp_404) <= (0)))
#line 977 "GeometryModule.cs"
                {
#line 978 "GeometryModule.cs"
#line 978 "GeometryModule.cs"
                    int* csharp2cuda_temp_405 = &((output)->valid);
                    (*(csharp2cuda_temp_405) = 0);
#line 979 "GeometryModule.cs"
                    break;
                }
#line 981 "GeometryModule.cs"
                {
#line 982 "GeometryModule.cs"
                    float twice_area = 0.0f;
#line 983 "GeometryModule.cs"
                    {
#line 983 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 983 "GeometryModule.cs"
                            int csharp2cuda_temp_407 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_407))))
                                break;
#line 984 "GeometryModule.cs"
                            {
#line 985 "GeometryModule.cs"
                                int csharp2cuda_temp_408 = (first)->count;
#line 985 "GeometryModule.cs"
                                int next = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_408);
#line 986 "GeometryModule.cs"
#line 986 "GeometryModule.cs"
                                float* csharp2cuda_temp_409 = &(twice_area);
#line 986 "GeometryModule.cs"
                                float csharp2cuda_temp_410 = *(csharp2cuda_temp_409);
#line 986 "GeometryModule.cs"
                                float csharp2cuda_temp_411 = (a)[csharp2cuda_i32_mul(2, index)];
#line 986 "GeometryModule.cs"
                                float csharp2cuda_temp_412 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, next), 1)];
#line 987 "GeometryModule.cs"
                                float csharp2cuda_temp_413 = (a)[csharp2cuda_i32_mul(2, next)];
#line 987 "GeometryModule.cs"
                                float csharp2cuda_temp_414 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                (*(csharp2cuda_temp_409) = __fadd_rn(csharp2cuda_temp_410, __fsub_rn(__fmul_rn(csharp2cuda_temp_411, csharp2cuda_temp_412), __fmul_rn(csharp2cuda_temp_413, csharp2cuda_temp_414))));
                            }
#line 983 "GeometryModule.cs"
                            int* csharp2cuda_temp_406 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_406));
                        }
                    }
#line 989 "GeometryModule.cs"
#line 989 "GeometryModule.cs"
                    float* csharp2cuda_temp_415 = &((output)->scalar_value);
#line 989 "GeometryModule.cs"
                    float csharp2cuda_temp_416;
#line 989 "GeometryModule.cs"
                    if (((opcode) == (16)))
                    {
#line 989 "GeometryModule.cs"
                        float csharp2cuda_temp_417 = __fdiv_rn(twice_area, 2.0f);
#line 989 "GeometryModule.cs"
                        csharp2cuda_temp_416 = fabsf(csharp2cuda_temp_417);
                    }
                    else
                    {
#line 989 "GeometryModule.cs"
                        csharp2cuda_temp_416 = __fdiv_rn(twice_area, 2.0f);
                    }
                    (*(csharp2cuda_temp_415) = csharp2cuda_temp_416);
#line 990 "GeometryModule.cs"
                    break;
                }
#line 992 "GeometryModule.cs"
            case 18:
#line 993 "GeometryModule.cs"
#line 993 "GeometryModule.cs"
                int csharp2cuda_temp_418 = (first)->count;
#line 993 "GeometryModule.cs"
                bool csharp2cuda_temp_419;
#line 993 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_418) < (3))))
                {
#line 993 "GeometryModule.cs"
                    int csharp2cuda_temp_420 = (second)->count;
#line 993 "GeometryModule.cs"
                    csharp2cuda_temp_419 = ((csharp2cuda_temp_420) != (1));
                }
                else
                {
#line 993 "GeometryModule.cs"
                    csharp2cuda_temp_419 = true;
                }
                if (csharp2cuda_temp_419)
#line 994 "GeometryModule.cs"
                {
#line 995 "GeometryModule.cs"
#line 995 "GeometryModule.cs"
                    int* csharp2cuda_temp_421 = &((output)->valid);
                    (*(csharp2cuda_temp_421) = 0);
#line 996 "GeometryModule.cs"
                    break;
                }
#line 998 "GeometryModule.cs"
                {
#line 999 "GeometryModule.cs"
                    int containing = 0;
#line 1000 "GeometryModule.cs"
                    int total = 0;
#line 1001 "GeometryModule.cs"
                    float csharp2cuda_temp_422_storage[3];
                    float* coordinates = csharp2cuda_temp_422_storage;
#line 1002 "GeometryModule.cs"
                    {
#line 1002 "GeometryModule.cs"
                        int one = 0;
                        while (true)
                        {
#line 1002 "GeometryModule.cs"
                            int csharp2cuda_temp_424 = (first)->count;
                            if (!(((one) < (csharp2cuda_temp_424))))
                                break;
#line 1003 "GeometryModule.cs"
                            {
#line 1003 "GeometryModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
#line 1003 "GeometryModule.cs"
                                    int csharp2cuda_temp_426 = (first)->count;
                                    if (!(((two) < (csharp2cuda_temp_426))))
                                        break;
#line 1004 "GeometryModule.cs"
                                    {
#line 1004 "GeometryModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
#line 1004 "GeometryModule.cs"
                                            int csharp2cuda_temp_428 = (first)->count;
                                            if (!(((three) < (csharp2cuda_temp_428))))
                                                break;
#line 1005 "GeometryModule.cs"
                                            {
#line 1006 "GeometryModule.cs"
#line 1006 "GeometryModule.cs"
                                                int* csharp2cuda_temp_429 = &(total);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_429));
#line 1008 "GeometryModule.cs"
#line 1009 "GeometryModule.cs"
                                                float csharp2cuda_temp_430 = (a)[csharp2cuda_i32_mul(2, one)];
#line 1009 "GeometryModule.cs"
                                                float csharp2cuda_temp_431 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 1010 "GeometryModule.cs"
                                                float csharp2cuda_temp_432 = (a)[csharp2cuda_i32_mul(2, two)];
#line 1010 "GeometryModule.cs"
                                                float csharp2cuda_temp_433 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 1011 "GeometryModule.cs"
                                                float csharp2cuda_temp_434 = (a)[csharp2cuda_i32_mul(2, three)];
#line 1011 "GeometryModule.cs"
                                                float csharp2cuda_temp_435 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                if (((mathblocks_geometry_barycentric_denominator(csharp2cuda_temp_430, csharp2cuda_temp_431, csharp2cuda_temp_432, csharp2cuda_temp_433, csharp2cuda_temp_434, csharp2cuda_temp_435)) == (0.0f)))
                                                {
#line 1012 "GeometryModule.cs"
                                                    goto csharp2cuda_for_continue_35;
                                                }
#line 1013 "GeometryModule.cs"
#line 1014 "GeometryModule.cs"
                                                float csharp2cuda_temp_436 = (b)[0];
#line 1014 "GeometryModule.cs"
                                                float csharp2cuda_temp_437 = (b)[1];
#line 1015 "GeometryModule.cs"
                                                float csharp2cuda_temp_438 = (a)[csharp2cuda_i32_mul(2, one)];
#line 1015 "GeometryModule.cs"
                                                float csharp2cuda_temp_439 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 1016 "GeometryModule.cs"
                                                float csharp2cuda_temp_440 = (a)[csharp2cuda_i32_mul(2, two)];
#line 1016 "GeometryModule.cs"
                                                float csharp2cuda_temp_441 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 1017 "GeometryModule.cs"
                                                float csharp2cuda_temp_442 = (a)[csharp2cuda_i32_mul(2, three)];
#line 1017 "GeometryModule.cs"
                                                float csharp2cuda_temp_443 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                mathblocks_geometry_barycentric(csharp2cuda_temp_436, csharp2cuda_temp_437, csharp2cuda_temp_438, csharp2cuda_temp_439, csharp2cuda_temp_440, csharp2cuda_temp_441, csharp2cuda_temp_442, csharp2cuda_temp_443, coordinates);
#line 1019 "GeometryModule.cs"
#line 1019 "GeometryModule.cs"
                                                float csharp2cuda_temp_444 = (coordinates)[0];
#line 1019 "GeometryModule.cs"
                                                bool csharp2cuda_temp_445;
#line 1019 "GeometryModule.cs"
                                                if (!((!(isfinite(csharp2cuda_temp_444)))))
                                                {
#line 1019 "GeometryModule.cs"
                                                    float csharp2cuda_temp_446 = (coordinates)[1];
#line 1019 "GeometryModule.cs"
                                                    csharp2cuda_temp_445 = (!(isfinite(csharp2cuda_temp_446)));
                                                }
                                                else
                                                {
#line 1019 "GeometryModule.cs"
                                                    csharp2cuda_temp_445 = true;
                                                }
#line 1019 "GeometryModule.cs"
                                                bool csharp2cuda_temp_447;
#line 1019 "GeometryModule.cs"
                                                if (!(csharp2cuda_temp_445))
                                                {
#line 1020 "GeometryModule.cs"
                                                    float csharp2cuda_temp_448 = (coordinates)[2];
#line 1019 "GeometryModule.cs"
                                                    csharp2cuda_temp_447 = (!(isfinite(csharp2cuda_temp_448)));
                                                }
                                                else
                                                {
#line 1019 "GeometryModule.cs"
                                                    csharp2cuda_temp_447 = true;
                                                }
                                                if (csharp2cuda_temp_447)
                                                {
#line 1021 "GeometryModule.cs"
#line 1021 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_449 = &((output)->valid);
                                                    (*(csharp2cuda_temp_449) = 0);
                                                }
#line 1022 "GeometryModule.cs"
#line 1022 "GeometryModule.cs"
                                                float csharp2cuda_temp_450 = (coordinates)[0];
#line 1022 "GeometryModule.cs"
                                                bool csharp2cuda_temp_451;
#line 1022 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_450) >= (0.0f)))
                                                {
#line 1022 "GeometryModule.cs"
                                                    float csharp2cuda_temp_452 = (coordinates)[0];
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_451 = ((csharp2cuda_temp_452) <= (1.0f));
                                                }
                                                else
                                                {
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_451 = false;
                                                }
#line 1022 "GeometryModule.cs"
                                                bool csharp2cuda_temp_453;
#line 1022 "GeometryModule.cs"
                                                if (csharp2cuda_temp_451)
                                                {
#line 1023 "GeometryModule.cs"
                                                    float csharp2cuda_temp_454 = (coordinates)[1];
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_453 = ((csharp2cuda_temp_454) >= (0.0f));
                                                }
                                                else
                                                {
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_453 = false;
                                                }
#line 1022 "GeometryModule.cs"
                                                bool csharp2cuda_temp_455;
#line 1022 "GeometryModule.cs"
                                                if (csharp2cuda_temp_453)
                                                {
#line 1023 "GeometryModule.cs"
                                                    float csharp2cuda_temp_456 = (coordinates)[1];
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_455 = ((csharp2cuda_temp_456) <= (1.0f));
                                                }
                                                else
                                                {
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_455 = false;
                                                }
#line 1022 "GeometryModule.cs"
                                                bool csharp2cuda_temp_457;
#line 1022 "GeometryModule.cs"
                                                if (csharp2cuda_temp_455)
                                                {
#line 1024 "GeometryModule.cs"
                                                    float csharp2cuda_temp_458 = (coordinates)[2];
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_457 = ((csharp2cuda_temp_458) >= (0.0f));
                                                }
                                                else
                                                {
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_457 = false;
                                                }
#line 1022 "GeometryModule.cs"
                                                bool csharp2cuda_temp_459;
#line 1022 "GeometryModule.cs"
                                                if (csharp2cuda_temp_457)
                                                {
#line 1024 "GeometryModule.cs"
                                                    float csharp2cuda_temp_460 = (coordinates)[2];
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_459 = ((csharp2cuda_temp_460) <= (1.0f));
                                                }
                                                else
                                                {
#line 1022 "GeometryModule.cs"
                                                    csharp2cuda_temp_459 = false;
                                                }
                                                if (csharp2cuda_temp_459)
#line 1025 "GeometryModule.cs"
                                                {
#line 1026 "GeometryModule.cs"
#line 1026 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_461 = &(containing);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_461));
                                                }
                                            }
                                            csharp2cuda_for_continue_35:
#line 1004 "GeometryModule.cs"
                                            int* csharp2cuda_temp_427 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_427));
                                        }
                                    }
#line 1003 "GeometryModule.cs"
                                    int* csharp2cuda_temp_425 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_425));
                                }
                            }
#line 1002 "GeometryModule.cs"
                            int* csharp2cuda_temp_423 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_423));
                        }
                    }
#line 1029 "GeometryModule.cs"
#line 1029 "GeometryModule.cs"
                    float* csharp2cuda_temp_462 = &((output)->scalar_value);
#line 1029 "GeometryModule.cs"
                    float csharp2cuda_temp_463 = __fdiv_rn(((float)(containing)), ((float)(total)));
                    (*(csharp2cuda_temp_462) = csharp2cuda_temp_463);
#line 1030 "GeometryModule.cs"
                    break;
                }
#line 1032 "GeometryModule.cs"
            case 19:
#line 1033 "GeometryModule.cs"
#line 1033 "GeometryModule.cs"
                int* csharp2cuda_temp_464 = &((output)->rows);
#line 1033 "GeometryModule.cs"
                int csharp2cuda_temp_465 = (first)->rows;
                (*(csharp2cuda_temp_464) = csharp2cuda_temp_465);
#line 1034 "GeometryModule.cs"
#line 1034 "GeometryModule.cs"
                int* csharp2cuda_temp_466 = &((output)->count);
#line 1034 "GeometryModule.cs"
                int csharp2cuda_temp_467 = (first)->rows;
                (*(csharp2cuda_temp_466) = csharp2cuda_temp_467);
#line 1035 "GeometryModule.cs"
#line 1035 "GeometryModule.cs"
                int csharp2cuda_temp_468 = (first)->columns;
#line 1035 "GeometryModule.cs"
                bool csharp2cuda_temp_469;
#line 1035 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_468) != (2))))
                {
#line 1035 "GeometryModule.cs"
                    int csharp2cuda_temp_470 = (first)->rows;
#line 1035 "GeometryModule.cs"
                    bool csharp2cuda_temp_471 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_470)));
#line 1035 "GeometryModule.cs"
                    csharp2cuda_temp_469 = (!(csharp2cuda_temp_471));
                }
                else
                {
#line 1035 "GeometryModule.cs"
                    csharp2cuda_temp_469 = true;
                }
                if (csharp2cuda_temp_469)
#line 1036 "GeometryModule.cs"
                {
#line 1037 "GeometryModule.cs"
#line 1037 "GeometryModule.cs"
                    int* csharp2cuda_temp_472 = &((output)->valid);
                    (*(csharp2cuda_temp_472) = 0);
#line 1038 "GeometryModule.cs"
                    break;
                }
#line 1040 "GeometryModule.cs"
                {
#line 1040 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1040 "GeometryModule.cs"
                        int csharp2cuda_temp_474 = (first)->rows;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_474, 2)))))
                            break;
#line 1041 "GeometryModule.cs"
#line 1041 "GeometryModule.cs"
                        float* csharp2cuda_temp_475 = &((result)[index]);
#line 1041 "GeometryModule.cs"
                        float csharp2cuda_temp_476 = (a)[index];
                        (*(csharp2cuda_temp_475) = csharp2cuda_temp_476);
#line 1040 "GeometryModule.cs"
                        int* csharp2cuda_temp_473 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_473));
                    }
                }
#line 1042 "GeometryModule.cs"
                break;
#line 1043 "GeometryModule.cs"
            case 20:
#line 1044 "GeometryModule.cs"
#line 1044 "GeometryModule.cs"
                int csharp2cuda_temp_477 = (first)->count;
#line 1044 "GeometryModule.cs"
                bool csharp2cuda_temp_478 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_477, 2);
                if ((!(csharp2cuda_temp_478)))
                {
#line 1045 "GeometryModule.cs"
                    break;
                }
#line 1046 "GeometryModule.cs"
#line 1046 "GeometryModule.cs"
                int csharp2cuda_temp_479 = (first)->count;
                if (((csharp2cuda_temp_479) <= (0)))
#line 1047 "GeometryModule.cs"
                {
#line 1048 "GeometryModule.cs"
#line 1048 "GeometryModule.cs"
                    int* csharp2cuda_temp_480 = &((output)->valid);
                    (*(csharp2cuda_temp_480) = 0);
#line 1049 "GeometryModule.cs"
                    break;
                }
#line 1051 "GeometryModule.cs"
                {
#line 1051 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1051 "GeometryModule.cs"
                        int csharp2cuda_temp_482 = (first)->count;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_482, 2)))))
                            break;
#line 1052 "GeometryModule.cs"
#line 1052 "GeometryModule.cs"
                        float* csharp2cuda_temp_483 = &((result)[index]);
#line 1052 "GeometryModule.cs"
                        float csharp2cuda_temp_484 = (a)[index];
                        (*(csharp2cuda_temp_483) = csharp2cuda_temp_484);
#line 1051 "GeometryModule.cs"
                        int* csharp2cuda_temp_481 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_481));
                    }
                }
#line 1053 "GeometryModule.cs"
                break;
#line 1054 "GeometryModule.cs"
            case 21:
#line 1055 "GeometryModule.cs"
#line 1055 "GeometryModule.cs"
                int csharp2cuda_temp_485 = (first)->count;
#line 1055 "GeometryModule.cs"
                bool csharp2cuda_temp_486;
#line 1055 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_485) <= (0))))
                {
#line 1055 "GeometryModule.cs"
                    csharp2cuda_temp_486 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1055 "GeometryModule.cs"
                    csharp2cuda_temp_486 = true;
                }
                if (csharp2cuda_temp_486)
#line 1056 "GeometryModule.cs"
                {
#line 1057 "GeometryModule.cs"
#line 1057 "GeometryModule.cs"
                    int* csharp2cuda_temp_487 = &((output)->valid);
                    (*(csharp2cuda_temp_487) = 0);
#line 1058 "GeometryModule.cs"
                    break;
                }
#line 1060 "GeometryModule.cs"
#line 1060 "GeometryModule.cs"
                int csharp2cuda_temp_488 = (first)->count;
                if (((csharp2cuda_temp_488) == (1)))
#line 1061 "GeometryModule.cs"
                {
#line 1062 "GeometryModule.cs"
#line 1062 "GeometryModule.cs"
                    bool csharp2cuda_temp_489 = mathblocks_sequence_set_vector_shape(output, 0);
                    if ((!(csharp2cuda_temp_489)))
                    {
#line 1063 "GeometryModule.cs"
                        break;
                    }
#line 1064 "GeometryModule.cs"
                    break;
                }
#line 1066 "GeometryModule.cs"
                {
#line 1067 "GeometryModule.cs"
                    int vertex_count = (first)->count;
#line 1069 "GeometryModule.cs"
#line 1069 "GeometryModule.cs"
                    bool csharp2cuda_temp_490 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(vertex_count, 1));
                    if ((!(csharp2cuda_temp_490)))
                    {
#line 1070 "GeometryModule.cs"
                        break;
                    }
#line 1071 "GeometryModule.cs"
                    int edge_capacity = csharp2cuda_i32_div(csharp2cuda_i32_mul(vertex_count, csharp2cuda_i32_sub(vertex_count, 1)), 2);
#line 1072 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(scratch));
#line 1073 "GeometryModule.cs"
                    int edge_count = 0;
#line 1074 "GeometryModule.cs"
                    {
#line 1074 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (vertex_count))))
                                break;
#line 1075 "GeometryModule.cs"
                            {
#line 1075 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (vertex_count))))
                                        break;
#line 1076 "GeometryModule.cs"
                                    {
#line 1077 "GeometryModule.cs"
#line 1077 "GeometryModule.cs"
                                        int* csharp2cuda_temp_493 = &(((edges)[edge_count]).from);
                                        (*(csharp2cuda_temp_493) = left);
#line 1078 "GeometryModule.cs"
#line 1078 "GeometryModule.cs"
                                        int* csharp2cuda_temp_494 = &(((edges)[edge_count]).to);
                                        (*(csharp2cuda_temp_494) = right);
#line 1079 "GeometryModule.cs"
#line 1079 "GeometryModule.cs"
                                        float* csharp2cuda_temp_495 = &(((edges)[edge_count]).weight);
#line 1079 "GeometryModule.cs"
                                        float csharp2cuda_temp_496 = mathblocks_geometry_distance(a, left, a, right);
                                        (*(csharp2cuda_temp_495) = csharp2cuda_temp_496);
#line 1080 "GeometryModule.cs"
#line 1080 "GeometryModule.cs"
                                        int* csharp2cuda_temp_497 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_497));
                                    }
#line 1075 "GeometryModule.cs"
                                    int* csharp2cuda_temp_492 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_492));
                                }
                            }
#line 1074 "GeometryModule.cs"
                            int* csharp2cuda_temp_491 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_491));
                        }
                    }
#line 1082 "GeometryModule.cs"
                    mathblocks_geometry_sort_edges(edges, csharp2cuda_pointer_add(edges, edge_capacity), edge_count);
#line 1083 "GeometryModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(edges, csharp2cuda_i32_mul(2, edge_capacity))));
#line 1084 "GeometryModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 1085 "GeometryModule.cs"
                    {
#line 1085 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 1086 "GeometryModule.cs"
                            {
#line 1087 "GeometryModule.cs"
#line 1087 "GeometryModule.cs"
                                int* csharp2cuda_temp_499 = &((parent)[index]);
                                (*(csharp2cuda_temp_499) = index);
#line 1088 "GeometryModule.cs"
#line 1088 "GeometryModule.cs"
                                unsigned char* csharp2cuda_temp_500 = &((rank)[index]);
                                (*(csharp2cuda_temp_500) = ((unsigned char)(0)));
                            }
#line 1085 "GeometryModule.cs"
                            int* csharp2cuda_temp_498 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_498));
                        }
                    }
#line 1090 "GeometryModule.cs"
                    int selected = 0;
#line 1091 "GeometryModule.cs"
                    {
#line 1091 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1091 "GeometryModule.cs"
                            bool csharp2cuda_temp_502;
#line 1091 "GeometryModule.cs"
                            if (((index) < (edge_count)))
                            {
#line 1091 "GeometryModule.cs"
                                csharp2cuda_temp_502 = ((selected) < (csharp2cuda_i32_sub(vertex_count, 1)));
                            }
                            else
                            {
#line 1091 "GeometryModule.cs"
                                csharp2cuda_temp_502 = false;
                            }
                            if (!(csharp2cuda_temp_502))
                                break;
#line 1092 "GeometryModule.cs"
                            {
#line 1093 "GeometryModule.cs"
                                int csharp2cuda_temp_503 = ((edges)[index]).from;
#line 1093 "GeometryModule.cs"
                                int left = mathblocks_geometry_find(parent, csharp2cuda_temp_503);
#line 1094 "GeometryModule.cs"
                                int csharp2cuda_temp_504 = ((edges)[index]).to;
#line 1094 "GeometryModule.cs"
                                int right = mathblocks_geometry_find(parent, csharp2cuda_temp_504);
#line 1095 "GeometryModule.cs"
                                if (((left) == (right)))
                                {
#line 1096 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_43;
                                }
#line 1097 "GeometryModule.cs"
#line 1097 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_505 = (rank)[left];
#line 1097 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_506 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_505))) < (((int)(csharp2cuda_temp_506)))))
                                {
#line 1098 "GeometryModule.cs"
#line 1098 "GeometryModule.cs"
                                    int* csharp2cuda_temp_507 = &((parent)[left]);
                                    (*(csharp2cuda_temp_507) = right);
                                }
                                else
                                {
#line 1099 "GeometryModule.cs"
#line 1099 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_508 = (rank)[left];
#line 1099 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_509 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_508))) > (((int)(csharp2cuda_temp_509)))))
                                    {
#line 1100 "GeometryModule.cs"
#line 1100 "GeometryModule.cs"
                                        int* csharp2cuda_temp_510 = &((parent)[right]);
                                        (*(csharp2cuda_temp_510) = left);
                                    }
                                    else
#line 1102 "GeometryModule.cs"
                                    {
#line 1103 "GeometryModule.cs"
#line 1103 "GeometryModule.cs"
                                        int* csharp2cuda_temp_511 = &((parent)[right]);
                                        (*(csharp2cuda_temp_511) = left);
#line 1104 "GeometryModule.cs"
#line 1104 "GeometryModule.cs"
                                        unsigned char* csharp2cuda_temp_512 = &((rank)[left]);
                                        (*(csharp2cuda_temp_512))++;
                                    }
                                }
#line 1106 "GeometryModule.cs"
#line 1106 "GeometryModule.cs"
                                int* csharp2cuda_temp_513 = &(selected);
#line 1106 "GeometryModule.cs"
                                int csharp2cuda_temp_514 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_513));
#line 1106 "GeometryModule.cs"
                                float* csharp2cuda_temp_515 = &((result)[csharp2cuda_temp_514]);
#line 1106 "GeometryModule.cs"
                                float csharp2cuda_temp_516 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_515) = csharp2cuda_temp_516);
                            }
                            csharp2cuda_for_continue_43:
#line 1091 "GeometryModule.cs"
                            int* csharp2cuda_temp_501 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_501));
                        }
                    }
#line 1108 "GeometryModule.cs"
                    {
#line 1108 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (selected))))
                                break;
#line 1109 "GeometryModule.cs"
#line 1109 "GeometryModule.cs"
                            float csharp2cuda_temp_518 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_518))))
                            {
#line 1109 "GeometryModule.cs"
#line 1109 "GeometryModule.cs"
                                int* csharp2cuda_temp_519 = &((output)->valid);
                                (*(csharp2cuda_temp_519) = 0);
                            }
#line 1108 "GeometryModule.cs"
                            int* csharp2cuda_temp_517 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_517));
                        }
                    }
#line 1110 "GeometryModule.cs"
                    break;
                }
        }
#line 1113 "GeometryModule.cs"
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_520 = (output)->valid;
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_521;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_520)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_521 = ((opcode) != (0));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_521 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_522;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_521)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_522 = ((opcode) != (1));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_522 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_523;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_522)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_523 = ((opcode) != (3));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_523 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_524;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_523)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_524 = ((opcode) != (4));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_524 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_525;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_524)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_525 = ((opcode) != (5));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_525 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_526;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_525)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_526 = ((opcode) != (10));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_526 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_527;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_526)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_527 = ((opcode) != (19));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_527 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_528;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_527)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_528 = ((opcode) != (20));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_528 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_529;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_528)
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_529 = ((opcode) != (21));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_529 = false;
        }
#line 1113 "GeometryModule.cs"
        bool csharp2cuda_temp_530;
#line 1113 "GeometryModule.cs"
        if (csharp2cuda_temp_529)
        {
#line 1116 "GeometryModule.cs"
            float csharp2cuda_temp_531 = (output)->scalar_value;
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_530 = (!(isfinite(csharp2cuda_temp_531)));
        }
        else
        {
#line 1113 "GeometryModule.cs"
            csharp2cuda_temp_530 = false;
        }
        if (csharp2cuda_temp_530)
#line 1117 "GeometryModule.cs"
        {
#line 1118 "GeometryModule.cs"
#line 1118 "GeometryModule.cs"
            int* csharp2cuda_temp_532 = &((output)->valid);
            (*(csharp2cuda_temp_532) = 0);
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

#line 372 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right)
#line 376 "GeometryModule.cs"
{
#line 377 "GeometryModule.cs"
#line 377 "GeometryModule.cs"
    float csharp2cuda_temp_0 = (*(left)).weight;
#line 377 "GeometryModule.cs"
    float csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 378 "GeometryModule.cs"
        return true;
    }
#line 379 "GeometryModule.cs"
#line 379 "GeometryModule.cs"
    float csharp2cuda_temp_2 = (*(right)).weight;
#line 379 "GeometryModule.cs"
    float csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 380 "GeometryModule.cs"
        return false;
    }
#line 381 "GeometryModule.cs"
#line 381 "GeometryModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 381 "GeometryModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 382 "GeometryModule.cs"
        return true;
    }
#line 383 "GeometryModule.cs"
#line 383 "GeometryModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 383 "GeometryModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 384 "GeometryModule.cs"
        return false;
    }
#line 385 "GeometryModule.cs"
#line 385 "GeometryModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 385 "GeometryModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 361 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value)
#line 363 "GeometryModule.cs"
{
#line 364 "GeometryModule.cs"
    while (true)
    {
#line 364 "GeometryModule.cs"
        int csharp2cuda_temp_0 = (parent)[value];
        if (!(((csharp2cuda_temp_0) != (value))))
            break;
#line 365 "GeometryModule.cs"
        {
#line 366 "GeometryModule.cs"
#line 366 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[value]);
#line 366 "GeometryModule.cs"
            int csharp2cuda_temp_2 = (parent)[value];
#line 366 "GeometryModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 367 "GeometryModule.cs"
#line 367 "GeometryModule.cs"
            int* csharp2cuda_temp_4 = &(value);
#line 367 "GeometryModule.cs"
            int csharp2cuda_temp_5 = (parent)[value];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 369 "GeometryModule.cs"
    return value;
}

#line 272 "GeometryModule.cs"
__device__ void mathblocks_geometry_index_order(
    const float* points,
    int count,
    int* order,
    int* buffer)
#line 278 "GeometryModule.cs"
{
#line 279 "GeometryModule.cs"
    {
#line 279 "GeometryModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 280 "GeometryModule.cs"
#line 280 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 279 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 281 "GeometryModule.cs"
    int* source = order;
#line 282 "GeometryModule.cs"
    int* target = buffer;
#line 283 "GeometryModule.cs"
    {
#line 283 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 284 "GeometryModule.cs"
            {
#line 285 "GeometryModule.cs"
                {
#line 285 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 286 "GeometryModule.cs"
                        {
#line 287 "GeometryModule.cs"
                            int csharp2cuda_temp_6;
#line 287 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 287 "GeometryModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 287 "GeometryModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 287 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 288 "GeometryModule.cs"
                            int csharp2cuda_temp_7;
#line 288 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 288 "GeometryModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 288 "GeometryModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 288 "GeometryModule.cs"
                            int end = csharp2cuda_temp_7;
#line 289 "GeometryModule.cs"
                            int left = start;
#line 290 "GeometryModule.cs"
                            int right = middle;
#line 291 "GeometryModule.cs"
                            int position = start;
#line 292 "GeometryModule.cs"
                            while (true)
                            {
#line 292 "GeometryModule.cs"
                                bool csharp2cuda_temp_8;
#line 292 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 292 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 292 "GeometryModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 293 "GeometryModule.cs"
                                {
#line 294 "GeometryModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 294 "GeometryModule.cs"
                                    int csharp2cuda_temp_10 = (source)[left];
#line 294 "GeometryModule.cs"
                                    bool take_right = mathblocks_geometry_point_less(points, csharp2cuda_temp_9, csharp2cuda_temp_10);
#line 295 "GeometryModule.cs"
#line 295 "GeometryModule.cs"
                                    int* csharp2cuda_temp_11 = &(position);
#line 295 "GeometryModule.cs"
                                    int csharp2cuda_temp_12 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 295 "GeometryModule.cs"
                                    int* csharp2cuda_temp_13 = &((target)[csharp2cuda_temp_12]);
#line 295 "GeometryModule.cs"
                                    int csharp2cuda_temp_14;
#line 295 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 295 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(right);
#line 295 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 295 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_16];
                                    }
                                    else
                                    {
#line 295 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 295 "GeometryModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 295 "GeometryModule.cs"
                                        csharp2cuda_temp_14 = (source)[csharp2cuda_temp_18];
                                    }
                                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                                }
                            }
#line 297 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 298 "GeometryModule.cs"
#line 298 "GeometryModule.cs"
                                int* csharp2cuda_temp_19 = &(position);
#line 298 "GeometryModule.cs"
                                int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 298 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &((target)[csharp2cuda_temp_20]);
#line 298 "GeometryModule.cs"
                                int* csharp2cuda_temp_22 = &(left);
#line 298 "GeometryModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 298 "GeometryModule.cs"
                                int csharp2cuda_temp_24 = (source)[csharp2cuda_temp_23];
                                (*(csharp2cuda_temp_21) = csharp2cuda_temp_24);
                            }
#line 299 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 300 "GeometryModule.cs"
#line 300 "GeometryModule.cs"
                                int* csharp2cuda_temp_25 = &(position);
#line 300 "GeometryModule.cs"
                                int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 300 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &((target)[csharp2cuda_temp_26]);
#line 300 "GeometryModule.cs"
                                int* csharp2cuda_temp_28 = &(right);
#line 300 "GeometryModule.cs"
                                int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 300 "GeometryModule.cs"
                                int csharp2cuda_temp_30 = (source)[csharp2cuda_temp_29];
                                (*(csharp2cuda_temp_27) = csharp2cuda_temp_30);
                            }
                        }
#line 285 "GeometryModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 285 "GeometryModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 302 "GeometryModule.cs"
                int* sorted = target;
#line 303 "GeometryModule.cs"
#line 303 "GeometryModule.cs"
                int** csharp2cuda_temp_31 = &(target);
                (*(csharp2cuda_temp_31) = source);
#line 304 "GeometryModule.cs"
#line 304 "GeometryModule.cs"
                int** csharp2cuda_temp_32 = &(source);
                (*(csharp2cuda_temp_32) = sorted);
            }
#line 283 "GeometryModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 283 "GeometryModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 306 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 307 "GeometryModule.cs"
        {
#line 307 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 308 "GeometryModule.cs"
#line 308 "GeometryModule.cs"
                int* csharp2cuda_temp_34 = &((order)[index]);
#line 308 "GeometryModule.cs"
                int csharp2cuda_temp_35 = (source)[index];
                (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
#line 307 "GeometryModule.cs"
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

#line 250 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const float* points,
    int left,
    int right)
#line 255 "GeometryModule.cs"
{
#line 256 "GeometryModule.cs"
    float left_x = (points)[csharp2cuda_i32_mul(2, left)];
#line 257 "GeometryModule.cs"
    float right_x = (points)[csharp2cuda_i32_mul(2, right)];
#line 258 "GeometryModule.cs"
    if (((left_x) < (right_x)))
    {
#line 259 "GeometryModule.cs"
        return true;
    }
#line 260 "GeometryModule.cs"
    if (((right_x) < (left_x)))
    {
#line 261 "GeometryModule.cs"
        return false;
    }
#line 262 "GeometryModule.cs"
    float left_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 263 "GeometryModule.cs"
    float right_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 264 "GeometryModule.cs"
    if (((left_y) < (right_y)))
    {
#line 265 "GeometryModule.cs"
        return true;
    }
#line 266 "GeometryModule.cs"
    if (((right_y) < (left_y)))
    {
#line 267 "GeometryModule.cs"
        return false;
    }
#line 268 "GeometryModule.cs"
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

#line 390 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_edges(MathBlockGeometryEdge* edges, MathBlockGeometryEdge* buffer, int count)
#line 392 "GeometryModule.cs"
{
#line 393 "GeometryModule.cs"
    MathBlockGeometryEdge* source = edges;
#line 394 "GeometryModule.cs"
    MathBlockGeometryEdge* target = buffer;
#line 395 "GeometryModule.cs"
    {
#line 395 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 396 "GeometryModule.cs"
            {
#line 397 "GeometryModule.cs"
                {
#line 397 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 398 "GeometryModule.cs"
                        {
#line 399 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 399 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 399 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 399 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 399 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 400 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 400 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 400 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 400 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 400 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 401 "GeometryModule.cs"
                            int left = start;
#line 402 "GeometryModule.cs"
                            int right = middle;
#line 403 "GeometryModule.cs"
                            int position = start;
#line 404 "GeometryModule.cs"
                            while (true)
                            {
#line 404 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 404 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 404 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 404 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 405 "GeometryModule.cs"
                                {
#line 406 "GeometryModule.cs"
#line 406 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 406 "GeometryModule.cs"
                                    MathBlockGeometryEdge* csharp2cuda_temp_8 = &((source)[left]);
                                    if (mathblocks_geometry_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
                                    {
#line 407 "GeometryModule.cs"
#line 407 "GeometryModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 407 "GeometryModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 407 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 407 "GeometryModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 407 "GeometryModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 407 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 409 "GeometryModule.cs"
#line 409 "GeometryModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 409 "GeometryModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 409 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 409 "GeometryModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 409 "GeometryModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 409 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 411 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 412 "GeometryModule.cs"
#line 412 "GeometryModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 412 "GeometryModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 412 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 412 "GeometryModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 412 "GeometryModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 412 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 413 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 414 "GeometryModule.cs"
#line 414 "GeometryModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 414 "GeometryModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 414 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 414 "GeometryModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 414 "GeometryModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 414 "GeometryModule.cs"
                                MathBlockGeometryEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 397 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 397 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 416 "GeometryModule.cs"
                MathBlockGeometryEdge* sorted = target;
#line 417 "GeometryModule.cs"
#line 417 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 418 "GeometryModule.cs"
#line 418 "GeometryModule.cs"
                MathBlockGeometryEdge** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 395 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 395 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 420 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
    {
#line 421 "GeometryModule.cs"
        {
#line 421 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 422 "GeometryModule.cs"
#line 422 "GeometryModule.cs"
                MathBlockGeometryEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 422 "GeometryModule.cs"
                MathBlockGeometryEdge csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 421 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 314 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_points(float* points, float* buffer, int count)
#line 316 "GeometryModule.cs"
{
#line 317 "GeometryModule.cs"
    float* source = points;
#line 318 "GeometryModule.cs"
    float* target = buffer;
#line 319 "GeometryModule.cs"
    {
#line 319 "GeometryModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 320 "GeometryModule.cs"
            {
#line 321 "GeometryModule.cs"
                {
#line 321 "GeometryModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 322 "GeometryModule.cs"
                        {
#line 323 "GeometryModule.cs"
                            int csharp2cuda_temp_4;
#line 323 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 323 "GeometryModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 323 "GeometryModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 323 "GeometryModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 324 "GeometryModule.cs"
                            int csharp2cuda_temp_5;
#line 324 "GeometryModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 324 "GeometryModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 324 "GeometryModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 324 "GeometryModule.cs"
                            int end = csharp2cuda_temp_5;
#line 325 "GeometryModule.cs"
                            int left = start;
#line 326 "GeometryModule.cs"
                            int right = middle;
#line 327 "GeometryModule.cs"
                            int position = start;
#line 328 "GeometryModule.cs"
                            while (true)
                            {
#line 328 "GeometryModule.cs"
                                bool csharp2cuda_temp_6;
#line 328 "GeometryModule.cs"
                                if (((left) < (middle)))
                                {
#line 328 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 328 "GeometryModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 329 "GeometryModule.cs"
                                {
#line 330 "GeometryModule.cs"
                                    float csharp2cuda_temp_7 = (source)[csharp2cuda_i32_mul(2, right)];
#line 330 "GeometryModule.cs"
                                    float csharp2cuda_temp_8 = (source)[csharp2cuda_i32_mul(2, left)];
#line 330 "GeometryModule.cs"
                                    bool csharp2cuda_temp_9;
#line 330 "GeometryModule.cs"
                                    if (!(((csharp2cuda_temp_7) < (csharp2cuda_temp_8))))
                                    {
#line 331 "GeometryModule.cs"
                                        float csharp2cuda_temp_10 = (source)[csharp2cuda_i32_mul(2, right)];
#line 331 "GeometryModule.cs"
                                        float csharp2cuda_temp_11 = (source)[csharp2cuda_i32_mul(2, left)];
#line 331 "GeometryModule.cs"
                                        bool csharp2cuda_temp_12;
#line 331 "GeometryModule.cs"
                                        if (((csharp2cuda_temp_10) == (csharp2cuda_temp_11)))
                                        {
#line 331 "GeometryModule.cs"
                                            float csharp2cuda_temp_13 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 331 "GeometryModule.cs"
                                            float csharp2cuda_temp_14 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 331 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = ((csharp2cuda_temp_13) < (csharp2cuda_temp_14));
                                        }
                                        else
                                        {
#line 331 "GeometryModule.cs"
                                            csharp2cuda_temp_12 = false;
                                        }
#line 330 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = csharp2cuda_temp_12;
                                    }
                                    else
                                    {
#line 330 "GeometryModule.cs"
                                        csharp2cuda_temp_9 = true;
                                    }
#line 330 "GeometryModule.cs"
                                    bool take_right = csharp2cuda_temp_9;
#line 332 "GeometryModule.cs"
                                    int csharp2cuda_temp_15;
#line 332 "GeometryModule.cs"
                                    if (take_right)
                                    {
#line 332 "GeometryModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 332 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
                                    else
                                    {
#line 332 "GeometryModule.cs"
                                        int* csharp2cuda_temp_17 = &(left);
#line 332 "GeometryModule.cs"
                                        csharp2cuda_temp_15 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
                                    }
#line 332 "GeometryModule.cs"
                                    int from = csharp2cuda_temp_15;
#line 333 "GeometryModule.cs"
#line 333 "GeometryModule.cs"
                                    float* csharp2cuda_temp_18 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 333 "GeometryModule.cs"
                                    float csharp2cuda_temp_19 = (source)[csharp2cuda_i32_mul(2, from)];
                                    (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
#line 334 "GeometryModule.cs"
#line 334 "GeometryModule.cs"
                                    float* csharp2cuda_temp_20 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 334 "GeometryModule.cs"
                                    float csharp2cuda_temp_21 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, from), 1)];
                                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
#line 335 "GeometryModule.cs"
#line 335 "GeometryModule.cs"
                                    int* csharp2cuda_temp_22 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
                                }
                            }
#line 337 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 338 "GeometryModule.cs"
                                {
#line 339 "GeometryModule.cs"
#line 339 "GeometryModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 339 "GeometryModule.cs"
                                    float csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(2, left)];
                                    (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 340 "GeometryModule.cs"
#line 340 "GeometryModule.cs"
                                    float* csharp2cuda_temp_25 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 340 "GeometryModule.cs"
                                    float csharp2cuda_temp_26 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
                                    (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 341 "GeometryModule.cs"
#line 341 "GeometryModule.cs"
                                    int* csharp2cuda_temp_27 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 342 "GeometryModule.cs"
#line 342 "GeometryModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
#line 344 "GeometryModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 345 "GeometryModule.cs"
                                {
#line 346 "GeometryModule.cs"
#line 346 "GeometryModule.cs"
                                    float* csharp2cuda_temp_29 = &((target)[csharp2cuda_i32_mul(2, position)]);
#line 346 "GeometryModule.cs"
                                    float csharp2cuda_temp_30 = (source)[csharp2cuda_i32_mul(2, right)];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 347 "GeometryModule.cs"
#line 347 "GeometryModule.cs"
                                    float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
#line 347 "GeometryModule.cs"
                                    float csharp2cuda_temp_32 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
                                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 348 "GeometryModule.cs"
#line 348 "GeometryModule.cs"
                                    int* csharp2cuda_temp_33 = &(position);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 349 "GeometryModule.cs"
#line 349 "GeometryModule.cs"
                                    int* csharp2cuda_temp_34 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                                }
                            }
                        }
#line 321 "GeometryModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 321 "GeometryModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 352 "GeometryModule.cs"
                float* sorted = target;
#line 353 "GeometryModule.cs"
#line 353 "GeometryModule.cs"
                float** csharp2cuda_temp_35 = &(target);
                (*(csharp2cuda_temp_35) = source);
#line 354 "GeometryModule.cs"
#line 354 "GeometryModule.cs"
                float** csharp2cuda_temp_36 = &(source);
                (*(csharp2cuda_temp_36) = sorted);
            }
#line 319 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 319 "GeometryModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 356 "GeometryModule.cs"
    if (((((void*)(source))) != (((void*)(points)))))
    {
#line 357 "GeometryModule.cs"
        {
#line 357 "GeometryModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(2, count)))))
                    break;
#line 358 "GeometryModule.cs"
#line 358 "GeometryModule.cs"
                float* csharp2cuda_temp_38 = &((points)[index]);
#line 358 "GeometryModule.cs"
                float csharp2cuda_temp_39 = (source)[index];
                (*(csharp2cuda_temp_38) = csharp2cuda_temp_39);
#line 357 "GeometryModule.cs"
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
    float* radius_square,
    float* scale)
#line 208 "GeometryModule.cs"
{
#line 210 "GeometryModule.cs"
    float largest = 0.0f;
#line 211 "GeometryModule.cs"
    {
#line 211 "GeometryModule.cs"
        int point = 0;
        while (true)
        {
            if (!(((point) < (3))))
                break;
#line 212 "GeometryModule.cs"
            {
#line 213 "GeometryModule.cs"
                int csharp2cuda_temp_1;
#line 213 "GeometryModule.cs"
                if (((point) == (0)))
                {
#line 213 "GeometryModule.cs"
                    csharp2cuda_temp_1 = first;
                }
                else
                {
#line 213 "GeometryModule.cs"
                    int csharp2cuda_temp_2;
#line 213 "GeometryModule.cs"
                    if (((point) == (1)))
                    {
#line 213 "GeometryModule.cs"
                        csharp2cuda_temp_2 = second;
                    }
                    else
                    {
#line 213 "GeometryModule.cs"
                        csharp2cuda_temp_2 = third;
                    }
#line 213 "GeometryModule.cs"
                    csharp2cuda_temp_1 = csharp2cuda_temp_2;
                }
#line 213 "GeometryModule.cs"
                int vertex = csharp2cuda_temp_1;
#line 214 "GeometryModule.cs"
#line 214 "GeometryModule.cs"
                float* csharp2cuda_temp_3 = &(largest);
#line 214 "GeometryModule.cs"
                float csharp2cuda_temp_4 = (points)[csharp2cuda_i32_mul(2, vertex)];
#line 214 "GeometryModule.cs"
                float csharp2cuda_temp_5;
#line 214 "GeometryModule.cs"
                if (((fabsf(csharp2cuda_temp_4)) > (largest)))
                {
#line 214 "GeometryModule.cs"
                    float csharp2cuda_temp_6 = (points)[csharp2cuda_i32_mul(2, vertex)];
#line 214 "GeometryModule.cs"
                    csharp2cuda_temp_5 = fabsf(csharp2cuda_temp_6);
                }
                else
                {
#line 214 "GeometryModule.cs"
                    csharp2cuda_temp_5 = largest;
                }
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_5);
#line 215 "GeometryModule.cs"
#line 215 "GeometryModule.cs"
                float* csharp2cuda_temp_7 = &(largest);
#line 215 "GeometryModule.cs"
                float csharp2cuda_temp_8 = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, vertex), 1)];
#line 215 "GeometryModule.cs"
                float csharp2cuda_temp_9;
#line 215 "GeometryModule.cs"
                if (((fabsf(csharp2cuda_temp_8)) > (largest)))
                {
#line 215 "GeometryModule.cs"
                    float csharp2cuda_temp_10 = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, vertex), 1)];
#line 215 "GeometryModule.cs"
                    csharp2cuda_temp_9 = fabsf(csharp2cuda_temp_10);
                }
                else
                {
#line 215 "GeometryModule.cs"
                    csharp2cuda_temp_9 = largest;
                }
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_9);
            }
#line 211 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(point);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 217 "GeometryModule.cs"
    float factor = mathblocks_square_scale(largest, 16);
#line 218 "GeometryModule.cs"
#line 218 "GeometryModule.cs"
    float* csharp2cuda_temp_11 = scale;
    (*(csharp2cuda_temp_11) = factor);
#line 219 "GeometryModule.cs"
    float csharp2cuda_temp_12 = (points)[csharp2cuda_i32_mul(2, first)];
#line 219 "GeometryModule.cs"
    float first_x = __fmul_rn(csharp2cuda_temp_12, factor);
#line 220 "GeometryModule.cs"
    float csharp2cuda_temp_13 = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, first), 1)];
#line 220 "GeometryModule.cs"
    float first_y = __fmul_rn(csharp2cuda_temp_13, factor);
#line 221 "GeometryModule.cs"
    float csharp2cuda_temp_14 = (points)[csharp2cuda_i32_mul(2, second)];
#line 221 "GeometryModule.cs"
    float second_x = __fmul_rn(csharp2cuda_temp_14, factor);
#line 222 "GeometryModule.cs"
    float csharp2cuda_temp_15 = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, second), 1)];
#line 222 "GeometryModule.cs"
    float second_y = __fmul_rn(csharp2cuda_temp_15, factor);
#line 223 "GeometryModule.cs"
    float csharp2cuda_temp_16 = (points)[csharp2cuda_i32_mul(2, third)];
#line 223 "GeometryModule.cs"
    float third_x = __fmul_rn(csharp2cuda_temp_16, factor);
#line 224 "GeometryModule.cs"
    float csharp2cuda_temp_17 = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, third), 1)];
#line 224 "GeometryModule.cs"
    float third_y = __fmul_rn(csharp2cuda_temp_17, factor);
#line 225 "GeometryModule.cs"
    float denominator = __fmul_rn(2.0f, __fadd_rn(__fadd_rn(__fmul_rn(first_x, __fsub_rn(second_y, third_y)), __fmul_rn(second_x, __fsub_rn(third_y, first_y))), __fmul_rn(third_x, __fsub_rn(first_y, second_y))));
#line 228 "GeometryModule.cs"
    if (((denominator) == (0.0f)))
#line 229 "GeometryModule.cs"
    {
#line 230 "GeometryModule.cs"
#line 230 "GeometryModule.cs"
        float* csharp2cuda_temp_18 = center_x;
        (*(csharp2cuda_temp_18) = 0.0f);
#line 231 "GeometryModule.cs"
#line 231 "GeometryModule.cs"
        float* csharp2cuda_temp_19 = center_y;
        (*(csharp2cuda_temp_19) = 0.0f);
#line 232 "GeometryModule.cs"
#line 232 "GeometryModule.cs"
        float* csharp2cuda_temp_20 = radius_square;
        (*(csharp2cuda_temp_20) = 0.0f);
#line 233 "GeometryModule.cs"
        return false;
    }
#line 235 "GeometryModule.cs"
    float first_square = __fadd_rn(__fmul_rn(first_x, first_x), __fmul_rn(first_y, first_y));
#line 236 "GeometryModule.cs"
    float second_square = __fadd_rn(__fmul_rn(second_x, second_x), __fmul_rn(second_y, second_y));
#line 237 "GeometryModule.cs"
    float third_square = __fadd_rn(__fmul_rn(third_x, third_x), __fmul_rn(third_y, third_y));
#line 238 "GeometryModule.cs"
#line 238 "GeometryModule.cs"
    float* csharp2cuda_temp_21 = center_x;
#line 238 "GeometryModule.cs"
    float csharp2cuda_temp_22 = __fdiv_rn(__fadd_rn(__fadd_rn(__fmul_rn(first_square, __fsub_rn(second_y, third_y)), __fmul_rn(second_square, __fsub_rn(third_y, first_y))), __fmul_rn(third_square, __fsub_rn(first_y, second_y))), denominator);
    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 241 "GeometryModule.cs"
#line 241 "GeometryModule.cs"
    float* csharp2cuda_temp_23 = center_y;
#line 241 "GeometryModule.cs"
    float csharp2cuda_temp_24 = __fdiv_rn(__fadd_rn(__fadd_rn(__fmul_rn(first_square, __fsub_rn(third_x, second_x)), __fmul_rn(second_square, __fsub_rn(first_x, third_x))), __fmul_rn(third_square, __fsub_rn(second_x, first_x))), denominator);
    (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 244 "GeometryModule.cs"
    float csharp2cuda_temp_25 = *(center_x);
#line 244 "GeometryModule.cs"
    float x = __fsub_rn(first_x, csharp2cuda_temp_25);
#line 245 "GeometryModule.cs"
    float csharp2cuda_temp_26 = *(center_y);
#line 245 "GeometryModule.cs"
    float y = __fsub_rn(first_y, csharp2cuda_temp_26);
#line 246 "GeometryModule.cs"
#line 246 "GeometryModule.cs"
    float* csharp2cuda_temp_27 = radius_square;
    (*(csharp2cuda_temp_27) = __fadd_rn(__fmul_rn(x, x), __fmul_rn(y, y)));
#line 247 "GeometryModule.cs"
    return true;
}