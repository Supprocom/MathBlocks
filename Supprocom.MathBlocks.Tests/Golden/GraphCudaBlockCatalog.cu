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

#line 59 "GraphModule.cs"
struct MathBlockGraphKernelEdge
{
    int from;
    int to;
    float weight;
};

#line 103 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue);

#line 170 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 143 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right);

#line 159 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex);

#line 68 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count);

#line 103 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue)
#line 110 "GraphModule.cs"
{
#line 111 "GraphModule.cs"
    {
#line 111 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (vertex_count))))
                break;
#line 112 "GraphModule.cs"
#line 112 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((visited)[index]);
            (*(csharp2cuda_temp_1) = 0);
#line 111 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 113 "GraphModule.cs"
    int components = 0;
#line 114 "GraphModule.cs"
    {
#line 114 "GraphModule.cs"
        int start = 0;
        while (true)
        {
            if (!(((start) < (vertex_count))))
                break;
#line 115 "GraphModule.cs"
            {
#line 116 "GraphModule.cs"
#line 116 "GraphModule.cs"
                int csharp2cuda_temp_3 = (visited)[start];
                if (((csharp2cuda_temp_3) != 0))
                {
#line 117 "GraphModule.cs"
                    goto csharp2cuda_for_continue_2;
                }
#line 118 "GraphModule.cs"
#line 118 "GraphModule.cs"
                int* csharp2cuda_temp_4 = &(components);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 119 "GraphModule.cs"
                int head = 0;
#line 120 "GraphModule.cs"
                int tail = 0;
#line 121 "GraphModule.cs"
#line 121 "GraphModule.cs"
                int* csharp2cuda_temp_5 = &(tail);
#line 121 "GraphModule.cs"
                int csharp2cuda_temp_6 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 121 "GraphModule.cs"
                int* csharp2cuda_temp_7 = &((queue)[csharp2cuda_temp_6]);
                (*(csharp2cuda_temp_7) = start);
#line 122 "GraphModule.cs"
#line 122 "GraphModule.cs"
                int* csharp2cuda_temp_8 = &((visited)[start]);
                (*(csharp2cuda_temp_8) = 1);
#line 123 "GraphModule.cs"
                while (true)
                {
                    if (!(((head) < (tail))))
                        break;
#line 124 "GraphModule.cs"
                    {
#line 125 "GraphModule.cs"
                        int* csharp2cuda_temp_9 = &(head);
#line 125 "GraphModule.cs"
                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 125 "GraphModule.cs"
                        int vertex = (queue)[csharp2cuda_temp_10];
#line 126 "GraphModule.cs"
                        {
#line 126 "GraphModule.cs"
                            int edge_index = 0;
                            while (true)
                            {
                                if (!(((edge_index) < (edge_count))))
                                    break;
#line 127 "GraphModule.cs"
                                {
#line 128 "GraphModule.cs"
                                    int csharp2cuda_temp_12 = ((edges)[edge_index]).from;
#line 128 "GraphModule.cs"
                                    int csharp2cuda_temp_13;
#line 128 "GraphModule.cs"
                                    if (((csharp2cuda_temp_12) == (vertex)))
                                    {
#line 128 "GraphModule.cs"
                                        csharp2cuda_temp_13 = ((edges)[edge_index]).to;
                                    }
                                    else
                                    {
#line 130 "GraphModule.cs"
                                        int csharp2cuda_temp_14 = ((edges)[edge_index]).to;
#line 130 "GraphModule.cs"
                                        int csharp2cuda_temp_15;
#line 130 "GraphModule.cs"
                                        if (((csharp2cuda_temp_14) == (vertex)))
                                        {
#line 130 "GraphModule.cs"
                                            csharp2cuda_temp_15 = ((edges)[edge_index]).from;
                                        }
                                        else
                                        {
#line 130 "GraphModule.cs"
                                            csharp2cuda_temp_15 = csharp2cuda_i32_neg(1);
                                        }
#line 128 "GraphModule.cs"
                                        csharp2cuda_temp_13 = csharp2cuda_temp_15;
                                    }
#line 128 "GraphModule.cs"
                                    int neighbor = csharp2cuda_temp_13;
#line 133 "GraphModule.cs"
#line 133 "GraphModule.cs"
                                    bool csharp2cuda_temp_16;
#line 133 "GraphModule.cs"
                                    if (!(((neighbor) < (0))))
                                    {
#line 133 "GraphModule.cs"
                                        int csharp2cuda_temp_17 = (visited)[neighbor];
#line 133 "GraphModule.cs"
                                        csharp2cuda_temp_16 = ((csharp2cuda_temp_17) != 0);
                                    }
                                    else
                                    {
#line 133 "GraphModule.cs"
                                        csharp2cuda_temp_16 = true;
                                    }
                                    if (csharp2cuda_temp_16)
                                    {
#line 134 "GraphModule.cs"
                                        goto csharp2cuda_for_continue_1;
                                    }
#line 135 "GraphModule.cs"
#line 135 "GraphModule.cs"
                                    int* csharp2cuda_temp_18 = &((visited)[neighbor]);
                                    (*(csharp2cuda_temp_18) = 1);
#line 136 "GraphModule.cs"
#line 136 "GraphModule.cs"
                                    int* csharp2cuda_temp_19 = &(tail);
#line 136 "GraphModule.cs"
                                    int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 136 "GraphModule.cs"
                                    int* csharp2cuda_temp_21 = &((queue)[csharp2cuda_temp_20]);
                                    (*(csharp2cuda_temp_21) = neighbor);
                                }
                                csharp2cuda_for_continue_1:
#line 126 "GraphModule.cs"
                                int* csharp2cuda_temp_11 = &(edge_index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                            }
                        }
                    }
                }
            }
            csharp2cuda_for_continue_2:
#line 114 "GraphModule.cs"
            int* csharp2cuda_temp_2 = &(start);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 140 "GraphModule.cs"
    return components;
}

#line 170 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 176 "GraphModule.cs"
{
#line 177 "GraphModule.cs"
    int thread = threadIdx.x;
#line 178 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 178 "GraphModule.cs"
    if (((input_count) > (0)))
    {
#line 178 "GraphModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 178 "GraphModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 178 "GraphModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 179 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 179 "GraphModule.cs"
    if (((input_count) > (1)))
    {
#line 179 "GraphModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 179 "GraphModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 179 "GraphModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 180 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 180 "GraphModule.cs"
    if (((input_count) > (2)))
    {
#line 180 "GraphModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 180 "GraphModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 180 "GraphModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 181 "GraphModule.cs"
    if (((thread) == (0)))
#line 182 "GraphModule.cs"
    {
#line 183 "GraphModule.cs"
#line 183 "GraphModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 184 "GraphModule.cs"
#line 184 "GraphModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 185 "GraphModule.cs"
#line 185 "GraphModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 186 "GraphModule.cs"
#line 186 "GraphModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 187 "GraphModule.cs"
#line 187 "GraphModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 187 "GraphModule.cs"
        bool csharp2cuda_temp_8;
#line 187 "GraphModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 187 "GraphModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 187 "GraphModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 188 "GraphModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 189 "GraphModule.cs"
#line 189 "GraphModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 189 "GraphModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 189 "GraphModule.cs"
            bool csharp2cuda_temp_11;
#line 189 "GraphModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 189 "GraphModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 189 "GraphModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 190 "GraphModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 191 "GraphModule.cs"
#line 191 "GraphModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 191 "GraphModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 191 "GraphModule.cs"
            bool csharp2cuda_temp_14;
#line 191 "GraphModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 191 "GraphModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 191 "GraphModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 193 "GraphModule.cs"
    __syncthreads();
#line 194 "GraphModule.cs"
#line 194 "GraphModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 195 "GraphModule.cs"
        return;
    }
#line 198 "GraphModule.cs"
    MathBlockGraphKernelEdge* csharp2cuda_temp_16;
#line 198 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 198 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(nullptr));
    }
    else
    {
#line 198 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 198 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_17));
    }
#line 197 "GraphModule.cs"
    const MathBlockGraphKernelEdge* edges = csharp2cuda_temp_16;
#line 199 "GraphModule.cs"
    float* csharp2cuda_temp_18;
#line 199 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 199 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 199 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_19 = (first)->data_pointer;
#line 199 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 199 "GraphModule.cs"
    const float* matrix = csharp2cuda_temp_18;
#line 200 "GraphModule.cs"
    int* csharp2cuda_temp_20;
#line 200 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 200 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 200 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_21 = (second)->data_pointer;
#line 200 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 200 "GraphModule.cs"
    const int* boolean_values = csharp2cuda_temp_20;
#line 201 "GraphModule.cs"
    float* csharp2cuda_temp_22;
#line 201 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 201 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
    }
    else
    {
#line 201 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_23 = (second)->data_pointer;
#line 201 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
    }
#line 201 "GraphModule.cs"
    const float* vector = csharp2cuda_temp_22;
#line 202 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->data_pointer;
#line 202 "GraphModule.cs"
    float* result = ((float*)(csharp2cuda_temp_24));
#line 203 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 203 "GraphModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_25));
#line 205 "GraphModule.cs"
    if (((thread) == (0)))
#line 206 "GraphModule.cs"
    {
#line 207 "GraphModule.cs"
        int vertex_count = (first)->rows;
#line 208 "GraphModule.cs"
        switch (opcode)
        {
#line 210 "GraphModule.cs"
            case 0:
#line 211 "GraphModule.cs"
                if (((vertex_count) <= (1)))
#line 212 "GraphModule.cs"
                {
#line 213 "GraphModule.cs"
#line 213 "GraphModule.cs"
                    float* csharp2cuda_temp_26 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_26) = 0.0f);
#line 214 "GraphModule.cs"
                    break;
                }
#line 216 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 217 "GraphModule.cs"
                {
#line 218 "GraphModule.cs"
#line 218 "GraphModule.cs"
                    int* csharp2cuda_temp_27 = &((output)->valid);
                    (*(csharp2cuda_temp_27) = 0);
#line 219 "GraphModule.cs"
                    break;
                }
#line 221 "GraphModule.cs"
                {
#line 222 "GraphModule.cs"
                    float* laplacian = scratch;
#line 223 "GraphModule.cs"
                    float* work = csharp2cuda_pointer_add(laplacian, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 224 "GraphModule.cs"
                    float* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 225 "GraphModule.cs"
                    {
#line 225 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                                break;
#line 226 "GraphModule.cs"
#line 226 "GraphModule.cs"
                            float* csharp2cuda_temp_29 = &((laplacian)[index]);
                            (*(csharp2cuda_temp_29) = 0.0f);
#line 225 "GraphModule.cs"
                            int* csharp2cuda_temp_28 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                        }
                    }
#line 227 "GraphModule.cs"
                    {
#line 227 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 227 "GraphModule.cs"
                            int csharp2cuda_temp_31 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_31))))
                                break;
#line 228 "GraphModule.cs"
                            {
#line 229 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 230 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 231 "GraphModule.cs"
                                float weight = ((edges)[index]).weight;
#line 232 "GraphModule.cs"
#line 232 "GraphModule.cs"
                                float* csharp2cuda_temp_32 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 232 "GraphModule.cs"
                                float csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
                                (*(csharp2cuda_temp_32) = __fadd_rn(csharp2cuda_temp_33, weight));
#line 233 "GraphModule.cs"
#line 233 "GraphModule.cs"
                                float* csharp2cuda_temp_34 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 233 "GraphModule.cs"
                                float csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
                                (*(csharp2cuda_temp_34) = __fadd_rn(csharp2cuda_temp_35, weight));
#line 234 "GraphModule.cs"
#line 234 "GraphModule.cs"
                                float* csharp2cuda_temp_36 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 234 "GraphModule.cs"
                                float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                                (*(csharp2cuda_temp_36) = __fsub_rn(csharp2cuda_temp_37, weight));
#line 235 "GraphModule.cs"
#line 235 "GraphModule.cs"
                                float* csharp2cuda_temp_38 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 235 "GraphModule.cs"
                                float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                                (*(csharp2cuda_temp_38) = __fsub_rn(csharp2cuda_temp_39, weight));
                            }
#line 227 "GraphModule.cs"
                            int* csharp2cuda_temp_30 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
                        }
                    }
#line 237 "GraphModule.cs"
                    bool converged = mathblocks_matrix_symmetric_eigenvalues(laplacian, vertex_count, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, vertex_count));
#line 243 "GraphModule.cs"
                    if ((!(converged)))
#line 244 "GraphModule.cs"
                    {
#line 245 "GraphModule.cs"
                        mathblocks_nonconvergence_record_graph(opcode);
#line 246 "GraphModule.cs"
                        if (((mathblocks_limit_jacobi_policy()) == (1)))
#line 247 "GraphModule.cs"
                        {
#line 248 "GraphModule.cs"
#line 248 "GraphModule.cs"
                            int* csharp2cuda_temp_40 = &((output)->valid);
                            (*(csharp2cuda_temp_40) = 0);
#line 249 "GraphModule.cs"
                            break;
                        }
                    }
#line 252 "GraphModule.cs"
#line 252 "GraphModule.cs"
                    float* csharp2cuda_temp_41 = &((output)->scalar_value);
#line 252 "GraphModule.cs"
                    float csharp2cuda_temp_42 = (eigenvalues)[1];
                    (*(csharp2cuda_temp_41) = csharp2cuda_temp_42);
#line 253 "GraphModule.cs"
                    break;
                }
