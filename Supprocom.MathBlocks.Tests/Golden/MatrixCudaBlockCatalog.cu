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

#line 72 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right);

#line 80 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const double* source, double* destination, int count);

#line 104 "MatrixModule.cs"
__device__ double mathblocks_matrix_determinant(
    const double* source,
    int size,
    double* work);

#line 444 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 249 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const double* values,
    int size,
    double* lower);

#line 237 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const double* values, int rows, int columns);

#line 386 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const double* left,
    const double* right,
    int size,
    double* destination);

#line 352 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const double* source, int rows, int columns, double* work);

#line 56 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns);

#line 417 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const double* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    double* destination);

#line 87 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    double* values,
    int columns,
    int left,
    int right);

#line 281 "MatrixModule.cs"
__device__ void mathblocks_matrix_symmetric_eigenvalues(
    const double* source,
    int size,
    double* work,
    double* eigenvalues);

#line 137 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const double* matrix,
    const double* right,
    int size,
    double* augmented,
    double* solution);

#line 187 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const double* matrix,
    int size,
    int basis,
    double* augmented,
    double* solution);

#line 405 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value);

#line 72 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right)
#line 76 "MatrixModule.cs"
{
#line 77 "MatrixModule.cs"
#line 77 "MatrixModule.cs"
    int csharp2cuda_temp_0 = (left)->rows;
#line 77 "MatrixModule.cs"
    int csharp2cuda_temp_1 = (right)->rows;
#line 77 "MatrixModule.cs"
    bool csharp2cuda_temp_2;
#line 77 "MatrixModule.cs"
    if (((csharp2cuda_temp_0) == (csharp2cuda_temp_1)))
    {
#line 77 "MatrixModule.cs"
        int csharp2cuda_temp_3 = (left)->columns;
#line 77 "MatrixModule.cs"
        int csharp2cuda_temp_4 = (right)->columns;
#line 77 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_3) == (csharp2cuda_temp_4));
    }
    else
    {
#line 77 "MatrixModule.cs"
        csharp2cuda_temp_2 = false;
    }
    return csharp2cuda_temp_2;
}

#line 80 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const double* source, double* destination, int count)
#line 82 "MatrixModule.cs"
{
#line 83 "MatrixModule.cs"
    {
#line 83 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 84 "MatrixModule.cs"
#line 84 "MatrixModule.cs"
            double* csharp2cuda_temp_1 = &((destination)[index]);
#line 84 "MatrixModule.cs"
            double csharp2cuda_temp_2 = (source)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 83 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 104 "MatrixModule.cs"
__device__ double mathblocks_matrix_determinant(
    const double* source,
    int size,
    double* work)
#line 109 "MatrixModule.cs"
{
#line 110 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 111 "MatrixModule.cs"
    double determinant = 1.0;
#line 112 "MatrixModule.cs"
    {
#line 112 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 113 "MatrixModule.cs"
            {
#line 114 "MatrixModule.cs"
                int pivot_row = pivot;
#line 115 "MatrixModule.cs"
                {
#line 115 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 116 "MatrixModule.cs"
#line 116 "MatrixModule.cs"
                        double csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 116 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                        if (((fabs(csharp2cuda_temp_2)) > (fabs(csharp2cuda_temp_3))))
                        {
#line 117 "MatrixModule.cs"
#line 117 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(pivot_row);
                            (*(csharp2cuda_temp_4) = row);
                        }
#line 115 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 118 "MatrixModule.cs"
#line 118 "MatrixModule.cs"
                double csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                if (((csharp2cuda_temp_5) == (0.0)))
                {
#line 119 "MatrixModule.cs"
                    return 0.0;
                }
#line 120 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
#line 121 "MatrixModule.cs"
                {
#line 122 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(work, size, pivot, pivot_row);
#line 123 "MatrixModule.cs"
#line 123 "MatrixModule.cs"
                    double* csharp2cuda_temp_6 = &(determinant);
                    (*(csharp2cuda_temp_6) = (-(determinant)));
                }
#line 125 "MatrixModule.cs"
                double diagonal = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), pivot)];
#line 126 "MatrixModule.cs"
#line 126 "MatrixModule.cs"
                double* csharp2cuda_temp_7 = &(determinant);
#line 126 "MatrixModule.cs"
                double csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = __dmul_rn(csharp2cuda_temp_8, diagonal));
#line 127 "MatrixModule.cs"
                {
#line 127 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 128 "MatrixModule.cs"
                        {
#line 129 "MatrixModule.cs"
                            double csharp2cuda_temp_10 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 129 "MatrixModule.cs"
                            double scale = __ddiv_rn(csharp2cuda_temp_10, diagonal);
#line 130 "MatrixModule.cs"
                            {
#line 130 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(pivot, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 131 "MatrixModule.cs"
#line 131 "MatrixModule.cs"
                                    double* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 131 "MatrixModule.cs"
                                    double csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 131 "MatrixModule.cs"
                                    double csharp2cuda_temp_14 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), column)];
                                    (*(csharp2cuda_temp_12) = __dsub_rn(csharp2cuda_temp_13, __dmul_rn(scale, csharp2cuda_temp_14)));
#line 130 "MatrixModule.cs"
                                    int* csharp2cuda_temp_11 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                                }
                            }
                        }
#line 127 "MatrixModule.cs"
                        int* csharp2cuda_temp_9 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
            }
#line 112 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 134 "MatrixModule.cs"
    return determinant;
}

#line 444 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 450 "MatrixModule.cs"
{
#line 451 "MatrixModule.cs"
    int thread = threadIdx.x;
#line 452 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 452 "MatrixModule.cs"
    if (((input_count) > (0)))
    {
#line 452 "MatrixModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 452 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 452 "MatrixModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 453 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 453 "MatrixModule.cs"
    if (((input_count) > (1)))
    {
#line 453 "MatrixModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 453 "MatrixModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 453 "MatrixModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 454 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 454 "MatrixModule.cs"
    if (((input_count) > (2)))
    {
#line 454 "MatrixModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 454 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 454 "MatrixModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 455 "MatrixModule.cs"
    if (((thread) == (0)))
#line 456 "MatrixModule.cs"
    {
#line 457 "MatrixModule.cs"
#line 457 "MatrixModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 458 "MatrixModule.cs"
#line 458 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 459 "MatrixModule.cs"
#line 459 "MatrixModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 460 "MatrixModule.cs"
#line 460 "MatrixModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 461 "MatrixModule.cs"
#line 461 "MatrixModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 462 "MatrixModule.cs"
#line 462 "MatrixModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
        (*(csharp2cuda_temp_8) = 1);
#line 463 "MatrixModule.cs"
        {
#line 463 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 464 "MatrixModule.cs"
#line 464 "MatrixModule.cs"
                MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 464 "MatrixModule.cs"
                bool csharp2cuda_temp_11;
#line 464 "MatrixModule.cs"
                if (!(((((void*)(csharp2cuda_temp_10))) == (((void*)(nullptr))))))
                {
#line 464 "MatrixModule.cs"
                    MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 464 "MatrixModule.cs"
                    bool csharp2cuda_temp_13 = (csharp2cuda_temp_12)->valid;
#line 464 "MatrixModule.cs"
                    csharp2cuda_temp_11 = (!(csharp2cuda_temp_13));
                }
                else
                {
#line 464 "MatrixModule.cs"
                    csharp2cuda_temp_11 = true;
                }
                if (csharp2cuda_temp_11)
                {
#line 464 "MatrixModule.cs"
#line 464 "MatrixModule.cs"
                    int* csharp2cuda_temp_14 = &((output)->valid);
                    (*(csharp2cuda_temp_14) = 0);
                }
#line 463 "MatrixModule.cs"
                int* csharp2cuda_temp_9 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
            }
        }
    }
#line 466 "MatrixModule.cs"
    __syncthreads();
#line 467 "MatrixModule.cs"
#line 467 "MatrixModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 468 "MatrixModule.cs"
        return;
    }
#line 470 "MatrixModule.cs"
    double* csharp2cuda_temp_16;
#line 470 "MatrixModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 470 "MatrixModule.cs"
        csharp2cuda_temp_16 = ((double*)(nullptr));
    }
    else
    {
#line 470 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 470 "MatrixModule.cs"
        csharp2cuda_temp_16 = ((double*)(csharp2cuda_temp_17));
    }
#line 470 "MatrixModule.cs"
    const double* a = csharp2cuda_temp_16;
#line 471 "MatrixModule.cs"
    double* csharp2cuda_temp_18;
#line 471 "MatrixModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 471 "MatrixModule.cs"
        csharp2cuda_temp_18 = ((double*)(nullptr));
    }
    else
    {
#line 471 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 471 "MatrixModule.cs"
        csharp2cuda_temp_18 = ((double*)(csharp2cuda_temp_19));
    }
#line 471 "MatrixModule.cs"
    const double* b = csharp2cuda_temp_18;
#line 472 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_20 = (output)->data_pointer;
#line 472 "MatrixModule.cs"
    double* result = ((double*)(csharp2cuda_temp_20));
#line 473 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_21 = (output)->scratch_pointer;
#line 473 "MatrixModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_21));
#line 475 "MatrixModule.cs"
#line 475 "MatrixModule.cs"
    bool csharp2cuda_temp_22;
#line 475 "MatrixModule.cs"
    if (!(((opcode) == (0))))
    {
#line 475 "MatrixModule.cs"
        csharp2cuda_temp_22 = ((opcode) == (10));
    }
    else
    {
#line 475 "MatrixModule.cs"
        csharp2cuda_temp_22 = true;
    }
#line 475 "MatrixModule.cs"
    bool csharp2cuda_temp_23;
#line 475 "MatrixModule.cs"
    if (!(csharp2cuda_temp_22))
    {
#line 475 "MatrixModule.cs"
        csharp2cuda_temp_23 = ((opcode) == (22));
    }
    else
    {
#line 475 "MatrixModule.cs"
        csharp2cuda_temp_23 = true;
    }
    if (csharp2cuda_temp_23)
#line 476 "MatrixModule.cs"
    {
#line 477 "MatrixModule.cs"
#line 477 "MatrixModule.cs"
        int csharp2cuda_temp_24 = (first)->rows;
#line 477 "MatrixModule.cs"
        int csharp2cuda_temp_25 = (first)->columns;
#line 477 "MatrixModule.cs"
        bool csharp2cuda_temp_26 = mathblocks_matrix_shape(output, csharp2cuda_temp_24, csharp2cuda_temp_25);
        if ((!(csharp2cuda_temp_26)))
        {
#line 478 "MatrixModule.cs"
            return;
        }
#line 479 "MatrixModule.cs"
        if (((thread) == (0)))
#line 480 "MatrixModule.cs"
        {
#line 481 "MatrixModule.cs"
#line 481 "MatrixModule.cs"
            bool csharp2cuda_temp_27 = mathblocks_matrix_compatible(first, second);
            if ((!(csharp2cuda_temp_27)))
            {
#line 481 "MatrixModule.cs"
#line 481 "MatrixModule.cs"
                int* csharp2cuda_temp_28 = &((output)->valid);
                (*(csharp2cuda_temp_28) = 0);
            }
        }
#line 483 "MatrixModule.cs"
        __syncthreads();
#line 484 "MatrixModule.cs"
        {
#line 484 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 484 "MatrixModule.cs"
                bool csharp2cuda_temp_31 = (output)->valid;
#line 484 "MatrixModule.cs"
                bool csharp2cuda_temp_32;
#line 484 "MatrixModule.cs"
                if (csharp2cuda_temp_31)
                {
#line 484 "MatrixModule.cs"
                    int csharp2cuda_temp_33 = (first)->count;
#line 484 "MatrixModule.cs"
                    csharp2cuda_temp_32 = ((index) < (csharp2cuda_temp_33));
                }
                else
                {
#line 484 "MatrixModule.cs"
                    csharp2cuda_temp_32 = false;
                }
                if (!(csharp2cuda_temp_32))
                    break;
#line 485 "MatrixModule.cs"
                {
#line 486 "MatrixModule.cs"
                    double csharp2cuda_temp_34;
#line 486 "MatrixModule.cs"
                    if (((opcode) == (0)))
                    {
#line 486 "MatrixModule.cs"
                        double csharp2cuda_temp_35 = (a)[index];
#line 486 "MatrixModule.cs"
                        double csharp2cuda_temp_36 = (b)[index];
#line 486 "MatrixModule.cs"
                        csharp2cuda_temp_34 = __dadd_rn(csharp2cuda_temp_35, csharp2cuda_temp_36);
                    }
                    else
                    {
#line 487 "MatrixModule.cs"
                        double csharp2cuda_temp_37;
#line 487 "MatrixModule.cs"
                        if (((opcode) == (10)))
                        {
#line 487 "MatrixModule.cs"
                            double csharp2cuda_temp_38 = (a)[index];
#line 487 "MatrixModule.cs"
                            double csharp2cuda_temp_39 = (b)[index];
#line 487 "MatrixModule.cs"
                            csharp2cuda_temp_37 = __dmul_rn(csharp2cuda_temp_38, csharp2cuda_temp_39);
                        }
                        else
                        {
#line 488 "MatrixModule.cs"
                            double csharp2cuda_temp_40 = (a)[index];
#line 488 "MatrixModule.cs"
                            double csharp2cuda_temp_41 = (b)[index];
#line 487 "MatrixModule.cs"
                            csharp2cuda_temp_37 = __dsub_rn(csharp2cuda_temp_40, csharp2cuda_temp_41);
                        }
#line 486 "MatrixModule.cs"
                        csharp2cuda_temp_34 = csharp2cuda_temp_37;
                    }
#line 486 "MatrixModule.cs"
                    double value = csharp2cuda_temp_34;
#line 489 "MatrixModule.cs"
#line 489 "MatrixModule.cs"
                    double* csharp2cuda_temp_42 = &((result)[index]);
                    (*(csharp2cuda_temp_42) = value);
#line 490 "MatrixModule.cs"
                    if ((!(isfinite(value))))
                    {
#line 490 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 484 "MatrixModule.cs"
                int* csharp2cuda_temp_29 = &(index);
#line 484 "MatrixModule.cs"
                int csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
                (*(csharp2cuda_temp_29) = csharp2cuda_i32_add(csharp2cuda_temp_30, blockDim.x));
            }
        }
#line 492 "MatrixModule.cs"
        return;
    }
#line 495 "MatrixModule.cs"
    if (((opcode) == (1)))
#line 496 "MatrixModule.cs"
    {
#line 497 "MatrixModule.cs"
#line 497 "MatrixModule.cs"
        int csharp2cuda_temp_43 = (first)->rows;
#line 497 "MatrixModule.cs"
        int csharp2cuda_temp_44 = (first)->columns;
#line 497 "MatrixModule.cs"
        bool csharp2cuda_temp_45 = mathblocks_matrix_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_43, 1), csharp2cuda_temp_44);
        if ((!(csharp2cuda_temp_45)))
        {
#line 498 "MatrixModule.cs"
            return;
        }
#line 499 "MatrixModule.cs"
        if (((thread) == (0)))
#line 500 "MatrixModule.cs"
        {
#line 501 "MatrixModule.cs"
#line 501 "MatrixModule.cs"
            int csharp2cuda_temp_46 = (second)->count;
#line 501 "MatrixModule.cs"
            int csharp2cuda_temp_47 = (first)->columns;
            if (((csharp2cuda_temp_46) != (csharp2cuda_temp_47)))
            {
#line 501 "MatrixModule.cs"
#line 501 "MatrixModule.cs"
                int* csharp2cuda_temp_48 = &((output)->valid);
                (*(csharp2cuda_temp_48) = 0);
            }
        }
#line 503 "MatrixModule.cs"
        __syncthreads();
#line 504 "MatrixModule.cs"
        {
#line 504 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 504 "MatrixModule.cs"
                bool csharp2cuda_temp_51 = (output)->valid;
#line 504 "MatrixModule.cs"
                bool csharp2cuda_temp_52;
#line 504 "MatrixModule.cs"
                if (csharp2cuda_temp_51)
                {
#line 504 "MatrixModule.cs"
                    int csharp2cuda_temp_53 = (output)->count;
#line 504 "MatrixModule.cs"
                    csharp2cuda_temp_52 = ((index) < (csharp2cuda_temp_53));
                }
                else
                {
#line 504 "MatrixModule.cs"
                    csharp2cuda_temp_52 = false;
                }
                if (!(csharp2cuda_temp_52))
                    break;
#line 505 "MatrixModule.cs"
#line 505 "MatrixModule.cs"
                double* csharp2cuda_temp_54 = &((result)[index]);
#line 505 "MatrixModule.cs"
                int csharp2cuda_temp_55 = (first)->count;
#line 505 "MatrixModule.cs"
                double csharp2cuda_temp_56;
#line 505 "MatrixModule.cs"
                if (((index) < (csharp2cuda_temp_55)))
                {
#line 505 "MatrixModule.cs"
                    csharp2cuda_temp_56 = (a)[index];
                }
                else
                {
#line 505 "MatrixModule.cs"
                    int csharp2cuda_temp_57 = (first)->count;
#line 505 "MatrixModule.cs"
                    csharp2cuda_temp_56 = (b)[csharp2cuda_i32_sub(index, csharp2cuda_temp_57)];
                }
                (*(csharp2cuda_temp_54) = csharp2cuda_temp_56);
#line 504 "MatrixModule.cs"
                int* csharp2cuda_temp_49 = &(index);
#line 504 "MatrixModule.cs"
                int csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
                (*(csharp2cuda_temp_49) = csharp2cuda_i32_add(csharp2cuda_temp_50, blockDim.x));
            }
        }
#line 506 "MatrixModule.cs"
        return;
    }
#line 509 "MatrixModule.cs"
#line 509 "MatrixModule.cs"
    bool csharp2cuda_temp_58;
#line 509 "MatrixModule.cs"
    if (!(((opcode) == (2))))
    {
#line 509 "MatrixModule.cs"
        csharp2cuda_temp_58 = ((opcode) == (18));
    }
    else
    {
#line 509 "MatrixModule.cs"
        csharp2cuda_temp_58 = true;
    }
    if (csharp2cuda_temp_58)
#line 510 "MatrixModule.cs"
    {
#line 511 "MatrixModule.cs"
        int csharp2cuda_temp_59;
#line 511 "MatrixModule.cs"
        if (((opcode) == (2)))
        {
#line 511 "MatrixModule.cs"
            csharp2cuda_temp_59 = (first)->columns;
        }
        else
        {
#line 511 "MatrixModule.cs"
            csharp2cuda_temp_59 = (first)->rows;
        }
#line 511 "MatrixModule.cs"
        int count = csharp2cuda_temp_59;
#line 512 "MatrixModule.cs"
#line 512 "MatrixModule.cs"
        bool csharp2cuda_temp_60 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_60)))
        {
#line 513 "MatrixModule.cs"
            return;
        }
#line 514 "MatrixModule.cs"
        __syncthreads();
#line 515 "MatrixModule.cs"
        {
#line 515 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 515 "MatrixModule.cs"
                bool csharp2cuda_temp_63 = (output)->valid;
#line 515 "MatrixModule.cs"
                bool csharp2cuda_temp_64;
#line 515 "MatrixModule.cs"
                if (csharp2cuda_temp_63)
                {
#line 515 "MatrixModule.cs"
                    csharp2cuda_temp_64 = ((index) < (count));
                }
                else
                {
#line 515 "MatrixModule.cs"
                    csharp2cuda_temp_64 = false;
                }
                if (!(csharp2cuda_temp_64))
                    break;
#line 516 "MatrixModule.cs"
                {
#line 517 "MatrixModule.cs"
                    double sum = 0.0;
#line 518 "MatrixModule.cs"
                    if (((opcode) == (2)))
#line 519 "MatrixModule.cs"
                    {
#line 520 "MatrixModule.cs"
                        {
#line 520 "MatrixModule.cs"
                            int row = 0;
                            while (true)
                            {
#line 520 "MatrixModule.cs"
                                int csharp2cuda_temp_66 = (first)->rows;
                                if (!(((row) < (csharp2cuda_temp_66))))
                                    break;
#line 521 "MatrixModule.cs"
#line 521 "MatrixModule.cs"
                                double* csharp2cuda_temp_67 = &(sum);
#line 521 "MatrixModule.cs"
                                double csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 521 "MatrixModule.cs"
                                int csharp2cuda_temp_69 = (first)->columns;
#line 521 "MatrixModule.cs"
                                double csharp2cuda_temp_70 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_69), index)];
                                (*(csharp2cuda_temp_67) = __dadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_70));
#line 520 "MatrixModule.cs"
                                int* csharp2cuda_temp_65 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_65));
                            }
                        }
                    }
                    else
#line 524 "MatrixModule.cs"
                    {
#line 525 "MatrixModule.cs"
                        {
#line 525 "MatrixModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 525 "MatrixModule.cs"
                                int csharp2cuda_temp_72 = (first)->columns;
                                if (!(((column) < (csharp2cuda_temp_72))))
                                    break;
#line 526 "MatrixModule.cs"
#line 526 "MatrixModule.cs"
                                double* csharp2cuda_temp_73 = &(sum);
#line 526 "MatrixModule.cs"
                                double csharp2cuda_temp_74 = *(csharp2cuda_temp_73);
#line 526 "MatrixModule.cs"
                                int csharp2cuda_temp_75 = (first)->columns;
#line 526 "MatrixModule.cs"
                                double csharp2cuda_temp_76 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_75), column)];
                                (*(csharp2cuda_temp_73) = __dadd_rn(csharp2cuda_temp_74, csharp2cuda_temp_76));
#line 525 "MatrixModule.cs"
                                int* csharp2cuda_temp_71 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                            }
                        }
                    }
#line 528 "MatrixModule.cs"
#line 528 "MatrixModule.cs"
                    double* csharp2cuda_temp_77 = &((result)[index]);
                    (*(csharp2cuda_temp_77) = sum);
#line 529 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 529 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 515 "MatrixModule.cs"
                int* csharp2cuda_temp_61 = &(index);
#line 515 "MatrixModule.cs"
                int csharp2cuda_temp_62 = *(csharp2cuda_temp_61);
                (*(csharp2cuda_temp_61) = csharp2cuda_i32_add(csharp2cuda_temp_62, blockDim.x));
            }
        }
#line 531 "MatrixModule.cs"
        return;
    }
#line 534 "MatrixModule.cs"
#line 534 "MatrixModule.cs"
    bool csharp2cuda_temp_78;
#line 534 "MatrixModule.cs"
    if (!(((opcode) == (3))))
    {
#line 534 "MatrixModule.cs"
        csharp2cuda_temp_78 = ((opcode) == (19));
    }
    else
    {
#line 534 "MatrixModule.cs"
        csharp2cuda_temp_78 = true;
    }
    if (csharp2cuda_temp_78)
