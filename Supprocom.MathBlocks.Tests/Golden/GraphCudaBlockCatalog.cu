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

#line 49 "GraphModule.cs"
struct MathBlockGraphKernelEdge
{
    int from;
    int to;
    double weight;
};

#line 56 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue);

#line 123 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 96 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right);

#line 112 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex);

#line 56 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue)
#line 63 "GraphModule.cs"
{
#line 64 "GraphModule.cs"
    {
#line 64 "GraphModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (vertex_count))))
                break;
#line 65 "GraphModule.cs"
#line 65 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((visited)[index]);
            (*(csharp2cuda_temp_1) = 0);
#line 64 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 66 "GraphModule.cs"
    int components = 0;
#line 67 "GraphModule.cs"
    {
#line 67 "GraphModule.cs"
        int start = 0;
        while (true)
        {
            if (!(((start) < (vertex_count))))
                break;
#line 68 "GraphModule.cs"
            {
#line 69 "GraphModule.cs"
#line 69 "GraphModule.cs"
                int csharp2cuda_temp_3 = (visited)[start];
                if (((csharp2cuda_temp_3) != 0))
                {
#line 70 "GraphModule.cs"
                    goto csharp2cuda_for_continue_2;
                }
#line 71 "GraphModule.cs"
#line 71 "GraphModule.cs"
                int* csharp2cuda_temp_4 = &(components);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 72 "GraphModule.cs"
                int head = 0;
#line 73 "GraphModule.cs"
                int tail = 0;
#line 74 "GraphModule.cs"
#line 74 "GraphModule.cs"
                int* csharp2cuda_temp_5 = &(tail);
#line 74 "GraphModule.cs"
                int csharp2cuda_temp_6 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 74 "GraphModule.cs"
                int* csharp2cuda_temp_7 = &((queue)[csharp2cuda_temp_6]);
                (*(csharp2cuda_temp_7) = start);
#line 75 "GraphModule.cs"
#line 75 "GraphModule.cs"
                int* csharp2cuda_temp_8 = &((visited)[start]);
                (*(csharp2cuda_temp_8) = 1);
#line 76 "GraphModule.cs"
                while (true)
                {
                    if (!(((head) < (tail))))
                        break;
#line 77 "GraphModule.cs"
                    {
#line 78 "GraphModule.cs"
                        int* csharp2cuda_temp_9 = &(head);
#line 78 "GraphModule.cs"
                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 78 "GraphModule.cs"
                        int vertex = (queue)[csharp2cuda_temp_10];
#line 79 "GraphModule.cs"
                        {
#line 79 "GraphModule.cs"
                            int edge_index = 0;
                            while (true)
                            {
                                if (!(((edge_index) < (edge_count))))
                                    break;
#line 80 "GraphModule.cs"
                                {
#line 81 "GraphModule.cs"
                                    int csharp2cuda_temp_12 = ((edges)[edge_index]).from;
#line 81 "GraphModule.cs"
                                    int csharp2cuda_temp_13;
#line 81 "GraphModule.cs"
                                    if (((csharp2cuda_temp_12) == (vertex)))
                                    {
#line 81 "GraphModule.cs"
                                        csharp2cuda_temp_13 = ((edges)[edge_index]).to;
                                    }
                                    else
                                    {
#line 83 "GraphModule.cs"
                                        int csharp2cuda_temp_14 = ((edges)[edge_index]).to;
#line 83 "GraphModule.cs"
                                        int csharp2cuda_temp_15;
#line 83 "GraphModule.cs"
                                        if (((csharp2cuda_temp_14) == (vertex)))
                                        {
#line 83 "GraphModule.cs"
                                            csharp2cuda_temp_15 = ((edges)[edge_index]).from;
                                        }
                                        else
                                        {
#line 83 "GraphModule.cs"
                                            csharp2cuda_temp_15 = csharp2cuda_i32_neg(1);
                                        }
#line 81 "GraphModule.cs"
                                        csharp2cuda_temp_13 = csharp2cuda_temp_15;
                                    }
#line 81 "GraphModule.cs"
                                    int neighbor = csharp2cuda_temp_13;
#line 86 "GraphModule.cs"
#line 86 "GraphModule.cs"
                                    bool csharp2cuda_temp_16;
#line 86 "GraphModule.cs"
                                    if (!(((neighbor) < (0))))
                                    {
#line 86 "GraphModule.cs"
                                        int csharp2cuda_temp_17 = (visited)[neighbor];
#line 86 "GraphModule.cs"
                                        csharp2cuda_temp_16 = ((csharp2cuda_temp_17) != 0);
                                    }
                                    else
                                    {
#line 86 "GraphModule.cs"
                                        csharp2cuda_temp_16 = true;
                                    }
                                    if (csharp2cuda_temp_16)
                                    {
#line 87 "GraphModule.cs"
                                        goto csharp2cuda_for_continue_1;
                                    }
#line 88 "GraphModule.cs"
#line 88 "GraphModule.cs"
                                    int* csharp2cuda_temp_18 = &((visited)[neighbor]);
                                    (*(csharp2cuda_temp_18) = 1);
#line 89 "GraphModule.cs"
#line 89 "GraphModule.cs"
                                    int* csharp2cuda_temp_19 = &(tail);
#line 89 "GraphModule.cs"
                                    int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 89 "GraphModule.cs"
                                    int* csharp2cuda_temp_21 = &((queue)[csharp2cuda_temp_20]);
                                    (*(csharp2cuda_temp_21) = neighbor);
                                }
                                csharp2cuda_for_continue_1:
#line 79 "GraphModule.cs"
                                int* csharp2cuda_temp_11 = &(edge_index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                            }
                        }
                    }
                }
            }
            csharp2cuda_for_continue_2:
#line 67 "GraphModule.cs"
            int* csharp2cuda_temp_2 = &(start);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 93 "GraphModule.cs"
    return components;
}

#line 123 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 129 "GraphModule.cs"
{
#line 130 "GraphModule.cs"
    int thread = threadIdx.x;
#line 131 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 131 "GraphModule.cs"
    if (((input_count) > (0)))
    {
#line 131 "GraphModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 131 "GraphModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 131 "GraphModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 132 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 132 "GraphModule.cs"
    if (((input_count) > (1)))
    {
#line 132 "GraphModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 132 "GraphModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 132 "GraphModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 133 "GraphModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 133 "GraphModule.cs"
    if (((input_count) > (2)))
    {
#line 133 "GraphModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 133 "GraphModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 133 "GraphModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 134 "GraphModule.cs"
    if (((thread) == (0)))
#line 135 "GraphModule.cs"
    {
#line 136 "GraphModule.cs"
#line 136 "GraphModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 137 "GraphModule.cs"
#line 137 "GraphModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 138 "GraphModule.cs"
#line 138 "GraphModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 139 "GraphModule.cs"
#line 139 "GraphModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 140 "GraphModule.cs"
#line 140 "GraphModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 141 "GraphModule.cs"
#line 141 "GraphModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 141 "GraphModule.cs"
        bool csharp2cuda_temp_9;
#line 141 "GraphModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 141 "GraphModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 141 "GraphModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 142 "GraphModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 143 "GraphModule.cs"
#line 143 "GraphModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 143 "GraphModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 143 "GraphModule.cs"
            bool csharp2cuda_temp_12;
#line 143 "GraphModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 143 "GraphModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 143 "GraphModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 144 "GraphModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 145 "GraphModule.cs"
#line 145 "GraphModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 145 "GraphModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 145 "GraphModule.cs"
            bool csharp2cuda_temp_15;
#line 145 "GraphModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 145 "GraphModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 145 "GraphModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 147 "GraphModule.cs"
    __syncthreads();
#line 148 "GraphModule.cs"
#line 148 "GraphModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 149 "GraphModule.cs"
        return;
    }
#line 152 "GraphModule.cs"
    MathBlockGraphKernelEdge* csharp2cuda_temp_17;
#line 152 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 152 "GraphModule.cs"
        csharp2cuda_temp_17 = ((MathBlockGraphKernelEdge*)(nullptr));
    }
    else
    {
#line 152 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 152 "GraphModule.cs"
        csharp2cuda_temp_17 = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_18));
    }
#line 151 "GraphModule.cs"
    const MathBlockGraphKernelEdge* edges = csharp2cuda_temp_17;
#line 153 "GraphModule.cs"
    double* csharp2cuda_temp_19;
#line 153 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 153 "GraphModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 153 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_20 = (first)->data_pointer;
#line 153 "GraphModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 153 "GraphModule.cs"
    const double* matrix = csharp2cuda_temp_19;
#line 154 "GraphModule.cs"
    int* csharp2cuda_temp_21;
#line 154 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 154 "GraphModule.cs"
        csharp2cuda_temp_21 = ((int*)(nullptr));
    }
    else
    {
#line 154 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_22 = (second)->data_pointer;
#line 154 "GraphModule.cs"
        csharp2cuda_temp_21 = ((int*)(csharp2cuda_temp_22));
    }
#line 154 "GraphModule.cs"
    const int* boolean_values = csharp2cuda_temp_21;
#line 155 "GraphModule.cs"
    double* csharp2cuda_temp_23;
#line 155 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 155 "GraphModule.cs"
        csharp2cuda_temp_23 = ((double*)(nullptr));
    }
    else
    {
#line 155 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_24 = (second)->data_pointer;
#line 155 "GraphModule.cs"
        csharp2cuda_temp_23 = ((double*)(csharp2cuda_temp_24));
    }
#line 155 "GraphModule.cs"
    const double* vector = csharp2cuda_temp_23;
#line 156 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_25 = (output)->data_pointer;
#line 156 "GraphModule.cs"
    double* result = ((double*)(csharp2cuda_temp_25));
#line 157 "GraphModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->scratch_pointer;
#line 157 "GraphModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_26));
#line 159 "GraphModule.cs"
    if (((thread) == (0)))
#line 160 "GraphModule.cs"
    {
#line 161 "GraphModule.cs"
        int vertex_count = (first)->rows;
#line 162 "GraphModule.cs"
        switch (opcode)
        {
#line 164 "GraphModule.cs"
            case 0:
#line 165 "GraphModule.cs"
                if (((vertex_count) <= (1)))
#line 166 "GraphModule.cs"
                {
#line 167 "GraphModule.cs"
#line 167 "GraphModule.cs"
                    double* csharp2cuda_temp_27 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_27) = 0.0);
#line 168 "GraphModule.cs"
                    break;
                }
#line 170 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 171 "GraphModule.cs"
                {
#line 172 "GraphModule.cs"
#line 172 "GraphModule.cs"
                    int* csharp2cuda_temp_28 = &((output)->valid);
                    (*(csharp2cuda_temp_28) = 0);
#line 173 "GraphModule.cs"
                    break;
                }
#line 175 "GraphModule.cs"
                {
#line 176 "GraphModule.cs"
                    double* laplacian = scratch;
#line 177 "GraphModule.cs"
                    double* work = csharp2cuda_pointer_add(laplacian, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 178 "GraphModule.cs"
                    double* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(vertex_count, vertex_count));
#line 179 "GraphModule.cs"
                    {
#line 179 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                                break;
#line 180 "GraphModule.cs"
#line 180 "GraphModule.cs"
                            double* csharp2cuda_temp_30 = &((laplacian)[index]);
                            (*(csharp2cuda_temp_30) = 0.0);
#line 179 "GraphModule.cs"
                            int* csharp2cuda_temp_29 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
                        }
                    }
#line 181 "GraphModule.cs"
                    {
#line 181 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 181 "GraphModule.cs"
                            int csharp2cuda_temp_32 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_32))))
                                break;
