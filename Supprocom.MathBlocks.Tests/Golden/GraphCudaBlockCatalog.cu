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

struct MathBlockGraphKernelEdge;

#line 65 "GraphModule.cs"
struct MathBlockGraphKernelEdge
{
    int from;
    int to;
    float weight;
};

#line 289 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue);

#line 163 "GraphModule.cs"
__device__ int mathblocks_graph_connected_pairs(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* pairs,
    long long* buffer);

#line 356 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 329 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right);

#line 193 "GraphModule.cs"
__device__ int mathblocks_graph_end_ids(
    const long long* pairs,
    const long long* swapped,
    int pair_count,
    int* ids);

#line 345 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex);

#line 146 "GraphModule.cs"
__device__ int mathblocks_graph_id_position(const int* ids, int count, int value);

#line 74 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count);

#line 110 "GraphModule.cs"
__device__ void mathblocks_graph_sort_keys(long long* keys, long long* buffer, int count);

#line 220 "GraphModule.cs"
__device__ long long mathblocks_graph_triangle_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* scratch);

#line 289 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue)
#line 296 "GraphModule.cs"
{
#line 297 "GraphModule.cs"
    {
#line 297 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (vertex_count))))
                break;
#line 298 "GraphModule.cs"
#line 298 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((visited)[index]);
            (*(csharp2cuda_temp_1) = 0);
#line 297 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 299 "GraphModule.cs"
    int components = 0;
#line 300 "GraphModule.cs"
    {
#line 300 "GraphModule.cs"
        int start = 0;
        while (true)
        {
            if (!(((start) < (vertex_count))))
                break;
#line 301 "GraphModule.cs"
            {
#line 302 "GraphModule.cs"
#line 302 "GraphModule.cs"
                int csharp2cuda_temp_3 = (visited)[start];
                if (((csharp2cuda_temp_3) != 0))
                {
#line 303 "GraphModule.cs"
                    goto csharp2cuda_for_continue_2;
                }
#line 304 "GraphModule.cs"
#line 304 "GraphModule.cs"
                int* csharp2cuda_temp_4 = &(components);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 305 "GraphModule.cs"
                int head = 0;
#line 306 "GraphModule.cs"
                int tail = 0;
#line 307 "GraphModule.cs"
#line 307 "GraphModule.cs"
                int* csharp2cuda_temp_5 = &(tail);
#line 307 "GraphModule.cs"
                int csharp2cuda_temp_6 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 307 "GraphModule.cs"
                int* csharp2cuda_temp_7 = &((queue)[csharp2cuda_temp_6]);
                (*(csharp2cuda_temp_7) = start);
#line 308 "GraphModule.cs"
#line 308 "GraphModule.cs"
                int* csharp2cuda_temp_8 = &((visited)[start]);
                (*(csharp2cuda_temp_8) = 1);
#line 309 "GraphModule.cs"
                while (true)
                {
                    if (!(((head) < (tail))))
                        break;
#line 310 "GraphModule.cs"
                    {
#line 311 "GraphModule.cs"
                        int* csharp2cuda_temp_9 = &(head);
#line 311 "GraphModule.cs"
                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 311 "GraphModule.cs"
                        int vertex = (queue)[csharp2cuda_temp_10];
#line 312 "GraphModule.cs"
                        {
#line 312 "GraphModule.cs"
                            int edge_index = 0;
                            while (true)
                            {
                                if (!(((edge_index) < (edge_count))))
                                    break;
#line 313 "GraphModule.cs"
                                {
#line 314 "GraphModule.cs"
                                    int csharp2cuda_temp_12 = ((edges)[edge_index]).from;
#line 314 "GraphModule.cs"
                                    int csharp2cuda_temp_13;
#line 314 "GraphModule.cs"
                                    if (((csharp2cuda_temp_12) == (vertex)))
                                    {
#line 314 "GraphModule.cs"
                                        csharp2cuda_temp_13 = ((edges)[edge_index]).to;
                                    }
                                    else
                                    {
#line 316 "GraphModule.cs"
                                        int csharp2cuda_temp_14 = ((edges)[edge_index]).to;
#line 316 "GraphModule.cs"
                                        int csharp2cuda_temp_15;
#line 316 "GraphModule.cs"
                                        if (((csharp2cuda_temp_14) == (vertex)))
                                        {
#line 316 "GraphModule.cs"
                                            csharp2cuda_temp_15 = ((edges)[edge_index]).from;
                                        }
                                        else
                                        {
#line 316 "GraphModule.cs"
                                            csharp2cuda_temp_15 = csharp2cuda_i32_neg(1);
                                        }
#line 314 "GraphModule.cs"
                                        csharp2cuda_temp_13 = csharp2cuda_temp_15;
                                    }
#line 314 "GraphModule.cs"
                                    int neighbor = csharp2cuda_temp_13;
#line 319 "GraphModule.cs"
#line 319 "GraphModule.cs"
                                    bool csharp2cuda_temp_16;
#line 319 "GraphModule.cs"
                                    if (!(((neighbor) < (0))))
                                    {
#line 319 "GraphModule.cs"
                                        int csharp2cuda_temp_17 = (visited)[neighbor];
#line 319 "GraphModule.cs"
                                        csharp2cuda_temp_16 = ((csharp2cuda_temp_17) != 0);
                                    }
                                    else
                                    {
#line 319 "GraphModule.cs"
                                        csharp2cuda_temp_16 = true;
                                    }
                                    if (csharp2cuda_temp_16)
                                    {
#line 320 "GraphModule.cs"
                                        goto csharp2cuda_for_continue_1;
                                    }
#line 321 "GraphModule.cs"
#line 321 "GraphModule.cs"
                                    int* csharp2cuda_temp_18 = &((visited)[neighbor]);
                                    (*(csharp2cuda_temp_18) = 1);
#line 322 "GraphModule.cs"
#line 322 "GraphModule.cs"
                                    int* csharp2cuda_temp_19 = &(tail);
#line 322 "GraphModule.cs"
                                    int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 322 "GraphModule.cs"
                                    int* csharp2cuda_temp_21 = &((queue)[csharp2cuda_temp_20]);
                                    (*(csharp2cuda_temp_21) = neighbor);
                                }
                                csharp2cuda_for_continue_1:
#line 312 "GraphModule.cs"
                                int* csharp2cuda_temp_11 = &(edge_index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                            }
                        }
                    }
                }
            }
            csharp2cuda_for_continue_2:
#line 300 "GraphModule.cs"
            int* csharp2cuda_temp_2 = &(start);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 326 "GraphModule.cs"
    return components;
}

#line 163 "GraphModule.cs"
__device__ int mathblocks_graph_connected_pairs(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* pairs,
    long long* buffer)
#line 169 "GraphModule.cs"
{
#line 170 "GraphModule.cs"
    int count = 0;
#line 171 "GraphModule.cs"
    {
#line 171 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (edge_count))))
                break;
#line 172 "GraphModule.cs"
            {
#line 173 "GraphModule.cs"
                int from = ((edges)[index]).from;
#line 174 "GraphModule.cs"
                int to = ((edges)[index]).to;
#line 175 "GraphModule.cs"
                if (((from) == (to)))
                {
#line 176 "GraphModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 177 "GraphModule.cs"
                int csharp2cuda_temp_1;
#line 177 "GraphModule.cs"
                if (((from) < (to)))
                {
#line 177 "GraphModule.cs"
                    csharp2cuda_temp_1 = from;
                }
                else
                {
#line 177 "GraphModule.cs"
                    csharp2cuda_temp_1 = to;
                }
#line 177 "GraphModule.cs"
                long long low = ((long long)(csharp2cuda_temp_1));
#line 178 "GraphModule.cs"
                int csharp2cuda_temp_2;
#line 178 "GraphModule.cs"
                if (((from) < (to)))
                {
#line 178 "GraphModule.cs"
                    csharp2cuda_temp_2 = to;
                }
                else
                {
#line 178 "GraphModule.cs"
                    csharp2cuda_temp_2 = from;
                }
#line 178 "GraphModule.cs"
                long long high = ((long long)(csharp2cuda_temp_2));
#line 179 "GraphModule.cs"
#line 179 "GraphModule.cs"
                int* csharp2cuda_temp_3 = &(count);
#line 179 "GraphModule.cs"
                int csharp2cuda_temp_4 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 179 "GraphModule.cs"
                long long* csharp2cuda_temp_5 = &((pairs)[csharp2cuda_temp_4]);
                (*(csharp2cuda_temp_5) = csharp2cuda_i64_add(csharp2cuda_i64_shl(low, 32), high));
            }
            csharp2cuda_for_continue_0:
#line 171 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 181 "GraphModule.cs"
    mathblocks_graph_sort_keys(pairs, buffer, count);
#line 182 "GraphModule.cs"
    int distinct = 0;
#line 183 "GraphModule.cs"
    {
#line 183 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 184 "GraphModule.cs"
            {
#line 185 "GraphModule.cs"
                long long pair = (pairs)[index];
#line 186 "GraphModule.cs"
#line 186 "GraphModule.cs"
                bool csharp2cuda_temp_7;
#line 186 "GraphModule.cs"
                if (!(((distinct) == (0))))
                {
#line 186 "GraphModule.cs"
                    long long csharp2cuda_temp_8 = (pairs)[csharp2cuda_i32_sub(distinct, 1)];
#line 186 "GraphModule.cs"
                    csharp2cuda_temp_7 = ((csharp2cuda_temp_8) != (pair));
                }
                else
                {
#line 186 "GraphModule.cs"
                    csharp2cuda_temp_7 = true;
                }
                if (csharp2cuda_temp_7)
                {
#line 187 "GraphModule.cs"
#line 187 "GraphModule.cs"
                    int* csharp2cuda_temp_9 = &(distinct);
#line 187 "GraphModule.cs"
                    int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 187 "GraphModule.cs"
                    long long* csharp2cuda_temp_11 = &((pairs)[csharp2cuda_temp_10]);
                    (*(csharp2cuda_temp_11) = pair);
                }
            }
#line 183 "GraphModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 189 "GraphModule.cs"
    return distinct;
}

#line 356 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 362 "GraphModule.cs"
{
#line 363 "GraphModule.cs"
    int thread = threadIdx.x;
#line 364 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 364 "GraphModule.cs"
    if (((input_count) > (0)))
    {
#line 364 "GraphModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 364 "GraphModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 364 "GraphModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 365 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 365 "GraphModule.cs"
    if (((input_count) > (1)))
    {
#line 365 "GraphModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 365 "GraphModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 365 "GraphModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 366 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 366 "GraphModule.cs"
    if (((input_count) > (2)))
    {
#line 366 "GraphModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 366 "GraphModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 366 "GraphModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 367 "GraphModule.cs"
    if (((thread) == (0)))
#line 368 "GraphModule.cs"
    {
#line 369 "GraphModule.cs"
#line 369 "GraphModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 370 "GraphModule.cs"
#line 370 "GraphModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 371 "GraphModule.cs"
#line 371 "GraphModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 372 "GraphModule.cs"
#line 372 "GraphModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 373 "GraphModule.cs"
#line 373 "GraphModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 373 "GraphModule.cs"
        bool csharp2cuda_temp_8;
#line 373 "GraphModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 373 "GraphModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 373 "GraphModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 374 "GraphModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 375 "GraphModule.cs"
#line 375 "GraphModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 375 "GraphModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 375 "GraphModule.cs"
            bool csharp2cuda_temp_11;
#line 375 "GraphModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 375 "GraphModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 375 "GraphModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 376 "GraphModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 377 "GraphModule.cs"
#line 377 "GraphModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 377 "GraphModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 377 "GraphModule.cs"
            bool csharp2cuda_temp_14;
#line 377 "GraphModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 377 "GraphModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 377 "GraphModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 379 "GraphModule.cs"
    __syncthreads();
#line 380 "GraphModule.cs"
#line 380 "GraphModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 381 "GraphModule.cs"
        return;
    }
#line 384 "GraphModule.cs"
    MathBlockGraphKernelEdge* csharp2cuda_temp_16;
#line 384 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 384 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(nullptr));
    }
    else
    {
#line 384 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 384 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_17));
    }
#line 383 "GraphModule.cs"
    const MathBlockGraphKernelEdge* edges = csharp2cuda_temp_16;
#line 385 "GraphModule.cs"
    float* csharp2cuda_temp_18;
#line 385 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 385 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 385 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_19 = (first)->data_pointer;
#line 385 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 385 "GraphModule.cs"
    const float* matrix = csharp2cuda_temp_18;
#line 386 "GraphModule.cs"
    int* csharp2cuda_temp_20;
#line 386 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 386 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 386 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_21 = (second)->data_pointer;
#line 386 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 386 "GraphModule.cs"
    const int* boolean_values = csharp2cuda_temp_20;
#line 387 "GraphModule.cs"
    float* csharp2cuda_temp_22;
#line 387 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 387 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
    }
    else
    {
#line 387 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_23 = (second)->data_pointer;
#line 387 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
    }
#line 387 "GraphModule.cs"
    const float* vector = csharp2cuda_temp_22;
#line 388 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->data_pointer;
#line 388 "GraphModule.cs"
    float* result = ((float*)(csharp2cuda_temp_24));
#line 389 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 389 "GraphModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_25));
#line 391 "GraphModule.cs"
    if (((thread) == (0)))
#line 392 "GraphModule.cs"
    {
#line 393 "GraphModule.cs"
        int vertex_count = (first)->rows;
#line 394 "GraphModule.cs"
        switch (opcode)
        {
#line 396 "GraphModule.cs"
            case 0:
#line 397 "GraphModule.cs"
                if (((vertex_count) <= (1)))
#line 398 "GraphModule.cs"
                {
#line 399 "GraphModule.cs"
#line 399 "GraphModule.cs"
                    float* csharp2cuda_temp_26 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_26) = 0.0f);
#line 400 "GraphModule.cs"
                    break;
                }
#line 402 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 403 "GraphModule.cs"
                {
#line 404 "GraphModule.cs"
#line 404 "GraphModule.cs"
                    int* csharp2cuda_temp_27 = &((output)->valid);
                    (*(csharp2cuda_temp_27) = 0);
#line 405 "GraphModule.cs"
                    break;
                }
#line 407 "GraphModule.cs"
                {
#line 408 "GraphModule.cs"
                    float* laplacian = scratch;
#line 409 "GraphModule.cs"
                    float* work = csharp2cuda_pointer_add(laplacian, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 410 "GraphModule.cs"
                    float* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 411 "GraphModule.cs"
                    {
#line 411 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                                break;
#line 412 "GraphModule.cs"
#line 412 "GraphModule.cs"
                            float* csharp2cuda_temp_29 = &((laplacian)[index]);
                            (*(csharp2cuda_temp_29) = 0.0f);
#line 411 "GraphModule.cs"
                            int* csharp2cuda_temp_28 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                        }
                    }
#line 414 "GraphModule.cs"
                    float largest_weight = 0.0f;
#line 415 "GraphModule.cs"
                    {
#line 415 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 415 "GraphModule.cs"
                            int csharp2cuda_temp_31 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_31))))
                                break;
#line 416 "GraphModule.cs"
                            {
#line 417 "GraphModule.cs"
                                float csharp2cuda_temp_32 = ((edges)[index]).weight;
#line 417 "GraphModule.cs"
                                float magnitude = fabsf(csharp2cuda_temp_32);
#line 418 "GraphModule.cs"
#line 418 "GraphModule.cs"
                                bool csharp2cuda_temp_33;
#line 418 "GraphModule.cs"
                                if (!(((magnitude) > (largest_weight))))
                                {
#line 418 "GraphModule.cs"
                                    csharp2cuda_temp_33 = isnan(magnitude);
                                }
                                else
                                {
#line 418 "GraphModule.cs"
                                    csharp2cuda_temp_33 = true;
                                }
                                if (csharp2cuda_temp_33)
                                {
#line 419 "GraphModule.cs"
#line 419 "GraphModule.cs"
                                    float* csharp2cuda_temp_34 = &(largest_weight);
                                    (*(csharp2cuda_temp_34) = magnitude);
                                }
                            }
#line 415 "GraphModule.cs"
                            int* csharp2cuda_temp_30 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
                        }
                    }
#line 423 "GraphModule.cs"
                    const int symmetric_scale_limit = 60;
#line 424 "GraphModule.cs"
                    float scale = mathblocks_matrix_power_of_two_scale(largest_weight, symmetric_scale_limit);
#line 425 "GraphModule.cs"
                    {
#line 425 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 425 "GraphModule.cs"
                            int csharp2cuda_temp_36 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_36))))
                                break;
#line 426 "GraphModule.cs"
                            {
#line 427 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 428 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 429 "GraphModule.cs"
                                float csharp2cuda_temp_37;
#line 429 "GraphModule.cs"
                                if (((scale) == (1.0f)))
                                {
#line 429 "GraphModule.cs"
                                    csharp2cuda_temp_37 = ((edges)[index]).weight;
                                }
                                else
                                {
#line 429 "GraphModule.cs"
                                    float csharp2cuda_temp_38 = ((edges)[index]).weight;
#line 429 "GraphModule.cs"
                                    csharp2cuda_temp_37 = __fmul_rn(csharp2cuda_temp_38, scale);
                                }
#line 429 "GraphModule.cs"
                                float weight = csharp2cuda_temp_37;
#line 430 "GraphModule.cs"
#line 430 "GraphModule.cs"
                                float* csharp2cuda_temp_39 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 430 "GraphModule.cs"
                                float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                                (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, weight));
#line 431 "GraphModule.cs"
#line 431 "GraphModule.cs"
                                float* csharp2cuda_temp_41 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 431 "GraphModule.cs"
                                float csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                                (*(csharp2cuda_temp_41) = __fadd_rn(csharp2cuda_temp_42, weight));
#line 432 "GraphModule.cs"
#line 432 "GraphModule.cs"
                                float* csharp2cuda_temp_43 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 432 "GraphModule.cs"
                                float csharp2cuda_temp_44 = *(csharp2cuda_temp_43);
                                (*(csharp2cuda_temp_43) = __fsub_rn(csharp2cuda_temp_44, weight));
#line 433 "GraphModule.cs"
#line 433 "GraphModule.cs"
                                float* csharp2cuda_temp_45 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 433 "GraphModule.cs"
                                float csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
                                (*(csharp2cuda_temp_45) = __fsub_rn(csharp2cuda_temp_46, weight));
                            }
#line 425 "GraphModule.cs"
                            int* csharp2cuda_temp_35 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
                        }
                    }