#line 535 "MatrixModule.cs"
    {
#line 536 "MatrixModule.cs"
        int selected = 0;
#line 537 "MatrixModule.cs"
        double csharp2cuda_temp_79 = (second)->scalar_value;
#line 537 "MatrixModule.cs"
        int* csharp2cuda_temp_80 = &(selected);
#line 537 "MatrixModule.cs"
        bool valid_index = mathblocks_nonnegative_integer(csharp2cuda_temp_79, csharp2cuda_temp_80);
#line 538 "MatrixModule.cs"
        int csharp2cuda_temp_81;
#line 538 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 538 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->columns;
        }
        else
        {
#line 538 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->rows;
        }
#line 538 "MatrixModule.cs"
        int limit = csharp2cuda_temp_81;
#line 539 "MatrixModule.cs"
        int csharp2cuda_temp_82;
#line 539 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 539 "MatrixModule.cs"
            csharp2cuda_temp_82 = (first)->rows;
        }
        else
        {
#line 539 "MatrixModule.cs"
            csharp2cuda_temp_82 = (first)->columns;
        }
#line 539 "MatrixModule.cs"
        int count = csharp2cuda_temp_82;
#line 540 "MatrixModule.cs"
#line 540 "MatrixModule.cs"
        bool csharp2cuda_temp_83 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_83)))
        {
#line 541 "MatrixModule.cs"
            return;
        }
#line 542 "MatrixModule.cs"
        if (((thread) == (0)))
#line 543 "MatrixModule.cs"
        {
#line 544 "MatrixModule.cs"
#line 544 "MatrixModule.cs"
            bool csharp2cuda_temp_84;
#line 544 "MatrixModule.cs"
            if (!((!(valid_index))))
            {
#line 544 "MatrixModule.cs"
                csharp2cuda_temp_84 = ((selected) >= (limit));
            }
            else
            {
#line 544 "MatrixModule.cs"
                csharp2cuda_temp_84 = true;
            }
            if (csharp2cuda_temp_84)
            {
#line 544 "MatrixModule.cs"
#line 544 "MatrixModule.cs"
                int* csharp2cuda_temp_85 = &((output)->valid);
                (*(csharp2cuda_temp_85) = 0);
            }
        }
#line 546 "MatrixModule.cs"
        __syncthreads();
#line 547 "MatrixModule.cs"
        {
#line 547 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 547 "MatrixModule.cs"
                bool csharp2cuda_temp_88 = (output)->valid;
#line 547 "MatrixModule.cs"
                bool csharp2cuda_temp_89;
#line 547 "MatrixModule.cs"
                if (csharp2cuda_temp_88)
                {
#line 547 "MatrixModule.cs"
                    csharp2cuda_temp_89 = ((index) < (count));
                }
                else
                {
#line 547 "MatrixModule.cs"
                    csharp2cuda_temp_89 = false;
                }
                if (!(csharp2cuda_temp_89))
                    break;
#line 548 "MatrixModule.cs"
#line 548 "MatrixModule.cs"
                double* csharp2cuda_temp_90 = &((result)[index]);
#line 548 "MatrixModule.cs"
                double csharp2cuda_temp_91;
#line 548 "MatrixModule.cs"
                if (((opcode) == (3)))
                {
#line 549 "MatrixModule.cs"
                    int csharp2cuda_temp_92 = (first)->columns;
#line 548 "MatrixModule.cs"
                    csharp2cuda_temp_91 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_92), selected)];
                }
                else
                {
#line 550 "MatrixModule.cs"
                    int csharp2cuda_temp_93 = (first)->columns;
#line 548 "MatrixModule.cs"
                    csharp2cuda_temp_91 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(selected, csharp2cuda_temp_93), index)];
                }
                (*(csharp2cuda_temp_90) = csharp2cuda_temp_91);
#line 547 "MatrixModule.cs"
                int* csharp2cuda_temp_86 = &(index);
#line 547 "MatrixModule.cs"
                int csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
                (*(csharp2cuda_temp_86) = csharp2cuda_i32_add(csharp2cuda_temp_87, blockDim.x));
            }
        }
#line 551 "MatrixModule.cs"
        return;
    }
#line 554 "MatrixModule.cs"
    if (((opcode) == (4)))
#line 555 "MatrixModule.cs"
    {
#line 556 "MatrixModule.cs"
#line 556 "MatrixModule.cs"
        int csharp2cuda_temp_94 = (first)->rows;
#line 556 "MatrixModule.cs"
        int csharp2cuda_temp_95 = (first)->columns;
#line 556 "MatrixModule.cs"
        bool csharp2cuda_temp_96 = mathblocks_matrix_shape(output, csharp2cuda_temp_94, csharp2cuda_temp_95);
        if ((!(csharp2cuda_temp_96)))
        {
#line 557 "MatrixModule.cs"
            return;
        }
#line 558 "MatrixModule.cs"
        if (((thread) == (0)))
#line 559 "MatrixModule.cs"
        {
#line 560 "MatrixModule.cs"
#line 560 "MatrixModule.cs"
            bool csharp2cuda_temp_97 = mathblocks_matrix_compatible(first, second);
#line 560 "MatrixModule.cs"
            bool csharp2cuda_temp_98;
#line 560 "MatrixModule.cs"
            if (!((!(csharp2cuda_temp_97))))
            {
#line 560 "MatrixModule.cs"
                int csharp2cuda_temp_99 = (first)->rows;
#line 560 "MatrixModule.cs"
                int csharp2cuda_temp_100 = (first)->columns;
#line 560 "MatrixModule.cs"
                csharp2cuda_temp_98 = ((csharp2cuda_temp_99) != (csharp2cuda_temp_100));
            }
            else
            {
#line 560 "MatrixModule.cs"
                csharp2cuda_temp_98 = true;
            }
            if (csharp2cuda_temp_98)
            {
#line 561 "MatrixModule.cs"
#line 561 "MatrixModule.cs"
                int* csharp2cuda_temp_101 = &((output)->valid);
                (*(csharp2cuda_temp_101) = 0);
            }
        }
#line 563 "MatrixModule.cs"
        __syncthreads();
#line 564 "MatrixModule.cs"
        {
#line 564 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 564 "MatrixModule.cs"
                bool csharp2cuda_temp_104 = (output)->valid;
#line 564 "MatrixModule.cs"
                bool csharp2cuda_temp_105;
#line 564 "MatrixModule.cs"
                if (csharp2cuda_temp_104)
                {
#line 564 "MatrixModule.cs"
                    int csharp2cuda_temp_106 = (output)->count;
#line 564 "MatrixModule.cs"
                    csharp2cuda_temp_105 = ((flat) < (csharp2cuda_temp_106));
                }
                else
                {
#line 564 "MatrixModule.cs"
                    csharp2cuda_temp_105 = false;
                }
                if (!(csharp2cuda_temp_105))
                    break;
#line 565 "MatrixModule.cs"
                {
#line 566 "MatrixModule.cs"
                    int csharp2cuda_temp_107 = (first)->columns;
#line 566 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_107);
#line 567 "MatrixModule.cs"
                    int csharp2cuda_temp_108 = (first)->columns;
#line 567 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_108));
#line 568 "MatrixModule.cs"
                    double left_product = 0.0;
#line 569 "MatrixModule.cs"
                    double right_product = 0.0;
#line 570 "MatrixModule.cs"
                    {
#line 570 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 570 "MatrixModule.cs"
                            int csharp2cuda_temp_110 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_110))))
                                break;
#line 571 "MatrixModule.cs"
                            {
#line 572 "MatrixModule.cs"
#line 572 "MatrixModule.cs"
                                double* csharp2cuda_temp_111 = &(left_product);
#line 572 "MatrixModule.cs"
                                double csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 572 "MatrixModule.cs"
                                int csharp2cuda_temp_113 = (first)->columns;
#line 572 "MatrixModule.cs"
                                double csharp2cuda_temp_114 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_113), inner)];
#line 573 "MatrixModule.cs"
                                int csharp2cuda_temp_115 = (second)->columns;
#line 573 "MatrixModule.cs"
                                double csharp2cuda_temp_116 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_115), column)];
                                (*(csharp2cuda_temp_111) = __dadd_rn(csharp2cuda_temp_112, __dmul_rn(csharp2cuda_temp_114, csharp2cuda_temp_116)));
#line 574 "MatrixModule.cs"
#line 574 "MatrixModule.cs"
                                double* csharp2cuda_temp_117 = &(right_product);
#line 574 "MatrixModule.cs"
                                double csharp2cuda_temp_118 = *(csharp2cuda_temp_117);
#line 574 "MatrixModule.cs"
                                int csharp2cuda_temp_119 = (second)->columns;
#line 574 "MatrixModule.cs"
                                double csharp2cuda_temp_120 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_119), inner)];
#line 575 "MatrixModule.cs"
                                int csharp2cuda_temp_121 = (first)->columns;
#line 575 "MatrixModule.cs"
                                double csharp2cuda_temp_122 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_121), column)];
                                (*(csharp2cuda_temp_117) = __dadd_rn(csharp2cuda_temp_118, __dmul_rn(csharp2cuda_temp_120, csharp2cuda_temp_122)));
                            }
#line 570 "MatrixModule.cs"
                            int* csharp2cuda_temp_109 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                        }
                    }
#line 577 "MatrixModule.cs"
#line 577 "MatrixModule.cs"
                    double* csharp2cuda_temp_123 = &((result)[flat]);
                    (*(csharp2cuda_temp_123) = __dsub_rn(left_product, right_product));
#line 578 "MatrixModule.cs"
#line 578 "MatrixModule.cs"
                    double csharp2cuda_temp_124 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_124))))
                    {
#line 578 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 564 "MatrixModule.cs"
                int* csharp2cuda_temp_102 = &(flat);
#line 564 "MatrixModule.cs"
                int csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
                (*(csharp2cuda_temp_102) = csharp2cuda_i32_add(csharp2cuda_temp_103, blockDim.x));
            }
        }
#line 580 "MatrixModule.cs"
        return;
    }
#line 583 "MatrixModule.cs"
    if (((opcode) == (5)))
#line 584 "MatrixModule.cs"
    {
#line 585 "MatrixModule.cs"
        int size = (first)->count;
#line 586 "MatrixModule.cs"
#line 586 "MatrixModule.cs"
        bool csharp2cuda_temp_125 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_125)))
        {
#line 587 "MatrixModule.cs"
            return;
        }
#line 588 "MatrixModule.cs"
        if (((thread) == (0)))
#line 589 "MatrixModule.cs"
        {
#line 590 "MatrixModule.cs"
            if (((size) <= (0)))
            {
#line 590 "MatrixModule.cs"
#line 590 "MatrixModule.cs"
                int* csharp2cuda_temp_126 = &((output)->valid);
                (*(csharp2cuda_temp_126) = 0);
            }
        }
#line 592 "MatrixModule.cs"
        __syncthreads();
#line 593 "MatrixModule.cs"
        {
#line 593 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 593 "MatrixModule.cs"
                bool csharp2cuda_temp_129 = (output)->valid;
#line 593 "MatrixModule.cs"
                bool csharp2cuda_temp_130;
#line 593 "MatrixModule.cs"
                if (csharp2cuda_temp_129)
                {
#line 593 "MatrixModule.cs"
                    csharp2cuda_temp_130 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 593 "MatrixModule.cs"
                    csharp2cuda_temp_130 = false;
                }
                if (!(csharp2cuda_temp_130))
                    break;
#line 594 "MatrixModule.cs"
                {
#line 595 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 596 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 597 "MatrixModule.cs"
#line 597 "MatrixModule.cs"
                    double* csharp2cuda_temp_131 = &((result)[flat]);
#line 597 "MatrixModule.cs"
                    double csharp2cuda_temp_132;
#line 597 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 597 "MatrixModule.cs"
                        csharp2cuda_temp_132 = (a)[row];
                    }
                    else
                    {
#line 597 "MatrixModule.cs"
                        csharp2cuda_temp_132 = 0.0;
                    }
                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_132);
                }
#line 593 "MatrixModule.cs"
                int* csharp2cuda_temp_127 = &(flat);
#line 593 "MatrixModule.cs"
                int csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
                (*(csharp2cuda_temp_127) = csharp2cuda_i32_add(csharp2cuda_temp_128, blockDim.x));
            }
        }
#line 599 "MatrixModule.cs"
        return;
    }
#line 602 "MatrixModule.cs"
    if (((opcode) == (6)))
#line 603 "MatrixModule.cs"
    {
#line 604 "MatrixModule.cs"
        int csharp2cuda_temp_133 = (first)->rows;
#line 604 "MatrixModule.cs"
        int csharp2cuda_temp_134 = (first)->columns;
#line 604 "MatrixModule.cs"
        int csharp2cuda_temp_135;
#line 604 "MatrixModule.cs"
        if (((csharp2cuda_temp_133) < (csharp2cuda_temp_134)))
        {
#line 604 "MatrixModule.cs"
            csharp2cuda_temp_135 = (first)->rows;
        }
        else
        {
#line 604 "MatrixModule.cs"
            csharp2cuda_temp_135 = (first)->columns;
        }
#line 604 "MatrixModule.cs"
        int count = csharp2cuda_temp_135;
#line 605 "MatrixModule.cs"
#line 605 "MatrixModule.cs"
        bool csharp2cuda_temp_136 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_136)))
        {
#line 606 "MatrixModule.cs"
            return;
        }
#line 607 "MatrixModule.cs"
        __syncthreads();
#line 608 "MatrixModule.cs"
        {
#line 608 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 608 "MatrixModule.cs"
                bool csharp2cuda_temp_139 = (output)->valid;
#line 608 "MatrixModule.cs"
                bool csharp2cuda_temp_140;
#line 608 "MatrixModule.cs"
                if (csharp2cuda_temp_139)
                {
#line 608 "MatrixModule.cs"
                    csharp2cuda_temp_140 = ((index) < (count));
                }
                else
                {
#line 608 "MatrixModule.cs"
                    csharp2cuda_temp_140 = false;
                }
                if (!(csharp2cuda_temp_140))
                    break;
#line 609 "MatrixModule.cs"
#line 609 "MatrixModule.cs"
                double* csharp2cuda_temp_141 = &((result)[index]);
#line 609 "MatrixModule.cs"
                int csharp2cuda_temp_142 = (first)->columns;
#line 609 "MatrixModule.cs"
                double csharp2cuda_temp_143 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_142), index)];
                (*(csharp2cuda_temp_141) = csharp2cuda_temp_143);
#line 608 "MatrixModule.cs"
                int* csharp2cuda_temp_137 = &(index);
#line 608 "MatrixModule.cs"
                int csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
                (*(csharp2cuda_temp_137) = csharp2cuda_i32_add(csharp2cuda_temp_138, blockDim.x));
            }
        }
#line 610 "MatrixModule.cs"
        return;
    }
#line 613 "MatrixModule.cs"
    if (((opcode) == (7)))
#line 614 "MatrixModule.cs"
    {
#line 615 "MatrixModule.cs"
#line 615 "MatrixModule.cs"
        int csharp2cuda_temp_144 = (first)->count;
#line 615 "MatrixModule.cs"
        bool csharp2cuda_temp_145 = mathblocks_set_vector_shape(output, csharp2cuda_temp_144);
        if ((!(csharp2cuda_temp_145)))
        {
#line 616 "MatrixModule.cs"
            return;
        }
#line 617 "MatrixModule.cs"
        __syncthreads();
#line 618 "MatrixModule.cs"
        {
#line 618 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 618 "MatrixModule.cs"
                bool csharp2cuda_temp_148 = (output)->valid;
#line 618 "MatrixModule.cs"
                bool csharp2cuda_temp_149;
#line 618 "MatrixModule.cs"
                if (csharp2cuda_temp_148)
                {
#line 618 "MatrixModule.cs"
                    int csharp2cuda_temp_150 = (first)->count;
#line 618 "MatrixModule.cs"
                    csharp2cuda_temp_149 = ((index) < (csharp2cuda_temp_150));
                }
                else
                {
#line 618 "MatrixModule.cs"
                    csharp2cuda_temp_149 = false;
                }
                if (!(csharp2cuda_temp_149))
                    break;
#line 619 "MatrixModule.cs"
#line 619 "MatrixModule.cs"
                double* csharp2cuda_temp_151 = &((result)[index]);
#line 619 "MatrixModule.cs"
                double csharp2cuda_temp_152 = (a)[index];
                (*(csharp2cuda_temp_151) = csharp2cuda_temp_152);
#line 618 "MatrixModule.cs"
                int* csharp2cuda_temp_146 = &(index);
#line 618 "MatrixModule.cs"
                int csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
                (*(csharp2cuda_temp_146) = csharp2cuda_i32_add(csharp2cuda_temp_147, blockDim.x));
            }
        }
#line 620 "MatrixModule.cs"
        return;
    }
#line 623 "MatrixModule.cs"
    if (((opcode) == (8)))
#line 624 "MatrixModule.cs"
    {
#line 625 "MatrixModule.cs"
        if (((thread) == (0)))
#line 626 "MatrixModule.cs"
        {
#line 627 "MatrixModule.cs"
#line 627 "MatrixModule.cs"
            double* csharp2cuda_temp_153 = &((output)->scalar_value);
#line 628 "MatrixModule.cs"
            int csharp2cuda_temp_154 = (first)->count;
            (*(csharp2cuda_temp_153) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_154)));
#line 629 "MatrixModule.cs"
#line 629 "MatrixModule.cs"
            double csharp2cuda_temp_155 = (output)->scalar_value;
            if ((!(isfinite(csharp2cuda_temp_155))))
            {
#line 629 "MatrixModule.cs"
#line 629 "MatrixModule.cs"
                int* csharp2cuda_temp_156 = &((output)->valid);
                (*(csharp2cuda_temp_156) = 0);
            }
        }
#line 631 "MatrixModule.cs"
        return;
    }
#line 634 "MatrixModule.cs"
    if (((opcode) == (9)))
#line 635 "MatrixModule.cs"
    {
#line 636 "MatrixModule.cs"
        int size = (first)->columns;
#line 637 "MatrixModule.cs"
#line 637 "MatrixModule.cs"
        bool csharp2cuda_temp_157 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_157)))
        {
#line 638 "MatrixModule.cs"
            return;
        }
#line 639 "MatrixModule.cs"
        __syncthreads();
#line 640 "MatrixModule.cs"
        {
#line 640 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 640 "MatrixModule.cs"
                bool csharp2cuda_temp_160 = (output)->valid;
#line 640 "MatrixModule.cs"
                bool csharp2cuda_temp_161;
#line 640 "MatrixModule.cs"
                if (csharp2cuda_temp_160)
                {
#line 640 "MatrixModule.cs"
                    csharp2cuda_temp_161 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 640 "MatrixModule.cs"
                    csharp2cuda_temp_161 = false;
                }
                if (!(csharp2cuda_temp_161))
                    break;
#line 641 "MatrixModule.cs"
                {
#line 642 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 643 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 644 "MatrixModule.cs"
                    double sum = 0.0;
#line 645 "MatrixModule.cs"
                    {
#line 645 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 645 "MatrixModule.cs"
                            int csharp2cuda_temp_163 = (first)->rows;
                            if (!(((inner) < (csharp2cuda_temp_163))))
                                break;
#line 646 "MatrixModule.cs"
#line 646 "MatrixModule.cs"
                            double* csharp2cuda_temp_164 = &(sum);
#line 646 "MatrixModule.cs"
                            double csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
#line 646 "MatrixModule.cs"
                            int csharp2cuda_temp_166 = (first)->columns;
#line 646 "MatrixModule.cs"
                            double csharp2cuda_temp_167 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_166), row)];
#line 646 "MatrixModule.cs"
                            int csharp2cuda_temp_168 = (first)->columns;
#line 646 "MatrixModule.cs"
                            double csharp2cuda_temp_169 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_168), column)];
                            (*(csharp2cuda_temp_164) = __dadd_rn(csharp2cuda_temp_165, __dmul_rn(csharp2cuda_temp_167, csharp2cuda_temp_169)));
#line 645 "MatrixModule.cs"
                            int* csharp2cuda_temp_162 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_162));
                        }
                    }
#line 647 "MatrixModule.cs"
#line 647 "MatrixModule.cs"
                    double* csharp2cuda_temp_170 = &((result)[flat]);
                    (*(csharp2cuda_temp_170) = sum);
#line 648 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 648 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 640 "MatrixModule.cs"
                int* csharp2cuda_temp_158 = &(flat);
#line 640 "MatrixModule.cs"
                int csharp2cuda_temp_159 = *(csharp2cuda_temp_158);
                (*(csharp2cuda_temp_158) = csharp2cuda_i32_add(csharp2cuda_temp_159, blockDim.x));
            }
        }
#line 650 "MatrixModule.cs"
        return;
    }
#line 653 "MatrixModule.cs"
#line 653 "MatrixModule.cs"
    bool csharp2cuda_temp_171;
#line 653 "MatrixModule.cs"
    if (!(((opcode) == (11))))
    {
#line 653 "MatrixModule.cs"
        csharp2cuda_temp_171 = ((opcode) == (23));
    }
    else
    {
#line 653 "MatrixModule.cs"
        csharp2cuda_temp_171 = true;
    }
    if (csharp2cuda_temp_171)
