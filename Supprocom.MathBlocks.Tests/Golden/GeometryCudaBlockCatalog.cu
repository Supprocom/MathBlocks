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

#line 40 "GeometryModule.cs"
struct MathBlockGeometryEdge
{
    int from;
    int to;
    double weight;
};

#line 110 "GeometryModule.cs"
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

#line 73 "GeometryModule.cs"
__device__ double mathblocks_geometry_cross(
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y);

#line 241 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 59 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance(
    const double* left,
    int left_index,
    const double* right,
    int right_index);

#line 47 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance_coordinates(
    double left_x,
    double left_y,
    double right_x,
    double right_y);

#line 225 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right);

#line 214 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value);

#line 174 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const double* points,
    int left,
    int right);

#line 86 "GeometryModule.cs"
__device__ double mathblocks_geometry_point_to_segment(
    double point_x,
    double point_y,
    double start_x,
    double start_y,
    double end_x,
    double end_y);

#line 195 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_indices(
    const double* points,
    int count,
    int* indices);

#line 133 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const double* points,
    int first,
    int second,
    int third,
    double* center_x,
    double* center_y,
    double* radius_square);

#line 110 "GeometryModule.cs"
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
#line 121 "GeometryModule.cs"
{
#line 122 "GeometryModule.cs"
    double denominator = __dadd_rn(__dmul_rn(__dsub_rn(second_y, third_y), __dsub_rn(first_x, third_x)), __dmul_rn(__dsub_rn(third_x, second_x), __dsub_rn(first_y, third_y)));
#line 124 "GeometryModule.cs"
    double first_weight = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(second_y, third_y), __dsub_rn(point_x, third_x)), __dmul_rn(__dsub_rn(third_x, second_x), __dsub_rn(point_y, third_y))), denominator);
#line 126 "GeometryModule.cs"
    double second_weight = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(third_y, first_y), __dsub_rn(point_x, third_x)), __dmul_rn(__dsub_rn(first_x, third_x), __dsub_rn(point_y, third_y))), denominator);
#line 128 "GeometryModule.cs"
#line 128 "GeometryModule.cs"
    double* csharp2cuda_temp_0 = &((result)[0]);
    (*(csharp2cuda_temp_0) = first_weight);
#line 129 "GeometryModule.cs"
#line 129 "GeometryModule.cs"
    double* csharp2cuda_temp_1 = &((result)[1]);
    (*(csharp2cuda_temp_1) = second_weight);
#line 130 "GeometryModule.cs"
#line 130 "GeometryModule.cs"
    double* csharp2cuda_temp_2 = &((result)[2]);
    (*(csharp2cuda_temp_2) = __dsub_rn(__dsub_rn(1.0, first_weight), second_weight));
}

#line 73 "GeometryModule.cs"
__device__ double mathblocks_geometry_cross(
    double origin_x,
    double origin_y,
    double left_x,
    double left_y,
    double right_x,
    double right_y)
#line 81 "GeometryModule.cs"
{
#line 82 "GeometryModule.cs"
    return __dsub_rn(__dmul_rn(__dsub_rn(left_x, origin_x), __dsub_rn(right_y, origin_y)), __dmul_rn(__dsub_rn(left_y, origin_y), __dsub_rn(right_x, origin_x)));
}

#line 241 "GeometryModule.cs"
__device__ void mathblocks_geometry_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 247 "GeometryModule.cs"
{
#line 248 "GeometryModule.cs"
    int thread = threadIdx.x;
#line 249 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 249 "GeometryModule.cs"
    if (((input_count) > (0)))
    {
#line 249 "GeometryModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 249 "GeometryModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 249 "GeometryModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 250 "GeometryModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 250 "GeometryModule.cs"
    if (((input_count) > (1)))
    {
#line 250 "GeometryModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 250 "GeometryModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 250 "GeometryModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 251 "GeometryModule.cs"
    if (((thread) == (0)))
#line 252 "GeometryModule.cs"
    {
#line 253 "GeometryModule.cs"
#line 253 "GeometryModule.cs"
        double* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0);
#line 254 "GeometryModule.cs"
#line 254 "GeometryModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 255 "GeometryModule.cs"
#line 255 "GeometryModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 256 "GeometryModule.cs"
#line 256 "GeometryModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 257 "GeometryModule.cs"
#line 257 "GeometryModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 258 "GeometryModule.cs"
#line 258 "GeometryModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 258 "GeometryModule.cs"
        bool csharp2cuda_temp_8;
#line 258 "GeometryModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 258 "GeometryModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 258 "GeometryModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 259 "GeometryModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 260 "GeometryModule.cs"
#line 260 "GeometryModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 260 "GeometryModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 260 "GeometryModule.cs"
            bool csharp2cuda_temp_11;
#line 260 "GeometryModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 260 "GeometryModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 260 "GeometryModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 262 "GeometryModule.cs"
    __syncthreads();
#line 263 "GeometryModule.cs"
#line 263 "GeometryModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 264 "GeometryModule.cs"
        return;
    }
#line 266 "GeometryModule.cs"
    double* csharp2cuda_temp_13;
#line 266 "GeometryModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 266 "GeometryModule.cs"
        csharp2cuda_temp_13 = ((double*)(nullptr));
    }
    else
    {
#line 266 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 266 "GeometryModule.cs"
        csharp2cuda_temp_13 = ((double*)(csharp2cuda_temp_14));
    }
#line 266 "GeometryModule.cs"
    const double* a = csharp2cuda_temp_13;
#line 267 "GeometryModule.cs"
    double* csharp2cuda_temp_15;
#line 267 "GeometryModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 267 "GeometryModule.cs"
        csharp2cuda_temp_15 = ((double*)(nullptr));
    }
    else
    {
#line 267 "GeometryModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 267 "GeometryModule.cs"
        csharp2cuda_temp_15 = ((double*)(csharp2cuda_temp_16));
    }
#line 267 "GeometryModule.cs"
    const double* b = csharp2cuda_temp_15;
#line 268 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 268 "GeometryModule.cs"
    double* result = ((double*)(csharp2cuda_temp_17));
#line 269 "GeometryModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 269 "GeometryModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_18));
#line 271 "GeometryModule.cs"
    if (((thread) == (0)))
#line 272 "GeometryModule.cs"
    {
#line 273 "GeometryModule.cs"
        switch (opcode)
        {
#line 275 "GeometryModule.cs"
            case 0:
#line 276 "GeometryModule.cs"
#line 276 "GeometryModule.cs"
                bool csharp2cuda_temp_19 = mathblocks_sequence_set_vector_shape(output, 3);
                if ((!(csharp2cuda_temp_19)))
                {
#line 277 "GeometryModule.cs"
                    break;
                }
#line 278 "GeometryModule.cs"
#line 278 "GeometryModule.cs"
                int csharp2cuda_temp_20 = (first)->count;
#line 278 "GeometryModule.cs"
                bool csharp2cuda_temp_21;
#line 278 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_20) != (1))))
                {
#line 278 "GeometryModule.cs"
                    int csharp2cuda_temp_22 = (second)->count;
#line 278 "GeometryModule.cs"
                    csharp2cuda_temp_21 = ((csharp2cuda_temp_22) != (3));
                }
                else
                {
#line 278 "GeometryModule.cs"
                    csharp2cuda_temp_21 = true;
                }
                if (csharp2cuda_temp_21)
#line 279 "GeometryModule.cs"
                {
#line 280 "GeometryModule.cs"
#line 280 "GeometryModule.cs"
                    int* csharp2cuda_temp_23 = &((output)->valid);
                    (*(csharp2cuda_temp_23) = 0);
#line 281 "GeometryModule.cs"
                    break;
                }
#line 283 "GeometryModule.cs"
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_24 = (a)[0];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_25 = (a)[1];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_26 = (b)[0];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_27 = (b)[1];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_28 = (b)[2];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_29 = (b)[3];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_30 = (b)[4];
#line 284 "GeometryModule.cs"
                double csharp2cuda_temp_31 = (b)[5];
                mathblocks_geometry_barycentric(csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_temp_27, csharp2cuda_temp_28, csharp2cuda_temp_29, csharp2cuda_temp_30, csharp2cuda_temp_31, result);
#line 285 "GeometryModule.cs"
                {
#line 285 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (3))))
                            break;
#line 286 "GeometryModule.cs"
#line 286 "GeometryModule.cs"
                        double csharp2cuda_temp_33 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_33))))
                        {
#line 286 "GeometryModule.cs"
#line 286 "GeometryModule.cs"
                            int* csharp2cuda_temp_34 = &((output)->valid);
                            (*(csharp2cuda_temp_34) = 0);
                        }
#line 285 "GeometryModule.cs"
                        int* csharp2cuda_temp_32 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                    }
                }
#line 287 "GeometryModule.cs"
                break;
#line 288 "GeometryModule.cs"
            case 1:
#line 289 "GeometryModule.cs"
#line 289 "GeometryModule.cs"
                int* csharp2cuda_temp_35 = &((output)->rows);
                (*(csharp2cuda_temp_35) = 1);
#line 290 "GeometryModule.cs"
#line 290 "GeometryModule.cs"
                int* csharp2cuda_temp_36 = &((output)->count);
                (*(csharp2cuda_temp_36) = 1);
#line 291 "GeometryModule.cs"
#line 291 "GeometryModule.cs"
                int csharp2cuda_temp_37 = (first)->count;
#line 291 "GeometryModule.cs"
                bool csharp2cuda_temp_38;
#line 291 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_37) <= (0))))
                {
#line 291 "GeometryModule.cs"
                    bool csharp2cuda_temp_39 = mathblocks_result_fits(output, ((long long)(1)));
#line 291 "GeometryModule.cs"
                    csharp2cuda_temp_38 = (!(csharp2cuda_temp_39));
                }
                else
                {
#line 291 "GeometryModule.cs"
                    csharp2cuda_temp_38 = true;
                }
                if (csharp2cuda_temp_38)
#line 292 "GeometryModule.cs"
                {
#line 293 "GeometryModule.cs"
#line 293 "GeometryModule.cs"
                    int* csharp2cuda_temp_40 = &((output)->valid);
                    (*(csharp2cuda_temp_40) = 0);
#line 294 "GeometryModule.cs"
                    break;
                }
#line 296 "GeometryModule.cs"
#line 296 "GeometryModule.cs"
                double* csharp2cuda_temp_41 = &((result)[0]);
                (*(csharp2cuda_temp_41) = 0.0);
#line 297 "GeometryModule.cs"
#line 297 "GeometryModule.cs"
                double* csharp2cuda_temp_42 = &((result)[1]);
                (*(csharp2cuda_temp_42) = 0.0);
#line 298 "GeometryModule.cs"
                {
#line 298 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 298 "GeometryModule.cs"
                        int csharp2cuda_temp_44 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_44))))
                            break;
#line 299 "GeometryModule.cs"
                        {
#line 300 "GeometryModule.cs"
#line 300 "GeometryModule.cs"
                            double* csharp2cuda_temp_45 = &((result)[0]);
#line 300 "GeometryModule.cs"
                            double csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
#line 300 "GeometryModule.cs"
                            double csharp2cuda_temp_47 = (a)[csharp2cuda_i32_mul(2, index)];
                            (*(csharp2cuda_temp_45) = __dadd_rn(csharp2cuda_temp_46, csharp2cuda_temp_47));
#line 301 "GeometryModule.cs"
#line 301 "GeometryModule.cs"
                            double* csharp2cuda_temp_48 = &((result)[1]);
#line 301 "GeometryModule.cs"
                            double csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
#line 301 "GeometryModule.cs"
                            double csharp2cuda_temp_50 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                            (*(csharp2cuda_temp_48) = __dadd_rn(csharp2cuda_temp_49, csharp2cuda_temp_50));
                        }
#line 298 "GeometryModule.cs"
                        int* csharp2cuda_temp_43 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_43));
                    }
                }
#line 303 "GeometryModule.cs"
#line 303 "GeometryModule.cs"
                double* csharp2cuda_temp_51 = &((result)[0]);
#line 303 "GeometryModule.cs"
                double csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 303 "GeometryModule.cs"
                int csharp2cuda_temp_53 = (first)->count;
                (*(csharp2cuda_temp_51) = __ddiv_rn(csharp2cuda_temp_52, ((double)(csharp2cuda_temp_53))));
#line 304 "GeometryModule.cs"
#line 304 "GeometryModule.cs"
                double* csharp2cuda_temp_54 = &((result)[1]);
#line 304 "GeometryModule.cs"
                double csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
#line 304 "GeometryModule.cs"
                int csharp2cuda_temp_56 = (first)->count;
                (*(csharp2cuda_temp_54) = __ddiv_rn(csharp2cuda_temp_55, ((double)(csharp2cuda_temp_56))));
#line 305 "GeometryModule.cs"
                break;
#line 306 "GeometryModule.cs"
            case 2:
#line 307 "GeometryModule.cs"
#line 307 "GeometryModule.cs"
                int csharp2cuda_temp_57 = (first)->count;
                if (((csharp2cuda_temp_57) != (3)))
#line 308 "GeometryModule.cs"
                {
#line 309 "GeometryModule.cs"
#line 309 "GeometryModule.cs"
                    int* csharp2cuda_temp_58 = &((output)->valid);
                    (*(csharp2cuda_temp_58) = 0);
#line 310 "GeometryModule.cs"
                    break;
                }
#line 312 "GeometryModule.cs"
                {
#line 313 "GeometryModule.cs"
                    double first_length = mathblocks_geometry_distance(a, 1, a, 2);
#line 314 "GeometryModule.cs"
                    double second_length = mathblocks_geometry_distance(a, 0, a, 2);
#line 315 "GeometryModule.cs"
                    double third_length = mathblocks_geometry_distance(a, 0, a, 1);
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_59 = (a)[0];
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_60 = (a)[1];
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_61 = (a)[2];
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_62 = (a)[3];
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_63 = (a)[4];
#line 317 "GeometryModule.cs"
                    double csharp2cuda_temp_64 = (a)[5];
#line 316 "GeometryModule.cs"
                    double cross = mathblocks_geometry_cross(csharp2cuda_temp_59, csharp2cuda_temp_60, csharp2cuda_temp_61, csharp2cuda_temp_62, csharp2cuda_temp_63, csharp2cuda_temp_64);
#line 318 "GeometryModule.cs"
#line 318 "GeometryModule.cs"
                    double* csharp2cuda_temp_65 = &((output)->scalar_value);
#line 318 "GeometryModule.cs"
                    double csharp2cuda_temp_66 = __ddiv_rn(__dmul_rn(__dmul_rn(first_length, second_length), third_length), __dmul_rn(2.0, fabs(cross)));
                    (*(csharp2cuda_temp_65) = csharp2cuda_temp_66);
#line 320 "GeometryModule.cs"
                    break;
                }
#line 322 "GeometryModule.cs"
            case 3:
#line 323 "GeometryModule.cs"
#line 323 "GeometryModule.cs"
                int csharp2cuda_temp_67 = (first)->count;
#line 323 "GeometryModule.cs"
                bool csharp2cuda_temp_68;
#line 323 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_67) < (3))))
                {
#line 323 "GeometryModule.cs"
                    int csharp2cuda_temp_69 = (second)->count;
#line 323 "GeometryModule.cs"
                    csharp2cuda_temp_68 = ((csharp2cuda_temp_69) != (1));
                }
                else
                {
#line 323 "GeometryModule.cs"
                    csharp2cuda_temp_68 = true;
                }
                if (csharp2cuda_temp_68)
#line 324 "GeometryModule.cs"
                {
#line 325 "GeometryModule.cs"
#line 325 "GeometryModule.cs"
                    int* csharp2cuda_temp_70 = &((output)->valid);
                    (*(csharp2cuda_temp_70) = 0);
#line 326 "GeometryModule.cs"
                    break;
                }