#line 435 "GraphModule.cs"
                    bool converged = mathblocks_matrix_symmetric_eigenvalues(laplacian, vertex_count, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, vertex_count));
#line 441 "GraphModule.cs"
                    if ((!(converged)))
#line 442 "GraphModule.cs"
                    {
#line 443 "GraphModule.cs"
                        mathblocks_nonconvergence_record_graph(opcode);
#line 444 "GraphModule.cs"
                        if (((mathblocks_limit_jacobi_policy()) == (1)))
#line 445 "GraphModule.cs"
                        {
#line 446 "GraphModule.cs"
#line 446 "GraphModule.cs"
                            int* csharp2cuda_temp_47 = &((output)->valid);
                            (*(csharp2cuda_temp_47) = 0);
#line 447 "GraphModule.cs"
                            break;
                        }
                    }
#line 450 "GraphModule.cs"
#line 450 "GraphModule.cs"
                    float* csharp2cuda_temp_48 = &((output)->scalar_value);
#line 450 "GraphModule.cs"
                    float csharp2cuda_temp_49 = (eigenvalues)[1];
#line 450 "GraphModule.cs"
                    float csharp2cuda_temp_50 = __fdiv_rn(csharp2cuda_temp_49, scale);
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_50);
#line 451 "GraphModule.cs"
                    break;
                }
#line 453 "GraphModule.cs"
            case 1:
#line 454 "GraphModule.cs"
#line 454 "GraphModule.cs"
                int csharp2cuda_temp_51 = (second)->count;
                if (((csharp2cuda_temp_51) != (vertex_count)))
#line 455 "GraphModule.cs"
                {
#line 456 "GraphModule.cs"
#line 456 "GraphModule.cs"
                    int* csharp2cuda_temp_52 = &((output)->valid);
                    (*(csharp2cuda_temp_52) = 0);
#line 457 "GraphModule.cs"
                    break;
                }
#line 459 "GraphModule.cs"
                {
#line 460 "GraphModule.cs"
                    bool all = true;
#line 461 "GraphModule.cs"
                    bool none = true;
#line 462 "GraphModule.cs"
                    {
#line 462 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 462 "GraphModule.cs"
                            int csharp2cuda_temp_54 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_54))))
                                break;
#line 463 "GraphModule.cs"
                            {
#line 464 "GraphModule.cs"
#line 464 "GraphModule.cs"
                                bool* csharp2cuda_temp_55 = &(all);
#line 464 "GraphModule.cs"
                                bool csharp2cuda_temp_56;
#line 464 "GraphModule.cs"
                                if (all)
                                {
#line 464 "GraphModule.cs"
                                    int csharp2cuda_temp_57 = (boolean_values)[index];
#line 464 "GraphModule.cs"
                                    csharp2cuda_temp_56 = ((csharp2cuda_temp_57) != (0));
                                }
                                else
                                {
#line 464 "GraphModule.cs"
                                    csharp2cuda_temp_56 = false;
                                }
                                (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
#line 465 "GraphModule.cs"
#line 465 "GraphModule.cs"
                                bool* csharp2cuda_temp_58 = &(none);
#line 465 "GraphModule.cs"
                                bool csharp2cuda_temp_59;
#line 465 "GraphModule.cs"
                                if (none)
                                {
#line 465 "GraphModule.cs"
                                    int csharp2cuda_temp_60 = (boolean_values)[index];
#line 465 "GraphModule.cs"
                                    csharp2cuda_temp_59 = ((csharp2cuda_temp_60) == (0));
                                }
                                else
                                {
#line 465 "GraphModule.cs"
                                    csharp2cuda_temp_59 = false;
                                }
                                (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
                            }
#line 462 "GraphModule.cs"
                            int* csharp2cuda_temp_53 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                        }
                    }
#line 467 "GraphModule.cs"
                    float cut = 0.0f;
#line 468 "GraphModule.cs"
                    float left_volume = 0.0f;
#line 469 "GraphModule.cs"
                    float right_volume = 0.0f;
#line 470 "GraphModule.cs"
                    {
#line 470 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 470 "GraphModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_62))))
                                break;
#line 471 "GraphModule.cs"
                            {
#line 472 "GraphModule.cs"
#line 472 "GraphModule.cs"
                                float csharp2cuda_temp_63 = ((edges)[index]).weight;
                                if (((csharp2cuda_temp_63) < (0.0f)))
#line 473 "GraphModule.cs"
                                {
#line 474 "GraphModule.cs"
#line 474 "GraphModule.cs"
                                    int* csharp2cuda_temp_64 = &((output)->valid);
                                    (*(csharp2cuda_temp_64) = 0);
#line 475 "GraphModule.cs"
                                    break;
                                }
#line 477 "GraphModule.cs"
#line 477 "GraphModule.cs"
                                int csharp2cuda_temp_65 = ((edges)[index]).from;
#line 477 "GraphModule.cs"
                                int csharp2cuda_temp_66 = (boolean_values)[csharp2cuda_temp_65];
                                if (((csharp2cuda_temp_66) != 0))
                                {
#line 478 "GraphModule.cs"
#line 478 "GraphModule.cs"
                                    float* csharp2cuda_temp_67 = &(left_volume);
#line 478 "GraphModule.cs"
                                    float csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 478 "GraphModule.cs"
                                    float csharp2cuda_temp_69 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_67) = __fadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_69));
                                }
                                else
                                {
#line 480 "GraphModule.cs"
#line 480 "GraphModule.cs"
                                    float* csharp2cuda_temp_70 = &(right_volume);
#line 480 "GraphModule.cs"
                                    float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 480 "GraphModule.cs"
                                    float csharp2cuda_temp_72 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_70) = __fadd_rn(csharp2cuda_temp_71, csharp2cuda_temp_72));
                                }
#line 481 "GraphModule.cs"
#line 481 "GraphModule.cs"
                                int csharp2cuda_temp_73 = ((edges)[index]).to;
#line 481 "GraphModule.cs"
                                int csharp2cuda_temp_74 = (boolean_values)[csharp2cuda_temp_73];
                                if (((csharp2cuda_temp_74) != 0))
                                {
#line 482 "GraphModule.cs"
#line 482 "GraphModule.cs"
                                    float* csharp2cuda_temp_75 = &(left_volume);
#line 482 "GraphModule.cs"
                                    float csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
#line 482 "GraphModule.cs"
                                    float csharp2cuda_temp_77 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_75) = __fadd_rn(csharp2cuda_temp_76, csharp2cuda_temp_77));
                                }
                                else
                                {
#line 484 "GraphModule.cs"
#line 484 "GraphModule.cs"
                                    float* csharp2cuda_temp_78 = &(right_volume);
#line 484 "GraphModule.cs"
                                    float csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
#line 484 "GraphModule.cs"
                                    float csharp2cuda_temp_80 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_78) = __fadd_rn(csharp2cuda_temp_79, csharp2cuda_temp_80));
                                }
#line 485 "GraphModule.cs"
#line 485 "GraphModule.cs"
                                int csharp2cuda_temp_81 = ((edges)[index]).from;
#line 485 "GraphModule.cs"
                                int csharp2cuda_temp_82 = (boolean_values)[csharp2cuda_temp_81];
#line 485 "GraphModule.cs"
                                int csharp2cuda_temp_83 = ((edges)[index]).to;
#line 485 "GraphModule.cs"
                                int csharp2cuda_temp_84 = (boolean_values)[csharp2cuda_temp_83];
                                if (((csharp2cuda_temp_82) != (csharp2cuda_temp_84)))
                                {
#line 486 "GraphModule.cs"
#line 486 "GraphModule.cs"
                                    float* csharp2cuda_temp_85 = &(cut);
#line 486 "GraphModule.cs"
                                    float csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
#line 486 "GraphModule.cs"
                                    float csharp2cuda_temp_87 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_85) = __fadd_rn(csharp2cuda_temp_86, csharp2cuda_temp_87));
                                }
                            }
#line 470 "GraphModule.cs"
                            int* csharp2cuda_temp_61 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
                        }
                    }
#line 488 "GraphModule.cs"
#line 488 "GraphModule.cs"
                    bool csharp2cuda_temp_88;