#line 654 "MatrixModule.cs"
    {
#line 655 "MatrixModule.cs"
#line 655 "MatrixModule.cs"
        int csharp2cuda_temp_172 = (first)->count;
#line 655 "MatrixModule.cs"
        int csharp2cuda_temp_173 = (second)->count;
#line 655 "MatrixModule.cs"
        bool csharp2cuda_temp_174 = mathblocks_matrix_shape(output, csharp2cuda_temp_172, csharp2cuda_temp_173);
        if ((!(csharp2cuda_temp_174)))
        {
#line 656 "MatrixModule.cs"
            return;
        }
#line 657 "MatrixModule.cs"
        if (((thread) == (0)))
#line 658 "MatrixModule.cs"
        {
#line 659 "MatrixModule.cs"
#line 659 "MatrixModule.cs"
            int csharp2cuda_temp_175 = (first)->count;
#line 659 "MatrixModule.cs"
            bool csharp2cuda_temp_176;
#line 659 "MatrixModule.cs"
            if (!(((csharp2cuda_temp_175) <= (0))))
            {
#line 659 "MatrixModule.cs"
                int csharp2cuda_temp_177 = (second)->count;
#line 659 "MatrixModule.cs"
                csharp2cuda_temp_176 = ((csharp2cuda_temp_177) <= (0));
            }
            else
            {
#line 659 "MatrixModule.cs"
                csharp2cuda_temp_176 = true;
            }
#line 659 "MatrixModule.cs"
            bool csharp2cuda_temp_178;
#line 659 "MatrixModule.cs"
            if (!(csharp2cuda_temp_176))
            {
#line 660 "MatrixModule.cs"
                bool csharp2cuda_temp_179;
#line 660 "MatrixModule.cs"
                if (((opcode) == (11)))
                {
#line 660 "MatrixModule.cs"
                    int csharp2cuda_temp_180 = (first)->count;
#line 660 "MatrixModule.cs"
                    double csharp2cuda_temp_181 = (a)[csharp2cuda_i32_sub(csharp2cuda_temp_180, 1)];
#line 660 "MatrixModule.cs"
                    double csharp2cuda_temp_182 = (b)[0];
#line 660 "MatrixModule.cs"
                    csharp2cuda_temp_179 = ((csharp2cuda_temp_181) != (csharp2cuda_temp_182));
                }
                else
                {
#line 660 "MatrixModule.cs"
                    double csharp2cuda_temp_183 = (a)[0];
#line 660 "MatrixModule.cs"
                    double csharp2cuda_temp_184 = (b)[0];
#line 660 "MatrixModule.cs"
                    csharp2cuda_temp_179 = ((csharp2cuda_temp_183) != (csharp2cuda_temp_184));
                }
#line 659 "MatrixModule.cs"
                csharp2cuda_temp_178 = csharp2cuda_temp_179;
            }
            else
            {
#line 659 "MatrixModule.cs"
                csharp2cuda_temp_178 = true;
            }
            if (csharp2cuda_temp_178)
#line 661 "MatrixModule.cs"
            {
#line 662 "MatrixModule.cs"
#line 662 "MatrixModule.cs"
                int* csharp2cuda_temp_185 = &((output)->valid);
                (*(csharp2cuda_temp_185) = 0);
            }
        }
#line 665 "MatrixModule.cs"
        __syncthreads();
#line 666 "MatrixModule.cs"
        {
#line 666 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 666 "MatrixModule.cs"
                bool csharp2cuda_temp_188 = (output)->valid;
#line 666 "MatrixModule.cs"
                bool csharp2cuda_temp_189;
#line 666 "MatrixModule.cs"
                if (csharp2cuda_temp_188)
                {
#line 666 "MatrixModule.cs"
                    int csharp2cuda_temp_190 = (output)->count;
#line 666 "MatrixModule.cs"
                    csharp2cuda_temp_189 = ((flat) < (csharp2cuda_temp_190));
                }
                else
                {
#line 666 "MatrixModule.cs"
                    csharp2cuda_temp_189 = false;
                }
                if (!(csharp2cuda_temp_189))
                    break;
#line 667 "MatrixModule.cs"
                {
#line 668 "MatrixModule.cs"
                    int csharp2cuda_temp_191 = (second)->count;
#line 668 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_191);
#line 669 "MatrixModule.cs"
                    int csharp2cuda_temp_192 = (second)->count;
#line 669 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_192));
#line 670 "MatrixModule.cs"
                    if (((opcode) == (23)))
#line 671 "MatrixModule.cs"
                    {
#line 672 "MatrixModule.cs"
#line 672 "MatrixModule.cs"
                        double* csharp2cuda_temp_193 = &((result)[flat]);
#line 672 "MatrixModule.cs"
                        double csharp2cuda_temp_194;
#line 672 "MatrixModule.cs"
                        if (((column) >= (row)))
                        {
#line 672 "MatrixModule.cs"
                            csharp2cuda_temp_194 = (b)[csharp2cuda_i32_sub(column, row)];
                        }
                        else
                        {
#line 672 "MatrixModule.cs"
                            csharp2cuda_temp_194 = (a)[csharp2cuda_i32_sub(row, column)];
                        }
                        (*(csharp2cuda_temp_193) = csharp2cuda_temp_194);
                    }
                    else
#line 675 "MatrixModule.cs"
                    {
#line 676 "MatrixModule.cs"
                        int index = csharp2cuda_i32_add(row, column);
#line 677 "MatrixModule.cs"
#line 677 "MatrixModule.cs"
                        double* csharp2cuda_temp_195 = &((result)[flat]);
#line 677 "MatrixModule.cs"
                        int csharp2cuda_temp_196 = (first)->count;
#line 677 "MatrixModule.cs"
                        double csharp2cuda_temp_197;
#line 677 "MatrixModule.cs"
                        if (((index) < (csharp2cuda_temp_196)))
                        {
#line 677 "MatrixModule.cs"
                            csharp2cuda_temp_197 = (a)[index];
                        }
                        else
                        {
#line 677 "MatrixModule.cs"
                            int csharp2cuda_temp_198 = (first)->count;
#line 677 "MatrixModule.cs"
                            csharp2cuda_temp_197 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, csharp2cuda_temp_198), 1)];
                        }
                        (*(csharp2cuda_temp_195) = csharp2cuda_temp_197);
                    }
                }
#line 666 "MatrixModule.cs"
                int* csharp2cuda_temp_186 = &(flat);
#line 666 "MatrixModule.cs"
                int csharp2cuda_temp_187 = *(csharp2cuda_temp_186);
                (*(csharp2cuda_temp_186) = csharp2cuda_i32_add(csharp2cuda_temp_187, blockDim.x));
            }
        }
#line 680 "MatrixModule.cs"
        return;
    }
#line 683 "MatrixModule.cs"
    if (((opcode) == (12)))
#line 684 "MatrixModule.cs"
    {
#line 685 "MatrixModule.cs"
        int size = 0;
#line 686 "MatrixModule.cs"
        double csharp2cuda_temp_199 = (first)->scalar_value;
#line 686 "MatrixModule.cs"
        int* csharp2cuda_temp_200 = &(size);
#line 686 "MatrixModule.cs"
        bool valid_size = mathblocks_nonnegative_integer(csharp2cuda_temp_199, csharp2cuda_temp_200);
#line 687 "MatrixModule.cs"
#line 687 "MatrixModule.cs"
        bool csharp2cuda_temp_201 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_201)))
        {
#line 688 "MatrixModule.cs"
            return;
        }
#line 689 "MatrixModule.cs"
        if (((thread) == (0)))
#line 690 "MatrixModule.cs"
        {
#line 691 "MatrixModule.cs"
#line 691 "MatrixModule.cs"
            bool csharp2cuda_temp_202;
#line 691 "MatrixModule.cs"
            if (!((!(valid_size))))
            {
#line 691 "MatrixModule.cs"
                csharp2cuda_temp_202 = ((size) <= (0));
            }
            else
            {
#line 691 "MatrixModule.cs"
                csharp2cuda_temp_202 = true;
            }
#line 691 "MatrixModule.cs"
            bool csharp2cuda_temp_203;
#line 691 "MatrixModule.cs"
            if (!(csharp2cuda_temp_202))
            {
#line 691 "MatrixModule.cs"
                csharp2cuda_temp_203 = ((size) > (4096));
            }
            else
            {
#line 691 "MatrixModule.cs"
                csharp2cuda_temp_203 = true;
            }
            if (csharp2cuda_temp_203)
            {
#line 691 "MatrixModule.cs"
#line 691 "MatrixModule.cs"
                int* csharp2cuda_temp_204 = &((output)->valid);
                (*(csharp2cuda_temp_204) = 0);
            }
        }
#line 693 "MatrixModule.cs"
        __syncthreads();
#line 694 "MatrixModule.cs"
        {
#line 694 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 694 "MatrixModule.cs"
                bool csharp2cuda_temp_207 = (output)->valid;
#line 694 "MatrixModule.cs"
                bool csharp2cuda_temp_208;
#line 694 "MatrixModule.cs"
                if (csharp2cuda_temp_207)
                {
#line 694 "MatrixModule.cs"
                    csharp2cuda_temp_208 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 694 "MatrixModule.cs"
                    csharp2cuda_temp_208 = false;
                }
                if (!(csharp2cuda_temp_208))
                    break;
#line 695 "MatrixModule.cs"
                {
#line 696 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 697 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 698 "MatrixModule.cs"
#line 698 "MatrixModule.cs"
                    double* csharp2cuda_temp_209 = &((result)[flat]);
#line 698 "MatrixModule.cs"
                    double csharp2cuda_temp_210;
#line 698 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 698 "MatrixModule.cs"
                        csharp2cuda_temp_210 = 1.0;
                    }
                    else
                    {
#line 698 "MatrixModule.cs"
                        csharp2cuda_temp_210 = 0.0;
                    }
                    (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
                }
#line 694 "MatrixModule.cs"
                int* csharp2cuda_temp_205 = &(flat);
#line 694 "MatrixModule.cs"
                int csharp2cuda_temp_206 = *(csharp2cuda_temp_205);
                (*(csharp2cuda_temp_205) = csharp2cuda_i32_add(csharp2cuda_temp_206, blockDim.x));
            }
        }
#line 700 "MatrixModule.cs"
        return;
    }
#line 703 "MatrixModule.cs"
    if (((opcode) == (13)))
#line 704 "MatrixModule.cs"
    {
#line 706 "MatrixModule.cs"
        int csharp2cuda_temp_211 = (first)->rows;
#line 706 "MatrixModule.cs"
        int csharp2cuda_temp_212 = (second)->rows;
#line 706 "MatrixModule.cs"
        long long tall = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_211)), ((long long)(csharp2cuda_temp_212)));
#line 707 "MatrixModule.cs"
        int csharp2cuda_temp_213 = (first)->columns;
#line 707 "MatrixModule.cs"
        int csharp2cuda_temp_214 = (second)->columns;
#line 707 "MatrixModule.cs"
        long long wide = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_213)), ((long long)(csharp2cuda_temp_214)));
#line 708 "MatrixModule.cs"
#line 708 "MatrixModule.cs"
        bool csharp2cuda_temp_215;
#line 708 "MatrixModule.cs"
        if (!(((tall) > (2147483647LL))))
        {
#line 708 "MatrixModule.cs"
            csharp2cuda_temp_215 = ((wide) > (2147483647LL));
        }
        else
        {
#line 708 "MatrixModule.cs"
            csharp2cuda_temp_215 = true;
        }
        if (csharp2cuda_temp_215)
#line 709 "MatrixModule.cs"
        {
#line 710 "MatrixModule.cs"
            if (((thread) == (0)))
#line 711 "MatrixModule.cs"
            {
#line 712 "MatrixModule.cs"
#line 712 "MatrixModule.cs"
                int* csharp2cuda_temp_216 = &((output)->count);
                (*(csharp2cuda_temp_216) = csharp2cuda_i32_neg(1));
#line 713 "MatrixModule.cs"
#line 713 "MatrixModule.cs"
                int* csharp2cuda_temp_217 = &((output)->valid);
                (*(csharp2cuda_temp_217) = 0);
            }
#line 715 "MatrixModule.cs"
            return;
        }
#line 717 "MatrixModule.cs"
        int rows = csharp2cuda_i32_from_bits(tall);
#line 718 "MatrixModule.cs"
        int columns = csharp2cuda_i32_from_bits(wide);
#line 719 "MatrixModule.cs"
#line 719 "MatrixModule.cs"
        bool csharp2cuda_temp_218 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_218)))
        {
#line 720 "MatrixModule.cs"
            return;
        }
#line 721 "MatrixModule.cs"
        __syncthreads();
#line 722 "MatrixModule.cs"
        {
#line 722 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 722 "MatrixModule.cs"
                bool csharp2cuda_temp_221 = (output)->valid;
#line 722 "MatrixModule.cs"
                bool csharp2cuda_temp_222;
#line 722 "MatrixModule.cs"
                if (csharp2cuda_temp_221)
                {
#line 722 "MatrixModule.cs"
                    csharp2cuda_temp_222 = ((flat) < (csharp2cuda_i32_mul(rows, columns)));
                }
                else
                {
#line 722 "MatrixModule.cs"
                    csharp2cuda_temp_222 = false;
                }
                if (!(csharp2cuda_temp_222))
                    break;
#line 723 "MatrixModule.cs"
                {
#line 724 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, columns);
#line 725 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, columns));
#line 726 "MatrixModule.cs"
                    int csharp2cuda_temp_223 = (second)->rows;
#line 726 "MatrixModule.cs"
                    int left_row = csharp2cuda_i32_div(row, csharp2cuda_temp_223);
#line 727 "MatrixModule.cs"
                    int csharp2cuda_temp_224 = (second)->rows;
#line 727 "MatrixModule.cs"
                    int right_row = csharp2cuda_i32_sub(row, csharp2cuda_i32_mul(left_row, csharp2cuda_temp_224));
#line 728 "MatrixModule.cs"
                    int csharp2cuda_temp_225 = (second)->columns;
#line 728 "MatrixModule.cs"
                    int left_column = csharp2cuda_i32_div(column, csharp2cuda_temp_225);
#line 729 "MatrixModule.cs"
                    int csharp2cuda_temp_226 = (second)->columns;
#line 729 "MatrixModule.cs"
                    int right_column = csharp2cuda_i32_sub(column, csharp2cuda_i32_mul(left_column, csharp2cuda_temp_226));
#line 730 "MatrixModule.cs"
#line 730 "MatrixModule.cs"
                    double* csharp2cuda_temp_227 = &((result)[flat]);
#line 730 "MatrixModule.cs"
                    int csharp2cuda_temp_228 = (first)->columns;
#line 730 "MatrixModule.cs"
                    double csharp2cuda_temp_229 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_row, csharp2cuda_temp_228), left_column)];
#line 731 "MatrixModule.cs"
                    int csharp2cuda_temp_230 = (second)->columns;
#line 731 "MatrixModule.cs"
                    double csharp2cuda_temp_231 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right_row, csharp2cuda_temp_230), right_column)];
                    (*(csharp2cuda_temp_227) = __dmul_rn(csharp2cuda_temp_229, csharp2cuda_temp_231));
#line 732 "MatrixModule.cs"
#line 732 "MatrixModule.cs"
                    double csharp2cuda_temp_232 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_232))))
                    {
#line 732 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 722 "MatrixModule.cs"
                int* csharp2cuda_temp_219 = &(flat);
#line 722 "MatrixModule.cs"
                int csharp2cuda_temp_220 = *(csharp2cuda_temp_219);
                (*(csharp2cuda_temp_219) = csharp2cuda_i32_add(csharp2cuda_temp_220, blockDim.x));
            }
        }
#line 734 "MatrixModule.cs"
        return;
    }
#line 737 "MatrixModule.cs"
    if (((opcode) == (14)))
#line 738 "MatrixModule.cs"
    {
#line 739 "MatrixModule.cs"
#line 739 "MatrixModule.cs"
        int csharp2cuda_temp_233 = (first)->rows;
#line 739 "MatrixModule.cs"
        bool csharp2cuda_temp_234 = mathblocks_set_vector_shape(output, csharp2cuda_temp_233);
        if ((!(csharp2cuda_temp_234)))
        {
#line 740 "MatrixModule.cs"
            return;
        }
#line 741 "MatrixModule.cs"
        if (((thread) == (0)))
#line 742 "MatrixModule.cs"
        {
#line 743 "MatrixModule.cs"
#line 743 "MatrixModule.cs"
            int csharp2cuda_temp_235 = (first)->columns;
#line 743 "MatrixModule.cs"
            int csharp2cuda_temp_236 = (second)->count;
            if (((csharp2cuda_temp_235) != (csharp2cuda_temp_236)))
            {
#line 743 "MatrixModule.cs"
#line 743 "MatrixModule.cs"
                int* csharp2cuda_temp_237 = &((output)->valid);
                (*(csharp2cuda_temp_237) = 0);
            }
        }
#line 745 "MatrixModule.cs"
        __syncthreads();
#line 746 "MatrixModule.cs"
        {
#line 746 "MatrixModule.cs"
            int row = thread;
            while (true)
            {
#line 746 "MatrixModule.cs"
                bool csharp2cuda_temp_240 = (output)->valid;
#line 746 "MatrixModule.cs"
                bool csharp2cuda_temp_241;
#line 746 "MatrixModule.cs"
                if (csharp2cuda_temp_240)
                {
#line 746 "MatrixModule.cs"
                    int csharp2cuda_temp_242 = (first)->rows;
#line 746 "MatrixModule.cs"
                    csharp2cuda_temp_241 = ((row) < (csharp2cuda_temp_242));
                }
                else
                {
#line 746 "MatrixModule.cs"
                    csharp2cuda_temp_241 = false;
                }
                if (!(csharp2cuda_temp_241))
                    break;
#line 747 "MatrixModule.cs"
                {
#line 748 "MatrixModule.cs"
                    double sum = 0.0;
#line 749 "MatrixModule.cs"
                    {
#line 749 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 749 "MatrixModule.cs"
                            int csharp2cuda_temp_244 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_244))))
                                break;
#line 750 "MatrixModule.cs"
#line 750 "MatrixModule.cs"
                            double* csharp2cuda_temp_245 = &(sum);
#line 750 "MatrixModule.cs"
                            double csharp2cuda_temp_246 = *(csharp2cuda_temp_245);
#line 750 "MatrixModule.cs"
                            int csharp2cuda_temp_247 = (first)->columns;
#line 750 "MatrixModule.cs"
                            double csharp2cuda_temp_248 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_247), column)];
#line 750 "MatrixModule.cs"
                            double csharp2cuda_temp_249 = (b)[column];
                            (*(csharp2cuda_temp_245) = __dadd_rn(csharp2cuda_temp_246, __dmul_rn(csharp2cuda_temp_248, csharp2cuda_temp_249)));
#line 749 "MatrixModule.cs"
                            int* csharp2cuda_temp_243 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_243));
                        }
                    }
#line 751 "MatrixModule.cs"
#line 751 "MatrixModule.cs"
                    double* csharp2cuda_temp_250 = &((result)[row]);
                    (*(csharp2cuda_temp_250) = sum);
#line 752 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 752 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 746 "MatrixModule.cs"
                int* csharp2cuda_temp_238 = &(row);
#line 746 "MatrixModule.cs"
                int csharp2cuda_temp_239 = *(csharp2cuda_temp_238);
                (*(csharp2cuda_temp_238) = csharp2cuda_i32_add(csharp2cuda_temp_239, blockDim.x));
            }
        }
#line 754 "MatrixModule.cs"
        return;
    }
#line 757 "MatrixModule.cs"
    if (((opcode) == (15)))
#line 758 "MatrixModule.cs"
    {
#line 759 "MatrixModule.cs"
#line 759 "MatrixModule.cs"
        int csharp2cuda_temp_251 = (first)->rows;
#line 759 "MatrixModule.cs"
        int csharp2cuda_temp_252 = (second)->columns;
#line 759 "MatrixModule.cs"
        bool csharp2cuda_temp_253 = mathblocks_matrix_shape(output, csharp2cuda_temp_251, csharp2cuda_temp_252);
        if ((!(csharp2cuda_temp_253)))
        {
#line 760 "MatrixModule.cs"
            return;
        }
#line 761 "MatrixModule.cs"
        if (((thread) == (0)))
#line 762 "MatrixModule.cs"
        {
#line 763 "MatrixModule.cs"
#line 763 "MatrixModule.cs"
            int csharp2cuda_temp_254 = (first)->columns;
#line 763 "MatrixModule.cs"
            int csharp2cuda_temp_255 = (second)->rows;
            if (((csharp2cuda_temp_254) != (csharp2cuda_temp_255)))
            {
#line 763 "MatrixModule.cs"
#line 763 "MatrixModule.cs"
                int* csharp2cuda_temp_256 = &((output)->valid);
                (*(csharp2cuda_temp_256) = 0);
            }
        }
#line 765 "MatrixModule.cs"
        __syncthreads();
#line 766 "MatrixModule.cs"
        {
#line 766 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 766 "MatrixModule.cs"
                bool csharp2cuda_temp_259 = (output)->valid;
#line 766 "MatrixModule.cs"
                bool csharp2cuda_temp_260;
#line 766 "MatrixModule.cs"
                if (csharp2cuda_temp_259)
                {
#line 766 "MatrixModule.cs"
                    int csharp2cuda_temp_261 = (output)->count;
#line 766 "MatrixModule.cs"
                    csharp2cuda_temp_260 = ((flat) < (csharp2cuda_temp_261));
                }
                else
                {
#line 766 "MatrixModule.cs"
                    csharp2cuda_temp_260 = false;
                }
                if (!(csharp2cuda_temp_260))
                    break;
#line 767 "MatrixModule.cs"
                {
#line 768 "MatrixModule.cs"
                    int csharp2cuda_temp_262 = (second)->columns;
#line 768 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_262);
#line 769 "MatrixModule.cs"
                    int csharp2cuda_temp_263 = (second)->columns;
#line 769 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_263));
#line 770 "MatrixModule.cs"
                    double sum = 0.0;
#line 771 "MatrixModule.cs"
                    {
#line 771 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 771 "MatrixModule.cs"
                            int csharp2cuda_temp_265 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_265))))
                                break;
#line 772 "MatrixModule.cs"
#line 772 "MatrixModule.cs"
                            double* csharp2cuda_temp_266 = &(sum);
#line 772 "MatrixModule.cs"
                            double csharp2cuda_temp_267 = *(csharp2cuda_temp_266);
#line 772 "MatrixModule.cs"
                            int csharp2cuda_temp_268 = (first)->columns;
#line 772 "MatrixModule.cs"
                            double csharp2cuda_temp_269 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_268), inner)];
#line 772 "MatrixModule.cs"
                            int csharp2cuda_temp_270 = (second)->columns;
#line 772 "MatrixModule.cs"
                            double csharp2cuda_temp_271 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_270), column)];
                            (*(csharp2cuda_temp_266) = __dadd_rn(csharp2cuda_temp_267, __dmul_rn(csharp2cuda_temp_269, csharp2cuda_temp_271)));
#line 771 "MatrixModule.cs"
                            int* csharp2cuda_temp_264 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_264));
                        }
                    }
#line 773 "MatrixModule.cs"
#line 773 "MatrixModule.cs"
                    double* csharp2cuda_temp_272 = &((result)[flat]);
                    (*(csharp2cuda_temp_272) = sum);
#line 774 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 774 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 766 "MatrixModule.cs"
                int* csharp2cuda_temp_257 = &(flat);
#line 766 "MatrixModule.cs"
                int csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
                (*(csharp2cuda_temp_257) = csharp2cuda_i32_add(csharp2cuda_temp_258, blockDim.x));
            }
        }
#line 776 "MatrixModule.cs"
        return;
    }
#line 779 "MatrixModule.cs"
    if (((opcode) == (16)))