#line 328 "GeometryModule.cs"
                {
#line 329 "GeometryModule.cs"
                    bool inside = false;
#line 330 "GeometryModule.cs"
                    double point_x = (b)[0];
#line 331 "GeometryModule.cs"
                    double point_y = (b)[1];
#line 332 "GeometryModule.cs"
                    {
#line 332 "GeometryModule.cs"
                        int current = 0;
                        while (true)
                        {
#line 332 "GeometryModule.cs"
                            int csharp2cuda_temp_72 = (first)->count;
                            if (!(((current) < (csharp2cuda_temp_72))))
                                break;
#line 333 "GeometryModule.cs"
                            {
#line 334 "GeometryModule.cs"
                                int csharp2cuda_temp_73;
#line 334 "GeometryModule.cs"
                                if (((current) == (0)))
                                {
#line 334 "GeometryModule.cs"
                                    int csharp2cuda_temp_74 = (first)->count;
#line 334 "GeometryModule.cs"
                                    csharp2cuda_temp_73 = csharp2cuda_i32_sub(csharp2cuda_temp_74, 1);
                                }
                                else
                                {
#line 334 "GeometryModule.cs"
                                    csharp2cuda_temp_73 = csharp2cuda_i32_sub(current, 1);
                                }
#line 334 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_73;
#line 335 "GeometryModule.cs"
                                double left_x = (a)[csharp2cuda_i32_mul(2, current)];
#line 336 "GeometryModule.cs"
                                double left_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, current), 1)];
#line 337 "GeometryModule.cs"
                                double right_x = (a)[csharp2cuda_i32_mul(2, previous)];
#line 338 "GeometryModule.cs"
                                double right_y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, previous), 1)];
#line 339 "GeometryModule.cs"
                                if (((mathblocks_geometry_point_to_segment(point_x, point_y, left_x, left_y, right_x, right_y)) == (0.0)))
#line 341 "GeometryModule.cs"
                                {
#line 342 "GeometryModule.cs"
#line 342 "GeometryModule.cs"
                                    bool* csharp2cuda_temp_75 = &(inside);
                                    (*(csharp2cuda_temp_75) = true);
#line 343 "GeometryModule.cs"
                                    break;
                                }
#line 345 "GeometryModule.cs"
#line 345 "GeometryModule.cs"
                                bool csharp2cuda_temp_76;
#line 345 "GeometryModule.cs"
                                if (((((left_y) > (point_y))) != (((right_y) > (point_y)))))
                                {
#line 346 "GeometryModule.cs"
                                    double csharp2cuda_temp_77 = __ddiv_rn(__dmul_rn(__dsub_rn(right_x, left_x), __dsub_rn(point_y, left_y)), __dsub_rn(right_y, left_y));
#line 345 "GeometryModule.cs"
                                    csharp2cuda_temp_76 = ((point_x) < (__dadd_rn(csharp2cuda_temp_77, left_x)));
                                }
                                else
                                {
#line 345 "GeometryModule.cs"
                                    csharp2cuda_temp_76 = false;
                                }
                                if (csharp2cuda_temp_76)
#line 348 "GeometryModule.cs"
                                {
#line 349 "GeometryModule.cs"
#line 349 "GeometryModule.cs"
                                    bool* csharp2cuda_temp_78 = &(inside);
                                    (*(csharp2cuda_temp_78) = (!(inside)));
                                }
                            }
#line 332 "GeometryModule.cs"
                            int* csharp2cuda_temp_71 = &(current);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                        }
                    }
#line 352 "GeometryModule.cs"
#line 352 "GeometryModule.cs"
                    int* csharp2cuda_temp_79 = &((output)->boolean_value);
#line 352 "GeometryModule.cs"
                    int csharp2cuda_temp_80;
#line 352 "GeometryModule.cs"
                    if (inside)
                    {
#line 352 "GeometryModule.cs"
                        csharp2cuda_temp_80 = 1;
                    }
                    else
                    {
#line 352 "GeometryModule.cs"
                        csharp2cuda_temp_80 = 0;
                    }
                    (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 353 "GeometryModule.cs"
                    break;
                }
#line 355 "GeometryModule.cs"
            case 4:
#line 356 "GeometryModule.cs"
#line 356 "GeometryModule.cs"
                int csharp2cuda_temp_81 = (first)->count;
#line 356 "GeometryModule.cs"
                bool csharp2cuda_temp_82;
#line 356 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_81) <= (0))))
                {
#line 356 "GeometryModule.cs"
                    csharp2cuda_temp_82 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 356 "GeometryModule.cs"
                    csharp2cuda_temp_82 = true;
                }
                if (csharp2cuda_temp_82)
#line 357 "GeometryModule.cs"
                {
#line 358 "GeometryModule.cs"
#line 358 "GeometryModule.cs"
                    int* csharp2cuda_temp_83 = &((output)->valid);
                    (*(csharp2cuda_temp_83) = 0);
#line 359 "GeometryModule.cs"
                    break;
                }
#line 361 "GeometryModule.cs"
                {
#line 362 "GeometryModule.cs"
                    double* sorted = scratch;
#line 363 "GeometryModule.cs"
                    int csharp2cuda_temp_84 = (first)->count;
#line 363 "GeometryModule.cs"
                    double* hull = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(csharp2cuda_temp_84, 2));
#line 364 "GeometryModule.cs"
                    int unique_count = 0;
#line 365 "GeometryModule.cs"
                    {
#line 365 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 365 "GeometryModule.cs"
                            int csharp2cuda_temp_86 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_86))))
                                break;
#line 366 "GeometryModule.cs"
                            {
#line 367 "GeometryModule.cs"
                                double x = (a)[csharp2cuda_i32_mul(2, index)];
#line 368 "GeometryModule.cs"
                                double y = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 369 "GeometryModule.cs"
                                int position = unique_count;
#line 370 "GeometryModule.cs"
                                while (true)
                                {
#line 370 "GeometryModule.cs"
                                    bool csharp2cuda_temp_87;
#line 370 "GeometryModule.cs"
                                    if (((position) > (0)))
                                    {
#line 371 "GeometryModule.cs"
                                        double csharp2cuda_temp_88 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(position, 1))];
#line 371 "GeometryModule.cs"
                                        bool csharp2cuda_temp_89;
#line 371 "GeometryModule.cs"
                                        if (!(((csharp2cuda_temp_88) > (x))))
                                        {
#line 372 "GeometryModule.cs"
                                            double csharp2cuda_temp_90 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(position, 1))];
#line 372 "GeometryModule.cs"
                                            bool csharp2cuda_temp_91;
#line 372 "GeometryModule.cs"
                                            if (((csharp2cuda_temp_90) == (x)))
                                            {
#line 373 "GeometryModule.cs"
                                                double csharp2cuda_temp_92 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(position, 1)), 1)];
#line 372 "GeometryModule.cs"
                                                csharp2cuda_temp_91 = ((csharp2cuda_temp_92) > (y));
                                            }
                                            else
                                            {
#line 372 "GeometryModule.cs"
                                                csharp2cuda_temp_91 = false;
                                            }
#line 371 "GeometryModule.cs"
                                            csharp2cuda_temp_89 = csharp2cuda_temp_91;
                                        }
                                        else
                                        {
#line 371 "GeometryModule.cs"
                                            csharp2cuda_temp_89 = true;
                                        }
#line 370 "GeometryModule.cs"
                                        csharp2cuda_temp_87 = csharp2cuda_temp_89;
                                    }
                                    else
                                    {
#line 370 "GeometryModule.cs"
                                        csharp2cuda_temp_87 = false;
                                    }
                                    if (!(csharp2cuda_temp_87))
                                        break;
#line 374 "GeometryModule.cs"
#line 374 "GeometryModule.cs"
                                    int* csharp2cuda_temp_93 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_93));
                                }
#line 375 "GeometryModule.cs"
#line 375 "GeometryModule.cs"
                                bool csharp2cuda_temp_94;
#line 375 "GeometryModule.cs"
                                if (((position) < (unique_count)))
                                {
#line 375 "GeometryModule.cs"
                                    double csharp2cuda_temp_95 = (sorted)[csharp2cuda_i32_mul(2, position)];
#line 375 "GeometryModule.cs"
                                    csharp2cuda_temp_94 = ((csharp2cuda_temp_95) == (x));
                                }
                                else
                                {
#line 375 "GeometryModule.cs"
                                    csharp2cuda_temp_94 = false;
                                }
#line 375 "GeometryModule.cs"
                                bool csharp2cuda_temp_96;
#line 375 "GeometryModule.cs"
                                if (csharp2cuda_temp_94)
                                {
#line 376 "GeometryModule.cs"
                                    double csharp2cuda_temp_97 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)];
#line 375 "GeometryModule.cs"
                                    csharp2cuda_temp_96 = ((csharp2cuda_temp_97) == (y));
                                }
                                else
                                {
#line 375 "GeometryModule.cs"
                                    csharp2cuda_temp_96 = false;
                                }
                                if (csharp2cuda_temp_96)
#line 377 "GeometryModule.cs"
                                {
#line 378 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_4;
                                }
#line 380 "GeometryModule.cs"
                                {
#line 380 "GeometryModule.cs"
                                    int move = unique_count;
                                    while (true)
                                    {
                                        if (!(((move) > (position))))
                                            break;
#line 381 "GeometryModule.cs"
                                        {
#line 382 "GeometryModule.cs"
#line 382 "GeometryModule.cs"
                                            double* csharp2cuda_temp_99 = &((sorted)[csharp2cuda_i32_mul(2, move)]);
#line 382 "GeometryModule.cs"
                                            double csharp2cuda_temp_100 = (sorted)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(move, 1))];
                                            (*(csharp2cuda_temp_99) = csharp2cuda_temp_100);
#line 383 "GeometryModule.cs"
#line 383 "GeometryModule.cs"
                                            double* csharp2cuda_temp_101 = &((sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, move), 1)]);
#line 383 "GeometryModule.cs"
                                            double csharp2cuda_temp_102 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(move, 1)), 1)];
                                            (*(csharp2cuda_temp_101) = csharp2cuda_temp_102);
                                        }
#line 380 "GeometryModule.cs"
                                        int* csharp2cuda_temp_98 = &(move);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_98));
                                    }
                                }
#line 385 "GeometryModule.cs"
#line 385 "GeometryModule.cs"
                                double* csharp2cuda_temp_103 = &((sorted)[csharp2cuda_i32_mul(2, position)]);
                                (*(csharp2cuda_temp_103) = x);
#line 386 "GeometryModule.cs"
#line 386 "GeometryModule.cs"
                                double* csharp2cuda_temp_104 = &((sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, position), 1)]);
                                (*(csharp2cuda_temp_104) = y);
#line 387 "GeometryModule.cs"
#line 387 "GeometryModule.cs"
                                int* csharp2cuda_temp_105 = &(unique_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_105));
                            }
                            csharp2cuda_for_continue_4:
#line 365 "GeometryModule.cs"
                            int* csharp2cuda_temp_85 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                        }
                    }
#line 389 "GeometryModule.cs"
                    int count = 0;
#line 390 "GeometryModule.cs"
                    if (((unique_count) <= (1)))
#line 391 "GeometryModule.cs"
                    {
#line 392 "GeometryModule.cs"
#line 392 "GeometryModule.cs"
                        int* csharp2cuda_temp_106 = &(count);
                        (*(csharp2cuda_temp_106) = unique_count);
#line 393 "GeometryModule.cs"
                        if (((count) == (1)))
#line 394 "GeometryModule.cs"
                        {
#line 395 "GeometryModule.cs"
#line 395 "GeometryModule.cs"
                            double* csharp2cuda_temp_107 = &((hull)[0]);
#line 395 "GeometryModule.cs"
                            double csharp2cuda_temp_108 = (sorted)[0];
                            (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
#line 396 "GeometryModule.cs"
#line 396 "GeometryModule.cs"
                            double* csharp2cuda_temp_109 = &((hull)[1]);
#line 396 "GeometryModule.cs"
                            double csharp2cuda_temp_110 = (sorted)[1];
                            (*(csharp2cuda_temp_109) = csharp2cuda_temp_110);
                        }
                    }
                    else
#line 400 "GeometryModule.cs"
                    {
#line 401 "GeometryModule.cs"
                        {
#line 401 "GeometryModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (unique_count))))
                                    break;
#line 402 "GeometryModule.cs"
                                {
#line 403 "GeometryModule.cs"
                                    while (true)
                                    {
#line 403 "GeometryModule.cs"
                                        bool csharp2cuda_temp_112;
#line 403 "GeometryModule.cs"
                                        if (((count) >= (2)))
                                        {
#line 404 "GeometryModule.cs"
                                            double csharp2cuda_temp_113 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 404 "GeometryModule.cs"
                                            double csharp2cuda_temp_114 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 405 "GeometryModule.cs"
                                            double csharp2cuda_temp_115 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 405 "GeometryModule.cs"
                                            double csharp2cuda_temp_116 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 406 "GeometryModule.cs"
                                            double csharp2cuda_temp_117 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 406 "GeometryModule.cs"
                                            double csharp2cuda_temp_118 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 403 "GeometryModule.cs"
                                            csharp2cuda_temp_112 = ((mathblocks_geometry_cross(csharp2cuda_temp_113, csharp2cuda_temp_114, csharp2cuda_temp_115, csharp2cuda_temp_116, csharp2cuda_temp_117, csharp2cuda_temp_118)) <= (0.0));
                                        }
                                        else
                                        {
#line 403 "GeometryModule.cs"
                                            csharp2cuda_temp_112 = false;
                                        }
                                        if (!(csharp2cuda_temp_112))
                                            break;
#line 407 "GeometryModule.cs"
                                        {
#line 408 "GeometryModule.cs"
#line 408 "GeometryModule.cs"
                                            int* csharp2cuda_temp_119 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_119));
                                        }
                                    }
#line 410 "GeometryModule.cs"
#line 410 "GeometryModule.cs"
                                    double* csharp2cuda_temp_120 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 410 "GeometryModule.cs"
                                    double csharp2cuda_temp_121 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_120) = csharp2cuda_temp_121);
#line 411 "GeometryModule.cs"
#line 411 "GeometryModule.cs"
                                    double* csharp2cuda_temp_122 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 411 "GeometryModule.cs"
                                    double csharp2cuda_temp_123 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_122) = csharp2cuda_temp_123);
#line 412 "GeometryModule.cs"
#line 412 "GeometryModule.cs"
                                    int* csharp2cuda_temp_124 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                                }
#line 401 "GeometryModule.cs"
                                int* csharp2cuda_temp_111 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
                            }
                        }
#line 414 "GeometryModule.cs"
                        int lower_count = count;
#line 415 "GeometryModule.cs"
                        {
#line 415 "GeometryModule.cs"
                            int index = csharp2cuda_i32_sub(unique_count, 2);
                            while (true)
                            {
                                if (!(((index) >= (0))))
                                    break;
#line 416 "GeometryModule.cs"
                                {
#line 417 "GeometryModule.cs"
                                    while (true)
                                    {
#line 417 "GeometryModule.cs"
                                        bool csharp2cuda_temp_126;
#line 417 "GeometryModule.cs"
                                        if (((count) > (lower_count)))
                                        {
#line 418 "GeometryModule.cs"
                                            double csharp2cuda_temp_127 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2))];
#line 418 "GeometryModule.cs"
                                            double csharp2cuda_temp_128 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 2)), 1)];
#line 419 "GeometryModule.cs"
                                            double csharp2cuda_temp_129 = (hull)[csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1))];
#line 419 "GeometryModule.cs"
                                            double csharp2cuda_temp_130 = (hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(count, 1)), 1)];
#line 420 "GeometryModule.cs"
                                            double csharp2cuda_temp_131 = (sorted)[csharp2cuda_i32_mul(2, index)];
#line 420 "GeometryModule.cs"
                                            double csharp2cuda_temp_132 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 417 "GeometryModule.cs"
                                            csharp2cuda_temp_126 = ((mathblocks_geometry_cross(csharp2cuda_temp_127, csharp2cuda_temp_128, csharp2cuda_temp_129, csharp2cuda_temp_130, csharp2cuda_temp_131, csharp2cuda_temp_132)) <= (0.0));
                                        }
                                        else
                                        {
#line 417 "GeometryModule.cs"
                                            csharp2cuda_temp_126 = false;
                                        }
                                        if (!(csharp2cuda_temp_126))
                                            break;
#line 421 "GeometryModule.cs"
                                        {
#line 422 "GeometryModule.cs"
#line 422 "GeometryModule.cs"
                                            int* csharp2cuda_temp_133 = &(count);
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_133));
                                        }
                                    }
#line 424 "GeometryModule.cs"
#line 424 "GeometryModule.cs"
                                    double* csharp2cuda_temp_134 = &((hull)[csharp2cuda_i32_mul(2, count)]);
#line 424 "GeometryModule.cs"
                                    double csharp2cuda_temp_135 = (sorted)[csharp2cuda_i32_mul(2, index)];
                                    (*(csharp2cuda_temp_134) = csharp2cuda_temp_135);
#line 425 "GeometryModule.cs"
#line 425 "GeometryModule.cs"
                                    double* csharp2cuda_temp_136 = &((hull)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, count), 1)]);