#line 255 "GraphModule.cs"
            case 1:
#line 256 "GraphModule.cs"
#line 256 "GraphModule.cs"
                int csharp2cuda_temp_43 = (second)->count;
                if (((csharp2cuda_temp_43) != (vertex_count)))
#line 257 "GraphModule.cs"
                {
#line 258 "GraphModule.cs"
#line 258 "GraphModule.cs"
                    int* csharp2cuda_temp_44 = &((output)->valid);
                    (*(csharp2cuda_temp_44) = 0);
#line 259 "GraphModule.cs"
                    break;
                }
#line 261 "GraphModule.cs"
                {
#line 262 "GraphModule.cs"
                    bool all = true;
#line 263 "GraphModule.cs"
                    bool none = true;
#line 264 "GraphModule.cs"
                    {
#line 264 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 264 "GraphModule.cs"
                            int csharp2cuda_temp_46 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_46))))
                                break;
#line 265 "GraphModule.cs"
                            {
#line 266 "GraphModule.cs"
#line 266 "GraphModule.cs"
                                bool* csharp2cuda_temp_47 = &(all);
#line 266 "GraphModule.cs"
                                bool csharp2cuda_temp_48;
#line 266 "GraphModule.cs"
                                if (all)
                                {
#line 266 "GraphModule.cs"
                                    int csharp2cuda_temp_49 = (boolean_values)[index];
#line 266 "GraphModule.cs"
                                    csharp2cuda_temp_48 = ((csharp2cuda_temp_49) != (0));
                                }
                                else
                                {
#line 266 "GraphModule.cs"
                                    csharp2cuda_temp_48 = false;
                                }
                                (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 267 "GraphModule.cs"
#line 267 "GraphModule.cs"
                                bool* csharp2cuda_temp_50 = &(none);
#line 267 "GraphModule.cs"
                                bool csharp2cuda_temp_51;
#line 267 "GraphModule.cs"
                                if (none)
                                {
#line 267 "GraphModule.cs"
                                    int csharp2cuda_temp_52 = (boolean_values)[index];
#line 267 "GraphModule.cs"
                                    csharp2cuda_temp_51 = ((csharp2cuda_temp_52) == (0));
                                }
                                else
                                {
#line 267 "GraphModule.cs"
                                    csharp2cuda_temp_51 = false;
                                }
                                (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
                            }
#line 264 "GraphModule.cs"
                            int* csharp2cuda_temp_45 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
                        }
                    }
#line 269 "GraphModule.cs"
                    float cut = 0.0f;
#line 270 "GraphModule.cs"
                    float left_volume = 0.0f;
#line 271 "GraphModule.cs"
                    float right_volume = 0.0f;
#line 272 "GraphModule.cs"
                    {
#line 272 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 272 "GraphModule.cs"
                            int csharp2cuda_temp_54 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_54))))
                                break;
#line 273 "GraphModule.cs"
                            {
#line 274 "GraphModule.cs"
#line 274 "GraphModule.cs"
                                float csharp2cuda_temp_55 = ((edges)[index]).weight;
                                if (((csharp2cuda_temp_55) < (0.0f)))
#line 275 "GraphModule.cs"
                                {
#line 276 "GraphModule.cs"
#line 276 "GraphModule.cs"
                                    int* csharp2cuda_temp_56 = &((output)->valid);
                                    (*(csharp2cuda_temp_56) = 0);
#line 277 "GraphModule.cs"
                                    break;
                                }
#line 279 "GraphModule.cs"
#line 279 "GraphModule.cs"
                                int csharp2cuda_temp_57 = ((edges)[index]).from;
#line 279 "GraphModule.cs"
                                int csharp2cuda_temp_58 = (boolean_values)[csharp2cuda_temp_57];
                                if (((csharp2cuda_temp_58) != 0))
                                {
#line 280 "GraphModule.cs"
#line 280 "GraphModule.cs"
                                    float* csharp2cuda_temp_59 = &(left_volume);
#line 280 "GraphModule.cs"
                                    float csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 280 "GraphModule.cs"
                                    float csharp2cuda_temp_61 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_59) = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61));
                                }
                                else
                                {
#line 282 "GraphModule.cs"
#line 282 "GraphModule.cs"
                                    float* csharp2cuda_temp_62 = &(right_volume);
#line 282 "GraphModule.cs"
                                    float csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
#line 282 "GraphModule.cs"
                                    float csharp2cuda_temp_64 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_62) = __fadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
                                }
#line 283 "GraphModule.cs"
#line 283 "GraphModule.cs"
                                int csharp2cuda_temp_65 = ((edges)[index]).to;
#line 283 "GraphModule.cs"
                                int csharp2cuda_temp_66 = (boolean_values)[csharp2cuda_temp_65];
                                if (((csharp2cuda_temp_66) != 0))
                                {
#line 284 "GraphModule.cs"
#line 284 "GraphModule.cs"
                                    float* csharp2cuda_temp_67 = &(left_volume);
#line 284 "GraphModule.cs"
                                    float csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 284 "GraphModule.cs"
                                    float csharp2cuda_temp_69 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_67) = __fadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_69));
                                }
                                else
                                {
#line 286 "GraphModule.cs"
#line 286 "GraphModule.cs"
                                    float* csharp2cuda_temp_70 = &(right_volume);
#line 286 "GraphModule.cs"
                                    float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 286 "GraphModule.cs"
                                    float csharp2cuda_temp_72 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_70) = __fadd_rn(csharp2cuda_temp_71, csharp2cuda_temp_72));
                                }
#line 287 "GraphModule.cs"
#line 287 "GraphModule.cs"
                                int csharp2cuda_temp_73 = ((edges)[index]).from;
#line 287 "GraphModule.cs"
                                int csharp2cuda_temp_74 = (boolean_values)[csharp2cuda_temp_73];
#line 287 "GraphModule.cs"
                                int csharp2cuda_temp_75 = ((edges)[index]).to;
#line 287 "GraphModule.cs"
                                int csharp2cuda_temp_76 = (boolean_values)[csharp2cuda_temp_75];
                                if (((csharp2cuda_temp_74) != (csharp2cuda_temp_76)))
                                {
#line 288 "GraphModule.cs"
#line 288 "GraphModule.cs"
                                    float* csharp2cuda_temp_77 = &(cut);
#line 288 "GraphModule.cs"
                                    float csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
#line 288 "GraphModule.cs"
                                    float csharp2cuda_temp_79 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_77) = __fadd_rn(csharp2cuda_temp_78, csharp2cuda_temp_79));
                                }
                            }
#line 272 "GraphModule.cs"
                            int* csharp2cuda_temp_53 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                        }
                    }
#line 290 "GraphModule.cs"
#line 290 "GraphModule.cs"
                    bool csharp2cuda_temp_80;
#line 290 "GraphModule.cs"
                    if (!(all))
                    {
#line 290 "GraphModule.cs"
                        csharp2cuda_temp_80 = none;
                    }
                    else
                    {
#line 290 "GraphModule.cs"
                        csharp2cuda_temp_80 = true;
                    }
                    if (csharp2cuda_temp_80)
                    {
#line 291 "GraphModule.cs"
#line 291 "GraphModule.cs"
                        int* csharp2cuda_temp_81 = &((output)->valid);
                        (*(csharp2cuda_temp_81) = 0);
                    }
                    else
                    {
#line 293 "GraphModule.cs"
#line 293 "GraphModule.cs"
                        float* csharp2cuda_temp_82 = &((output)->scalar_value);
#line 294 "GraphModule.cs"
                        float csharp2cuda_temp_83;
#line 294 "GraphModule.cs"
                        if (((left_volume) < (right_volume)))
                        {
#line 294 "GraphModule.cs"
                            csharp2cuda_temp_83 = left_volume;
                        }
                        else
                        {
#line 294 "GraphModule.cs"
                            csharp2cuda_temp_83 = right_volume;
                        }
#line 293 "GraphModule.cs"
                        float csharp2cuda_temp_84 = __fdiv_rn(cut, csharp2cuda_temp_83);
                        (*(csharp2cuda_temp_82) = csharp2cuda_temp_84);
                    }