#line 488 "GraphModule.cs"
                    if (!(all))
                    {
#line 488 "GraphModule.cs"
                        csharp2cuda_temp_88 = none;
                    }
                    else
                    {
#line 488 "GraphModule.cs"
                        csharp2cuda_temp_88 = true;
                    }
                    if (csharp2cuda_temp_88)
                    {
#line 489 "GraphModule.cs"
#line 489 "GraphModule.cs"
                        int* csharp2cuda_temp_89 = &((output)->valid);
                        (*(csharp2cuda_temp_89) = 0);
                    }
                    else
                    {
#line 491 "GraphModule.cs"
#line 491 "GraphModule.cs"
                        float* csharp2cuda_temp_90 = &((output)->scalar_value);
#line 492 "GraphModule.cs"
                        float csharp2cuda_temp_91;
#line 492 "GraphModule.cs"
                        if (((left_volume) < (right_volume)))
                        {
#line 492 "GraphModule.cs"
                            csharp2cuda_temp_91 = left_volume;
                        }
                        else
                        {
#line 492 "GraphModule.cs"
                            csharp2cuda_temp_91 = right_volume;
                        }
#line 491 "GraphModule.cs"
                        float csharp2cuda_temp_92 = __fdiv_rn(cut, csharp2cuda_temp_91);
                        (*(csharp2cuda_temp_90) = csharp2cuda_temp_92);
                    }
#line 493 "GraphModule.cs"
                    break;
                }
#line 495 "GraphModule.cs"
            case 2:
            case 7:
#line 497 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 498 "GraphModule.cs"
                {
#line 499 "GraphModule.cs"
#line 499 "GraphModule.cs"
                    int* csharp2cuda_temp_93 = &((output)->valid);
                    (*(csharp2cuda_temp_93) = 0);
#line 500 "GraphModule.cs"
                    break;
                }
#line 502 "GraphModule.cs"
                {
#line 503 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 504 "GraphModule.cs"
                    int* queue = csharp2cuda_pointer_add(visited, vertex_count);
#line 507 "GraphModule.cs"
                    int csharp2cuda_temp_94 = (first)->count;
#line 505 "GraphModule.cs"
                    int components = mathblocks_graph_component_count(edges, csharp2cuda_temp_94, vertex_count, visited, queue);
#line 511 "GraphModule.cs"
                    if (((opcode) == (2)))
                    {
#line 512 "GraphModule.cs"
#line 512 "GraphModule.cs"
                        float* csharp2cuda_temp_95 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_95) = ((float)(components)));
                    }
                    else
                    {
#line 514 "GraphModule.cs"
#line 514 "GraphModule.cs"
                        int* csharp2cuda_temp_96 = &((output)->boolean_value);
#line 514 "GraphModule.cs"
                        int csharp2cuda_temp_97;
#line 514 "GraphModule.cs"
                        if (((components) == (1)))
                        {
#line 514 "GraphModule.cs"
                            csharp2cuda_temp_97 = 1;
                        }
                        else
                        {
#line 514 "GraphModule.cs"
                            csharp2cuda_temp_97 = 0;
                        }
                        (*(csharp2cuda_temp_96) = csharp2cuda_temp_97);
                    }
#line 515 "GraphModule.cs"
                    break;
                }
#line 517 "GraphModule.cs"
            case 3:
            case 15:
#line 519 "GraphModule.cs"
#line 519 "GraphModule.cs"
                bool csharp2cuda_temp_98 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_98)))
                {
#line 520 "GraphModule.cs"
                    break;
                }
#line 521 "GraphModule.cs"
                {
#line 521 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (vertex_count))))
                            break;
#line 522 "GraphModule.cs"
#line 522 "GraphModule.cs"
                        float* csharp2cuda_temp_100 = &((result)[index]);
                        (*(csharp2cuda_temp_100) = 0.0f);
#line 521 "GraphModule.cs"
                        int* csharp2cuda_temp_99 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_99));
                    }
                }
#line 523 "GraphModule.cs"
                {
#line 523 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 523 "GraphModule.cs"
                        int csharp2cuda_temp_102 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_102))))
                            break;
#line 524 "GraphModule.cs"
                        {
#line 525 "GraphModule.cs"
                            float csharp2cuda_temp_103;
#line 525 "GraphModule.cs"
                            if (((opcode) == (3)))
                            {
#line 525 "GraphModule.cs"
                                csharp2cuda_temp_103 = 1.0f;
                            }
                            else
                            {
#line 525 "GraphModule.cs"
                                csharp2cuda_temp_103 = ((edges)[index]).weight;
                            }
#line 525 "GraphModule.cs"
                            float amount = csharp2cuda_temp_103;
#line 526 "GraphModule.cs"
#line 526 "GraphModule.cs"
                            int csharp2cuda_temp_104 = ((edges)[index]).from;
#line 526 "GraphModule.cs"
                            float* csharp2cuda_temp_105 = &((result)[csharp2cuda_temp_104]);
#line 526 "GraphModule.cs"
                            float csharp2cuda_temp_106 = *(csharp2cuda_temp_105);
                            (*(csharp2cuda_temp_105) = __fadd_rn(csharp2cuda_temp_106, amount));
#line 527 "GraphModule.cs"
#line 527 "GraphModule.cs"
                            int csharp2cuda_temp_107 = ((edges)[index]).to;
#line 527 "GraphModule.cs"
                            float* csharp2cuda_temp_108 = &((result)[csharp2cuda_temp_107]);
#line 527 "GraphModule.cs"
                            float csharp2cuda_temp_109 = *(csharp2cuda_temp_108);
                            (*(csharp2cuda_temp_108) = __fadd_rn(csharp2cuda_temp_109, amount));
                        }
#line 523 "GraphModule.cs"
                        int* csharp2cuda_temp_101 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_101));
                    }
                }
#line 529 "GraphModule.cs"
                break;
#line 530 "GraphModule.cs"
            case 4:
#line 531 "GraphModule.cs"
#line 531 "GraphModule.cs"
                int csharp2cuda_temp_110 = (first)->rows;
#line 531 "GraphModule.cs"
                int csharp2cuda_temp_111 = (first)->columns;
                if (((csharp2cuda_temp_110) != (csharp2cuda_temp_111)))
#line 532 "GraphModule.cs"
                {
#line 533 "GraphModule.cs"
#line 533 "GraphModule.cs"
                    int* csharp2cuda_temp_112 = &((output)->valid);
                    (*(csharp2cuda_temp_112) = 0);
#line 534 "GraphModule.cs"
                    break;
                }
#line 536 "GraphModule.cs"
                {
#line 538 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_113 = (output)->data_pointer;
#line 537 "GraphModule.cs"
                    MathBlockGraphKernelEdge* graph = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_113));
#line 539 "GraphModule.cs"
                    int edge_count = 0;
#line 540 "GraphModule.cs"
                    {
#line 540 "GraphModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 540 "GraphModule.cs"
                            int csharp2cuda_temp_115 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_115))))
                                break;
#line 541 "GraphModule.cs"
                            {
#line 541 "GraphModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 541 "GraphModule.cs"
                                    int csharp2cuda_temp_117 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_117))))
                                        break;
#line 542 "GraphModule.cs"
#line 542 "GraphModule.cs"
                                    bool csharp2cuda_temp_118;
#line 542 "GraphModule.cs"
                                    if (((row) != (column)))
                                    {
#line 542 "GraphModule.cs"
                                        int csharp2cuda_temp_119 = (first)->columns;
#line 542 "GraphModule.cs"
                                        float csharp2cuda_temp_120 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_119), column)];
#line 542 "GraphModule.cs"
                                        csharp2cuda_temp_118 = ((csharp2cuda_temp_120) != (0.0f));
                                    }
                                    else
                                    {
#line 542 "GraphModule.cs"
                                        csharp2cuda_temp_118 = false;
                                    }
                                    if (csharp2cuda_temp_118)
#line 543 "GraphModule.cs"
                                    {
#line 544 "GraphModule.cs"
#line 544 "GraphModule.cs"
                                        bool csharp2cuda_temp_121 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                        if ((!(csharp2cuda_temp_121)))
#line 545 "GraphModule.cs"
                                        {
#line 546 "GraphModule.cs"
#line 546 "GraphModule.cs"
                                            int* csharp2cuda_temp_122 = &((output)->count);
#line 546 "GraphModule.cs"
                                            int csharp2cuda_temp_123 = (output)->capacity;
#line 546 "GraphModule.cs"
                                            int csharp2cuda_temp_124;
#line 546 "GraphModule.cs"
                                            if (((csharp2cuda_temp_123) == (2147483647)))
                                            {
#line 546 "GraphModule.cs"
                                                csharp2cuda_temp_124 = csharp2cuda_i32_neg(1);
                                            }
                                            else
                                            {
#line 548 "GraphModule.cs"
                                                int csharp2cuda_temp_125 = (output)->capacity;
#line 546 "GraphModule.cs"
                                                csharp2cuda_temp_124 = csharp2cuda_i32_add(csharp2cuda_temp_125, 1);
                                            }
                                            (*(csharp2cuda_temp_122) = csharp2cuda_temp_124);
#line 549 "GraphModule.cs"
#line 549 "GraphModule.cs"
                                            int* csharp2cuda_temp_126 = &((output)->valid);
                                            (*(csharp2cuda_temp_126) = 0);
#line 550 "GraphModule.cs"
                                            break;
                                        }
#line 552 "GraphModule.cs"
#line 552 "GraphModule.cs"
                                        int* csharp2cuda_temp_127 = &(((graph)[edge_count]).from);
                                        (*(csharp2cuda_temp_127) = row);
#line 553 "GraphModule.cs"
#line 553 "GraphModule.cs"
                                        int* csharp2cuda_temp_128 = &(((graph)[edge_count]).to);
                                        (*(csharp2cuda_temp_128) = column);
#line 554 "GraphModule.cs"
#line 554 "GraphModule.cs"
                                        float* csharp2cuda_temp_129 = &(((graph)[edge_count]).weight);
#line 554 "GraphModule.cs"
                                        int csharp2cuda_temp_130 = (first)->columns;
#line 554 "GraphModule.cs"
                                        float csharp2cuda_temp_131 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_130), column)];
                                        (*(csharp2cuda_temp_129) = csharp2cuda_temp_131);
#line 555 "GraphModule.cs"
#line 555 "GraphModule.cs"
                                        int* csharp2cuda_temp_132 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_132));
                                    }
#line 541 "GraphModule.cs"
                                    int* csharp2cuda_temp_116 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                                }
                            }
#line 540 "GraphModule.cs"
                            int* csharp2cuda_temp_114 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
                        }
                    }
#line 557 "GraphModule.cs"
#line 557 "GraphModule.cs"
                    int* csharp2cuda_temp_133 = &((output)->rows);
#line 557 "GraphModule.cs"
                    int csharp2cuda_temp_134 = (first)->rows;
                    (*(csharp2cuda_temp_133) = csharp2cuda_temp_134);
#line 558 "GraphModule.cs"
                    if ((output)->valid)
                    {
#line 559 "GraphModule.cs"
#line 559 "GraphModule.cs"
                        int* csharp2cuda_temp_135 = &((output)->count);
                        (*(csharp2cuda_temp_135) = edge_count);
                    }
#line 560 "GraphModule.cs"
                    break;
                }
#line 562 "GraphModule.cs"
            case 5:
#line 563 "GraphModule.cs"
                if (((vertex_count) <= (0)))
#line 564 "GraphModule.cs"
                {
#line 565 "GraphModule.cs"
#line 565 "GraphModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
                    (*(csharp2cuda_temp_136) = 0);
#line 566 "GraphModule.cs"
                    break;
                }
#line 568 "GraphModule.cs"
#line 568 "GraphModule.cs"
                bool csharp2cuda_temp_137 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_137)))
                {
#line 569 "GraphModule.cs"
                    break;
                }
#line 571 "GraphModule.cs"
                if (((vertex_count) == (1)))
#line 572 "GraphModule.cs"
                {
#line 573 "GraphModule.cs"
#line 573 "GraphModule.cs"
                    float* csharp2cuda_temp_138 = &((result)[0]);
                    (*(csharp2cuda_temp_138) = 0.0f);
#line 574 "GraphModule.cs"
                    break;
                }
#line 576 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 577 "GraphModule.cs"
                {
#line 578 "GraphModule.cs"
#line 578 "GraphModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
#line 579 "GraphModule.cs"
                    break;
                }
#line 581 "GraphModule.cs"
#line 581 "GraphModule.cs"
                float* csharp2cuda_temp_140 = &((result)[0]);
                (*(csharp2cuda_temp_140) = 0.0f);
#line 582 "GraphModule.cs"
                {
#line 583 "GraphModule.cs"
                    int size = csharp2cuda_i32_sub(vertex_count, 1);
#line 584 "GraphModule.cs"
                    float* reduced_matrix = scratch;
#line 585 "GraphModule.cs"
                    float* right = csharp2cuda_pointer_add(reduced_matrix, csharp2cuda_i32_mul(size, size));
#line 586 "GraphModule.cs"
                    float* augmented = csharp2cuda_pointer_add(right, size);
#line 587 "GraphModule.cs"
                    {
#line 587 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                                break;
#line 588 "GraphModule.cs"
#line 588 "GraphModule.cs"
                            float* csharp2cuda_temp_142 = &((reduced_matrix)[index]);
                            (*(csharp2cuda_temp_142) = 0.0f);
#line 587 "GraphModule.cs"
                            int* csharp2cuda_temp_141 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_141));
                        }
                    }
#line 589 "GraphModule.cs"
                    {
#line 589 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 590 "GraphModule.cs"
#line 590 "GraphModule.cs"
                            float* csharp2cuda_temp_144 = &((right)[index]);
                            (*(csharp2cuda_temp_144) = 0.0f);
#line 589 "GraphModule.cs"
                            int* csharp2cuda_temp_143 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                        }
                    }
#line 591 "GraphModule.cs"
                    {
#line 591 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 591 "GraphModule.cs"
                            int csharp2cuda_temp_146 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_146))))
                                break;
#line 592 "GraphModule.cs"
                            {
#line 593 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 594 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 595 "GraphModule.cs"
                                if (((from) != (0)))
#line 596 "GraphModule.cs"
                                {
#line 597 "GraphModule.cs"
#line 597 "GraphModule.cs"
                                    float* csharp2cuda_temp_147 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), from), 1)]);