#line 425 "GeometryModule.cs"
                                    double csharp2cuda_temp_137 = (sorted)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                    (*(csharp2cuda_temp_136) = csharp2cuda_temp_137);
#line 426 "GeometryModule.cs"
#line 426 "GeometryModule.cs"
                                    int* csharp2cuda_temp_138 = &(count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_138));
                                }
#line 415 "GeometryModule.cs"
                                int* csharp2cuda_temp_125 = &(index);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_125));
                            }
                        }
#line 428 "GeometryModule.cs"
#line 428 "GeometryModule.cs"
                        int* csharp2cuda_temp_139 = &(count);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_139));
                    }
#line 430 "GeometryModule.cs"
#line 430 "GeometryModule.cs"
                    int* csharp2cuda_temp_140 = &((output)->rows);
                    (*(csharp2cuda_temp_140) = count);
#line 431 "GeometryModule.cs"
#line 431 "GeometryModule.cs"
                    int* csharp2cuda_temp_141 = &((output)->count);
                    (*(csharp2cuda_temp_141) = count);
#line 432 "GeometryModule.cs"
#line 432 "GeometryModule.cs"
                    bool csharp2cuda_temp_142 = mathblocks_result_fits(output, ((long long)(count)));
                    if ((!(csharp2cuda_temp_142)))
#line 433 "GeometryModule.cs"
                    {
#line 434 "GeometryModule.cs"
#line 434 "GeometryModule.cs"
                        int* csharp2cuda_temp_143 = &((output)->valid);
                        (*(csharp2cuda_temp_143) = 0);
#line 435 "GeometryModule.cs"
                        break;
                    }
#line 437 "GeometryModule.cs"
                    {
#line 437 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, 2)))))
                                break;
#line 438 "GeometryModule.cs"
#line 438 "GeometryModule.cs"
                            double* csharp2cuda_temp_145 = &((result)[index]);
#line 438 "GeometryModule.cs"
                            double csharp2cuda_temp_146 = (hull)[index];
                            (*(csharp2cuda_temp_145) = csharp2cuda_temp_146);
#line 437 "GeometryModule.cs"
                            int* csharp2cuda_temp_144 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
                        }
                    }
#line 439 "GeometryModule.cs"
                    break;
                }
#line 441 "GeometryModule.cs"
            case 5:
#line 442 "GeometryModule.cs"
#line 442 "GeometryModule.cs"
                int csharp2cuda_temp_147 = (first)->count;
#line 442 "GeometryModule.cs"
                bool csharp2cuda_temp_148;
#line 442 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_147) < (2))))
                {
#line 442 "GeometryModule.cs"
                    csharp2cuda_temp_148 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 442 "GeometryModule.cs"
                    csharp2cuda_temp_148 = true;
                }
                if (csharp2cuda_temp_148)
#line 443 "GeometryModule.cs"
                {
#line 444 "GeometryModule.cs"
#line 444 "GeometryModule.cs"
                    int* csharp2cuda_temp_149 = &((output)->valid);
                    (*(csharp2cuda_temp_149) = 0);
#line 445 "GeometryModule.cs"
                    break;
                }
#line 447 "GeometryModule.cs"
                {
#line 448 "GeometryModule.cs"
                    int count = (first)->count;
#line 449 "GeometryModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 450 "GeometryModule.cs"
                    int* ordered = csharp2cuda_pointer_add(adjacency, csharp2cuda_i32_mul(count, count));
#line 451 "GeometryModule.cs"
                    {
#line 451 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(count, count)))))
                                break;
#line 452 "GeometryModule.cs"
#line 452 "GeometryModule.cs"
                            int* csharp2cuda_temp_151 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_151) = 0);
#line 451 "GeometryModule.cs"
                            int* csharp2cuda_temp_150 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_150));
                        }
                    }
#line 453 "GeometryModule.cs"
                    {
#line 453 "GeometryModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (count))))
                                break;
#line 454 "GeometryModule.cs"
                            {
#line 455 "GeometryModule.cs"
                                {
#line 455 "GeometryModule.cs"
                                    int second_index = csharp2cuda_i32_add(first_index, 1);
                                    while (true)
                                    {
                                        if (!(((second_index) < (count))))
                                            break;
#line 456 "GeometryModule.cs"
                                        {
#line 457 "GeometryModule.cs"
                                            {
#line 457 "GeometryModule.cs"
                                                int third_index = csharp2cuda_i32_add(second_index, 1);
                                                while (true)
                                                {
                                                    if (!(((third_index) < (count))))
                                                        break;
#line 458 "GeometryModule.cs"
                                                    {
#line 459 "GeometryModule.cs"
                                                        double center_x;
#line 460 "GeometryModule.cs"
                                                        double center_y;
#line 461 "GeometryModule.cs"
                                                        double radius_square;
#line 462 "GeometryModule.cs"
#line 464 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_155 = &(center_x);
#line 464 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_156 = &(center_y);
#line 464 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_157 = &(radius_square);
#line 462 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_158 = mathblocks_geometry_try_circumcircle(a, first_index, second_index, third_index, csharp2cuda_temp_155, csharp2cuda_temp_156, csharp2cuda_temp_157);
                                                        if ((!(csharp2cuda_temp_158)))
#line 465 "GeometryModule.cs"
                                                        {
#line 466 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 468 "GeometryModule.cs"
                                                        bool empty = true;
#line 469 "GeometryModule.cs"
                                                        {
#line 469 "GeometryModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
                                                                if (!(((index) < (count))))
                                                                    break;
#line 470 "GeometryModule.cs"
                                                                {
#line 471 "GeometryModule.cs"
#line 471 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_160;
#line 471 "GeometryModule.cs"
                                                                    if (!(((index) == (first_index))))
                                                                    {
#line 471 "GeometryModule.cs"
                                                                        csharp2cuda_temp_160 = ((index) == (second_index));
                                                                    }
                                                                    else
                                                                    {
#line 471 "GeometryModule.cs"
                                                                        csharp2cuda_temp_160 = true;
                                                                    }
#line 471 "GeometryModule.cs"
                                                                    bool csharp2cuda_temp_161;
#line 471 "GeometryModule.cs"
                                                                    if (!(csharp2cuda_temp_160))
                                                                    {
#line 471 "GeometryModule.cs"
                                                                        csharp2cuda_temp_161 = ((index) == (third_index));
                                                                    }
                                                                    else
                                                                    {
#line 471 "GeometryModule.cs"
                                                                        csharp2cuda_temp_161 = true;
                                                                    }
                                                                    if (csharp2cuda_temp_161)
                                                                    {
#line 472 "GeometryModule.cs"
                                                                        goto csharp2cuda_for_continue_9;
                                                                    }
#line 473 "GeometryModule.cs"
                                                                    double csharp2cuda_temp_162 = (a)[csharp2cuda_i32_mul(2, index)];
#line 473 "GeometryModule.cs"
                                                                    double x = __dsub_rn(csharp2cuda_temp_162, center_x);
#line 474 "GeometryModule.cs"
                                                                    double csharp2cuda_temp_163 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 474 "GeometryModule.cs"
                                                                    double y = __dsub_rn(csharp2cuda_temp_163, center_y);
#line 475 "GeometryModule.cs"
                                                                    if (((__dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y))) < (radius_square)))
#line 476 "GeometryModule.cs"
                                                                    {
#line 477 "GeometryModule.cs"
#line 477 "GeometryModule.cs"
                                                                        bool* csharp2cuda_temp_164 = &(empty);
                                                                        (*(csharp2cuda_temp_164) = false);
#line 478 "GeometryModule.cs"
                                                                        break;
                                                                    }
                                                                }
                                                                csharp2cuda_for_continue_9:
#line 469 "GeometryModule.cs"
                                                                int* csharp2cuda_temp_159 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                                                            }
                                                        }
#line 481 "GeometryModule.cs"
                                                        if ((!(empty)))
                                                        {
#line 482 "GeometryModule.cs"
                                                            goto csharp2cuda_for_continue_10;
                                                        }
#line 483 "GeometryModule.cs"
#line 483 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_165 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), second_index)]);
                                                        (*(csharp2cuda_temp_165) = 1);
#line 484 "GeometryModule.cs"
#line 484 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_166 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_166) = 1);
#line 485 "GeometryModule.cs"
#line 485 "GeometryModule.cs"
                                                        int* csharp2cuda_temp_167 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, count), third_index)]);
                                                        (*(csharp2cuda_temp_167) = 1);
                                                    }
                                                    csharp2cuda_for_continue_10:
#line 457 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_154 = &(third_index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_154));
                                                }
                                            }
                                        }
#line 455 "GeometryModule.cs"
                                        int* csharp2cuda_temp_153 = &(second_index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_153));
                                    }
                                }
                            }
#line 453 "GeometryModule.cs"
                            int* csharp2cuda_temp_152 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_152));
                        }
                    }
#line 489 "GeometryModule.cs"
                    int edge_count = 0;
#line 490 "GeometryModule.cs"
                    {
#line 490 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 491 "GeometryModule.cs"
                            {
#line 491 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (count))))
                                        break;
#line 492 "GeometryModule.cs"
#line 492 "GeometryModule.cs"
                                    int* csharp2cuda_temp_170 = &(edge_count);
#line 492 "GeometryModule.cs"
                                    int csharp2cuda_temp_171 = *(csharp2cuda_temp_170);
#line 492 "GeometryModule.cs"
                                    int csharp2cuda_temp_172 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                    (*(csharp2cuda_temp_170) = csharp2cuda_i32_add(csharp2cuda_temp_171, csharp2cuda_temp_172));
#line 491 "GeometryModule.cs"
                                    int* csharp2cuda_temp_169 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                                }
                            }
#line 490 "GeometryModule.cs"
                            int* csharp2cuda_temp_168 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_168));
                        }
                    }
#line 493 "GeometryModule.cs"
                    if (((edge_count) == (0)))
#line 494 "GeometryModule.cs"
                    {
#line 495 "GeometryModule.cs"
                        mathblocks_geometry_sort_indices(a, count, ordered);
#line 496 "GeometryModule.cs"
                        {
#line 496 "GeometryModule.cs"
                            int index = 1;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 497 "GeometryModule.cs"
                                {
#line 498 "GeometryModule.cs"
                                    int csharp2cuda_temp_174 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 498 "GeometryModule.cs"
                                    int csharp2cuda_temp_175 = (ordered)[index];
#line 498 "GeometryModule.cs"
                                    int csharp2cuda_temp_176;
#line 498 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_174) < (csharp2cuda_temp_175)))
                                    {
#line 498 "GeometryModule.cs"
                                        csharp2cuda_temp_176 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
                                    else
                                    {
#line 498 "GeometryModule.cs"
                                        csharp2cuda_temp_176 = (ordered)[index];
                                    }
#line 498 "GeometryModule.cs"
                                    int left = csharp2cuda_temp_176;
#line 501 "GeometryModule.cs"
                                    int csharp2cuda_temp_177 = (ordered)[csharp2cuda_i32_sub(index, 1)];
#line 501 "GeometryModule.cs"
                                    int csharp2cuda_temp_178 = (ordered)[index];
#line 501 "GeometryModule.cs"
                                    int csharp2cuda_temp_179;
#line 501 "GeometryModule.cs"
                                    if (((csharp2cuda_temp_177) < (csharp2cuda_temp_178)))
                                    {
#line 501 "GeometryModule.cs"
                                        csharp2cuda_temp_179 = (ordered)[index];
                                    }
                                    else
                                    {
#line 501 "GeometryModule.cs"
                                        csharp2cuda_temp_179 = (ordered)[csharp2cuda_i32_sub(index, 1)];
                                    }
#line 501 "GeometryModule.cs"
                                    int right = csharp2cuda_temp_179;
#line 504 "GeometryModule.cs"
#line 504 "GeometryModule.cs"
                                    int* csharp2cuda_temp_180 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)]);
                                    (*(csharp2cuda_temp_180) = 1);
                                }
#line 496 "GeometryModule.cs"
                                int* csharp2cuda_temp_173 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_173));
                            }
                        }
                    }
#line 507 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_181 = (output)->data_pointer;
#line 507 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_181));
#line 508 "GeometryModule.cs"
#line 508 "GeometryModule.cs"
                    int* csharp2cuda_temp_182 = &(edge_count);
                    (*(csharp2cuda_temp_182) = 0);
#line 509 "GeometryModule.cs"
                    {
#line 509 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (count))))
                                break;
#line 510 "GeometryModule.cs"
                            {
#line 511 "GeometryModule.cs"
                                {
#line 511 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
                                        if (!(((right) < (count))))
                                            break;
#line 512 "GeometryModule.cs"
                                        {
#line 513 "GeometryModule.cs"
#line 513 "GeometryModule.cs"
                                            int csharp2cuda_temp_185 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, count), right)];
                                            if ((!(((csharp2cuda_temp_185) != 0))))
                                            {
#line 514 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_16;
                                            }
#line 515 "GeometryModule.cs"
#line 515 "GeometryModule.cs"
                                            bool csharp2cuda_temp_186 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_186)))
#line 516 "GeometryModule.cs"
                                            {
#line 517 "GeometryModule.cs"
#line 517 "GeometryModule.cs"
                                                int* csharp2cuda_temp_187 = &((output)->count);
#line 517 "GeometryModule.cs"
                                                int csharp2cuda_temp_188 = (output)->capacity;
#line 517 "GeometryModule.cs"
                                                int csharp2cuda_temp_189;
#line 517 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_188) == (2147483647)))
                                                {
#line 517 "GeometryModule.cs"
                                                    csharp2cuda_temp_189 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 519 "GeometryModule.cs"
                                                    int csharp2cuda_temp_190 = (output)->capacity;
#line 517 "GeometryModule.cs"
                                                    csharp2cuda_temp_189 = csharp2cuda_i32_add(csharp2cuda_temp_190, 1);
                                                }
                                                (*(csharp2cuda_temp_187) = csharp2cuda_temp_189);
#line 520 "GeometryModule.cs"
#line 520 "GeometryModule.cs"
                                                int* csharp2cuda_temp_191 = &((output)->valid);
                                                (*(csharp2cuda_temp_191) = 0);
#line 521 "GeometryModule.cs"
                                                break;
                                            }
#line 523 "GeometryModule.cs"
#line 523 "GeometryModule.cs"
                                            int* csharp2cuda_temp_192 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_192) = left);
#line 524 "GeometryModule.cs"
#line 524 "GeometryModule.cs"
                                            int* csharp2cuda_temp_193 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_193) = right);
#line 525 "GeometryModule.cs"
#line 525 "GeometryModule.cs"
                                            double* csharp2cuda_temp_194 = &(((edges)[edge_count]).weight);
#line 525 "GeometryModule.cs"
                                            double csharp2cuda_temp_195 = mathblocks_geometry_distance(a, left, a, right);
                                            (*(csharp2cuda_temp_194) = csharp2cuda_temp_195);
#line 526 "GeometryModule.cs"
#line 526 "GeometryModule.cs"
                                            int* csharp2cuda_temp_196 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_196));
                                        }
                                        csharp2cuda_for_continue_16:
#line 511 "GeometryModule.cs"
                                        int* csharp2cuda_temp_184 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_184));
                                    }
                                }
                            }
#line 509 "GeometryModule.cs"
                            int* csharp2cuda_temp_183 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_183));
                        }
                    }
#line 529 "GeometryModule.cs"
#line 529 "GeometryModule.cs"
                    int* csharp2cuda_temp_197 = &((output)->rows);
                    (*(csharp2cuda_temp_197) = count);
#line 530 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 531 "GeometryModule.cs"
#line 531 "GeometryModule.cs"
                        int* csharp2cuda_temp_198 = &((output)->count);
                        (*(csharp2cuda_temp_198) = edge_count);
                    }
#line 532 "GeometryModule.cs"
                    break;
                }
#line 534 "GeometryModule.cs"
            case 6:
#line 535 "GeometryModule.cs"
#line 535 "GeometryModule.cs"
                int csharp2cuda_temp_199 = (first)->count;
                if (((csharp2cuda_temp_199) <= (0)))
#line 536 "GeometryModule.cs"
                {
#line 537 "GeometryModule.cs"
#line 537 "GeometryModule.cs"
                    int* csharp2cuda_temp_200 = &((output)->valid);
                    (*(csharp2cuda_temp_200) = 0);
#line 538 "GeometryModule.cs"
                    break;
                }
#line 540 "GeometryModule.cs"
                {
#line 541 "GeometryModule.cs"
                    double maximum = 0.0;
#line 542 "GeometryModule.cs"
                    {
#line 542 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 542 "GeometryModule.cs"
                            int csharp2cuda_temp_202 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_202))))
                                break;