#line 295 "GraphModule.cs"
                    break;
                }
#line 297 "GraphModule.cs"
            case 2:
            case 7:
#line 299 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 300 "GraphModule.cs"
                {
#line 301 "GraphModule.cs"
#line 301 "GraphModule.cs"
                    int* csharp2cuda_temp_85 = &((output)->valid);
                    (*(csharp2cuda_temp_85) = 0);
#line 302 "GraphModule.cs"
                    break;
                }
#line 304 "GraphModule.cs"
                {
#line 305 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 306 "GraphModule.cs"
                    int* queue = csharp2cuda_pointer_add(visited, vertex_count);
#line 309 "GraphModule.cs"
                    int csharp2cuda_temp_86 = (first)->count;
#line 307 "GraphModule.cs"
                    int components = mathblocks_graph_component_count(edges, csharp2cuda_temp_86, vertex_count, visited, queue);
#line 313 "GraphModule.cs"
                    if (((opcode) == (2)))
                    {
#line 314 "GraphModule.cs"
#line 314 "GraphModule.cs"
                        float* csharp2cuda_temp_87 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_87) = ((float)(components)));
                    }
                    else
                    {
#line 316 "GraphModule.cs"
#line 316 "GraphModule.cs"
                        int* csharp2cuda_temp_88 = &((output)->boolean_value);
#line 316 "GraphModule.cs"
                        int csharp2cuda_temp_89;
#line 316 "GraphModule.cs"
                        if (((components) == (1)))
                        {
#line 316 "GraphModule.cs"
                            csharp2cuda_temp_89 = 1;
                        }
                        else
                        {
#line 316 "GraphModule.cs"
                            csharp2cuda_temp_89 = 0;
                        }
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
                    }
#line 317 "GraphModule.cs"
                    break;
                }
#line 319 "GraphModule.cs"
            case 3:
            case 15:
#line 321 "GraphModule.cs"
#line 321 "GraphModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_90)))
                {
#line 322 "GraphModule.cs"
                    break;
                }
#line 323 "GraphModule.cs"
                {
#line 323 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (vertex_count))))
                            break;
#line 324 "GraphModule.cs"
#line 324 "GraphModule.cs"
                        float* csharp2cuda_temp_92 = &((result)[index]);
                        (*(csharp2cuda_temp_92) = 0.0f);
#line 323 "GraphModule.cs"
                        int* csharp2cuda_temp_91 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                    }
                }
#line 325 "GraphModule.cs"
                {
#line 325 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 325 "GraphModule.cs"
                        int csharp2cuda_temp_94 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_94))))
                            break;
#line 326 "GraphModule.cs"
                        {
#line 327 "GraphModule.cs"
                            float csharp2cuda_temp_95;
#line 327 "GraphModule.cs"
                            if (((opcode) == (3)))
                            {
#line 327 "GraphModule.cs"
                                csharp2cuda_temp_95 = 1.0f;
                            }
                            else
                            {
#line 327 "GraphModule.cs"
                                csharp2cuda_temp_95 = ((edges)[index]).weight;
                            }
#line 327 "GraphModule.cs"
                            float amount = csharp2cuda_temp_95;
#line 328 "GraphModule.cs"
#line 328 "GraphModule.cs"
                            int csharp2cuda_temp_96 = ((edges)[index]).from;
#line 328 "GraphModule.cs"
                            float* csharp2cuda_temp_97 = &((result)[csharp2cuda_temp_96]);
#line 328 "GraphModule.cs"
                            float csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
                            (*(csharp2cuda_temp_97) = __fadd_rn(csharp2cuda_temp_98, amount));
#line 329 "GraphModule.cs"
#line 329 "GraphModule.cs"
                            int csharp2cuda_temp_99 = ((edges)[index]).to;
#line 329 "GraphModule.cs"
                            float* csharp2cuda_temp_100 = &((result)[csharp2cuda_temp_99]);
#line 329 "GraphModule.cs"
                            float csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                            (*(csharp2cuda_temp_100) = __fadd_rn(csharp2cuda_temp_101, amount));
                        }
#line 325 "GraphModule.cs"
                        int* csharp2cuda_temp_93 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_93));
                    }
                }
#line 331 "GraphModule.cs"
                break;
#line 332 "GraphModule.cs"
            case 4:
#line 333 "GraphModule.cs"
#line 333 "GraphModule.cs"
                int csharp2cuda_temp_102 = (first)->rows;
#line 333 "GraphModule.cs"
                int csharp2cuda_temp_103 = (first)->columns;
                if (((csharp2cuda_temp_102) != (csharp2cuda_temp_103)))
#line 334 "GraphModule.cs"
                {
#line 335 "GraphModule.cs"
#line 335 "GraphModule.cs"
                    int* csharp2cuda_temp_104 = &((output)->valid);
                    (*(csharp2cuda_temp_104) = 0);
#line 336 "GraphModule.cs"
                    break;
                }
#line 338 "GraphModule.cs"
                {
#line 340 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_105 = (output)->data_pointer;
#line 339 "GraphModule.cs"
                    MathBlockGraphKernelEdge* graph = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_105));
#line 341 "GraphModule.cs"
                    int edge_count = 0;
#line 342 "GraphModule.cs"
                    {
#line 342 "GraphModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 342 "GraphModule.cs"
                            int csharp2cuda_temp_107 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_107))))
                                break;
#line 343 "GraphModule.cs"
                            {
#line 343 "GraphModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 343 "GraphModule.cs"
                                    int csharp2cuda_temp_109 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_109))))
                                        break;
#line 344 "GraphModule.cs"
#line 344 "GraphModule.cs"
                                    bool csharp2cuda_temp_110;
#line 344 "GraphModule.cs"
                                    if (((row) != (column)))
                                    {
#line 344 "GraphModule.cs"
                                        int csharp2cuda_temp_111 = (first)->columns;
#line 344 "GraphModule.cs"
                                        float csharp2cuda_temp_112 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_111), column)];
#line 344 "GraphModule.cs"
                                        csharp2cuda_temp_110 = ((csharp2cuda_temp_112) != (0.0f));
                                    }
                                    else
                                    {
#line 344 "GraphModule.cs"
                                        csharp2cuda_temp_110 = false;
                                    }
                                    if (csharp2cuda_temp_110)
#line 345 "GraphModule.cs"
                                    {
#line 346 "GraphModule.cs"
#line 346 "GraphModule.cs"
                                        bool csharp2cuda_temp_113 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                        if ((!(csharp2cuda_temp_113)))
#line 347 "GraphModule.cs"
                                        {
#line 348 "GraphModule.cs"
#line 348 "GraphModule.cs"
                                            int* csharp2cuda_temp_114 = &((output)->count);
#line 348 "GraphModule.cs"
                                            int csharp2cuda_temp_115 = (output)->capacity;
#line 348 "GraphModule.cs"
                                            int csharp2cuda_temp_116;
#line 348 "GraphModule.cs"
                                            if (((csharp2cuda_temp_115) == (2147483647)))
                                            {
#line 348 "GraphModule.cs"
                                                csharp2cuda_temp_116 = csharp2cuda_i32_neg(1);
                                            }
                                            else
                                            {
#line 350 "GraphModule.cs"
                                                int csharp2cuda_temp_117 = (output)->capacity;
#line 348 "GraphModule.cs"
                                                csharp2cuda_temp_116 = csharp2cuda_i32_add(csharp2cuda_temp_117, 1);
                                            }
                                            (*(csharp2cuda_temp_114) = csharp2cuda_temp_116);
#line 351 "GraphModule.cs"
#line 351 "GraphModule.cs"
                                            int* csharp2cuda_temp_118 = &((output)->valid);
                                            (*(csharp2cuda_temp_118) = 0);
#line 352 "GraphModule.cs"
                                            break;
                                        }
#line 354 "GraphModule.cs"
#line 354 "GraphModule.cs"
                                        int* csharp2cuda_temp_119 = &(((graph)[edge_count]).from);
                                        (*(csharp2cuda_temp_119) = row);
#line 355 "GraphModule.cs"
#line 355 "GraphModule.cs"
                                        int* csharp2cuda_temp_120 = &(((graph)[edge_count]).to);
                                        (*(csharp2cuda_temp_120) = column);
#line 356 "GraphModule.cs"
#line 356 "GraphModule.cs"
                                        float* csharp2cuda_temp_121 = &(((graph)[edge_count]).weight);
#line 356 "GraphModule.cs"
                                        int csharp2cuda_temp_122 = (first)->columns;
#line 356 "GraphModule.cs"
                                        float csharp2cuda_temp_123 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_122), column)];
                                        (*(csharp2cuda_temp_121) = csharp2cuda_temp_123);
#line 357 "GraphModule.cs"
#line 357 "GraphModule.cs"
                                        int* csharp2cuda_temp_124 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                                    }
#line 343 "GraphModule.cs"
                                    int* csharp2cuda_temp_108 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_108));
                                }
                            }
#line 342 "GraphModule.cs"
                            int* csharp2cuda_temp_106 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_106));
                        }
                    }
#line 359 "GraphModule.cs"
#line 359 "GraphModule.cs"
                    int* csharp2cuda_temp_125 = &((output)->rows);
#line 359 "GraphModule.cs"
                    int csharp2cuda_temp_126 = (first)->rows;
                    (*(csharp2cuda_temp_125) = csharp2cuda_temp_126);
#line 360 "GraphModule.cs"
                    if ((output)->valid)
                    {
#line 361 "GraphModule.cs"
#line 361 "GraphModule.cs"
                        int* csharp2cuda_temp_127 = &((output)->count);
                        (*(csharp2cuda_temp_127) = edge_count);
                    }
#line 362 "GraphModule.cs"
                    break;
                }
#line 364 "GraphModule.cs"
            case 5:
#line 365 "GraphModule.cs"
#line 365 "GraphModule.cs"
                bool csharp2cuda_temp_128 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_128)))
                {
#line 366 "GraphModule.cs"
                    break;
                }