#line 182 "GraphModule.cs"
                            {
#line 183 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 184 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 185 "GraphModule.cs"
                                double weight = ((edges)[index]).weight;
#line 186 "GraphModule.cs"
#line 186 "GraphModule.cs"
                                double* csharp2cuda_temp_33 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 186 "GraphModule.cs"
                                double csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
                                (*(csharp2cuda_temp_33) = __dadd_rn(csharp2cuda_temp_34, weight));
#line 187 "GraphModule.cs"
#line 187 "GraphModule.cs"
                                double* csharp2cuda_temp_35 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 187 "GraphModule.cs"
                                double csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
                                (*(csharp2cuda_temp_35) = __dadd_rn(csharp2cuda_temp_36, weight));
#line 188 "GraphModule.cs"
#line 188 "GraphModule.cs"
                                double* csharp2cuda_temp_37 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 188 "GraphModule.cs"
                                double csharp2cuda_temp_38 = *(csharp2cuda_temp_37);
                                (*(csharp2cuda_temp_37) = __dsub_rn(csharp2cuda_temp_38, weight));
#line 189 "GraphModule.cs"
#line 189 "GraphModule.cs"
                                double* csharp2cuda_temp_39 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 189 "GraphModule.cs"
                                double csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                                (*(csharp2cuda_temp_39) = __dsub_rn(csharp2cuda_temp_40, weight));
                            }
#line 181 "GraphModule.cs"
                            int* csharp2cuda_temp_31 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                        }
                    }
#line 191 "GraphModule.cs"
                    mathblocks_matrix_symmetric_eigenvalues(laplacian, vertex_count, work, eigenvalues);
#line 196 "GraphModule.cs"
#line 196 "GraphModule.cs"
                    double* csharp2cuda_temp_41 = &((output)->scalar_value);
#line 196 "GraphModule.cs"
                    double csharp2cuda_temp_42 = (eigenvalues)[1];
                    (*(csharp2cuda_temp_41) = csharp2cuda_temp_42);
#line 197 "GraphModule.cs"
                    break;
                }
#line 199 "GraphModule.cs"
            case 1:
#line 200 "GraphModule.cs"
#line 200 "GraphModule.cs"
                int csharp2cuda_temp_43 = (second)->count;
                if (((csharp2cuda_temp_43) != (vertex_count)))
#line 201 "GraphModule.cs"
                {
#line 202 "GraphModule.cs"
#line 202 "GraphModule.cs"
                    int* csharp2cuda_temp_44 = &((output)->valid);
                    (*(csharp2cuda_temp_44) = 0);
#line 203 "GraphModule.cs"
                    break;
                }
#line 205 "GraphModule.cs"
                {
#line 206 "GraphModule.cs"
                    bool all = true;
#line 207 "GraphModule.cs"
                    bool none = true;
#line 208 "GraphModule.cs"
                    {
#line 208 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 208 "GraphModule.cs"
                            int csharp2cuda_temp_46 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_46))))
                                break;
#line 209 "GraphModule.cs"
                            {
#line 210 "GraphModule.cs"
#line 210 "GraphModule.cs"
                                bool* csharp2cuda_temp_47 = &(all);
#line 210 "GraphModule.cs"
                                bool csharp2cuda_temp_48;
#line 210 "GraphModule.cs"
                                if (all)
                                {
#line 210 "GraphModule.cs"
                                    int csharp2cuda_temp_49 = (boolean_values)[index];
#line 210 "GraphModule.cs"
                                    csharp2cuda_temp_48 = ((csharp2cuda_temp_49) != (0));
                                }
                                else
                                {
#line 210 "GraphModule.cs"
                                    csharp2cuda_temp_48 = false;
                                }
                                (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 211 "GraphModule.cs"
#line 211 "GraphModule.cs"
                                bool* csharp2cuda_temp_50 = &(none);
#line 211 "GraphModule.cs"
                                bool csharp2cuda_temp_51;
#line 211 "GraphModule.cs"
                                if (none)
                                {
#line 211 "GraphModule.cs"
                                    int csharp2cuda_temp_52 = (boolean_values)[index];
#line 211 "GraphModule.cs"
                                    csharp2cuda_temp_51 = ((csharp2cuda_temp_52) == (0));
                                }
                                else
                                {
#line 211 "GraphModule.cs"
                                    csharp2cuda_temp_51 = false;
                                }
                                (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
                            }
#line 208 "GraphModule.cs"
                            int* csharp2cuda_temp_45 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
                        }
                    }
#line 213 "GraphModule.cs"
                    double cut = 0.0;
#line 214 "GraphModule.cs"
                    double left_volume = 0.0;
#line 215 "GraphModule.cs"
                    double right_volume = 0.0;
#line 216 "GraphModule.cs"
                    {
#line 216 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 216 "GraphModule.cs"
                            int csharp2cuda_temp_54 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_54))))
                                break;
#line 217 "GraphModule.cs"
                            {
#line 218 "GraphModule.cs"
#line 218 "GraphModule.cs"
                                double csharp2cuda_temp_55 = ((edges)[index]).weight;
                                if (((csharp2cuda_temp_55) < (0.0)))
#line 219 "GraphModule.cs"
                                {
#line 220 "GraphModule.cs"
#line 220 "GraphModule.cs"
                                    int* csharp2cuda_temp_56 = &((output)->valid);
                                    (*(csharp2cuda_temp_56) = 0);
#line 221 "GraphModule.cs"
                                    break;
                                }
#line 223 "GraphModule.cs"
#line 223 "GraphModule.cs"
                                int csharp2cuda_temp_57 = ((edges)[index]).from;
#line 223 "GraphModule.cs"
                                int csharp2cuda_temp_58 = (boolean_values)[csharp2cuda_temp_57];
                                if (((csharp2cuda_temp_58) != 0))
                                {
#line 224 "GraphModule.cs"
#line 224 "GraphModule.cs"
                                    double* csharp2cuda_temp_59 = &(left_volume);
#line 224 "GraphModule.cs"
                                    double csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 224 "GraphModule.cs"
                                    double csharp2cuda_temp_61 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_59) = __dadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61));
                                }
                                else
                                {
#line 226 "GraphModule.cs"
#line 226 "GraphModule.cs"
                                    double* csharp2cuda_temp_62 = &(right_volume);
#line 226 "GraphModule.cs"
                                    double csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
#line 226 "GraphModule.cs"
                                    double csharp2cuda_temp_64 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_62) = __dadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
                                }
#line 227 "GraphModule.cs"
#line 227 "GraphModule.cs"
                                int csharp2cuda_temp_65 = ((edges)[index]).to;
#line 227 "GraphModule.cs"
                                int csharp2cuda_temp_66 = (boolean_values)[csharp2cuda_temp_65];
                                if (((csharp2cuda_temp_66) != 0))
                                {
#line 228 "GraphModule.cs"
#line 228 "GraphModule.cs"
                                    double* csharp2cuda_temp_67 = &(left_volume);
#line 228 "GraphModule.cs"
                                    double csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 228 "GraphModule.cs"
                                    double csharp2cuda_temp_69 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_67) = __dadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_69));
                                }
                                else
                                {
#line 230 "GraphModule.cs"
#line 230 "GraphModule.cs"
                                    double* csharp2cuda_temp_70 = &(right_volume);
#line 230 "GraphModule.cs"
                                    double csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 230 "GraphModule.cs"
                                    double csharp2cuda_temp_72 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_70) = __dadd_rn(csharp2cuda_temp_71, csharp2cuda_temp_72));
                                }
#line 231 "GraphModule.cs"
#line 231 "GraphModule.cs"
                                int csharp2cuda_temp_73 = ((edges)[index]).from;
#line 231 "GraphModule.cs"
                                int csharp2cuda_temp_74 = (boolean_values)[csharp2cuda_temp_73];
#line 231 "GraphModule.cs"
                                int csharp2cuda_temp_75 = ((edges)[index]).to;
#line 231 "GraphModule.cs"
                                int csharp2cuda_temp_76 = (boolean_values)[csharp2cuda_temp_75];
                                if (((csharp2cuda_temp_74) != (csharp2cuda_temp_76)))
                                {
#line 232 "GraphModule.cs"
#line 232 "GraphModule.cs"
                                    double* csharp2cuda_temp_77 = &(cut);
#line 232 "GraphModule.cs"
                                    double csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
#line 232 "GraphModule.cs"
                                    double csharp2cuda_temp_79 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_77) = __dadd_rn(csharp2cuda_temp_78, csharp2cuda_temp_79));
                                }
                            }
#line 216 "GraphModule.cs"
                            int* csharp2cuda_temp_53 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                        }
                    }
#line 234 "GraphModule.cs"
#line 234 "GraphModule.cs"
                    bool csharp2cuda_temp_80;
#line 234 "GraphModule.cs"
                    if (!(all))
                    {
#line 234 "GraphModule.cs"
                        csharp2cuda_temp_80 = none;
                    }
                    else
                    {
#line 234 "GraphModule.cs"
                        csharp2cuda_temp_80 = true;
                    }
                    if (csharp2cuda_temp_80)
                    {
#line 235 "GraphModule.cs"
#line 235 "GraphModule.cs"
                        int* csharp2cuda_temp_81 = &((output)->valid);
                        (*(csharp2cuda_temp_81) = 0);
                    }
                    else
                    {
#line 237 "GraphModule.cs"
#line 237 "GraphModule.cs"
                        double* csharp2cuda_temp_82 = &((output)->scalar_value);
#line 238 "GraphModule.cs"
                        double csharp2cuda_temp_83;
#line 238 "GraphModule.cs"
                        if (((left_volume) < (right_volume)))
                        {
#line 238 "GraphModule.cs"
                            csharp2cuda_temp_83 = left_volume;
                        }
                        else
                        {
#line 238 "GraphModule.cs"
                            csharp2cuda_temp_83 = right_volume;
                        }
#line 237 "GraphModule.cs"
                        double csharp2cuda_temp_84 = __ddiv_rn(cut, csharp2cuda_temp_83);
                        (*(csharp2cuda_temp_82) = csharp2cuda_temp_84);
                    }