#line 543 "GeometryModule.cs"
                            {
#line 543 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
#line 543 "GeometryModule.cs"
                                    int csharp2cuda_temp_204 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_204))))
                                        break;
#line 544 "GeometryModule.cs"
                                    {
#line 545 "GeometryModule.cs"
                                        double distance = mathblocks_geometry_distance(a, left, a, right);
#line 546 "GeometryModule.cs"
#line 546 "GeometryModule.cs"
                                        double* csharp2cuda_temp_205 = &(maximum);
#line 546 "GeometryModule.cs"
                                        double csharp2cuda_temp_206;
#line 546 "GeometryModule.cs"
                                        if (((maximum) > (distance)))
                                        {
#line 546 "GeometryModule.cs"
                                            csharp2cuda_temp_206 = maximum;
                                        }
                                        else
                                        {
#line 546 "GeometryModule.cs"
                                            csharp2cuda_temp_206 = distance;
                                        }
                                        (*(csharp2cuda_temp_205) = csharp2cuda_temp_206);
                                    }
#line 543 "GeometryModule.cs"
                                    int* csharp2cuda_temp_203 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_203));
                                }
                            }
#line 542 "GeometryModule.cs"
                            int* csharp2cuda_temp_201 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_201));
                        }
                    }
#line 548 "GeometryModule.cs"
#line 548 "GeometryModule.cs"
                    double* csharp2cuda_temp_207 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_207) = maximum);
#line 549 "GeometryModule.cs"
                    break;
                }
#line 551 "GeometryModule.cs"
            case 7:
#line 552 "GeometryModule.cs"
#line 552 "GeometryModule.cs"
                int csharp2cuda_temp_208 = (first)->count;
#line 552 "GeometryModule.cs"
                bool csharp2cuda_temp_209;
#line 552 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_208) <= (0))))
                {
#line 552 "GeometryModule.cs"
                    int csharp2cuda_temp_210 = (second)->count;
#line 552 "GeometryModule.cs"
                    csharp2cuda_temp_209 = ((csharp2cuda_temp_210) <= (0));
                }
                else
                {
#line 552 "GeometryModule.cs"
                    csharp2cuda_temp_209 = true;
                }
#line 552 "GeometryModule.cs"
                bool csharp2cuda_temp_211;
#line 552 "GeometryModule.cs"
                if (!(csharp2cuda_temp_209))
                {
#line 552 "GeometryModule.cs"
                    csharp2cuda_temp_211 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 552 "GeometryModule.cs"
                    csharp2cuda_temp_211 = true;
                }
                if (csharp2cuda_temp_211)
#line 553 "GeometryModule.cs"
                {
#line 554 "GeometryModule.cs"
#line 554 "GeometryModule.cs"
                    int* csharp2cuda_temp_212 = &((output)->valid);
                    (*(csharp2cuda_temp_212) = 0);
#line 555 "GeometryModule.cs"
                    break;
                }
#line 557 "GeometryModule.cs"
                {
#line 558 "GeometryModule.cs"
                    {
#line 558 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 558 "GeometryModule.cs"
                            int csharp2cuda_temp_214 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_214))))
                                break;
#line 559 "GeometryModule.cs"
                            {
#line 560 "GeometryModule.cs"
                                {
#line 560 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 560 "GeometryModule.cs"
                                        int csharp2cuda_temp_216 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_216))))
                                            break;
#line 561 "GeometryModule.cs"
                                        {
#line 562 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(a, left, b, right);
#line 563 "GeometryModule.cs"
                                            int csharp2cuda_temp_217 = (second)->count;
#line 563 "GeometryModule.cs"
                                            int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_217), right);
#line 564 "GeometryModule.cs"
#line 564 "GeometryModule.cs"
                                            bool csharp2cuda_temp_218;
#line 564 "GeometryModule.cs"
                                            if (((left) == (0)))
                                            {
#line 564 "GeometryModule.cs"
                                                csharp2cuda_temp_218 = ((right) == (0));
                                            }
                                            else
                                            {
#line 564 "GeometryModule.cs"
                                                csharp2cuda_temp_218 = false;
                                            }
                                            if (csharp2cuda_temp_218)
                                            {
#line 565 "GeometryModule.cs"
#line 565 "GeometryModule.cs"
                                                double* csharp2cuda_temp_219 = &((scratch)[0]);
                                                (*(csharp2cuda_temp_219) = distance);
                                            }
                                            else
                                            {
#line 566 "GeometryModule.cs"
                                                if (((left) == (0)))
                                                {
#line 567 "GeometryModule.cs"
#line 567 "GeometryModule.cs"
                                                    double* csharp2cuda_temp_220 = &((scratch)[right]);
#line 567 "GeometryModule.cs"
                                                    double csharp2cuda_temp_221 = (scratch)[csharp2cuda_i32_sub(right, 1)];
#line 567 "GeometryModule.cs"
                                                    double csharp2cuda_temp_222;
#line 567 "GeometryModule.cs"
                                                    if (((csharp2cuda_temp_221) > (distance)))
                                                    {
#line 567 "GeometryModule.cs"
                                                        csharp2cuda_temp_222 = (scratch)[csharp2cuda_i32_sub(right, 1)];
                                                    }
                                                    else
                                                    {
#line 567 "GeometryModule.cs"
                                                        csharp2cuda_temp_222 = distance;
                                                    }
                                                    (*(csharp2cuda_temp_220) = csharp2cuda_temp_222);
                                                }
                                                else
                                                {
#line 570 "GeometryModule.cs"
                                                    if (((right) == (0)))
                                                    {
#line 571 "GeometryModule.cs"
#line 571 "GeometryModule.cs"
                                                        int csharp2cuda_temp_223 = (second)->count;
#line 571 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_224 = &((scratch)[csharp2cuda_i32_mul(left, csharp2cuda_temp_223)]);
#line 571 "GeometryModule.cs"
                                                        int csharp2cuda_temp_225 = (second)->count;
#line 571 "GeometryModule.cs"
                                                        double csharp2cuda_temp_226 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_225)];
#line 571 "GeometryModule.cs"
                                                        double csharp2cuda_temp_227;
#line 571 "GeometryModule.cs"
                                                        if (((csharp2cuda_temp_226) > (distance)))
                                                        {
#line 572 "GeometryModule.cs"
                                                            int csharp2cuda_temp_228 = (second)->count;
#line 571 "GeometryModule.cs"
                                                            csharp2cuda_temp_227 = (scratch)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_228)];
                                                        }
                                                        else
                                                        {
#line 571 "GeometryModule.cs"
                                                            csharp2cuda_temp_227 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_224) = csharp2cuda_temp_227);
                                                    }
                                                    else
#line 575 "GeometryModule.cs"
                                                    {
#line 576 "GeometryModule.cs"
                                                        int csharp2cuda_temp_229 = (second)->count;
#line 576 "GeometryModule.cs"
                                                        double preceding = (scratch)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_229), right)];
#line 577 "GeometryModule.cs"
                                                        int csharp2cuda_temp_230 = (second)->count;
#line 577 "GeometryModule.cs"
                                                        double candidate = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(left, 1), csharp2cuda_temp_230), right), 1)];
#line 578 "GeometryModule.cs"
#line 578 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_231 = &(preceding);
#line 578 "GeometryModule.cs"
                                                        double csharp2cuda_temp_232;
#line 578 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 578 "GeometryModule.cs"
                                                            csharp2cuda_temp_232 = preceding;
                                                        }
                                                        else
                                                        {
#line 578 "GeometryModule.cs"
                                                            csharp2cuda_temp_232 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
#line 579 "GeometryModule.cs"
#line 579 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_233 = &(candidate);
#line 579 "GeometryModule.cs"
                                                        int csharp2cuda_temp_234 = (second)->count;
#line 579 "GeometryModule.cs"
                                                        double csharp2cuda_temp_235 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, csharp2cuda_temp_234), right), 1)];
                                                        (*(csharp2cuda_temp_233) = csharp2cuda_temp_235);
#line 580 "GeometryModule.cs"
#line 580 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_236 = &(preceding);
#line 580 "GeometryModule.cs"
                                                        double csharp2cuda_temp_237;
#line 580 "GeometryModule.cs"
                                                        if (((preceding) < (candidate)))
                                                        {
#line 580 "GeometryModule.cs"
                                                            csharp2cuda_temp_237 = preceding;
                                                        }
                                                        else
                                                        {
#line 580 "GeometryModule.cs"
                                                            csharp2cuda_temp_237 = candidate;
                                                        }
                                                        (*(csharp2cuda_temp_236) = csharp2cuda_temp_237);
#line 581 "GeometryModule.cs"
#line 581 "GeometryModule.cs"
                                                        double* csharp2cuda_temp_238 = &((scratch)[target]);
#line 581 "GeometryModule.cs"
                                                        double csharp2cuda_temp_239;
#line 581 "GeometryModule.cs"
                                                        if (((preceding) > (distance)))
                                                        {
#line 581 "GeometryModule.cs"
                                                            csharp2cuda_temp_239 = preceding;
                                                        }
                                                        else
                                                        {
#line 581 "GeometryModule.cs"
                                                            csharp2cuda_temp_239 = distance;
                                                        }
                                                        (*(csharp2cuda_temp_238) = csharp2cuda_temp_239);
                                                    }
                                                }
                                            }
                                        }
#line 560 "GeometryModule.cs"
                                        int* csharp2cuda_temp_215 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_215));
                                    }
                                }
                            }
#line 558 "GeometryModule.cs"
                            int* csharp2cuda_temp_213 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_213));
                        }
                    }
#line 585 "GeometryModule.cs"
#line 585 "GeometryModule.cs"
                    double* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 585 "GeometryModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
#line 585 "GeometryModule.cs"
                    int csharp2cuda_temp_242 = (second)->count;
#line 585 "GeometryModule.cs"
                    double csharp2cuda_temp_243 = (scratch)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(csharp2cuda_temp_241, csharp2cuda_temp_242), 1)];
                    (*(csharp2cuda_temp_240) = csharp2cuda_temp_243);
#line 586 "GeometryModule.cs"
                    break;
                }
#line 588 "GeometryModule.cs"
            case 8:
#line 589 "GeometryModule.cs"
#line 589 "GeometryModule.cs"
                int csharp2cuda_temp_244 = (first)->count;
#line 589 "GeometryModule.cs"
                bool csharp2cuda_temp_245;
#line 589 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_244) <= (0))))
                {
#line 589 "GeometryModule.cs"
                    int csharp2cuda_temp_246 = (second)->count;
#line 589 "GeometryModule.cs"
                    csharp2cuda_temp_245 = ((csharp2cuda_temp_246) <= (0));
                }
                else
                {
#line 589 "GeometryModule.cs"
                    csharp2cuda_temp_245 = true;
                }
                if (csharp2cuda_temp_245)
                {
#line 590 "GeometryModule.cs"
#line 590 "GeometryModule.cs"
                    int* csharp2cuda_temp_247 = &((output)->valid);
                    (*(csharp2cuda_temp_247) = 0);
                }
                else
                {
#line 592 "GeometryModule.cs"
#line 592 "GeometryModule.cs"
                    double* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 592 "GeometryModule.cs"
                    double csharp2cuda_temp_249 = mathblocks_geometry_distance(a, 0, b, 0);
                    (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
                }
#line 593 "GeometryModule.cs"
                break;
#line 594 "GeometryModule.cs"
            case 9:
#line 595 "GeometryModule.cs"
#line 595 "GeometryModule.cs"
                int csharp2cuda_temp_250 = (first)->count;
#line 595 "GeometryModule.cs"
                bool csharp2cuda_temp_251;
#line 595 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_250) <= (0))))
                {
#line 595 "GeometryModule.cs"
                    int csharp2cuda_temp_252 = (first)->count;
#line 595 "GeometryModule.cs"
                    int csharp2cuda_temp_253 = (second)->count;
#line 595 "GeometryModule.cs"
                    csharp2cuda_temp_251 = ((csharp2cuda_temp_252) != (csharp2cuda_temp_253));
                }
                else
                {
#line 595 "GeometryModule.cs"
                    csharp2cuda_temp_251 = true;
                }
                if (csharp2cuda_temp_251)
#line 596 "GeometryModule.cs"
                {
#line 597 "GeometryModule.cs"
#line 597 "GeometryModule.cs"
                    int* csharp2cuda_temp_254 = &((output)->valid);
                    (*(csharp2cuda_temp_254) = 0);
#line 598 "GeometryModule.cs"
                    break;
                }
#line 600 "GeometryModule.cs"
                {
#line 601 "GeometryModule.cs"
                    double affinity = 0.0;
#line 602 "GeometryModule.cs"
                    {
#line 602 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 602 "GeometryModule.cs"
                            int csharp2cuda_temp_256 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_256))))
                                break;
#line 603 "GeometryModule.cs"
#line 603 "GeometryModule.cs"
                            double* csharp2cuda_temp_257 = &(affinity);
#line 603 "GeometryModule.cs"
                            double csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
#line 603 "GeometryModule.cs"
                            double csharp2cuda_temp_259 = (a)[index];
#line 603 "GeometryModule.cs"
                            double csharp2cuda_temp_260 = (b)[index];
                            (*(csharp2cuda_temp_257) = __dadd_rn(csharp2cuda_temp_258, mathblocks_square_root(__dmul_rn(csharp2cuda_temp_259, csharp2cuda_temp_260))));
#line 602 "GeometryModule.cs"
                            int* csharp2cuda_temp_255 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_255));
                        }
                    }
#line 604 "GeometryModule.cs"
#line 604 "GeometryModule.cs"
                    double* csharp2cuda_temp_261 = &(affinity);
#line 604 "GeometryModule.cs"
                    double csharp2cuda_temp_262;
#line 604 "GeometryModule.cs"
                    if (((affinity) < ((-(1.0)))))
                    {
#line 604 "GeometryModule.cs"
                        csharp2cuda_temp_262 = (-(1.0));
                    }
                    else
                    {
#line 604 "GeometryModule.cs"
                        double csharp2cuda_temp_263;
#line 604 "GeometryModule.cs"
                        if (((affinity) > (1.0)))
                        {
#line 604 "GeometryModule.cs"
                            csharp2cuda_temp_263 = 1.0;
                        }
                        else
                        {
#line 604 "GeometryModule.cs"
                            csharp2cuda_temp_263 = affinity;
                        }
#line 604 "GeometryModule.cs"
                        csharp2cuda_temp_262 = csharp2cuda_temp_263;
                    }
                    (*(csharp2cuda_temp_261) = csharp2cuda_temp_262);
#line 605 "GeometryModule.cs"
#line 605 "GeometryModule.cs"
                    double* csharp2cuda_temp_264 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_264) = __dmul_rn(2.0, mathblocks_arc_cosine(affinity)));
#line 606 "GeometryModule.cs"
                    break;
                }
#line 608 "GeometryModule.cs"
            case 10:
#line 609 "GeometryModule.cs"
#line 609 "GeometryModule.cs"
                int csharp2cuda_temp_265 = (first)->count;
                if (((csharp2cuda_temp_265) < (2)))
#line 610 "GeometryModule.cs"
                {
#line 611 "GeometryModule.cs"
#line 611 "GeometryModule.cs"
                    int* csharp2cuda_temp_266 = &((output)->valid);
                    (*(csharp2cuda_temp_266) = 0);
#line 612 "GeometryModule.cs"
                    break;
                }
#line 614 "GeometryModule.cs"
                {
#line 615 "GeometryModule.cs"
                    unsigned long long csharp2cuda_temp_267 = (output)->data_pointer;
#line 615 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(csharp2cuda_temp_267));
#line 616 "GeometryModule.cs"
                    int edge_count = 0;
#line 617 "GeometryModule.cs"
                    {
#line 617 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 617 "GeometryModule.cs"
                            int csharp2cuda_temp_269 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_269))))
                                break;