#line 367 "GraphModule.cs"
#line 367 "GraphModule.cs"
                bool csharp2cuda_temp_129;
#line 367 "GraphModule.cs"
                if (!(((vertex_count) <= (0))))
                {
#line 367 "GraphModule.cs"
                    csharp2cuda_temp_129 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 367 "GraphModule.cs"
                    csharp2cuda_temp_129 = true;
                }
                if (csharp2cuda_temp_129)
#line 368 "GraphModule.cs"
                {
#line 369 "GraphModule.cs"
#line 369 "GraphModule.cs"
                    int* csharp2cuda_temp_130 = &((output)->valid);
                    (*(csharp2cuda_temp_130) = 0);
#line 370 "GraphModule.cs"
                    break;
                }
#line 372 "GraphModule.cs"
#line 372 "GraphModule.cs"
                float* csharp2cuda_temp_131 = &((result)[0]);
                (*(csharp2cuda_temp_131) = 0.0f);
#line 373 "GraphModule.cs"
                if (((vertex_count) == (1)))
                {
#line 374 "GraphModule.cs"
                    break;
                }
#line 375 "GraphModule.cs"
                {
#line 376 "GraphModule.cs"
                    int size = csharp2cuda_i32_sub(vertex_count, 1);
#line 377 "GraphModule.cs"
                    float* reduced_matrix = scratch;
#line 378 "GraphModule.cs"
                    float* right = csharp2cuda_pointer_add(reduced_matrix, csharp2cuda_i32_mul(size, size));
#line 379 "GraphModule.cs"
                    float* augmented = csharp2cuda_pointer_add(right, size);
#line 380 "GraphModule.cs"
                    {
#line 380 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                                break;
#line 381 "GraphModule.cs"
#line 381 "GraphModule.cs"
                            float* csharp2cuda_temp_133 = &((reduced_matrix)[index]);
                            (*(csharp2cuda_temp_133) = 0.0f);
#line 380 "GraphModule.cs"
                            int* csharp2cuda_temp_132 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_132));
                        }
                    }
#line 382 "GraphModule.cs"
                    {
#line 382 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 383 "GraphModule.cs"
#line 383 "GraphModule.cs"
                            float* csharp2cuda_temp_135 = &((right)[index]);
                            (*(csharp2cuda_temp_135) = 0.0f);
#line 382 "GraphModule.cs"
                            int* csharp2cuda_temp_134 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 384 "GraphModule.cs"
                    {
#line 384 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 384 "GraphModule.cs"
                            int csharp2cuda_temp_137 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_137))))
                                break;
#line 385 "GraphModule.cs"
                            {
#line 386 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 387 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 388 "GraphModule.cs"
                                if (((from) != (0)))
#line 389 "GraphModule.cs"
                                {
#line 390 "GraphModule.cs"
#line 390 "GraphModule.cs"
                                    float* csharp2cuda_temp_138 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), from), 1)]);
#line 390 "GraphModule.cs"
                                    float csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
                                    (*(csharp2cuda_temp_138) = __fadd_rn(csharp2cuda_temp_139, 1.0f));
#line 391 "GraphModule.cs"
#line 391 "GraphModule.cs"
                                    float* csharp2cuda_temp_140 = &((right)[csharp2cuda_i32_sub(from, 1)]);
#line 391 "GraphModule.cs"
                                    float csharp2cuda_temp_141 = *(csharp2cuda_temp_140);
#line 391 "GraphModule.cs"
                                    float csharp2cuda_temp_142 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_140) = __fsub_rn(csharp2cuda_temp_141, csharp2cuda_temp_142));
                                }
#line 393 "GraphModule.cs"
                                if (((to) != (0)))
#line 394 "GraphModule.cs"
                                {
#line 395 "GraphModule.cs"
#line 395 "GraphModule.cs"
                                    float* csharp2cuda_temp_143 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), to), 1)]);
#line 395 "GraphModule.cs"
                                    float csharp2cuda_temp_144 = *(csharp2cuda_temp_143);
                                    (*(csharp2cuda_temp_143) = __fadd_rn(csharp2cuda_temp_144, 1.0f));
#line 396 "GraphModule.cs"
#line 396 "GraphModule.cs"
                                    float* csharp2cuda_temp_145 = &((right)[csharp2cuda_i32_sub(to, 1)]);
#line 396 "GraphModule.cs"
                                    float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 396 "GraphModule.cs"
                                    float csharp2cuda_temp_147 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, csharp2cuda_temp_147));
                                }
#line 398 "GraphModule.cs"
#line 398 "GraphModule.cs"
                                bool csharp2cuda_temp_148;
#line 398 "GraphModule.cs"
                                if (((from) != (0)))
                                {
#line 398 "GraphModule.cs"
                                    csharp2cuda_temp_148 = ((to) != (0));
                                }
                                else
                                {
#line 398 "GraphModule.cs"
                                    csharp2cuda_temp_148 = false;
                                }
                                if (csharp2cuda_temp_148)
#line 399 "GraphModule.cs"
                                {
#line 400 "GraphModule.cs"
#line 400 "GraphModule.cs"
                                    float* csharp2cuda_temp_149 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), to), 1)]);
#line 400 "GraphModule.cs"
                                    float csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
                                    (*(csharp2cuda_temp_149) = __fsub_rn(csharp2cuda_temp_150, 1.0f));
#line 401 "GraphModule.cs"
#line 401 "GraphModule.cs"
                                    float* csharp2cuda_temp_151 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), from), 1)]);
#line 401 "GraphModule.cs"
                                    float csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                                    (*(csharp2cuda_temp_151) = __fsub_rn(csharp2cuda_temp_152, 1.0f));
                                }
                            }
#line 384 "GraphModule.cs"
                            int* csharp2cuda_temp_136 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                        }
                    }
#line 404 "GraphModule.cs"
#line 404 "GraphModule.cs"
                    bool csharp2cuda_temp_153 = mathblocks_matrix_try_solve(reduced_matrix, right, size, augmented, csharp2cuda_pointer_add(result, 1));
                    if ((!(csharp2cuda_temp_153)))
#line 410 "GraphModule.cs"
                    {
#line 411 "GraphModule.cs"
#line 411 "GraphModule.cs"
                        int* csharp2cuda_temp_154 = &((output)->valid);
                        (*(csharp2cuda_temp_154) = 0);
                    }
#line 413 "GraphModule.cs"
                    break;
                }
#line 415 "GraphModule.cs"
            case 6:
#line 416 "GraphModule.cs"
#line 416 "GraphModule.cs"
                int csharp2cuda_temp_155 = (second)->count;
                if (((csharp2cuda_temp_155) != (vertex_count)))
#line 417 "GraphModule.cs"
                {
#line 418 "GraphModule.cs"
#line 418 "GraphModule.cs"
                    int* csharp2cuda_temp_156 = &((output)->valid);
                    (*(csharp2cuda_temp_156) = 0);
#line 419 "GraphModule.cs"
                    break;
                }
#line 421 "GraphModule.cs"
                {
#line 422 "GraphModule.cs"
                    float sum_squares = 0.0f;
#line 423 "GraphModule.cs"
                    {
#line 423 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 423 "GraphModule.cs"
                            int csharp2cuda_temp_158 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_158))))
                                break;
#line 424 "GraphModule.cs"
                            {
#line 425 "GraphModule.cs"
                                int csharp2cuda_temp_159 = ((edges)[index]).to;
#line 425 "GraphModule.cs"
                                float csharp2cuda_temp_160 = (vector)[csharp2cuda_temp_159];
#line 426 "GraphModule.cs"
                                int csharp2cuda_temp_161 = ((edges)[index]).from;
#line 426 "GraphModule.cs"
                                float csharp2cuda_temp_162 = (vector)[csharp2cuda_temp_161];
#line 427 "GraphModule.cs"
                                float csharp2cuda_temp_163 = ((edges)[index]).weight;
#line 425 "GraphModule.cs"
                                float residual = __fsub_rn(__fsub_rn(csharp2cuda_temp_160, csharp2cuda_temp_162), csharp2cuda_temp_163);
#line 428 "GraphModule.cs"
#line 428 "GraphModule.cs"
                                float* csharp2cuda_temp_164 = &(sum_squares);
#line 428 "GraphModule.cs"
                                float csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
                                (*(csharp2cuda_temp_164) = __fadd_rn(csharp2cuda_temp_165, __fmul_rn(residual, residual)));
                            }
#line 423 "GraphModule.cs"
                            int* csharp2cuda_temp_157 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_157));
                        }
                    }
#line 430 "GraphModule.cs"
#line 430 "GraphModule.cs"
                    float* csharp2cuda_temp_166 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_166) = mathblocks_square_root(sum_squares));
#line 431 "GraphModule.cs"
                    break;
                }
#line 433 "GraphModule.cs"
            case 8:
#line 434 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 435 "GraphModule.cs"
                {
#line 436 "GraphModule.cs"
#line 436 "GraphModule.cs"
                    int* csharp2cuda_temp_167 = &((output)->valid);
                    (*(csharp2cuda_temp_167) = 0);
#line 437 "GraphModule.cs"
                    break;
                }
#line 439 "GraphModule.cs"
                {
#line 440 "GraphModule.cs"
                    MathBlockGraphKernelEdge* work = ((MathBlockGraphKernelEdge*)(scratch));
#line 441 "GraphModule.cs"
                    {
#line 441 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 441 "GraphModule.cs"
                            int csharp2cuda_temp_169 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_169))))
                                break;
#line 442 "GraphModule.cs"
#line 442 "GraphModule.cs"
                            MathBlockGraphKernelEdge* csharp2cuda_temp_170 = &((work)[index]);
#line 442 "GraphModule.cs"
                            MathBlockGraphKernelEdge csharp2cuda_temp_171 = (edges)[index];
                            (*(csharp2cuda_temp_170) = csharp2cuda_temp_171);
#line 441 "GraphModule.cs"
                            int* csharp2cuda_temp_168 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_168));
                        }
                    }
#line 443 "GraphModule.cs"
#line 443 "GraphModule.cs"
                    int csharp2cuda_temp_172 = (first)->count;
#line 443 "GraphModule.cs"
                    int csharp2cuda_temp_173 = (first)->count;
                    mathblocks_graph_sort_edges(work, csharp2cuda_pointer_add(work, csharp2cuda_temp_172), csharp2cuda_temp_173);
#line 444 "GraphModule.cs"
                    int csharp2cuda_temp_174 = (first)->count;