#line 597 "GraphModule.cs"
                                    float csharp2cuda_temp_148 = *(csharp2cuda_temp_147);
                                    (*(csharp2cuda_temp_147) = __fadd_rn(csharp2cuda_temp_148, 1.0f));
#line 598 "GraphModule.cs"
#line 598 "GraphModule.cs"
                                    float* csharp2cuda_temp_149 = &((right)[csharp2cuda_i32_sub(from, 1)]);
#line 598 "GraphModule.cs"
                                    float csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
#line 598 "GraphModule.cs"
                                    float csharp2cuda_temp_151 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_149) = __fsub_rn(csharp2cuda_temp_150, csharp2cuda_temp_151));
                                }
#line 600 "GraphModule.cs"
                                if (((to) != (0)))
#line 601 "GraphModule.cs"
                                {
#line 602 "GraphModule.cs"
#line 602 "GraphModule.cs"
                                    float* csharp2cuda_temp_152 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), to), 1)]);
#line 602 "GraphModule.cs"
                                    float csharp2cuda_temp_153 = *(csharp2cuda_temp_152);
                                    (*(csharp2cuda_temp_152) = __fadd_rn(csharp2cuda_temp_153, 1.0f));
#line 603 "GraphModule.cs"
#line 603 "GraphModule.cs"
                                    float* csharp2cuda_temp_154 = &((right)[csharp2cuda_i32_sub(to, 1)]);
#line 603 "GraphModule.cs"
                                    float csharp2cuda_temp_155 = *(csharp2cuda_temp_154);
#line 603 "GraphModule.cs"
                                    float csharp2cuda_temp_156 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_154) = __fadd_rn(csharp2cuda_temp_155, csharp2cuda_temp_156));
                                }
#line 605 "GraphModule.cs"
#line 605 "GraphModule.cs"
                                bool csharp2cuda_temp_157;
#line 605 "GraphModule.cs"
                                if (((from) != (0)))
                                {
#line 605 "GraphModule.cs"
                                    csharp2cuda_temp_157 = ((to) != (0));
                                }
                                else
                                {
#line 605 "GraphModule.cs"
                                    csharp2cuda_temp_157 = false;
                                }
                                if (csharp2cuda_temp_157)
#line 606 "GraphModule.cs"
                                {
#line 607 "GraphModule.cs"
#line 607 "GraphModule.cs"
                                    float* csharp2cuda_temp_158 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), to), 1)]);
#line 607 "GraphModule.cs"
                                    float csharp2cuda_temp_159 = *(csharp2cuda_temp_158);
                                    (*(csharp2cuda_temp_158) = __fsub_rn(csharp2cuda_temp_159, 1.0f));
#line 608 "GraphModule.cs"
#line 608 "GraphModule.cs"
                                    float* csharp2cuda_temp_160 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), from), 1)]);
#line 608 "GraphModule.cs"
                                    float csharp2cuda_temp_161 = *(csharp2cuda_temp_160);
                                    (*(csharp2cuda_temp_160) = __fsub_rn(csharp2cuda_temp_161, 1.0f));
                                }
                            }
#line 591 "GraphModule.cs"
                            int* csharp2cuda_temp_145 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_145));
                        }
                    }
#line 611 "GraphModule.cs"
#line 611 "GraphModule.cs"
                    bool csharp2cuda_temp_162 = mathblocks_matrix_try_solve(reduced_matrix, right, size, augmented, csharp2cuda_pointer_add(result, 1));
                    if ((!(csharp2cuda_temp_162)))
#line 617 "GraphModule.cs"
                    {
#line 618 "GraphModule.cs"
#line 618 "GraphModule.cs"
                        int* csharp2cuda_temp_163 = &((output)->valid);
                        (*(csharp2cuda_temp_163) = 0);
                    }
#line 620 "GraphModule.cs"
                    break;
                }
#line 622 "GraphModule.cs"
            case 6:
#line 624 "GraphModule.cs"
#line 624 "GraphModule.cs"
                int csharp2cuda_temp_164 = (second)->count;
                if (((csharp2cuda_temp_164) != (vertex_count)))
#line 625 "GraphModule.cs"
                {
#line 626 "GraphModule.cs"
#line 626 "GraphModule.cs"
                    int* csharp2cuda_temp_165 = &((output)->valid);
                    (*(csharp2cuda_temp_165) = 0);
#line 627 "GraphModule.cs"
                    break;
                }
#line 629 "GraphModule.cs"
                {
#line 630 "GraphModule.cs"
                    float largest = 0.0f;
#line 631 "GraphModule.cs"
                    {
#line 631 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 631 "GraphModule.cs"
                            int csharp2cuda_temp_167 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_167))))
                                break;
#line 632 "GraphModule.cs"
                            {
#line 633 "GraphModule.cs"
                                int csharp2cuda_temp_168 = ((edges)[index]).to;
#line 633 "GraphModule.cs"
                                float csharp2cuda_temp_169 = (vector)[csharp2cuda_temp_168];
#line 634 "GraphModule.cs"
                                int csharp2cuda_temp_170 = ((edges)[index]).from;
#line 634 "GraphModule.cs"
                                float csharp2cuda_temp_171 = (vector)[csharp2cuda_temp_170];
#line 635 "GraphModule.cs"
                                float csharp2cuda_temp_172 = ((edges)[index]).weight;
#line 633 "GraphModule.cs"
                                float magnitude = fabsf(__fsub_rn(__fsub_rn(csharp2cuda_temp_169, csharp2cuda_temp_171), csharp2cuda_temp_172));
#line 636 "GraphModule.cs"
#line 636 "GraphModule.cs"
                                bool csharp2cuda_temp_173;
#line 636 "GraphModule.cs"
                                if (!(((magnitude) > (largest))))
                                {
#line 636 "GraphModule.cs"
                                    csharp2cuda_temp_173 = isnan(magnitude);
                                }
                                else
                                {
#line 636 "GraphModule.cs"
                                    csharp2cuda_temp_173 = true;
                                }
                                if (csharp2cuda_temp_173)
                                {
#line 637 "GraphModule.cs"
#line 637 "GraphModule.cs"
                                    float* csharp2cuda_temp_174 = &(largest);
                                    (*(csharp2cuda_temp_174) = magnitude);
                                }
                            }
#line 631 "GraphModule.cs"
                            int* csharp2cuda_temp_166 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_166));
                        }
                    }
#line 639 "GraphModule.cs"
                    float scale = mathblocks_square_scale(largest, 16);
#line 640 "GraphModule.cs"
                    float sum_squares = 0.0f;
#line 641 "GraphModule.cs"
                    {
#line 641 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 641 "GraphModule.cs"
                            int csharp2cuda_temp_176 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_176))))
                                break;
#line 642 "GraphModule.cs"
                            {
#line 643 "GraphModule.cs"
                                int csharp2cuda_temp_177 = ((edges)[index]).to;
#line 643 "GraphModule.cs"
                                float csharp2cuda_temp_178 = (vector)[csharp2cuda_temp_177];
#line 644 "GraphModule.cs"
                                int csharp2cuda_temp_179 = ((edges)[index]).from;
#line 644 "GraphModule.cs"
                                float csharp2cuda_temp_180 = (vector)[csharp2cuda_temp_179];
#line 645 "GraphModule.cs"
                                float csharp2cuda_temp_181 = ((edges)[index]).weight;
#line 643 "GraphModule.cs"
                                float residual = __fmul_rn(__fsub_rn(__fsub_rn(csharp2cuda_temp_178, csharp2cuda_temp_180), csharp2cuda_temp_181), scale);
#line 646 "GraphModule.cs"
#line 646 "GraphModule.cs"
                                float* csharp2cuda_temp_182 = &(sum_squares);
#line 646 "GraphModule.cs"
                                float csharp2cuda_temp_183 = *(csharp2cuda_temp_182);
                                (*(csharp2cuda_temp_182) = __fadd_rn(csharp2cuda_temp_183, __fmul_rn(residual, residual)));
                            }
#line 641 "GraphModule.cs"
                            int* csharp2cuda_temp_175 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_175));
                        }
                    }
#line 648 "GraphModule.cs"
#line 648 "GraphModule.cs"
                    float* csharp2cuda_temp_184 = &((output)->scalar_value);
#line 648 "GraphModule.cs"
                    float csharp2cuda_temp_185 = __fdiv_rn(mathblocks_square_root(sum_squares), scale);
                    (*(csharp2cuda_temp_184) = csharp2cuda_temp_185);
#line 649 "GraphModule.cs"
                    break;
                }
#line 651 "GraphModule.cs"
            case 8:
#line 652 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 653 "GraphModule.cs"
                {
#line 654 "GraphModule.cs"
#line 654 "GraphModule.cs"
                    int* csharp2cuda_temp_186 = &((output)->valid);
                    (*(csharp2cuda_temp_186) = 0);
#line 655 "GraphModule.cs"
                    break;
                }
#line 657 "GraphModule.cs"
                {
#line 658 "GraphModule.cs"
                    MathBlockGraphKernelEdge* work = ((MathBlockGraphKernelEdge*)(scratch));
#line 659 "GraphModule.cs"
                    {
#line 659 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 659 "GraphModule.cs"
                            int csharp2cuda_temp_188 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_188))))
                                break;
#line 660 "GraphModule.cs"
#line 660 "GraphModule.cs"
                            MathBlockGraphKernelEdge* csharp2cuda_temp_189 = &((work)[index]);
#line 660 "GraphModule.cs"
                            MathBlockGraphKernelEdge csharp2cuda_temp_190 = (edges)[index];
                            (*(csharp2cuda_temp_189) = csharp2cuda_temp_190);
#line 659 "GraphModule.cs"
                            int* csharp2cuda_temp_187 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_187));
                        }
                    }
#line 661 "GraphModule.cs"
#line 661 "GraphModule.cs"
                    int csharp2cuda_temp_191 = (first)->count;
#line 661 "GraphModule.cs"
                    int csharp2cuda_temp_192 = (first)->count;
                    mathblocks_graph_sort_edges(work, csharp2cuda_pointer_add(work, csharp2cuda_temp_191), csharp2cuda_temp_192);
#line 662 "GraphModule.cs"
                    int csharp2cuda_temp_193 = (first)->count;
#line 662 "GraphModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(2, csharp2cuda_temp_193))));
#line 663 "GraphModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 664 "GraphModule.cs"
                    {
#line 664 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 665 "GraphModule.cs"
                            {
#line 666 "GraphModule.cs"
#line 666 "GraphModule.cs"
                                int* csharp2cuda_temp_195 = &((parent)[index]);
                                (*(csharp2cuda_temp_195) = index);
#line 667 "GraphModule.cs"
#line 667 "GraphModule.cs"
                                unsigned char* csharp2cuda_temp_196 = &((rank)[index]);
                                (*(csharp2cuda_temp_196) = ((unsigned char)(0)));
                            }
#line 664 "GraphModule.cs"
                            int* csharp2cuda_temp_194 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_194));
                        }
                    }
#line 670 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_197 = (output)->data_pointer;
#line 669 "GraphModule.cs"
                    MathBlockGraphKernelEdge* selected = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_197));
#line 671 "GraphModule.cs"
                    int selected_count = 0;
#line 672 "GraphModule.cs"
                    {
#line 672 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 672 "GraphModule.cs"
                            int csharp2cuda_temp_199 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_199))))
                                break;
#line 673 "GraphModule.cs"
                            {
#line 674 "GraphModule.cs"
                                int csharp2cuda_temp_200 = ((work)[index]).from;
#line 674 "GraphModule.cs"
                                int left = mathblocks_graph_find(parent, csharp2cuda_temp_200);
#line 675 "GraphModule.cs"
                                int csharp2cuda_temp_201 = ((work)[index]).to;
#line 675 "GraphModule.cs"
                                int right = mathblocks_graph_find(parent, csharp2cuda_temp_201);
#line 676 "GraphModule.cs"
                                if (((left) == (right)))
                                {
#line 677 "GraphModule.cs"
                                    goto csharp2cuda_for_continue_16;
                                }
#line 678 "GraphModule.cs"
#line 678 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_202 = (rank)[left];
#line 678 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_203 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_202))) < (((int)(csharp2cuda_temp_203)))))
                                {
#line 679 "GraphModule.cs"
#line 679 "GraphModule.cs"
                                    int* csharp2cuda_temp_204 = &((parent)[left]);
                                    (*(csharp2cuda_temp_204) = right);
                                }
                                else
                                {
#line 680 "GraphModule.cs"
#line 680 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_205 = (rank)[left];
#line 680 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_206 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_205))) > (((int)(csharp2cuda_temp_206)))))
                                    {
#line 681 "GraphModule.cs"
#line 681 "GraphModule.cs"
                                        int* csharp2cuda_temp_207 = &((parent)[right]);
                                        (*(csharp2cuda_temp_207) = left);
                                    }
                                    else
#line 683 "GraphModule.cs"
                                    {
#line 684 "GraphModule.cs"
#line 684 "GraphModule.cs"
                                        int* csharp2cuda_temp_208 = &((parent)[right]);
                                        (*(csharp2cuda_temp_208) = left);
#line 685 "GraphModule.cs"
#line 685 "GraphModule.cs"
                                        unsigned char* csharp2cuda_temp_209 = &((rank)[left]);
                                        (*(csharp2cuda_temp_209))++;
                                    }
                                }
#line 688 "GraphModule.cs"
                                if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(selected_count)), ((long long)(1)))))
                                {
#line 689 "GraphModule.cs"
#line 689 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_210 = &((selected)[selected_count]);
#line 689 "GraphModule.cs"
                                    MathBlockGraphKernelEdge csharp2cuda_temp_211 = (work)[index];
                                    (*(csharp2cuda_temp_210) = csharp2cuda_temp_211);
                                }