#line 618 "GeometryModule.cs"
                            {
#line 619 "GeometryModule.cs"
                                {
#line 619 "GeometryModule.cs"
                                    int right = csharp2cuda_i32_add(left, 1);
                                    while (true)
                                    {
#line 619 "GeometryModule.cs"
                                        int csharp2cuda_temp_271 = (first)->count;
                                        if (!(((right) < (csharp2cuda_temp_271))))
                                            break;
#line 620 "GeometryModule.cs"
                                        {
#line 621 "GeometryModule.cs"
                                            double csharp2cuda_temp_272 = (a)[csharp2cuda_i32_mul(2, left)];
#line 621 "GeometryModule.cs"
                                            double csharp2cuda_temp_273 = (a)[csharp2cuda_i32_mul(2, right)];
#line 621 "GeometryModule.cs"
                                            double center_x = __ddiv_rn(__dadd_rn(csharp2cuda_temp_272, csharp2cuda_temp_273), 2.0);
#line 622 "GeometryModule.cs"
                                            double csharp2cuda_temp_274 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 622 "GeometryModule.cs"
                                            double csharp2cuda_temp_275 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 622 "GeometryModule.cs"
                                            double center_y = __ddiv_rn(__dadd_rn(csharp2cuda_temp_274, csharp2cuda_temp_275), 2.0);
#line 623 "GeometryModule.cs"
                                            double csharp2cuda_temp_276 = mathblocks_geometry_distance(a, left, a, right);
#line 623 "GeometryModule.cs"
                                            double radius = __ddiv_rn(csharp2cuda_temp_276, 2.0);
#line 624 "GeometryModule.cs"
                                            bool empty = true;
#line 625 "GeometryModule.cs"
                                            {
#line 625 "GeometryModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
#line 625 "GeometryModule.cs"
                                                    int csharp2cuda_temp_278 = (first)->count;
                                                    if (!(((index) < (csharp2cuda_temp_278))))
                                                        break;
#line 626 "GeometryModule.cs"
                                                    {
#line 627 "GeometryModule.cs"
#line 627 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_279;
#line 627 "GeometryModule.cs"
                                                        if (((index) != (left)))
                                                        {
#line 627 "GeometryModule.cs"
                                                            csharp2cuda_temp_279 = ((index) != (right));
                                                        }
                                                        else
                                                        {
#line 627 "GeometryModule.cs"
                                                            csharp2cuda_temp_279 = false;
                                                        }
#line 627 "GeometryModule.cs"
                                                        bool csharp2cuda_temp_280;
#line 627 "GeometryModule.cs"
                                                        if (csharp2cuda_temp_279)
                                                        {
#line 629 "GeometryModule.cs"
                                                            double csharp2cuda_temp_281 = (a)[csharp2cuda_i32_mul(2, index)];
#line 629 "GeometryModule.cs"
                                                            double csharp2cuda_temp_282 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 627 "GeometryModule.cs"
                                                            csharp2cuda_temp_280 = ((mathblocks_geometry_distance_coordinates(csharp2cuda_temp_281, csharp2cuda_temp_282, center_x, center_y)) < (radius));
                                                        }
                                                        else
                                                        {
#line 627 "GeometryModule.cs"
                                                            csharp2cuda_temp_280 = false;
                                                        }
                                                        if (csharp2cuda_temp_280)
#line 630 "GeometryModule.cs"
                                                        {
#line 631 "GeometryModule.cs"
#line 631 "GeometryModule.cs"
                                                            bool* csharp2cuda_temp_283 = &(empty);
                                                            (*(csharp2cuda_temp_283) = false);
#line 632 "GeometryModule.cs"
                                                            break;
                                                        }
                                                    }
#line 625 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_277 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_277));
                                                }
                                            }
#line 635 "GeometryModule.cs"
                                            if ((!(empty)))
                                            {
#line 636 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_24;
                                            }
#line 637 "GeometryModule.cs"
#line 637 "GeometryModule.cs"
                                            bool csharp2cuda_temp_284 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                            if ((!(csharp2cuda_temp_284)))
#line 638 "GeometryModule.cs"
                                            {
#line 639 "GeometryModule.cs"
#line 639 "GeometryModule.cs"
                                                int* csharp2cuda_temp_285 = &((output)->count);
#line 639 "GeometryModule.cs"
                                                int csharp2cuda_temp_286 = (output)->capacity;
#line 639 "GeometryModule.cs"
                                                int csharp2cuda_temp_287;
#line 639 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_286) == (2147483647)))
                                                {
#line 639 "GeometryModule.cs"
                                                    csharp2cuda_temp_287 = csharp2cuda_i32_neg(1);
                                                }
                                                else
                                                {
#line 641 "GeometryModule.cs"
                                                    int csharp2cuda_temp_288 = (output)->capacity;
#line 639 "GeometryModule.cs"
                                                    csharp2cuda_temp_287 = csharp2cuda_i32_add(csharp2cuda_temp_288, 1);
                                                }
                                                (*(csharp2cuda_temp_285) = csharp2cuda_temp_287);
#line 642 "GeometryModule.cs"
#line 642 "GeometryModule.cs"
                                                int* csharp2cuda_temp_289 = &((output)->valid);
                                                (*(csharp2cuda_temp_289) = 0);
#line 643 "GeometryModule.cs"
                                                break;
                                            }
#line 645 "GeometryModule.cs"
#line 645 "GeometryModule.cs"
                                            int* csharp2cuda_temp_290 = &(((edges)[edge_count]).from);
                                            (*(csharp2cuda_temp_290) = left);
#line 646 "GeometryModule.cs"
#line 646 "GeometryModule.cs"
                                            int* csharp2cuda_temp_291 = &(((edges)[edge_count]).to);
                                            (*(csharp2cuda_temp_291) = right);
#line 647 "GeometryModule.cs"
#line 647 "GeometryModule.cs"
                                            double* csharp2cuda_temp_292 = &(((edges)[edge_count]).weight);
                                            (*(csharp2cuda_temp_292) = __dmul_rn(2.0, radius));
#line 648 "GeometryModule.cs"
#line 648 "GeometryModule.cs"
                                            int* csharp2cuda_temp_293 = &(edge_count);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_293));
                                        }
                                        csharp2cuda_for_continue_24:
#line 619 "GeometryModule.cs"
                                        int* csharp2cuda_temp_270 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
                                    }
                                }
                            }
#line 617 "GeometryModule.cs"
                            int* csharp2cuda_temp_268 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
                        }
                    }
#line 651 "GeometryModule.cs"
#line 651 "GeometryModule.cs"
                    int* csharp2cuda_temp_294 = &((output)->rows);
#line 651 "GeometryModule.cs"
                    int csharp2cuda_temp_295 = (first)->count;
                    (*(csharp2cuda_temp_294) = csharp2cuda_temp_295);
#line 652 "GeometryModule.cs"
                    if ((output)->valid)
                    {
#line 653 "GeometryModule.cs"
#line 653 "GeometryModule.cs"
                        int* csharp2cuda_temp_296 = &((output)->count);
                        (*(csharp2cuda_temp_296) = edge_count);
                    }
#line 654 "GeometryModule.cs"
                    break;
                }
#line 656 "GeometryModule.cs"
            case 11:
#line 657 "GeometryModule.cs"
#line 657 "GeometryModule.cs"
                int csharp2cuda_temp_297 = (first)->count;
#line 657 "GeometryModule.cs"
                bool csharp2cuda_temp_298;
#line 657 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_297) <= (0))))
                {
#line 657 "GeometryModule.cs"
                    int csharp2cuda_temp_299 = (second)->count;
#line 657 "GeometryModule.cs"
                    csharp2cuda_temp_298 = ((csharp2cuda_temp_299) != (1));
                }
                else
                {
#line 657 "GeometryModule.cs"
                    csharp2cuda_temp_298 = true;
                }
                if (csharp2cuda_temp_298)
#line 658 "GeometryModule.cs"
                {
#line 659 "GeometryModule.cs"
#line 659 "GeometryModule.cs"
                    int* csharp2cuda_temp_300 = &((output)->valid);
                    (*(csharp2cuda_temp_300) = 0);
#line 660 "GeometryModule.cs"
                    break;
                }
#line 662 "GeometryModule.cs"
                {
#line 663 "GeometryModule.cs"
                    double point_x = (b)[0];
#line 664 "GeometryModule.cs"
                    double point_y = (b)[1];
#line 665 "GeometryModule.cs"
                    int coincident = 0;
#line 666 "GeometryModule.cs"
                    int vector_count = 0;
#line 667 "GeometryModule.cs"
                    {
#line 667 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 667 "GeometryModule.cs"
                            int csharp2cuda_temp_302 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_302))))
                                break;
#line 668 "GeometryModule.cs"
                            {
#line 669 "GeometryModule.cs"
                                double csharp2cuda_temp_303 = (a)[csharp2cuda_i32_mul(2, index)];
#line 669 "GeometryModule.cs"
                                double x = __dsub_rn(csharp2cuda_temp_303, point_x);
#line 670 "GeometryModule.cs"
                                double csharp2cuda_temp_304 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 670 "GeometryModule.cs"
                                double y = __dsub_rn(csharp2cuda_temp_304, point_y);
#line 671 "GeometryModule.cs"
#line 671 "GeometryModule.cs"
                                bool csharp2cuda_temp_305;
#line 671 "GeometryModule.cs"
                                if (((x) == (0.0)))
                                {
#line 671 "GeometryModule.cs"
                                    csharp2cuda_temp_305 = ((y) == (0.0));
                                }
                                else
                                {
#line 671 "GeometryModule.cs"
                                    csharp2cuda_temp_305 = false;
                                }
                                if (csharp2cuda_temp_305)
                                {
#line 672 "GeometryModule.cs"
#line 672 "GeometryModule.cs"
                                    int* csharp2cuda_temp_306 = &(coincident);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_306));
                                }
                                else
                                {
#line 674 "GeometryModule.cs"
#line 674 "GeometryModule.cs"
                                    int* csharp2cuda_temp_307 = &(vector_count);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                                }
                            }
#line 667 "GeometryModule.cs"
                            int* csharp2cuda_temp_301 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_301));
                        }
                    }
#line 676 "GeometryModule.cs"
                    if (((vector_count) == (0)))
#line 677 "GeometryModule.cs"
                    {
#line 678 "GeometryModule.cs"
#line 678 "GeometryModule.cs"
                        double* csharp2cuda_temp_308 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_308) = 1.0);
#line 679 "GeometryModule.cs"
                        break;
                    }
#line 681 "GeometryModule.cs"
                    int maximum = 0;
#line 682 "GeometryModule.cs"
                    {
#line 682 "GeometryModule.cs"
                        int pivot = 0;
                        while (true)
                        {
#line 682 "GeometryModule.cs"
                            int csharp2cuda_temp_310 = (first)->count;
                            if (!(((pivot) < (csharp2cuda_temp_310))))
                                break;
#line 683 "GeometryModule.cs"
                            {
#line 684 "GeometryModule.cs"
                                double csharp2cuda_temp_311 = (a)[csharp2cuda_i32_mul(2, pivot)];
#line 684 "GeometryModule.cs"
                                double pivot_x = __dsub_rn(csharp2cuda_temp_311, point_x);
#line 685 "GeometryModule.cs"
                                double csharp2cuda_temp_312 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, pivot), 1)];
#line 685 "GeometryModule.cs"
                                double pivot_y = __dsub_rn(csharp2cuda_temp_312, point_y);
#line 686 "GeometryModule.cs"
#line 686 "GeometryModule.cs"
                                bool csharp2cuda_temp_313;
#line 686 "GeometryModule.cs"
                                if (((pivot_x) == (0.0)))
                                {
#line 686 "GeometryModule.cs"
                                    csharp2cuda_temp_313 = ((pivot_y) == (0.0));
                                }
                                else
                                {
#line 686 "GeometryModule.cs"
                                    csharp2cuda_temp_313 = false;
                                }
                                if (csharp2cuda_temp_313)
                                {
#line 687 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_28;
                                }
#line 688 "GeometryModule.cs"
                                int count = 0;
#line 689 "GeometryModule.cs"
                                {
#line 689 "GeometryModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 689 "GeometryModule.cs"
                                        int csharp2cuda_temp_315 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_315))))
                                            break;
#line 690 "GeometryModule.cs"
                                        {
#line 691 "GeometryModule.cs"
                                            double csharp2cuda_temp_316 = (a)[csharp2cuda_i32_mul(2, index)];
#line 691 "GeometryModule.cs"
                                            double x = __dsub_rn(csharp2cuda_temp_316, point_x);
#line 692 "GeometryModule.cs"
                                            double csharp2cuda_temp_317 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
#line 692 "GeometryModule.cs"
                                            double y = __dsub_rn(csharp2cuda_temp_317, point_y);
#line 693 "GeometryModule.cs"
#line 693 "GeometryModule.cs"
                                            bool csharp2cuda_temp_318;
#line 693 "GeometryModule.cs"
                                            if (((x) == (0.0)))
                                            {
#line 693 "GeometryModule.cs"
                                                csharp2cuda_temp_318 = ((y) == (0.0));
                                            }
                                            else
                                            {
#line 693 "GeometryModule.cs"
                                                csharp2cuda_temp_318 = false;
                                            }
                                            if (csharp2cuda_temp_318)
                                            {
#line 694 "GeometryModule.cs"
                                                goto csharp2cuda_for_continue_27;
                                            }
#line 695 "GeometryModule.cs"
                                            double cross = __dsub_rn(__dmul_rn(pivot_x, y), __dmul_rn(pivot_y, x));
#line 696 "GeometryModule.cs"
                                            double dot = __dadd_rn(__dmul_rn(pivot_x, x), __dmul_rn(pivot_y, y));
#line 697 "GeometryModule.cs"
#line 697 "GeometryModule.cs"
                                            bool csharp2cuda_temp_319;
#line 697 "GeometryModule.cs"
                                            if (!(((cross) > (0.0))))
                                            {
#line 697 "GeometryModule.cs"
                                                bool csharp2cuda_temp_320;
#line 697 "GeometryModule.cs"
                                                if (((cross) == (0.0)))
                                                {
#line 697 "GeometryModule.cs"
                                                    csharp2cuda_temp_320 = ((dot) > (0.0));
                                                }
                                                else
                                                {
#line 697 "GeometryModule.cs"
                                                    csharp2cuda_temp_320 = false;
                                                }
#line 697 "GeometryModule.cs"
                                                csharp2cuda_temp_319 = csharp2cuda_temp_320;
                                            }
                                            else
                                            {
#line 697 "GeometryModule.cs"
                                                csharp2cuda_temp_319 = true;
                                            }
                                            if (csharp2cuda_temp_319)
                                            {
#line 698 "GeometryModule.cs"
#line 698 "GeometryModule.cs"
                                                int* csharp2cuda_temp_321 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_321));
                                            }
                                        }
                                        csharp2cuda_for_continue_27:
#line 689 "GeometryModule.cs"
                                        int* csharp2cuda_temp_314 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_314));
                                    }
                                }
#line 700 "GeometryModule.cs"
#line 700 "GeometryModule.cs"
                                int* csharp2cuda_temp_322 = &(maximum);
#line 700 "GeometryModule.cs"
                                int csharp2cuda_temp_323;
#line 700 "GeometryModule.cs"
                                if (((maximum) > (count)))
                                {
#line 700 "GeometryModule.cs"
                                    csharp2cuda_temp_323 = maximum;
                                }
                                else
                                {
#line 700 "GeometryModule.cs"
                                    csharp2cuda_temp_323 = count;
                                }
                                (*(csharp2cuda_temp_322) = csharp2cuda_temp_323);
                            }
                            csharp2cuda_for_continue_28:
#line 682 "GeometryModule.cs"
                            int* csharp2cuda_temp_309 = &(pivot);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                        }
                    }
#line 702 "GeometryModule.cs"
#line 702 "GeometryModule.cs"
                    double* csharp2cuda_temp_324 = &((output)->scalar_value);
#line 703 "GeometryModule.cs"
                    int csharp2cuda_temp_325 = (first)->count;
#line 702 "GeometryModule.cs"
                    double csharp2cuda_temp_326 = __ddiv_rn(((double)(csharp2cuda_i32_sub(csharp2cuda_i32_add(coincident, vector_count), maximum))), ((double)(csharp2cuda_temp_325)));
                    (*(csharp2cuda_temp_324) = csharp2cuda_temp_326);
#line 704 "GeometryModule.cs"
                    break;
                }
#line 706 "GeometryModule.cs"
            case 12:
#line 707 "GeometryModule.cs"
#line 707 "GeometryModule.cs"
                int csharp2cuda_temp_327 = (first)->count;
#line 707 "GeometryModule.cs"
                bool csharp2cuda_temp_328;
#line 707 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_327) <= (0))))
                {
#line 707 "GeometryModule.cs"
                    int csharp2cuda_temp_329 = (second)->count;
#line 707 "GeometryModule.cs"
                    csharp2cuda_temp_328 = ((csharp2cuda_temp_329) <= (0));
                }
                else
                {
#line 707 "GeometryModule.cs"
                    csharp2cuda_temp_328 = true;
                }
                if (csharp2cuda_temp_328)
#line 708 "GeometryModule.cs"
                {
#line 709 "GeometryModule.cs"
#line 709 "GeometryModule.cs"
                    int* csharp2cuda_temp_330 = &((output)->valid);
                    (*(csharp2cuda_temp_330) = 0);
#line 710 "GeometryModule.cs"
                    break;
                }