#line 239 "GraphModule.cs"
                    break;
                }
#line 241 "GraphModule.cs"
            case 2:
            case 7:
#line 243 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 244 "GraphModule.cs"
                {
#line 245 "GraphModule.cs"
#line 245 "GraphModule.cs"
                    int* csharp2cuda_temp_85 = &((output)->valid);
                    (*(csharp2cuda_temp_85) = 0);
#line 246 "GraphModule.cs"
                    break;
                }
#line 248 "GraphModule.cs"
                {
#line 249 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 250 "GraphModule.cs"
                    int* queue = csharp2cuda_pointer_add(visited, vertex_count);
#line 253 "GraphModule.cs"
                    int csharp2cuda_temp_86 = (first)->count;
#line 251 "GraphModule.cs"
                    int components = mathblocks_graph_component_count(edges, csharp2cuda_temp_86, vertex_count, visited, queue);
#line 257 "GraphModule.cs"
                    if (((opcode) == (2)))
                    {
#line 258 "GraphModule.cs"
#line 258 "GraphModule.cs"
                        double* csharp2cuda_temp_87 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_87) = ((double)(components)));
                    }
                    else
                    {
#line 260 "GraphModule.cs"
#line 260 "GraphModule.cs"
                        int* csharp2cuda_temp_88 = &((output)->boolean_value);
#line 260 "GraphModule.cs"
                        int csharp2cuda_temp_89;
#line 260 "GraphModule.cs"
                        if (((components) == (1)))
                        {
#line 260 "GraphModule.cs"
                            csharp2cuda_temp_89 = 1;
                        }
                        else
                        {
#line 260 "GraphModule.cs"
                            csharp2cuda_temp_89 = 0;
                        }
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
                    }
#line 261 "GraphModule.cs"
                    break;
                }
#line 263 "GraphModule.cs"
            case 3:
            case 15:
#line 265 "GraphModule.cs"
#line 265 "GraphModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_90)))
                {
#line 266 "GraphModule.cs"
                    break;
                }
#line 267 "GraphModule.cs"
                {
#line 267 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (vertex_count))))
                            break;
#line 268 "GraphModule.cs"
#line 268 "GraphModule.cs"
                        double* csharp2cuda_temp_92 = &((result)[index]);
                        (*(csharp2cuda_temp_92) = 0.0);
#line 267 "GraphModule.cs"
                        int* csharp2cuda_temp_91 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                    }
                }
#line 269 "GraphModule.cs"
                {
#line 269 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 269 "GraphModule.cs"
                        int csharp2cuda_temp_94 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_94))))
                            break;
#line 270 "GraphModule.cs"
                        {
#line 271 "GraphModule.cs"
                            double csharp2cuda_temp_95;
#line 271 "GraphModule.cs"
                            if (((opcode) == (3)))
                            {
#line 271 "GraphModule.cs"
                                csharp2cuda_temp_95 = 1.0;
                            }
                            else
                            {
#line 271 "GraphModule.cs"
                                csharp2cuda_temp_95 = ((edges)[index]).weight;
                            }
#line 271 "GraphModule.cs"
                            double amount = csharp2cuda_temp_95;
#line 272 "GraphModule.cs"
#line 272 "GraphModule.cs"
                            int csharp2cuda_temp_96 = ((edges)[index]).from;
#line 272 "GraphModule.cs"
                            double* csharp2cuda_temp_97 = &((result)[csharp2cuda_temp_96]);
#line 272 "GraphModule.cs"
                            double csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
                            (*(csharp2cuda_temp_97) = __dadd_rn(csharp2cuda_temp_98, amount));
#line 273 "GraphModule.cs"
#line 273 "GraphModule.cs"
                            int csharp2cuda_temp_99 = ((edges)[index]).to;
#line 273 "GraphModule.cs"
                            double* csharp2cuda_temp_100 = &((result)[csharp2cuda_temp_99]);
#line 273 "GraphModule.cs"
                            double csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                            (*(csharp2cuda_temp_100) = __dadd_rn(csharp2cuda_temp_101, amount));
                        }
#line 269 "GraphModule.cs"
                        int* csharp2cuda_temp_93 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_93));
                    }
                }
#line 275 "GraphModule.cs"
                break;
#line 276 "GraphModule.cs"
            case 4:
#line 277 "GraphModule.cs"
#line 277 "GraphModule.cs"
                int csharp2cuda_temp_102 = (first)->rows;
#line 277 "GraphModule.cs"
                int csharp2cuda_temp_103 = (first)->columns;
                if (((csharp2cuda_temp_102) != (csharp2cuda_temp_103)))
#line 278 "GraphModule.cs"
                {
#line 279 "GraphModule.cs"
#line 279 "GraphModule.cs"
                    int* csharp2cuda_temp_104 = &((output)->valid);
                    (*(csharp2cuda_temp_104) = 0);
#line 280 "GraphModule.cs"
                    break;
                }
#line 282 "GraphModule.cs"
                {
#line 284 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_105 = (output)->data_pointer;
#line 283 "GraphModule.cs"
                    MathBlockGraphKernelEdge* graph = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_105));
#line 285 "GraphModule.cs"
                    int edge_count = 0;
#line 286 "GraphModule.cs"
                    {
#line 286 "GraphModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 286 "GraphModule.cs"
                            int csharp2cuda_temp_107 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_107))))
                                break;
#line 287 "GraphModule.cs"
                            {
#line 287 "GraphModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 287 "GraphModule.cs"
                                    int csharp2cuda_temp_109 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_109))))
                                        break;
#line 288 "GraphModule.cs"
#line 288 "GraphModule.cs"
                                    bool csharp2cuda_temp_110;
#line 288 "GraphModule.cs"
                                    if (((row) != (column)))
                                    {
#line 288 "GraphModule.cs"
                                        int csharp2cuda_temp_111 = (first)->columns;
#line 288 "GraphModule.cs"
                                        double csharp2cuda_temp_112 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_111), column)];
#line 288 "GraphModule.cs"
                                        csharp2cuda_temp_110 = ((csharp2cuda_temp_112) != (0.0));
                                    }
                                    else
                                    {
#line 288 "GraphModule.cs"
                                        csharp2cuda_temp_110 = false;
                                    }
                                    if (csharp2cuda_temp_110)
#line 289 "GraphModule.cs"
                                    {
#line 290 "GraphModule.cs"
#line 290 "GraphModule.cs"
                                        bool csharp2cuda_temp_113 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
                                        if ((!(csharp2cuda_temp_113)))
#line 291 "GraphModule.cs"
                                        {
#line 292 "GraphModule.cs"
#line 292 "GraphModule.cs"
                                            int* csharp2cuda_temp_114 = &((output)->count);
#line 292 "GraphModule.cs"
                                            int csharp2cuda_temp_115 = (output)->capacity;
#line 292 "GraphModule.cs"
                                            int csharp2cuda_temp_116;
#line 292 "GraphModule.cs"
                                            if (((csharp2cuda_temp_115) == (2147483647)))
                                            {
#line 292 "GraphModule.cs"
                                                csharp2cuda_temp_116 = csharp2cuda_i32_neg(1);
                                            }
                                            else
                                            {
#line 294 "GraphModule.cs"
                                                int csharp2cuda_temp_117 = (output)->capacity;
#line 292 "GraphModule.cs"
                                                csharp2cuda_temp_116 = csharp2cuda_i32_add(csharp2cuda_temp_117, 1);
                                            }
                                            (*(csharp2cuda_temp_114) = csharp2cuda_temp_116);
#line 295 "GraphModule.cs"
#line 295 "GraphModule.cs"
                                            int* csharp2cuda_temp_118 = &((output)->valid);
                                            (*(csharp2cuda_temp_118) = 0);
#line 296 "GraphModule.cs"
                                            break;
                                        }
#line 298 "GraphModule.cs"
#line 298 "GraphModule.cs"
                                        int* csharp2cuda_temp_119 = &(((graph)[edge_count]).from);
                                        (*(csharp2cuda_temp_119) = row);
#line 299 "GraphModule.cs"
#line 299 "GraphModule.cs"
                                        int* csharp2cuda_temp_120 = &(((graph)[edge_count]).to);
                                        (*(csharp2cuda_temp_120) = column);
#line 300 "GraphModule.cs"
#line 300 "GraphModule.cs"
                                        double* csharp2cuda_temp_121 = &(((graph)[edge_count]).weight);
#line 300 "GraphModule.cs"
                                        int csharp2cuda_temp_122 = (first)->columns;
#line 300 "GraphModule.cs"
                                        double csharp2cuda_temp_123 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_122), column)];
                                        (*(csharp2cuda_temp_121) = csharp2cuda_temp_123);
#line 301 "GraphModule.cs"
#line 301 "GraphModule.cs"
                                        int* csharp2cuda_temp_124 = &(edge_count);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                                    }
#line 287 "GraphModule.cs"
                                    int* csharp2cuda_temp_108 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_108));
                                }
                            }
#line 286 "GraphModule.cs"
                            int* csharp2cuda_temp_106 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_106));
                        }
                    }
#line 303 "GraphModule.cs"
#line 303 "GraphModule.cs"
                    int* csharp2cuda_temp_125 = &((output)->rows);
#line 303 "GraphModule.cs"
                    int csharp2cuda_temp_126 = (first)->rows;
                    (*(csharp2cuda_temp_125) = csharp2cuda_temp_126);
#line 304 "GraphModule.cs"
                    if ((output)->valid)
                    {
#line 305 "GraphModule.cs"
#line 305 "GraphModule.cs"
                        int* csharp2cuda_temp_127 = &((output)->count);
                        (*(csharp2cuda_temp_127) = edge_count);
                    }
#line 306 "GraphModule.cs"
                    break;
                }
#line 308 "GraphModule.cs"
            case 5:
#line 309 "GraphModule.cs"
#line 309 "GraphModule.cs"
                bool csharp2cuda_temp_128 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_128)))
                {
#line 310 "GraphModule.cs"
                    break;
                }