#line 444 "GraphModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(2, csharp2cuda_temp_174))));
#line 445 "GraphModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 446 "GraphModule.cs"
                    {
#line 446 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 447 "GraphModule.cs"
                            {
#line 448 "GraphModule.cs"
#line 448 "GraphModule.cs"
                                int* csharp2cuda_temp_176 = &((parent)[index]);
                                (*(csharp2cuda_temp_176) = index);
#line 449 "GraphModule.cs"
#line 449 "GraphModule.cs"
                                unsigned char* csharp2cuda_temp_177 = &((rank)[index]);
                                (*(csharp2cuda_temp_177) = ((unsigned char)(0)));
                            }
#line 446 "GraphModule.cs"
                            int* csharp2cuda_temp_175 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_175));
                        }
                    }
#line 452 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_178 = (output)->data_pointer;
#line 451 "GraphModule.cs"
                    MathBlockGraphKernelEdge* selected = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_178));
#line 453 "GraphModule.cs"
                    int selected_count = 0;
#line 454 "GraphModule.cs"
                    {
#line 454 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 454 "GraphModule.cs"
                            int csharp2cuda_temp_180 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_180))))
                                break;
#line 455 "GraphModule.cs"
                            {
#line 456 "GraphModule.cs"
                                int csharp2cuda_temp_181 = ((work)[index]).from;
#line 456 "GraphModule.cs"
                                int left = mathblocks_graph_find(parent, csharp2cuda_temp_181);
#line 457 "GraphModule.cs"
                                int csharp2cuda_temp_182 = ((work)[index]).to;
#line 457 "GraphModule.cs"
                                int right = mathblocks_graph_find(parent, csharp2cuda_temp_182);
#line 458 "GraphModule.cs"
                                if (((left) == (right)))
                                {
#line 459 "GraphModule.cs"
                                    goto csharp2cuda_for_continue_14;
                                }
#line 460 "GraphModule.cs"
#line 460 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_183 = (rank)[left];
#line 460 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_184 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_183))) < (((int)(csharp2cuda_temp_184)))))
                                {
#line 461 "GraphModule.cs"
#line 461 "GraphModule.cs"
                                    int* csharp2cuda_temp_185 = &((parent)[left]);
                                    (*(csharp2cuda_temp_185) = right);
                                }
                                else
                                {
#line 462 "GraphModule.cs"
#line 462 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_186 = (rank)[left];
#line 462 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_187 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_186))) > (((int)(csharp2cuda_temp_187)))))
                                    {
#line 463 "GraphModule.cs"
#line 463 "GraphModule.cs"
                                        int* csharp2cuda_temp_188 = &((parent)[right]);
                                        (*(csharp2cuda_temp_188) = left);
                                    }
                                    else
#line 465 "GraphModule.cs"
                                    {
#line 466 "GraphModule.cs"
#line 466 "GraphModule.cs"
                                        int* csharp2cuda_temp_189 = &((parent)[right]);
                                        (*(csharp2cuda_temp_189) = left);
#line 467 "GraphModule.cs"
#line 467 "GraphModule.cs"
                                        unsigned char* csharp2cuda_temp_190 = &((rank)[left]);
                                        (*(csharp2cuda_temp_190))++;
                                    }
                                }
#line 470 "GraphModule.cs"
                                if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(selected_count)), ((long long)(1)))))
                                {
#line 471 "GraphModule.cs"
#line 471 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_191 = &((selected)[selected_count]);
#line 471 "GraphModule.cs"
                                    MathBlockGraphKernelEdge csharp2cuda_temp_192 = (work)[index];
                                    (*(csharp2cuda_temp_191) = csharp2cuda_temp_192);
                                }
#line 472 "GraphModule.cs"
#line 472 "GraphModule.cs"
                                int* csharp2cuda_temp_193 = &(selected_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_193));
                            }
                            csharp2cuda_for_continue_14:
#line 454 "GraphModule.cs"
                            int* csharp2cuda_temp_179 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_179));
                        }
                    }
#line 474 "GraphModule.cs"
#line 474 "GraphModule.cs"
                    int* csharp2cuda_temp_194 = &((output)->rows);
                    (*(csharp2cuda_temp_194) = vertex_count);
#line 475 "GraphModule.cs"
#line 475 "GraphModule.cs"
                    int* csharp2cuda_temp_195 = &((output)->count);
                    (*(csharp2cuda_temp_195) = selected_count);
#line 476 "GraphModule.cs"
#line 476 "GraphModule.cs"
                    bool csharp2cuda_temp_196 = mathblocks_result_fits(output, ((long long)(selected_count)));
                    if ((!(csharp2cuda_temp_196)))
                    {
#line 477 "GraphModule.cs"
#line 477 "GraphModule.cs"
                        int* csharp2cuda_temp_197 = &((output)->valid);
                        (*(csharp2cuda_temp_197) = 0);
                    }
#line 478 "GraphModule.cs"
                    break;
                }
#line 480 "GraphModule.cs"
            case 9:
#line 481 "GraphModule.cs"
#line 481 "GraphModule.cs"
                bool csharp2cuda_temp_198 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_198)))
                {
#line 482 "GraphModule.cs"
                    break;
                }
#line 483 "GraphModule.cs"
#line 483 "GraphModule.cs"
                bool csharp2cuda_temp_199;
#line 483 "GraphModule.cs"
                if (!(((vertex_count) <= (0))))
                {
#line 483 "GraphModule.cs"
                    csharp2cuda_temp_199 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 483 "GraphModule.cs"
                    csharp2cuda_temp_199 = true;
                }
                if (csharp2cuda_temp_199)
#line 484 "GraphModule.cs"
                {
#line 485 "GraphModule.cs"
#line 485 "GraphModule.cs"
                    int* csharp2cuda_temp_200 = &((output)->valid);
                    (*(csharp2cuda_temp_200) = 0);
#line 486 "GraphModule.cs"
                    break;
                }
#line 488 "GraphModule.cs"
                {
#line 489 "GraphModule.cs"
                    float damping = (second)->scalar_value;
#line 490 "GraphModule.cs"
                    int iterations = 0;
#line 491 "GraphModule.cs"
#line 491 "GraphModule.cs"
                    bool csharp2cuda_temp_201;
#line 491 "GraphModule.cs"
                    if (!(((damping) < (0.0f))))
                    {
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_201 = ((damping) > (1.0f));
                    }
                    else
                    {
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_201 = true;
                    }
#line 491 "GraphModule.cs"
                    bool csharp2cuda_temp_202;
#line 491 "GraphModule.cs"
                    if (!(csharp2cuda_temp_201))
                    {
#line 492 "GraphModule.cs"
                        float csharp2cuda_temp_203 = (third)->scalar_value;
#line 492 "GraphModule.cs"
                        int* csharp2cuda_temp_204 = &(iterations);
#line 492 "GraphModule.cs"
                        bool csharp2cuda_temp_205 = mathblocks_sequence_positive_integer(csharp2cuda_temp_203, csharp2cuda_temp_204);
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_202 = (!(csharp2cuda_temp_205));
                    }
                    else
                    {
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_202 = true;
                    }
#line 491 "GraphModule.cs"
                    bool csharp2cuda_temp_206;
#line 491 "GraphModule.cs"
                    if (!(csharp2cuda_temp_202))
                    {
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_206 = ((iterations) > (mathblocks_limit_iteration_count()));
                    }
                    else
                    {
#line 491 "GraphModule.cs"
                        csharp2cuda_temp_206 = true;
                    }
                    if (csharp2cuda_temp_206)
#line 494 "GraphModule.cs"
                    {
#line 495 "GraphModule.cs"
#line 495 "GraphModule.cs"
                        int* csharp2cuda_temp_207 = &((output)->valid);
                        (*(csharp2cuda_temp_207) = 0);
#line 496 "GraphModule.cs"
                        break;
                    }
#line 498 "GraphModule.cs"
                    float* outgoing = scratch;
#line 499 "GraphModule.cs"
                    float* next = csharp2cuda_pointer_add(scratch, vertex_count);
#line 500 "GraphModule.cs"
                    {
#line 500 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 501 "GraphModule.cs"
                            {
#line 502 "GraphModule.cs"
#line 502 "GraphModule.cs"
                                float* csharp2cuda_temp_209 = &((result)[vertex]);
#line 502 "GraphModule.cs"
                                float csharp2cuda_temp_210 = __fdiv_rn(1.0f, ((float)(vertex_count)));
                                (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
#line 503 "GraphModule.cs"
#line 503 "GraphModule.cs"
                                float* csharp2cuda_temp_211 = &((outgoing)[vertex]);
                                (*(csharp2cuda_temp_211) = 0.0f);
                            }
#line 500 "GraphModule.cs"
                            int* csharp2cuda_temp_208 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_208));
                        }
                    }
#line 505 "GraphModule.cs"
                    {
#line 505 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 505 "GraphModule.cs"
                            int csharp2cuda_temp_213 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_213))))
                                break;
#line 506 "GraphModule.cs"
                            {
#line 507 "GraphModule.cs"
#line 507 "GraphModule.cs"
                                float csharp2cuda_temp_214 = ((edges)[index]).weight;
                                if (((csharp2cuda_temp_214) < (0.0f)))
#line 508 "GraphModule.cs"
                                {
#line 509 "GraphModule.cs"
#line 509 "GraphModule.cs"
                                    int* csharp2cuda_temp_215 = &((output)->valid);
                                    (*(csharp2cuda_temp_215) = 0);
#line 510 "GraphModule.cs"
                                    break;
                                }
#line 512 "GraphModule.cs"
#line 512 "GraphModule.cs"
                                int csharp2cuda_temp_216 = ((edges)[index]).from;
#line 512 "GraphModule.cs"
                                float* csharp2cuda_temp_217 = &((outgoing)[csharp2cuda_temp_216]);
#line 512 "GraphModule.cs"
                                float csharp2cuda_temp_218 = *(csharp2cuda_temp_217);
#line 512 "GraphModule.cs"
                                float csharp2cuda_temp_219 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_217) = __fadd_rn(csharp2cuda_temp_218, csharp2cuda_temp_219));
                            }
#line 505 "GraphModule.cs"
                            int* csharp2cuda_temp_212 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_212));
                        }
                    }