#line 712 "GeometryModule.cs"
                {
#line 713 "GeometryModule.cs"
                    double directed_left = 0.0;
#line 714 "GeometryModule.cs"
                    {
#line 714 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 714 "GeometryModule.cs"
                            int csharp2cuda_temp_332 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_332))))
                                break;
#line 715 "GeometryModule.cs"
                            {
#line 716 "GeometryModule.cs"
                                double minimum = mathblocks_positive_infinity();
#line 717 "GeometryModule.cs"
                                {
#line 717 "GeometryModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 717 "GeometryModule.cs"
                                        int csharp2cuda_temp_334 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_334))))
                                            break;
#line 718 "GeometryModule.cs"
                                        {
#line 719 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(a, left, b, right);
#line 720 "GeometryModule.cs"
#line 720 "GeometryModule.cs"
                                            double* csharp2cuda_temp_335 = &(minimum);
#line 720 "GeometryModule.cs"
                                            double csharp2cuda_temp_336;
#line 720 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 720 "GeometryModule.cs"
                                                csharp2cuda_temp_336 = minimum;
                                            }
                                            else
                                            {
#line 720 "GeometryModule.cs"
                                                csharp2cuda_temp_336 = distance;
                                            }
                                            (*(csharp2cuda_temp_335) = csharp2cuda_temp_336);
                                        }
#line 717 "GeometryModule.cs"
                                        int* csharp2cuda_temp_333 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_333));
                                    }
                                }
#line 722 "GeometryModule.cs"
#line 722 "GeometryModule.cs"
                                double* csharp2cuda_temp_337 = &(directed_left);
#line 722 "GeometryModule.cs"
                                double csharp2cuda_temp_338;
#line 722 "GeometryModule.cs"
                                if (((directed_left) > (minimum)))
                                {
#line 722 "GeometryModule.cs"
                                    csharp2cuda_temp_338 = directed_left;
                                }
                                else
                                {
#line 722 "GeometryModule.cs"
                                    csharp2cuda_temp_338 = minimum;
                                }
                                (*(csharp2cuda_temp_337) = csharp2cuda_temp_338);
                            }
#line 714 "GeometryModule.cs"
                            int* csharp2cuda_temp_331 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_331));
                        }
                    }
#line 724 "GeometryModule.cs"
                    double directed_right = 0.0;
#line 725 "GeometryModule.cs"
                    {
#line 725 "GeometryModule.cs"
                        int right = 0;
                        while (true)
                        {
#line 725 "GeometryModule.cs"
                            int csharp2cuda_temp_340 = (second)->count;
                            if (!(((right) < (csharp2cuda_temp_340))))
                                break;
#line 726 "GeometryModule.cs"
                            {
#line 727 "GeometryModule.cs"
                                double minimum = mathblocks_positive_infinity();
#line 728 "GeometryModule.cs"
                                {
#line 728 "GeometryModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
#line 728 "GeometryModule.cs"
                                        int csharp2cuda_temp_342 = (first)->count;
                                        if (!(((left) < (csharp2cuda_temp_342))))
                                            break;
#line 729 "GeometryModule.cs"
                                        {
#line 730 "GeometryModule.cs"
                                            double distance = mathblocks_geometry_distance(b, right, a, left);
#line 731 "GeometryModule.cs"
#line 731 "GeometryModule.cs"
                                            double* csharp2cuda_temp_343 = &(minimum);
#line 731 "GeometryModule.cs"
                                            double csharp2cuda_temp_344;
#line 731 "GeometryModule.cs"
                                            if (((minimum) < (distance)))
                                            {
#line 731 "GeometryModule.cs"
                                                csharp2cuda_temp_344 = minimum;
                                            }
                                            else
                                            {
#line 731 "GeometryModule.cs"
                                                csharp2cuda_temp_344 = distance;
                                            }
                                            (*(csharp2cuda_temp_343) = csharp2cuda_temp_344);
                                        }
#line 728 "GeometryModule.cs"
                                        int* csharp2cuda_temp_341 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_341));
                                    }
                                }
#line 733 "GeometryModule.cs"
#line 733 "GeometryModule.cs"
                                double* csharp2cuda_temp_345 = &(directed_right);
#line 733 "GeometryModule.cs"
                                double csharp2cuda_temp_346;
#line 733 "GeometryModule.cs"
                                if (((directed_right) > (minimum)))
                                {
#line 733 "GeometryModule.cs"
                                    csharp2cuda_temp_346 = directed_right;
                                }
                                else
                                {
#line 733 "GeometryModule.cs"
                                    csharp2cuda_temp_346 = minimum;
                                }
                                (*(csharp2cuda_temp_345) = csharp2cuda_temp_346);
                            }
#line 725 "GeometryModule.cs"
                            int* csharp2cuda_temp_339 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_339));
                        }
                    }
#line 735 "GeometryModule.cs"
#line 735 "GeometryModule.cs"
                    double* csharp2cuda_temp_347 = &((output)->scalar_value);
#line 735 "GeometryModule.cs"
                    double csharp2cuda_temp_348;
#line 735 "GeometryModule.cs"
                    if (((directed_left) > (directed_right)))
                    {
#line 735 "GeometryModule.cs"
                        csharp2cuda_temp_348 = directed_left;
                    }
                    else
                    {
#line 735 "GeometryModule.cs"
                        csharp2cuda_temp_348 = directed_right;
                    }
                    (*(csharp2cuda_temp_347) = csharp2cuda_temp_348);
#line 738 "GeometryModule.cs"
                    break;
                }
#line 740 "GeometryModule.cs"
            case 13:
            case 14:
#line 742 "GeometryModule.cs"
#line 742 "GeometryModule.cs"
                int csharp2cuda_temp_349 = (first)->count;
                if (((csharp2cuda_temp_349) <= (0)))
#line 743 "GeometryModule.cs"
                {
#line 744 "GeometryModule.cs"
#line 744 "GeometryModule.cs"
                    int* csharp2cuda_temp_350 = &((output)->valid);
                    (*(csharp2cuda_temp_350) = 0);
#line 745 "GeometryModule.cs"
                    break;
                }
#line 747 "GeometryModule.cs"
                {
#line 748 "GeometryModule.cs"
                    double total = 0.0;
#line 749 "GeometryModule.cs"
                    int csharp2cuda_temp_351;
#line 749 "GeometryModule.cs"
                    if (((opcode) == (13)))
                    {
#line 749 "GeometryModule.cs"
                        csharp2cuda_temp_351 = 1;
                    }
                    else
                    {
#line 749 "GeometryModule.cs"
                        csharp2cuda_temp_351 = 0;
                    }
#line 749 "GeometryModule.cs"
                    int start = csharp2cuda_temp_351;
#line 750 "GeometryModule.cs"
                    {
#line 750 "GeometryModule.cs"
                        int index = start;
                        while (true)
                        {
#line 750 "GeometryModule.cs"
                            int csharp2cuda_temp_353 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_353))))
                                break;
#line 751 "GeometryModule.cs"
                            {
#line 752 "GeometryModule.cs"
                                int csharp2cuda_temp_354;
#line 752 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 752 "GeometryModule.cs"
                                    csharp2cuda_temp_354 = csharp2cuda_i32_sub(index, 1);
                                }
                                else
                                {
#line 752 "GeometryModule.cs"
                                    csharp2cuda_temp_354 = index;
                                }
#line 752 "GeometryModule.cs"
                                int previous = csharp2cuda_temp_354;
#line 753 "GeometryModule.cs"
                                int csharp2cuda_temp_355;
#line 753 "GeometryModule.cs"
                                if (((opcode) == (13)))
                                {
#line 753 "GeometryModule.cs"
                                    csharp2cuda_temp_355 = index;
                                }
                                else
                                {
#line 753 "GeometryModule.cs"
                                    int csharp2cuda_temp_356 = (first)->count;
#line 753 "GeometryModule.cs"
                                    csharp2cuda_temp_355 = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_356);
                                }
#line 753 "GeometryModule.cs"
                                int next = csharp2cuda_temp_355;
#line 754 "GeometryModule.cs"
#line 754 "GeometryModule.cs"
                                double* csharp2cuda_temp_357 = &(total);
#line 754 "GeometryModule.cs"
                                double csharp2cuda_temp_358 = *(csharp2cuda_temp_357);
#line 754 "GeometryModule.cs"
                                double csharp2cuda_temp_359 = mathblocks_geometry_distance(a, previous, a, next);
                                (*(csharp2cuda_temp_357) = __dadd_rn(csharp2cuda_temp_358, csharp2cuda_temp_359));
                            }
#line 750 "GeometryModule.cs"
                            int* csharp2cuda_temp_352 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_352));
                        }
                    }
#line 756 "GeometryModule.cs"
#line 756 "GeometryModule.cs"
                    double* csharp2cuda_temp_360 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_360) = total);
#line 757 "GeometryModule.cs"
                    break;
                }
#line 759 "GeometryModule.cs"
            case 15:
#line 760 "GeometryModule.cs"
#line 760 "GeometryModule.cs"
                int csharp2cuda_temp_361 = (first)->count;
#line 760 "GeometryModule.cs"
                bool csharp2cuda_temp_362;
#line 760 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_361) != (1))))
                {
#line 760 "GeometryModule.cs"
                    int csharp2cuda_temp_363 = (second)->count;
#line 760 "GeometryModule.cs"
                    csharp2cuda_temp_362 = ((csharp2cuda_temp_363) != (2));
                }
                else
                {
#line 760 "GeometryModule.cs"
                    csharp2cuda_temp_362 = true;
                }
                if (csharp2cuda_temp_362)
#line 761 "GeometryModule.cs"
                {
#line 762 "GeometryModule.cs"
#line 762 "GeometryModule.cs"
                    int* csharp2cuda_temp_364 = &((output)->valid);
                    (*(csharp2cuda_temp_364) = 0);
#line 763 "GeometryModule.cs"
                    break;
                }
#line 765 "GeometryModule.cs"
#line 765 "GeometryModule.cs"
                double* csharp2cuda_temp_365 = &((output)->scalar_value);
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_366 = (a)[0];
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_367 = (a)[1];
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_368 = (b)[0];
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_369 = (b)[1];
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_370 = (b)[2];
#line 766 "GeometryModule.cs"
                double csharp2cuda_temp_371 = (b)[3];
                (*(csharp2cuda_temp_365) = mathblocks_geometry_point_to_segment(csharp2cuda_temp_366, csharp2cuda_temp_367, csharp2cuda_temp_368, csharp2cuda_temp_369, csharp2cuda_temp_370, csharp2cuda_temp_371));
#line 767 "GeometryModule.cs"
                break;
#line 768 "GeometryModule.cs"
            case 16:
            case 17:
#line 770 "GeometryModule.cs"
#line 770 "GeometryModule.cs"
                int csharp2cuda_temp_372 = (first)->count;
                if (((csharp2cuda_temp_372) <= (0)))
#line 771 "GeometryModule.cs"
                {
#line 772 "GeometryModule.cs"
#line 772 "GeometryModule.cs"
                    int* csharp2cuda_temp_373 = &((output)->valid);
                    (*(csharp2cuda_temp_373) = 0);
#line 773 "GeometryModule.cs"
                    break;
                }
#line 775 "GeometryModule.cs"
                {
#line 776 "GeometryModule.cs"
                    double twice_area = 0.0;
#line 777 "GeometryModule.cs"
                    {
#line 777 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 777 "GeometryModule.cs"
                            int csharp2cuda_temp_375 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_375))))
                                break;
#line 778 "GeometryModule.cs"
                            {
#line 779 "GeometryModule.cs"
                                int csharp2cuda_temp_376 = (first)->count;
#line 779 "GeometryModule.cs"
                                int next = csharp2cuda_i32_rem(csharp2cuda_i32_add(index, 1), csharp2cuda_temp_376);
#line 780 "GeometryModule.cs"
#line 780 "GeometryModule.cs"
                                double* csharp2cuda_temp_377 = &(twice_area);
#line 780 "GeometryModule.cs"
                                double csharp2cuda_temp_378 = *(csharp2cuda_temp_377);
#line 780 "GeometryModule.cs"
                                double csharp2cuda_temp_379 = (a)[csharp2cuda_i32_mul(2, index)];
#line 780 "GeometryModule.cs"
                                double csharp2cuda_temp_380 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, next), 1)];
#line 781 "GeometryModule.cs"
                                double csharp2cuda_temp_381 = (a)[csharp2cuda_i32_mul(2, next)];
#line 781 "GeometryModule.cs"
                                double csharp2cuda_temp_382 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                (*(csharp2cuda_temp_377) = __dadd_rn(csharp2cuda_temp_378, __dsub_rn(__dmul_rn(csharp2cuda_temp_379, csharp2cuda_temp_380), __dmul_rn(csharp2cuda_temp_381, csharp2cuda_temp_382))));
                            }
#line 777 "GeometryModule.cs"
                            int* csharp2cuda_temp_374 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_374));
                        }
                    }
#line 783 "GeometryModule.cs"
#line 783 "GeometryModule.cs"
                    double* csharp2cuda_temp_383 = &((output)->scalar_value);
#line 783 "GeometryModule.cs"
                    double csharp2cuda_temp_384;
#line 783 "GeometryModule.cs"
                    if (((opcode) == (16)))
                    {
#line 783 "GeometryModule.cs"
                        double csharp2cuda_temp_385 = __ddiv_rn(twice_area, 2.0);
#line 783 "GeometryModule.cs"
                        csharp2cuda_temp_384 = fabs(csharp2cuda_temp_385);
                    }
                    else
                    {
#line 783 "GeometryModule.cs"
                        csharp2cuda_temp_384 = __ddiv_rn(twice_area, 2.0);
                    }
                    (*(csharp2cuda_temp_383) = csharp2cuda_temp_384);
#line 784 "GeometryModule.cs"
                    break;
                }
#line 786 "GeometryModule.cs"
            case 18:
#line 787 "GeometryModule.cs"
#line 787 "GeometryModule.cs"
                int csharp2cuda_temp_386 = (first)->count;
#line 787 "GeometryModule.cs"
                bool csharp2cuda_temp_387;
#line 787 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_386) < (3))))
                {
#line 787 "GeometryModule.cs"
                    int csharp2cuda_temp_388 = (second)->count;
#line 787 "GeometryModule.cs"
                    csharp2cuda_temp_387 = ((csharp2cuda_temp_388) != (1));
                }
                else
                {
#line 787 "GeometryModule.cs"
                    csharp2cuda_temp_387 = true;
                }
                if (csharp2cuda_temp_387)
#line 788 "GeometryModule.cs"
                {
#line 789 "GeometryModule.cs"
#line 789 "GeometryModule.cs"
                    int* csharp2cuda_temp_389 = &((output)->valid);
                    (*(csharp2cuda_temp_389) = 0);
#line 790 "GeometryModule.cs"
                    break;
                }
#line 792 "GeometryModule.cs"
                {
#line 793 "GeometryModule.cs"
                    int containing = 0;
#line 794 "GeometryModule.cs"
                    int total = 0;
#line 795 "GeometryModule.cs"
                    double csharp2cuda_temp_390_storage[3];
                    double* coordinates = csharp2cuda_temp_390_storage;
#line 796 "GeometryModule.cs"
                    {
#line 796 "GeometryModule.cs"
                        int one = 0;
                        while (true)
                        {
#line 796 "GeometryModule.cs"
                            int csharp2cuda_temp_392 = (first)->count;
                            if (!(((one) < (csharp2cuda_temp_392))))
                                break;
#line 797 "GeometryModule.cs"
                            {
#line 797 "GeometryModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
#line 797 "GeometryModule.cs"
                                    int csharp2cuda_temp_394 = (first)->count;
                                    if (!(((two) < (csharp2cuda_temp_394))))
                                        break;
#line 798 "GeometryModule.cs"
                                    {
#line 798 "GeometryModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
#line 798 "GeometryModule.cs"
                                            int csharp2cuda_temp_396 = (first)->count;
                                            if (!(((three) < (csharp2cuda_temp_396))))
                                                break;
#line 799 "GeometryModule.cs"
                                            {
#line 800 "GeometryModule.cs"
#line 800 "GeometryModule.cs"
                                                int* csharp2cuda_temp_397 = &(total);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_397));
#line 801 "GeometryModule.cs"
#line 802 "GeometryModule.cs"
                                                double csharp2cuda_temp_398 = (b)[0];
#line 802 "GeometryModule.cs"
                                                double csharp2cuda_temp_399 = (b)[1];
#line 803 "GeometryModule.cs"
                                                double csharp2cuda_temp_400 = (a)[csharp2cuda_i32_mul(2, one)];
#line 803 "GeometryModule.cs"
                                                double csharp2cuda_temp_401 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, one), 1)];
#line 804 "GeometryModule.cs"
                                                double csharp2cuda_temp_402 = (a)[csharp2cuda_i32_mul(2, two)];
#line 804 "GeometryModule.cs"
                                                double csharp2cuda_temp_403 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, two), 1)];