#line 311 "GraphModule.cs"
#line 311 "GraphModule.cs"
                bool csharp2cuda_temp_129;
#line 311 "GraphModule.cs"
                if (!(((vertex_count) <= (0))))
                {
#line 311 "GraphModule.cs"
                    csharp2cuda_temp_129 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 311 "GraphModule.cs"
                    csharp2cuda_temp_129 = true;
                }
                if (csharp2cuda_temp_129)
#line 312 "GraphModule.cs"
                {
#line 313 "GraphModule.cs"
#line 313 "GraphModule.cs"
                    int* csharp2cuda_temp_130 = &((output)->valid);
                    (*(csharp2cuda_temp_130) = 0);
#line 314 "GraphModule.cs"
                    break;
                }
#line 316 "GraphModule.cs"
#line 316 "GraphModule.cs"
                double* csharp2cuda_temp_131 = &((result)[0]);
                (*(csharp2cuda_temp_131) = 0.0);
#line 317 "GraphModule.cs"
                if (((vertex_count) == (1)))
                {
#line 318 "GraphModule.cs"
                    break;
                }
#line 319 "GraphModule.cs"
                {
#line 320 "GraphModule.cs"
                    int size = csharp2cuda_i32_sub(vertex_count, 1);
#line 321 "GraphModule.cs"
                    double* reduced_matrix = scratch;
#line 322 "GraphModule.cs"
                    double* right = csharp2cuda_pointer_add(reduced_matrix, csharp2cuda_i32_mul(size, size));
#line 323 "GraphModule.cs"
                    double* augmented = csharp2cuda_pointer_add(right, size);
#line 324 "GraphModule.cs"
                    {
#line 324 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                                break;
#line 325 "GraphModule.cs"
#line 325 "GraphModule.cs"
                            double* csharp2cuda_temp_133 = &((reduced_matrix)[index]);
                            (*(csharp2cuda_temp_133) = 0.0);
#line 324 "GraphModule.cs"
                            int* csharp2cuda_temp_132 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_132));
                        }
                    }
#line 326 "GraphModule.cs"
                    {
#line 326 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 327 "GraphModule.cs"
#line 327 "GraphModule.cs"
                            double* csharp2cuda_temp_135 = &((right)[index]);
                            (*(csharp2cuda_temp_135) = 0.0);
#line 326 "GraphModule.cs"
                            int* csharp2cuda_temp_134 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 328 "GraphModule.cs"
                    {
#line 328 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 328 "GraphModule.cs"
                            int csharp2cuda_temp_137 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_137))))
                                break;
#line 329 "GraphModule.cs"
                            {
#line 330 "GraphModule.cs"
                                int from = ((edges)[index]).from;
#line 331 "GraphModule.cs"
                                int to = ((edges)[index]).to;
#line 332 "GraphModule.cs"
                                if (((from) != (0)))
#line 333 "GraphModule.cs"
                                {
#line 334 "GraphModule.cs"
#line 334 "GraphModule.cs"
                                    double* csharp2cuda_temp_138 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), from), 1)]);
#line 334 "GraphModule.cs"
                                    double csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
                                    (*(csharp2cuda_temp_138) = __dadd_rn(csharp2cuda_temp_139, 1.0));
#line 335 "GraphModule.cs"
#line 335 "GraphModule.cs"
                                    double* csharp2cuda_temp_140 = &((right)[csharp2cuda_i32_sub(from, 1)]);
#line 335 "GraphModule.cs"
                                    double csharp2cuda_temp_141 = *(csharp2cuda_temp_140);
#line 335 "GraphModule.cs"
                                    double csharp2cuda_temp_142 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_140) = __dsub_rn(csharp2cuda_temp_141, csharp2cuda_temp_142));
                                }
#line 337 "GraphModule.cs"
                                if (((to) != (0)))
#line 338 "GraphModule.cs"
                                {
#line 339 "GraphModule.cs"
#line 339 "GraphModule.cs"
                                    double* csharp2cuda_temp_143 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), to), 1)]);
#line 339 "GraphModule.cs"
                                    double csharp2cuda_temp_144 = *(csharp2cuda_temp_143);
                                    (*(csharp2cuda_temp_143) = __dadd_rn(csharp2cuda_temp_144, 1.0));
#line 340 "GraphModule.cs"
#line 340 "GraphModule.cs"
                                    double* csharp2cuda_temp_145 = &((right)[csharp2cuda_i32_sub(to, 1)]);
#line 340 "GraphModule.cs"
                                    double csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 340 "GraphModule.cs"
                                    double csharp2cuda_temp_147 = ((edges)[index]).weight;
                                    (*(csharp2cuda_temp_145) = __dadd_rn(csharp2cuda_temp_146, csharp2cuda_temp_147));
                                }
#line 342 "GraphModule.cs"
#line 342 "GraphModule.cs"
                                bool csharp2cuda_temp_148;
#line 342 "GraphModule.cs"
                                if (((from) != (0)))
                                {
#line 342 "GraphModule.cs"
                                    csharp2cuda_temp_148 = ((to) != (0));
                                }
                                else
                                {
#line 342 "GraphModule.cs"
                                    csharp2cuda_temp_148 = false;
                                }
                                if (csharp2cuda_temp_148)
#line 343 "GraphModule.cs"
                                {
#line 344 "GraphModule.cs"
#line 344 "GraphModule.cs"
                                    double* csharp2cuda_temp_149 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), to), 1)]);
#line 344 "GraphModule.cs"
                                    double csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
                                    (*(csharp2cuda_temp_149) = __dsub_rn(csharp2cuda_temp_150, 1.0));
#line 345 "GraphModule.cs"
#line 345 "GraphModule.cs"
                                    double* csharp2cuda_temp_151 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), from), 1)]);
#line 345 "GraphModule.cs"
                                    double csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                                    (*(csharp2cuda_temp_151) = __dsub_rn(csharp2cuda_temp_152, 1.0));
                                }
                            }
#line 328 "GraphModule.cs"
                            int* csharp2cuda_temp_136 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                        }
                    }
#line 348 "GraphModule.cs"
#line 348 "GraphModule.cs"
                    bool csharp2cuda_temp_153 = mathblocks_matrix_try_solve(reduced_matrix, right, size, augmented, csharp2cuda_pointer_add(result, 1));
                    if ((!(csharp2cuda_temp_153)))
#line 354 "GraphModule.cs"
                    {
#line 355 "GraphModule.cs"
#line 355 "GraphModule.cs"
                        int* csharp2cuda_temp_154 = &((output)->valid);
                        (*(csharp2cuda_temp_154) = 0);
                    }
#line 357 "GraphModule.cs"
                    break;
                }
#line 359 "GraphModule.cs"
            case 6:
#line 360 "GraphModule.cs"
#line 360 "GraphModule.cs"
                int csharp2cuda_temp_155 = (second)->count;
                if (((csharp2cuda_temp_155) != (vertex_count)))
#line 361 "GraphModule.cs"
                {
#line 362 "GraphModule.cs"
#line 362 "GraphModule.cs"
                    int* csharp2cuda_temp_156 = &((output)->valid);
                    (*(csharp2cuda_temp_156) = 0);
#line 363 "GraphModule.cs"
                    break;
                }
#line 365 "GraphModule.cs"
                {
#line 366 "GraphModule.cs"
                    double sum_squares = 0.0;
#line 367 "GraphModule.cs"
                    {
#line 367 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 367 "GraphModule.cs"
                            int csharp2cuda_temp_158 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_158))))
                                break;
#line 368 "GraphModule.cs"
                            {
#line 369 "GraphModule.cs"
                                int csharp2cuda_temp_159 = ((edges)[index]).to;
#line 369 "GraphModule.cs"
                                double csharp2cuda_temp_160 = (vector)[csharp2cuda_temp_159];
#line 370 "GraphModule.cs"
                                int csharp2cuda_temp_161 = ((edges)[index]).from;
#line 370 "GraphModule.cs"
                                double csharp2cuda_temp_162 = (vector)[csharp2cuda_temp_161];
#line 371 "GraphModule.cs"
                                double csharp2cuda_temp_163 = ((edges)[index]).weight;
#line 369 "GraphModule.cs"
                                double residual = __dsub_rn(__dsub_rn(csharp2cuda_temp_160, csharp2cuda_temp_162), csharp2cuda_temp_163);
#line 372 "GraphModule.cs"
#line 372 "GraphModule.cs"
                                double* csharp2cuda_temp_164 = &(sum_squares);
#line 372 "GraphModule.cs"
                                double csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
                                (*(csharp2cuda_temp_164) = __dadd_rn(csharp2cuda_temp_165, __dmul_rn(residual, residual)));
                            }
#line 367 "GraphModule.cs"
                            int* csharp2cuda_temp_157 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_157));
                        }
                    }
#line 374 "GraphModule.cs"
#line 374 "GraphModule.cs"
                    double* csharp2cuda_temp_166 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_166) = mathblocks_square_root(sum_squares));
#line 375 "GraphModule.cs"
                    break;
                }
#line 377 "GraphModule.cs"
            case 8:
#line 378 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 379 "GraphModule.cs"
                {
#line 380 "GraphModule.cs"
#line 380 "GraphModule.cs"
                    int* csharp2cuda_temp_167 = &((output)->valid);
                    (*(csharp2cuda_temp_167) = 0);
#line 381 "GraphModule.cs"
                    break;
                }
#line 383 "GraphModule.cs"
                {
#line 384 "GraphModule.cs"
                    MathBlockGraphKernelEdge* work = ((MathBlockGraphKernelEdge*)(scratch));
#line 385 "GraphModule.cs"
                    {
#line 385 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 385 "GraphModule.cs"
                            int csharp2cuda_temp_169 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_169))))
                                break;
#line 386 "GraphModule.cs"
#line 386 "GraphModule.cs"
                            MathBlockGraphKernelEdge* csharp2cuda_temp_170 = &((work)[index]);
#line 386 "GraphModule.cs"
                            MathBlockGraphKernelEdge csharp2cuda_temp_171 = (edges)[index];
                            (*(csharp2cuda_temp_170) = csharp2cuda_temp_171);
#line 385 "GraphModule.cs"
                            int* csharp2cuda_temp_168 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_168));
                        }
                    }
#line 387 "GraphModule.cs"
                    {
#line 387 "GraphModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 387 "GraphModule.cs"
                            int csharp2cuda_temp_173 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_173))))
                                break;