#line 780 "MatrixModule.cs"
    {
#line 781 "MatrixModule.cs"
#line 781 "MatrixModule.cs"
        int csharp2cuda_temp_273 = (first)->count;
#line 781 "MatrixModule.cs"
        int csharp2cuda_temp_274 = (second)->count;
#line 781 "MatrixModule.cs"
        bool csharp2cuda_temp_275 = mathblocks_matrix_shape(output, csharp2cuda_temp_273, csharp2cuda_temp_274);
        if ((!(csharp2cuda_temp_275)))
        {
#line 782 "MatrixModule.cs"
            return;
        }
#line 783 "MatrixModule.cs"
        __syncthreads();
#line 784 "MatrixModule.cs"
        {
#line 784 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 784 "MatrixModule.cs"
                bool csharp2cuda_temp_278 = (output)->valid;
#line 784 "MatrixModule.cs"
                bool csharp2cuda_temp_279;
#line 784 "MatrixModule.cs"
                if (csharp2cuda_temp_278)
                {
#line 784 "MatrixModule.cs"
                    int csharp2cuda_temp_280 = (output)->count;
#line 784 "MatrixModule.cs"
                    csharp2cuda_temp_279 = ((flat) < (csharp2cuda_temp_280));
                }
                else
                {
#line 784 "MatrixModule.cs"
                    csharp2cuda_temp_279 = false;
                }
                if (!(csharp2cuda_temp_279))
                    break;
#line 785 "MatrixModule.cs"
                {
#line 786 "MatrixModule.cs"
                    int csharp2cuda_temp_281 = (second)->count;
#line 786 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_281);
#line 787 "MatrixModule.cs"
                    int csharp2cuda_temp_282 = (second)->count;
#line 787 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_282));
#line 788 "MatrixModule.cs"
#line 788 "MatrixModule.cs"
                    double* csharp2cuda_temp_283 = &((result)[flat]);
#line 788 "MatrixModule.cs"
                    double csharp2cuda_temp_284 = (a)[row];
#line 788 "MatrixModule.cs"
                    double csharp2cuda_temp_285 = (b)[column];
                    (*(csharp2cuda_temp_283) = __dmul_rn(csharp2cuda_temp_284, csharp2cuda_temp_285));
#line 789 "MatrixModule.cs"
#line 789 "MatrixModule.cs"
                    double csharp2cuda_temp_286 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_286))))
                    {
#line 789 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 784 "MatrixModule.cs"
                int* csharp2cuda_temp_276 = &(flat);
#line 784 "MatrixModule.cs"
                int csharp2cuda_temp_277 = *(csharp2cuda_temp_276);
                (*(csharp2cuda_temp_276) = csharp2cuda_i32_add(csharp2cuda_temp_277, blockDim.x));
            }
        }
#line 791 "MatrixModule.cs"
        return;
    }
#line 794 "MatrixModule.cs"
    if (((opcode) == (17)))
#line 795 "MatrixModule.cs"
    {
#line 796 "MatrixModule.cs"
        int rows = 0;
#line 797 "MatrixModule.cs"
        int columns = 0;
#line 798 "MatrixModule.cs"
        double csharp2cuda_temp_287 = (second)->scalar_value;
#line 798 "MatrixModule.cs"
        int* csharp2cuda_temp_288 = &(rows);
#line 798 "MatrixModule.cs"
        bool valid_rows = mathblocks_nonnegative_integer(csharp2cuda_temp_287, csharp2cuda_temp_288);
#line 799 "MatrixModule.cs"
        double csharp2cuda_temp_289 = (third)->scalar_value;
#line 799 "MatrixModule.cs"
        int* csharp2cuda_temp_290 = &(columns);
#line 799 "MatrixModule.cs"
        bool valid_columns = mathblocks_nonnegative_integer(csharp2cuda_temp_289, csharp2cuda_temp_290);
#line 800 "MatrixModule.cs"
#line 800 "MatrixModule.cs"
        bool csharp2cuda_temp_291 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_291)))
        {
#line 801 "MatrixModule.cs"
            return;
        }
#line 802 "MatrixModule.cs"
        if (((thread) == (0)))
#line 803 "MatrixModule.cs"
        {
#line 804 "MatrixModule.cs"
#line 804 "MatrixModule.cs"
            bool csharp2cuda_temp_292;
#line 804 "MatrixModule.cs"
            if (!((!(valid_rows))))
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_292 = (!(valid_columns));
            }
            else
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_292 = true;
            }
#line 804 "MatrixModule.cs"
            bool csharp2cuda_temp_293;
#line 804 "MatrixModule.cs"
            if (!(csharp2cuda_temp_292))
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_293 = ((rows) <= (0));
            }
            else
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_293 = true;
            }
#line 804 "MatrixModule.cs"
            bool csharp2cuda_temp_294;
#line 804 "MatrixModule.cs"
            if (!(csharp2cuda_temp_293))
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_294 = ((columns) <= (0));
            }
            else
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_294 = true;
            }
#line 804 "MatrixModule.cs"
            bool csharp2cuda_temp_295;
#line 804 "MatrixModule.cs"
            if (!(csharp2cuda_temp_294))
            {
#line 805 "MatrixModule.cs"
                int csharp2cuda_temp_296 = (first)->count;
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_295 = ((csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)))) != (((long long)(csharp2cuda_temp_296))));
            }
            else
            {
#line 804 "MatrixModule.cs"
                csharp2cuda_temp_295 = true;
            }
            if (csharp2cuda_temp_295)
#line 806 "MatrixModule.cs"
            {
#line 807 "MatrixModule.cs"
#line 807 "MatrixModule.cs"
                int* csharp2cuda_temp_297 = &((output)->valid);
                (*(csharp2cuda_temp_297) = 0);
            }
        }
#line 810 "MatrixModule.cs"
        __syncthreads();
#line 811 "MatrixModule.cs"
        {
#line 811 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 811 "MatrixModule.cs"
                bool csharp2cuda_temp_300 = (output)->valid;
#line 811 "MatrixModule.cs"
                bool csharp2cuda_temp_301;
#line 811 "MatrixModule.cs"
                if (csharp2cuda_temp_300)
                {
#line 811 "MatrixModule.cs"
                    int csharp2cuda_temp_302 = (first)->count;
#line 811 "MatrixModule.cs"
                    csharp2cuda_temp_301 = ((index) < (csharp2cuda_temp_302));
                }
                else
                {
#line 811 "MatrixModule.cs"
                    csharp2cuda_temp_301 = false;
                }
                if (!(csharp2cuda_temp_301))
                    break;
#line 812 "MatrixModule.cs"
#line 812 "MatrixModule.cs"
                double* csharp2cuda_temp_303 = &((result)[index]);
#line 812 "MatrixModule.cs"
                double csharp2cuda_temp_304 = (a)[index];
                (*(csharp2cuda_temp_303) = csharp2cuda_temp_304);
#line 811 "MatrixModule.cs"
                int* csharp2cuda_temp_298 = &(index);
#line 811 "MatrixModule.cs"
                int csharp2cuda_temp_299 = *(csharp2cuda_temp_298);
                (*(csharp2cuda_temp_298) = csharp2cuda_i32_add(csharp2cuda_temp_299, blockDim.x));
            }
        }
#line 813 "MatrixModule.cs"
        return;
    }
#line 816 "MatrixModule.cs"
    if (((opcode) == (20)))
#line 817 "MatrixModule.cs"
    {
#line 818 "MatrixModule.cs"
#line 818 "MatrixModule.cs"
        int csharp2cuda_temp_305 = (first)->rows;
#line 818 "MatrixModule.cs"
        int csharp2cuda_temp_306 = (first)->columns;
#line 818 "MatrixModule.cs"
        bool csharp2cuda_temp_307 = mathblocks_matrix_shape(output, csharp2cuda_temp_305, csharp2cuda_temp_306);
        if ((!(csharp2cuda_temp_307)))
        {
#line 819 "MatrixModule.cs"
            return;
        }
#line 820 "MatrixModule.cs"
        __syncthreads();
#line 821 "MatrixModule.cs"
        {
#line 821 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 821 "MatrixModule.cs"
                bool csharp2cuda_temp_310 = (output)->valid;
#line 821 "MatrixModule.cs"
                bool csharp2cuda_temp_311;
#line 821 "MatrixModule.cs"
                if (csharp2cuda_temp_310)
                {
#line 821 "MatrixModule.cs"
                    int csharp2cuda_temp_312 = (first)->count;
#line 821 "MatrixModule.cs"
                    csharp2cuda_temp_311 = ((index) < (csharp2cuda_temp_312));
                }
                else
                {
#line 821 "MatrixModule.cs"
                    csharp2cuda_temp_311 = false;
                }
                if (!(csharp2cuda_temp_311))
                    break;
#line 822 "MatrixModule.cs"
                {
#line 823 "MatrixModule.cs"
#line 823 "MatrixModule.cs"
                    double* csharp2cuda_temp_313 = &((result)[index]);
#line 823 "MatrixModule.cs"
                    double csharp2cuda_temp_314 = (a)[index];
#line 823 "MatrixModule.cs"
                    double csharp2cuda_temp_315 = (second)->scalar_value;
                    (*(csharp2cuda_temp_313) = __dmul_rn(csharp2cuda_temp_314, csharp2cuda_temp_315));
#line 824 "MatrixModule.cs"
#line 824 "MatrixModule.cs"
                    double csharp2cuda_temp_316 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_316))))
                    {
#line 824 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 821 "MatrixModule.cs"
                int* csharp2cuda_temp_308 = &(index);
#line 821 "MatrixModule.cs"
                int csharp2cuda_temp_309 = *(csharp2cuda_temp_308);
                (*(csharp2cuda_temp_308) = csharp2cuda_i32_add(csharp2cuda_temp_309, blockDim.x));
            }
        }
#line 826 "MatrixModule.cs"
        return;
    }
#line 829 "MatrixModule.cs"
    if (((opcode) == (21)))
#line 830 "MatrixModule.cs"
    {
#line 831 "MatrixModule.cs"
#line 831 "MatrixModule.cs"
        int csharp2cuda_temp_317 = (first)->count;
#line 831 "MatrixModule.cs"
        bool csharp2cuda_temp_318 = mathblocks_matrix_shape(output, 2, csharp2cuda_temp_317);
        if ((!(csharp2cuda_temp_318)))
        {
#line 832 "MatrixModule.cs"
            return;
        }
#line 833 "MatrixModule.cs"
        if (((thread) == (0)))
#line 834 "MatrixModule.cs"
        {
#line 835 "MatrixModule.cs"
#line 835 "MatrixModule.cs"
            int csharp2cuda_temp_319 = (first)->count;
#line 835 "MatrixModule.cs"
            int csharp2cuda_temp_320 = (second)->count;
            if (((csharp2cuda_temp_319) != (csharp2cuda_temp_320)))
            {
#line 835 "MatrixModule.cs"
#line 835 "MatrixModule.cs"
                int* csharp2cuda_temp_321 = &((output)->valid);
                (*(csharp2cuda_temp_321) = 0);
            }
        }
#line 837 "MatrixModule.cs"
        __syncthreads();
#line 838 "MatrixModule.cs"
        {
#line 838 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 838 "MatrixModule.cs"
                bool csharp2cuda_temp_324 = (output)->valid;
#line 838 "MatrixModule.cs"
                bool csharp2cuda_temp_325;
#line 838 "MatrixModule.cs"
                if (csharp2cuda_temp_324)
                {
#line 838 "MatrixModule.cs"
                    int csharp2cuda_temp_326 = (first)->count;
#line 838 "MatrixModule.cs"
                    csharp2cuda_temp_325 = ((index) < (csharp2cuda_temp_326));
                }
                else
                {
#line 838 "MatrixModule.cs"
                    csharp2cuda_temp_325 = false;
                }
                if (!(csharp2cuda_temp_325))
                    break;
#line 839 "MatrixModule.cs"
                {
#line 840 "MatrixModule.cs"
#line 840 "MatrixModule.cs"
                    double* csharp2cuda_temp_327 = &((result)[index]);
#line 840 "MatrixModule.cs"
                    double csharp2cuda_temp_328 = (a)[index];
                    (*(csharp2cuda_temp_327) = csharp2cuda_temp_328);
#line 841 "MatrixModule.cs"
#line 841 "MatrixModule.cs"
                    int csharp2cuda_temp_329 = (first)->count;
#line 841 "MatrixModule.cs"
                    double* csharp2cuda_temp_330 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_329, index)]);
#line 841 "MatrixModule.cs"
                    double csharp2cuda_temp_331 = (b)[index];
                    (*(csharp2cuda_temp_330) = csharp2cuda_temp_331);
                }
#line 838 "MatrixModule.cs"
                int* csharp2cuda_temp_322 = &(index);
#line 838 "MatrixModule.cs"
                int csharp2cuda_temp_323 = *(csharp2cuda_temp_322);
                (*(csharp2cuda_temp_322) = csharp2cuda_i32_add(csharp2cuda_temp_323, blockDim.x));
            }
        }
#line 843 "MatrixModule.cs"
        return;
    }
#line 846 "MatrixModule.cs"
    if (((opcode) == (24)))
#line 847 "MatrixModule.cs"
    {
#line 848 "MatrixModule.cs"
        if (((thread) == (0)))
#line 849 "MatrixModule.cs"
        {
#line 850 "MatrixModule.cs"
#line 850 "MatrixModule.cs"
            int csharp2cuda_temp_332 = (first)->rows;
#line 850 "MatrixModule.cs"
            int csharp2cuda_temp_333 = (first)->columns;
            if (((csharp2cuda_temp_332) != (csharp2cuda_temp_333)))
#line 851 "MatrixModule.cs"
            {
#line 852 "MatrixModule.cs"
#line 852 "MatrixModule.cs"
                int* csharp2cuda_temp_334 = &((output)->valid);
                (*(csharp2cuda_temp_334) = 0);
#line 853 "MatrixModule.cs"
                return;
            }
#line 855 "MatrixModule.cs"
            double trace = 0.0;
#line 856 "MatrixModule.cs"
            {
#line 856 "MatrixModule.cs"
                int index = 0;
                while (true)
                {
#line 856 "MatrixModule.cs"
                    int csharp2cuda_temp_336 = (first)->rows;
                    if (!(((index) < (csharp2cuda_temp_336))))
                        break;
#line 857 "MatrixModule.cs"
#line 857 "MatrixModule.cs"
                    double* csharp2cuda_temp_337 = &(trace);
#line 857 "MatrixModule.cs"
                    double csharp2cuda_temp_338 = *(csharp2cuda_temp_337);
#line 857 "MatrixModule.cs"
                    int csharp2cuda_temp_339 = (first)->columns;
#line 857 "MatrixModule.cs"
                    double csharp2cuda_temp_340 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_339), index)];
                    (*(csharp2cuda_temp_337) = __dadd_rn(csharp2cuda_temp_338, csharp2cuda_temp_340));
#line 856 "MatrixModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                }
            }
#line 858 "MatrixModule.cs"
#line 858 "MatrixModule.cs"
            double* csharp2cuda_temp_341 = &((output)->scalar_value);
            (*(csharp2cuda_temp_341) = trace);
#line 859 "MatrixModule.cs"
            if ((!(isfinite(trace))))
            {
#line 859 "MatrixModule.cs"
#line 859 "MatrixModule.cs"
                int* csharp2cuda_temp_342 = &((output)->valid);
                (*(csharp2cuda_temp_342) = 0);
            }
        }
#line 861 "MatrixModule.cs"
        return;
    }
#line 864 "MatrixModule.cs"
    if (((opcode) == (25)))
#line 865 "MatrixModule.cs"
    {
#line 866 "MatrixModule.cs"
#line 866 "MatrixModule.cs"
        int csharp2cuda_temp_343 = (first)->columns;
#line 866 "MatrixModule.cs"
        int csharp2cuda_temp_344 = (first)->rows;
#line 866 "MatrixModule.cs"
        bool csharp2cuda_temp_345 = mathblocks_matrix_shape(output, csharp2cuda_temp_343, csharp2cuda_temp_344);
        if ((!(csharp2cuda_temp_345)))
        {
#line 867 "MatrixModule.cs"
            return;
        }
#line 868 "MatrixModule.cs"
        __syncthreads();
#line 869 "MatrixModule.cs"
        {
#line 869 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 869 "MatrixModule.cs"
                bool csharp2cuda_temp_348 = (output)->valid;
#line 869 "MatrixModule.cs"
                bool csharp2cuda_temp_349;
#line 869 "MatrixModule.cs"
                if (csharp2cuda_temp_348)
                {
#line 869 "MatrixModule.cs"
                    int csharp2cuda_temp_350 = (output)->count;
#line 869 "MatrixModule.cs"
                    csharp2cuda_temp_349 = ((flat) < (csharp2cuda_temp_350));
                }
                else
                {
#line 869 "MatrixModule.cs"
                    csharp2cuda_temp_349 = false;
                }
                if (!(csharp2cuda_temp_349))
                    break;
#line 870 "MatrixModule.cs"
                {
#line 871 "MatrixModule.cs"
                    int csharp2cuda_temp_351 = (first)->rows;
#line 871 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_351);
#line 872 "MatrixModule.cs"
                    int csharp2cuda_temp_352 = (first)->rows;
#line 872 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_352));
#line 873 "MatrixModule.cs"
#line 873 "MatrixModule.cs"
                    double* csharp2cuda_temp_353 = &((result)[flat]);
#line 873 "MatrixModule.cs"
                    int csharp2cuda_temp_354 = (first)->columns;
#line 873 "MatrixModule.cs"
                    double csharp2cuda_temp_355 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_354), row)];
                    (*(csharp2cuda_temp_353) = csharp2cuda_temp_355);
                }
#line 869 "MatrixModule.cs"
                int* csharp2cuda_temp_346 = &(flat);
#line 869 "MatrixModule.cs"
                int csharp2cuda_temp_347 = *(csharp2cuda_temp_346);
                (*(csharp2cuda_temp_346) = csharp2cuda_i32_add(csharp2cuda_temp_347, blockDim.x));
            }
        }
#line 875 "MatrixModule.cs"
        return;
    }
#line 878 "MatrixModule.cs"
    if (((thread) != (0)))
    {
#line 879 "MatrixModule.cs"
        return;
    }
#line 881 "MatrixModule.cs"
    if (((opcode) == (26)))
#line 882 "MatrixModule.cs"
    {
#line 883 "MatrixModule.cs"
#line 883 "MatrixModule.cs"
        int csharp2cuda_temp_356 = (first)->rows;
#line 883 "MatrixModule.cs"
        int csharp2cuda_temp_357 = (first)->columns;
#line 883 "MatrixModule.cs"
        bool csharp2cuda_temp_358;
#line 883 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_356) != (csharp2cuda_temp_357))))
        {
#line 883 "MatrixModule.cs"
            csharp2cuda_temp_358 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 883 "MatrixModule.cs"
            csharp2cuda_temp_358 = true;
        }
        if (csharp2cuda_temp_358)
#line 884 "MatrixModule.cs"
        {
#line 885 "MatrixModule.cs"
#line 885 "MatrixModule.cs"
            int* csharp2cuda_temp_359 = &((output)->valid);
            (*(csharp2cuda_temp_359) = 0);
#line 886 "MatrixModule.cs"
            return;
        }
#line 888 "MatrixModule.cs"
#line 888 "MatrixModule.cs"
        double* csharp2cuda_temp_360 = &((output)->scalar_value);
#line 888 "MatrixModule.cs"
        int csharp2cuda_temp_361 = (first)->rows;
#line 888 "MatrixModule.cs"
        double csharp2cuda_temp_362 = mathblocks_matrix_determinant(a, csharp2cuda_temp_361, scratch);
        (*(csharp2cuda_temp_360) = csharp2cuda_temp_362);
#line 889 "MatrixModule.cs"
#line 889 "MatrixModule.cs"
        double csharp2cuda_temp_363 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_363))))
        {
#line 889 "MatrixModule.cs"
#line 889 "MatrixModule.cs"
            int* csharp2cuda_temp_364 = &((output)->valid);
            (*(csharp2cuda_temp_364) = 0);
        }
#line 890 "MatrixModule.cs"
        return;
    }
#line 893 "MatrixModule.cs"
    if (((opcode) == (27)))
#line 894 "MatrixModule.cs"
    {
#line 895 "MatrixModule.cs"
        int size = (first)->rows;
#line 896 "MatrixModule.cs"
        int count = (first)->count;
#line 897 "MatrixModule.cs"
#line 897 "MatrixModule.cs"
        int csharp2cuda_temp_365 = (first)->columns;
#line 897 "MatrixModule.cs"
        bool csharp2cuda_temp_366;
#line 897 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_365))))
        {
#line 897 "MatrixModule.cs"
            csharp2cuda_temp_366 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 897 "MatrixModule.cs"
            csharp2cuda_temp_366 = true;
        }
        if (csharp2cuda_temp_366)
#line 898 "MatrixModule.cs"
        {
#line 899 "MatrixModule.cs"
#line 899 "MatrixModule.cs"
            int* csharp2cuda_temp_367 = &((output)->valid);
            (*(csharp2cuda_temp_367) = 0);
#line 900 "MatrixModule.cs"
            return;
        }
#line 902 "MatrixModule.cs"
#line 902 "MatrixModule.cs"
        bool csharp2cuda_temp_368 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_368)))
        {
#line 903 "MatrixModule.cs"
            return;
        }
#line 904 "MatrixModule.cs"
        double norm = 0.0;
#line 905 "MatrixModule.cs"
        {
#line 905 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 906 "MatrixModule.cs"
                {
#line 907 "MatrixModule.cs"
                    double row_sum = 0.0;
#line 908 "MatrixModule.cs"
                    {
#line 908 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 909 "MatrixModule.cs"
#line 909 "MatrixModule.cs"
                            double* csharp2cuda_temp_371 = &(row_sum);
#line 909 "MatrixModule.cs"
                            double csharp2cuda_temp_372 = *(csharp2cuda_temp_371);
#line 909 "MatrixModule.cs"
                            double csharp2cuda_temp_373 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                            (*(csharp2cuda_temp_371) = __dadd_rn(csharp2cuda_temp_372, fabs(csharp2cuda_temp_373)));
#line 908 "MatrixModule.cs"
                            int* csharp2cuda_temp_370 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_370));
                        }
                    }
#line 910 "MatrixModule.cs"
                    if (((row_sum) > (norm)))
                    {
#line 910 "MatrixModule.cs"
#line 910 "MatrixModule.cs"
                        double* csharp2cuda_temp_374 = &(norm);
                        (*(csharp2cuda_temp_374) = row_sum);
                    }
                }
#line 905 "MatrixModule.cs"
                int* csharp2cuda_temp_369 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_369));
            }
        }
#line 912 "MatrixModule.cs"
        int csharp2cuda_temp_375;
#line 912 "MatrixModule.cs"
        if (((norm) > (1.0)))
        {
#line 912 "MatrixModule.cs"
            csharp2cuda_temp_375 = csharp2cuda_f64_to_i32(ceil(mathblocks_binary_logarithm(norm)));
        }
        else
        {
#line 912 "MatrixModule.cs"
            csharp2cuda_temp_375 = 0;
        }
#line 912 "MatrixModule.cs"
        int scaling = csharp2cuda_temp_375;
#line 913 "MatrixModule.cs"
        if (((scaling) < (0)))
        {
#line 913 "MatrixModule.cs"
#line 913 "MatrixModule.cs"
            int* csharp2cuda_temp_376 = &(scaling);
            (*(csharp2cuda_temp_376) = 0);
        }
#line 914 "MatrixModule.cs"
        double scale = mathblocks_power(2.0, ((double)(csharp2cuda_i32_neg(scaling))));
#line 915 "MatrixModule.cs"
        double* scaled = scratch;
#line 916 "MatrixModule.cs"
        double* term = csharp2cuda_pointer_add(scratch, count);
#line 917 "MatrixModule.cs"
        double* temporary = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(count, 2));