#line 805 "GeometryModule.cs"
                                                double csharp2cuda_temp_404 = (a)[csharp2cuda_i32_mul(2, three)];
#line 805 "GeometryModule.cs"
                                                double csharp2cuda_temp_405 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, three), 1)];
                                                mathblocks_geometry_barycentric(csharp2cuda_temp_398, csharp2cuda_temp_399, csharp2cuda_temp_400, csharp2cuda_temp_401, csharp2cuda_temp_402, csharp2cuda_temp_403, csharp2cuda_temp_404, csharp2cuda_temp_405, coordinates);
#line 807 "GeometryModule.cs"
#line 807 "GeometryModule.cs"
                                                double csharp2cuda_temp_406 = (coordinates)[0];
#line 807 "GeometryModule.cs"
                                                bool csharp2cuda_temp_407;
#line 807 "GeometryModule.cs"
                                                if (((csharp2cuda_temp_406) >= (0.0)))
                                                {
#line 807 "GeometryModule.cs"
                                                    double csharp2cuda_temp_408 = (coordinates)[0];
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_407 = ((csharp2cuda_temp_408) <= (1.0));
                                                }
                                                else
                                                {
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_407 = false;
                                                }
#line 807 "GeometryModule.cs"
                                                bool csharp2cuda_temp_409;
#line 807 "GeometryModule.cs"
                                                if (csharp2cuda_temp_407)
                                                {
#line 808 "GeometryModule.cs"
                                                    double csharp2cuda_temp_410 = (coordinates)[1];
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_409 = ((csharp2cuda_temp_410) >= (0.0));
                                                }
                                                else
                                                {
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_409 = false;
                                                }
#line 807 "GeometryModule.cs"
                                                bool csharp2cuda_temp_411;
#line 807 "GeometryModule.cs"
                                                if (csharp2cuda_temp_409)
                                                {
#line 808 "GeometryModule.cs"
                                                    double csharp2cuda_temp_412 = (coordinates)[1];
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_411 = ((csharp2cuda_temp_412) <= (1.0));
                                                }
                                                else
                                                {
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_411 = false;
                                                }
#line 807 "GeometryModule.cs"
                                                bool csharp2cuda_temp_413;
#line 807 "GeometryModule.cs"
                                                if (csharp2cuda_temp_411)
                                                {
#line 809 "GeometryModule.cs"
                                                    double csharp2cuda_temp_414 = (coordinates)[2];
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_413 = ((csharp2cuda_temp_414) >= (0.0));
                                                }
                                                else
                                                {
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_413 = false;
                                                }
#line 807 "GeometryModule.cs"
                                                bool csharp2cuda_temp_415;
#line 807 "GeometryModule.cs"
                                                if (csharp2cuda_temp_413)
                                                {
#line 809 "GeometryModule.cs"
                                                    double csharp2cuda_temp_416 = (coordinates)[2];
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_415 = ((csharp2cuda_temp_416) <= (1.0));
                                                }
                                                else
                                                {
#line 807 "GeometryModule.cs"
                                                    csharp2cuda_temp_415 = false;
                                                }
                                                if (csharp2cuda_temp_415)
#line 810 "GeometryModule.cs"
                                                {
#line 811 "GeometryModule.cs"
#line 811 "GeometryModule.cs"
                                                    int* csharp2cuda_temp_417 = &(containing);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_417));
                                                }
                                            }
#line 798 "GeometryModule.cs"
                                            int* csharp2cuda_temp_395 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_395));
                                        }
                                    }
#line 797 "GeometryModule.cs"
                                    int* csharp2cuda_temp_393 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_393));
                                }
                            }
#line 796 "GeometryModule.cs"
                            int* csharp2cuda_temp_391 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_391));
                        }
                    }
#line 814 "GeometryModule.cs"
#line 814 "GeometryModule.cs"
                    double* csharp2cuda_temp_418 = &((output)->scalar_value);
#line 814 "GeometryModule.cs"
                    double csharp2cuda_temp_419 = __ddiv_rn(((double)(containing)), ((double)(total)));
                    (*(csharp2cuda_temp_418) = csharp2cuda_temp_419);
#line 815 "GeometryModule.cs"
                    break;
                }
#line 817 "GeometryModule.cs"
            case 19:
#line 818 "GeometryModule.cs"
#line 818 "GeometryModule.cs"
                int* csharp2cuda_temp_420 = &((output)->rows);
#line 818 "GeometryModule.cs"
                int csharp2cuda_temp_421 = (first)->rows;
                (*(csharp2cuda_temp_420) = csharp2cuda_temp_421);
#line 819 "GeometryModule.cs"
#line 819 "GeometryModule.cs"
                int* csharp2cuda_temp_422 = &((output)->count);
#line 819 "GeometryModule.cs"
                int csharp2cuda_temp_423 = (first)->rows;
                (*(csharp2cuda_temp_422) = csharp2cuda_temp_423);
#line 820 "GeometryModule.cs"
#line 820 "GeometryModule.cs"
                int csharp2cuda_temp_424 = (first)->columns;
#line 820 "GeometryModule.cs"
                bool csharp2cuda_temp_425;
#line 820 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_424) != (2))))
                {
#line 820 "GeometryModule.cs"
                    int csharp2cuda_temp_426 = (first)->rows;
#line 820 "GeometryModule.cs"
                    bool csharp2cuda_temp_427 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_426)));
#line 820 "GeometryModule.cs"
                    csharp2cuda_temp_425 = (!(csharp2cuda_temp_427));
                }
                else
                {
#line 820 "GeometryModule.cs"
                    csharp2cuda_temp_425 = true;
                }
                if (csharp2cuda_temp_425)
#line 821 "GeometryModule.cs"
                {
#line 822 "GeometryModule.cs"
#line 822 "GeometryModule.cs"
                    int* csharp2cuda_temp_428 = &((output)->valid);
                    (*(csharp2cuda_temp_428) = 0);
#line 823 "GeometryModule.cs"
                    break;
                }
#line 825 "GeometryModule.cs"
                {
#line 825 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 825 "GeometryModule.cs"
                        int csharp2cuda_temp_430 = (first)->rows;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_430, 2)))))
                            break;
#line 826 "GeometryModule.cs"
#line 826 "GeometryModule.cs"
                        double* csharp2cuda_temp_431 = &((result)[index]);
#line 826 "GeometryModule.cs"
                        double csharp2cuda_temp_432 = (a)[index];
                        (*(csharp2cuda_temp_431) = csharp2cuda_temp_432);
#line 825 "GeometryModule.cs"
                        int* csharp2cuda_temp_429 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_429));
                    }
                }
#line 827 "GeometryModule.cs"
                break;
#line 828 "GeometryModule.cs"
            case 20:
#line 829 "GeometryModule.cs"
#line 829 "GeometryModule.cs"
                int csharp2cuda_temp_433 = (first)->count;
#line 829 "GeometryModule.cs"
                bool csharp2cuda_temp_434 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_433, 2);
                if ((!(csharp2cuda_temp_434)))
                {
#line 830 "GeometryModule.cs"
                    break;
                }
#line 831 "GeometryModule.cs"
#line 831 "GeometryModule.cs"
                int csharp2cuda_temp_435 = (first)->count;
                if (((csharp2cuda_temp_435) <= (0)))
#line 832 "GeometryModule.cs"
                {
#line 833 "GeometryModule.cs"
#line 833 "GeometryModule.cs"
                    int* csharp2cuda_temp_436 = &((output)->valid);
                    (*(csharp2cuda_temp_436) = 0);
#line 834 "GeometryModule.cs"
                    break;
                }
#line 836 "GeometryModule.cs"
                {
#line 836 "GeometryModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 836 "GeometryModule.cs"
                        int csharp2cuda_temp_438 = (first)->count;
                        if (!(((index) < (csharp2cuda_i32_mul(csharp2cuda_temp_438, 2)))))
                            break;
#line 837 "GeometryModule.cs"
#line 837 "GeometryModule.cs"
                        double* csharp2cuda_temp_439 = &((result)[index]);
#line 837 "GeometryModule.cs"
                        double csharp2cuda_temp_440 = (a)[index];
                        (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
#line 836 "GeometryModule.cs"
                        int* csharp2cuda_temp_437 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_437));
                    }
                }
#line 838 "GeometryModule.cs"
                break;
#line 839 "GeometryModule.cs"
            case 21:
#line 840 "GeometryModule.cs"
#line 840 "GeometryModule.cs"
                int csharp2cuda_temp_441 = (first)->count;
#line 840 "GeometryModule.cs"
                bool csharp2cuda_temp_442;
#line 840 "GeometryModule.cs"
                if (!(((csharp2cuda_temp_441) <= (0))))
                {
#line 840 "GeometryModule.cs"
                    csharp2cuda_temp_442 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 840 "GeometryModule.cs"
                    csharp2cuda_temp_442 = true;
                }
                if (csharp2cuda_temp_442)
#line 841 "GeometryModule.cs"
                {
#line 842 "GeometryModule.cs"
#line 842 "GeometryModule.cs"
                    int* csharp2cuda_temp_443 = &((output)->valid);
                    (*(csharp2cuda_temp_443) = 0);
#line 843 "GeometryModule.cs"
                    break;
                }
#line 845 "GeometryModule.cs"
#line 845 "GeometryModule.cs"
                int csharp2cuda_temp_444 = (first)->count;
                if (((csharp2cuda_temp_444) == (1)))
#line 846 "GeometryModule.cs"
                {
#line 847 "GeometryModule.cs"
#line 847 "GeometryModule.cs"
                    bool csharp2cuda_temp_445 = mathblocks_sequence_set_vector_shape(output, 0);
                    if ((!(csharp2cuda_temp_445)))
                    {
#line 848 "GeometryModule.cs"
                        break;
                    }
#line 849 "GeometryModule.cs"
                    break;
                }
#line 851 "GeometryModule.cs"
                {
#line 852 "GeometryModule.cs"
                    int vertex_count = (first)->count;
#line 854 "GeometryModule.cs"
#line 854 "GeometryModule.cs"
                    bool csharp2cuda_temp_446 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(vertex_count, 1));
                    if ((!(csharp2cuda_temp_446)))
                    {
#line 855 "GeometryModule.cs"
                        break;
                    }
#line 856 "GeometryModule.cs"
                    int edge_capacity = csharp2cuda_i32_div(csharp2cuda_i32_mul(vertex_count, csharp2cuda_i32_sub(vertex_count, 1)), 2);
#line 857 "GeometryModule.cs"
                    MathBlockGeometryEdge* edges = ((MathBlockGeometryEdge*)(scratch));
#line 858 "GeometryModule.cs"
                    int edge_count = 0;
#line 859 "GeometryModule.cs"
                    {
#line 859 "GeometryModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (vertex_count))))
                                break;
#line 860 "GeometryModule.cs"
                            {
#line 860 "GeometryModule.cs"
                                int right = csharp2cuda_i32_add(left, 1);
                                while (true)
                                {
                                    if (!(((right) < (vertex_count))))
                                        break;
#line 861 "GeometryModule.cs"
                                    {
#line 862 "GeometryModule.cs"
#line 862 "GeometryModule.cs"
                                        int* csharp2cuda_temp_449 = &(((edges)[edge_count]).from);
                                        (*(csharp2cuda_temp_449) = left);
#line 863 "GeometryModule.cs"
#line 863 "GeometryModule.cs"
                                        int* csharp2cuda_temp_450 = &(((edges)[edge_count]).to);
                                        (*(csharp2cuda_temp_450) = right);
#line 864 "GeometryModule.cs"
#line 864 "GeometryModule.cs"
                                        double* csharp2cuda_temp_451 = &(((edges)[edge_count]).weight);
#line 864 "GeometryModule.cs"
                                        double csharp2cuda_temp_452 = mathblocks_geometry_distance(a, left, a, right);
                                        (*(csharp2cuda_temp_451) = csharp2cuda_temp_452);
#line 865 "GeometryModule.cs"
#line 865 "GeometryModule.cs"
                                        int* csharp2cuda_temp_453 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_453));
                                    }
#line 860 "GeometryModule.cs"
                                    int* csharp2cuda_temp_448 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
                                }
                            }
#line 859 "GeometryModule.cs"
                            int* csharp2cuda_temp_447 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_447));
                        }
                    }
#line 867 "GeometryModule.cs"
                    {
#line 867 "GeometryModule.cs"
                        int index = 1;
                        while (true)
                        {
                            if (!(((index) < (edge_count))))
                                break;
#line 868 "GeometryModule.cs"
                            {
#line 869 "GeometryModule.cs"
                                MathBlockGeometryEdge value = (edges)[index];
#line 870 "GeometryModule.cs"
                                int position = index;
#line 871 "GeometryModule.cs"
                                while (true)
                                {
#line 871 "GeometryModule.cs"
                                    bool csharp2cuda_temp_455;
#line 871 "GeometryModule.cs"
                                    if (((position) > (0)))
                                    {
#line 871 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_456 = &(value);
#line 871 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_457 = &((edges)[csharp2cuda_i32_sub(position, 1)]);
#line 871 "GeometryModule.cs"
                                        csharp2cuda_temp_455 = mathblocks_geometry_edge_less(csharp2cuda_temp_456, csharp2cuda_temp_457);
                                    }
                                    else
                                    {
#line 871 "GeometryModule.cs"
                                        csharp2cuda_temp_455 = false;
                                    }
                                    if (!(csharp2cuda_temp_455))
                                        break;
#line 872 "GeometryModule.cs"
                                    {
#line 873 "GeometryModule.cs"
#line 873 "GeometryModule.cs"
                                        MathBlockGeometryEdge* csharp2cuda_temp_458 = &((edges)[position]);
#line 873 "GeometryModule.cs"
                                        MathBlockGeometryEdge csharp2cuda_temp_459 = (edges)[csharp2cuda_i32_sub(position, 1)];
                                        (*(csharp2cuda_temp_458) = csharp2cuda_temp_459);
#line 874 "GeometryModule.cs"
#line 874 "GeometryModule.cs"
                                        int* csharp2cuda_temp_460 = &(position);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_460));
                                    }
                                }
#line 876 "GeometryModule.cs"
#line 876 "GeometryModule.cs"
                                MathBlockGeometryEdge* csharp2cuda_temp_461 = &((edges)[position]);
                                (*(csharp2cuda_temp_461) = value);
                            }
#line 867 "GeometryModule.cs"
                            int* csharp2cuda_temp_454 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_454));
                        }
                    }
#line 878 "GeometryModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(edges, edge_capacity)));
#line 879 "GeometryModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 880 "GeometryModule.cs"
                    {
#line 880 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 881 "GeometryModule.cs"
                            {
#line 882 "GeometryModule.cs"
#line 882 "GeometryModule.cs"
                                int* csharp2cuda_temp_463 = &((parent)[index]);
                                (*(csharp2cuda_temp_463) = index);
#line 883 "GeometryModule.cs"
#line 883 "GeometryModule.cs"
                                unsigned char* csharp2cuda_temp_464 = &((rank)[index]);
                                (*(csharp2cuda_temp_464) = ((unsigned char)(0)));
                            }
#line 880 "GeometryModule.cs"
                            int* csharp2cuda_temp_462 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_462));
                        }
                    }
#line 885 "GeometryModule.cs"
                    int selected = 0;