#line 388 "GraphModule.cs"
                            {
#line 389 "GraphModule.cs"
                                MathBlockGraphKernelEdge value = (work)[index];
#line 390 "GraphModule.cs"
                                int position = index;
#line 391 "GraphModule.cs"
                                while (true)
                                {
#line 391 "GraphModule.cs"
                                    bool csharp2cuda_temp_174;
#line 391 "GraphModule.cs"
                                    if (((position) > (0)))
                                    {
#line 391 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_175 = &(value);
#line 391 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_176 = &((work)[csharp2cuda_i32_sub(position, 1)]);
#line 391 "GraphModule.cs"
                                        csharp2cuda_temp_174 = mathblocks_graph_edge_less(csharp2cuda_temp_175, csharp2cuda_temp_176);
                                    }
                                    else
                                    {
#line 391 "GraphModule.cs"
                                        csharp2cuda_temp_174 = false;
                                    }
                                    if (!(csharp2cuda_temp_174))
                                        break;
#line 392 "GraphModule.cs"
                                    {
#line 393 "GraphModule.cs"
#line 393 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_177 = &((work)[position]);
#line 393 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_178 = (work)[csharp2cuda_i32_sub(position, 1)];
                                        (*(csharp2cuda_temp_177) = csharp2cuda_temp_178);
#line 394 "GraphModule.cs"
#line 394 "GraphModule.cs"
                                        int* csharp2cuda_temp_179 = &(position);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_179));
                                    }
                                }
#line 396 "GraphModule.cs"
#line 396 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_180 = &((work)[position]);
                                (*(csharp2cuda_temp_180) = value);
                            }
#line 387 "GraphModule.cs"
                            int* csharp2cuda_temp_172 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_172));
                        }
                    }
#line 398 "GraphModule.cs"
                    int csharp2cuda_temp_181 = (first)->count;
#line 398 "GraphModule.cs"
                    int* parent = ((int*)(csharp2cuda_pointer_add(work, csharp2cuda_temp_181)));
#line 399 "GraphModule.cs"
                    unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
#line 400 "GraphModule.cs"
                    {
#line 400 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (vertex_count))))
                                break;
#line 401 "GraphModule.cs"
                            {
#line 402 "GraphModule.cs"
#line 402 "GraphModule.cs"
                                int* csharp2cuda_temp_183 = &((parent)[index]);
                                (*(csharp2cuda_temp_183) = index);
#line 403 "GraphModule.cs"
#line 403 "GraphModule.cs"
                                unsigned char* csharp2cuda_temp_184 = &((rank)[index]);
                                (*(csharp2cuda_temp_184) = ((unsigned char)(0)));
                            }
#line 400 "GraphModule.cs"
                            int* csharp2cuda_temp_182 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_182));
                        }
                    }
#line 406 "GraphModule.cs"
                    unsigned long long csharp2cuda_temp_185 = (output)->data_pointer;
#line 405 "GraphModule.cs"
                    MathBlockGraphKernelEdge* selected = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_185));
#line 407 "GraphModule.cs"
                    int selected_count = 0;
#line 408 "GraphModule.cs"
                    {
#line 408 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 408 "GraphModule.cs"
                            int csharp2cuda_temp_187 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_187))))
                                break;
#line 409 "GraphModule.cs"
                            {
#line 410 "GraphModule.cs"
                                int csharp2cuda_temp_188 = ((work)[index]).from;
#line 410 "GraphModule.cs"
                                int left = mathblocks_graph_find(parent, csharp2cuda_temp_188);
#line 411 "GraphModule.cs"
                                int csharp2cuda_temp_189 = ((work)[index]).to;
#line 411 "GraphModule.cs"
                                int right = mathblocks_graph_find(parent, csharp2cuda_temp_189);
#line 412 "GraphModule.cs"
                                if (((left) == (right)))
                                {
#line 413 "GraphModule.cs"
                                    goto csharp2cuda_for_continue_15;
                                }
#line 414 "GraphModule.cs"
#line 414 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_190 = (rank)[left];
#line 414 "GraphModule.cs"
                                unsigned char csharp2cuda_temp_191 = (rank)[right];
                                if (((((int)(csharp2cuda_temp_190))) < (((int)(csharp2cuda_temp_191)))))
                                {
#line 415 "GraphModule.cs"
#line 415 "GraphModule.cs"
                                    int* csharp2cuda_temp_192 = &((parent)[left]);
                                    (*(csharp2cuda_temp_192) = right);
                                }
                                else
                                {
#line 416 "GraphModule.cs"
#line 416 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_193 = (rank)[left];
#line 416 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_194 = (rank)[right];
                                    if (((((int)(csharp2cuda_temp_193))) > (((int)(csharp2cuda_temp_194)))))
                                    {
#line 417 "GraphModule.cs"
#line 417 "GraphModule.cs"
                                        int* csharp2cuda_temp_195 = &((parent)[right]);
                                        (*(csharp2cuda_temp_195) = left);
                                    }
                                    else
#line 419 "GraphModule.cs"
                                    {
#line 420 "GraphModule.cs"
#line 420 "GraphModule.cs"
                                        int* csharp2cuda_temp_196 = &((parent)[right]);
                                        (*(csharp2cuda_temp_196) = left);
#line 421 "GraphModule.cs"
#line 421 "GraphModule.cs"
                                        unsigned char* csharp2cuda_temp_197 = &((rank)[left]);
                                        (*(csharp2cuda_temp_197))++;
                                    }
                                }
#line 424 "GraphModule.cs"
                                if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(selected_count)), ((long long)(1)))))
                                {
#line 425 "GraphModule.cs"
#line 425 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_198 = &((selected)[selected_count]);
#line 425 "GraphModule.cs"
                                    MathBlockGraphKernelEdge csharp2cuda_temp_199 = (work)[index];
                                    (*(csharp2cuda_temp_198) = csharp2cuda_temp_199);
                                }
#line 426 "GraphModule.cs"
#line 426 "GraphModule.cs"
                                int* csharp2cuda_temp_200 = &(selected_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_200));
                            }
                            csharp2cuda_for_continue_15:
#line 408 "GraphModule.cs"
                            int* csharp2cuda_temp_186 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_186));
                        }
                    }
#line 428 "GraphModule.cs"
#line 428 "GraphModule.cs"
                    int* csharp2cuda_temp_201 = &((output)->rows);
                    (*(csharp2cuda_temp_201) = vertex_count);
#line 429 "GraphModule.cs"
#line 429 "GraphModule.cs"
                    int* csharp2cuda_temp_202 = &((output)->count);
                    (*(csharp2cuda_temp_202) = selected_count);
#line 430 "GraphModule.cs"
#line 430 "GraphModule.cs"
                    bool csharp2cuda_temp_203 = mathblocks_result_fits(output, ((long long)(selected_count)));
                    if ((!(csharp2cuda_temp_203)))
                    {
#line 431 "GraphModule.cs"
#line 431 "GraphModule.cs"
                        int* csharp2cuda_temp_204 = &((output)->valid);
                        (*(csharp2cuda_temp_204) = 0);
                    }
#line 432 "GraphModule.cs"
                    break;
                }
#line 434 "GraphModule.cs"
            case 9:
#line 435 "GraphModule.cs"
#line 435 "GraphModule.cs"
                bool csharp2cuda_temp_205 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_205)))
                {
#line 436 "GraphModule.cs"
                    break;
                }
#line 437 "GraphModule.cs"
#line 437 "GraphModule.cs"
                bool csharp2cuda_temp_206;
#line 437 "GraphModule.cs"
                if (!(((vertex_count) <= (0))))
                {
#line 437 "GraphModule.cs"
                    csharp2cuda_temp_206 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 437 "GraphModule.cs"
                    csharp2cuda_temp_206 = true;
                }
                if (csharp2cuda_temp_206)
#line 438 "GraphModule.cs"
                {
#line 439 "GraphModule.cs"
#line 439 "GraphModule.cs"
                    int* csharp2cuda_temp_207 = &((output)->valid);
                    (*(csharp2cuda_temp_207) = 0);
#line 440 "GraphModule.cs"
                    break;
                }
#line 442 "GraphModule.cs"
                {
#line 443 "GraphModule.cs"
                    double damping = (second)->scalar_value;
#line 444 "GraphModule.cs"
                    int iterations = 0;
#line 445 "GraphModule.cs"
#line 445 "GraphModule.cs"
                    bool csharp2cuda_temp_208;
#line 445 "GraphModule.cs"
                    if (!(((damping) < (0.0))))
                    {
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_208 = ((damping) > (1.0));
                    }
                    else
                    {
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_208 = true;
                    }
#line 445 "GraphModule.cs"
                    bool csharp2cuda_temp_209;
#line 445 "GraphModule.cs"
                    if (!(csharp2cuda_temp_208))
                    {
#line 446 "GraphModule.cs"
                        double csharp2cuda_temp_210 = (third)->scalar_value;
#line 446 "GraphModule.cs"
                        int* csharp2cuda_temp_211 = &(iterations);
#line 446 "GraphModule.cs"
                        bool csharp2cuda_temp_212 = mathblocks_sequence_positive_integer(csharp2cuda_temp_210, csharp2cuda_temp_211);
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_209 = (!(csharp2cuda_temp_212));
                    }
                    else
                    {
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_209 = true;
                    }
#line 445 "GraphModule.cs"
                    bool csharp2cuda_temp_213;
#line 445 "GraphModule.cs"
                    if (!(csharp2cuda_temp_209))
                    {
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_213 = ((iterations) > (10000));
                    }
                    else
                    {
#line 445 "GraphModule.cs"
                        csharp2cuda_temp_213 = true;
                    }
                    if (csharp2cuda_temp_213)
#line 448 "GraphModule.cs"
                    {
#line 449 "GraphModule.cs"
#line 449 "GraphModule.cs"
                        int* csharp2cuda_temp_214 = &((output)->valid);
                        (*(csharp2cuda_temp_214) = 0);
#line 450 "GraphModule.cs"
                        break;
                    }
#line 452 "GraphModule.cs"
                    double* outgoing = scratch;
#line 453 "GraphModule.cs"
                    double* next = csharp2cuda_pointer_add(scratch, vertex_count);
#line 454 "GraphModule.cs"
                    {
#line 454 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 455 "GraphModule.cs"
                            {
#line 456 "GraphModule.cs"
#line 456 "GraphModule.cs"
                                double* csharp2cuda_temp_216 = &((result)[vertex]);
#line 456 "GraphModule.cs"
                                double csharp2cuda_temp_217 = __ddiv_rn(1.0, ((double)(vertex_count)));
                                (*(csharp2cuda_temp_216) = csharp2cuda_temp_217);
#line 457 "GraphModule.cs"
#line 457 "GraphModule.cs"
                                double* csharp2cuda_temp_218 = &((outgoing)[vertex]);
                                (*(csharp2cuda_temp_218) = 0.0);
                            }
#line 454 "GraphModule.cs"
                            int* csharp2cuda_temp_215 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_215));
                        }
                    }