#line 514 "GraphModule.cs"
                    {
#line 514 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
#line 514 "GraphModule.cs"
                            bool csharp2cuda_temp_221 = (output)->valid;
#line 514 "GraphModule.cs"
                            bool csharp2cuda_temp_222;
#line 514 "GraphModule.cs"
                            if (csharp2cuda_temp_221)
                            {
#line 514 "GraphModule.cs"
                                csharp2cuda_temp_222 = ((iteration) < (iterations));
                            }
                            else
                            {
#line 514 "GraphModule.cs"
                                csharp2cuda_temp_222 = false;
                            }
                            if (!(csharp2cuda_temp_222))
                                break;
#line 515 "GraphModule.cs"
                            {
#line 516 "GraphModule.cs"
                                {
#line 516 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 517 "GraphModule.cs"
#line 517 "GraphModule.cs"
                                        float* csharp2cuda_temp_224 = &((next)[vertex]);
#line 517 "GraphModule.cs"
                                        float csharp2cuda_temp_225 = __fdiv_rn(__fsub_rn(1.0f, damping), ((float)(vertex_count)));
                                        (*(csharp2cuda_temp_224) = csharp2cuda_temp_225);
#line 516 "GraphModule.cs"
                                        int* csharp2cuda_temp_223 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_223));
                                    }
                                }
#line 518 "GraphModule.cs"
                                float dangling = 0.0f;
#line 519 "GraphModule.cs"
                                {
#line 519 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 520 "GraphModule.cs"
#line 520 "GraphModule.cs"
                                        float csharp2cuda_temp_227 = (outgoing)[vertex];
                                        if (((csharp2cuda_temp_227) == (0.0f)))
                                        {
#line 521 "GraphModule.cs"
#line 521 "GraphModule.cs"
                                            float* csharp2cuda_temp_228 = &(dangling);
#line 521 "GraphModule.cs"
                                            float csharp2cuda_temp_229 = *(csharp2cuda_temp_228);
#line 521 "GraphModule.cs"
                                            float csharp2cuda_temp_230 = (result)[vertex];
                                            (*(csharp2cuda_temp_228) = __fadd_rn(csharp2cuda_temp_229, csharp2cuda_temp_230));
                                        }
#line 519 "GraphModule.cs"
                                        int* csharp2cuda_temp_226 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_226));
                                    }
                                }
#line 522 "GraphModule.cs"
                                float dangling_share = __fdiv_rn(__fmul_rn(damping, dangling), ((float)(vertex_count)));
#line 523 "GraphModule.cs"
                                {
#line 523 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 524 "GraphModule.cs"
#line 524 "GraphModule.cs"
                                        float* csharp2cuda_temp_232 = &((next)[vertex]);
#line 524 "GraphModule.cs"
                                        float csharp2cuda_temp_233 = *(csharp2cuda_temp_232);
                                        (*(csharp2cuda_temp_232) = __fadd_rn(csharp2cuda_temp_233, dangling_share));
#line 523 "GraphModule.cs"
                                        int* csharp2cuda_temp_231 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_231));
                                    }
                                }
#line 525 "GraphModule.cs"
                                {
#line 525 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 525 "GraphModule.cs"
                                        int csharp2cuda_temp_235 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_235))))
                                            break;
#line 526 "GraphModule.cs"
#line 526 "GraphModule.cs"
                                        int csharp2cuda_temp_236 = ((edges)[index]).to;
#line 526 "GraphModule.cs"
                                        float* csharp2cuda_temp_237 = &((next)[csharp2cuda_temp_236]);
#line 526 "GraphModule.cs"
                                        float csharp2cuda_temp_238 = *(csharp2cuda_temp_237);
#line 526 "GraphModule.cs"
                                        int csharp2cuda_temp_239 = ((edges)[index]).from;
#line 526 "GraphModule.cs"
                                        float csharp2cuda_temp_240 = (result)[csharp2cuda_temp_239];
#line 527 "GraphModule.cs"
                                        float csharp2cuda_temp_241 = ((edges)[index]).weight;
#line 527 "GraphModule.cs"
                                        int csharp2cuda_temp_242 = ((edges)[index]).from;
#line 527 "GraphModule.cs"
                                        float csharp2cuda_temp_243 = (outgoing)[csharp2cuda_temp_242];
#line 526 "GraphModule.cs"
                                        float csharp2cuda_temp_244 = __fdiv_rn(__fmul_rn(__fmul_rn(damping, csharp2cuda_temp_240), csharp2cuda_temp_241), csharp2cuda_temp_243);
                                        (*(csharp2cuda_temp_237) = __fadd_rn(csharp2cuda_temp_238, csharp2cuda_temp_244));
#line 525 "GraphModule.cs"
                                        int* csharp2cuda_temp_234 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_234));
                                    }
                                }
#line 528 "GraphModule.cs"
                                {
#line 528 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 529 "GraphModule.cs"
#line 529 "GraphModule.cs"
                                        float* csharp2cuda_temp_246 = &((result)[vertex]);
#line 529 "GraphModule.cs"
                                        float csharp2cuda_temp_247 = (next)[vertex];
                                        (*(csharp2cuda_temp_246) = csharp2cuda_temp_247);
#line 528 "GraphModule.cs"
                                        int* csharp2cuda_temp_245 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_245));
                                    }
                                }
                            }
#line 514 "GraphModule.cs"
                            int* csharp2cuda_temp_220 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_220));
                        }
                    }
#line 531 "GraphModule.cs"
                    break;
                }
#line 533 "GraphModule.cs"
            case 10:
            case 12:
            case 13:
#line 536 "GraphModule.cs"
#line 536 "GraphModule.cs"
                bool csharp2cuda_temp_248 = mathblocks_sequence_set_matrix_shape(output, vertex_count, vertex_count);
                if ((!(csharp2cuda_temp_248)))
                {
#line 537 "GraphModule.cs"
                    break;
                }
#line 538 "GraphModule.cs"
                {
#line 538 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                            break;
#line 539 "GraphModule.cs"
#line 539 "GraphModule.cs"
                        float* csharp2cuda_temp_250 = &((result)[index]);
                        (*(csharp2cuda_temp_250) = 0.0f);
#line 538 "GraphModule.cs"
                        int* csharp2cuda_temp_249 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_249));
                    }
                }
#line 540 "GraphModule.cs"
                {
#line 540 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 540 "GraphModule.cs"
                        int csharp2cuda_temp_252 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_252))))
                            break;
#line 541 "GraphModule.cs"
                        {
#line 542 "GraphModule.cs"
                            int from = ((edges)[index]).from;
#line 543 "GraphModule.cs"
                            int to = ((edges)[index]).to;
#line 544 "GraphModule.cs"
                            float weight = ((edges)[index]).weight;
#line 545 "GraphModule.cs"
                            if (((opcode) == (10)))
#line 546 "GraphModule.cs"
                            {
#line 547 "GraphModule.cs"
#line 547 "GraphModule.cs"
                                float* csharp2cuda_temp_253 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 547 "GraphModule.cs"
                                float csharp2cuda_temp_254 = *(csharp2cuda_temp_253);
                                (*(csharp2cuda_temp_253) = __fadd_rn(csharp2cuda_temp_254, weight));
                            }
                            else
                            {
#line 549 "GraphModule.cs"
                                if (((opcode) == (12)))
#line 550 "GraphModule.cs"
                                {
#line 551 "GraphModule.cs"
#line 551 "GraphModule.cs"
                                    float* csharp2cuda_temp_255 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 551 "GraphModule.cs"
                                    float csharp2cuda_temp_256 = *(csharp2cuda_temp_255);
                                    (*(csharp2cuda_temp_255) = __fadd_rn(csharp2cuda_temp_256, weight));
#line 552 "GraphModule.cs"
#line 552 "GraphModule.cs"
                                    float* csharp2cuda_temp_257 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 552 "GraphModule.cs"
                                    float csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
                                    (*(csharp2cuda_temp_257) = __fadd_rn(csharp2cuda_temp_258, weight));
                                }
                                else
#line 555 "GraphModule.cs"
                                {
#line 556 "GraphModule.cs"
#line 556 "GraphModule.cs"
                                    float* csharp2cuda_temp_259 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 556 "GraphModule.cs"
                                    float csharp2cuda_temp_260 = *(csharp2cuda_temp_259);
                                    (*(csharp2cuda_temp_259) = __fadd_rn(csharp2cuda_temp_260, weight));
#line 557 "GraphModule.cs"
#line 557 "GraphModule.cs"
                                    float* csharp2cuda_temp_261 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 557 "GraphModule.cs"
                                    float csharp2cuda_temp_262 = *(csharp2cuda_temp_261);
                                    (*(csharp2cuda_temp_261) = __fadd_rn(csharp2cuda_temp_262, weight));
#line 558 "GraphModule.cs"
#line 558 "GraphModule.cs"
                                    float* csharp2cuda_temp_263 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 558 "GraphModule.cs"
                                    float csharp2cuda_temp_264 = *(csharp2cuda_temp_263);
                                    (*(csharp2cuda_temp_263) = __fsub_rn(csharp2cuda_temp_264, weight));
#line 559 "GraphModule.cs"
#line 559 "GraphModule.cs"
                                    float* csharp2cuda_temp_265 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 559 "GraphModule.cs"
                                    float csharp2cuda_temp_266 = *(csharp2cuda_temp_265);
                                    (*(csharp2cuda_temp_265) = __fsub_rn(csharp2cuda_temp_266, weight));
                                }
                            }
                        }
#line 540 "GraphModule.cs"
                        int* csharp2cuda_temp_251 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_251));
                    }
                }
#line 562 "GraphModule.cs"
                break;
#line 563 "GraphModule.cs"
            case 11:
#line 564 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 565 "GraphModule.cs"
                {
#line 566 "GraphModule.cs"
#line 566 "GraphModule.cs"
                    int* csharp2cuda_temp_267 = &((output)->valid);
                    (*(csharp2cuda_temp_267) = 0);
#line 567 "GraphModule.cs"
                    break;
                }
#line 569 "GraphModule.cs"
                {
#line 570 "GraphModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 571 "GraphModule.cs"
                    {
#line 571 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                                break;
#line 572 "GraphModule.cs"
#line 572 "GraphModule.cs"
                            int* csharp2cuda_temp_269 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_269) = 0);
#line 571 "GraphModule.cs"
                            int* csharp2cuda_temp_268 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
                        }
                    }
#line 573 "GraphModule.cs"
                    {
#line 573 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 573 "GraphModule.cs"
                            int csharp2cuda_temp_271 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_271))))
                                break;