#line 918 "MatrixModule.cs"
        {
#line 918 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 919 "MatrixModule.cs"
                {
#line 920 "MatrixModule.cs"
#line 920 "MatrixModule.cs"
                    double* csharp2cuda_temp_378 = &((scaled)[index]);
#line 920 "MatrixModule.cs"
                    double csharp2cuda_temp_379 = (a)[index];
                    (*(csharp2cuda_temp_378) = __dmul_rn(csharp2cuda_temp_379, scale));
#line 921 "MatrixModule.cs"
#line 921 "MatrixModule.cs"
                    double* csharp2cuda_temp_380 = &((result)[index]);
                    (*(csharp2cuda_temp_380) = 0.0);
#line 922 "MatrixModule.cs"
#line 922 "MatrixModule.cs"
                    double* csharp2cuda_temp_381 = &((term)[index]);
                    (*(csharp2cuda_temp_381) = 0.0);
                }
#line 918 "MatrixModule.cs"
                int* csharp2cuda_temp_377 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_377));
            }
        }
#line 924 "MatrixModule.cs"
        {
#line 924 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 925 "MatrixModule.cs"
                {
#line 926 "MatrixModule.cs"
#line 926 "MatrixModule.cs"
                    double* csharp2cuda_temp_383 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_383) = 1.0);
#line 927 "MatrixModule.cs"
#line 927 "MatrixModule.cs"
                    double* csharp2cuda_temp_384 = &((term)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_384) = 1.0);
                }
#line 924 "MatrixModule.cs"
                int* csharp2cuda_temp_382 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_382));
            }
        }
#line 929 "MatrixModule.cs"
        {
#line 929 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
                if (!(((order) <= (48))))
                    break;
#line 930 "MatrixModule.cs"
                {
#line 931 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(term, scaled, size, temporary);
#line 932 "MatrixModule.cs"
                    double order_scale = __ddiv_rn(1.0, ((double)(order)));
#line 933 "MatrixModule.cs"
                    {
#line 933 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 934 "MatrixModule.cs"
                            {
#line 935 "MatrixModule.cs"
#line 935 "MatrixModule.cs"
                                double* csharp2cuda_temp_387 = &((term)[index]);
#line 935 "MatrixModule.cs"
                                double csharp2cuda_temp_388 = (temporary)[index];
                                (*(csharp2cuda_temp_387) = __dmul_rn(csharp2cuda_temp_388, order_scale));
#line 936 "MatrixModule.cs"
#line 936 "MatrixModule.cs"
                                double* csharp2cuda_temp_389 = &((result)[index]);
#line 936 "MatrixModule.cs"
                                double csharp2cuda_temp_390 = *(csharp2cuda_temp_389);
#line 936 "MatrixModule.cs"
                                double csharp2cuda_temp_391 = (term)[index];
                                (*(csharp2cuda_temp_389) = __dadd_rn(csharp2cuda_temp_390, csharp2cuda_temp_391));
                            }
#line 933 "MatrixModule.cs"
                            int* csharp2cuda_temp_386 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_386));
                        }
                    }
                }
#line 929 "MatrixModule.cs"
                int* csharp2cuda_temp_385 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_385));
            }
        }
#line 939 "MatrixModule.cs"
        {
#line 939 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (scaling))))
                    break;
#line 940 "MatrixModule.cs"
                {
#line 941 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, result, size, temporary);
#line 942 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 939 "MatrixModule.cs"
                int* csharp2cuda_temp_392 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_392));
            }
        }
#line 944 "MatrixModule.cs"
        {
#line 944 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 945 "MatrixModule.cs"
#line 945 "MatrixModule.cs"
                double csharp2cuda_temp_394 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_394))))
                {
#line 945 "MatrixModule.cs"
#line 945 "MatrixModule.cs"
                    int* csharp2cuda_temp_395 = &((output)->valid);
                    (*(csharp2cuda_temp_395) = 0);
                }
#line 944 "MatrixModule.cs"
                int* csharp2cuda_temp_393 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_393));
            }
        }
#line 946 "MatrixModule.cs"
        return;
    }
#line 949 "MatrixModule.cs"
    if (((opcode) == (28)))
#line 950 "MatrixModule.cs"
    {
#line 951 "MatrixModule.cs"
        int exponent = 0;
#line 952 "MatrixModule.cs"
#line 952 "MatrixModule.cs"
        int csharp2cuda_temp_396 = (first)->rows;
#line 952 "MatrixModule.cs"
        int csharp2cuda_temp_397 = (first)->columns;
#line 952 "MatrixModule.cs"
        bool csharp2cuda_temp_398;
#line 952 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_396) != (csharp2cuda_temp_397))))
        {
#line 953 "MatrixModule.cs"
            double csharp2cuda_temp_399 = (second)->scalar_value;
#line 953 "MatrixModule.cs"
            int* csharp2cuda_temp_400 = &(exponent);
#line 953 "MatrixModule.cs"
            bool csharp2cuda_temp_401 = mathblocks_nonnegative_integer(csharp2cuda_temp_399, csharp2cuda_temp_400);
#line 952 "MatrixModule.cs"
            csharp2cuda_temp_398 = (!(csharp2cuda_temp_401));
        }
        else
        {
#line 952 "MatrixModule.cs"
            csharp2cuda_temp_398 = true;
        }
#line 952 "MatrixModule.cs"
        bool csharp2cuda_temp_402;
#line 952 "MatrixModule.cs"
        if (!(csharp2cuda_temp_398))
        {
#line 952 "MatrixModule.cs"
            csharp2cuda_temp_402 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 952 "MatrixModule.cs"
            csharp2cuda_temp_402 = true;
        }
        if (csharp2cuda_temp_402)
#line 955 "MatrixModule.cs"
        {
#line 956 "MatrixModule.cs"
#line 956 "MatrixModule.cs"
            int* csharp2cuda_temp_403 = &((output)->valid);
            (*(csharp2cuda_temp_403) = 0);
#line 957 "MatrixModule.cs"
            return;
        }
#line 959 "MatrixModule.cs"
        int size = (first)->rows;
#line 960 "MatrixModule.cs"
        int count = (first)->count;
#line 961 "MatrixModule.cs"
#line 961 "MatrixModule.cs"
        bool csharp2cuda_temp_404 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_404)))
        {
#line 962 "MatrixModule.cs"
            return;
        }
#line 963 "MatrixModule.cs"
        double* power = scratch;
#line 964 "MatrixModule.cs"
        double* temporary = csharp2cuda_pointer_add(scratch, count);
#line 965 "MatrixModule.cs"
        mathblocks_matrix_copy(a, power, count);
#line 966 "MatrixModule.cs"
        {
#line 966 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 967 "MatrixModule.cs"
#line 967 "MatrixModule.cs"
                double* csharp2cuda_temp_406 = &((result)[index]);
                (*(csharp2cuda_temp_406) = 0.0);
#line 966 "MatrixModule.cs"
                int* csharp2cuda_temp_405 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_405));
            }
        }
#line 968 "MatrixModule.cs"
        {
#line 968 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 969 "MatrixModule.cs"
#line 969 "MatrixModule.cs"
                double* csharp2cuda_temp_408 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                (*(csharp2cuda_temp_408) = 1.0);
#line 968 "MatrixModule.cs"
                int* csharp2cuda_temp_407 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_407));
            }
        }
#line 970 "MatrixModule.cs"
        while (true)
        {
            if (!(((exponent) > (0))))
                break;
#line 971 "MatrixModule.cs"
            {
#line 972 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(exponent, 1)) != (0)))
#line 973 "MatrixModule.cs"
                {
#line 974 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, power, size, temporary);
#line 975 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 977 "MatrixModule.cs"
#line 977 "MatrixModule.cs"
                int* csharp2cuda_temp_409 = &(exponent);
#line 977 "MatrixModule.cs"
                int csharp2cuda_temp_410 = *(csharp2cuda_temp_409);
                (*(csharp2cuda_temp_409) = csharp2cuda_i32_shr(csharp2cuda_temp_410, 1));
#line 978 "MatrixModule.cs"
                if (((exponent) > (0)))
#line 979 "MatrixModule.cs"
                {
#line 980 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(power, power, size, temporary);
#line 981 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, power, count);
                }
            }
        }
#line 984 "MatrixModule.cs"
        {
#line 984 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 985 "MatrixModule.cs"
#line 985 "MatrixModule.cs"
                double csharp2cuda_temp_412 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_412))))
                {
#line 985 "MatrixModule.cs"
#line 985 "MatrixModule.cs"
                    int* csharp2cuda_temp_413 = &((output)->valid);
                    (*(csharp2cuda_temp_413) = 0);
                }
#line 984 "MatrixModule.cs"
                int* csharp2cuda_temp_411 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_411));
            }
        }
#line 986 "MatrixModule.cs"
        return;
    }
#line 989 "MatrixModule.cs"
    if (((opcode) == (29)))
#line 990 "MatrixModule.cs"
    {
#line 991 "MatrixModule.cs"
        int size = (first)->rows;
#line 992 "MatrixModule.cs"
#line 992 "MatrixModule.cs"
        int csharp2cuda_temp_414 = (first)->columns;
#line 992 "MatrixModule.cs"
        bool csharp2cuda_temp_415;
#line 992 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_414))))
        {
#line 992 "MatrixModule.cs"
            csharp2cuda_temp_415 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 992 "MatrixModule.cs"
            csharp2cuda_temp_415 = true;
        }
        if (csharp2cuda_temp_415)
#line 993 "MatrixModule.cs"
        {
#line 994 "MatrixModule.cs"
#line 994 "MatrixModule.cs"
            int* csharp2cuda_temp_416 = &((output)->valid);
            (*(csharp2cuda_temp_416) = 0);
#line 995 "MatrixModule.cs"
            return;
        }
#line 997 "MatrixModule.cs"
#line 997 "MatrixModule.cs"
        bool csharp2cuda_temp_417 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_417)))
        {
#line 998 "MatrixModule.cs"
            return;
        }
#line 999 "MatrixModule.cs"
        double* augmented = scratch;
#line 1000 "MatrixModule.cs"
        double* solution = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, csharp2cuda_i32_add(size, 1)));
#line 1001 "MatrixModule.cs"
        {
#line 1001 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (size))))
                    break;
#line 1002 "MatrixModule.cs"
                {
#line 1003 "MatrixModule.cs"
#line 1003 "MatrixModule.cs"
                    bool csharp2cuda_temp_419 = mathblocks_matrix_try_solve_basis(a, size, column, augmented, solution);
                    if ((!(csharp2cuda_temp_419)))
#line 1004 "MatrixModule.cs"
                    {
#line 1005 "MatrixModule.cs"
#line 1005 "MatrixModule.cs"
                        int* csharp2cuda_temp_420 = &((output)->valid);
                        (*(csharp2cuda_temp_420) = 0);
#line 1006 "MatrixModule.cs"
                        return;
                    }
#line 1008 "MatrixModule.cs"
                    {
#line 1008 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1009 "MatrixModule.cs"
#line 1009 "MatrixModule.cs"
                            double* csharp2cuda_temp_422 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 1009 "MatrixModule.cs"
                            double csharp2cuda_temp_423 = (solution)[row];
                            (*(csharp2cuda_temp_422) = csharp2cuda_temp_423);
#line 1008 "MatrixModule.cs"
                            int* csharp2cuda_temp_421 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_421));
                        }
                    }
                }
#line 1001 "MatrixModule.cs"
                int* csharp2cuda_temp_418 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_418));
            }
        }
#line 1011 "MatrixModule.cs"
        return;
    }
#line 1014 "MatrixModule.cs"
    if (((opcode) == (30)))
#line 1015 "MatrixModule.cs"
    {
#line 1017 "MatrixModule.cs"
#line 1017 "MatrixModule.cs"
        int csharp2cuda_temp_424 = (first)->rows;
#line 1017 "MatrixModule.cs"
        int csharp2cuda_temp_425 = (first)->columns;
#line 1017 "MatrixModule.cs"
        bool csharp2cuda_temp_426;
#line 1017 "MatrixModule.cs"
        if (((csharp2cuda_temp_424) == (csharp2cuda_temp_425)))
        {
#line 1017 "MatrixModule.cs"
            int csharp2cuda_temp_427 = (first)->rows;
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_426 = ((csharp2cuda_temp_427) > (0));
        }
        else
        {
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_426 = false;
        }
#line 1017 "MatrixModule.cs"
        bool csharp2cuda_temp_428;
#line 1017 "MatrixModule.cs"
        if (csharp2cuda_temp_426)
        {
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_428 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_428 = false;
        }
        if (csharp2cuda_temp_428)
#line 1018 "MatrixModule.cs"
        {
#line 1019 "MatrixModule.cs"
#line 1019 "MatrixModule.cs"
            int* csharp2cuda_temp_429 = &((output)->valid);
            (*(csharp2cuda_temp_429) = 0);
#line 1020 "MatrixModule.cs"
            return;
        }
#line 1022 "MatrixModule.cs"
#line 1022 "MatrixModule.cs"
        int* csharp2cuda_temp_430 = &((output)->boolean_value);
#line 1022 "MatrixModule.cs"
        int csharp2cuda_temp_431 = (first)->rows;
#line 1022 "MatrixModule.cs"
        int csharp2cuda_temp_432 = (first)->columns;
#line 1022 "MatrixModule.cs"
        bool csharp2cuda_temp_433;
#line 1022 "MatrixModule.cs"
        if (((csharp2cuda_temp_431) == (csharp2cuda_temp_432)))
        {
#line 1023 "MatrixModule.cs"
            int csharp2cuda_temp_434 = (first)->rows;
#line 1022 "MatrixModule.cs"
            csharp2cuda_temp_433 = mathblocks_matrix_is_positive_definite(a, csharp2cuda_temp_434, scratch);
        }
        else
        {
#line 1022 "MatrixModule.cs"
            csharp2cuda_temp_433 = false;
        }
        (*(csharp2cuda_temp_430) = csharp2cuda_temp_433);
#line 1024 "MatrixModule.cs"
        return;
    }
#line 1027 "MatrixModule.cs"
    if (((opcode) == (31)))
#line 1028 "MatrixModule.cs"
    {
#line 1029 "MatrixModule.cs"
#line 1029 "MatrixModule.cs"
        int* csharp2cuda_temp_435 = &((output)->boolean_value);
#line 1029 "MatrixModule.cs"
        int csharp2cuda_temp_436 = (first)->rows;
#line 1029 "MatrixModule.cs"
        int csharp2cuda_temp_437 = (first)->columns;
#line 1029 "MatrixModule.cs"
        int csharp2cuda_temp_438 = mathblocks_matrix_is_symmetric(a, csharp2cuda_temp_436, csharp2cuda_temp_437);
        (*(csharp2cuda_temp_435) = csharp2cuda_temp_438);
#line 1030 "MatrixModule.cs"
        return;
    }
#line 1033 "MatrixModule.cs"
    if (((opcode) == (32)))
#line 1034 "MatrixModule.cs"
    {
#line 1035 "MatrixModule.cs"
#line 1035 "MatrixModule.cs"
        int csharp2cuda_temp_439 = (first)->rows;
#line 1035 "MatrixModule.cs"
        bool csharp2cuda_temp_440;
#line 1035 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_439) > (8))))
        {
#line 1035 "MatrixModule.cs"
            int csharp2cuda_temp_441 = (first)->columns;
#line 1035 "MatrixModule.cs"
            csharp2cuda_temp_440 = ((csharp2cuda_temp_441) > (8));
        }
        else
        {
#line 1035 "MatrixModule.cs"
            csharp2cuda_temp_440 = true;
        }
#line 1035 "MatrixModule.cs"
        bool csharp2cuda_temp_442;
#line 1035 "MatrixModule.cs"
        if (!(csharp2cuda_temp_440))
        {
#line 1035 "MatrixModule.cs"
            csharp2cuda_temp_442 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1035 "MatrixModule.cs"
            csharp2cuda_temp_442 = true;
        }
        if (csharp2cuda_temp_442)
#line 1036 "MatrixModule.cs"
        {
#line 1037 "MatrixModule.cs"
#line 1037 "MatrixModule.cs"
            int* csharp2cuda_temp_443 = &((output)->valid);
            (*(csharp2cuda_temp_443) = 0);
#line 1038 "MatrixModule.cs"
            return;
        }
#line 1040 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1041 "MatrixModule.cs"
        int csharp2cuda_temp_444 = (first)->count;
#line 1041 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_444);
#line 1042 "MatrixModule.cs"
#line 1042 "MatrixModule.cs"
        int* csharp2cuda_temp_445 = &((output)->boolean_value);
        (*(csharp2cuda_temp_445) = 1);
#line 1043 "MatrixModule.cs"
        {
#line 1043 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
#line 1043 "MatrixModule.cs"
                bool csharp2cuda_temp_447 = (output)->boolean_value;
#line 1043 "MatrixModule.cs"
                bool csharp2cuda_temp_448;
#line 1043 "MatrixModule.cs"
                if (csharp2cuda_temp_447)
                {
#line 1044 "MatrixModule.cs"
                    int csharp2cuda_temp_449 = (first)->rows;
#line 1044 "MatrixModule.cs"
                    int csharp2cuda_temp_450 = (first)->columns;
#line 1044 "MatrixModule.cs"
                    int csharp2cuda_temp_451;
#line 1044 "MatrixModule.cs"
                    if (((csharp2cuda_temp_449) < (csharp2cuda_temp_450)))
                    {
#line 1044 "MatrixModule.cs"
                        csharp2cuda_temp_451 = (first)->rows;
                    }
                    else
                    {
#line 1044 "MatrixModule.cs"
                        csharp2cuda_temp_451 = (first)->columns;
                    }
#line 1043 "MatrixModule.cs"
                    csharp2cuda_temp_448 = ((order) <= (csharp2cuda_temp_451));
                }
                else
                {
#line 1043 "MatrixModule.cs"
                    csharp2cuda_temp_448 = false;
                }
                if (!(csharp2cuda_temp_448))
                    break;
#line 1045 "MatrixModule.cs"
                {
#line 1046 "MatrixModule.cs"
                    int csharp2cuda_temp_452 = (first)->rows;
#line 1046 "MatrixModule.cs"
                    int row_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_452);
#line 1047 "MatrixModule.cs"
                    int csharp2cuda_temp_453 = (first)->columns;
#line 1047 "MatrixModule.cs"
                    int column_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_453);
#line 1048 "MatrixModule.cs"
                    {
#line 1048 "MatrixModule.cs"
                        int row_mask = 1;
                        while (true)
                        {
#line 1048 "MatrixModule.cs"
                            bool csharp2cuda_temp_455 = (output)->boolean_value;
#line 1048 "MatrixModule.cs"
                            bool csharp2cuda_temp_456;
#line 1048 "MatrixModule.cs"
                            if (csharp2cuda_temp_455)
                            {
#line 1048 "MatrixModule.cs"
                                csharp2cuda_temp_456 = ((row_mask) < (row_limit));
                            }
                            else
                            {
#line 1048 "MatrixModule.cs"
                                csharp2cuda_temp_456 = false;
                            }
                            if (!(csharp2cuda_temp_456))
                                break;
#line 1049 "MatrixModule.cs"
                            {
#line 1050 "MatrixModule.cs"
                                if (((mathblocks_pop_count(row_mask)) != (order)))
                                {
#line 1051 "MatrixModule.cs"
                                    goto csharp2cuda_for_continue_41;
                                }
#line 1052 "MatrixModule.cs"
                                {
#line 1052 "MatrixModule.cs"
                                    int column_mask = 1;
                                    while (true)
                                    {
                                        if (!(((column_mask) < (column_limit))))
                                            break;
#line 1053 "MatrixModule.cs"
                                        {
#line 1054 "MatrixModule.cs"
                                            if (((mathblocks_pop_count(column_mask)) != (order)))
                                            {
#line 1055 "MatrixModule.cs"
                                                goto csharp2cuda_for_continue_40;
                                            }
#line 1056 "MatrixModule.cs"
#line 1058 "MatrixModule.cs"
                                            int csharp2cuda_temp_458 = (first)->columns;
                                            mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_458, row_mask, column_mask, order, submatrix);
#line 1063 "MatrixModule.cs"
#line 1063 "MatrixModule.cs"
                                            double csharp2cuda_temp_459 = mathblocks_matrix_determinant(submatrix, order, work);
                                            if (((csharp2cuda_temp_459) < (0.0)))
#line 1064 "MatrixModule.cs"
                                            {
#line 1065 "MatrixModule.cs"
#line 1065 "MatrixModule.cs"
                                                int* csharp2cuda_temp_460 = &((output)->boolean_value);
                                                (*(csharp2cuda_temp_460) = 0);
#line 1066 "MatrixModule.cs"
                                                break;
                                            }
                                        }
                                        csharp2cuda_for_continue_40:
#line 1052 "MatrixModule.cs"
                                        int* csharp2cuda_temp_457 = &(column_mask);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_457));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_41:
#line 1048 "MatrixModule.cs"
                            int* csharp2cuda_temp_454 = &(row_mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_454));
                        }
                    }
                }
#line 1044 "MatrixModule.cs"
                int* csharp2cuda_temp_446 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_446));
            }
        }
#line 1071 "MatrixModule.cs"
        return;
    }
#line 1074 "MatrixModule.cs"
#line 1074 "MatrixModule.cs"
    bool csharp2cuda_temp_461;
#line 1074 "MatrixModule.cs"
    if (!(((opcode) == (33))))
    {
#line 1074 "MatrixModule.cs"
        csharp2cuda_temp_461 = ((opcode) == (40));
    }
    else
    {
#line 1074 "MatrixModule.cs"
        csharp2cuda_temp_461 = true;
    }
#line 1074 "MatrixModule.cs"
    bool csharp2cuda_temp_462;
#line 1074 "MatrixModule.cs"
    if (!(csharp2cuda_temp_461))
    {
#line 1074 "MatrixModule.cs"
        csharp2cuda_temp_462 = ((opcode) == (43));
    }
    else
    {
#line 1074 "MatrixModule.cs"
        csharp2cuda_temp_462 = true;
    }
    if (csharp2cuda_temp_462)
#line 1075 "MatrixModule.cs"
    {
#line 1076 "MatrixModule.cs"
        int size = (first)->rows;
#line 1077 "MatrixModule.cs"
#line 1077 "MatrixModule.cs"
        int csharp2cuda_temp_463 = (first)->columns;
#line 1077 "MatrixModule.cs"
        bool csharp2cuda_temp_464;
#line 1077 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_463))))
        {
#line 1077 "MatrixModule.cs"
            csharp2cuda_temp_464 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1077 "MatrixModule.cs"
            csharp2cuda_temp_464 = true;
        }
        if (csharp2cuda_temp_464)
#line 1078 "MatrixModule.cs"
        {
#line 1079 "MatrixModule.cs"
#line 1079 "MatrixModule.cs"
            int* csharp2cuda_temp_465 = &((output)->valid);
            (*(csharp2cuda_temp_465) = 0);
#line 1080 "MatrixModule.cs"
            return;
        }
#line 1082 "MatrixModule.cs"
        double* csharp2cuda_temp_466;
#line 1082 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1082 "MatrixModule.cs"
            csharp2cuda_temp_466 = result;
        }
        else
        {
#line 1082 "MatrixModule.cs"
            int csharp2cuda_temp_467 = (first)->count;
#line 1082 "MatrixModule.cs"
            csharp2cuda_temp_466 = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_467);
        }