#line 459 "GraphModule.cs"
                    {
#line 459 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 459 "GraphModule.cs"
                            int csharp2cuda_temp_220 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_220))))
                                break;
#line 460 "GraphModule.cs"
                            {
#line 461 "GraphModule.cs"
#line 461 "GraphModule.cs"
                                double csharp2cuda_temp_221 = ((edges)[index]).weight;
                                if (((csharp2cuda_temp_221) < (0.0)))
#line 462 "GraphModule.cs"
                                {
#line 463 "GraphModule.cs"
#line 463 "GraphModule.cs"
                                    int* csharp2cuda_temp_222 = &((output)->valid);
                                    (*(csharp2cuda_temp_222) = 0);
#line 464 "GraphModule.cs"
                                    break;
                                }
#line 466 "GraphModule.cs"
#line 466 "GraphModule.cs"
                                int csharp2cuda_temp_223 = ((edges)[index]).from;
#line 466 "GraphModule.cs"
                                double* csharp2cuda_temp_224 = &((outgoing)[csharp2cuda_temp_223]);
#line 466 "GraphModule.cs"
                                double csharp2cuda_temp_225 = *(csharp2cuda_temp_224);
#line 466 "GraphModule.cs"
                                double csharp2cuda_temp_226 = ((edges)[index]).weight;
                                (*(csharp2cuda_temp_224) = __dadd_rn(csharp2cuda_temp_225, csharp2cuda_temp_226));
                            }
#line 459 "GraphModule.cs"
                            int* csharp2cuda_temp_219 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_219));
                        }
                    }
#line 468 "GraphModule.cs"
                    {
#line 468 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
#line 468 "GraphModule.cs"
                            bool csharp2cuda_temp_228 = (output)->valid;
#line 468 "GraphModule.cs"
                            bool csharp2cuda_temp_229;
#line 468 "GraphModule.cs"
                            if (csharp2cuda_temp_228)
                            {
#line 468 "GraphModule.cs"
                                csharp2cuda_temp_229 = ((iteration) < (iterations));
                            }
                            else
                            {
#line 468 "GraphModule.cs"
                                csharp2cuda_temp_229 = false;
                            }
                            if (!(csharp2cuda_temp_229))
                                break;
#line 469 "GraphModule.cs"
                            {
#line 470 "GraphModule.cs"
                                {
#line 470 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 471 "GraphModule.cs"
#line 471 "GraphModule.cs"
                                        double* csharp2cuda_temp_231 = &((next)[vertex]);
#line 471 "GraphModule.cs"
                                        double csharp2cuda_temp_232 = __ddiv_rn(__dsub_rn(1.0, damping), ((double)(vertex_count)));
                                        (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
#line 470 "GraphModule.cs"
                                        int* csharp2cuda_temp_230 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_230));
                                    }
                                }
#line 472 "GraphModule.cs"
                                double dangling = 0.0;
#line 473 "GraphModule.cs"
                                {
#line 473 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 474 "GraphModule.cs"
#line 474 "GraphModule.cs"
                                        double csharp2cuda_temp_234 = (outgoing)[vertex];
                                        if (((csharp2cuda_temp_234) == (0.0)))
                                        {
#line 475 "GraphModule.cs"
#line 475 "GraphModule.cs"
                                            double* csharp2cuda_temp_235 = &(dangling);
#line 475 "GraphModule.cs"
                                            double csharp2cuda_temp_236 = *(csharp2cuda_temp_235);
#line 475 "GraphModule.cs"
                                            double csharp2cuda_temp_237 = (result)[vertex];
                                            (*(csharp2cuda_temp_235) = __dadd_rn(csharp2cuda_temp_236, csharp2cuda_temp_237));
                                        }
#line 473 "GraphModule.cs"
                                        int* csharp2cuda_temp_233 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_233));
                                    }
                                }
#line 476 "GraphModule.cs"
                                double dangling_share = __ddiv_rn(__dmul_rn(damping, dangling), ((double)(vertex_count)));
#line 477 "GraphModule.cs"
                                {
#line 477 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 478 "GraphModule.cs"
#line 478 "GraphModule.cs"
                                        double* csharp2cuda_temp_239 = &((next)[vertex]);
#line 478 "GraphModule.cs"
                                        double csharp2cuda_temp_240 = *(csharp2cuda_temp_239);
                                        (*(csharp2cuda_temp_239) = __dadd_rn(csharp2cuda_temp_240, dangling_share));
#line 477 "GraphModule.cs"
                                        int* csharp2cuda_temp_238 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_238));
                                    }
                                }
#line 479 "GraphModule.cs"
                                {
#line 479 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 479 "GraphModule.cs"
                                        int csharp2cuda_temp_242 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_242))))
                                            break;
#line 480 "GraphModule.cs"
#line 480 "GraphModule.cs"
                                        int csharp2cuda_temp_243 = ((edges)[index]).to;
#line 480 "GraphModule.cs"
                                        double* csharp2cuda_temp_244 = &((next)[csharp2cuda_temp_243]);
#line 480 "GraphModule.cs"
                                        double csharp2cuda_temp_245 = *(csharp2cuda_temp_244);
#line 480 "GraphModule.cs"
                                        int csharp2cuda_temp_246 = ((edges)[index]).from;
#line 480 "GraphModule.cs"
                                        double csharp2cuda_temp_247 = (result)[csharp2cuda_temp_246];
#line 481 "GraphModule.cs"
                                        double csharp2cuda_temp_248 = ((edges)[index]).weight;
#line 481 "GraphModule.cs"
                                        int csharp2cuda_temp_249 = ((edges)[index]).from;
#line 481 "GraphModule.cs"
                                        double csharp2cuda_temp_250 = (outgoing)[csharp2cuda_temp_249];
#line 480 "GraphModule.cs"
                                        double csharp2cuda_temp_251 = __ddiv_rn(__dmul_rn(__dmul_rn(damping, csharp2cuda_temp_247), csharp2cuda_temp_248), csharp2cuda_temp_250);
                                        (*(csharp2cuda_temp_244) = __dadd_rn(csharp2cuda_temp_245, csharp2cuda_temp_251));
#line 479 "GraphModule.cs"
                                        int* csharp2cuda_temp_241 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_241));
                                    }
                                }
#line 482 "GraphModule.cs"
                                {
#line 482 "GraphModule.cs"
                                    int vertex = 0;
                                    while (true)
                                    {
                                        if (!(((vertex) < (vertex_count))))
                                            break;
#line 483 "GraphModule.cs"
#line 483 "GraphModule.cs"
                                        double* csharp2cuda_temp_253 = &((result)[vertex]);
#line 483 "GraphModule.cs"
                                        double csharp2cuda_temp_254 = (next)[vertex];
                                        (*(csharp2cuda_temp_253) = csharp2cuda_temp_254);
#line 482 "GraphModule.cs"
                                        int* csharp2cuda_temp_252 = &(vertex);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_252));
                                    }
                                }
                            }
#line 468 "GraphModule.cs"
                            int* csharp2cuda_temp_227 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
                        }
                    }
#line 485 "GraphModule.cs"
                    break;
                }
#line 487 "GraphModule.cs"
            case 10:
            case 12:
            case 13:
#line 490 "GraphModule.cs"
#line 490 "GraphModule.cs"
                bool csharp2cuda_temp_255 = mathblocks_sequence_set_matrix_shape(output, vertex_count, vertex_count);
                if ((!(csharp2cuda_temp_255)))
                {
#line 491 "GraphModule.cs"
                    break;
                }
#line 492 "GraphModule.cs"
                {
#line 492 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                            break;
#line 493 "GraphModule.cs"
#line 493 "GraphModule.cs"
                        double* csharp2cuda_temp_257 = &((result)[index]);
                        (*(csharp2cuda_temp_257) = 0.0);
#line 492 "GraphModule.cs"
                        int* csharp2cuda_temp_256 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_256));
                    }
                }
#line 494 "GraphModule.cs"
                {
#line 494 "GraphModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 494 "GraphModule.cs"
                        int csharp2cuda_temp_259 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_259))))
                            break;
#line 495 "GraphModule.cs"
                        {
#line 496 "GraphModule.cs"
                            int from = ((edges)[index]).from;
#line 497 "GraphModule.cs"
                            int to = ((edges)[index]).to;
#line 498 "GraphModule.cs"
                            double weight = ((edges)[index]).weight;
#line 499 "GraphModule.cs"
                            if (((opcode) == (10)))
#line 500 "GraphModule.cs"
                            {
#line 501 "GraphModule.cs"
#line 501 "GraphModule.cs"
                                double* csharp2cuda_temp_260 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 501 "GraphModule.cs"
                                double csharp2cuda_temp_261 = *(csharp2cuda_temp_260);
                                (*(csharp2cuda_temp_260) = __dadd_rn(csharp2cuda_temp_261, weight));
                            }
                            else
                            {
#line 503 "GraphModule.cs"
                                if (((opcode) == (12)))
#line 504 "GraphModule.cs"
                                {
#line 505 "GraphModule.cs"
#line 505 "GraphModule.cs"
                                    double* csharp2cuda_temp_262 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 505 "GraphModule.cs"
                                    double csharp2cuda_temp_263 = *(csharp2cuda_temp_262);
                                    (*(csharp2cuda_temp_262) = __dadd_rn(csharp2cuda_temp_263, weight));
#line 506 "GraphModule.cs"
#line 506 "GraphModule.cs"
                                    double* csharp2cuda_temp_264 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 506 "GraphModule.cs"
                                    double csharp2cuda_temp_265 = *(csharp2cuda_temp_264);
                                    (*(csharp2cuda_temp_264) = __dadd_rn(csharp2cuda_temp_265, weight));
                                }
                                else
#line 509 "GraphModule.cs"
                                {
#line 510 "GraphModule.cs"
#line 510 "GraphModule.cs"
                                    double* csharp2cuda_temp_266 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 510 "GraphModule.cs"
                                    double csharp2cuda_temp_267 = *(csharp2cuda_temp_266);
                                    (*(csharp2cuda_temp_266) = __dadd_rn(csharp2cuda_temp_267, weight));
#line 511 "GraphModule.cs"
#line 511 "GraphModule.cs"
                                    double* csharp2cuda_temp_268 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 511 "GraphModule.cs"
                                    double csharp2cuda_temp_269 = *(csharp2cuda_temp_268);
                                    (*(csharp2cuda_temp_268) = __dadd_rn(csharp2cuda_temp_269, weight));
#line 512 "GraphModule.cs"
#line 512 "GraphModule.cs"
                                    double* csharp2cuda_temp_270 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 512 "GraphModule.cs"
                                    double csharp2cuda_temp_271 = *(csharp2cuda_temp_270);
                                    (*(csharp2cuda_temp_270) = __dsub_rn(csharp2cuda_temp_271, weight));
#line 513 "GraphModule.cs"
#line 513 "GraphModule.cs"
                                    double* csharp2cuda_temp_272 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 513 "GraphModule.cs"
                                    double csharp2cuda_temp_273 = *(csharp2cuda_temp_272);
                                    (*(csharp2cuda_temp_272) = __dsub_rn(csharp2cuda_temp_273, weight));
                                }
                            }
                        }