#line 886 "GeometryModule.cs"
                    {
#line 886 "GeometryModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 886 "GeometryModule.cs"
                            bool csharp2cuda_temp_466;
#line 886 "GeometryModule.cs"
                            if (((index) < (edge_count)))
                            {
#line 886 "GeometryModule.cs"
                                csharp2cuda_temp_466 = ((selected) < (csharp2cuda_i32_sub(vertex_count, 1)));
                            }
                            else
                            {
#line 886 "GeometryModule.cs"
                                csharp2cuda_temp_466 = false;
                            }
                            if (!(csharp2cuda_temp_466))
                                break;
#line 887 "GeometryModule.cs"
                            {
#line 888 "GeometryModule.cs"
                                int csharp2cuda_temp_467 = ((edges)[index]).from;
#line 888 "GeometryModule.cs"
                                int left = mathblocks_geometry_find(parent, csharp2cuda_temp_467);
#line 889 "GeometryModule.cs"
                                int csharp2cuda_temp_468 = ((edges)[index]).to;
#line 889 "GeometryModule.cs"
                                int right = mathblocks_geometry_find(parent, csharp2cuda_temp_468);
#line 890 "GeometryModule.cs"
                                if (((left) == (right)))
                                {
#line 891 "GeometryModule.cs"
                                    goto csharp2cuda_for_continue_44;
                                }
#line 892 "GeometryModule.cs"
#line 892 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_469 = (rank)[left];
#line 892 "GeometryModule.cs"
                                unsigned char csharp2cuda_temp_470 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_469))) < (((int)(csharp2cuda_temp_470)))))
                                {
#line 893 "GeometryModule.cs"
#line 893 "GeometryModule.cs"
                                    int* csharp2cuda_temp_471 = &((parent)[left]);
                                    (*(csharp2cuda_temp_471) = right);
                                }
                                else
                                {
#line 894 "GeometryModule.cs"
#line 894 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_472 = (rank)[left];
#line 894 "GeometryModule.cs"
                                    unsigned char csharp2cuda_temp_473 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_472))) > (((int)(csharp2cuda_temp_473)))))
                                    {
#line 895 "GeometryModule.cs"
#line 895 "GeometryModule.cs"
                                        int* csharp2cuda_temp_474 = &((parent)[right]);
                                        (*(csharp2cuda_temp_474) = left);
                                    }
                                    else
#line 897 "GeometryModule.cs"
                                    {
#line 898 "GeometryModule.cs"
#line 898 "GeometryModule.cs"
                                        int* csharp2cuda_temp_475 = &((parent)[right]);
                                        (*(csharp2cuda_temp_475) = left);
#line 899 "GeometryModule.cs"
#line 899 "GeometryModule.cs"
                                        unsigned char* csharp2cuda_temp_476 = &((rank)[left]);
                                        (*(csharp2cuda_temp_476))++;
                                    }
                                }
#line 901 "GeometryModule.cs"
#line 901 "GeometryModule.cs"
                                int* csharp2cuda_temp_477 = &(selected);
#line 901 "GeometryModule.cs"
                                int csharp2cuda_temp_478 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
#line 901 "GeometryModule.cs"
                                double* csharp2cuda_temp_479 = &((result)[csharp2cuda_temp_478]);
#line 901 "GeometryModule.cs"
                                double csharp2cuda_temp_480 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_479) = csharp2cuda_temp_480);
                            }
                            csharp2cuda_for_continue_44:
#line 886 "GeometryModule.cs"
                            int* csharp2cuda_temp_465 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_465));
                        }
                    }
#line 903 "GeometryModule.cs"
                    break;
                }
        }
#line 906 "GeometryModule.cs"
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_481 = (output)->valid;
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_482;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_481)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_482 = ((opcode) != (0));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_482 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_483;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_482)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_483 = ((opcode) != (1));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_483 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_484;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_483)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_484 = ((opcode) != (3));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_484 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_485;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_484)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_485 = ((opcode) != (4));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_485 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_486;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_485)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_486 = ((opcode) != (5));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_486 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_487;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_486)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_487 = ((opcode) != (10));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_487 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_488;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_487)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_488 = ((opcode) != (19));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_488 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_489;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_488)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_489 = ((opcode) != (20));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_489 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_490;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_489)
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_490 = ((opcode) != (21));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_490 = false;
        }
#line 906 "GeometryModule.cs"
        bool csharp2cuda_temp_491;
#line 906 "GeometryModule.cs"
        if (csharp2cuda_temp_490)
        {
#line 909 "GeometryModule.cs"
            double csharp2cuda_temp_492 = (output)->scalar_value;
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_491 = (!(isfinite(csharp2cuda_temp_492)));
        }
        else
        {
#line 906 "GeometryModule.cs"
            csharp2cuda_temp_491 = false;
        }
        if (csharp2cuda_temp_491)
#line 910 "GeometryModule.cs"
        {
#line 911 "GeometryModule.cs"
#line 911 "GeometryModule.cs"
            int* csharp2cuda_temp_493 = &((output)->valid);
            (*(csharp2cuda_temp_493) = 0);
        }
    }
}

#line 59 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance(
    const double* left,
    int left_index,
    const double* right,
    int right_index)
#line 65 "GeometryModule.cs"
{
#line 66 "GeometryModule.cs"
#line 67 "GeometryModule.cs"
    double csharp2cuda_temp_0 = (left)[csharp2cuda_i32_mul(2, left_index)];
#line 68 "GeometryModule.cs"
    double csharp2cuda_temp_1 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left_index), 1)];
#line 69 "GeometryModule.cs"
    double csharp2cuda_temp_2 = (right)[csharp2cuda_i32_mul(2, right_index)];
#line 70 "GeometryModule.cs"
    double csharp2cuda_temp_3 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right_index), 1)];
    return mathblocks_geometry_distance_coordinates(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2, csharp2cuda_temp_3);
}

#line 47 "GeometryModule.cs"
__device__ double mathblocks_geometry_distance_coordinates(
    double left_x,
    double left_y,
    double right_x,
    double right_y)
#line 53 "GeometryModule.cs"
{
#line 54 "GeometryModule.cs"
    double x = __dsub_rn(left_x, right_x);
#line 55 "GeometryModule.cs"
    double y = __dsub_rn(left_y, right_y);
#line 56 "GeometryModule.cs"
    return mathblocks_square_root(__dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y)));
}

#line 225 "GeometryModule.cs"
__device__ bool mathblocks_geometry_edge_less(
    const MathBlockGeometryEdge* left,
    const MathBlockGeometryEdge* right)
#line 229 "GeometryModule.cs"
{
#line 230 "GeometryModule.cs"
#line 230 "GeometryModule.cs"
    double csharp2cuda_temp_0 = (*(left)).weight;
#line 230 "GeometryModule.cs"
    double csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 231 "GeometryModule.cs"
        return true;
    }
#line 232 "GeometryModule.cs"
#line 232 "GeometryModule.cs"
    double csharp2cuda_temp_2 = (*(right)).weight;
#line 232 "GeometryModule.cs"
    double csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 233 "GeometryModule.cs"
        return false;
    }
#line 234 "GeometryModule.cs"
#line 234 "GeometryModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 234 "GeometryModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 235 "GeometryModule.cs"
        return true;
    }
#line 236 "GeometryModule.cs"
#line 236 "GeometryModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 236 "GeometryModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 237 "GeometryModule.cs"
        return false;
    }
#line 238 "GeometryModule.cs"
#line 238 "GeometryModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 238 "GeometryModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 214 "GeometryModule.cs"
__device__ int mathblocks_geometry_find(int* parent, int value)
#line 216 "GeometryModule.cs"
{
#line 217 "GeometryModule.cs"
    while (true)
    {
#line 217 "GeometryModule.cs"
        int csharp2cuda_temp_0 = (parent)[value];
        if (!(((csharp2cuda_temp_0) != (value))))
            break;
#line 218 "GeometryModule.cs"
        {
#line 219 "GeometryModule.cs"
#line 219 "GeometryModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[value]);
#line 219 "GeometryModule.cs"
            int csharp2cuda_temp_2 = (parent)[value];
#line 219 "GeometryModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 220 "GeometryModule.cs"
#line 220 "GeometryModule.cs"
            int* csharp2cuda_temp_4 = &(value);
#line 220 "GeometryModule.cs"
            int csharp2cuda_temp_5 = (parent)[value];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 222 "GeometryModule.cs"
    return value;
}

#line 174 "GeometryModule.cs"
__device__ bool mathblocks_geometry_point_less(
    const double* points,
    int left,
    int right)
#line 179 "GeometryModule.cs"
{
#line 180 "GeometryModule.cs"
    double left_x = (points)[csharp2cuda_i32_mul(2, left)];
#line 181 "GeometryModule.cs"
    double right_x = (points)[csharp2cuda_i32_mul(2, right)];
#line 182 "GeometryModule.cs"
    if (((left_x) < (right_x)))
    {
#line 183 "GeometryModule.cs"
        return true;
    }
#line 184 "GeometryModule.cs"
    if (((right_x) < (left_x)))
    {
#line 185 "GeometryModule.cs"
        return false;
    }
#line 186 "GeometryModule.cs"
    double left_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, left), 1)];
#line 187 "GeometryModule.cs"
    double right_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, right), 1)];
#line 188 "GeometryModule.cs"
    if (((left_y) < (right_y)))
    {
#line 189 "GeometryModule.cs"
        return true;
    }
#line 190 "GeometryModule.cs"
    if (((right_y) < (left_y)))
    {
#line 191 "GeometryModule.cs"
        return false;
    }
#line 192 "GeometryModule.cs"
    return ((left) < (right));
}

#line 86 "GeometryModule.cs"
__device__ double mathblocks_geometry_point_to_segment(
    double point_x,
    double point_y,
    double start_x,
    double start_y,
    double end_x,
    double end_y)
#line 94 "GeometryModule.cs"
{
#line 95 "GeometryModule.cs"
    double x = __dsub_rn(end_x, start_x);
#line 96 "GeometryModule.cs"
    double y = __dsub_rn(end_y, start_y);
#line 97 "GeometryModule.cs"
    double length_square = __dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y));
#line 98 "GeometryModule.cs"
    if (((length_square) == (0.0)))
    {
#line 99 "GeometryModule.cs"
        return mathblocks_geometry_distance_coordinates(point_x, point_y, start_x, start_y);
    }
#line 100 "GeometryModule.cs"
    double projection = __ddiv_rn(__dadd_rn(__dmul_rn(__dsub_rn(point_x, start_x), x), __dmul_rn(__dsub_rn(point_y, start_y), y)), length_square);
#line 102 "GeometryModule.cs"
#line 102 "GeometryModule.cs"
    double* csharp2cuda_temp_0 = &(projection);
#line 102 "GeometryModule.cs"
    double csharp2cuda_temp_1;
#line 102 "GeometryModule.cs"
    if (((projection) < (0.0)))
    {
#line 102 "GeometryModule.cs"
        csharp2cuda_temp_1 = 0.0;
    }
    else
    {
#line 102 "GeometryModule.cs"
        double csharp2cuda_temp_2;
#line 102 "GeometryModule.cs"
        if (((projection) > (1.0)))
        {
#line 102 "GeometryModule.cs"
            csharp2cuda_temp_2 = 1.0;
        }
        else
        {
#line 102 "GeometryModule.cs"
            csharp2cuda_temp_2 = projection;
        }
#line 102 "GeometryModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
    }
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 103 "GeometryModule.cs"
    return mathblocks_geometry_distance_coordinates(point_x, point_y, __dadd_rn(start_x, __dmul_rn(projection, x)), __dadd_rn(start_y, __dmul_rn(projection, y)));
}

#line 195 "GeometryModule.cs"
__device__ void mathblocks_geometry_sort_indices(
    const double* points,
    int count,
    int* indices)
#line 200 "GeometryModule.cs"
{
#line 201 "GeometryModule.cs"
    {
#line 201 "GeometryModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 202 "GeometryModule.cs"
            {
#line 203 "GeometryModule.cs"
                int value = index;
#line 204 "GeometryModule.cs"
                int position = index;
#line 205 "GeometryModule.cs"
                while (true)
                {
#line 205 "GeometryModule.cs"
                    bool csharp2cuda_temp_1;
#line 205 "GeometryModule.cs"
                    if (((position) > (0)))
                    {
#line 205 "GeometryModule.cs"
                        int csharp2cuda_temp_2 = (indices)[csharp2cuda_i32_sub(position, 1)];
#line 205 "GeometryModule.cs"
                        csharp2cuda_temp_1 = mathblocks_geometry_point_less(points, value, csharp2cuda_temp_2);
                    }
                    else
                    {
#line 205 "GeometryModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 206 "GeometryModule.cs"
                    {
#line 207 "GeometryModule.cs"
#line 207 "GeometryModule.cs"
                        int* csharp2cuda_temp_3 = &((indices)[position]);
#line 207 "GeometryModule.cs"
                        int csharp2cuda_temp_4 = (indices)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 208 "GeometryModule.cs"
#line 208 "GeometryModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 210 "GeometryModule.cs"
#line 210 "GeometryModule.cs"
                int* csharp2cuda_temp_6 = &((indices)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 201 "GeometryModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 133 "GeometryModule.cs"
__device__ bool mathblocks_geometry_try_circumcircle(
    const double* points,
    int first,
    int second,
    int third,
    double* center_x,
    double* center_y,
    double* radius_square)
#line 142 "GeometryModule.cs"
{
#line 143 "GeometryModule.cs"
    double first_x = (points)[csharp2cuda_i32_mul(2, first)];
#line 144 "GeometryModule.cs"
    double first_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, first), 1)];
#line 145 "GeometryModule.cs"
    double second_x = (points)[csharp2cuda_i32_mul(2, second)];
#line 146 "GeometryModule.cs"
    double second_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, second), 1)];
#line 147 "GeometryModule.cs"
    double third_x = (points)[csharp2cuda_i32_mul(2, third)];
#line 148 "GeometryModule.cs"
    double third_y = (points)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, third), 1)];
#line 149 "GeometryModule.cs"
    double denominator = __dmul_rn(2.0, __dadd_rn(__dadd_rn(__dmul_rn(first_x, __dsub_rn(second_y, third_y)), __dmul_rn(second_x, __dsub_rn(third_y, first_y))), __dmul_rn(third_x, __dsub_rn(first_y, second_y))));
#line 152 "GeometryModule.cs"
    if (((denominator) == (0.0)))
#line 153 "GeometryModule.cs"
    {
#line 154 "GeometryModule.cs"
#line 154 "GeometryModule.cs"
        double* csharp2cuda_temp_0 = center_x;
        (*(csharp2cuda_temp_0) = 0.0);
#line 155 "GeometryModule.cs"
#line 155 "GeometryModule.cs"
        double* csharp2cuda_temp_1 = center_y;
        (*(csharp2cuda_temp_1) = 0.0);
#line 156 "GeometryModule.cs"
#line 156 "GeometryModule.cs"
        double* csharp2cuda_temp_2 = radius_square;
        (*(csharp2cuda_temp_2) = 0.0);
#line 157 "GeometryModule.cs"
        return false;
    }
#line 159 "GeometryModule.cs"
    double first_square = __dadd_rn(__dmul_rn(first_x, first_x), __dmul_rn(first_y, first_y));
#line 160 "GeometryModule.cs"
    double second_square = __dadd_rn(__dmul_rn(second_x, second_x), __dmul_rn(second_y, second_y));
#line 161 "GeometryModule.cs"
    double third_square = __dadd_rn(__dmul_rn(third_x, third_x), __dmul_rn(third_y, third_y));
#line 162 "GeometryModule.cs"
#line 162 "GeometryModule.cs"
    double* csharp2cuda_temp_3 = center_x;
#line 162 "GeometryModule.cs"
    double csharp2cuda_temp_4 = __ddiv_rn(__dadd_rn(__dadd_rn(__dmul_rn(first_square, __dsub_rn(second_y, third_y)), __dmul_rn(second_square, __dsub_rn(third_y, first_y))), __dmul_rn(third_square, __dsub_rn(first_y, second_y))), denominator);
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 165 "GeometryModule.cs"
#line 165 "GeometryModule.cs"
    double* csharp2cuda_temp_5 = center_y;
#line 165 "GeometryModule.cs"
    double csharp2cuda_temp_6 = __ddiv_rn(__dadd_rn(__dadd_rn(__dmul_rn(first_square, __dsub_rn(third_x, second_x)), __dmul_rn(second_square, __dsub_rn(first_x, third_x))), __dmul_rn(third_square, __dsub_rn(second_x, first_x))), denominator);
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 168 "GeometryModule.cs"
    double csharp2cuda_temp_7 = *(center_x);
#line 168 "GeometryModule.cs"
    double x = __dsub_rn(first_x, csharp2cuda_temp_7);
#line 169 "GeometryModule.cs"
    double csharp2cuda_temp_8 = *(center_y);
#line 169 "GeometryModule.cs"
    double y = __dsub_rn(first_y, csharp2cuda_temp_8);
#line 170 "GeometryModule.cs"
#line 170 "GeometryModule.cs"
    double* csharp2cuda_temp_9 = radius_square;
    (*(csharp2cuda_temp_9) = __dadd_rn(__dmul_rn(x, x), __dmul_rn(y, y)));
#line 171 "GeometryModule.cs"
    return true;
}