#line 690 "GraphModule.cs"
#line 690 "GraphModule.cs"
                                int* csharp2cuda_temp_212 = &(selected_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_212));
                            }
                            csharp2cuda_for_continue_16:
#line 672 "GraphModule.cs"
                            int* csharp2cuda_temp_198 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_198));
                        }
                    }
#line 692 "GraphModule.cs"
#line 692 "GraphModule.cs"
                    int* csharp2cuda_temp_213 = &((output)->rows);
                    (*(csharp2cuda_temp_213) = vertex_count);
#line 693 "GraphModule.cs"
#line 693 "GraphModule.cs"
                    int* csharp2cuda_temp_214 = &((output)->count);
                    (*(csharp2cuda_temp_214) = selected_count);
#line 694 "GraphModule.cs"
#line 694 "GraphModule.cs"
                    bool csharp2cuda_temp_215 = mathblocks_result_fits(output, ((long long)(selected_count)));
                    if ((!(csharp2cuda_temp_215)))
                    {
#line 695 "GraphModule.cs"
#line 695 "GraphModule.cs"
                        int* csharp2cuda_temp_216 = &((output)->valid);
                        (*(csharp2cuda_temp_216) = 0);
                    }
#line 696 "GraphModule.cs"
                    break;
                }
#line 698 "GraphModule.cs"
            case 9:
#line 699 "GraphModule.cs"
                if (((vertex_count) <= (0)))
#line 700 "GraphModule.cs"
                {
#line 701 "GraphModule.cs"
#line 701 "GraphModule.cs"
                    int* csharp2cuda_temp_217 = &((output)->valid);
                    (*(csharp2cuda_temp_217) = 0);
#line 702 "GraphModule.cs"
                    break;
                }
#line 704 "GraphModule.cs"
                {
#line 705 "GraphModule.cs"
                    float damping = (second)->scalar_value;
#line 706 "GraphModule.cs"
                    int iterations = 0;
#line 707 "GraphModule.cs"
#line 707 "GraphModule.cs"
                    bool csharp2cuda_temp_218;
#line 707 "GraphModule.cs"
                    if (!(((damping) < (0.0f))))
                    {
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_218 = ((damping) > (1.0f));
                    }
                    else
                    {
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_218 = true;
                    }
#line 707 "GraphModule.cs"
                    bool csharp2cuda_temp_219;
#line 707 "GraphModule.cs"
                    if (!(csharp2cuda_temp_218))
                    {
#line 708 "GraphModule.cs"
                        float csharp2cuda_temp_220 = (third)->scalar_value;
#line 708 "GraphModule.cs"
                        int* csharp2cuda_temp_221 = &(iterations);
#line 708 "GraphModule.cs"
                        bool csharp2cuda_temp_222 = mathblocks_sequence_positive_integer(csharp2cuda_temp_220, csharp2cuda_temp_221);
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_219 = (!(csharp2cuda_temp_222));
                    }
                    else
                    {
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_219 = true;
                    }
#line 707 "GraphModule.cs"
                    bool csharp2cuda_temp_223;
#line 707 "GraphModule.cs"
                    if (!(csharp2cuda_temp_219))
                    {
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_223 = ((iterations) > (mathblocks_limit_iteration_count()));
                    }
                    else
                    {
#line 707 "GraphModule.cs"
                        csharp2cuda_temp_223 = true;
                    }
                    if (csharp2cuda_temp_223)
#line 710 "GraphModule.cs"
                    {
#line 711 "GraphModule.cs"
#line 711 "GraphModule.cs"
                        int* csharp2cuda_temp_224 = &((output)->valid);
                        (*(csharp2cuda_temp_224) = 0);
#line 712 "GraphModule.cs"
                        break;
                    }
#line 714 "GraphModule.cs"
                    {
#line 714 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 714 "GraphModule.cs"
                            bool csharp2cuda_temp_226 = (output)->valid;
#line 714 "GraphModule.cs"
                            bool csharp2cuda_temp_227;
#line 714 "GraphModule.cs"
                            if (csharp2cuda_temp_226)
                            {
#line 714 "GraphModule.cs"
                                int csharp2cuda_temp_228 = (first)->count;
#line 714 "GraphModule.cs"
                                csharp2cuda_temp_227 = ((index) < (csharp2cuda_temp_228));
                            }
                            else
                            {
#line 714 "GraphModule.cs"
                                csharp2cuda_temp_227 = false;
                            }
                            if (!(csharp2cuda_temp_227))
                                break;
#line 715 "GraphModule.cs"
#line 715 "GraphModule.cs"
                            float csharp2cuda_temp_229 = ((edges)[index]).weight;
                            if (((csharp2cuda_temp_229) < (0.0f)))
                            {
#line 715 "GraphModule.cs"
#line 715 "GraphModule.cs"
                                int* csharp2cuda_temp_230 = &((output)->valid);
                                (*(csharp2cuda_temp_230) = 0);
                            }
#line 714 "GraphModule.cs"
                            int* csharp2cuda_temp_225 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
                        }
                    }
#line 716 "GraphModule.cs"
#line 716 "GraphModule.cs"
                    bool csharp2cuda_temp_231 = (output)->valid;
                    if ((!(csharp2cuda_temp_231)))
                    {
#line 717 "GraphModule.cs"
                        break;
                    }
#line 718 "GraphModule.cs"
#line 718 "GraphModule.cs"
                    bool csharp2cuda_temp_232 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                    if ((!(csharp2cuda_temp_232)))
                    {
#line 719 "GraphModule.cs"
                        break;
                    }
#line 720 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 721 "GraphModule.cs"
                    {
#line 722 "GraphModule.cs"
#line 722 "GraphModule.cs"
                        int* csharp2cuda_temp_233 = &((output)->valid);
                        (*(csharp2cuda_temp_233) = 0);
#line 723 "GraphModule.cs"
                        break;
                    }
#line 725 "GraphModule.cs"
                    float* outgoing = scratch;
#line 726 "GraphModule.cs"
                    float* next = csharp2cuda_pointer_add(scratch, vertex_count);
#line 727 "GraphModule.cs"
                    {
#line 727 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 728 "GraphModule.cs"
                            {
#line 729 "GraphModule.cs"
#line 729 "GraphModule.cs"
                                float* csharp2cuda_temp_235 = &((result)[vertex]);
#line 729 "GraphModule.cs"
                                float csharp2cuda_temp_236 = __fdiv_rn(1.0f, ((float)(vertex_count)));
                                (*(csharp2cuda_temp_235) = csharp2cuda_temp_236);
#line 730 "GraphModule.cs"
#line 730 "GraphModule.cs"
                                float* csharp2cuda_temp_237 = &((outgoing)[vertex]);
                                (*(csharp2cuda_temp_237) = 0.0f);
                            }
#line 727 "GraphModule.cs"
                            int* csharp2cuda_temp_234 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_234));
                        }
                    }
#line 732 "GraphModule.cs"
                    {
#line 732 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 732 "GraphModule.cs"
                            int csharp2cuda_temp_239 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_239))))
                                break;
#line 733 "GraphModule.cs"
#line 733 "GraphModule.cs"
                            int csharp2cuda_temp_240 = ((edges)[index]).from;
#line 733 "GraphModule.cs"
                            float* csharp2cuda_temp_241 = &((outgoing)[csharp2cuda_temp_240]);
#line 733 "GraphModule.cs"
                            float csharp2cuda_temp_242 = *(csharp2cuda_temp_241);
#line 733 "GraphModule.cs"
                            float csharp2cuda_temp_243 = ((edges)[index]).weight;
                            (*(csharp2cuda_temp_241) = __fadd_rn(csharp2cuda_temp_242, csharp2cuda_temp_243));
#line 732 "GraphModule.cs"
                            int* csharp2cuda_temp_238 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_238));
                        }
                    }
#line 734 "GraphModule.cs"
                    {
#line 734 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
#line 734 "GraphModule.cs"
                            bool csharp2cuda_temp_245 = (output)->valid;
#line 734 "GraphModule.cs"
                            bool csharp2cuda_temp_246;
#line 734 "GraphModule.cs"
                            if (csharp2cuda_temp_245)
                            {
#line 734 "GraphModule.cs"
                                csharp2cuda_temp_246 = ((iteration) < (iterations));
                            }
                            else
                            {
#line 734 "GraphModule.cs"
                                csharp2cuda_temp_246 = false;
                            }
                            if (!(csharp2cuda_temp_246))
                                break;
#line 735 "GraphModule.cs"
                            {
#line 736 "GraphModule.cs"
                                {
#line 736 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 737 "GraphModule.cs"
#line 737 "GraphModule.cs"
                                        float* csharp2cuda_temp_248 = &((next)[vertex]);
#line 737 "GraphModule.cs"
                                        float csharp2cuda_temp_249 = __fdiv_rn(__fsub_rn(1.0f, damping), ((float)(vertex_count)));
                                        (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 736 "GraphModule.cs"
                                        int* csharp2cuda_temp_247 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_247));
                                    }
                                }
#line 738 "GraphModule.cs"
                                float dangling = 0.0f;
#line 739 "GraphModule.cs"
                                {
#line 739 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 740 "GraphModule.cs"
#line 740 "GraphModule.cs"
                                        float csharp2cuda_temp_251 = (outgoing)[vertex];
                                        if (((csharp2cuda_temp_251) == (0.0f)))
                                        {
#line 741 "GraphModule.cs"
#line 741 "GraphModule.cs"
                                            float* csharp2cuda_temp_252 = &(dangling);
#line 741 "GraphModule.cs"
                                            float csharp2cuda_temp_253 = *(csharp2cuda_temp_252);
#line 741 "GraphModule.cs"
                                            float csharp2cuda_temp_254 = (result)[vertex];
                                            (*(csharp2cuda_temp_252) = __fadd_rn(csharp2cuda_temp_253, csharp2cuda_temp_254));
                                        }
#line 739 "GraphModule.cs"
                                        int* csharp2cuda_temp_250 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_250));
                                    }
                                }
#line 742 "GraphModule.cs"
                                float dangling_share = __fdiv_rn(__fmul_rn(damping, dangling), ((float)(vertex_count)));
#line 743 "GraphModule.cs"
                                {
#line 743 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 744 "GraphModule.cs"
#line 744 "GraphModule.cs"
                                        float* csharp2cuda_temp_256 = &((next)[vertex]);
#line 744 "GraphModule.cs"
                                        float csharp2cuda_temp_257 = *(csharp2cuda_temp_256);
                                        (*(csharp2cuda_temp_256) = __fadd_rn(csharp2cuda_temp_257, dangling_share));
#line 743 "GraphModule.cs"
                                        int* csharp2cuda_temp_255 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_255));
                                    }
                                }
#line 745 "GraphModule.cs"
                                {
#line 745 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 745 "GraphModule.cs"
                                        int csharp2cuda_temp_259 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_259))))
                                            break;
#line 746 "GraphModule.cs"
#line 746 "GraphModule.cs"
                                        int csharp2cuda_temp_260 = ((edges)[index]).to;
#line 746 "GraphModule.cs"
                                        float* csharp2cuda_temp_261 = &((next)[csharp2cuda_temp_260]);
#line 746 "GraphModule.cs"
                                        float csharp2cuda_temp_262 = *(csharp2cuda_temp_261);
#line 746 "GraphModule.cs"
                                        int csharp2cuda_temp_263 = ((edges)[index]).from;
#line 746 "GraphModule.cs"
                                        float csharp2cuda_temp_264 = (result)[csharp2cuda_temp_263];
#line 747 "GraphModule.cs"
                                        float csharp2cuda_temp_265 = ((edges)[index]).weight;
#line 747 "GraphModule.cs"
                                        int csharp2cuda_temp_266 = ((edges)[index]).from;
#line 747 "GraphModule.cs"
                                        float csharp2cuda_temp_267 = (outgoing)[csharp2cuda_temp_266];
#line 746 "GraphModule.cs"
                                        float csharp2cuda_temp_268 = __fdiv_rn(__fmul_rn(__fmul_rn(damping, csharp2cuda_temp_264), csharp2cuda_temp_265), csharp2cuda_temp_267);
                                        (*(csharp2cuda_temp_261) = __fadd_rn(csharp2cuda_temp_262, csharp2cuda_temp_268));
#line 745 "GraphModule.cs"
                                        int* csharp2cuda_temp_258 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_258));
                                    }
                                }
#line 748 "GraphModule.cs"
                                {
#line 748 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 749 "GraphModule.cs"
#line 749 "GraphModule.cs"
                                        float* csharp2cuda_temp_270 = &((result)[vertex]);
#line 749 "GraphModule.cs"
                                        float csharp2cuda_temp_271 = (next)[vertex];
                                        (*(csharp2cuda_temp_270) = csharp2cuda_temp_271);
#line 748 "GraphModule.cs"
                                        int* csharp2cuda_temp_269 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_269));
                                    }
                                }
                            }
#line 734 "GraphModule.cs"
                            int* csharp2cuda_temp_244 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_244));
                        }
                    }
#line 751 "GraphModule.cs"
                    break;
                }
#line 753 "GraphModule.cs"
            case 10:
            case 12:
            case 13:
#line 756 "GraphModule.cs"
#line 756 "GraphModule.cs"
                bool csharp2cuda_temp_272 = mathblocks_sequence_set_matrix_shape(output, vertex_count, vertex_count);
                if ((!(csharp2cuda_temp_272)))
                {
#line 757 "GraphModule.cs"
                    break;
                }