#line 494 "GraphModule.cs"
                        int* csharp2cuda_temp_258 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_258));
                    }
                }
#line 516 "GraphModule.cs"
                break;
#line 517 "GraphModule.cs"
            case 11:
#line 518 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 519 "GraphModule.cs"
                {
#line 520 "GraphModule.cs"
#line 520 "GraphModule.cs"
                    int* csharp2cuda_temp_274 = &((output)->valid);
                    (*(csharp2cuda_temp_274) = 0);
#line 521 "GraphModule.cs"
                    break;
                }
#line 523 "GraphModule.cs"
                {
#line 524 "GraphModule.cs"
                    int* adjacency = ((int*)(scratch));
#line 525 "GraphModule.cs"
                    {
#line 525 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
                                break;
#line 526 "GraphModule.cs"
#line 526 "GraphModule.cs"
                            int* csharp2cuda_temp_276 = &((adjacency)[index]);
                            (*(csharp2cuda_temp_276) = 0);
#line 525 "GraphModule.cs"
                            int* csharp2cuda_temp_275 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                        }
                    }
#line 527 "GraphModule.cs"
                    {
#line 527 "GraphModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 527 "GraphModule.cs"
                            int csharp2cuda_temp_278 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_278))))
                                break;
#line 528 "GraphModule.cs"
                            {
#line 529 "GraphModule.cs"
#line 529 "GraphModule.cs"
                                int csharp2cuda_temp_279 = ((edges)[index]).from;
#line 529 "GraphModule.cs"
                                int csharp2cuda_temp_280 = ((edges)[index]).to;
#line 529 "GraphModule.cs"
                                int* csharp2cuda_temp_281 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_temp_279, vertex_count), csharp2cuda_temp_280)]);
                                (*(csharp2cuda_temp_281) = 1);
#line 530 "GraphModule.cs"
#line 530 "GraphModule.cs"
                                int csharp2cuda_temp_282 = ((edges)[index]).to;
#line 530 "GraphModule.cs"
                                int csharp2cuda_temp_283 = ((edges)[index]).from;
#line 530 "GraphModule.cs"
                                int* csharp2cuda_temp_284 = &((adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_temp_282, vertex_count), csharp2cuda_temp_283)]);
                                (*(csharp2cuda_temp_284) = 1);
                            }
#line 527 "GraphModule.cs"
                            int* csharp2cuda_temp_277 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_277));
                        }
                    }
#line 532 "GraphModule.cs"
                    int count = 0;
#line 533 "GraphModule.cs"
                    {
#line 533 "GraphModule.cs"
                        int one = 0;
                        while (true)
                        {
                            if (!(((one) < (vertex_count))))
                                break;
#line 534 "GraphModule.cs"
                            {
#line 534 "GraphModule.cs"
                                int two = csharp2cuda_i32_add(one, 1);
                                while (true)
                                {
                                    if (!(((two) < (vertex_count))))
                                        break;
#line 535 "GraphModule.cs"
                                    {
#line 535 "GraphModule.cs"
                                        int three = csharp2cuda_i32_add(two, 1);
                                        while (true)
                                        {
                                            if (!(((three) < (vertex_count))))
                                                break;
#line 536 "GraphModule.cs"
#line 536 "GraphModule.cs"
                                            int csharp2cuda_temp_288 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(one, vertex_count), two)];
#line 536 "GraphModule.cs"
                                            bool csharp2cuda_temp_289;
#line 536 "GraphModule.cs"
                                            if (((csharp2cuda_temp_288) != 0))
                                            {
#line 537 "GraphModule.cs"
                                                int csharp2cuda_temp_290 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(one, vertex_count), three)];
#line 536 "GraphModule.cs"
                                                csharp2cuda_temp_289 = ((csharp2cuda_temp_290) != 0);
                                            }
                                            else
                                            {
#line 536 "GraphModule.cs"
                                                csharp2cuda_temp_289 = false;
                                            }
#line 536 "GraphModule.cs"
                                            bool csharp2cuda_temp_291;
#line 536 "GraphModule.cs"
                                            if (csharp2cuda_temp_289)
                                            {
#line 538 "GraphModule.cs"
                                                int csharp2cuda_temp_292 = (adjacency)[csharp2cuda_i32_add(csharp2cuda_i32_mul(two, vertex_count), three)];
#line 536 "GraphModule.cs"
                                                csharp2cuda_temp_291 = ((csharp2cuda_temp_292) != 0);
                                            }
                                            else
                                            {
#line 536 "GraphModule.cs"
                                                csharp2cuda_temp_291 = false;
                                            }
                                            if (csharp2cuda_temp_291)
#line 539 "GraphModule.cs"
                                            {
#line 540 "GraphModule.cs"
#line 540 "GraphModule.cs"
                                                int* csharp2cuda_temp_293 = &(count);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_293));
                                            }
#line 535 "GraphModule.cs"
                                            int* csharp2cuda_temp_287 = &(three);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_287));
                                        }
                                    }
#line 534 "GraphModule.cs"
                                    int* csharp2cuda_temp_286 = &(two);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_286));
                                }
                            }
#line 533 "GraphModule.cs"
                            int* csharp2cuda_temp_285 = &(one);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_285));
                        }
                    }
#line 542 "GraphModule.cs"
#line 542 "GraphModule.cs"
                    double* csharp2cuda_temp_294 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_294) = ((double)(count)));
#line 543 "GraphModule.cs"
                    break;
                }
#line 545 "GraphModule.cs"
            case 14:
#line 546 "GraphModule.cs"
#line 546 "GraphModule.cs"
                bool csharp2cuda_temp_295 = mathblocks_sequence_set_vector_shape(output, vertex_count);
                if ((!(csharp2cuda_temp_295)))
                {
#line 547 "GraphModule.cs"
                    break;
                }
#line 548 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 549 "GraphModule.cs"
                {
#line 550 "GraphModule.cs"
#line 550 "GraphModule.cs"
                    int* csharp2cuda_temp_296 = &((output)->valid);
                    (*(csharp2cuda_temp_296) = 0);
#line 551 "GraphModule.cs"
                    break;
                }
#line 553 "GraphModule.cs"
                {
#line 554 "GraphModule.cs"
                    int source = 0;
#line 555 "GraphModule.cs"
#line 555 "GraphModule.cs"
                    double csharp2cuda_temp_297 = (second)->scalar_value;
#line 555 "GraphModule.cs"
                    int* csharp2cuda_temp_298 = &(source);
#line 555 "GraphModule.cs"
                    bool csharp2cuda_temp_299 = mathblocks_nonnegative_integer(csharp2cuda_temp_297, csharp2cuda_temp_298);
#line 555 "GraphModule.cs"
                    bool csharp2cuda_temp_300;
#line 555 "GraphModule.cs"
                    if (!((!(csharp2cuda_temp_299))))
                    {
#line 555 "GraphModule.cs"
                        csharp2cuda_temp_300 = ((source) >= (vertex_count));
                    }
                    else
                    {
#line 555 "GraphModule.cs"
                        csharp2cuda_temp_300 = true;
                    }
                    if (csharp2cuda_temp_300)
#line 556 "GraphModule.cs"
                    {
#line 557 "GraphModule.cs"
#line 557 "GraphModule.cs"
                        int* csharp2cuda_temp_301 = &((output)->valid);
                        (*(csharp2cuda_temp_301) = 0);
#line 558 "GraphModule.cs"
                        break;
                    }
#line 560 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
#line 561 "GraphModule.cs"
                    {
#line 561 "GraphModule.cs"
                        int vertex = 0;
                        while (true)
                        {
                            if (!(((vertex) < (vertex_count))))
                                break;
#line 562 "GraphModule.cs"
                            {
#line 563 "GraphModule.cs"
#line 563 "GraphModule.cs"
                                double* csharp2cuda_temp_303 = &((result)[vertex]);
                                (*(csharp2cuda_temp_303) = mathblocks_positive_infinity());
#line 564 "GraphModule.cs"
#line 564 "GraphModule.cs"
                                int* csharp2cuda_temp_304 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_304) = 0);
                            }
#line 561 "GraphModule.cs"
                            int* csharp2cuda_temp_302 = &(vertex);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_302));
                        }
                    }
#line 566 "GraphModule.cs"
#line 566 "GraphModule.cs"
                    double* csharp2cuda_temp_305 = &((result)[source]);
                    (*(csharp2cuda_temp_305) = 0.0);
#line 567 "GraphModule.cs"
                    {
#line 567 "GraphModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (vertex_count))))
                                break;
#line 568 "GraphModule.cs"
                            {
#line 569 "GraphModule.cs"
                                int vertex = -1;
#line 570 "GraphModule.cs"
                                double best = mathblocks_positive_infinity();
#line 571 "GraphModule.cs"
                                {
#line 571 "GraphModule.cs"
                                    int candidate = 0;
                                    while (true)
                                    {
                                        if (!(((candidate) < (vertex_count))))
                                            break;
#line 572 "GraphModule.cs"
#line 572 "GraphModule.cs"
                                        int csharp2cuda_temp_308 = (visited)[candidate];
#line 572 "GraphModule.cs"
                                        bool csharp2cuda_temp_309;
#line 572 "GraphModule.cs"
                                        if ((!(((csharp2cuda_temp_308) != 0))))
                                        {
#line 572 "GraphModule.cs"
                                            double csharp2cuda_temp_310 = (result)[candidate];
#line 572 "GraphModule.cs"
                                            csharp2cuda_temp_309 = ((csharp2cuda_temp_310) < (best));
                                        }
                                        else
                                        {
#line 572 "GraphModule.cs"
                                            csharp2cuda_temp_309 = false;
                                        }
                                        if (csharp2cuda_temp_309)
#line 573 "GraphModule.cs"
                                        {
#line 574 "GraphModule.cs"
#line 574 "GraphModule.cs"
                                            double* csharp2cuda_temp_311 = &(best);
#line 574 "GraphModule.cs"
                                            double csharp2cuda_temp_312 = (result)[candidate];
                                            (*(csharp2cuda_temp_311) = csharp2cuda_temp_312);
#line 575 "GraphModule.cs"
#line 575 "GraphModule.cs"
                                            int* csharp2cuda_temp_313 = &(vertex);
                                            (*(csharp2cuda_temp_313) = candidate);
                                        }
#line 571 "GraphModule.cs"
                                        int* csharp2cuda_temp_307 = &(candidate);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                                    }
                                }
#line 577 "GraphModule.cs"
                                if (((vertex) < (0)))
                                {
#line 578 "GraphModule.cs"
                                    break;
                                }
#line 579 "GraphModule.cs"
#line 579 "GraphModule.cs"
                                int* csharp2cuda_temp_314 = &((visited)[vertex]);
                                (*(csharp2cuda_temp_314) = 1);
#line 580 "GraphModule.cs"
                                {
#line 580 "GraphModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 580 "GraphModule.cs"
                                        int csharp2cuda_temp_316 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_316))))
                                            break;