#line 574 "GraphModule.cs"
                            {
#line 575 "GraphModule.cs"
#line 575 "GraphModule.cs"
                                int csharp2cuda_temp_272 = ((edges)[index]).from;
#line 575 "GraphModule.cs"
                                int csharp2cuda_temp_273 = ((edges)[index]).to;
#line 575 "GraphModule.cs"
                                int* csharp2cuda_temp_274 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_temp_272, vertex_count), csharp2cuda_temp_273)]);
                                (*(csharp2cuda_temp_274) = 1);
#line 576 "GraphModule.cs"
#line 576 "GraphModule.cs"
                                int csharp2cuda_temp_275 = ((edges)[index]).to;
#line 576 "GraphModule.cs"
                                int csharp2cuda_temp_276 = ((edges)[index]).from;
#line 576 "GraphModule.cs"
                                int* csharp2cuda_temp_277 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_temp_275, vertex_count), csharp2cuda_temp_276)]);
                                (*(csharp2cuda_temp_277) = 1);
                            }
#line 573 "GraphModule.cs"
                            int* csharp2cuda_temp_270 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
                        }
                    }
#line 578 "GraphModule.cs"
                    int count = 0;
#line 579 "GraphModule.cs"
                    {
#line 579 "GraphModule.cs"
                        int one = 0;
                        while (true)
                        {
                            if (!(((one) < (vertex_count))))
                                break;
#line 580 "GraphModule.cs"
                            {
#line 580 "GraphModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
                                    if (!(((two) < (vertex_count))))
                                        break;
#line 581 "GraphModule.cs"
                                    {
#line 581 "GraphModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
                                            if (!(((three) < (vertex_count))))
                                                break;
#line 582 "GraphModule.cs"
#line 582 "GraphModule.cs"
                                            int csharp2cuda_temp_281 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(one, vertex_count), two)];
#line 582 "GraphModule.cs"
                                            bool csharp2cuda_temp_282;
#line 582 "GraphModule.cs"
                                            if (((csharp2cuda_temp_281) != 0))
                                            {
#line 583 "GraphModule.cs"
                                                int csharp2cuda_temp_283 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(one, vertex_count), three)];
#line 582 "GraphModule.cs"
                                                csharp2cuda_temp_282 = ((csharp2cuda_temp_283) != 0);
                                            }
                                            else
                                            {
#line 582 "GraphModule.cs"
                                                csharp2cuda_temp_282 = false;
                                            }
#line 582 "GraphModule.cs"
                                            bool csharp2cuda_temp_284;
#line 582 "GraphModule.cs"
                                            if (csharp2cuda_temp_282)
                                            {
#line 584 "GraphModule.cs"
                                                int csharp2cuda_temp_285 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(two, vertex_count), three)];
#line 582 "GraphModule.cs"
                                                csharp2cuda_temp_284 = ((csharp2cuda_temp_285) != 0);
                                            }
                                            else
                                            {
#line 582 "GraphModule.cs"
                                                csharp2cuda_temp_284 = false;
                                            }
                                            if (csharp2cuda_temp_284)
#line 585 "GraphModule.cs"
                                            {
#line 586 "GraphModule.cs"
#line 586 "GraphModule.cs"
                                                int* csharp2cuda_temp_286 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_286));
                                            }
#line 581 "GraphModule.cs"
                                            int* csharp2cuda_temp_280 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_280));
                                        }
                                    }
#line 580 "GraphModule.cs"
                                    int* csharp2cuda_temp_279 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_279));
                                }
                            }
#line 579 "GraphModule.cs"
                            int* csharp2cuda_temp_278 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_278));
                        }
                    }
#line 588 "GraphModule.cs"
#line 588 "GraphModule.cs"
                    float* csharp2cuda_temp_287 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_287) = ((float)(count)));
#line 589 "GraphModule.cs"
                    break;
                }
#line 591 "GraphModule.cs"
            case 14:
#line 592 "GraphModule.cs"
#line 592 "GraphModule.cs"
                bool csharp2cuda_temp_288 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_288)))
                {
#line 593 "GraphModule.cs"
                    break;
                }
#line 594 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 595 "GraphModule.cs"
                {
#line 596 "GraphModule.cs"
#line 596 "GraphModule.cs"
                    int* csharp2cuda_temp_289 = &((output)->valid);
                    (*(csharp2cuda_temp_289) = 0);
#line 597 "GraphModule.cs"
                    break;
                }
#line 599 "GraphModule.cs"
                {
#line 600 "GraphModule.cs"
                    int source = 0;
#line 601 "GraphModule.cs"
#line 601 "GraphModule.cs"
                    float csharp2cuda_temp_290 = (second)->scalar_value;
#line 601 "GraphModule.cs"
                    int* csharp2cuda_temp_291 = &(source);
#line 601 "GraphModule.cs"
                    bool csharp2cuda_temp_292 = mathblocks_nonnegative_integer(csharp2cuda_temp_290, csharp2cuda_temp_291);
#line 601 "GraphModule.cs"
                    bool csharp2cuda_temp_293;
#line 601 "GraphModule.cs"
                    if (!((!(csharp2cuda_temp_292))))
                    {
#line 601 "GraphModule.cs"
                        csharp2cuda_temp_293 = ((source) >= (vertex_count));
                    }
                    else
                    {
#line 601 "GraphModule.cs"
                        csharp2cuda_temp_293 = true;
                    }
                    if (csharp2cuda_temp_293)
#line 602 "GraphModule.cs"
                    {
#line 603 "GraphModule.cs"
#line 603 "GraphModule.cs"
                        int* csharp2cuda_temp_294 = &((output)->valid);
                        (*(csharp2cuda_temp_294) = 0);
#line 604 "GraphModule.cs"
                        break;
                    }
#line 606 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 607 "GraphModule.cs"
                    {
#line 607 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 608 "GraphModule.cs"
                            {
#line 609 "GraphModule.cs"
#line 609 "GraphModule.cs"
                                float* csharp2cuda_temp_296 = &((result)[vertex]);
                                (*(csharp2cuda_temp_296) = mathblocks_positive_infinity());
#line 610 "GraphModule.cs"
#line 610 "GraphModule.cs"
                                int* csharp2cuda_temp_297 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_297) = 0);
                            }
#line 607 "GraphModule.cs"
                            int* csharp2cuda_temp_295 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_295));
                        }
                    }
#line 612 "GraphModule.cs"
#line 612 "GraphModule.cs"
                    float* csharp2cuda_temp_298 = &((result)[source]);
                    (*(csharp2cuda_temp_298) = 0.0f);
#line 613 "GraphModule.cs"
                    {
#line 613 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (vertex_count))))
                                break;
#line 614 "GraphModule.cs"
                            {
#line 615 "GraphModule.cs"
                                int vertex = -1;
#line 616 "GraphModule.cs"
                                float best = mathblocks_positive_infinity();
#line 617 "GraphModule.cs"
                                {
#line 617 "GraphModule.cs"
                                    int candidate = 0;
                                    while (true)
                                    {
                                        if (!(((candidate) < (vertex_count))))
                                            break;
#line 618 "GraphModule.cs"
#line 618 "GraphModule.cs"
                                        int csharp2cuda_temp_301 = (visited)[candidate];
#line 618 "GraphModule.cs"
                                        bool csharp2cuda_temp_302;
#line 618 "GraphModule.cs"
                                        if ((!(((csharp2cuda_temp_301) != 0))))
                                        {
#line 618 "GraphModule.cs"
                                            float csharp2cuda_temp_303 = (result)[candidate];
#line 618 "GraphModule.cs"
                                            csharp2cuda_temp_302 = ((csharp2cuda_temp_303) < (best));
                                        }
                                        else
                                        {
#line 618 "GraphModule.cs"
                                            csharp2cuda_temp_302 = false;
                                        }
                                        if (csharp2cuda_temp_302)
#line 619 "GraphModule.cs"
                                        {
#line 620 "GraphModule.cs"
#line 620 "GraphModule.cs"
                                            float* csharp2cuda_temp_304 = &(best);
#line 620 "GraphModule.cs"
                                            float csharp2cuda_temp_305 = (result)[candidate];
                                            (*(csharp2cuda_temp_304) = csharp2cuda_temp_305);
#line 621 "GraphModule.cs"
#line 621 "GraphModule.cs"
                                            int* csharp2cuda_temp_306 = &(vertex);
                                            (*(csharp2cuda_temp_306) = candidate);
                                        }
#line 617 "GraphModule.cs"
                                        int* csharp2cuda_temp_300 = &(candidate);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_300));
                                    }
                                }
#line 623 "GraphModule.cs"
                                if (((vertex) < (0)))
                                {
#line 624 "GraphModule.cs"
                                    break;
                                }
#line 625 "GraphModule.cs"
#line 625 "GraphModule.cs"
                                int* csharp2cuda_temp_307 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_307) = 1);
#line 626 "GraphModule.cs"
                                {
#line 626 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 626 "GraphModule.cs"
                                        int csharp2cuda_temp_309 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_309))))
                                            break;
#line 627 "GraphModule.cs"
                                        {
#line 628 "GraphModule.cs"
#line 628 "GraphModule.cs"
                                            float csharp2cuda_temp_310 = ((edges)[index]).weight;
                                            if (((csharp2cuda_temp_310) < (0.0f)))
#line 629 "GraphModule.cs"
                                            {
#line 630 "GraphModule.cs"
#line 630 "GraphModule.cs"
                                                int* csharp2cuda_temp_311 = &((output)->valid);
                                                (*(csharp2cuda_temp_311) = 0);
#line 631 "GraphModule.cs"
                                                break;
                                            }
#line 633 "GraphModule.cs"
                                            int csharp2cuda_temp_312 = ((edges)[index]).from;
#line 633 "GraphModule.cs"
                                            int csharp2cuda_temp_313;
#line 633 "GraphModule.cs"
                                            if (((csharp2cuda_temp_312) == (vertex)))
                                            {
#line 633 "GraphModule.cs"
                                                csharp2cuda_temp_313 = ((edges)[index]).to;
                                            }
                                            else
                                            {
#line 635 "GraphModule.cs"
                                                int csharp2cuda_temp_314 = ((edges)[index]).to;
#line 635 "GraphModule.cs"
                                                int csharp2cuda_temp_315;
#line 635 "GraphModule.cs"
                                                if (((csharp2cuda_temp_314) == (vertex)))
                                                {
#line 635 "GraphModule.cs"
                                                    csharp2cuda_temp_315 = ((edges)[index]).from;
                                                }
                                                else
                                                {
#line 635 "GraphModule.cs"
                                                    csharp2cuda_temp_315 = csharp2cuda_i32_neg(1);
                                                }
#line 633 "GraphModule.cs"
                                                csharp2cuda_temp_313 = csharp2cuda_temp_315;
                                            }
#line 633 "GraphModule.cs"
                                            int neighbor = csharp2cuda_temp_313;
#line 638 "GraphModule.cs"
                                            if (((neighbor) < (0)))
                                            {
#line 639 "GraphModule.cs"
                                                goto csharp2cuda_for_continue_32;
                                            }
#line 640 "GraphModule.cs"
                                            float csharp2cuda_temp_316 = (result)[vertex];
#line 640 "GraphModule.cs"
                                            float csharp2cuda_temp_317 = ((edges)[index]).weight;
#line 640 "GraphModule.cs"
                                            float candidate = __fadd_rn(csharp2cuda_temp_316, csharp2cuda_temp_317);
#line 641 "GraphModule.cs"
#line 641 "GraphModule.cs"
                                            float* csharp2cuda_temp_318 = &((result)[neighbor]);
#line 641 "GraphModule.cs"
                                            float csharp2cuda_temp_319 = (result)[neighbor];
#line 641 "GraphModule.cs"
                                            float csharp2cuda_temp_320;
#line 641 "GraphModule.cs"
                                            if (((csharp2cuda_temp_319) < (candidate)))
                                            {
#line 641 "GraphModule.cs"
                                                csharp2cuda_temp_320 = (result)[neighbor];
                                            }
                                            else
                                            {
#line 641 "GraphModule.cs"
                                                csharp2cuda_temp_320 = candidate;
                                            }
                                            (*(csharp2cuda_temp_318) = csharp2cuda_temp_320);
                                        }
                                        csharp2cuda_for_continue_32:
#line 626 "GraphModule.cs"
                                        int* csharp2cuda_temp_308 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_308));
                                    }
                                }
                            }
#line 613 "GraphModule.cs"
                            int* csharp2cuda_temp_299 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_299));
                        }
                    }
#line 646 "GraphModule.cs"
                    break;
                }
        }
#line 650 "GraphModule.cs"
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_321 = (output)->valid;
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_322;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_321)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_322 = ((opcode) != (3));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_322 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_323;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_322)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_323 = ((opcode) != (4));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_323 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_324;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_323)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_324 = ((opcode) != (5));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_324 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_325;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_324)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_325 = ((opcode) != (7));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_325 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_326;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_325)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_326 = ((opcode) != (8));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_326 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_327;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_326)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_327 = ((opcode) != (9));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_327 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_328;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_327)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_328 = ((opcode) != (10));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_328 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_329;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_328)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_329 = ((opcode) != (12));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_329 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_330;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_329)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_330 = ((opcode) != (13));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_330 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_331;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_330)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_331 = ((opcode) != (14));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_331 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_332;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_331)
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_332 = ((opcode) != (15));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_332 = false;
        }
#line 650 "GraphModule.cs"
        bool csharp2cuda_temp_333;
#line 650 "GraphModule.cs"
        if (csharp2cuda_temp_332)
        {
#line 653 "GraphModule.cs"
            float csharp2cuda_temp_334 = (output)->scalar_value;
#line 650 "GraphModule.cs"
            csharp2cuda_temp_333 = (!(isfinite(csharp2cuda_temp_334)));
        }
        else
        {
#line 650 "GraphModule.cs"
            csharp2cuda_temp_333 = false;
        }
        if (csharp2cuda_temp_333)
#line 654 "GraphModule.cs"
        {
#line 655 "GraphModule.cs"
#line 655 "GraphModule.cs"
            int* csharp2cuda_temp_335 = &((output)->valid);
            (*(csharp2cuda_temp_335) = 0);
        }
#line 657 "GraphModule.cs"
#line 657 "GraphModule.cs"
        bool csharp2cuda_temp_336 = (output)->valid;
#line 657 "GraphModule.cs"
        bool csharp2cuda_temp_337;
#line 657 "GraphModule.cs"
        if (csharp2cuda_temp_336)
        {
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_338;
#line 658 "GraphModule.cs"
            if (!(((opcode) == (3))))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_338 = ((opcode) == (5));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_338 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_339;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_338))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_339 = ((opcode) == (9));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_339 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_340;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_339))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_340 = ((opcode) == (10));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_340 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_341;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_340))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_341 = ((opcode) == (12));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_341 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_342;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_341))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_342 = ((opcode) == (13));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_342 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_343;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_342))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_343 = ((opcode) == (14));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_343 = true;
            }
#line 658 "GraphModule.cs"
            bool csharp2cuda_temp_344;
#line 658 "GraphModule.cs"
            if (!(csharp2cuda_temp_343))
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_344 = ((opcode) == (15));
            }
            else
            {
#line 658 "GraphModule.cs"
                csharp2cuda_temp_344 = true;
            }
#line 657 "GraphModule.cs"
            csharp2cuda_temp_337 = csharp2cuda_temp_344;
        }
        else
        {
#line 657 "GraphModule.cs"
            csharp2cuda_temp_337 = false;
        }
        if (csharp2cuda_temp_337)
#line 660 "GraphModule.cs"
        {
#line 661 "GraphModule.cs"
            {
#line 661 "GraphModule.cs"
                int index = 0;
                while (true)
                {
#line 661 "GraphModule.cs"
                    int csharp2cuda_temp_346 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_346))))
                        break;
#line 662 "GraphModule.cs"
#line 662 "GraphModule.cs"
                    float csharp2cuda_temp_347 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_347))))
                    {
#line 662 "GraphModule.cs"
#line 662 "GraphModule.cs"
                        int* csharp2cuda_temp_348 = &((output)->valid);
                        (*(csharp2cuda_temp_348) = 0);
                    }
#line 661 "GraphModule.cs"
                    int* csharp2cuda_temp_345 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_345));
                }
            }
        }
    }
}

#line 143 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right)
#line 147 "GraphModule.cs"
{
#line 148 "GraphModule.cs"
#line 148 "GraphModule.cs"
    float csharp2cuda_temp_0 = (*(left)).weight;
#line 148 "GraphModule.cs"
    float csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 149 "GraphModule.cs"
        return true;
    }
#line 150 "GraphModule.cs"
#line 150 "GraphModule.cs"
    float csharp2cuda_temp_2 = (*(right)).weight;
#line 150 "GraphModule.cs"
    float csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 151 "GraphModule.cs"
        return false;
    }
#line 152 "GraphModule.cs"
#line 152 "GraphModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 152 "GraphModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 153 "GraphModule.cs"
        return true;
    }
#line 154 "GraphModule.cs"
#line 154 "GraphModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 154 "GraphModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 155 "GraphModule.cs"
        return false;
    }
#line 156 "GraphModule.cs"
#line 156 "GraphModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 156 "GraphModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 159 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex)
#line 161 "GraphModule.cs"
{
#line 162 "GraphModule.cs"
    while (true)
    {
#line 162 "GraphModule.cs"
        int csharp2cuda_temp_0 = (parent)[vertex];
        if (!(((csharp2cuda_temp_0) != (vertex))))
            break;
#line 163 "GraphModule.cs"
        {
#line 164 "GraphModule.cs"
#line 164 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[vertex]);
#line 164 "GraphModule.cs"
            int csharp2cuda_temp_2 = (parent)[vertex];
#line 164 "GraphModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 165 "GraphModule.cs"
#line 165 "GraphModule.cs"
            int* csharp2cuda_temp_4 = &(vertex);
#line 165 "GraphModule.cs"
            int csharp2cuda_temp_5 = (parent)[vertex];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 167 "GraphModule.cs"
    return vertex;
}

#line 68 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count)
#line 70 "GraphModule.cs"
{
#line 71 "GraphModule.cs"
    MathBlockGraphKernelEdge* source = edges;
#line 72 "GraphModule.cs"
    MathBlockGraphKernelEdge* target = buffer;
#line 73 "GraphModule.cs"
    {
#line 73 "GraphModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 74 "GraphModule.cs"
            {
#line 75 "GraphModule.cs"
                {
#line 75 "GraphModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 76 "GraphModule.cs"
                        {
#line 77 "GraphModule.cs"
                            int csharp2cuda_temp_4;
#line 77 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 77 "GraphModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 77 "GraphModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 77 "GraphModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 78 "GraphModule.cs"
                            int csharp2cuda_temp_5;
#line 78 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 78 "GraphModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 78 "GraphModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 78 "GraphModule.cs"
                            int end = csharp2cuda_temp_5;
#line 79 "GraphModule.cs"
                            int left = start;
#line 80 "GraphModule.cs"
                            int right = middle;
#line 81 "GraphModule.cs"
                            int position = start;
#line 82 "GraphModule.cs"
                            while (true)
                            {
#line 82 "GraphModule.cs"
                                bool csharp2cuda_temp_6;
#line 82 "GraphModule.cs"
                                if (((left) < (middle)))
                                {
#line 82 "GraphModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 82 "GraphModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 83 "GraphModule.cs"
                                {
#line 84 "GraphModule.cs"
#line 84 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 84 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_8 = &((source)[left]);
                                    if (mathblocks_graph_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
                                    {
#line 85 "GraphModule.cs"
#line 85 "GraphModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
#line 85 "GraphModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 85 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 85 "GraphModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 85 "GraphModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 85 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
                                    }
                                    else
                                    {
#line 87 "GraphModule.cs"
#line 87 "GraphModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 87 "GraphModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 87 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 87 "GraphModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 87 "GraphModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 87 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
                                    }
                                }
                            }
#line 89 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 90 "GraphModule.cs"
#line 90 "GraphModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 90 "GraphModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 90 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 90 "GraphModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 90 "GraphModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 90 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 91 "GraphModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 92 "GraphModule.cs"
#line 92 "GraphModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 92 "GraphModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 92 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 92 "GraphModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 92 "GraphModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 92 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 75 "GraphModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 75 "GraphModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 94 "GraphModule.cs"
                MathBlockGraphKernelEdge* sorted = target;
#line 95 "GraphModule.cs"
#line 95 "GraphModule.cs"
                MathBlockGraphKernelEdge** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 96 "GraphModule.cs"
#line 96 "GraphModule.cs"
                MathBlockGraphKernelEdge** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 73 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 73 "GraphModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 98 "GraphModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
    {
#line 99 "GraphModule.cs"
        {
#line 99 "GraphModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 100 "GraphModule.cs"
#line 100 "GraphModule.cs"
                MathBlockGraphKernelEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 100 "GraphModule.cs"
                MathBlockGraphKernelEdge csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 99 "GraphModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}