#line 1082 "MatrixModule.cs"
        double* eigenvalues = csharp2cuda_temp_466;
#line 1083 "MatrixModule.cs"
#line 1083 "MatrixModule.cs"
        bool csharp2cuda_temp_468;
#line 1083 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1083 "MatrixModule.cs"
            bool csharp2cuda_temp_469 = mathblocks_matrix_is_symmetric(a, size, size);
#line 1083 "MatrixModule.cs"
            csharp2cuda_temp_468 = (!(csharp2cuda_temp_469));
        }
        else
        {
#line 1083 "MatrixModule.cs"
            csharp2cuda_temp_468 = false;
        }
        if (csharp2cuda_temp_468)
#line 1084 "MatrixModule.cs"
        {
#line 1085 "MatrixModule.cs"
#line 1085 "MatrixModule.cs"
            int* csharp2cuda_temp_470 = &((output)->valid);
            (*(csharp2cuda_temp_470) = 0);
#line 1086 "MatrixModule.cs"
            return;
        }
#line 1088 "MatrixModule.cs"
#line 1088 "MatrixModule.cs"
        bool csharp2cuda_temp_471;
#line 1088 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1088 "MatrixModule.cs"
            bool csharp2cuda_temp_472 = mathblocks_set_vector_shape(output, size);
#line 1088 "MatrixModule.cs"
            csharp2cuda_temp_471 = (!(csharp2cuda_temp_472));
        }
        else
        {
#line 1088 "MatrixModule.cs"
            csharp2cuda_temp_471 = false;
        }
        if (csharp2cuda_temp_471)
        {
#line 1089 "MatrixModule.cs"
            return;
        }
#line 1090 "MatrixModule.cs"
        mathblocks_matrix_symmetric_eigenvalues(a, size, scratch, eigenvalues);
#line 1091 "MatrixModule.cs"
        if (((opcode) == (33)))
        {
#line 1091 "MatrixModule.cs"
#line 1091 "MatrixModule.cs"
            double* csharp2cuda_temp_473 = &((output)->scalar_value);
#line 1091 "MatrixModule.cs"
            double csharp2cuda_temp_474 = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
            (*(csharp2cuda_temp_473) = csharp2cuda_temp_474);
        }
        else
        {
#line 1092 "MatrixModule.cs"
            if (((opcode) == (40)))
            {
#line 1092 "MatrixModule.cs"
#line 1092 "MatrixModule.cs"
                double* csharp2cuda_temp_475 = &((output)->scalar_value);
#line 1092 "MatrixModule.cs"
                double csharp2cuda_temp_476 = (eigenvalues)[0];
                (*(csharp2cuda_temp_475) = csharp2cuda_temp_476);
            }
        }
#line 1093 "MatrixModule.cs"
        {
#line 1093 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1094 "MatrixModule.cs"
#line 1094 "MatrixModule.cs"
                double csharp2cuda_temp_478 = (eigenvalues)[index];
                if ((!(isfinite(csharp2cuda_temp_478))))
                {
#line 1094 "MatrixModule.cs"
#line 1094 "MatrixModule.cs"
                    int* csharp2cuda_temp_479 = &((output)->valid);
                    (*(csharp2cuda_temp_479) = 0);
                }
#line 1093 "MatrixModule.cs"
                int* csharp2cuda_temp_477 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
            }
        }
#line 1095 "MatrixModule.cs"
        return;
    }
#line 1098 "MatrixModule.cs"
    if (((opcode) == (34)))
#line 1099 "MatrixModule.cs"
    {
#line 1100 "MatrixModule.cs"
#line 1100 "MatrixModule.cs"
        int csharp2cuda_temp_480 = (first)->rows;
#line 1100 "MatrixModule.cs"
        int csharp2cuda_temp_481 = (first)->columns;
#line 1100 "MatrixModule.cs"
        bool csharp2cuda_temp_482;
#line 1100 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_480) > (csharp2cuda_temp_481))))
        {
#line 1100 "MatrixModule.cs"
            int csharp2cuda_temp_483 = (first)->columns;
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_482 = ((csharp2cuda_temp_483) > (20));
        }
        else
        {
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_482 = true;
        }
#line 1100 "MatrixModule.cs"
        bool csharp2cuda_temp_484;
#line 1100 "MatrixModule.cs"
        if (!(csharp2cuda_temp_482))
        {
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_484 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_484 = true;
        }
        if (csharp2cuda_temp_484)
#line 1101 "MatrixModule.cs"
        {
#line 1102 "MatrixModule.cs"
#line 1102 "MatrixModule.cs"
            int* csharp2cuda_temp_485 = &((output)->valid);
            (*(csharp2cuda_temp_485) = 0);
#line 1103 "MatrixModule.cs"
            return;
        }
#line 1105 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1106 "MatrixModule.cs"
        int csharp2cuda_temp_486 = (first)->count;
#line 1106 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_486);
#line 1107 "MatrixModule.cs"
        int csharp2cuda_temp_487 = (first)->rows;
#line 1107 "MatrixModule.cs"
        int row_mask = csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_487), 1);
#line 1108 "MatrixModule.cs"
        int csharp2cuda_temp_488 = (first)->columns;
#line 1108 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_488);
#line 1109 "MatrixModule.cs"
        int output_index = 0;
#line 1110 "MatrixModule.cs"
        {
#line 1110 "MatrixModule.cs"
            int column_mask = 1;
            while (true)
            {
                if (!(((column_mask) < (limit))))
                    break;
#line 1111 "MatrixModule.cs"
                {
#line 1112 "MatrixModule.cs"
#line 1112 "MatrixModule.cs"
                    int csharp2cuda_temp_490 = (first)->rows;
                    if (((mathblocks_pop_count(column_mask)) != (csharp2cuda_temp_490)))
                    {
#line 1113 "MatrixModule.cs"
                        goto csharp2cuda_for_continue_44;
                    }
#line 1114 "MatrixModule.cs"
#line 1116 "MatrixModule.cs"
                    int csharp2cuda_temp_491 = (first)->columns;
#line 1119 "MatrixModule.cs"
                    int csharp2cuda_temp_492 = (first)->rows;
                    mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_491, row_mask, column_mask, csharp2cuda_temp_492, submatrix);
#line 1123 "MatrixModule.cs"
                    int csharp2cuda_temp_493 = (first)->rows;
#line 1121 "MatrixModule.cs"
                    double minor = mathblocks_matrix_determinant(submatrix, csharp2cuda_temp_493, work);
#line 1126 "MatrixModule.cs"
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(output_index)), ((long long)(1)))))
                    {
#line 1127 "MatrixModule.cs"
#line 1127 "MatrixModule.cs"
                        double* csharp2cuda_temp_494 = &((result)[output_index]);
                        (*(csharp2cuda_temp_494) = minor);
                    }
#line 1128 "MatrixModule.cs"
#line 1128 "MatrixModule.cs"
                    int* csharp2cuda_temp_495 = &(output_index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_495));
                }
                csharp2cuda_for_continue_44:
#line 1110 "MatrixModule.cs"
                int* csharp2cuda_temp_489 = &(column_mask);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_489));
            }
        }
#line 1130 "MatrixModule.cs"
#line 1130 "MatrixModule.cs"
        bool csharp2cuda_temp_496 = mathblocks_set_vector_shape(output, output_index);
        if ((!(csharp2cuda_temp_496)))
        {
#line 1131 "MatrixModule.cs"
            return;
        }
#line 1132 "MatrixModule.cs"
        return;
    }
#line 1135 "MatrixModule.cs"
#line 1135 "MatrixModule.cs"
    bool csharp2cuda_temp_497;
#line 1135 "MatrixModule.cs"
    if (!(((opcode) == (35))))
    {
#line 1135 "MatrixModule.cs"
        csharp2cuda_temp_497 = ((opcode) == (36));
    }
    else
    {
#line 1135 "MatrixModule.cs"
        csharp2cuda_temp_497 = true;
    }
    if (csharp2cuda_temp_497)
#line 1136 "MatrixModule.cs"
    {
#line 1137 "MatrixModule.cs"
        int iterations = 0;
#line 1138 "MatrixModule.cs"
        int size = (first)->rows;
#line 1139 "MatrixModule.cs"
#line 1139 "MatrixModule.cs"
        int csharp2cuda_temp_498 = (first)->columns;
#line 1139 "MatrixModule.cs"
        bool csharp2cuda_temp_499;
#line 1139 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_498))))
        {
#line 1140 "MatrixModule.cs"
            double csharp2cuda_temp_500 = (second)->scalar_value;
#line 1140 "MatrixModule.cs"
            int* csharp2cuda_temp_501 = &(iterations);
#line 1140 "MatrixModule.cs"
            bool csharp2cuda_temp_502 = mathblocks_nonnegative_integer(csharp2cuda_temp_500, csharp2cuda_temp_501);
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_499 = (!(csharp2cuda_temp_502));
        }
        else
        {
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_499 = true;
        }
#line 1139 "MatrixModule.cs"
        bool csharp2cuda_temp_503;
#line 1139 "MatrixModule.cs"
        if (!(csharp2cuda_temp_499))
        {
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_503 = ((iterations) <= (0));
        }
        else
        {
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_503 = true;
        }
#line 1139 "MatrixModule.cs"
        bool csharp2cuda_temp_504;
#line 1139 "MatrixModule.cs"
        if (!(csharp2cuda_temp_503))
        {
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_504 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1139 "MatrixModule.cs"
            csharp2cuda_temp_504 = true;
        }
        if (csharp2cuda_temp_504)
#line 1142 "MatrixModule.cs"
        {
#line 1143 "MatrixModule.cs"
#line 1143 "MatrixModule.cs"
            int* csharp2cuda_temp_505 = &((output)->valid);
            (*(csharp2cuda_temp_505) = 0);
#line 1144 "MatrixModule.cs"
            return;
        }
#line 1146 "MatrixModule.cs"
        {
#line 1146 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
#line 1146 "MatrixModule.cs"
                int csharp2cuda_temp_507 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_507))))
                    break;
#line 1147 "MatrixModule.cs"
#line 1147 "MatrixModule.cs"
                double csharp2cuda_temp_508 = (a)[index];
                if (((csharp2cuda_temp_508) < (0.0)))
                {
#line 1147 "MatrixModule.cs"
#line 1147 "MatrixModule.cs"
                    int* csharp2cuda_temp_509 = &((output)->valid);
                    (*(csharp2cuda_temp_509) = 0);
                }
#line 1146 "MatrixModule.cs"
                int* csharp2cuda_temp_506 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_506));
            }
        }
#line 1148 "MatrixModule.cs"
#line 1148 "MatrixModule.cs"
        bool csharp2cuda_temp_510 = (output)->valid;
        if ((!(csharp2cuda_temp_510)))
        {
#line 1149 "MatrixModule.cs"
            return;
        }
#line 1150 "MatrixModule.cs"
#line 1150 "MatrixModule.cs"
        bool csharp2cuda_temp_511;
#line 1150 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1150 "MatrixModule.cs"
            bool csharp2cuda_temp_512 = mathblocks_set_vector_shape(output, size);
#line 1150 "MatrixModule.cs"
            csharp2cuda_temp_511 = (!(csharp2cuda_temp_512));
        }
        else
        {
#line 1150 "MatrixModule.cs"
            csharp2cuda_temp_511 = false;
        }
        if (csharp2cuda_temp_511)
        {
#line 1151 "MatrixModule.cs"
            return;
        }
#line 1152 "MatrixModule.cs"
        double* csharp2cuda_temp_513;
#line 1152 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1152 "MatrixModule.cs"
            csharp2cuda_temp_513 = result;
        }
        else
        {
#line 1152 "MatrixModule.cs"
            csharp2cuda_temp_513 = scratch;
        }
#line 1152 "MatrixModule.cs"
        double* vector = csharp2cuda_temp_513;
#line 1153 "MatrixModule.cs"
        double* csharp2cuda_temp_514;
#line 1153 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1153 "MatrixModule.cs"
            csharp2cuda_temp_514 = scratch;
        }
        else
        {
#line 1153 "MatrixModule.cs"
            csharp2cuda_temp_514 = csharp2cuda_pointer_add(scratch, size);
        }
#line 1153 "MatrixModule.cs"
        double* next = csharp2cuda_temp_514;
#line 1154 "MatrixModule.cs"
        double* csharp2cuda_temp_515;
#line 1154 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1154 "MatrixModule.cs"
            csharp2cuda_temp_515 = csharp2cuda_pointer_add(scratch, size);
        }
        else
        {
#line 1154 "MatrixModule.cs"
            csharp2cuda_temp_515 = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, 2));
        }
#line 1154 "MatrixModule.cs"
        double* products = csharp2cuda_temp_515;
#line 1155 "MatrixModule.cs"
        {
#line 1155 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1156 "MatrixModule.cs"
#line 1156 "MatrixModule.cs"
                double* csharp2cuda_temp_517 = &((vector)[index]);
#line 1156 "MatrixModule.cs"
                double csharp2cuda_temp_518 = __ddiv_rn(1.0, ((double)(size)));
                (*(csharp2cuda_temp_517) = csharp2cuda_temp_518);
#line 1155 "MatrixModule.cs"
                int* csharp2cuda_temp_516 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_516));
            }
        }
#line 1157 "MatrixModule.cs"
        {
#line 1157 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (iterations))))
                    break;
#line 1158 "MatrixModule.cs"
                {
#line 1159 "MatrixModule.cs"
                    {
#line 1159 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1160 "MatrixModule.cs"
                            {
#line 1161 "MatrixModule.cs"
                                double sum = 0.0;
#line 1162 "MatrixModule.cs"
                                {
#line 1162 "MatrixModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 1163 "MatrixModule.cs"
#line 1163 "MatrixModule.cs"
                                        double* csharp2cuda_temp_522 = &(sum);
#line 1163 "MatrixModule.cs"
                                        double csharp2cuda_temp_523 = *(csharp2cuda_temp_522);
#line 1163 "MatrixModule.cs"
                                        double csharp2cuda_temp_524 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1163 "MatrixModule.cs"
                                        double csharp2cuda_temp_525 = (vector)[column];
                                        (*(csharp2cuda_temp_522) = __dadd_rn(csharp2cuda_temp_523, __dmul_rn(csharp2cuda_temp_524, csharp2cuda_temp_525)));
#line 1162 "MatrixModule.cs"
                                        int* csharp2cuda_temp_521 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_521));
                                    }
                                }
#line 1164 "MatrixModule.cs"
#line 1164 "MatrixModule.cs"
                                double* csharp2cuda_temp_526 = &((next)[row]);
#line 1164 "MatrixModule.cs"
                                double csharp2cuda_temp_527 = (vector)[row];
                                (*(csharp2cuda_temp_526) = __dadd_rn(sum, csharp2cuda_temp_527));
                            }
#line 1159 "MatrixModule.cs"
                            int* csharp2cuda_temp_520 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_520));
                        }
                    }
#line 1166 "MatrixModule.cs"
                    double norm = mathblocks_compensated_sum(next, size);
#line 1167 "MatrixModule.cs"
                    {
#line 1167 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 1168 "MatrixModule.cs"
#line 1168 "MatrixModule.cs"
                            double* csharp2cuda_temp_529 = &((vector)[index]);
#line 1168 "MatrixModule.cs"
                            double csharp2cuda_temp_530 = (next)[index];
#line 1168 "MatrixModule.cs"
                            double csharp2cuda_temp_531 = __ddiv_rn(csharp2cuda_temp_530, norm);
                            (*(csharp2cuda_temp_529) = csharp2cuda_temp_531);
#line 1167 "MatrixModule.cs"
                            int* csharp2cuda_temp_528 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_528));
                        }
                    }
                }
#line 1157 "MatrixModule.cs"
                int* csharp2cuda_temp_519 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_519));
            }
        }
#line 1170 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1171 "MatrixModule.cs"
        {
#line 1172 "MatrixModule.cs"
            return;
        }
#line 1174 "MatrixModule.cs"
        {
#line 1174 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1175 "MatrixModule.cs"
                {
#line 1176 "MatrixModule.cs"
                    double sum = 0.0;
#line 1177 "MatrixModule.cs"
                    {
#line 1177 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1178 "MatrixModule.cs"
#line 1178 "MatrixModule.cs"
                            double* csharp2cuda_temp_534 = &(sum);
#line 1178 "MatrixModule.cs"
                            double csharp2cuda_temp_535 = *(csharp2cuda_temp_534);
#line 1178 "MatrixModule.cs"
                            double csharp2cuda_temp_536 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1178 "MatrixModule.cs"
                            double csharp2cuda_temp_537 = (vector)[column];
                            (*(csharp2cuda_temp_534) = __dadd_rn(csharp2cuda_temp_535, __dmul_rn(csharp2cuda_temp_536, csharp2cuda_temp_537)));
#line 1177 "MatrixModule.cs"
                            int* csharp2cuda_temp_533 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_533));
                        }
                    }
#line 1179 "MatrixModule.cs"
#line 1179 "MatrixModule.cs"
                    double* csharp2cuda_temp_538 = &((next)[row]);
                    (*(csharp2cuda_temp_538) = sum);
                }
#line 1174 "MatrixModule.cs"
                int* csharp2cuda_temp_532 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_532));
            }
        }
#line 1181 "MatrixModule.cs"
        {
#line 1181 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1182 "MatrixModule.cs"
#line 1182 "MatrixModule.cs"
                double* csharp2cuda_temp_540 = &((products)[index]);
#line 1182 "MatrixModule.cs"
                double csharp2cuda_temp_541 = (vector)[index];
#line 1182 "MatrixModule.cs"
                double csharp2cuda_temp_542 = (next)[index];
                (*(csharp2cuda_temp_540) = __dmul_rn(csharp2cuda_temp_541, csharp2cuda_temp_542));
#line 1181 "MatrixModule.cs"
                int* csharp2cuda_temp_539 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_539));
            }
        }
#line 1183 "MatrixModule.cs"
        double numerator = mathblocks_compensated_sum(products, size);
#line 1184 "MatrixModule.cs"
        {
#line 1184 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1185 "MatrixModule.cs"
#line 1185 "MatrixModule.cs"
                double* csharp2cuda_temp_544 = &((products)[index]);
#line 1185 "MatrixModule.cs"
                double csharp2cuda_temp_545 = (vector)[index];
#line 1185 "MatrixModule.cs"
                double csharp2cuda_temp_546 = (vector)[index];
                (*(csharp2cuda_temp_544) = __dmul_rn(csharp2cuda_temp_545, csharp2cuda_temp_546));
#line 1184 "MatrixModule.cs"
                int* csharp2cuda_temp_543 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_543));
            }
        }
#line 1186 "MatrixModule.cs"
        double denominator = mathblocks_compensated_sum(products, size);
#line 1187 "MatrixModule.cs"
#line 1187 "MatrixModule.cs"
        double* csharp2cuda_temp_547 = &((output)->scalar_value);
#line 1187 "MatrixModule.cs"
        double csharp2cuda_temp_548 = __ddiv_rn(numerator, denominator);
        (*(csharp2cuda_temp_547) = csharp2cuda_temp_548);
#line 1188 "MatrixModule.cs"
#line 1188 "MatrixModule.cs"
        double csharp2cuda_temp_549 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_549))))
        {
#line 1188 "MatrixModule.cs"
#line 1188 "MatrixModule.cs"
            int* csharp2cuda_temp_550 = &((output)->valid);
            (*(csharp2cuda_temp_550) = 0);
        }
#line 1189 "MatrixModule.cs"
        return;
    }
#line 1192 "MatrixModule.cs"
    if (((opcode) == (37)))
#line 1193 "MatrixModule.cs"
    {
#line 1194 "MatrixModule.cs"
        int size = (first)->rows;
#line 1195 "MatrixModule.cs"
#line 1195 "MatrixModule.cs"
        int csharp2cuda_temp_551 = (first)->columns;
#line 1195 "MatrixModule.cs"
        bool csharp2cuda_temp_552;
#line 1195 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_551))))
        {
#line 1195 "MatrixModule.cs"
            csharp2cuda_temp_552 = ((size) > (20));
        }
        else
        {
#line 1195 "MatrixModule.cs"
            csharp2cuda_temp_552 = true;
        }
#line 1195 "MatrixModule.cs"
        bool csharp2cuda_temp_553;
#line 1195 "MatrixModule.cs"
        if (!(csharp2cuda_temp_552))
        {
#line 1195 "MatrixModule.cs"
            csharp2cuda_temp_553 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1195 "MatrixModule.cs"
            csharp2cuda_temp_553 = true;
        }
        if (csharp2cuda_temp_553)
#line 1196 "MatrixModule.cs"
        {
#line 1197 "MatrixModule.cs"
#line 1197 "MatrixModule.cs"
            int* csharp2cuda_temp_554 = &((output)->valid);
            (*(csharp2cuda_temp_554) = 0);
#line 1198 "MatrixModule.cs"
            return;
        }
#line 1200 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, size);
#line 1201 "MatrixModule.cs"
#line 1201 "MatrixModule.cs"
        bool csharp2cuda_temp_555 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(limit, 1));
        if ((!(csharp2cuda_temp_555)))
        {
#line 1202 "MatrixModule.cs"
            return;
        }
#line 1203 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1204 "MatrixModule.cs"
        int csharp2cuda_temp_556 = (first)->count;
#line 1204 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_556);
#line 1205 "MatrixModule.cs"
        {
#line 1205 "MatrixModule.cs"
            int mask = 1;
            while (true)
            {
                if (!(((mask) < (limit))))
                    break;
#line 1206 "MatrixModule.cs"
                {
#line 1207 "MatrixModule.cs"
                    int order = mathblocks_pop_count(mask);
#line 1208 "MatrixModule.cs"
                    mathblocks_matrix_submatrix_from_masks(a, size, mask, mask, order, submatrix);
#line 1215 "MatrixModule.cs"
#line 1215 "MatrixModule.cs"
                    double* csharp2cuda_temp_558 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
#line 1215 "MatrixModule.cs"
                    double csharp2cuda_temp_559 = mathblocks_matrix_determinant(submatrix, order, work);
                    (*(csharp2cuda_temp_558) = csharp2cuda_temp_559);
                }
#line 1205 "MatrixModule.cs"
                int* csharp2cuda_temp_557 = &(mask);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_557));
            }
        }
#line 1217 "MatrixModule.cs"
        return;
    }
#line 1220 "MatrixModule.cs"
    if (((opcode) == (38)))