#line 758 "GraphModule.cs"
                {
#line 758 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                            break;
#line 759 "GraphModule.cs"
#line 759 "GraphModule.cs"
                        float* csharp2cuda_temp_274 = &((result)[index]);
                        (*(csharp2cuda_temp_274) = 0.0f);
#line 758 "GraphModule.cs"
                        int* csharp2cuda_temp_273 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_273));
                    }
                }
#line 760 "GraphModule.cs"
                {
#line 760 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 760 "GraphModule.cs"
                        int csharp2cuda_temp_276 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_276))))
                            break;
#line 761 "GraphModule.cs"
                        {
#line 762 "GraphModule.cs"
                            int from = ((edges)[index]).from;
#line 763 "GraphModule.cs"
                            int to = ((edges)[index]).to;
#line 764 "GraphModule.cs"
                            float weight = ((edges)[index]).weight;
#line 765 "GraphModule.cs"
                            if (((opcode) == (10)))
#line 766 "GraphModule.cs"
                            {
#line 767 "GraphModule.cs"
#line 767 "GraphModule.cs"
                                float* csharp2cuda_temp_277 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 767 "GraphModule.cs"
                                float csharp2cuda_temp_278 = *(csharp2cuda_temp_277);
                                (*(csharp2cuda_temp_277) = __fadd_rn(csharp2cuda_temp_278, weight));
                            }
                            else
                            {
#line 769 "GraphModule.cs"
                                if (((opcode) == (12)))
#line 770 "GraphModule.cs"
                                {
#line 771 "GraphModule.cs"
#line 771 "GraphModule.cs"
                                    float* csharp2cuda_temp_279 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 771 "GraphModule.cs"
                                    float csharp2cuda_temp_280 = *(csharp2cuda_temp_279);
                                    (*(csharp2cuda_temp_279) = __fadd_rn(csharp2cuda_temp_280, weight));
#line 772 "GraphModule.cs"
#line 772 "GraphModule.cs"
                                    float* csharp2cuda_temp_281 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 772 "GraphModule.cs"
                                    float csharp2cuda_temp_282 = *(csharp2cuda_temp_281);
                                    (*(csharp2cuda_temp_281) = __fadd_rn(csharp2cuda_temp_282, weight));
                                }
                                else
#line 775 "GraphModule.cs"
                                {
#line 776 "GraphModule.cs"
#line 776 "GraphModule.cs"
                                    float* csharp2cuda_temp_283 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 776 "GraphModule.cs"
                                    float csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
                                    (*(csharp2cuda_temp_283) = __fadd_rn(csharp2cuda_temp_284, weight));
#line 777 "GraphModule.cs"
#line 777 "GraphModule.cs"
                                    float* csharp2cuda_temp_285 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 777 "GraphModule.cs"
                                    float csharp2cuda_temp_286 = *(csharp2cuda_temp_285);
                                    (*(csharp2cuda_temp_285) = __fadd_rn(csharp2cuda_temp_286, weight));
#line 778 "GraphModule.cs"
#line 778 "GraphModule.cs"
                                    float* csharp2cuda_temp_287 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 778 "GraphModule.cs"
                                    float csharp2cuda_temp_288 = *(csharp2cuda_temp_287);
                                    (*(csharp2cuda_temp_287) = __fsub_rn(csharp2cuda_temp_288, weight));
#line 779 "GraphModule.cs"
#line 779 "GraphModule.cs"
                                    float* csharp2cuda_temp_289 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 779 "GraphModule.cs"
                                    float csharp2cuda_temp_290 = *(csharp2cuda_temp_289);
                                    (*(csharp2cuda_temp_289) = __fsub_rn(csharp2cuda_temp_290, weight));
                                }
                            }
                        }
#line 760 "GraphModule.cs"
                        int* csharp2cuda_temp_275 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                    }
                }
#line 782 "GraphModule.cs"
                break;
#line 783 "GraphModule.cs"
            case 11:
#line 784 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 785 "GraphModule.cs"
                {
#line 786 "GraphModule.cs"
#line 786 "GraphModule.cs"
                    int* csharp2cuda_temp_291 = &((output)->valid);
                    (*(csharp2cuda_temp_291) = 0);
#line 787 "GraphModule.cs"
                    break;
                }
#line 789 "GraphModule.cs"
                {
#line 790 "GraphModule.cs"
                    int csharp2cuda_temp_292 = (first)->count;
#line 790 "GraphModule.cs"
                    long long count = mathblocks_graph_triangle_count(edges, csharp2cuda_temp_292, ((long long*)(scratch)));
#line 791 "GraphModule.cs"
                    if (((count) > (2147483647LL)))
                    {
#line 792 "GraphModule.cs"
#line 792 "GraphModule.cs"
                        int* csharp2cuda_temp_293 = &((output)->valid);
                        (*(csharp2cuda_temp_293) = 0);
                    }
                    else
                    {
#line 794 "GraphModule.cs"
#line 794 "GraphModule.cs"
                        float* csharp2cuda_temp_294 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_294) = ((float)(count)));
                    }
#line 795 "GraphModule.cs"
                    break;
                }
#line 797 "GraphModule.cs"
            case 14:
#line 798 "GraphModule.cs"
                {
#line 799 "GraphModule.cs"
                    int source = 0;
#line 800 "GraphModule.cs"
#line 800 "GraphModule.cs"
                    float csharp2cuda_temp_295 = (second)->scalar_value;
#line 800 "GraphModule.cs"
                    int* csharp2cuda_temp_296 = &(source);
#line 800 "GraphModule.cs"
                    bool csharp2cuda_temp_297 = mathblocks_nonnegative_integer(csharp2cuda_temp_295, csharp2cuda_temp_296);
#line 800 "GraphModule.cs"
                    bool csharp2cuda_temp_298;
#line 800 "GraphModule.cs"
                    if (!((!(csharp2cuda_temp_297))))
                    {
#line 800 "GraphModule.cs"
                        csharp2cuda_temp_298 = ((source) >= (vertex_count));
                    }
                    else
                    {
#line 800 "GraphModule.cs"
                        csharp2cuda_temp_298 = true;
                    }
                    if (csharp2cuda_temp_298)
#line 801 "GraphModule.cs"
                    {
#line 802 "GraphModule.cs"
#line 802 "GraphModule.cs"
                        int* csharp2cuda_temp_299 = &((output)->valid);
                        (*(csharp2cuda_temp_299) = 0);
#line 803 "GraphModule.cs"
                        break;
                    }
#line 805 "GraphModule.cs"
                    {
#line 805 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 805 "GraphModule.cs"
                            bool csharp2cuda_temp_301 = (output)->valid;
#line 805 "GraphModule.cs"
                            bool csharp2cuda_temp_302;
#line 805 "GraphModule.cs"
                            if (csharp2cuda_temp_301)
                            {
#line 805 "GraphModule.cs"
                                int csharp2cuda_temp_303 = (first)->count;
#line 805 "GraphModule.cs"
                                csharp2cuda_temp_302 = ((index) < (csharp2cuda_temp_303));
                            }
                            else
                            {
#line 805 "GraphModule.cs"
                                csharp2cuda_temp_302 = false;
                            }
                            if (!(csharp2cuda_temp_302))
                                break;
#line 806 "GraphModule.cs"
#line 806 "GraphModule.cs"
                            float csharp2cuda_temp_304 = ((edges)[index]).weight;
                            if (((csharp2cuda_temp_304) < (0.0f)))
                            {
#line 806 "GraphModule.cs"
#line 806 "GraphModule.cs"
                                int* csharp2cuda_temp_305 = &((output)->valid);
                                (*(csharp2cuda_temp_305) = 0);
                            }
#line 805 "GraphModule.cs"
                            int* csharp2cuda_temp_300 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_300));
                        }
                    }
#line 807 "GraphModule.cs"
#line 807 "GraphModule.cs"
                    bool csharp2cuda_temp_306 = (output)->valid;
                    if ((!(csharp2cuda_temp_306)))
                    {
#line 808 "GraphModule.cs"
                        break;
                    }
#line 809 "GraphModule.cs"
#line 809 "GraphModule.cs"
                    bool csharp2cuda_temp_307 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                    if ((!(csharp2cuda_temp_307)))
                    {
#line 810 "GraphModule.cs"
                        break;
                    }
#line 811 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 812 "GraphModule.cs"
                    {
#line 813 "GraphModule.cs"
#line 813 "GraphModule.cs"
                        int* csharp2cuda_temp_308 = &((output)->valid);
                        (*(csharp2cuda_temp_308) = 0);
#line 814 "GraphModule.cs"
                        break;
                    }
#line 816 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 817 "GraphModule.cs"
                    {
#line 817 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 818 "GraphModule.cs"
                            {
#line 819 "GraphModule.cs"
#line 819 "GraphModule.cs"
                                float* csharp2cuda_temp_310 = &((result)[vertex]);
                                (*(csharp2cuda_temp_310) = mathblocks_positive_infinity());
#line 820 "GraphModule.cs"
#line 820 "GraphModule.cs"
                                int* csharp2cuda_temp_311 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_311) = 0);
                            }
#line 817 "GraphModule.cs"
                            int* csharp2cuda_temp_309 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                        }
                    }
#line 822 "GraphModule.cs"
#line 822 "GraphModule.cs"
                    float* csharp2cuda_temp_312 = &((result)[source]);
                    (*(csharp2cuda_temp_312) = 0.0f);
#line 823 "GraphModule.cs"
                    {
#line 823 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (vertex_count))))
                                break;
#line 824 "GraphModule.cs"
                            {
#line 825 "GraphModule.cs"
                                int vertex = -1;
#line 826 "GraphModule.cs"
                                float best = mathblocks_positive_infinity();
#line 827 "GraphModule.cs"
                                {
#line 827 "GraphModule.cs"
                                    int candidate = 0;
                                    while (true)
                                    {
                                        if (!(((candidate) < (vertex_count))))
                                            break;
#line 828 "GraphModule.cs"
#line 828 "GraphModule.cs"
                                        int csharp2cuda_temp_315 = (visited)[candidate];
#line 828 "GraphModule.cs"
                                        bool csharp2cuda_temp_316;
#line 828 "GraphModule.cs"
                                        if ((!(((csharp2cuda_temp_315) != 0))))
                                        {
#line 828 "GraphModule.cs"
                                            float csharp2cuda_temp_317 = (result)[candidate];
#line 828 "GraphModule.cs"
                                            csharp2cuda_temp_316 = ((csharp2cuda_temp_317) < (best));
                                        }
                                        else
                                        {
#line 828 "GraphModule.cs"
                                            csharp2cuda_temp_316 = false;
                                        }
                                        if (csharp2cuda_temp_316)
#line 829 "GraphModule.cs"
                                        {
#line 830 "GraphModule.cs"
#line 830 "GraphModule.cs"
                                            float* csharp2cuda_temp_318 = &(best);
#line 830 "GraphModule.cs"
                                            float csharp2cuda_temp_319 = (result)[candidate];
                                            (*(csharp2cuda_temp_318) = csharp2cuda_temp_319);
#line 831 "GraphModule.cs"
#line 831 "GraphModule.cs"
                                            int* csharp2cuda_temp_320 = &(vertex);
                                            (*(csharp2cuda_temp_320) = candidate);
                                        }
#line 827 "GraphModule.cs"
                                        int* csharp2cuda_temp_314 = &(candidate);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_314));
                                    }
                                }
#line 833 "GraphModule.cs"
                                if (((vertex) < (0)))
                                {
#line 834 "GraphModule.cs"
                                    break;
                                }
#line 835 "GraphModule.cs"
#line 835 "GraphModule.cs"
                                int* csharp2cuda_temp_321 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_321) = 1);
#line 836 "GraphModule.cs"
                                {
#line 836 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 836 "GraphModule.cs"
                                        int csharp2cuda_temp_323 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_323))))
                                            break;
#line 837 "GraphModule.cs"
                                        {
#line 838 "GraphModule.cs"
                                            int csharp2cuda_temp_324 = ((edges)[index]).from;
#line 838 "GraphModule.cs"
                                            int csharp2cuda_temp_325;
#line 838 "GraphModule.cs"
                                            if (((csharp2cuda_temp_324) == (vertex)))
                                            {
#line 838 "GraphModule.cs"
                                                csharp2cuda_temp_325 = ((edges)[index]).to;
                                            }
                                            else
                                            {
#line 840 "GraphModule.cs"
                                                int csharp2cuda_temp_326 = ((edges)[index]).to;
#line 840 "GraphModule.cs"
                                                int csharp2cuda_temp_327;
#line 840 "GraphModule.cs"
                                                if (((csharp2cuda_temp_326) == (vertex)))
                                                {
#line 840 "GraphModule.cs"
                                                    csharp2cuda_temp_327 = ((edges)[index]).from;
                                                }
                                                else
                                                {
#line 840 "GraphModule.cs"
                                                    csharp2cuda_temp_327 = csharp2cuda_i32_neg(1);
                                                }
#line 838 "GraphModule.cs"
                                                csharp2cuda_temp_325 = csharp2cuda_temp_327;
                                            }
#line 838 "GraphModule.cs"
                                            int neighbor = csharp2cuda_temp_325;
#line 843 "GraphModule.cs"
                                            if (((neighbor) < (0)))
                                            {
#line 844 "GraphModule.cs"
                                                goto csharp2cuda_for_continue_31;
                                            }
#line 845 "GraphModule.cs"
                                            float csharp2cuda_temp_328 = (result)[vertex];
#line 845 "GraphModule.cs"
                                            float csharp2cuda_temp_329 = ((edges)[index]).weight;
#line 845 "GraphModule.cs"
                                            float candidate = __fadd_rn(csharp2cuda_temp_328, csharp2cuda_temp_329);
#line 846 "GraphModule.cs"
#line 846 "GraphModule.cs"
                                            float* csharp2cuda_temp_330 = &((result)[neighbor]);
#line 846 "GraphModule.cs"
                                            float csharp2cuda_temp_331 = (result)[neighbor];
#line 846 "GraphModule.cs"
                                            float csharp2cuda_temp_332;
#line 846 "GraphModule.cs"
                                            if (((csharp2cuda_temp_331) < (candidate)))
                                            {
#line 846 "GraphModule.cs"
                                                csharp2cuda_temp_332 = (result)[neighbor];
                                            }
                                            else
                                            {
#line 846 "GraphModule.cs"
                                                csharp2cuda_temp_332 = candidate;
                                            }
                                            (*(csharp2cuda_temp_330) = csharp2cuda_temp_332);
                                        }
                                        csharp2cuda_for_continue_31:
#line 836 "GraphModule.cs"
                                        int* csharp2cuda_temp_322 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_322));
                                    }
                                }
                            }
#line 823 "GraphModule.cs"
                            int* csharp2cuda_temp_313 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_313));
                        }
                    }
#line 851 "GraphModule.cs"
                    break;
                }
        }
#line 855 "GraphModule.cs"
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_333 = (output)->valid;
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_334;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_333)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_334 = ((opcode) != (3));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_334 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_335;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_334)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_335 = ((opcode) != (4));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_335 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_336;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_335)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_336 = ((opcode) != (5));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_336 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_337;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_336)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_337 = ((opcode) != (7));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_337 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_338;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_337)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_338 = ((opcode) != (8));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_338 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_339;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_338)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_339 = ((opcode) != (9));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_339 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_340;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_339)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_340 = ((opcode) != (10));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_340 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_341;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_340)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_341 = ((opcode) != (12));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_341 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_342;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_341)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_342 = ((opcode) != (13));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_342 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_343;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_342)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_343 = ((opcode) != (14));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_343 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_344;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_343)
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_344 = ((opcode) != (15));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_344 = false;
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_345;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_344)
        {
#line 858 "GraphModule.cs"
            float csharp2cuda_temp_346 = (output)->scalar_value;
#line 855 "GraphModule.cs"
            csharp2cuda_temp_345 = (!(isfinite(csharp2cuda_temp_346)));
        }
        else
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_345 = false;
        }
        if (csharp2cuda_temp_345)
#line 859 "GraphModule.cs"
        {
#line 860 "GraphModule.cs"
#line 860 "GraphModule.cs"
            int* csharp2cuda_temp_347 = &((output)->valid);
            (*(csharp2cuda_temp_347) = 0);
        }
#line 862 "GraphModule.cs"
#line 862 "GraphModule.cs"
        bool csharp2cuda_temp_348 = (output)->valid;
#line 862 "GraphModule.cs"
        bool csharp2cuda_temp_349;
#line 862 "GraphModule.cs"
        if (csharp2cuda_temp_348)
        {
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_350;
#line 863 "GraphModule.cs"
            if (!(((opcode) == (3))))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_350 = ((opcode) == (5));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_350 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_351;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_350))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_351 = ((opcode) == (9));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_351 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_352;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_351))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_352 = ((opcode) == (10));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_352 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_353;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_352))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_353 = ((opcode) == (12));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_353 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_354;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_353))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_354 = ((opcode) == (13));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_354 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_355;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_354))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_355 = ((opcode) == (14));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_355 = true;
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_356;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_355))
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_356 = ((opcode) == (15));
            }
            else
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_356 = true;
            }
#line 862 "GraphModule.cs"
            csharp2cuda_temp_349 = csharp2cuda_temp_356;
        }
        else
        {
#line 862 "GraphModule.cs"
            csharp2cuda_temp_349 = false;
        }
        if (csharp2cuda_temp_349)
#line 865 "GraphModule.cs"
        {
#line 866 "GraphModule.cs"
            {
#line 866 "GraphModule.cs"
                int index = 0;
                while (true)
                {
#line 866 "GraphModule.cs"
                    int csharp2cuda_temp_358 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_358))))
                        break;
#line 867 "GraphModule.cs"
#line 867 "GraphModule.cs"
                    float csharp2cuda_temp_359 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_359))))
                    {
#line 867 "GraphModule.cs"
#line 867 "GraphModule.cs"
                        int* csharp2cuda_temp_360 = &((output)->valid);
                        (*(csharp2cuda_temp_360) = 0);
                    }
#line 866 "GraphModule.cs"
                    int* csharp2cuda_temp_357 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_357));
                }
            }
        }
    }
}

#line 329 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right)
#line 333 "GraphModule.cs"
{
#line 334 "GraphModule.cs"
#line 334 "GraphModule.cs"
    float csharp2cuda_temp_0 = (*(left)).weight;
#line 334 "GraphModule.cs"
    float csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 335 "GraphModule.cs"
        return true;
    }
#line 336 "GraphModule.cs"
#line 336 "GraphModule.cs"
    float csharp2cuda_temp_2 = (*(right)).weight;
#line 336 "GraphModule.cs"
    float csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 337 "GraphModule.cs"
        return false;
    }
#line 338 "GraphModule.cs"
#line 338 "GraphModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 338 "GraphModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 339 "GraphModule.cs"
        return true;
    }
#line 340 "GraphModule.cs"
#line 340 "GraphModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 340 "GraphModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 341 "GraphModule.cs"
        return false;
    }
#line 342 "GraphModule.cs"
#line 342 "GraphModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 342 "GraphModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 193 "GraphModule.cs"
__device__ int mathblocks_graph_end_ids(
    const long long* pairs,
    const long long* swapped,
    int pair_count,
    int* ids)
#line 199 "GraphModule.cs"
{
#line 200 "GraphModule.cs"
    int count = 0;
#line 201 "GraphModule.cs"
    int left = 0;
#line 202 "GraphModule.cs"
    int right = 0;
#line 203 "GraphModule.cs"
    while (true)
    {
#line 203 "GraphModule.cs"
        bool csharp2cuda_temp_0;
#line 203 "GraphModule.cs"
        if (!(((left) < (pair_count))))
        {
#line 203 "GraphModule.cs"
            csharp2cuda_temp_0 = ((right) < (pair_count));
        }
        else
        {
#line 203 "GraphModule.cs"
            csharp2cuda_temp_0 = true;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 204 "GraphModule.cs"
        {
#line 205 "GraphModule.cs"
            int csharp2cuda_temp_1;
#line 205 "GraphModule.cs"
            if (((left) < (pair_count)))
            {
#line 205 "GraphModule.cs"
                long long csharp2cuda_temp_2 = (pairs)[left];
#line 205 "GraphModule.cs"
                csharp2cuda_temp_1 = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_2, 32));
            }
            else
            {
#line 205 "GraphModule.cs"
                csharp2cuda_temp_1 = 2147483647;
            }
#line 205 "GraphModule.cs"
            int low = csharp2cuda_temp_1;
#line 206 "GraphModule.cs"
            int csharp2cuda_temp_3;
#line 206 "GraphModule.cs"
            if (((right) < (pair_count)))
            {
#line 206 "GraphModule.cs"
                long long csharp2cuda_temp_4 = (swapped)[right];
#line 206 "GraphModule.cs"
                csharp2cuda_temp_3 = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_4, 32));
            }
            else
            {
#line 206 "GraphModule.cs"
                csharp2cuda_temp_3 = 2147483647;
            }
#line 206 "GraphModule.cs"
            int high = csharp2cuda_temp_3;
#line 207 "GraphModule.cs"
            int csharp2cuda_temp_5;
#line 207 "GraphModule.cs"
            if (((low) < (high)))
            {
#line 207 "GraphModule.cs"
                csharp2cuda_temp_5 = low;
            }
            else
            {
#line 207 "GraphModule.cs"
                csharp2cuda_temp_5 = high;
            }
#line 207 "GraphModule.cs"
            int next = csharp2cuda_temp_5;
#line 208 "GraphModule.cs"
#line 208 "GraphModule.cs"
            int* csharp2cuda_temp_6 = &(count);
#line 208 "GraphModule.cs"
            int csharp2cuda_temp_7 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 208 "GraphModule.cs"
            int* csharp2cuda_temp_8 = &((ids)[csharp2cuda_temp_7]);
            (*(csharp2cuda_temp_8) = next);
#line 209 "GraphModule.cs"
            while (true)
            {
#line 209 "GraphModule.cs"
                bool csharp2cuda_temp_9;
#line 209 "GraphModule.cs"
                if (((left) < (pair_count)))
                {
#line 209 "GraphModule.cs"
                    long long csharp2cuda_temp_10 = (pairs)[left];
#line 209 "GraphModule.cs"
                    csharp2cuda_temp_9 = ((csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_10, 32))) == (next));
                }
                else
                {
#line 209 "GraphModule.cs"
                    csharp2cuda_temp_9 = false;
                }
                if (!(csharp2cuda_temp_9))
                    break;
#line 210 "GraphModule.cs"
#line 210 "GraphModule.cs"
                int* csharp2cuda_temp_11 = &(left);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
            }
#line 211 "GraphModule.cs"
            while (true)
            {
#line 211 "GraphModule.cs"
                bool csharp2cuda_temp_12;
#line 211 "GraphModule.cs"
                if (((right) < (pair_count)))
                {
#line 211 "GraphModule.cs"
                    long long csharp2cuda_temp_13 = (swapped)[right];
#line 211 "GraphModule.cs"
                    csharp2cuda_temp_12 = ((csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_13, 32))) == (next));
                }
                else
                {
#line 211 "GraphModule.cs"
                    csharp2cuda_temp_12 = false;
                }
                if (!(csharp2cuda_temp_12))
                    break;
#line 212 "GraphModule.cs"
#line 212 "GraphModule.cs"
                int* csharp2cuda_temp_14 = &(right);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
            }
        }
    }
#line 214 "GraphModule.cs"
    return count;
}