#line 581 "GraphModule.cs"
                                        {
#line 582 "GraphModule.cs"
#line 582 "GraphModule.cs"
                                            double csharp2cuda_temp_317 = ((edges)[index]).weight;
                                            if (((csharp2cuda_temp_317) < (0.0)))
#line 583 "GraphModule.cs"
                                            {
#line 584 "GraphModule.cs"
#line 584 "GraphModule.cs"
                                                int* csharp2cuda_temp_318 = &((output)->valid);
                                                (*(csharp2cuda_temp_318) = 0);
#line 585 "GraphModule.cs"
                                                break;
                                            }
#line 587 "GraphModule.cs"
                                            int csharp2cuda_temp_319 = ((edges)[index]).from;
#line 587 "GraphModule.cs"
                                            int csharp2cuda_temp_320;
#line 587 "GraphModule.cs"
                                            if (((csharp2cuda_temp_319) == (vertex)))
                                            {
#line 587 "GraphModule.cs"
                                                csharp2cuda_temp_320 = ((edges)[index]).to;
                                            }
                                            else
                                            {
#line 589 "GraphModule.cs"
                                                int csharp2cuda_temp_321 = ((edges)[index]).to;
#line 589 "GraphModule.cs"
                                                int csharp2cuda_temp_322;
#line 589 "GraphModule.cs"
                                                if (((csharp2cuda_temp_321) == (vertex)))
                                                {
#line 589 "GraphModule.cs"
                                                    csharp2cuda_temp_322 = ((edges)[index]).from;
                                                }
                                                else
                                                {
#line 589 "GraphModule.cs"
                                                    csharp2cuda_temp_322 = csharp2cuda_i32_neg(1);
                                                }
#line 587 "GraphModule.cs"
                                                csharp2cuda_temp_320 = csharp2cuda_temp_322;
                                            }
#line 587 "GraphModule.cs"
                                            int neighbor = csharp2cuda_temp_320;
#line 592 "GraphModule.cs"
                                            if (((neighbor) < (0)))
                                            {
#line 593 "GraphModule.cs"
                                                goto csharp2cuda_for_continue_33;
                                            }
#line 594 "GraphModule.cs"
                                            double csharp2cuda_temp_323 = (result)[vertex];
#line 594 "GraphModule.cs"
                                            double csharp2cuda_temp_324 = ((edges)[index]).weight;
#line 594 "GraphModule.cs"
                                            double candidate = __dadd_rn(csharp2cuda_temp_323, csharp2cuda_temp_324);
#line 595 "GraphModule.cs"
#line 595 "GraphModule.cs"
                                            double* csharp2cuda_temp_325 = &((result)[neighbor]);
#line 595 "GraphModule.cs"
                                            double csharp2cuda_temp_326 = (result)[neighbor];
#line 595 "GraphModule.cs"
                                            double csharp2cuda_temp_327;
#line 595 "GraphModule.cs"
                                            if (((csharp2cuda_temp_326) < (candidate)))
                                            {
#line 595 "GraphModule.cs"
                                                csharp2cuda_temp_327 = (result)[neighbor];
                                            }
                                            else
                                            {
#line 595 "GraphModule.cs"
                                                csharp2cuda_temp_327 = candidate;
                                            }
                                            (*(csharp2cuda_temp_325) = csharp2cuda_temp_327);
                                        }
                                        csharp2cuda_for_continue_33:
#line 580 "GraphModule.cs"
                                        int* csharp2cuda_temp_315 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_315));
                                    }
                                }
                            }
#line 567 "GraphModule.cs"
                            int* csharp2cuda_temp_306 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_306));
                        }
                    }
#line 600 "GraphModule.cs"
                    break;
                }
        }
#line 604 "GraphModule.cs"
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_328 = (output)->valid;
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_329;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_328)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_329 = ((opcode) != (3));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_329 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_330;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_329)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_330 = ((opcode) != (4));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_330 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_331;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_330)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_331 = ((opcode) != (5));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_331 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_332;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_331)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_332 = ((opcode) != (7));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_332 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_333;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_332)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_333 = ((opcode) != (8));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_333 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_334;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_333)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_334 = ((opcode) != (9));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_334 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_335;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_334)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_335 = ((opcode) != (10));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_335 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_336;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_335)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_336 = ((opcode) != (12));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_336 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_337;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_336)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_337 = ((opcode) != (13));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_337 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_338;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_337)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_338 = ((opcode) != (14));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_338 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_339;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_338)
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_339 = ((opcode) != (15));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_339 = false;
        }
#line 604 "GraphModule.cs"
        bool csharp2cuda_temp_340;
#line 604 "GraphModule.cs"
        if (csharp2cuda_temp_339)
        {
#line 607 "GraphModule.cs"
            double csharp2cuda_temp_341 = (output)->scalar_value;
#line 604 "GraphModule.cs"
            csharp2cuda_temp_340 = (!(isfinite(csharp2cuda_temp_341)));
        }
        else
        {
#line 604 "GraphModule.cs"
            csharp2cuda_temp_340 = false;
        }
        if (csharp2cuda_temp_340)
#line 608 "GraphModule.cs"
        {
#line 609 "GraphModule.cs"
#line 609 "GraphModule.cs"
            int* csharp2cuda_temp_342 = &((output)->valid);
            (*(csharp2cuda_temp_342) = 0);
        }
#line 611 "GraphModule.cs"
#line 611 "GraphModule.cs"
        bool csharp2cuda_temp_343 = (output)->valid;
#line 611 "GraphModule.cs"
        bool csharp2cuda_temp_344;
#line 611 "GraphModule.cs"
        if (csharp2cuda_temp_343)
        {
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_345;
#line 612 "GraphModule.cs"
            if (!(((opcode) == (3))))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_345 = ((opcode) == (5));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_345 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_346;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_345))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_346 = ((opcode) == (9));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_346 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_347;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_346))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_347 = ((opcode) == (10));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_347 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_348;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_347))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_348 = ((opcode) == (12));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_348 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_349;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_348))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_349 = ((opcode) == (13));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_349 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_350;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_349))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_350 = ((opcode) == (14));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_350 = true;
            }
#line 612 "GraphModule.cs"
            bool csharp2cuda_temp_351;
#line 612 "GraphModule.cs"
            if (!(csharp2cuda_temp_350))
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_351 = ((opcode) == (15));
            }
            else
            {
#line 612 "GraphModule.cs"
                csharp2cuda_temp_351 = true;
            }
#line 611 "GraphModule.cs"
            csharp2cuda_temp_344 = csharp2cuda_temp_351;
        }
        else
        {
#line 611 "GraphModule.cs"
            csharp2cuda_temp_344 = false;
        }
        if (csharp2cuda_temp_344)
#line 614 "GraphModule.cs"
        {
#line 615 "GraphModule.cs"
            {
#line 615 "GraphModule.cs"
                int index = 0;
                while (true)
                {
#line 615 "GraphModule.cs"
                    int csharp2cuda_temp_353 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_353))))
                        break;
#line 616 "GraphModule.cs"
#line 616 "GraphModule.cs"
                    double csharp2cuda_temp_354 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_354))))
                    {
#line 616 "GraphModule.cs"
#line 616 "GraphModule.cs"
                        int* csharp2cuda_temp_355 = &((output)->valid);
                        (*(csharp2cuda_temp_355) = 0);
                    }
#line 615 "GraphModule.cs"
                    int* csharp2cuda_temp_352 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_352));
                }
            }
        }
    }
}

#line 96 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right)
#line 100 "GraphModule.cs"
{
#line 101 "GraphModule.cs"
#line 101 "GraphModule.cs"
    double csharp2cuda_temp_0 = (*(left)).weight;
#line 101 "GraphModule.cs"
    double csharp2cuda_temp_1 = (*(right)).weight;
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
    {
#line 102 "GraphModule.cs"
        return true;
    }
#line 103 "GraphModule.cs"
#line 103 "GraphModule.cs"
    double csharp2cuda_temp_2 = (*(right)).weight;
#line 103 "GraphModule.cs"
    double csharp2cuda_temp_3 = (*(left)).weight;
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
    {
#line 104 "GraphModule.cs"
        return false;
    }
#line 105 "GraphModule.cs"
#line 105 "GraphModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 105 "GraphModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
    {
#line 106 "GraphModule.cs"
        return true;
    }
#line 107 "GraphModule.cs"
#line 107 "GraphModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 107 "GraphModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
    {
#line 108 "GraphModule.cs"
        return false;
    }
#line 109 "GraphModule.cs"
#line 109 "GraphModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 109 "GraphModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
}

#line 112 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex)
#line 114 "GraphModule.cs"
{
#line 115 "GraphModule.cs"
    while (true)
    {
#line 115 "GraphModule.cs"
        int csharp2cuda_temp_0 = (parent)[vertex];
        if (!(((csharp2cuda_temp_0) != (vertex))))
            break;
#line 116 "GraphModule.cs"
        {
#line 117 "GraphModule.cs"
#line 117 "GraphModule.cs"
            int* csharp2cuda_temp_1 = &((parent)[vertex]);
#line 117 "GraphModule.cs"
            int csharp2cuda_temp_2 = (parent)[vertex];
#line 117 "GraphModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 118 "GraphModule.cs"
#line 118 "GraphModule.cs"
            int* csharp2cuda_temp_4 = &(vertex);
#line 118 "GraphModule.cs"
            int csharp2cuda_temp_5 = (parent)[vertex];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        }
    }
#line 120 "GraphModule.cs"
    return vertex;
}