#line 1221 "MatrixModule.cs"
    {
#line 1222 "MatrixModule.cs"
        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1223 "MatrixModule.cs"
        {
#line 1224 "MatrixModule.cs"
#line 1224 "MatrixModule.cs"
            int* csharp2cuda_temp_560 = &((output)->valid);
            (*(csharp2cuda_temp_560) = 0);
#line 1225 "MatrixModule.cs"
            return;
        }
#line 1227 "MatrixModule.cs"
#line 1227 "MatrixModule.cs"
        double* csharp2cuda_temp_561 = &((output)->scalar_value);
#line 1229 "MatrixModule.cs"
        int csharp2cuda_temp_562 = (first)->rows;
#line 1230 "MatrixModule.cs"
        int csharp2cuda_temp_563 = (first)->columns;
#line 1227 "MatrixModule.cs"
        int csharp2cuda_temp_564 = mathblocks_matrix_rank(a, csharp2cuda_temp_562, csharp2cuda_temp_563, scratch);
        (*(csharp2cuda_temp_561) = ((double)(csharp2cuda_temp_564)));
#line 1232 "MatrixModule.cs"
        return;
    }
#line 1235 "MatrixModule.cs"
    if (((opcode) == (39)))
#line 1236 "MatrixModule.cs"
    {
#line 1237 "MatrixModule.cs"
        int retained = 0;
#line 1238 "MatrixModule.cs"
        int size = (first)->rows;
#line 1239 "MatrixModule.cs"
#line 1239 "MatrixModule.cs"
        int csharp2cuda_temp_565 = (first)->columns;
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_566;
#line 1239 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_565))))
        {
#line 1240 "MatrixModule.cs"
            double csharp2cuda_temp_567 = (second)->scalar_value;
#line 1240 "MatrixModule.cs"
            int* csharp2cuda_temp_568 = &(retained);
#line 1240 "MatrixModule.cs"
            bool csharp2cuda_temp_569 = mathblocks_nonnegative_integer(csharp2cuda_temp_567, csharp2cuda_temp_568);
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_566 = (!(csharp2cuda_temp_569));
        }
        else
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_566 = true;
        }
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_570;
#line 1239 "MatrixModule.cs"
        if (!(csharp2cuda_temp_566))
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_570 = ((retained) <= (0));
        }
        else
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_570 = true;
        }
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_571;
#line 1239 "MatrixModule.cs"
        if (!(csharp2cuda_temp_570))
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_571 = ((retained) >= (size));
        }
        else
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_571 = true;
        }
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_572;
#line 1239 "MatrixModule.cs"
        if (!(csharp2cuda_temp_571))
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_572 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_572 = true;
        }
        if (csharp2cuda_temp_572)
#line 1242 "MatrixModule.cs"
        {
#line 1243 "MatrixModule.cs"
#line 1243 "MatrixModule.cs"
            int* csharp2cuda_temp_573 = &((output)->valid);
            (*(csharp2cuda_temp_573) = 0);
#line 1244 "MatrixModule.cs"
            return;
        }
#line 1246 "MatrixModule.cs"
        int eliminated = csharp2cuda_i32_sub(size, retained);
#line 1247 "MatrixModule.cs"
        double* leading = scratch;
#line 1248 "MatrixModule.cs"
        double* upper = csharp2cuda_pointer_add(leading, csharp2cuda_i32_mul(retained, retained));
#line 1249 "MatrixModule.cs"
        double* lower = csharp2cuda_pointer_add(upper, csharp2cuda_i32_mul(retained, eliminated));
#line 1250 "MatrixModule.cs"
        double* trailing = csharp2cuda_pointer_add(lower, csharp2cuda_i32_mul(eliminated, retained));
#line 1251 "MatrixModule.cs"
        double* inverse = csharp2cuda_pointer_add(trailing, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1252 "MatrixModule.cs"
        double* augmented = csharp2cuda_pointer_add(inverse, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1253 "MatrixModule.cs"
        double* solution = csharp2cuda_pointer_add(augmented, csharp2cuda_i32_mul(eliminated, csharp2cuda_i32_add(eliminated, 1)));
#line 1254 "MatrixModule.cs"
        double* upper_inverse = csharp2cuda_pointer_add(solution, eliminated);
#line 1255 "MatrixModule.cs"
        double* product = csharp2cuda_pointer_add(upper_inverse, csharp2cuda_i32_mul(retained, eliminated));
#line 1256 "MatrixModule.cs"
        {
#line 1256 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1257 "MatrixModule.cs"
                {
#line 1258 "MatrixModule.cs"
                    {
#line 1258 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1259 "MatrixModule.cs"
                            {
#line 1260 "MatrixModule.cs"
                                double value = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1261 "MatrixModule.cs"
#line 1261 "MatrixModule.cs"
                                bool csharp2cuda_temp_576;
#line 1261 "MatrixModule.cs"
                                if (((row) < (retained)))
                                {
#line 1261 "MatrixModule.cs"
                                    csharp2cuda_temp_576 = ((column) < (retained));
                                }
                                else
                                {
#line 1261 "MatrixModule.cs"
                                    csharp2cuda_temp_576 = false;
                                }
                                if (csharp2cuda_temp_576)
                                {
#line 1262 "MatrixModule.cs"
#line 1262 "MatrixModule.cs"
                                    double* csharp2cuda_temp_577 = &((leading)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                    (*(csharp2cuda_temp_577) = value);
                                }
                                else
                                {
#line 1263 "MatrixModule.cs"
                                    if (((row) < (retained)))
                                    {
#line 1264 "MatrixModule.cs"
#line 1264 "MatrixModule.cs"
                                        double* csharp2cuda_temp_578 = &((upper)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column), retained)]);
                                        (*(csharp2cuda_temp_578) = value);
                                    }
                                    else
                                    {
#line 1265 "MatrixModule.cs"
                                        if (((column) < (retained)))
                                        {
#line 1266 "MatrixModule.cs"
#line 1266 "MatrixModule.cs"
                                            double* csharp2cuda_temp_579 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), retained), column)]);
                                            (*(csharp2cuda_temp_579) = value);
                                        }
                                        else
                                        {
#line 1268 "MatrixModule.cs"
#line 1268 "MatrixModule.cs"
                                            double* csharp2cuda_temp_580 = &((trailing)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), eliminated), column), retained)]);
                                            (*(csharp2cuda_temp_580) = value);
                                        }
                                    }
                                }
                            }
#line 1258 "MatrixModule.cs"
                            int* csharp2cuda_temp_575 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_575));
                        }
                    }
                }
#line 1256 "MatrixModule.cs"
                int* csharp2cuda_temp_574 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_574));
            }
        }
#line 1271 "MatrixModule.cs"
        {
#line 1271 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (eliminated))))
                    break;
#line 1272 "MatrixModule.cs"
                {
#line 1273 "MatrixModule.cs"
#line 1273 "MatrixModule.cs"
                    bool csharp2cuda_temp_582 = mathblocks_matrix_try_solve_basis(trailing, eliminated, column, augmented, solution);
                    if ((!(csharp2cuda_temp_582)))
#line 1279 "MatrixModule.cs"
                    {
#line 1280 "MatrixModule.cs"
#line 1280 "MatrixModule.cs"
                        int* csharp2cuda_temp_583 = &((output)->valid);
                        (*(csharp2cuda_temp_583) = 0);
#line 1281 "MatrixModule.cs"
                        return;
                    }
#line 1283 "MatrixModule.cs"
                    {
#line 1283 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (eliminated))))
                                break;
#line 1284 "MatrixModule.cs"
#line 1284 "MatrixModule.cs"
                            double* csharp2cuda_temp_585 = &((inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
#line 1284 "MatrixModule.cs"
                            double csharp2cuda_temp_586 = (solution)[row];
                            (*(csharp2cuda_temp_585) = csharp2cuda_temp_586);
#line 1283 "MatrixModule.cs"
                            int* csharp2cuda_temp_584 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_584));
                        }
                    }
                }
#line 1271 "MatrixModule.cs"
                int* csharp2cuda_temp_581 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_581));
            }
        }
#line 1286 "MatrixModule.cs"
        {
#line 1286 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1287 "MatrixModule.cs"
                {
#line 1288 "MatrixModule.cs"
                    {
#line 1288 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (eliminated))))
                                break;
#line 1289 "MatrixModule.cs"
                            {
#line 1290 "MatrixModule.cs"
                                double sum = 0.0;
#line 1291 "MatrixModule.cs"
                                {
#line 1291 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1292 "MatrixModule.cs"
#line 1292 "MatrixModule.cs"
                                        double* csharp2cuda_temp_590 = &(sum);
#line 1292 "MatrixModule.cs"
                                        double csharp2cuda_temp_591 = *(csharp2cuda_temp_590);
#line 1292 "MatrixModule.cs"
                                        double csharp2cuda_temp_592 = (upper)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1293 "MatrixModule.cs"
                                        double csharp2cuda_temp_593 = (inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, eliminated), column)];
                                        (*(csharp2cuda_temp_590) = __dadd_rn(csharp2cuda_temp_591, __dmul_rn(csharp2cuda_temp_592, csharp2cuda_temp_593)));
#line 1291 "MatrixModule.cs"
                                        int* csharp2cuda_temp_589 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_589));
                                    }
                                }
#line 1294 "MatrixModule.cs"
#line 1294 "MatrixModule.cs"
                                double* csharp2cuda_temp_594 = &((upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
                                (*(csharp2cuda_temp_594) = sum);
                            }
#line 1288 "MatrixModule.cs"
                            int* csharp2cuda_temp_588 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_588));
                        }
                    }
                }
#line 1286 "MatrixModule.cs"
                int* csharp2cuda_temp_587 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_587));
            }
        }
#line 1297 "MatrixModule.cs"
        {
#line 1297 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1298 "MatrixModule.cs"
                {
#line 1299 "MatrixModule.cs"
                    {
#line 1299 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (retained))))
                                break;
#line 1300 "MatrixModule.cs"
                            {
#line 1301 "MatrixModule.cs"
                                double sum = 0.0;
#line 1302 "MatrixModule.cs"
                                {
#line 1302 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1303 "MatrixModule.cs"
#line 1303 "MatrixModule.cs"
                                        double* csharp2cuda_temp_598 = &(sum);
#line 1303 "MatrixModule.cs"
                                        double csharp2cuda_temp_599 = *(csharp2cuda_temp_598);
#line 1303 "MatrixModule.cs"
                                        double csharp2cuda_temp_600 = (upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1304 "MatrixModule.cs"
                                        double csharp2cuda_temp_601 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, retained), column)];
                                        (*(csharp2cuda_temp_598) = __dadd_rn(csharp2cuda_temp_599, __dmul_rn(csharp2cuda_temp_600, csharp2cuda_temp_601)));
#line 1302 "MatrixModule.cs"
                                        int* csharp2cuda_temp_597 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_597));
                                    }
                                }
#line 1305 "MatrixModule.cs"
#line 1305 "MatrixModule.cs"
                                double* csharp2cuda_temp_602 = &((product)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                (*(csharp2cuda_temp_602) = sum);
                            }
#line 1299 "MatrixModule.cs"
                            int* csharp2cuda_temp_596 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_596));
                        }
                    }
                }
#line 1297 "MatrixModule.cs"
                int* csharp2cuda_temp_595 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_595));
            }
        }
#line 1308 "MatrixModule.cs"
#line 1308 "MatrixModule.cs"
        bool csharp2cuda_temp_603 = mathblocks_matrix_shape(output, retained, retained);
        if ((!(csharp2cuda_temp_603)))
        {
#line 1309 "MatrixModule.cs"
            return;
        }
#line 1310 "MatrixModule.cs"
        {
#line 1310 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(retained, retained)))))
                    break;
#line 1311 "MatrixModule.cs"
                {
#line 1312 "MatrixModule.cs"
#line 1312 "MatrixModule.cs"
                    double* csharp2cuda_temp_605 = &((result)[index]);
#line 1312 "MatrixModule.cs"
                    double csharp2cuda_temp_606 = (leading)[index];
#line 1312 "MatrixModule.cs"
                    double csharp2cuda_temp_607 = (product)[index];
                    (*(csharp2cuda_temp_605) = __dsub_rn(csharp2cuda_temp_606, csharp2cuda_temp_607));
#line 1313 "MatrixModule.cs"
#line 1313 "MatrixModule.cs"
                    double csharp2cuda_temp_608 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_608))))
                    {
#line 1313 "MatrixModule.cs"
#line 1313 "MatrixModule.cs"
                        int* csharp2cuda_temp_609 = &((output)->valid);
                        (*(csharp2cuda_temp_609) = 0);
                    }
                }
#line 1310 "MatrixModule.cs"
                int* csharp2cuda_temp_604 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_604));
            }
        }
#line 1315 "MatrixModule.cs"
        return;
    }
#line 1318 "MatrixModule.cs"
    if (((opcode) == (41)))
#line 1319 "MatrixModule.cs"
    {
#line 1320 "MatrixModule.cs"
        int size = (first)->rows;
#line 1321 "MatrixModule.cs"
#line 1321 "MatrixModule.cs"
        int csharp2cuda_temp_610 = (first)->columns;
#line 1321 "MatrixModule.cs"
        bool csharp2cuda_temp_611;
#line 1321 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_610))))
        {
#line 1321 "MatrixModule.cs"
            int csharp2cuda_temp_612 = (second)->count;
#line 1321 "MatrixModule.cs"
            csharp2cuda_temp_611 = ((csharp2cuda_temp_612) != (size));
        }
        else
        {
#line 1321 "MatrixModule.cs"
            csharp2cuda_temp_611 = true;
        }
#line 1321 "MatrixModule.cs"
        bool csharp2cuda_temp_613;
#line 1321 "MatrixModule.cs"
        if (!(csharp2cuda_temp_611))
        {
#line 1321 "MatrixModule.cs"
            csharp2cuda_temp_613 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1321 "MatrixModule.cs"
            csharp2cuda_temp_613 = true;
        }
        if (csharp2cuda_temp_613)
#line 1322 "MatrixModule.cs"
        {
#line 1323 "MatrixModule.cs"
#line 1323 "MatrixModule.cs"
            int* csharp2cuda_temp_614 = &((output)->valid);
            (*(csharp2cuda_temp_614) = 0);
#line 1324 "MatrixModule.cs"
            return;
        }
#line 1326 "MatrixModule.cs"
#line 1326 "MatrixModule.cs"
        bool csharp2cuda_temp_615 = mathblocks_set_vector_shape(output, size);
        if ((!(csharp2cuda_temp_615)))
        {
#line 1327 "MatrixModule.cs"
            return;
        }
#line 1328 "MatrixModule.cs"
#line 1328 "MatrixModule.cs"
        bool csharp2cuda_temp_616 = mathblocks_matrix_try_solve(a, b, size, scratch, result);
        if ((!(csharp2cuda_temp_616)))
        {
#line 1329 "MatrixModule.cs"
#line 1329 "MatrixModule.cs"
            int* csharp2cuda_temp_617 = &((output)->valid);
            (*(csharp2cuda_temp_617) = 0);
        }
#line 1330 "MatrixModule.cs"
        return;
    }
#line 1333 "MatrixModule.cs"
    if (((opcode) == (42)))
#line 1334 "MatrixModule.cs"
    {
#line 1335 "MatrixModule.cs"
        int iterations = 0;
#line 1336 "MatrixModule.cs"
#line 1336 "MatrixModule.cs"
        double csharp2cuda_temp_618 = (second)->scalar_value;
#line 1336 "MatrixModule.cs"
        int* csharp2cuda_temp_619 = &(iterations);
#line 1336 "MatrixModule.cs"
        bool csharp2cuda_temp_620 = mathblocks_nonnegative_integer(csharp2cuda_temp_618, csharp2cuda_temp_619);
#line 1336 "MatrixModule.cs"
        bool csharp2cuda_temp_621;
#line 1336 "MatrixModule.cs"
        if (!((!(csharp2cuda_temp_620))))
        {
#line 1336 "MatrixModule.cs"
            csharp2cuda_temp_621 = ((iterations) <= (0));
        }
        else
        {
#line 1336 "MatrixModule.cs"
            csharp2cuda_temp_621 = true;
        }
#line 1336 "MatrixModule.cs"
        bool csharp2cuda_temp_622;
#line 1336 "MatrixModule.cs"
        if (!(csharp2cuda_temp_621))
        {
#line 1336 "MatrixModule.cs"
            csharp2cuda_temp_622 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1336 "MatrixModule.cs"
            csharp2cuda_temp_622 = true;
        }
        if (csharp2cuda_temp_622)
#line 1338 "MatrixModule.cs"
        {
#line 1339 "MatrixModule.cs"
#line 1339 "MatrixModule.cs"
            int* csharp2cuda_temp_623 = &((output)->valid);
            (*(csharp2cuda_temp_623) = 0);
#line 1340 "MatrixModule.cs"
            return;
        }
#line 1342 "MatrixModule.cs"
        int size = (first)->columns;
#line 1343 "MatrixModule.cs"
        double* gram = scratch;
#line 1344 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(gram, csharp2cuda_i32_mul(size, size));
#line 1345 "MatrixModule.cs"
        double* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(size, size));
#line 1346 "MatrixModule.cs"
        {
#line 1346 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1347 "MatrixModule.cs"
                {
#line 1348 "MatrixModule.cs"
                    {
#line 1348 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1349 "MatrixModule.cs"
                            {
#line 1350 "MatrixModule.cs"
                                double sum = 0.0;
#line 1351 "MatrixModule.cs"
                                {
#line 1351 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
#line 1351 "MatrixModule.cs"
                                        int csharp2cuda_temp_627 = (first)->rows;
                                        if (!(((inner) < (csharp2cuda_temp_627))))
                                            break;
#line 1352 "MatrixModule.cs"
#line 1352 "MatrixModule.cs"
                                        double* csharp2cuda_temp_628 = &(sum);
#line 1352 "MatrixModule.cs"
                                        double csharp2cuda_temp_629 = *(csharp2cuda_temp_628);
#line 1352 "MatrixModule.cs"
                                        int csharp2cuda_temp_630 = (first)->columns;
#line 1352 "MatrixModule.cs"
                                        double csharp2cuda_temp_631 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_630), row)];
#line 1353 "MatrixModule.cs"
                                        int csharp2cuda_temp_632 = (first)->columns;
#line 1353 "MatrixModule.cs"
                                        double csharp2cuda_temp_633 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_632), column)];
                                        (*(csharp2cuda_temp_628) = __dadd_rn(csharp2cuda_temp_629, __dmul_rn(csharp2cuda_temp_631, csharp2cuda_temp_633)));
#line 1351 "MatrixModule.cs"
                                        int* csharp2cuda_temp_626 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_626));
                                    }
                                }
#line 1354 "MatrixModule.cs"
#line 1354 "MatrixModule.cs"
                                double* csharp2cuda_temp_634 = &((gram)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_634) = sum);
                            }
#line 1348 "MatrixModule.cs"
                            int* csharp2cuda_temp_625 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_625));
                        }
                    }
                }
#line 1346 "MatrixModule.cs"
                int* csharp2cuda_temp_624 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_624));
            }
        }
#line 1357 "MatrixModule.cs"
        mathblocks_matrix_symmetric_eigenvalues(gram, size, work, eigenvalues);
#line 1358 "MatrixModule.cs"
        double largest = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
#line 1359 "MatrixModule.cs"
        if (((largest) < (0.0)))
        {
#line 1359 "MatrixModule.cs"
#line 1359 "MatrixModule.cs"
            double* csharp2cuda_temp_635 = &(largest);
            (*(csharp2cuda_temp_635) = 0.0);
        }
#line 1360 "MatrixModule.cs"
#line 1360 "MatrixModule.cs"
        double* csharp2cuda_temp_636 = &((output)->scalar_value);
        (*(csharp2cuda_temp_636) = mathblocks_square_root(largest));
#line 1361 "MatrixModule.cs"
#line 1361 "MatrixModule.cs"
        double csharp2cuda_temp_637 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_637))))
        {
#line 1361 "MatrixModule.cs"
#line 1361 "MatrixModule.cs"
            int* csharp2cuda_temp_638 = &((output)->valid);
            (*(csharp2cuda_temp_638) = 0);
        }
    }
}

#line 249 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const double* values,
    int size,
    double* lower)
#line 254 "MatrixModule.cs"
{
#line 255 "MatrixModule.cs"
#line 255 "MatrixModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_matrix_is_symmetric(values, size, size);
    if ((!(csharp2cuda_temp_0)))
    {
#line 256 "MatrixModule.cs"
        return false;
    }
#line 257 "MatrixModule.cs"
    {
#line 257 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                break;
#line 258 "MatrixModule.cs"
#line 258 "MatrixModule.cs"
            double* csharp2cuda_temp_2 = &((lower)[index]);
            (*(csharp2cuda_temp_2) = 0.0);
#line 257 "MatrixModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 259 "MatrixModule.cs"
    {
#line 259 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 260 "MatrixModule.cs"
            {
#line 261 "MatrixModule.cs"
                {
#line 261 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) <= (row))))
                            break;
#line 262 "MatrixModule.cs"
                        {
#line 263 "MatrixModule.cs"
                            double sum = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 264 "MatrixModule.cs"
                            {
#line 264 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (column))))
                                        break;
#line 265 "MatrixModule.cs"
#line 265 "MatrixModule.cs"
                                    double* csharp2cuda_temp_6 = &(sum);
#line 265 "MatrixModule.cs"
                                    double csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 265 "MatrixModule.cs"
                                    double csharp2cuda_temp_8 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 265 "MatrixModule.cs"
                                    double csharp2cuda_temp_9 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), inner)];
                                    (*(csharp2cuda_temp_6) = __dsub_rn(csharp2cuda_temp_7, __dmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 264 "MatrixModule.cs"
                                    int* csharp2cuda_temp_5 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
                                }
                            }
#line 266 "MatrixModule.cs"
                            if (((row) == (column)))
#line 267 "MatrixModule.cs"
                            {
#line 268 "MatrixModule.cs"
                                if (((sum) <= (0.0)))
                                {
#line 269 "MatrixModule.cs"
                                    return false;
                                }
#line 270 "MatrixModule.cs"
#line 270 "MatrixModule.cs"
                                double* csharp2cuda_temp_10 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_10) = mathblocks_square_root(sum));
                            }
                            else
#line 273 "MatrixModule.cs"
                            {
#line 274 "MatrixModule.cs"
#line 274 "MatrixModule.cs"
                                double* csharp2cuda_temp_11 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 274 "MatrixModule.cs"
                                double csharp2cuda_temp_12 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), column)];
#line 274 "MatrixModule.cs"
                                double csharp2cuda_temp_13 = __ddiv_rn(sum, csharp2cuda_temp_12);
                                (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
                            }
                        }
#line 261 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 259 "MatrixModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 278 "MatrixModule.cs"
    return true;
}

#line 237 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const double* values, int rows, int columns)
#line 239 "MatrixModule.cs"
{
#line 240 "MatrixModule.cs"
    if (((rows) != (columns)))
    {
#line 241 "MatrixModule.cs"
        return false;
    }
#line 242 "MatrixModule.cs"
    {
#line 242 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 243 "MatrixModule.cs"
            {
#line 243 "MatrixModule.cs"
                int column = csharp2cuda_i32_add(row, 1);
                while (true)
                {
                    if (!(((column) < (columns))))
                        break;
#line 244 "MatrixModule.cs"
#line 244 "MatrixModule.cs"
                    double csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 244 "MatrixModule.cs"
                    double csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, columns), row)];
                    if (((csharp2cuda_temp_2) != (csharp2cuda_temp_3)))
                    {
#line 245 "MatrixModule.cs"
                        return false;
                    }
#line 243 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 242 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 246 "MatrixModule.cs"
    return true;
}