#line 345 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex)
#line 347 "GraphModule.cs"
{
#line 348 "GraphModule.cs"
    while (true)
    {
#line 348 "GraphModule.cs"
        int csharp2cuda_temp_0 = (parent)[vertex];
        if (!(((csharp2cuda_temp_0) != (vertex))))
            break;
#line 349 "GraphModule.cs"
        {
#line 350 "GraphModule.cs"
#line 350 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[vertex]);
#line 350 "GraphModule.cs"
            int csharp2cuda_temp_2 = (parent)[vertex];
#line 350 "GraphModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 351 "GraphModule.cs"
#line 351 "GraphModule.cs"
            int* csharp2cuda_temp_4 = &(vertex);
#line 351 "GraphModule.cs"
            int csharp2cuda_temp_5 = (parent)[vertex];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 353 "GraphModule.cs"
    return vertex;
}

#line 146 "GraphModule.cs"
__device__ int mathblocks_graph_id_position(const int* ids, int count, int value)
#line 148 "GraphModule.cs"
{
#line 149 "GraphModule.cs"
    int low = 0;
#line 150 "GraphModule.cs"
    int high = csharp2cuda_i32_sub(count, 1);
#line 151 "GraphModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 152 "GraphModule.cs"
        {
#line 153 "GraphModule.cs"
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 153 "GraphModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
#line 154 "GraphModule.cs"
#line 154 "GraphModule.cs"
            int csharp2cuda_temp_1 = (ids)[middle];
            if (((csharp2cuda_temp_1) < (value)))
            {
#line 155 "GraphModule.cs"
#line 155 "GraphModule.cs"
                int* csharp2cuda_temp_2 = &(low);
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 157 "GraphModule.cs"
#line 157 "GraphModule.cs"
                int* csharp2cuda_temp_3 = &(high);
                (*(csharp2cuda_temp_3) = middle);
            }
        }
    }
#line 159 "GraphModule.cs"
    return low;
}

#line 74 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count)
#line 76 "GraphModule.cs"
{
#line 77 "GraphModule.cs"
    MathBlockGraphKernelEdge* source = edges;
#line 78 "GraphModule.cs"
    MathBlockGraphKernelEdge* target = buffer;
#line 79 "GraphModule.cs"
    {
#line 79 "GraphModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 80 "GraphModule.cs"
            {
#line 81 "GraphModule.cs"
                {
#line 81 "GraphModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 82 "GraphModule.cs"
                        {
#line 83 "GraphModule.cs"
                            int csharp2cuda_temp_4;
#line 83 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 83 "GraphModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 83 "GraphModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 83 "GraphModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 84 "GraphModule.cs"
                            int csharp2cuda_temp_5;
#line 84 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 84 "GraphModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 84 "GraphModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 84 "GraphModule.cs"
                            int end = csharp2cuda_temp_5;
#line 85 "GraphModule.cs"
                            int left = start;
#line 86 "GraphModule.cs"
                            int right = middle;
#line 87 "GraphModule.cs"
                            int position = start;
#line 88 "GraphModule.cs"
                            while (true)
                            {
#line 88 "GraphModule.cs"
                                bool csharp2cuda_temp_6;
#line 88 "GraphModule.cs"
                                if (((left) < (middle)))
                                {
#line 88 "GraphModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 88 "GraphModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 89 "GraphModule.cs"
                                {
#line 90 "GraphModule.cs"
#line 90 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 90 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_8 = &((source)[left]);
                                    if (mathblocks_graph_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
                                    {
#line 91 "GraphModule.cs"
#line 91 "GraphModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 91 "GraphModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 91 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 91 "GraphModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 91 "GraphModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 91 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 93 "GraphModule.cs"
#line 93 "GraphModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 93 "GraphModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 93 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 93 "GraphModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 93 "GraphModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 93 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 95 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 96 "GraphModule.cs"
#line 96 "GraphModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 96 "GraphModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 96 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 96 "GraphModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 96 "GraphModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 96 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 97 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 98 "GraphModule.cs"
#line 98 "GraphModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 98 "GraphModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 98 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 98 "GraphModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 98 "GraphModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 98 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 81 "GraphModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 81 "GraphModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 100 "GraphModule.cs"
                MathBlockGraphKernelEdge* sorted = target;
#line 101 "GraphModule.cs"
#line 101 "GraphModule.cs"
                MathBlockGraphKernelEdge** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 102 "GraphModule.cs"
#line 102 "GraphModule.cs"
                MathBlockGraphKernelEdge** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 79 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 79 "GraphModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 104 "GraphModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
    {
#line 105 "GraphModule.cs"
        {
#line 105 "GraphModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 106 "GraphModule.cs"
#line 106 "GraphModule.cs"
                MathBlockGraphKernelEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 106 "GraphModule.cs"
                MathBlockGraphKernelEdge csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 105 "GraphModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 110 "GraphModule.cs"
__device__ void mathblocks_graph_sort_keys(long long* keys, long long* buffer, int count)
#line 112 "GraphModule.cs"
{
#line 113 "GraphModule.cs"
    long long* source = keys;
#line 114 "GraphModule.cs"
    long long* target = buffer;
#line 115 "GraphModule.cs"
    {
#line 115 "GraphModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 116 "GraphModule.cs"
            {
#line 117 "GraphModule.cs"
                {
#line 117 "GraphModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 118 "GraphModule.cs"
                        {
#line 119 "GraphModule.cs"
                            int csharp2cuda_temp_4;
#line 119 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 119 "GraphModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 119 "GraphModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 119 "GraphModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 120 "GraphModule.cs"
                            int csharp2cuda_temp_5;
#line 120 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 120 "GraphModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 120 "GraphModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 120 "GraphModule.cs"
                            int end = csharp2cuda_temp_5;
#line 121 "GraphModule.cs"
                            int left = start;
#line 122 "GraphModule.cs"
                            int right = middle;
#line 123 "GraphModule.cs"
                            int position = start;
#line 124 "GraphModule.cs"
                            while (true)
                            {
#line 124 "GraphModule.cs"
                                bool csharp2cuda_temp_6;
#line 124 "GraphModule.cs"
                                if (((left) < (middle)))
                                {
#line 124 "GraphModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 124 "GraphModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 125 "GraphModule.cs"
                                {
#line 126 "GraphModule.cs"
#line 126 "GraphModule.cs"
                                    long long csharp2cuda_temp_7 = (source)[right];
#line 126 "GraphModule.cs"
                                    long long csharp2cuda_temp_8 = (source)[left];
                                    if (((csharp2cuda_temp_7) < (csharp2cuda_temp_8)))
                                    {
#line 127 "GraphModule.cs"
#line 127 "GraphModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 127 "GraphModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 127 "GraphModule.cs"
                                        long long* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 127 "GraphModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 127 "GraphModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 127 "GraphModule.cs"
                                        long long csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 129 "GraphModule.cs"
#line 129 "GraphModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 129 "GraphModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 129 "GraphModule.cs"
                                        long long* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 129 "GraphModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 129 "GraphModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 129 "GraphModule.cs"
                                        long long csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 131 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 132 "GraphModule.cs"
#line 132 "GraphModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 132 "GraphModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 132 "GraphModule.cs"
                                long long* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 132 "GraphModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 132 "GraphModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 132 "GraphModule.cs"
                                long long csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 133 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 134 "GraphModule.cs"
#line 134 "GraphModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 134 "GraphModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 134 "GraphModule.cs"
                                long long* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 134 "GraphModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 134 "GraphModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 134 "GraphModule.cs"
                                long long csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 117 "GraphModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 117 "GraphModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 136 "GraphModule.cs"
                long long* sorted = target;
#line 137 "GraphModule.cs"
#line 137 "GraphModule.cs"
                long long** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 138 "GraphModule.cs"
#line 138 "GraphModule.cs"
                long long** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 115 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 115 "GraphModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 140 "GraphModule.cs"
    if (((((void*)(source))) != (((void*)(keys)))))
    {
#line 141 "GraphModule.cs"
        {
#line 141 "GraphModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 142 "GraphModule.cs"
#line 142 "GraphModule.cs"
                long long* csharp2cuda_temp_36 = &((keys)[index]);
#line 142 "GraphModule.cs"
                long long csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 141 "GraphModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 220 "GraphModule.cs"
__device__ long long mathblocks_graph_triangle_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* scratch)
#line 225 "GraphModule.cs"
{
#line 226 "GraphModule.cs"
    long long* pairs = scratch;
#line 227 "GraphModule.cs"
    long long* buffer = csharp2cuda_pointer_add(pairs, edge_count);
#line 228 "GraphModule.cs"
    long long* swapped = csharp2cuda_pointer_add(buffer, edge_count);
#line 229 "GraphModule.cs"
    int pair_count = mathblocks_graph_connected_pairs(edges, edge_count, pairs, buffer);
#line 230 "GraphModule.cs"
    {
#line 230 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (pair_count))))
                break;
#line 231 "GraphModule.cs"
#line 231 "GraphModule.cs"
            long long* csharp2cuda_temp_1 = &((swapped)[index]);
#line 231 "GraphModule.cs"
            long long csharp2cuda_temp_2 = (pairs)[index];
#line 231 "GraphModule.cs"
            long long csharp2cuda_temp_3 = (pairs)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_i64_shl(csharp2cuda_i64_and(csharp2cuda_temp_2, 4294967295LL), 32), csharp2cuda_i64_shr(csharp2cuda_temp_3, 32)));
#line 230 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 232 "GraphModule.cs"
    mathblocks_graph_sort_keys(swapped, buffer, pair_count);
#line 233 "GraphModule.cs"
    int* ids = ((int*)(buffer));
#line 234 "GraphModule.cs"
    int id_count = mathblocks_graph_end_ids(pairs, swapped, pair_count, ids);
#line 236 "GraphModule.cs"
    int* degrees = ((int*)(swapped));
#line 237 "GraphModule.cs"
    {
#line 237 "GraphModule.cs"
        int vertex = 0;
        while (true)
        {
            if (!(((vertex) <= (id_count))))
                break;
#line 238 "GraphModule.cs"
#line 238 "GraphModule.cs"
            int* csharp2cuda_temp_5 = &((degrees)[vertex]);
            (*(csharp2cuda_temp_5) = 0);
#line 237 "GraphModule.cs"
            int* csharp2cuda_temp_4 = &(vertex);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 239 "GraphModule.cs"
    {
#line 239 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (pair_count))))
                break;
#line 240 "GraphModule.cs"
            {
#line 241 "GraphModule.cs"
                long long csharp2cuda_temp_7 = (pairs)[index];
#line 241 "GraphModule.cs"
                int one = mathblocks_graph_id_position(ids, id_count, csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_7, 32)));
#line 242 "GraphModule.cs"
                long long csharp2cuda_temp_8 = (pairs)[index];
#line 242 "GraphModule.cs"
                int two = mathblocks_graph_id_position(ids, id_count, csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_8, 4294967295LL)));
#line 243 "GraphModule.cs"
#line 243 "GraphModule.cs"
                long long* csharp2cuda_temp_9 = &((pairs)[index]);
                (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_i64_shl(((long long)(one)), 32), ((long long)(two))));
#line 244 "GraphModule.cs"
#line 244 "GraphModule.cs"
                int* csharp2cuda_temp_10 = &((degrees)[one]);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 245 "GraphModule.cs"
#line 245 "GraphModule.cs"
                int* csharp2cuda_temp_11 = &((degrees)[two]);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
            }
#line 239 "GraphModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 247 "GraphModule.cs"
    {
#line 247 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (pair_count))))
                break;
#line 248 "GraphModule.cs"
            {
#line 249 "GraphModule.cs"
                long long csharp2cuda_temp_13 = (pairs)[index];
#line 249 "GraphModule.cs"
                int one = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_13, 32));
#line 250 "GraphModule.cs"
                long long csharp2cuda_temp_14 = (pairs)[index];
#line 250 "GraphModule.cs"
                int two = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_14, 4294967295LL));
#line 251 "GraphModule.cs"
#line 251 "GraphModule.cs"
                int csharp2cuda_temp_15 = (degrees)[one];
#line 251 "GraphModule.cs"
                int csharp2cuda_temp_16 = (degrees)[two];
                if (((csharp2cuda_temp_15) > (csharp2cuda_temp_16)))
                {
#line 252 "GraphModule.cs"
#line 252 "GraphModule.cs"
                    long long* csharp2cuda_temp_17 = &((pairs)[index]);
                    (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_i64_shl(((long long)(two)), 32), ((long long)(one))));
                }
            }
#line 247 "GraphModule.cs"
            int* csharp2cuda_temp_12 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 255 "GraphModule.cs"
    mathblocks_graph_sort_keys(pairs, buffer, pair_count);
#line 257 "GraphModule.cs"
    int* starts = degrees;
#line 258 "GraphModule.cs"
    {
#line 258 "GraphModule.cs"
        int vertex = 0;
        while (true)
        {
            if (!(((vertex) <= (id_count))))
                break;
#line 259 "GraphModule.cs"
#line 259 "GraphModule.cs"
            int* csharp2cuda_temp_19 = &((starts)[vertex]);
            (*(csharp2cuda_temp_19) = 0);
#line 258 "GraphModule.cs"
            int* csharp2cuda_temp_18 = &(vertex);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
        }
    }
#line 260 "GraphModule.cs"
    {
#line 260 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (pair_count))))
                break;
#line 261 "GraphModule.cs"
#line 261 "GraphModule.cs"
            long long csharp2cuda_temp_21 = (pairs)[index];
#line 261 "GraphModule.cs"
            int* csharp2cuda_temp_22 = &((starts)[csharp2cuda_i32_add(csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_21, 32)), 1)]);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 260 "GraphModule.cs"
            int* csharp2cuda_temp_20 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 262 "GraphModule.cs"
    {
#line 262 "GraphModule.cs"
        int vertex = 0;
        while (true)
        {
            if (!(((vertex) < (id_count))))
                break;
#line 263 "GraphModule.cs"
#line 263 "GraphModule.cs"
            int* csharp2cuda_temp_24 = &((starts)[csharp2cuda_i32_add(vertex, 1)]);
#line 263 "GraphModule.cs"
            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 263 "GraphModule.cs"
            int csharp2cuda_temp_26 = (starts)[vertex];
            (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 262 "GraphModule.cs"
            int* csharp2cuda_temp_23 = &(vertex);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
        }
    }
#line 265 "GraphModule.cs"
    long long count = 0LL;
#line 266 "GraphModule.cs"
    {
#line 266 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (pair_count))))
                break;
#line 267 "GraphModule.cs"
            {
#line 268 "GraphModule.cs"
                long long csharp2cuda_temp_28 = (pairs)[index];
#line 268 "GraphModule.cs"
                int one = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_28, 32));
#line 269 "GraphModule.cs"
                long long csharp2cuda_temp_29 = (pairs)[index];
#line 269 "GraphModule.cs"
                int two = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_29, 4294967295LL));
#line 270 "GraphModule.cs"
                int left = (starts)[one];
#line 271 "GraphModule.cs"
                int left_end = (starts)[csharp2cuda_i32_add(one, 1)];
#line 272 "GraphModule.cs"
                int right = (starts)[two];
#line 273 "GraphModule.cs"
                int right_end = (starts)[csharp2cuda_i32_add(two, 1)];
#line 274 "GraphModule.cs"
                while (true)
                {
#line 274 "GraphModule.cs"
                    bool csharp2cuda_temp_30;
#line 274 "GraphModule.cs"
                    if (((left) < (left_end)))
                    {
#line 274 "GraphModule.cs"
                        csharp2cuda_temp_30 = ((right) < (right_end));
                    }
                    else
                    {
#line 274 "GraphModule.cs"
                        csharp2cuda_temp_30 = false;
                    }
                    if (!(csharp2cuda_temp_30))
                        break;
#line 275 "GraphModule.cs"
                    {
#line 276 "GraphModule.cs"
                        long long csharp2cuda_temp_31 = (pairs)[left];
#line 276 "GraphModule.cs"
                        int left_neighbor = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_31, 4294967295LL));
#line 277 "GraphModule.cs"
                        long long csharp2cuda_temp_32 = (pairs)[right];
#line 277 "GraphModule.cs"
                        int right_neighbor = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_32, 4294967295LL));
#line 278 "GraphModule.cs"
                        if (((left_neighbor) == (right_neighbor)))
                        {
#line 279 "GraphModule.cs"
#line 279 "GraphModule.cs"
                            long long* csharp2cuda_temp_33 = &(count);
                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_33));
                        }
#line 280 "GraphModule.cs"
                        if (((left_neighbor) <= (right_neighbor)))
                        {
#line 281 "GraphModule.cs"
#line 281 "GraphModule.cs"
                            int* csharp2cuda_temp_34 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                        }
#line 282 "GraphModule.cs"
                        if (((left_neighbor) >= (right_neighbor)))
                        {
#line 283 "GraphModule.cs"
#line 283 "GraphModule.cs"
                            int* csharp2cuda_temp_35 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
                        }
                    }
                }
            }
#line 266 "GraphModule.cs"
            int* csharp2cuda_temp_27 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
        }
    }
#line 286 "GraphModule.cs"
    return count;
}