#line 386 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const double* left,
    const double* right,
    int size,
    double* destination)
#line 392 "MatrixModule.cs"
{
#line 393 "MatrixModule.cs"
    {
#line 393 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 394 "MatrixModule.cs"
            {
#line 395 "MatrixModule.cs"
                {
#line 395 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 396 "MatrixModule.cs"
                        {
#line 397 "MatrixModule.cs"
                            double sum = 0.0;
#line 398 "MatrixModule.cs"
                            {
#line 398 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (size))))
                                        break;
#line 399 "MatrixModule.cs"
#line 399 "MatrixModule.cs"
                                    double* csharp2cuda_temp_3 = &(sum);
#line 399 "MatrixModule.cs"
                                    double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 399 "MatrixModule.cs"
                                    double csharp2cuda_temp_5 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 399 "MatrixModule.cs"
                                    double csharp2cuda_temp_6 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, size), column)];
                                    (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, __dmul_rn(csharp2cuda_temp_5, csharp2cuda_temp_6)));
#line 398 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
#line 400 "MatrixModule.cs"
#line 400 "MatrixModule.cs"
                            double* csharp2cuda_temp_7 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                            (*(csharp2cuda_temp_7) = sum);
                        }
#line 395 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 393 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 352 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const double* source, int rows, int columns, double* work)
#line 354 "MatrixModule.cs"
{
#line 355 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(rows, columns));
#line 356 "MatrixModule.cs"
    int rank = 0;
#line 357 "MatrixModule.cs"
    int pivot_column = 0;
#line 358 "MatrixModule.cs"
    while (true)
    {
#line 358 "MatrixModule.cs"
        bool csharp2cuda_temp_0;
#line 358 "MatrixModule.cs"
        if (((rank) < (rows)))
        {
#line 358 "MatrixModule.cs"
            csharp2cuda_temp_0 = ((pivot_column) < (columns));
        }
        else
        {
#line 358 "MatrixModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 359 "MatrixModule.cs"
        {
#line 360 "MatrixModule.cs"
            int pivot_row = rank;
#line 361 "MatrixModule.cs"
            {
#line 361 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 362 "MatrixModule.cs"
#line 362 "MatrixModule.cs"
                    double csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 363 "MatrixModule.cs"
                    double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
                    if (((fabs(csharp2cuda_temp_2)) > (fabs(csharp2cuda_temp_3))))
#line 364 "MatrixModule.cs"
                    {
#line 365 "MatrixModule.cs"
#line 365 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(pivot_row);
                        (*(csharp2cuda_temp_4) = row);
                    }
#line 361 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 367 "MatrixModule.cs"
#line 367 "MatrixModule.cs"
            double csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
            if (((csharp2cuda_temp_5) == (0.0)))
#line 368 "MatrixModule.cs"
            {
#line 369 "MatrixModule.cs"
#line 369 "MatrixModule.cs"
                int* csharp2cuda_temp_6 = &(pivot_column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 370 "MatrixModule.cs"
                continue;
            }
#line 372 "MatrixModule.cs"
            mathblocks_matrix_swap_rows(work, columns, rank, pivot_row);
#line 373 "MatrixModule.cs"
            double pivot = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), pivot_column)];
#line 374 "MatrixModule.cs"
            {
#line 374 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 375 "MatrixModule.cs"
                    {
#line 376 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 376 "MatrixModule.cs"
                        double scale = __ddiv_rn(csharp2cuda_temp_8, pivot);
#line 377 "MatrixModule.cs"
                        {
#line 377 "MatrixModule.cs"
                            int column = pivot_column;
                            while (true)
                            {
                                if (!(((column) < (columns))))
                                    break;
#line 378 "MatrixModule.cs"
#line 378 "MatrixModule.cs"
                                double* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 378 "MatrixModule.cs"
                                double csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 378 "MatrixModule.cs"
                                double csharp2cuda_temp_12 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), column)];
                                (*(csharp2cuda_temp_10) = __dsub_rn(csharp2cuda_temp_11, __dmul_rn(scale, csharp2cuda_temp_12)));
#line 377 "MatrixModule.cs"
                                int* csharp2cuda_temp_9 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                            }
                        }
                    }
#line 374 "MatrixModule.cs"
                    int* csharp2cuda_temp_7 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                }
            }
#line 380 "MatrixModule.cs"
#line 380 "MatrixModule.cs"
            int* csharp2cuda_temp_13 = &(rank);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 381 "MatrixModule.cs"
#line 381 "MatrixModule.cs"
            int* csharp2cuda_temp_14 = &(pivot_column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 383 "MatrixModule.cs"
    return rank;
}

#line 56 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns)
#line 58 "MatrixModule.cs"
{
#line 59 "MatrixModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 60 "MatrixModule.cs"
    bool csharp2cuda_temp_0;
#line 60 "MatrixModule.cs"
    if (((rows) > (0)))
    {
#line 60 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((columns) > (0));
    }
    else
    {
#line 60 "MatrixModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 60 "MatrixModule.cs"
    bool csharp2cuda_temp_1;
#line 60 "MatrixModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 60 "MatrixModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 60 "MatrixModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 60 "MatrixModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 61 "MatrixModule.cs"
    if (((threadIdx.x) == (0)))
#line 62 "MatrixModule.cs"
    {
#line 63 "MatrixModule.cs"
#line 63 "MatrixModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 64 "MatrixModule.cs"
#line 64 "MatrixModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 65 "MatrixModule.cs"
#line 65 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 65 "MatrixModule.cs"
        int csharp2cuda_temp_5;
#line 65 "MatrixModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 65 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 65 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 66 "MatrixModule.cs"
        if ((!(fits)))
        {
#line 67 "MatrixModule.cs"
#line 67 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 69 "MatrixModule.cs"
    return fits;
}

#line 417 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const double* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    double* destination)
#line 425 "MatrixModule.cs"
{
#line 426 "MatrixModule.cs"
    int output_row = 0;
#line 427 "MatrixModule.cs"
    {
#line 427 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (31))))
                break;
#line 428 "MatrixModule.cs"
            {
#line 429 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(row_mask, csharp2cuda_i32_shl(1, row))) == (0)))
                {
#line 430 "MatrixModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 431 "MatrixModule.cs"
                int output_column = 0;
#line 432 "MatrixModule.cs"
                {
#line 432 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (31))))
                            break;
#line 433 "MatrixModule.cs"
                        {
#line 434 "MatrixModule.cs"
                            if (((csharp2cuda_i32_and(column_mask, csharp2cuda_i32_shl(1, column))) == (0)))
                            {
#line 435 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 436 "MatrixModule.cs"
#line 436 "MatrixModule.cs"
                            double* csharp2cuda_temp_2 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(output_row, order), output_column)]);
#line 437 "MatrixModule.cs"
                            double csharp2cuda_temp_3 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, source_columns), column)];
                            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 438 "MatrixModule.cs"
#line 438 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(output_column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                        }
                        csharp2cuda_for_continue_0:
#line 432 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 440 "MatrixModule.cs"
#line 440 "MatrixModule.cs"
                int* csharp2cuda_temp_5 = &(output_row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
            csharp2cuda_for_continue_1:
#line 427 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 87 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    double* values,
    int columns,
    int left,
    int right)
#line 93 "MatrixModule.cs"
{
#line 94 "MatrixModule.cs"
    if (((left) == (right)))
    {
#line 95 "MatrixModule.cs"
        return;
    }
#line 96 "MatrixModule.cs"
    {
#line 96 "MatrixModule.cs"
        int column = 0;
        while (true)
        {
            if (!(((column) < (columns))))
                break;
#line 97 "MatrixModule.cs"
            {
#line 98 "MatrixModule.cs"
                double temporary = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)];
#line 99 "MatrixModule.cs"
#line 99 "MatrixModule.cs"
                double* csharp2cuda_temp_1 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)]);
#line 99 "MatrixModule.cs"
                double csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 100 "MatrixModule.cs"
#line 100 "MatrixModule.cs"
                double* csharp2cuda_temp_3 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)]);
                (*(csharp2cuda_temp_3) = temporary);
            }
#line 96 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 281 "MatrixModule.cs"
__device__ void mathblocks_matrix_symmetric_eigenvalues(
    const double* source,
    int size,
    double* work,
    double* eigenvalues)
#line 287 "MatrixModule.cs"
{
#line 288 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 289 "MatrixModule.cs"
    {
#line 289 "MatrixModule.cs"
        int iteration = 0;
        while (true)
        {
            if (!(((iteration) < (csharp2cuda_i32_mul(csharp2cuda_i32_mul(64, size), size)))))
                break;
#line 290 "MatrixModule.cs"
            {
#line 291 "MatrixModule.cs"
                int pivot_row = 0;
#line 292 "MatrixModule.cs"
                int pivot_column = 0;
#line 293 "MatrixModule.cs"
                double largest = 0.0;
#line 294 "MatrixModule.cs"
                {
#line 294 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 295 "MatrixModule.cs"
                        {
#line 296 "MatrixModule.cs"
                            {
#line 296 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(row, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 297 "MatrixModule.cs"
                                    {
#line 298 "MatrixModule.cs"
                                        double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 298 "MatrixModule.cs"
                                        double magnitude = fabs(csharp2cuda_temp_3);
#line 299 "MatrixModule.cs"
                                        if (((magnitude) <= (largest)))
                                        {
#line 300 "MatrixModule.cs"
                                            goto csharp2cuda_for_continue_0;
                                        }
#line 301 "MatrixModule.cs"
#line 301 "MatrixModule.cs"
                                        double* csharp2cuda_temp_4 = &(largest);
                                        (*(csharp2cuda_temp_4) = magnitude);
#line 302 "MatrixModule.cs"
#line 302 "MatrixModule.cs"
                                        int* csharp2cuda_temp_5 = &(pivot_row);
                                        (*(csharp2cuda_temp_5) = row);
#line 303 "MatrixModule.cs"
#line 303 "MatrixModule.cs"
                                        int* csharp2cuda_temp_6 = &(pivot_column);
                                        (*(csharp2cuda_temp_6) = column);
                                    }
                                    csharp2cuda_for_continue_0:
#line 296 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
                        }
#line 294 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 306 "MatrixModule.cs"
                if (((largest) == (0.0)))
                {
#line 307 "MatrixModule.cs"
                    break;
                }
#line 309 "MatrixModule.cs"
                double csharp2cuda_temp_7 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 310 "MatrixModule.cs"
                double csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 311 "MatrixModule.cs"
                double csharp2cuda_temp_9 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 308 "MatrixModule.cs"
                double angle = __dmul_rn(0.5, mathblocks_arc_tangent_2(__dmul_rn(2.0, csharp2cuda_temp_7), __dsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 312 "MatrixModule.cs"
                double cosine = mathblocks_cosine(angle);
#line 313 "MatrixModule.cs"
                double sine = mathblocks_sine(angle);
#line 314 "MatrixModule.cs"
                double aa = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 315 "MatrixModule.cs"
                double bb = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 316 "MatrixModule.cs"
                double ab = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 317 "MatrixModule.cs"
#line 317 "MatrixModule.cs"
                double* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)]);
                (*(csharp2cuda_temp_10) = __dadd_rn(__dsub_rn(__dmul_rn(__dmul_rn(cosine, cosine), aa), __dmul_rn(__dmul_rn(__dmul_rn(2.0, sine), cosine), ab)), __dmul_rn(__dmul_rn(sine, sine), bb)));
#line 319 "MatrixModule.cs"
#line 319 "MatrixModule.cs"
                double* csharp2cuda_temp_11 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)]);
                (*(csharp2cuda_temp_11) = __dadd_rn(__dadd_rn(__dmul_rn(__dmul_rn(sine, sine), aa), __dmul_rn(__dmul_rn(__dmul_rn(2.0, sine), cosine), ab)), __dmul_rn(__dmul_rn(cosine, cosine), bb)));
#line 321 "MatrixModule.cs"
#line 321 "MatrixModule.cs"
                double* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)]);
                (*(csharp2cuda_temp_12) = 0.0);
#line 322 "MatrixModule.cs"
#line 322 "MatrixModule.cs"
                double* csharp2cuda_temp_13 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_row)]);
                (*(csharp2cuda_temp_13) = 0.0);
#line 323 "MatrixModule.cs"
                {
#line 323 "MatrixModule.cs"
                    int other = 0;
                    while (true)
                    {
                        if (!(((other) < (size))))
                            break;
#line 324 "MatrixModule.cs"
                        {
#line 325 "MatrixModule.cs"
#line 325 "MatrixModule.cs"
                            bool csharp2cuda_temp_15;
#line 325 "MatrixModule.cs"
                            if (!(((other) == (pivot_row))))
                            {
#line 325 "MatrixModule.cs"
                                csharp2cuda_temp_15 = ((other) == (pivot_column));
                            }
                            else
                            {
#line 325 "MatrixModule.cs"
                                csharp2cuda_temp_15 = true;
                            }
                            if (csharp2cuda_temp_15)
                            {
#line 326 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_2;
                            }
#line 327 "MatrixModule.cs"
                            double first = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)];
#line 328 "MatrixModule.cs"
                            double second = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)];
#line 329 "MatrixModule.cs"
                            double first_value = __dsub_rn(__dmul_rn(cosine, first), __dmul_rn(sine, second));
#line 330 "MatrixModule.cs"
                            double second_value = __dadd_rn(__dmul_rn(sine, first), __dmul_rn(cosine, second));
#line 331 "MatrixModule.cs"
#line 331 "MatrixModule.cs"
                            double* csharp2cuda_temp_16 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)]);
                            (*(csharp2cuda_temp_16) = first_value);
#line 332 "MatrixModule.cs"
#line 332 "MatrixModule.cs"
                            double* csharp2cuda_temp_17 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), other)]);
                            (*(csharp2cuda_temp_17) = first_value);
#line 333 "MatrixModule.cs"
#line 333 "MatrixModule.cs"
                            double* csharp2cuda_temp_18 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)]);
                            (*(csharp2cuda_temp_18) = second_value);
#line 334 "MatrixModule.cs"
#line 334 "MatrixModule.cs"
                            double* csharp2cuda_temp_19 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), other)]);
                            (*(csharp2cuda_temp_19) = second_value);
                        }
                        csharp2cuda_for_continue_2:
#line 323 "MatrixModule.cs"
                        int* csharp2cuda_temp_14 = &(other);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                    }
                }
            }
#line 289 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(iteration);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 337 "MatrixModule.cs"
    {
#line 337 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (size))))
                break;
#line 338 "MatrixModule.cs"
#line 338 "MatrixModule.cs"
            double* csharp2cuda_temp_21 = &((eigenvalues)[index]);
#line 338 "MatrixModule.cs"
            double csharp2cuda_temp_22 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
            (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 337 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 339 "MatrixModule.cs"
    {
#line 339 "MatrixModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (size))))
                break;
#line 340 "MatrixModule.cs"
            {
#line 341 "MatrixModule.cs"
                double value = (eigenvalues)[index];
#line 342 "MatrixModule.cs"
                int position = index;
#line 343 "MatrixModule.cs"
                while (true)
                {
#line 343 "MatrixModule.cs"
                    bool csharp2cuda_temp_24;
#line 343 "MatrixModule.cs"
                    if (((position) > (0)))
                    {
#line 343 "MatrixModule.cs"
                        double csharp2cuda_temp_25 = (eigenvalues)[csharp2cuda_i32_sub(position, 1)];
#line 343 "MatrixModule.cs"
                        csharp2cuda_temp_24 = ((csharp2cuda_temp_25) > (value));
                    }
                    else
                    {
#line 343 "MatrixModule.cs"
                        csharp2cuda_temp_24 = false;
                    }
                    if (!(csharp2cuda_temp_24))
                        break;
#line 344 "MatrixModule.cs"
                    {
#line 345 "MatrixModule.cs"
#line 345 "MatrixModule.cs"
                        double* csharp2cuda_temp_26 = &((eigenvalues)[position]);
#line 345 "MatrixModule.cs"
                        double csharp2cuda_temp_27 = (eigenvalues)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
#line 346 "MatrixModule.cs"
#line 346 "MatrixModule.cs"
                        int* csharp2cuda_temp_28 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_28));
                    }
                }
#line 348 "MatrixModule.cs"
#line 348 "MatrixModule.cs"
                double* csharp2cuda_temp_29 = &((eigenvalues)[position]);
                (*(csharp2cuda_temp_29) = value);
            }
#line 339 "MatrixModule.cs"
            int* csharp2cuda_temp_23 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
        }
    }
}

#line 137 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const double* matrix,
    const double* right,
    int size,
    double* augmented,
    double* solution)
#line 144 "MatrixModule.cs"
{
#line 145 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 146 "MatrixModule.cs"
    {
#line 146 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 147 "MatrixModule.cs"
            {
#line 148 "MatrixModule.cs"
                {
#line 148 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 149 "MatrixModule.cs"
#line 149 "MatrixModule.cs"
                        double* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 149 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 148 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 150 "MatrixModule.cs"
#line 150 "MatrixModule.cs"
                double* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 150 "MatrixModule.cs"
                double csharp2cuda_temp_5 = (right)[row];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 146 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 152 "MatrixModule.cs"
    {
#line 152 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 153 "MatrixModule.cs"
            {
#line 154 "MatrixModule.cs"
                int pivot_row = pivot;
#line 155 "MatrixModule.cs"
                {
#line 155 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 156 "MatrixModule.cs"
#line 156 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 157 "MatrixModule.cs"
                        double csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabs(csharp2cuda_temp_8)) > (fabs(csharp2cuda_temp_9))))
#line 158 "MatrixModule.cs"
                        {
#line 159 "MatrixModule.cs"
#line 159 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 155 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 161 "MatrixModule.cs"
#line 161 "MatrixModule.cs"
                double csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0)))
                {
#line 162 "MatrixModule.cs"
                    return false;
                }
#line 163 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 164 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 165 "MatrixModule.cs"
                double diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 166 "MatrixModule.cs"
                {
#line 166 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 167 "MatrixModule.cs"
#line 167 "MatrixModule.cs"
                        double* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 167 "MatrixModule.cs"
                        double csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __ddiv_rn(csharp2cuda_temp_14, diagonal));
#line 166 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 168 "MatrixModule.cs"
                {
#line 168 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 169 "MatrixModule.cs"
                        {
#line 170 "MatrixModule.cs"
                            if (((row) == (pivot)))
                            {
#line 171 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 172 "MatrixModule.cs"
                            double scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 173 "MatrixModule.cs"
                            {
#line 173 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 174 "MatrixModule.cs"
#line 174 "MatrixModule.cs"
                                    double* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 174 "MatrixModule.cs"
                                    double csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 175 "MatrixModule.cs"
                                    double csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __dsub_rn(csharp2cuda_temp_18, __dmul_rn(scale, csharp2cuda_temp_19)));
#line 173 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 168 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 152 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 178 "MatrixModule.cs"
    {
#line 178 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 179 "MatrixModule.cs"
            {
#line 180 "MatrixModule.cs"
#line 180 "MatrixModule.cs"
                double* csharp2cuda_temp_21 = &((solution)[row]);
#line 180 "MatrixModule.cs"
                double csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 181 "MatrixModule.cs"
#line 181 "MatrixModule.cs"
                double csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 182 "MatrixModule.cs"
                    return false;
                }
            }
#line 178 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 184 "MatrixModule.cs"
    return true;
}

#line 187 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const double* matrix,
    int size,
    int basis,
    double* augmented,
    double* solution)
#line 194 "MatrixModule.cs"
{
#line 195 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 196 "MatrixModule.cs"
    {
#line 196 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 197 "MatrixModule.cs"
            {
#line 198 "MatrixModule.cs"
                {
#line 198 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 199 "MatrixModule.cs"
#line 199 "MatrixModule.cs"
                        double* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 199 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 198 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 200 "MatrixModule.cs"
#line 200 "MatrixModule.cs"
                double* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 200 "MatrixModule.cs"
                double csharp2cuda_temp_5;
#line 200 "MatrixModule.cs"
                if (((row) == (basis)))
                {
#line 200 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 1.0;
                }
                else
                {
#line 200 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 0.0;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 196 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 202 "MatrixModule.cs"
    {
#line 202 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 203 "MatrixModule.cs"
            {
#line 204 "MatrixModule.cs"
                int pivot_row = pivot;
#line 205 "MatrixModule.cs"
                {
#line 205 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 206 "MatrixModule.cs"
#line 206 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 207 "MatrixModule.cs"
                        double csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabs(csharp2cuda_temp_8)) > (fabs(csharp2cuda_temp_9))))
#line 208 "MatrixModule.cs"
                        {
#line 209 "MatrixModule.cs"
#line 209 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 205 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 211 "MatrixModule.cs"
#line 211 "MatrixModule.cs"
                double csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0)))
                {
#line 212 "MatrixModule.cs"
                    return false;
                }
#line 213 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 214 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 215 "MatrixModule.cs"
                double diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 216 "MatrixModule.cs"
                {
#line 216 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 217 "MatrixModule.cs"
#line 217 "MatrixModule.cs"
                        double* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 217 "MatrixModule.cs"
                        double csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __ddiv_rn(csharp2cuda_temp_14, diagonal));
#line 216 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 218 "MatrixModule.cs"
                {
#line 218 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 219 "MatrixModule.cs"
                        {
#line 220 "MatrixModule.cs"
                            if (((row) == (pivot)))
                            {
#line 221 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 222 "MatrixModule.cs"
                            double scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 223 "MatrixModule.cs"
                            {
#line 223 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 224 "MatrixModule.cs"
#line 224 "MatrixModule.cs"
                                    double* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 224 "MatrixModule.cs"
                                    double csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 225 "MatrixModule.cs"
                                    double csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __dsub_rn(csharp2cuda_temp_18, __dmul_rn(scale, csharp2cuda_temp_19)));
#line 223 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 218 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 202 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 228 "MatrixModule.cs"
    {
#line 228 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 229 "MatrixModule.cs"
            {
#line 230 "MatrixModule.cs"
#line 230 "MatrixModule.cs"
                double* csharp2cuda_temp_21 = &((solution)[row]);
#line 230 "MatrixModule.cs"
                double csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 231 "MatrixModule.cs"
#line 231 "MatrixModule.cs"
                double csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 232 "MatrixModule.cs"
                    return false;
                }
            }
#line 228 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 234 "MatrixModule.cs"
    return true;
}

#line 405 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value)
#line 407 "MatrixModule.cs"
{
#line 408 "MatrixModule.cs"
    int count = 0;
#line 409 "MatrixModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 410 "MatrixModule.cs"
        {
#line 411 "MatrixModule.cs"
#line 411 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(count);
#line 411 "MatrixModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 412 "MatrixModule.cs"
#line 412 "MatrixModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 412 "MatrixModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 414 "MatrixModule.cs"
    return count;
}