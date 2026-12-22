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

#line 75 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right);

#line 83 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const double* source, double* destination, int count);

#line 107 "MatrixModule.cs"
__device__ double mathblocks_matrix_determinant(
    const double* source,
    int size,
    double* work);

#line 445 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 252 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const double* values,
    int size,
    double* lower);

#line 240 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const double* values, int rows, int columns);

#line 387 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const double* left,
    const double* right,
    int size,
    double* destination);

#line 353 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const double* source, int rows, int columns, double* work);

#line 59 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns);

#line 418 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const double* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    double* destination);

#line 90 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    double* values,
    int columns,
    int left,
    int right);

#line 287 "MatrixModule.cs"
__device__ void mathblocks_matrix_symmetric_eigenvalues(
    const double* source,
    int size,
    double* work,
    double* eigenvalues,
    double* buffer);

#line 140 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const double* matrix,
    const double* right,
    int size,
    double* augmented,
    double* solution);

#line 190 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const double* matrix,
    int size,
    int basis,
    double* augmented,
    double* solution);

#line 406 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value);

#line 75 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right)
#line 79 "MatrixModule.cs"
{
#line 80 "MatrixModule.cs"
#line 80 "MatrixModule.cs"
    int csharp2cuda_temp_0 = (left)->rows;
#line 80 "MatrixModule.cs"
    int csharp2cuda_temp_1 = (right)->rows;
#line 80 "MatrixModule.cs"
    bool csharp2cuda_temp_2;
#line 80 "MatrixModule.cs"
    if (((csharp2cuda_temp_0) == (csharp2cuda_temp_1)))
    {
#line 80 "MatrixModule.cs"
        int csharp2cuda_temp_3 = (left)->columns;
#line 80 "MatrixModule.cs"
        int csharp2cuda_temp_4 = (right)->columns;
#line 80 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_3) == (csharp2cuda_temp_4));
    }
    else
    {
#line 80 "MatrixModule.cs"
        csharp2cuda_temp_2 = false;
    }
    return csharp2cuda_temp_2;
}

#line 83 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const double* source, double* destination, int count)
#line 85 "MatrixModule.cs"
{
#line 86 "MatrixModule.cs"
    {
#line 86 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 87 "MatrixModule.cs"
#line 87 "MatrixModule.cs"
            double* csharp2cuda_temp_1 = &((destination)[index]);
#line 87 "MatrixModule.cs"
            double csharp2cuda_temp_2 = (source)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 86 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 107 "MatrixModule.cs"
__device__ double mathblocks_matrix_determinant(
    const double* source,
    int size,
    double* work)
#line 112 "MatrixModule.cs"
{
#line 113 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 114 "MatrixModule.cs"
    double determinant = 1.0;
#line 115 "MatrixModule.cs"
    {
#line 115 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 116 "MatrixModule.cs"
            {
#line 117 "MatrixModule.cs"
                int pivot_row = pivot;
#line 118 "MatrixModule.cs"
                {
#line 118 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 119 "MatrixModule.cs"
#line 119 "MatrixModule.cs"
                        double csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 119 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                        if (((fabs(csharp2cuda_temp_2)) > (fabs(csharp2cuda_temp_3))))
                        {
#line 120 "MatrixModule.cs"
#line 120 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(pivot_row);
                            (*(csharp2cuda_temp_4) = row);
                        }
#line 118 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 121 "MatrixModule.cs"
#line 121 "MatrixModule.cs"
                double csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                if (((csharp2cuda_temp_5) == (0.0)))
                {
#line 122 "MatrixModule.cs"
                    return 0.0;
                }
#line 123 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
#line 124 "MatrixModule.cs"
                {
#line 125 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(work, size, pivot, pivot_row);
#line 126 "MatrixModule.cs"
#line 126 "MatrixModule.cs"
                    double* csharp2cuda_temp_6 = &(determinant);
                    (*(csharp2cuda_temp_6) = (-(determinant)));
                }
#line 128 "MatrixModule.cs"
                double diagonal = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), pivot)];
#line 129 "MatrixModule.cs"
#line 129 "MatrixModule.cs"
                double* csharp2cuda_temp_7 = &(determinant);
#line 129 "MatrixModule.cs"
                double csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = __dmul_rn(csharp2cuda_temp_8, diagonal));
#line 130 "MatrixModule.cs"
                {
#line 130 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 131 "MatrixModule.cs"
                        {
#line 132 "MatrixModule.cs"
                            double csharp2cuda_temp_10 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 132 "MatrixModule.cs"
                            double scale = __ddiv_rn(csharp2cuda_temp_10, diagonal);
#line 133 "MatrixModule.cs"
                            {
#line 133 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(pivot, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 134 "MatrixModule.cs"
#line 134 "MatrixModule.cs"
                                    double* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 134 "MatrixModule.cs"
                                    double csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 134 "MatrixModule.cs"
                                    double csharp2cuda_temp_14 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), column)];
                                    (*(csharp2cuda_temp_12) = __dsub_rn(csharp2cuda_temp_13, __dmul_rn(scale, csharp2cuda_temp_14)));
#line 133 "MatrixModule.cs"
                                    int* csharp2cuda_temp_11 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                                }
                            }
                        }
#line 130 "MatrixModule.cs"
                        int* csharp2cuda_temp_9 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
            }
#line 115 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 137 "MatrixModule.cs"
    return determinant;
}

#line 445 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 451 "MatrixModule.cs"
{
#line 452 "MatrixModule.cs"
    int thread = threadIdx.x;
#line 453 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 453 "MatrixModule.cs"
    if (((input_count) > (0)))
    {
#line 453 "MatrixModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 453 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 453 "MatrixModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 454 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 454 "MatrixModule.cs"
    if (((input_count) > (1)))
    {
#line 454 "MatrixModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 454 "MatrixModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 454 "MatrixModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 455 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 455 "MatrixModule.cs"
    if (((input_count) > (2)))
    {
#line 455 "MatrixModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 455 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 455 "MatrixModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 456 "MatrixModule.cs"
    if (((thread) == (0)))
#line 457 "MatrixModule.cs"
    {
#line 458 "MatrixModule.cs"
#line 458 "MatrixModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 459 "MatrixModule.cs"
#line 459 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 460 "MatrixModule.cs"
#line 460 "MatrixModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 461 "MatrixModule.cs"
#line 461 "MatrixModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 462 "MatrixModule.cs"
#line 462 "MatrixModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 463 "MatrixModule.cs"
#line 463 "MatrixModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
        (*(csharp2cuda_temp_8) = 1);
#line 464 "MatrixModule.cs"
        {
#line 464 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 465 "MatrixModule.cs"
#line 465 "MatrixModule.cs"
                MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 465 "MatrixModule.cs"
                bool csharp2cuda_temp_11;
#line 465 "MatrixModule.cs"
                if (!(((((void*)(csharp2cuda_temp_10))) == (((void*)(nullptr))))))
                {
#line 465 "MatrixModule.cs"
                    MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 465 "MatrixModule.cs"
                    bool csharp2cuda_temp_13 = (csharp2cuda_temp_12)->valid;
#line 465 "MatrixModule.cs"
                    csharp2cuda_temp_11 = (!(csharp2cuda_temp_13));
                }
                else
                {
#line 465 "MatrixModule.cs"
                    csharp2cuda_temp_11 = true;
                }
                if (csharp2cuda_temp_11)
                {
#line 465 "MatrixModule.cs"
#line 465 "MatrixModule.cs"
                    int* csharp2cuda_temp_14 = &((output)->valid);
                    (*(csharp2cuda_temp_14) = 0);
                }
#line 464 "MatrixModule.cs"
                int* csharp2cuda_temp_9 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
            }
        }
    }
#line 467 "MatrixModule.cs"
    __syncthreads();
#line 468 "MatrixModule.cs"
#line 468 "MatrixModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 469 "MatrixModule.cs"
        return;
    }
#line 471 "MatrixModule.cs"
    double* csharp2cuda_temp_16;
#line 471 "MatrixModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 471 "MatrixModule.cs"
        csharp2cuda_temp_16 = ((double*)(nullptr));
    }
    else
    {
#line 471 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 471 "MatrixModule.cs"
        csharp2cuda_temp_16 = ((double*)(csharp2cuda_temp_17));
    }
#line 471 "MatrixModule.cs"
    const double* a = csharp2cuda_temp_16;
#line 472 "MatrixModule.cs"
    double* csharp2cuda_temp_18;
#line 472 "MatrixModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 472 "MatrixModule.cs"
        csharp2cuda_temp_18 = ((double*)(nullptr));
    }
    else
    {
#line 472 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 472 "MatrixModule.cs"
        csharp2cuda_temp_18 = ((double*)(csharp2cuda_temp_19));
    }
#line 472 "MatrixModule.cs"
    const double* b = csharp2cuda_temp_18;
#line 473 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_20 = (output)->data_pointer;
#line 473 "MatrixModule.cs"
    double* result = ((double*)(csharp2cuda_temp_20));
#line 474 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_21 = (output)->scratch_pointer;
#line 474 "MatrixModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_21));
#line 476 "MatrixModule.cs"
#line 476 "MatrixModule.cs"
    bool csharp2cuda_temp_22;
#line 476 "MatrixModule.cs"
    if (!(((opcode) == (0))))
    {
#line 476 "MatrixModule.cs"
        csharp2cuda_temp_22 = ((opcode) == (10));
    }
    else
    {
#line 476 "MatrixModule.cs"
        csharp2cuda_temp_22 = true;
    }
#line 476 "MatrixModule.cs"
    bool csharp2cuda_temp_23;
#line 476 "MatrixModule.cs"
    if (!(csharp2cuda_temp_22))
    {
#line 476 "MatrixModule.cs"
        csharp2cuda_temp_23 = ((opcode) == (22));
    }
    else
    {
#line 476 "MatrixModule.cs"
        csharp2cuda_temp_23 = true;
    }
    if (csharp2cuda_temp_23)
#line 477 "MatrixModule.cs"
    {
#line 478 "MatrixModule.cs"
#line 478 "MatrixModule.cs"
        int csharp2cuda_temp_24 = (first)->rows;
#line 478 "MatrixModule.cs"
        int csharp2cuda_temp_25 = (first)->columns;
#line 478 "MatrixModule.cs"
        bool csharp2cuda_temp_26 = mathblocks_matrix_shape(output, csharp2cuda_temp_24, csharp2cuda_temp_25);
        if ((!(csharp2cuda_temp_26)))
        {
#line 479 "MatrixModule.cs"
            return;
        }
#line 480 "MatrixModule.cs"
        if (((thread) == (0)))
#line 481 "MatrixModule.cs"
        {
#line 482 "MatrixModule.cs"
#line 482 "MatrixModule.cs"
            bool csharp2cuda_temp_27 = mathblocks_matrix_compatible(first, second);
            if ((!(csharp2cuda_temp_27)))
            {
#line 482 "MatrixModule.cs"
#line 482 "MatrixModule.cs"
                int* csharp2cuda_temp_28 = &((output)->valid);
                (*(csharp2cuda_temp_28) = 0);
            }
        }
#line 484 "MatrixModule.cs"
        __syncthreads();
#line 485 "MatrixModule.cs"
        {
#line 485 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 485 "MatrixModule.cs"
                bool csharp2cuda_temp_31 = (output)->valid;
#line 485 "MatrixModule.cs"
                bool csharp2cuda_temp_32;
#line 485 "MatrixModule.cs"
                if (csharp2cuda_temp_31)
                {
#line 485 "MatrixModule.cs"
                    int csharp2cuda_temp_33 = (first)->count;
#line 485 "MatrixModule.cs"
                    csharp2cuda_temp_32 = ((index) < (csharp2cuda_temp_33));
                }
                else
                {
#line 485 "MatrixModule.cs"
                    csharp2cuda_temp_32 = false;
                }
                if (!(csharp2cuda_temp_32))
                    break;
#line 486 "MatrixModule.cs"
                {
#line 487 "MatrixModule.cs"
                    double csharp2cuda_temp_34;
#line 487 "MatrixModule.cs"
                    if (((opcode) == (0)))
                    {
#line 487 "MatrixModule.cs"
                        double csharp2cuda_temp_35 = (a)[index];
#line 487 "MatrixModule.cs"
                        double csharp2cuda_temp_36 = (b)[index];
#line 487 "MatrixModule.cs"
                        csharp2cuda_temp_34 = __dadd_rn(csharp2cuda_temp_35, csharp2cuda_temp_36);
                    }
                    else
                    {
#line 488 "MatrixModule.cs"
                        double csharp2cuda_temp_37;
#line 488 "MatrixModule.cs"
                        if (((opcode) == (10)))
                        {
#line 488 "MatrixModule.cs"
                            double csharp2cuda_temp_38 = (a)[index];
#line 488 "MatrixModule.cs"
                            double csharp2cuda_temp_39 = (b)[index];
#line 488 "MatrixModule.cs"
                            csharp2cuda_temp_37 = __dmul_rn(csharp2cuda_temp_38, csharp2cuda_temp_39);
                        }
                        else
                        {
#line 489 "MatrixModule.cs"
                            double csharp2cuda_temp_40 = (a)[index];
#line 489 "MatrixModule.cs"
                            double csharp2cuda_temp_41 = (b)[index];
#line 488 "MatrixModule.cs"
                            csharp2cuda_temp_37 = __dsub_rn(csharp2cuda_temp_40, csharp2cuda_temp_41);
                        }
#line 487 "MatrixModule.cs"
                        csharp2cuda_temp_34 = csharp2cuda_temp_37;
                    }
#line 487 "MatrixModule.cs"
                    double value = csharp2cuda_temp_34;
#line 490 "MatrixModule.cs"
#line 490 "MatrixModule.cs"
                    double* csharp2cuda_temp_42 = &((result)[index]);
                    (*(csharp2cuda_temp_42) = value);
#line 491 "MatrixModule.cs"
                    if ((!(isfinite(value))))
                    {
#line 491 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 485 "MatrixModule.cs"
                int* csharp2cuda_temp_29 = &(index);
#line 485 "MatrixModule.cs"
                int csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
                (*(csharp2cuda_temp_29) = csharp2cuda_i32_add(csharp2cuda_temp_30, blockDim.x));
            }
        }
#line 493 "MatrixModule.cs"
        return;
    }
#line 496 "MatrixModule.cs"
    if (((opcode) == (1)))
#line 497 "MatrixModule.cs"
    {
#line 498 "MatrixModule.cs"
#line 498 "MatrixModule.cs"
        int csharp2cuda_temp_43 = (first)->rows;
#line 498 "MatrixModule.cs"
        int csharp2cuda_temp_44 = (first)->columns;
#line 498 "MatrixModule.cs"
        bool csharp2cuda_temp_45 = mathblocks_matrix_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_43, 1), csharp2cuda_temp_44);
        if ((!(csharp2cuda_temp_45)))
        {
#line 499 "MatrixModule.cs"
            return;
        }
#line 500 "MatrixModule.cs"
        if (((thread) == (0)))
#line 501 "MatrixModule.cs"
        {
#line 502 "MatrixModule.cs"
#line 502 "MatrixModule.cs"
            int csharp2cuda_temp_46 = (second)->count;
#line 502 "MatrixModule.cs"
            int csharp2cuda_temp_47 = (first)->columns;
            if (((csharp2cuda_temp_46) != (csharp2cuda_temp_47)))
            {
#line 502 "MatrixModule.cs"
#line 502 "MatrixModule.cs"
                int* csharp2cuda_temp_48 = &((output)->valid);
                (*(csharp2cuda_temp_48) = 0);
            }
        }
#line 504 "MatrixModule.cs"
        __syncthreads();
#line 505 "MatrixModule.cs"
        {
#line 505 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 505 "MatrixModule.cs"
                bool csharp2cuda_temp_51 = (output)->valid;
#line 505 "MatrixModule.cs"
                bool csharp2cuda_temp_52;
#line 505 "MatrixModule.cs"
                if (csharp2cuda_temp_51)
                {
#line 505 "MatrixModule.cs"
                    int csharp2cuda_temp_53 = (output)->count;
#line 505 "MatrixModule.cs"
                    csharp2cuda_temp_52 = ((index) < (csharp2cuda_temp_53));
                }
                else
                {
#line 505 "MatrixModule.cs"
                    csharp2cuda_temp_52 = false;
                }
                if (!(csharp2cuda_temp_52))
                    break;
#line 506 "MatrixModule.cs"
#line 506 "MatrixModule.cs"
                double* csharp2cuda_temp_54 = &((result)[index]);
#line 506 "MatrixModule.cs"
                int csharp2cuda_temp_55 = (first)->count;
#line 506 "MatrixModule.cs"
                double csharp2cuda_temp_56;
#line 506 "MatrixModule.cs"
                if (((index) < (csharp2cuda_temp_55)))
                {
#line 506 "MatrixModule.cs"
                    csharp2cuda_temp_56 = (a)[index];
                }
                else
                {
#line 506 "MatrixModule.cs"
                    int csharp2cuda_temp_57 = (first)->count;
#line 506 "MatrixModule.cs"
                    csharp2cuda_temp_56 = (b)[csharp2cuda_i32_sub(index, csharp2cuda_temp_57)];
                }
                (*(csharp2cuda_temp_54) = csharp2cuda_temp_56);
#line 505 "MatrixModule.cs"
                int* csharp2cuda_temp_49 = &(index);
#line 505 "MatrixModule.cs"
                int csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
                (*(csharp2cuda_temp_49) = csharp2cuda_i32_add(csharp2cuda_temp_50, blockDim.x));
            }
        }
#line 507 "MatrixModule.cs"
        return;
    }
#line 510 "MatrixModule.cs"
#line 510 "MatrixModule.cs"
    bool csharp2cuda_temp_58;
#line 510 "MatrixModule.cs"
    if (!(((opcode) == (2))))
    {
#line 510 "MatrixModule.cs"
        csharp2cuda_temp_58 = ((opcode) == (18));
    }
    else
    {
#line 510 "MatrixModule.cs"
        csharp2cuda_temp_58 = true;
    }
    if (csharp2cuda_temp_58)
#line 511 "MatrixModule.cs"
    {
#line 512 "MatrixModule.cs"
        int csharp2cuda_temp_59;
#line 512 "MatrixModule.cs"
        if (((opcode) == (2)))
        {
#line 512 "MatrixModule.cs"
            csharp2cuda_temp_59 = (first)->columns;
        }
        else
        {
#line 512 "MatrixModule.cs"
            csharp2cuda_temp_59 = (first)->rows;
        }
#line 512 "MatrixModule.cs"
        int count = csharp2cuda_temp_59;
#line 513 "MatrixModule.cs"
#line 513 "MatrixModule.cs"
        bool csharp2cuda_temp_60 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_60)))
        {
#line 514 "MatrixModule.cs"
            return;
        }
#line 515 "MatrixModule.cs"
        __syncthreads();
#line 516 "MatrixModule.cs"
        {
#line 516 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 516 "MatrixModule.cs"
                bool csharp2cuda_temp_63 = (output)->valid;
#line 516 "MatrixModule.cs"
                bool csharp2cuda_temp_64;
#line 516 "MatrixModule.cs"
                if (csharp2cuda_temp_63)
                {
#line 516 "MatrixModule.cs"
                    csharp2cuda_temp_64 = ((index) < (count));
                }
                else
                {
#line 516 "MatrixModule.cs"
                    csharp2cuda_temp_64 = false;
                }
                if (!(csharp2cuda_temp_64))
                    break;
#line 517 "MatrixModule.cs"
                {
#line 518 "MatrixModule.cs"
                    double sum = 0.0;
#line 519 "MatrixModule.cs"
                    if (((opcode) == (2)))
#line 520 "MatrixModule.cs"
                    {
#line 521 "MatrixModule.cs"
                        {
#line 521 "MatrixModule.cs"
                            int row = 0;
                            while (true)
                            {
#line 521 "MatrixModule.cs"
                                int csharp2cuda_temp_66 = (first)->rows;
                                if (!(((row) < (csharp2cuda_temp_66))))
                                    break;
#line 522 "MatrixModule.cs"
#line 522 "MatrixModule.cs"
                                double* csharp2cuda_temp_67 = &(sum);
#line 522 "MatrixModule.cs"
                                double csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 522 "MatrixModule.cs"
                                int csharp2cuda_temp_69 = (first)->columns;
#line 522 "MatrixModule.cs"
                                double csharp2cuda_temp_70 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_69), index)];
                                (*(csharp2cuda_temp_67) = __dadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_70));
#line 521 "MatrixModule.cs"
                                int* csharp2cuda_temp_65 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_65));
                            }
                        }
                    }
                    else
#line 525 "MatrixModule.cs"
                    {
#line 526 "MatrixModule.cs"
                        {
#line 526 "MatrixModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 526 "MatrixModule.cs"
                                int csharp2cuda_temp_72 = (first)->columns;
                                if (!(((column) < (csharp2cuda_temp_72))))
                                    break;
#line 527 "MatrixModule.cs"
#line 527 "MatrixModule.cs"
                                double* csharp2cuda_temp_73 = &(sum);
#line 527 "MatrixModule.cs"
                                double csharp2cuda_temp_74 = *(csharp2cuda_temp_73);
#line 527 "MatrixModule.cs"
                                int csharp2cuda_temp_75 = (first)->columns;
#line 527 "MatrixModule.cs"
                                double csharp2cuda_temp_76 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_75), column)];
                                (*(csharp2cuda_temp_73) = __dadd_rn(csharp2cuda_temp_74, csharp2cuda_temp_76));
#line 526 "MatrixModule.cs"
                                int* csharp2cuda_temp_71 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                            }
                        }
                    }
#line 529 "MatrixModule.cs"
#line 529 "MatrixModule.cs"
                    double* csharp2cuda_temp_77 = &((result)[index]);
                    (*(csharp2cuda_temp_77) = sum);
#line 530 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 530 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 516 "MatrixModule.cs"
                int* csharp2cuda_temp_61 = &(index);
#line 516 "MatrixModule.cs"
                int csharp2cuda_temp_62 = *(csharp2cuda_temp_61);
                (*(csharp2cuda_temp_61) = csharp2cuda_i32_add(csharp2cuda_temp_62, blockDim.x));
            }
        }
#line 532 "MatrixModule.cs"
        return;
    }
#line 535 "MatrixModule.cs"
#line 535 "MatrixModule.cs"
    bool csharp2cuda_temp_78;
#line 535 "MatrixModule.cs"
    if (!(((opcode) == (3))))
    {
#line 535 "MatrixModule.cs"
        csharp2cuda_temp_78 = ((opcode) == (19));
    }
    else
    {
#line 535 "MatrixModule.cs"
        csharp2cuda_temp_78 = true;
    }
    if (csharp2cuda_temp_78)
#line 536 "MatrixModule.cs"
    {
#line 537 "MatrixModule.cs"
        int selected = 0;
#line 538 "MatrixModule.cs"
        double csharp2cuda_temp_79 = (second)->scalar_value;
#line 538 "MatrixModule.cs"
        int* csharp2cuda_temp_80 = &(selected);
#line 538 "MatrixModule.cs"
        bool valid_index = mathblocks_nonnegative_integer(csharp2cuda_temp_79, csharp2cuda_temp_80);
#line 539 "MatrixModule.cs"
        int csharp2cuda_temp_81;
#line 539 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 539 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->columns;
        }
        else
        {
#line 539 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->rows;
        }
#line 539 "MatrixModule.cs"
        int limit = csharp2cuda_temp_81;
#line 540 "MatrixModule.cs"
        int csharp2cuda_temp_82;
#line 540 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 540 "MatrixModule.cs"
            csharp2cuda_temp_82 = (first)->rows;
        }
        else
        {
#line 540 "MatrixModule.cs"
            csharp2cuda_temp_82 = (first)->columns;
        }
#line 540 "MatrixModule.cs"
        int count = csharp2cuda_temp_82;
#line 541 "MatrixModule.cs"
#line 541 "MatrixModule.cs"
        bool csharp2cuda_temp_83 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_83)))
        {
#line 542 "MatrixModule.cs"
            return;
        }
#line 543 "MatrixModule.cs"
        if (((thread) == (0)))
#line 544 "MatrixModule.cs"
        {
#line 545 "MatrixModule.cs"
#line 545 "MatrixModule.cs"
            bool csharp2cuda_temp_84;
#line 545 "MatrixModule.cs"
            if (!((!(valid_index))))
            {
#line 545 "MatrixModule.cs"
                csharp2cuda_temp_84 = ((selected) >= (limit));
            }
            else
            {
#line 545 "MatrixModule.cs"
                csharp2cuda_temp_84 = true;
            }
            if (csharp2cuda_temp_84)
            {
#line 545 "MatrixModule.cs"
#line 545 "MatrixModule.cs"
                int* csharp2cuda_temp_85 = &((output)->valid);
                (*(csharp2cuda_temp_85) = 0);
            }
        }
#line 547 "MatrixModule.cs"
        __syncthreads();
#line 548 "MatrixModule.cs"
        {
#line 548 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 548 "MatrixModule.cs"
                bool csharp2cuda_temp_88 = (output)->valid;
#line 548 "MatrixModule.cs"
                bool csharp2cuda_temp_89;
#line 548 "MatrixModule.cs"
                if (csharp2cuda_temp_88)
                {
#line 548 "MatrixModule.cs"
                    csharp2cuda_temp_89 = ((index) < (count));
                }
                else
                {
#line 548 "MatrixModule.cs"
                    csharp2cuda_temp_89 = false;
                }
                if (!(csharp2cuda_temp_89))
                    break;
#line 549 "MatrixModule.cs"
#line 549 "MatrixModule.cs"
                double* csharp2cuda_temp_90 = &((result)[index]);
#line 549 "MatrixModule.cs"
                double csharp2cuda_temp_91;
#line 549 "MatrixModule.cs"
                if (((opcode) == (3)))
                {
#line 550 "MatrixModule.cs"
                    int csharp2cuda_temp_92 = (first)->columns;
#line 549 "MatrixModule.cs"
                    csharp2cuda_temp_91 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_92), selected)];
                }
                else
                {
#line 551 "MatrixModule.cs"
                    int csharp2cuda_temp_93 = (first)->columns;
#line 549 "MatrixModule.cs"
                    csharp2cuda_temp_91 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(selected, csharp2cuda_temp_93), index)];
                }
                (*(csharp2cuda_temp_90) = csharp2cuda_temp_91);
#line 548 "MatrixModule.cs"
                int* csharp2cuda_temp_86 = &(index);
#line 548 "MatrixModule.cs"
                int csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
                (*(csharp2cuda_temp_86) = csharp2cuda_i32_add(csharp2cuda_temp_87, blockDim.x));
            }
        }
#line 552 "MatrixModule.cs"
        return;
    }
#line 555 "MatrixModule.cs"
    if (((opcode) == (4)))
#line 556 "MatrixModule.cs"
    {
#line 557 "MatrixModule.cs"
#line 557 "MatrixModule.cs"
        int csharp2cuda_temp_94 = (first)->rows;
#line 557 "MatrixModule.cs"
        int csharp2cuda_temp_95 = (first)->columns;
#line 557 "MatrixModule.cs"
        bool csharp2cuda_temp_96 = mathblocks_matrix_shape(output, csharp2cuda_temp_94, csharp2cuda_temp_95);
        if ((!(csharp2cuda_temp_96)))
        {
#line 558 "MatrixModule.cs"
            return;
        }
#line 559 "MatrixModule.cs"
        if (((thread) == (0)))
#line 560 "MatrixModule.cs"
        {
#line 561 "MatrixModule.cs"
#line 561 "MatrixModule.cs"
            bool csharp2cuda_temp_97 = mathblocks_matrix_compatible(first, second);
#line 561 "MatrixModule.cs"
            bool csharp2cuda_temp_98;
#line 561 "MatrixModule.cs"
            if (!((!(csharp2cuda_temp_97))))
            {
#line 561 "MatrixModule.cs"
                int csharp2cuda_temp_99 = (first)->rows;
#line 561 "MatrixModule.cs"
                int csharp2cuda_temp_100 = (first)->columns;
#line 561 "MatrixModule.cs"
                csharp2cuda_temp_98 = ((csharp2cuda_temp_99) != (csharp2cuda_temp_100));
            }
            else
            {
#line 561 "MatrixModule.cs"
                csharp2cuda_temp_98 = true;
            }
            if (csharp2cuda_temp_98)
            {
#line 562 "MatrixModule.cs"
#line 562 "MatrixModule.cs"
                int* csharp2cuda_temp_101 = &((output)->valid);
                (*(csharp2cuda_temp_101) = 0);
            }
        }
#line 564 "MatrixModule.cs"
        __syncthreads();
#line 565 "MatrixModule.cs"
        {
#line 565 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 565 "MatrixModule.cs"
                bool csharp2cuda_temp_104 = (output)->valid;
#line 565 "MatrixModule.cs"
                bool csharp2cuda_temp_105;
#line 565 "MatrixModule.cs"
                if (csharp2cuda_temp_104)
                {
#line 565 "MatrixModule.cs"
                    int csharp2cuda_temp_106 = (output)->count;
#line 565 "MatrixModule.cs"
                    csharp2cuda_temp_105 = ((flat) < (csharp2cuda_temp_106));
                }
                else
                {
#line 565 "MatrixModule.cs"
                    csharp2cuda_temp_105 = false;
                }
                if (!(csharp2cuda_temp_105))
                    break;
#line 566 "MatrixModule.cs"
                {
#line 567 "MatrixModule.cs"
                    int csharp2cuda_temp_107 = (first)->columns;
#line 567 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_107);
#line 568 "MatrixModule.cs"
                    int csharp2cuda_temp_108 = (first)->columns;
#line 568 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_108));
#line 569 "MatrixModule.cs"
                    double left_product = 0.0;
#line 570 "MatrixModule.cs"
                    double right_product = 0.0;
#line 571 "MatrixModule.cs"
                    {
#line 571 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 571 "MatrixModule.cs"
                            int csharp2cuda_temp_110 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_110))))
                                break;
#line 572 "MatrixModule.cs"
                            {
#line 573 "MatrixModule.cs"
#line 573 "MatrixModule.cs"
                                double* csharp2cuda_temp_111 = &(left_product);
#line 573 "MatrixModule.cs"
                                double csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 573 "MatrixModule.cs"
                                int csharp2cuda_temp_113 = (first)->columns;
#line 573 "MatrixModule.cs"
                                double csharp2cuda_temp_114 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_113), inner)];
#line 574 "MatrixModule.cs"
                                int csharp2cuda_temp_115 = (second)->columns;
#line 574 "MatrixModule.cs"
                                double csharp2cuda_temp_116 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_115), column)];
                                (*(csharp2cuda_temp_111) = __dadd_rn(csharp2cuda_temp_112, __dmul_rn(csharp2cuda_temp_114, csharp2cuda_temp_116)));
#line 575 "MatrixModule.cs"
#line 575 "MatrixModule.cs"
                                double* csharp2cuda_temp_117 = &(right_product);
#line 575 "MatrixModule.cs"
                                double csharp2cuda_temp_118 = *(csharp2cuda_temp_117);
#line 575 "MatrixModule.cs"
                                int csharp2cuda_temp_119 = (second)->columns;
#line 575 "MatrixModule.cs"
                                double csharp2cuda_temp_120 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_119), inner)];
#line 576 "MatrixModule.cs"
                                int csharp2cuda_temp_121 = (first)->columns;
#line 576 "MatrixModule.cs"
                                double csharp2cuda_temp_122 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_121), column)];
                                (*(csharp2cuda_temp_117) = __dadd_rn(csharp2cuda_temp_118, __dmul_rn(csharp2cuda_temp_120, csharp2cuda_temp_122)));
                            }
#line 571 "MatrixModule.cs"
                            int* csharp2cuda_temp_109 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                        }
                    }
#line 578 "MatrixModule.cs"
#line 578 "MatrixModule.cs"
                    double* csharp2cuda_temp_123 = &((result)[flat]);
                    (*(csharp2cuda_temp_123) = __dsub_rn(left_product, right_product));
#line 579 "MatrixModule.cs"
#line 579 "MatrixModule.cs"
                    double csharp2cuda_temp_124 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_124))))
                    {
#line 579 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 565 "MatrixModule.cs"
                int* csharp2cuda_temp_102 = &(flat);
#line 565 "MatrixModule.cs"
                int csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
                (*(csharp2cuda_temp_102) = csharp2cuda_i32_add(csharp2cuda_temp_103, blockDim.x));
            }
        }
#line 581 "MatrixModule.cs"
        return;
    }
#line 584 "MatrixModule.cs"
    if (((opcode) == (5)))
#line 585 "MatrixModule.cs"
    {
#line 586 "MatrixModule.cs"
        int size = (first)->count;
#line 587 "MatrixModule.cs"
#line 587 "MatrixModule.cs"
        bool csharp2cuda_temp_125 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_125)))
        {
#line 588 "MatrixModule.cs"
            return;
        }
#line 589 "MatrixModule.cs"
        if (((thread) == (0)))
#line 590 "MatrixModule.cs"
        {
#line 591 "MatrixModule.cs"
            if (((size) <= (0)))
            {
#line 591 "MatrixModule.cs"
#line 591 "MatrixModule.cs"
                int* csharp2cuda_temp_126 = &((output)->valid);
                (*(csharp2cuda_temp_126) = 0);
            }
        }
#line 593 "MatrixModule.cs"
        __syncthreads();
#line 594 "MatrixModule.cs"
        {
#line 594 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 594 "MatrixModule.cs"
                bool csharp2cuda_temp_129 = (output)->valid;
#line 594 "MatrixModule.cs"
                bool csharp2cuda_temp_130;
#line 594 "MatrixModule.cs"
                if (csharp2cuda_temp_129)
                {
#line 594 "MatrixModule.cs"
                    csharp2cuda_temp_130 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 594 "MatrixModule.cs"
                    csharp2cuda_temp_130 = false;
                }
                if (!(csharp2cuda_temp_130))
                    break;
#line 595 "MatrixModule.cs"
                {
#line 596 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 597 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 598 "MatrixModule.cs"
#line 598 "MatrixModule.cs"
                    double* csharp2cuda_temp_131 = &((result)[flat]);
#line 598 "MatrixModule.cs"
                    double csharp2cuda_temp_132;
#line 598 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 598 "MatrixModule.cs"
                        csharp2cuda_temp_132 = (a)[row];
                    }
                    else
                    {
#line 598 "MatrixModule.cs"
                        csharp2cuda_temp_132 = 0.0;
                    }
                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_132);
                }
#line 594 "MatrixModule.cs"
                int* csharp2cuda_temp_127 = &(flat);
#line 594 "MatrixModule.cs"
                int csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
                (*(csharp2cuda_temp_127) = csharp2cuda_i32_add(csharp2cuda_temp_128, blockDim.x));
            }
        }
#line 600 "MatrixModule.cs"
        return;
    }
#line 603 "MatrixModule.cs"
    if (((opcode) == (6)))
#line 604 "MatrixModule.cs"
    {
#line 605 "MatrixModule.cs"
        int csharp2cuda_temp_133 = (first)->rows;
#line 605 "MatrixModule.cs"
        int csharp2cuda_temp_134 = (first)->columns;
#line 605 "MatrixModule.cs"
        int csharp2cuda_temp_135;
#line 605 "MatrixModule.cs"
        if (((csharp2cuda_temp_133) < (csharp2cuda_temp_134)))
        {
#line 605 "MatrixModule.cs"
            csharp2cuda_temp_135 = (first)->rows;
        }
        else
        {
#line 605 "MatrixModule.cs"
            csharp2cuda_temp_135 = (first)->columns;
        }
#line 605 "MatrixModule.cs"
        int count = csharp2cuda_temp_135;
#line 606 "MatrixModule.cs"
#line 606 "MatrixModule.cs"
        bool csharp2cuda_temp_136 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_136)))
        {
#line 607 "MatrixModule.cs"
            return;
        }
#line 608 "MatrixModule.cs"
        __syncthreads();
#line 609 "MatrixModule.cs"
        {
#line 609 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 609 "MatrixModule.cs"
                bool csharp2cuda_temp_139 = (output)->valid;
#line 609 "MatrixModule.cs"
                bool csharp2cuda_temp_140;
#line 609 "MatrixModule.cs"
                if (csharp2cuda_temp_139)
                {
#line 609 "MatrixModule.cs"
                    csharp2cuda_temp_140 = ((index) < (count));
                }
                else
                {
#line 609 "MatrixModule.cs"
                    csharp2cuda_temp_140 = false;
                }
                if (!(csharp2cuda_temp_140))
                    break;
#line 610 "MatrixModule.cs"
#line 610 "MatrixModule.cs"
                double* csharp2cuda_temp_141 = &((result)[index]);
#line 610 "MatrixModule.cs"
                int csharp2cuda_temp_142 = (first)->columns;
#line 610 "MatrixModule.cs"
                double csharp2cuda_temp_143 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_142), index)];
                (*(csharp2cuda_temp_141) = csharp2cuda_temp_143);
#line 609 "MatrixModule.cs"
                int* csharp2cuda_temp_137 = &(index);
#line 609 "MatrixModule.cs"
                int csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
                (*(csharp2cuda_temp_137) = csharp2cuda_i32_add(csharp2cuda_temp_138, blockDim.x));
            }
        }
#line 611 "MatrixModule.cs"
        return;
    }
#line 614 "MatrixModule.cs"
    if (((opcode) == (7)))
#line 615 "MatrixModule.cs"
    {
#line 616 "MatrixModule.cs"
#line 616 "MatrixModule.cs"
        int csharp2cuda_temp_144 = (first)->count;
#line 616 "MatrixModule.cs"
        bool csharp2cuda_temp_145 = mathblocks_set_vector_shape(output, csharp2cuda_temp_144);
        if ((!(csharp2cuda_temp_145)))
        {
#line 617 "MatrixModule.cs"
            return;
        }
#line 618 "MatrixModule.cs"
        __syncthreads();
#line 619 "MatrixModule.cs"
        {
#line 619 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 619 "MatrixModule.cs"
                bool csharp2cuda_temp_148 = (output)->valid;
#line 619 "MatrixModule.cs"
                bool csharp2cuda_temp_149;
#line 619 "MatrixModule.cs"
                if (csharp2cuda_temp_148)
                {
#line 619 "MatrixModule.cs"
                    int csharp2cuda_temp_150 = (first)->count;
#line 619 "MatrixModule.cs"
                    csharp2cuda_temp_149 = ((index) < (csharp2cuda_temp_150));
                }
                else
                {
#line 619 "MatrixModule.cs"
                    csharp2cuda_temp_149 = false;
                }
                if (!(csharp2cuda_temp_149))
                    break;
#line 620 "MatrixModule.cs"
#line 620 "MatrixModule.cs"
                double* csharp2cuda_temp_151 = &((result)[index]);
#line 620 "MatrixModule.cs"
                double csharp2cuda_temp_152 = (a)[index];
                (*(csharp2cuda_temp_151) = csharp2cuda_temp_152);
#line 619 "MatrixModule.cs"
                int* csharp2cuda_temp_146 = &(index);
#line 619 "MatrixModule.cs"
                int csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
                (*(csharp2cuda_temp_146) = csharp2cuda_i32_add(csharp2cuda_temp_147, blockDim.x));
            }
        }
#line 621 "MatrixModule.cs"
        return;
    }
#line 624 "MatrixModule.cs"
    if (((opcode) == (8)))
#line 625 "MatrixModule.cs"
    {
#line 626 "MatrixModule.cs"
        if (((thread) == (0)))
#line 627 "MatrixModule.cs"
        {
#line 628 "MatrixModule.cs"
#line 628 "MatrixModule.cs"
            double* csharp2cuda_temp_153 = &((output)->scalar_value);
#line 629 "MatrixModule.cs"
            int csharp2cuda_temp_154 = (first)->count;
            (*(csharp2cuda_temp_153) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_154)));
#line 630 "MatrixModule.cs"
#line 630 "MatrixModule.cs"
            double csharp2cuda_temp_155 = (output)->scalar_value;
            if ((!(isfinite(csharp2cuda_temp_155))))
            {
#line 630 "MatrixModule.cs"
#line 630 "MatrixModule.cs"
                int* csharp2cuda_temp_156 = &((output)->valid);
                (*(csharp2cuda_temp_156) = 0);
            }
        }
#line 632 "MatrixModule.cs"
        return;
    }
#line 635 "MatrixModule.cs"
    if (((opcode) == (9)))
#line 636 "MatrixModule.cs"
    {
#line 637 "MatrixModule.cs"
        int size = (first)->columns;
#line 638 "MatrixModule.cs"
#line 638 "MatrixModule.cs"
        bool csharp2cuda_temp_157 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_157)))
        {
#line 639 "MatrixModule.cs"
            return;
        }
#line 640 "MatrixModule.cs"
        __syncthreads();
#line 641 "MatrixModule.cs"
        {
#line 641 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 641 "MatrixModule.cs"
                bool csharp2cuda_temp_160 = (output)->valid;
#line 641 "MatrixModule.cs"
                bool csharp2cuda_temp_161;
#line 641 "MatrixModule.cs"
                if (csharp2cuda_temp_160)
                {
#line 641 "MatrixModule.cs"
                    csharp2cuda_temp_161 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 641 "MatrixModule.cs"
                    csharp2cuda_temp_161 = false;
                }
                if (!(csharp2cuda_temp_161))
                    break;
#line 642 "MatrixModule.cs"
                {
#line 643 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 644 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 645 "MatrixModule.cs"
                    double sum = 0.0;
#line 646 "MatrixModule.cs"
                    {
#line 646 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 646 "MatrixModule.cs"
                            int csharp2cuda_temp_163 = (first)->rows;
                            if (!(((inner) < (csharp2cuda_temp_163))))
                                break;
#line 647 "MatrixModule.cs"
#line 647 "MatrixModule.cs"
                            double* csharp2cuda_temp_164 = &(sum);
#line 647 "MatrixModule.cs"
                            double csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
#line 647 "MatrixModule.cs"
                            int csharp2cuda_temp_166 = (first)->columns;
#line 647 "MatrixModule.cs"
                            double csharp2cuda_temp_167 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_166), row)];
#line 647 "MatrixModule.cs"
                            int csharp2cuda_temp_168 = (first)->columns;
#line 647 "MatrixModule.cs"
                            double csharp2cuda_temp_169 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_168), column)];
                            (*(csharp2cuda_temp_164) = __dadd_rn(csharp2cuda_temp_165, __dmul_rn(csharp2cuda_temp_167, csharp2cuda_temp_169)));
#line 646 "MatrixModule.cs"
                            int* csharp2cuda_temp_162 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_162));
                        }
                    }
#line 648 "MatrixModule.cs"
#line 648 "MatrixModule.cs"
                    double* csharp2cuda_temp_170 = &((result)[flat]);
                    (*(csharp2cuda_temp_170) = sum);
#line 649 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 649 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 641 "MatrixModule.cs"
                int* csharp2cuda_temp_158 = &(flat);
#line 641 "MatrixModule.cs"
                int csharp2cuda_temp_159 = *(csharp2cuda_temp_158);
                (*(csharp2cuda_temp_158) = csharp2cuda_i32_add(csharp2cuda_temp_159, blockDim.x));
            }
        }
#line 651 "MatrixModule.cs"
        return;
    }
#line 654 "MatrixModule.cs"
#line 654 "MatrixModule.cs"
    bool csharp2cuda_temp_171;
#line 654 "MatrixModule.cs"
    if (!(((opcode) == (11))))
    {
#line 654 "MatrixModule.cs"
        csharp2cuda_temp_171 = ((opcode) == (23));
    }
    else
    {
#line 654 "MatrixModule.cs"
        csharp2cuda_temp_171 = true;
    }
    if (csharp2cuda_temp_171)
#line 655 "MatrixModule.cs"
    {
#line 656 "MatrixModule.cs"
#line 656 "MatrixModule.cs"
        int csharp2cuda_temp_172 = (first)->count;
#line 656 "MatrixModule.cs"
        int csharp2cuda_temp_173 = (second)->count;
#line 656 "MatrixModule.cs"
        bool csharp2cuda_temp_174 = mathblocks_matrix_shape(output, csharp2cuda_temp_172, csharp2cuda_temp_173);
        if ((!(csharp2cuda_temp_174)))
        {
#line 657 "MatrixModule.cs"
            return;
        }
#line 658 "MatrixModule.cs"
        if (((thread) == (0)))
#line 659 "MatrixModule.cs"
        {
#line 660 "MatrixModule.cs"
#line 660 "MatrixModule.cs"
            int csharp2cuda_temp_175 = (first)->count;
#line 660 "MatrixModule.cs"
            bool csharp2cuda_temp_176;
#line 660 "MatrixModule.cs"
            if (!(((csharp2cuda_temp_175) <= (0))))
            {
#line 660 "MatrixModule.cs"
                int csharp2cuda_temp_177 = (second)->count;
#line 660 "MatrixModule.cs"
                csharp2cuda_temp_176 = ((csharp2cuda_temp_177) <= (0));
            }
            else
            {
#line 660 "MatrixModule.cs"
                csharp2cuda_temp_176 = true;
            }
#line 660 "MatrixModule.cs"
            bool csharp2cuda_temp_178;
#line 660 "MatrixModule.cs"
            if (!(csharp2cuda_temp_176))
            {
#line 661 "MatrixModule.cs"
                bool csharp2cuda_temp_179;
#line 661 "MatrixModule.cs"
                if (((opcode) == (11)))
                {
#line 661 "MatrixModule.cs"
                    int csharp2cuda_temp_180 = (first)->count;
#line 661 "MatrixModule.cs"
                    double csharp2cuda_temp_181 = (a)[csharp2cuda_i32_sub(csharp2cuda_temp_180, 1)];
#line 661 "MatrixModule.cs"
                    double csharp2cuda_temp_182 = (b)[0];
#line 661 "MatrixModule.cs"
                    csharp2cuda_temp_179 = ((csharp2cuda_temp_181) != (csharp2cuda_temp_182));
                }
                else
                {
#line 661 "MatrixModule.cs"
                    double csharp2cuda_temp_183 = (a)[0];
#line 661 "MatrixModule.cs"
                    double csharp2cuda_temp_184 = (b)[0];
#line 661 "MatrixModule.cs"
                    csharp2cuda_temp_179 = ((csharp2cuda_temp_183) != (csharp2cuda_temp_184));
                }
#line 660 "MatrixModule.cs"
                csharp2cuda_temp_178 = csharp2cuda_temp_179;
            }
            else
            {
#line 660 "MatrixModule.cs"
                csharp2cuda_temp_178 = true;
            }
            if (csharp2cuda_temp_178)
#line 662 "MatrixModule.cs"
            {
#line 663 "MatrixModule.cs"
#line 663 "MatrixModule.cs"
                int* csharp2cuda_temp_185 = &((output)->valid);
                (*(csharp2cuda_temp_185) = 0);
            }
        }
#line 666 "MatrixModule.cs"
        __syncthreads();
#line 667 "MatrixModule.cs"
        {
#line 667 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 667 "MatrixModule.cs"
                bool csharp2cuda_temp_188 = (output)->valid;
#line 667 "MatrixModule.cs"
                bool csharp2cuda_temp_189;
#line 667 "MatrixModule.cs"
                if (csharp2cuda_temp_188)
                {
#line 667 "MatrixModule.cs"
                    int csharp2cuda_temp_190 = (output)->count;
#line 667 "MatrixModule.cs"
                    csharp2cuda_temp_189 = ((flat) < (csharp2cuda_temp_190));
                }
                else
                {
#line 667 "MatrixModule.cs"
                    csharp2cuda_temp_189 = false;
                }
                if (!(csharp2cuda_temp_189))
                    break;
#line 668 "MatrixModule.cs"
                {
#line 669 "MatrixModule.cs"
                    int csharp2cuda_temp_191 = (second)->count;
#line 669 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_191);
#line 670 "MatrixModule.cs"
                    int csharp2cuda_temp_192 = (second)->count;
#line 670 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_192));
#line 671 "MatrixModule.cs"
                    if (((opcode) == (23)))
#line 672 "MatrixModule.cs"
                    {
#line 673 "MatrixModule.cs"
#line 673 "MatrixModule.cs"
                        double* csharp2cuda_temp_193 = &((result)[flat]);
#line 673 "MatrixModule.cs"
                        double csharp2cuda_temp_194;
#line 673 "MatrixModule.cs"
                        if (((column) >= (row)))
                        {
#line 673 "MatrixModule.cs"
                            csharp2cuda_temp_194 = (b)[csharp2cuda_i32_sub(column, row)];
                        }
                        else
                        {
#line 673 "MatrixModule.cs"
                            csharp2cuda_temp_194 = (a)[csharp2cuda_i32_sub(row, column)];
                        }
                        (*(csharp2cuda_temp_193) = csharp2cuda_temp_194);
                    }
                    else
#line 676 "MatrixModule.cs"
                    {
#line 677 "MatrixModule.cs"
                        int index = csharp2cuda_i32_add(row, column);
#line 678 "MatrixModule.cs"
#line 678 "MatrixModule.cs"
                        double* csharp2cuda_temp_195 = &((result)[flat]);
#line 678 "MatrixModule.cs"
                        int csharp2cuda_temp_196 = (first)->count;
#line 678 "MatrixModule.cs"
                        double csharp2cuda_temp_197;
#line 678 "MatrixModule.cs"
                        if (((index) < (csharp2cuda_temp_196)))
                        {
#line 678 "MatrixModule.cs"
                            csharp2cuda_temp_197 = (a)[index];
                        }
                        else
                        {
#line 678 "MatrixModule.cs"
                            int csharp2cuda_temp_198 = (first)->count;
#line 678 "MatrixModule.cs"
                            csharp2cuda_temp_197 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, csharp2cuda_temp_198), 1)];
                        }
                        (*(csharp2cuda_temp_195) = csharp2cuda_temp_197);
                    }
                }
#line 667 "MatrixModule.cs"
                int* csharp2cuda_temp_186 = &(flat);
#line 667 "MatrixModule.cs"
                int csharp2cuda_temp_187 = *(csharp2cuda_temp_186);
                (*(csharp2cuda_temp_186) = csharp2cuda_i32_add(csharp2cuda_temp_187, blockDim.x));
            }
        }
#line 681 "MatrixModule.cs"
        return;
    }
#line 684 "MatrixModule.cs"
    if (((opcode) == (12)))
#line 685 "MatrixModule.cs"
    {
#line 686 "MatrixModule.cs"
        int size = 0;
#line 687 "MatrixModule.cs"
        double csharp2cuda_temp_199 = (first)->scalar_value;
#line 687 "MatrixModule.cs"
        int* csharp2cuda_temp_200 = &(size);
#line 687 "MatrixModule.cs"
        bool valid_size = mathblocks_nonnegative_integer(csharp2cuda_temp_199, csharp2cuda_temp_200);
#line 688 "MatrixModule.cs"
#line 688 "MatrixModule.cs"
        bool csharp2cuda_temp_201 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_201)))
        {
#line 689 "MatrixModule.cs"
            return;
        }
#line 690 "MatrixModule.cs"
        if (((thread) == (0)))
#line 691 "MatrixModule.cs"
        {
#line 692 "MatrixModule.cs"
#line 692 "MatrixModule.cs"
            bool csharp2cuda_temp_202;
#line 692 "MatrixModule.cs"
            if (!((!(valid_size))))
            {
#line 692 "MatrixModule.cs"
                csharp2cuda_temp_202 = ((size) <= (0));
            }
            else
            {
#line 692 "MatrixModule.cs"
                csharp2cuda_temp_202 = true;
            }
#line 692 "MatrixModule.cs"
            bool csharp2cuda_temp_203;
#line 692 "MatrixModule.cs"
            if (!(csharp2cuda_temp_202))
            {
#line 692 "MatrixModule.cs"
                csharp2cuda_temp_203 = ((size) > (4096));
            }
            else
            {
#line 692 "MatrixModule.cs"
                csharp2cuda_temp_203 = true;
            }
            if (csharp2cuda_temp_203)
            {
#line 692 "MatrixModule.cs"
#line 692 "MatrixModule.cs"
                int* csharp2cuda_temp_204 = &((output)->valid);
                (*(csharp2cuda_temp_204) = 0);
            }
        }
#line 694 "MatrixModule.cs"
        __syncthreads();
#line 695 "MatrixModule.cs"
        {
#line 695 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 695 "MatrixModule.cs"
                bool csharp2cuda_temp_207 = (output)->valid;
#line 695 "MatrixModule.cs"
                bool csharp2cuda_temp_208;
#line 695 "MatrixModule.cs"
                if (csharp2cuda_temp_207)
                {
#line 695 "MatrixModule.cs"
                    csharp2cuda_temp_208 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 695 "MatrixModule.cs"
                    csharp2cuda_temp_208 = false;
                }
                if (!(csharp2cuda_temp_208))
                    break;
#line 696 "MatrixModule.cs"
                {
#line 697 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 698 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 699 "MatrixModule.cs"
#line 699 "MatrixModule.cs"
                    double* csharp2cuda_temp_209 = &((result)[flat]);
#line 699 "MatrixModule.cs"
                    double csharp2cuda_temp_210;
#line 699 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 699 "MatrixModule.cs"
                        csharp2cuda_temp_210 = 1.0;
                    }
                    else
                    {
#line 699 "MatrixModule.cs"
                        csharp2cuda_temp_210 = 0.0;
                    }
                    (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
                }
#line 695 "MatrixModule.cs"
                int* csharp2cuda_temp_205 = &(flat);
#line 695 "MatrixModule.cs"
                int csharp2cuda_temp_206 = *(csharp2cuda_temp_205);
                (*(csharp2cuda_temp_205) = csharp2cuda_i32_add(csharp2cuda_temp_206, blockDim.x));
            }
        }
#line 701 "MatrixModule.cs"
        return;
    }
#line 704 "MatrixModule.cs"
    if (((opcode) == (13)))
#line 705 "MatrixModule.cs"
    {
#line 707 "MatrixModule.cs"
        int csharp2cuda_temp_211 = (first)->rows;
#line 707 "MatrixModule.cs"
        int csharp2cuda_temp_212 = (second)->rows;
#line 707 "MatrixModule.cs"
        long long tall = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_211)), ((long long)(csharp2cuda_temp_212)));
#line 708 "MatrixModule.cs"
        int csharp2cuda_temp_213 = (first)->columns;
#line 708 "MatrixModule.cs"
        int csharp2cuda_temp_214 = (second)->columns;
#line 708 "MatrixModule.cs"
        long long wide = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_213)), ((long long)(csharp2cuda_temp_214)));
#line 709 "MatrixModule.cs"
#line 709 "MatrixModule.cs"
        bool csharp2cuda_temp_215;
#line 709 "MatrixModule.cs"
        if (!(((tall) > (2147483647LL))))
        {
#line 709 "MatrixModule.cs"
            csharp2cuda_temp_215 = ((wide) > (2147483647LL));
        }
        else
        {
#line 709 "MatrixModule.cs"
            csharp2cuda_temp_215 = true;
        }
        if (csharp2cuda_temp_215)
#line 710 "MatrixModule.cs"
        {
#line 711 "MatrixModule.cs"
            if (((thread) == (0)))
#line 712 "MatrixModule.cs"
            {
#line 713 "MatrixModule.cs"
#line 713 "MatrixModule.cs"
                int* csharp2cuda_temp_216 = &((output)->count);
                (*(csharp2cuda_temp_216) = csharp2cuda_i32_neg(1));
#line 714 "MatrixModule.cs"
#line 714 "MatrixModule.cs"
                int* csharp2cuda_temp_217 = &((output)->valid);
                (*(csharp2cuda_temp_217) = 0);
            }
#line 716 "MatrixModule.cs"
            return;
        }
#line 718 "MatrixModule.cs"
        int rows = csharp2cuda_i32_from_bits(tall);
#line 719 "MatrixModule.cs"
        int columns = csharp2cuda_i32_from_bits(wide);
#line 720 "MatrixModule.cs"
#line 720 "MatrixModule.cs"
        bool csharp2cuda_temp_218 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_218)))
        {
#line 721 "MatrixModule.cs"
            return;
        }
#line 722 "MatrixModule.cs"
        __syncthreads();
#line 723 "MatrixModule.cs"
        {
#line 723 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 723 "MatrixModule.cs"
                bool csharp2cuda_temp_221 = (output)->valid;
#line 723 "MatrixModule.cs"
                bool csharp2cuda_temp_222;
#line 723 "MatrixModule.cs"
                if (csharp2cuda_temp_221)
                {
#line 723 "MatrixModule.cs"
                    csharp2cuda_temp_222 = ((flat) < (csharp2cuda_i32_mul(rows, columns)));
                }
                else
                {
#line 723 "MatrixModule.cs"
                    csharp2cuda_temp_222 = false;
                }
                if (!(csharp2cuda_temp_222))
                    break;
#line 724 "MatrixModule.cs"
                {
#line 725 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, columns);
#line 726 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, columns));
#line 727 "MatrixModule.cs"
                    int csharp2cuda_temp_223 = (second)->rows;
#line 727 "MatrixModule.cs"
                    int left_row = csharp2cuda_i32_div(row, csharp2cuda_temp_223);
#line 728 "MatrixModule.cs"
                    int csharp2cuda_temp_224 = (second)->rows;
#line 728 "MatrixModule.cs"
                    int right_row = csharp2cuda_i32_sub(row, csharp2cuda_i32_mul(left_row, csharp2cuda_temp_224));
#line 729 "MatrixModule.cs"
                    int csharp2cuda_temp_225 = (second)->columns;
#line 729 "MatrixModule.cs"
                    int left_column = csharp2cuda_i32_div(column, csharp2cuda_temp_225);
#line 730 "MatrixModule.cs"
                    int csharp2cuda_temp_226 = (second)->columns;
#line 730 "MatrixModule.cs"
                    int right_column = csharp2cuda_i32_sub(column, csharp2cuda_i32_mul(left_column, csharp2cuda_temp_226));
#line 731 "MatrixModule.cs"
#line 731 "MatrixModule.cs"
                    double* csharp2cuda_temp_227 = &((result)[flat]);
#line 731 "MatrixModule.cs"
                    int csharp2cuda_temp_228 = (first)->columns;
#line 731 "MatrixModule.cs"
                    double csharp2cuda_temp_229 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_row, csharp2cuda_temp_228), left_column)];
#line 732 "MatrixModule.cs"
                    int csharp2cuda_temp_230 = (second)->columns;
#line 732 "MatrixModule.cs"
                    double csharp2cuda_temp_231 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right_row, csharp2cuda_temp_230), right_column)];
                    (*(csharp2cuda_temp_227) = __dmul_rn(csharp2cuda_temp_229, csharp2cuda_temp_231));
#line 733 "MatrixModule.cs"
#line 733 "MatrixModule.cs"
                    double csharp2cuda_temp_232 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_232))))
                    {
#line 733 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 723 "MatrixModule.cs"
                int* csharp2cuda_temp_219 = &(flat);
#line 723 "MatrixModule.cs"
                int csharp2cuda_temp_220 = *(csharp2cuda_temp_219);
                (*(csharp2cuda_temp_219) = csharp2cuda_i32_add(csharp2cuda_temp_220, blockDim.x));
            }
        }
#line 735 "MatrixModule.cs"
        return;
    }
#line 738 "MatrixModule.cs"
    if (((opcode) == (14)))
#line 739 "MatrixModule.cs"
    {
#line 740 "MatrixModule.cs"
#line 740 "MatrixModule.cs"
        int csharp2cuda_temp_233 = (first)->rows;
#line 740 "MatrixModule.cs"
        bool csharp2cuda_temp_234 = mathblocks_set_vector_shape(output, csharp2cuda_temp_233);
        if ((!(csharp2cuda_temp_234)))
        {
#line 741 "MatrixModule.cs"
            return;
        }
#line 742 "MatrixModule.cs"
        if (((thread) == (0)))
#line 743 "MatrixModule.cs"
        {
#line 744 "MatrixModule.cs"
#line 744 "MatrixModule.cs"
            int csharp2cuda_temp_235 = (first)->columns;
#line 744 "MatrixModule.cs"
            int csharp2cuda_temp_236 = (second)->count;
            if (((csharp2cuda_temp_235) != (csharp2cuda_temp_236)))
            {
#line 744 "MatrixModule.cs"
#line 744 "MatrixModule.cs"
                int* csharp2cuda_temp_237 = &((output)->valid);
                (*(csharp2cuda_temp_237) = 0);
            }
        }
#line 746 "MatrixModule.cs"
        __syncthreads();
#line 747 "MatrixModule.cs"
        {
#line 747 "MatrixModule.cs"
            int row = thread;
            while (true)
            {
#line 747 "MatrixModule.cs"
                bool csharp2cuda_temp_240 = (output)->valid;
#line 747 "MatrixModule.cs"
                bool csharp2cuda_temp_241;
#line 747 "MatrixModule.cs"
                if (csharp2cuda_temp_240)
                {
#line 747 "MatrixModule.cs"
                    int csharp2cuda_temp_242 = (first)->rows;
#line 747 "MatrixModule.cs"
                    csharp2cuda_temp_241 = ((row) < (csharp2cuda_temp_242));
                }
                else
                {
#line 747 "MatrixModule.cs"
                    csharp2cuda_temp_241 = false;
                }
                if (!(csharp2cuda_temp_241))
                    break;
#line 748 "MatrixModule.cs"
                {
#line 749 "MatrixModule.cs"
                    double sum = 0.0;
#line 750 "MatrixModule.cs"
                    {
#line 750 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 750 "MatrixModule.cs"
                            int csharp2cuda_temp_244 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_244))))
                                break;
#line 751 "MatrixModule.cs"
#line 751 "MatrixModule.cs"
                            double* csharp2cuda_temp_245 = &(sum);
#line 751 "MatrixModule.cs"
                            double csharp2cuda_temp_246 = *(csharp2cuda_temp_245);
#line 751 "MatrixModule.cs"
                            int csharp2cuda_temp_247 = (first)->columns;
#line 751 "MatrixModule.cs"
                            double csharp2cuda_temp_248 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_247), column)];
#line 751 "MatrixModule.cs"
                            double csharp2cuda_temp_249 = (b)[column];
                            (*(csharp2cuda_temp_245) = __dadd_rn(csharp2cuda_temp_246, __dmul_rn(csharp2cuda_temp_248, csharp2cuda_temp_249)));
#line 750 "MatrixModule.cs"
                            int* csharp2cuda_temp_243 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_243));
                        }
                    }
#line 752 "MatrixModule.cs"
#line 752 "MatrixModule.cs"
                    double* csharp2cuda_temp_250 = &((result)[row]);
                    (*(csharp2cuda_temp_250) = sum);
#line 753 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 753 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 747 "MatrixModule.cs"
                int* csharp2cuda_temp_238 = &(row);
#line 747 "MatrixModule.cs"
                int csharp2cuda_temp_239 = *(csharp2cuda_temp_238);
                (*(csharp2cuda_temp_238) = csharp2cuda_i32_add(csharp2cuda_temp_239, blockDim.x));
            }
        }
#line 755 "MatrixModule.cs"
        return;
    }
#line 758 "MatrixModule.cs"
    if (((opcode) == (15)))
#line 759 "MatrixModule.cs"
    {
#line 760 "MatrixModule.cs"
#line 760 "MatrixModule.cs"
        int csharp2cuda_temp_251 = (first)->rows;
#line 760 "MatrixModule.cs"
        int csharp2cuda_temp_252 = (second)->columns;
#line 760 "MatrixModule.cs"
        bool csharp2cuda_temp_253 = mathblocks_matrix_shape(output, csharp2cuda_temp_251, csharp2cuda_temp_252);
        if ((!(csharp2cuda_temp_253)))
        {
#line 761 "MatrixModule.cs"
            return;
        }
#line 762 "MatrixModule.cs"
        if (((thread) == (0)))
#line 763 "MatrixModule.cs"
        {
#line 764 "MatrixModule.cs"
#line 764 "MatrixModule.cs"
            int csharp2cuda_temp_254 = (first)->columns;
#line 764 "MatrixModule.cs"
            int csharp2cuda_temp_255 = (second)->rows;
            if (((csharp2cuda_temp_254) != (csharp2cuda_temp_255)))
            {
#line 764 "MatrixModule.cs"
#line 764 "MatrixModule.cs"
                int* csharp2cuda_temp_256 = &((output)->valid);
                (*(csharp2cuda_temp_256) = 0);
            }
        }
#line 766 "MatrixModule.cs"
        __syncthreads();
#line 767 "MatrixModule.cs"
        {
#line 767 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 767 "MatrixModule.cs"
                bool csharp2cuda_temp_259 = (output)->valid;
#line 767 "MatrixModule.cs"
                bool csharp2cuda_temp_260;
#line 767 "MatrixModule.cs"
                if (csharp2cuda_temp_259)
                {
#line 767 "MatrixModule.cs"
                    int csharp2cuda_temp_261 = (output)->count;
#line 767 "MatrixModule.cs"
                    csharp2cuda_temp_260 = ((flat) < (csharp2cuda_temp_261));
                }
                else
                {
#line 767 "MatrixModule.cs"
                    csharp2cuda_temp_260 = false;
                }
                if (!(csharp2cuda_temp_260))
                    break;
#line 768 "MatrixModule.cs"
                {
#line 769 "MatrixModule.cs"
                    int csharp2cuda_temp_262 = (second)->columns;
#line 769 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_262);
#line 770 "MatrixModule.cs"
                    int csharp2cuda_temp_263 = (second)->columns;
#line 770 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_263));
#line 771 "MatrixModule.cs"
                    double sum = 0.0;
#line 772 "MatrixModule.cs"
                    {
#line 772 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 772 "MatrixModule.cs"
                            int csharp2cuda_temp_265 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_265))))
                                break;
#line 773 "MatrixModule.cs"
#line 773 "MatrixModule.cs"
                            double* csharp2cuda_temp_266 = &(sum);
#line 773 "MatrixModule.cs"
                            double csharp2cuda_temp_267 = *(csharp2cuda_temp_266);
#line 773 "MatrixModule.cs"
                            int csharp2cuda_temp_268 = (first)->columns;
#line 773 "MatrixModule.cs"
                            double csharp2cuda_temp_269 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_268), inner)];
#line 773 "MatrixModule.cs"
                            int csharp2cuda_temp_270 = (second)->columns;
#line 773 "MatrixModule.cs"
                            double csharp2cuda_temp_271 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_270), column)];
                            (*(csharp2cuda_temp_266) = __dadd_rn(csharp2cuda_temp_267, __dmul_rn(csharp2cuda_temp_269, csharp2cuda_temp_271)));
#line 772 "MatrixModule.cs"
                            int* csharp2cuda_temp_264 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_264));
                        }
                    }
#line 774 "MatrixModule.cs"
#line 774 "MatrixModule.cs"
                    double* csharp2cuda_temp_272 = &((result)[flat]);
                    (*(csharp2cuda_temp_272) = sum);
#line 775 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 775 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 767 "MatrixModule.cs"
                int* csharp2cuda_temp_257 = &(flat);
#line 767 "MatrixModule.cs"
                int csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
                (*(csharp2cuda_temp_257) = csharp2cuda_i32_add(csharp2cuda_temp_258, blockDim.x));
            }
        }
#line 777 "MatrixModule.cs"
        return;
    }
#line 780 "MatrixModule.cs"
    if (((opcode) == (16)))
#line 781 "MatrixModule.cs"
    {
#line 782 "MatrixModule.cs"
#line 782 "MatrixModule.cs"
        int csharp2cuda_temp_273 = (first)->count;
#line 782 "MatrixModule.cs"
        int csharp2cuda_temp_274 = (second)->count;
#line 782 "MatrixModule.cs"
        bool csharp2cuda_temp_275 = mathblocks_matrix_shape(output, csharp2cuda_temp_273, csharp2cuda_temp_274);
        if ((!(csharp2cuda_temp_275)))
        {
#line 783 "MatrixModule.cs"
            return;
        }
#line 784 "MatrixModule.cs"
        __syncthreads();
#line 785 "MatrixModule.cs"
        {
#line 785 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 785 "MatrixModule.cs"
                bool csharp2cuda_temp_278 = (output)->valid;
#line 785 "MatrixModule.cs"
                bool csharp2cuda_temp_279;
#line 785 "MatrixModule.cs"
                if (csharp2cuda_temp_278)
                {
#line 785 "MatrixModule.cs"
                    int csharp2cuda_temp_280 = (output)->count;
#line 785 "MatrixModule.cs"
                    csharp2cuda_temp_279 = ((flat) < (csharp2cuda_temp_280));
                }
                else
                {
#line 785 "MatrixModule.cs"
                    csharp2cuda_temp_279 = false;
                }
                if (!(csharp2cuda_temp_279))
                    break;
#line 786 "MatrixModule.cs"
                {
#line 787 "MatrixModule.cs"
                    int csharp2cuda_temp_281 = (second)->count;
#line 787 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_281);
#line 788 "MatrixModule.cs"
                    int csharp2cuda_temp_282 = (second)->count;
#line 788 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_282));
#line 789 "MatrixModule.cs"
#line 789 "MatrixModule.cs"
                    double* csharp2cuda_temp_283 = &((result)[flat]);
#line 789 "MatrixModule.cs"
                    double csharp2cuda_temp_284 = (a)[row];
#line 789 "MatrixModule.cs"
                    double csharp2cuda_temp_285 = (b)[column];
                    (*(csharp2cuda_temp_283) = __dmul_rn(csharp2cuda_temp_284, csharp2cuda_temp_285));
#line 790 "MatrixModule.cs"
#line 790 "MatrixModule.cs"
                    double csharp2cuda_temp_286 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_286))))
                    {
#line 790 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 785 "MatrixModule.cs"
                int* csharp2cuda_temp_276 = &(flat);
#line 785 "MatrixModule.cs"
                int csharp2cuda_temp_277 = *(csharp2cuda_temp_276);
                (*(csharp2cuda_temp_276) = csharp2cuda_i32_add(csharp2cuda_temp_277, blockDim.x));
            }
        }
#line 792 "MatrixModule.cs"
        return;
    }
#line 795 "MatrixModule.cs"
    if (((opcode) == (17)))
#line 796 "MatrixModule.cs"
    {
#line 797 "MatrixModule.cs"
        int rows = 0;
#line 798 "MatrixModule.cs"
        int columns = 0;
#line 799 "MatrixModule.cs"
        double csharp2cuda_temp_287 = (second)->scalar_value;
#line 799 "MatrixModule.cs"
        int* csharp2cuda_temp_288 = &(rows);
#line 799 "MatrixModule.cs"
        bool valid_rows = mathblocks_nonnegative_integer(csharp2cuda_temp_287, csharp2cuda_temp_288);
#line 800 "MatrixModule.cs"
        double csharp2cuda_temp_289 = (third)->scalar_value;
#line 800 "MatrixModule.cs"
        int* csharp2cuda_temp_290 = &(columns);
#line 800 "MatrixModule.cs"
        bool valid_columns = mathblocks_nonnegative_integer(csharp2cuda_temp_289, csharp2cuda_temp_290);
#line 801 "MatrixModule.cs"
#line 801 "MatrixModule.cs"
        bool csharp2cuda_temp_291 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_291)))
        {
#line 802 "MatrixModule.cs"
            return;
        }
#line 803 "MatrixModule.cs"
        if (((thread) == (0)))
#line 804 "MatrixModule.cs"
        {
#line 805 "MatrixModule.cs"
#line 805 "MatrixModule.cs"
            bool csharp2cuda_temp_292;
#line 805 "MatrixModule.cs"
            if (!((!(valid_rows))))
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_292 = (!(valid_columns));
            }
            else
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_292 = true;
            }
#line 805 "MatrixModule.cs"
            bool csharp2cuda_temp_293;
#line 805 "MatrixModule.cs"
            if (!(csharp2cuda_temp_292))
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_293 = ((rows) <= (0));
            }
            else
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_293 = true;
            }
#line 805 "MatrixModule.cs"
            bool csharp2cuda_temp_294;
#line 805 "MatrixModule.cs"
            if (!(csharp2cuda_temp_293))
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_294 = ((columns) <= (0));
            }
            else
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_294 = true;
            }
#line 805 "MatrixModule.cs"
            bool csharp2cuda_temp_295;
#line 805 "MatrixModule.cs"
            if (!(csharp2cuda_temp_294))
            {
#line 806 "MatrixModule.cs"
                int csharp2cuda_temp_296 = (first)->count;
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_295 = ((csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)))) != (((long long)(csharp2cuda_temp_296))));
            }
            else
            {
#line 805 "MatrixModule.cs"
                csharp2cuda_temp_295 = true;
            }
            if (csharp2cuda_temp_295)
#line 807 "MatrixModule.cs"
            {
#line 808 "MatrixModule.cs"
#line 808 "MatrixModule.cs"
                int* csharp2cuda_temp_297 = &((output)->valid);
                (*(csharp2cuda_temp_297) = 0);
            }
        }
#line 811 "MatrixModule.cs"
        __syncthreads();
#line 812 "MatrixModule.cs"
        {
#line 812 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 812 "MatrixModule.cs"
                bool csharp2cuda_temp_300 = (output)->valid;
#line 812 "MatrixModule.cs"
                bool csharp2cuda_temp_301;
#line 812 "MatrixModule.cs"
                if (csharp2cuda_temp_300)
                {
#line 812 "MatrixModule.cs"
                    int csharp2cuda_temp_302 = (first)->count;
#line 812 "MatrixModule.cs"
                    csharp2cuda_temp_301 = ((index) < (csharp2cuda_temp_302));
                }
                else
                {
#line 812 "MatrixModule.cs"
                    csharp2cuda_temp_301 = false;
                }
                if (!(csharp2cuda_temp_301))
                    break;
#line 813 "MatrixModule.cs"
#line 813 "MatrixModule.cs"
                double* csharp2cuda_temp_303 = &((result)[index]);
#line 813 "MatrixModule.cs"
                double csharp2cuda_temp_304 = (a)[index];
                (*(csharp2cuda_temp_303) = csharp2cuda_temp_304);
#line 812 "MatrixModule.cs"
                int* csharp2cuda_temp_298 = &(index);
#line 812 "MatrixModule.cs"
                int csharp2cuda_temp_299 = *(csharp2cuda_temp_298);
                (*(csharp2cuda_temp_298) = csharp2cuda_i32_add(csharp2cuda_temp_299, blockDim.x));
            }
        }
#line 814 "MatrixModule.cs"
        return;
    }
#line 817 "MatrixModule.cs"
    if (((opcode) == (20)))
#line 818 "MatrixModule.cs"
    {
#line 819 "MatrixModule.cs"
#line 819 "MatrixModule.cs"
        int csharp2cuda_temp_305 = (first)->rows;
#line 819 "MatrixModule.cs"
        int csharp2cuda_temp_306 = (first)->columns;
#line 819 "MatrixModule.cs"
        bool csharp2cuda_temp_307 = mathblocks_matrix_shape(output, csharp2cuda_temp_305, csharp2cuda_temp_306);
        if ((!(csharp2cuda_temp_307)))
        {
#line 820 "MatrixModule.cs"
            return;
        }
#line 821 "MatrixModule.cs"
        __syncthreads();
#line 822 "MatrixModule.cs"
        {
#line 822 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 822 "MatrixModule.cs"
                bool csharp2cuda_temp_310 = (output)->valid;
#line 822 "MatrixModule.cs"
                bool csharp2cuda_temp_311;
#line 822 "MatrixModule.cs"
                if (csharp2cuda_temp_310)
                {
#line 822 "MatrixModule.cs"
                    int csharp2cuda_temp_312 = (first)->count;
#line 822 "MatrixModule.cs"
                    csharp2cuda_temp_311 = ((index) < (csharp2cuda_temp_312));
                }
                else
                {
#line 822 "MatrixModule.cs"
                    csharp2cuda_temp_311 = false;
                }
                if (!(csharp2cuda_temp_311))
                    break;
#line 823 "MatrixModule.cs"
                {
#line 824 "MatrixModule.cs"
#line 824 "MatrixModule.cs"
                    double* csharp2cuda_temp_313 = &((result)[index]);
#line 824 "MatrixModule.cs"
                    double csharp2cuda_temp_314 = (a)[index];
#line 824 "MatrixModule.cs"
                    double csharp2cuda_temp_315 = (second)->scalar_value;
                    (*(csharp2cuda_temp_313) = __dmul_rn(csharp2cuda_temp_314, csharp2cuda_temp_315));
#line 825 "MatrixModule.cs"
#line 825 "MatrixModule.cs"
                    double csharp2cuda_temp_316 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_316))))
                    {
#line 825 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 822 "MatrixModule.cs"
                int* csharp2cuda_temp_308 = &(index);
#line 822 "MatrixModule.cs"
                int csharp2cuda_temp_309 = *(csharp2cuda_temp_308);
                (*(csharp2cuda_temp_308) = csharp2cuda_i32_add(csharp2cuda_temp_309, blockDim.x));
            }
        }
#line 827 "MatrixModule.cs"
        return;
    }
#line 830 "MatrixModule.cs"
    if (((opcode) == (21)))
#line 831 "MatrixModule.cs"
    {
#line 832 "MatrixModule.cs"
#line 832 "MatrixModule.cs"
        int csharp2cuda_temp_317 = (first)->count;
#line 832 "MatrixModule.cs"
        bool csharp2cuda_temp_318 = mathblocks_matrix_shape(output, 2, csharp2cuda_temp_317);
        if ((!(csharp2cuda_temp_318)))
        {
#line 833 "MatrixModule.cs"
            return;
        }
#line 834 "MatrixModule.cs"
        if (((thread) == (0)))
#line 835 "MatrixModule.cs"
        {
#line 836 "MatrixModule.cs"
#line 836 "MatrixModule.cs"
            int csharp2cuda_temp_319 = (first)->count;
#line 836 "MatrixModule.cs"
            int csharp2cuda_temp_320 = (second)->count;
            if (((csharp2cuda_temp_319) != (csharp2cuda_temp_320)))
            {
#line 836 "MatrixModule.cs"
#line 836 "MatrixModule.cs"
                int* csharp2cuda_temp_321 = &((output)->valid);
                (*(csharp2cuda_temp_321) = 0);
            }
        }
#line 838 "MatrixModule.cs"
        __syncthreads();
#line 839 "MatrixModule.cs"
        {
#line 839 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 839 "MatrixModule.cs"
                bool csharp2cuda_temp_324 = (output)->valid;
#line 839 "MatrixModule.cs"
                bool csharp2cuda_temp_325;
#line 839 "MatrixModule.cs"
                if (csharp2cuda_temp_324)
                {
#line 839 "MatrixModule.cs"
                    int csharp2cuda_temp_326 = (first)->count;
#line 839 "MatrixModule.cs"
                    csharp2cuda_temp_325 = ((index) < (csharp2cuda_temp_326));
                }
                else
                {
#line 839 "MatrixModule.cs"
                    csharp2cuda_temp_325 = false;
                }
                if (!(csharp2cuda_temp_325))
                    break;
#line 840 "MatrixModule.cs"
                {
#line 841 "MatrixModule.cs"
#line 841 "MatrixModule.cs"
                    double* csharp2cuda_temp_327 = &((result)[index]);
#line 841 "MatrixModule.cs"
                    double csharp2cuda_temp_328 = (a)[index];
                    (*(csharp2cuda_temp_327) = csharp2cuda_temp_328);
#line 842 "MatrixModule.cs"
#line 842 "MatrixModule.cs"
                    int csharp2cuda_temp_329 = (first)->count;
#line 842 "MatrixModule.cs"
                    double* csharp2cuda_temp_330 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_329, index)]);
#line 842 "MatrixModule.cs"
                    double csharp2cuda_temp_331 = (b)[index];
                    (*(csharp2cuda_temp_330) = csharp2cuda_temp_331);
                }
#line 839 "MatrixModule.cs"
                int* csharp2cuda_temp_322 = &(index);
#line 839 "MatrixModule.cs"
                int csharp2cuda_temp_323 = *(csharp2cuda_temp_322);
                (*(csharp2cuda_temp_322) = csharp2cuda_i32_add(csharp2cuda_temp_323, blockDim.x));
            }
        }
#line 844 "MatrixModule.cs"
        return;
    }
#line 847 "MatrixModule.cs"
    if (((opcode) == (24)))
#line 848 "MatrixModule.cs"
    {
#line 849 "MatrixModule.cs"
        if (((thread) == (0)))
#line 850 "MatrixModule.cs"
        {
#line 851 "MatrixModule.cs"
#line 851 "MatrixModule.cs"
            int csharp2cuda_temp_332 = (first)->rows;
#line 851 "MatrixModule.cs"
            int csharp2cuda_temp_333 = (first)->columns;
            if (((csharp2cuda_temp_332) != (csharp2cuda_temp_333)))
#line 852 "MatrixModule.cs"
            {
#line 853 "MatrixModule.cs"
#line 853 "MatrixModule.cs"
                int* csharp2cuda_temp_334 = &((output)->valid);
                (*(csharp2cuda_temp_334) = 0);
#line 854 "MatrixModule.cs"
                return;
            }
#line 856 "MatrixModule.cs"
            double trace = 0.0;
#line 857 "MatrixModule.cs"
            {
#line 857 "MatrixModule.cs"
                int index = 0;
                while (true)
                {
#line 857 "MatrixModule.cs"
                    int csharp2cuda_temp_336 = (first)->rows;
                    if (!(((index) < (csharp2cuda_temp_336))))
                        break;
#line 858 "MatrixModule.cs"
#line 858 "MatrixModule.cs"
                    double* csharp2cuda_temp_337 = &(trace);
#line 858 "MatrixModule.cs"
                    double csharp2cuda_temp_338 = *(csharp2cuda_temp_337);
#line 858 "MatrixModule.cs"
                    int csharp2cuda_temp_339 = (first)->columns;
#line 858 "MatrixModule.cs"
                    double csharp2cuda_temp_340 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_339), index)];
                    (*(csharp2cuda_temp_337) = __dadd_rn(csharp2cuda_temp_338, csharp2cuda_temp_340));
#line 857 "MatrixModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                }
            }
#line 859 "MatrixModule.cs"
#line 859 "MatrixModule.cs"
            double* csharp2cuda_temp_341 = &((output)->scalar_value);
            (*(csharp2cuda_temp_341) = trace);
#line 860 "MatrixModule.cs"
            if ((!(isfinite(trace))))
            {
#line 860 "MatrixModule.cs"
#line 860 "MatrixModule.cs"
                int* csharp2cuda_temp_342 = &((output)->valid);
                (*(csharp2cuda_temp_342) = 0);
            }
        }
#line 862 "MatrixModule.cs"
        return;
    }
#line 865 "MatrixModule.cs"
    if (((opcode) == (25)))
#line 866 "MatrixModule.cs"
    {
#line 867 "MatrixModule.cs"
#line 867 "MatrixModule.cs"
        int csharp2cuda_temp_343 = (first)->columns;
#line 867 "MatrixModule.cs"
        int csharp2cuda_temp_344 = (first)->rows;
#line 867 "MatrixModule.cs"
        bool csharp2cuda_temp_345 = mathblocks_matrix_shape(output, csharp2cuda_temp_343, csharp2cuda_temp_344);
        if ((!(csharp2cuda_temp_345)))
        {
#line 868 "MatrixModule.cs"
            return;
        }
#line 869 "MatrixModule.cs"
        __syncthreads();
#line 870 "MatrixModule.cs"
        {
#line 870 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 870 "MatrixModule.cs"
                bool csharp2cuda_temp_348 = (output)->valid;
#line 870 "MatrixModule.cs"
                bool csharp2cuda_temp_349;
#line 870 "MatrixModule.cs"
                if (csharp2cuda_temp_348)
                {
#line 870 "MatrixModule.cs"
                    int csharp2cuda_temp_350 = (output)->count;
#line 870 "MatrixModule.cs"
                    csharp2cuda_temp_349 = ((flat) < (csharp2cuda_temp_350));
                }
                else
                {
#line 870 "MatrixModule.cs"
                    csharp2cuda_temp_349 = false;
                }
                if (!(csharp2cuda_temp_349))
                    break;
#line 871 "MatrixModule.cs"
                {
#line 872 "MatrixModule.cs"
                    int csharp2cuda_temp_351 = (first)->rows;
#line 872 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_351);
#line 873 "MatrixModule.cs"
                    int csharp2cuda_temp_352 = (first)->rows;
#line 873 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_352));
#line 874 "MatrixModule.cs"
#line 874 "MatrixModule.cs"
                    double* csharp2cuda_temp_353 = &((result)[flat]);
#line 874 "MatrixModule.cs"
                    int csharp2cuda_temp_354 = (first)->columns;
#line 874 "MatrixModule.cs"
                    double csharp2cuda_temp_355 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_354), row)];
                    (*(csharp2cuda_temp_353) = csharp2cuda_temp_355);
                }
#line 870 "MatrixModule.cs"
                int* csharp2cuda_temp_346 = &(flat);
#line 870 "MatrixModule.cs"
                int csharp2cuda_temp_347 = *(csharp2cuda_temp_346);
                (*(csharp2cuda_temp_346) = csharp2cuda_i32_add(csharp2cuda_temp_347, blockDim.x));
            }
        }
#line 876 "MatrixModule.cs"
        return;
    }
#line 879 "MatrixModule.cs"
    if (((thread) != (0)))
    {
#line 880 "MatrixModule.cs"
        return;
    }
#line 882 "MatrixModule.cs"
    if (((opcode) == (26)))
#line 883 "MatrixModule.cs"
    {
#line 884 "MatrixModule.cs"
#line 884 "MatrixModule.cs"
        int csharp2cuda_temp_356 = (first)->rows;
#line 884 "MatrixModule.cs"
        int csharp2cuda_temp_357 = (first)->columns;
#line 884 "MatrixModule.cs"
        bool csharp2cuda_temp_358;
#line 884 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_356) != (csharp2cuda_temp_357))))
        {
#line 884 "MatrixModule.cs"
            csharp2cuda_temp_358 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 884 "MatrixModule.cs"
            csharp2cuda_temp_358 = true;
        }
        if (csharp2cuda_temp_358)
#line 885 "MatrixModule.cs"
        {
#line 886 "MatrixModule.cs"
#line 886 "MatrixModule.cs"
            int* csharp2cuda_temp_359 = &((output)->valid);
            (*(csharp2cuda_temp_359) = 0);
#line 887 "MatrixModule.cs"
            return;
        }
#line 889 "MatrixModule.cs"
#line 889 "MatrixModule.cs"
        double* csharp2cuda_temp_360 = &((output)->scalar_value);
#line 889 "MatrixModule.cs"
        int csharp2cuda_temp_361 = (first)->rows;
#line 889 "MatrixModule.cs"
        double csharp2cuda_temp_362 = mathblocks_matrix_determinant(a, csharp2cuda_temp_361, scratch);
        (*(csharp2cuda_temp_360) = csharp2cuda_temp_362);
#line 890 "MatrixModule.cs"
#line 890 "MatrixModule.cs"
        double csharp2cuda_temp_363 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_363))))
        {
#line 890 "MatrixModule.cs"
#line 890 "MatrixModule.cs"
            int* csharp2cuda_temp_364 = &((output)->valid);
            (*(csharp2cuda_temp_364) = 0);
        }
#line 891 "MatrixModule.cs"
        return;
    }
#line 894 "MatrixModule.cs"
    if (((opcode) == (27)))
#line 895 "MatrixModule.cs"
    {
#line 896 "MatrixModule.cs"
        int size = (first)->rows;
#line 897 "MatrixModule.cs"
        int count = (first)->count;
#line 898 "MatrixModule.cs"
#line 898 "MatrixModule.cs"
        int csharp2cuda_temp_365 = (first)->columns;
#line 898 "MatrixModule.cs"
        bool csharp2cuda_temp_366;
#line 898 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_365))))
        {
#line 898 "MatrixModule.cs"
            csharp2cuda_temp_366 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 898 "MatrixModule.cs"
            csharp2cuda_temp_366 = true;
        }
        if (csharp2cuda_temp_366)
#line 899 "MatrixModule.cs"
        {
#line 900 "MatrixModule.cs"
#line 900 "MatrixModule.cs"
            int* csharp2cuda_temp_367 = &((output)->valid);
            (*(csharp2cuda_temp_367) = 0);
#line 901 "MatrixModule.cs"
            return;
        }
#line 903 "MatrixModule.cs"
#line 903 "MatrixModule.cs"
        bool csharp2cuda_temp_368 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_368)))
        {
#line 904 "MatrixModule.cs"
            return;
        }
#line 905 "MatrixModule.cs"
        double norm = 0.0;
#line 906 "MatrixModule.cs"
        {
#line 906 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 907 "MatrixModule.cs"
                {
#line 908 "MatrixModule.cs"
                    double row_sum = 0.0;
#line 909 "MatrixModule.cs"
                    {
#line 909 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 910 "MatrixModule.cs"
#line 910 "MatrixModule.cs"
                            double* csharp2cuda_temp_371 = &(row_sum);
#line 910 "MatrixModule.cs"
                            double csharp2cuda_temp_372 = *(csharp2cuda_temp_371);
#line 910 "MatrixModule.cs"
                            double csharp2cuda_temp_373 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                            (*(csharp2cuda_temp_371) = __dadd_rn(csharp2cuda_temp_372, fabs(csharp2cuda_temp_373)));
#line 909 "MatrixModule.cs"
                            int* csharp2cuda_temp_370 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_370));
                        }
                    }
#line 911 "MatrixModule.cs"
                    if (((row_sum) > (norm)))
                    {
#line 911 "MatrixModule.cs"
#line 911 "MatrixModule.cs"
                        double* csharp2cuda_temp_374 = &(norm);
                        (*(csharp2cuda_temp_374) = row_sum);
                    }
                }
#line 906 "MatrixModule.cs"
                int* csharp2cuda_temp_369 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_369));
            }
        }
#line 914 "MatrixModule.cs"
        if ((!(isfinite(norm))))
#line 915 "MatrixModule.cs"
        {
#line 916 "MatrixModule.cs"
#line 916 "MatrixModule.cs"
            int* csharp2cuda_temp_375 = &((output)->valid);
            (*(csharp2cuda_temp_375) = 0);
#line 917 "MatrixModule.cs"
            return;
        }
#line 921 "MatrixModule.cs"
        double trace = 0.0;
#line 922 "MatrixModule.cs"
        {
#line 922 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 923 "MatrixModule.cs"
#line 923 "MatrixModule.cs"
                double* csharp2cuda_temp_377 = &(trace);
#line 923 "MatrixModule.cs"
                double csharp2cuda_temp_378 = *(csharp2cuda_temp_377);
#line 923 "MatrixModule.cs"
                double csharp2cuda_temp_379 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
                (*(csharp2cuda_temp_377) = __dadd_rn(csharp2cuda_temp_378, csharp2cuda_temp_379));
#line 922 "MatrixModule.cs"
                int* csharp2cuda_temp_376 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_376));
            }
        }
#line 924 "MatrixModule.cs"
#line 924 "MatrixModule.cs"
        double csharp2cuda_temp_380 = __ddiv_rn(trace, ((double)(size)));
        if (((csharp2cuda_temp_380) > (__dadd_rn(709.782712893384, __dmul_rn(0.5, __dmul_rn(mathblocks_binary_logarithm(((double)(size))), 0.6931471805599453))))))
#line 925 "MatrixModule.cs"
        {
#line 926 "MatrixModule.cs"
#line 926 "MatrixModule.cs"
            int* csharp2cuda_temp_381 = &((output)->valid);
            (*(csharp2cuda_temp_381) = 0);
#line 927 "MatrixModule.cs"
            return;
        }
#line 929 "MatrixModule.cs"
        int csharp2cuda_temp_382;
#line 929 "MatrixModule.cs"
        if (((norm) > (1.0)))
        {
#line 929 "MatrixModule.cs"
            csharp2cuda_temp_382 = csharp2cuda_f64_to_i32(ceil(mathblocks_binary_logarithm(norm)));
        }
        else
        {
#line 929 "MatrixModule.cs"
            csharp2cuda_temp_382 = 0;
        }
#line 929 "MatrixModule.cs"
        int scaling = csharp2cuda_temp_382;
#line 930 "MatrixModule.cs"
        if (((scaling) < (0)))
        {
#line 930 "MatrixModule.cs"
#line 930 "MatrixModule.cs"
            int* csharp2cuda_temp_383 = &(scaling);
            (*(csharp2cuda_temp_383) = 0);
        }
#line 931 "MatrixModule.cs"
        double scale = mathblocks_power(2.0, ((double)(csharp2cuda_i32_neg(scaling))));
#line 932 "MatrixModule.cs"
        double* scaled = scratch;
#line 933 "MatrixModule.cs"
        double* term = csharp2cuda_pointer_add(scratch, count);
#line 934 "MatrixModule.cs"
        double* temporary = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(count, 2));
#line 935 "MatrixModule.cs"
        {
#line 935 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 936 "MatrixModule.cs"
                {
#line 937 "MatrixModule.cs"
#line 937 "MatrixModule.cs"
                    double* csharp2cuda_temp_385 = &((scaled)[index]);
#line 937 "MatrixModule.cs"
                    double csharp2cuda_temp_386 = (a)[index];
                    (*(csharp2cuda_temp_385) = __dmul_rn(csharp2cuda_temp_386, scale));
#line 938 "MatrixModule.cs"
#line 938 "MatrixModule.cs"
                    double* csharp2cuda_temp_387 = &((result)[index]);
                    (*(csharp2cuda_temp_387) = 0.0);
#line 939 "MatrixModule.cs"
#line 939 "MatrixModule.cs"
                    double* csharp2cuda_temp_388 = &((term)[index]);
                    (*(csharp2cuda_temp_388) = 0.0);
                }
#line 935 "MatrixModule.cs"
                int* csharp2cuda_temp_384 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_384));
            }
        }
#line 941 "MatrixModule.cs"
        {
#line 941 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 942 "MatrixModule.cs"
                {
#line 943 "MatrixModule.cs"
#line 943 "MatrixModule.cs"
                    double* csharp2cuda_temp_390 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_390) = 1.0);
#line 944 "MatrixModule.cs"
#line 944 "MatrixModule.cs"
                    double* csharp2cuda_temp_391 = &((term)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_391) = 1.0);
                }
#line 941 "MatrixModule.cs"
                int* csharp2cuda_temp_389 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_389));
            }
        }
#line 946 "MatrixModule.cs"
        {
#line 946 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
                if (!(((order) <= (48))))
                    break;
#line 947 "MatrixModule.cs"
                {
#line 948 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(term, scaled, size, temporary);
#line 949 "MatrixModule.cs"
                    double order_scale = __ddiv_rn(1.0, ((double)(order)));
#line 950 "MatrixModule.cs"
                    {
#line 950 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 951 "MatrixModule.cs"
                            {
#line 952 "MatrixModule.cs"
#line 952 "MatrixModule.cs"
                                double* csharp2cuda_temp_394 = &((term)[index]);
#line 952 "MatrixModule.cs"
                                double csharp2cuda_temp_395 = (temporary)[index];
                                (*(csharp2cuda_temp_394) = __dmul_rn(csharp2cuda_temp_395, order_scale));
#line 953 "MatrixModule.cs"
#line 953 "MatrixModule.cs"
                                double* csharp2cuda_temp_396 = &((result)[index]);
#line 953 "MatrixModule.cs"
                                double csharp2cuda_temp_397 = *(csharp2cuda_temp_396);
#line 953 "MatrixModule.cs"
                                double csharp2cuda_temp_398 = (term)[index];
                                (*(csharp2cuda_temp_396) = __dadd_rn(csharp2cuda_temp_397, csharp2cuda_temp_398));
                            }
#line 950 "MatrixModule.cs"
                            int* csharp2cuda_temp_393 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_393));
                        }
                    }
                }
#line 946 "MatrixModule.cs"
                int* csharp2cuda_temp_392 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_392));
            }
        }
#line 956 "MatrixModule.cs"
        {
#line 956 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (scaling))))
                    break;
#line 957 "MatrixModule.cs"
                {
#line 958 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, result, size, temporary);
#line 959 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 956 "MatrixModule.cs"
                int* csharp2cuda_temp_399 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_399));
            }
        }
#line 961 "MatrixModule.cs"
        {
#line 961 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 962 "MatrixModule.cs"
#line 962 "MatrixModule.cs"
                double csharp2cuda_temp_401 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_401))))
                {
#line 962 "MatrixModule.cs"
#line 962 "MatrixModule.cs"
                    int* csharp2cuda_temp_402 = &((output)->valid);
                    (*(csharp2cuda_temp_402) = 0);
                }
#line 961 "MatrixModule.cs"
                int* csharp2cuda_temp_400 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_400));
            }
        }
#line 963 "MatrixModule.cs"
        return;
    }
#line 966 "MatrixModule.cs"
    if (((opcode) == (28)))
#line 967 "MatrixModule.cs"
    {
#line 968 "MatrixModule.cs"
        int exponent = 0;
#line 969 "MatrixModule.cs"
#line 969 "MatrixModule.cs"
        int csharp2cuda_temp_403 = (first)->rows;
#line 969 "MatrixModule.cs"
        int csharp2cuda_temp_404 = (first)->columns;
#line 969 "MatrixModule.cs"
        bool csharp2cuda_temp_405;
#line 969 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_403) != (csharp2cuda_temp_404))))
        {
#line 970 "MatrixModule.cs"
            double csharp2cuda_temp_406 = (second)->scalar_value;
#line 970 "MatrixModule.cs"
            int* csharp2cuda_temp_407 = &(exponent);
#line 970 "MatrixModule.cs"
            bool csharp2cuda_temp_408 = mathblocks_nonnegative_integer(csharp2cuda_temp_406, csharp2cuda_temp_407);
#line 969 "MatrixModule.cs"
            csharp2cuda_temp_405 = (!(csharp2cuda_temp_408));
        }
        else
        {
#line 969 "MatrixModule.cs"
            csharp2cuda_temp_405 = true;
        }
#line 969 "MatrixModule.cs"
        bool csharp2cuda_temp_409;
#line 969 "MatrixModule.cs"
        if (!(csharp2cuda_temp_405))
        {
#line 969 "MatrixModule.cs"
            csharp2cuda_temp_409 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 969 "MatrixModule.cs"
            csharp2cuda_temp_409 = true;
        }
        if (csharp2cuda_temp_409)
#line 972 "MatrixModule.cs"
        {
#line 973 "MatrixModule.cs"
#line 973 "MatrixModule.cs"
            int* csharp2cuda_temp_410 = &((output)->valid);
            (*(csharp2cuda_temp_410) = 0);
#line 974 "MatrixModule.cs"
            return;
        }
#line 976 "MatrixModule.cs"
        int size = (first)->rows;
#line 977 "MatrixModule.cs"
        int count = (first)->count;
#line 978 "MatrixModule.cs"
#line 978 "MatrixModule.cs"
        bool csharp2cuda_temp_411 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_411)))
        {
#line 979 "MatrixModule.cs"
            return;
        }
#line 980 "MatrixModule.cs"
        double* power = scratch;
#line 981 "MatrixModule.cs"
        double* temporary = csharp2cuda_pointer_add(scratch, count);
#line 982 "MatrixModule.cs"
        mathblocks_matrix_copy(a, power, count);
#line 983 "MatrixModule.cs"
        {
#line 983 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 984 "MatrixModule.cs"
#line 984 "MatrixModule.cs"
                double* csharp2cuda_temp_413 = &((result)[index]);
                (*(csharp2cuda_temp_413) = 0.0);
#line 983 "MatrixModule.cs"
                int* csharp2cuda_temp_412 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_412));
            }
        }
#line 985 "MatrixModule.cs"
        {
#line 985 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 986 "MatrixModule.cs"
#line 986 "MatrixModule.cs"
                double* csharp2cuda_temp_415 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                (*(csharp2cuda_temp_415) = 1.0);
#line 985 "MatrixModule.cs"
                int* csharp2cuda_temp_414 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_414));
            }
        }
#line 987 "MatrixModule.cs"
        while (true)
        {
            if (!(((exponent) > (0))))
                break;
#line 988 "MatrixModule.cs"
            {
#line 989 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(exponent, 1)) != (0)))
#line 990 "MatrixModule.cs"
                {
#line 991 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, power, size, temporary);
#line 992 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 994 "MatrixModule.cs"
#line 994 "MatrixModule.cs"
                int* csharp2cuda_temp_416 = &(exponent);
#line 994 "MatrixModule.cs"
                int csharp2cuda_temp_417 = *(csharp2cuda_temp_416);
                (*(csharp2cuda_temp_416) = csharp2cuda_i32_shr(csharp2cuda_temp_417, 1));
#line 995 "MatrixModule.cs"
                if (((exponent) > (0)))
#line 996 "MatrixModule.cs"
                {
#line 997 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(power, power, size, temporary);
#line 998 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, power, count);
                }
            }
        }
#line 1001 "MatrixModule.cs"
        {
#line 1001 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 1002 "MatrixModule.cs"
#line 1002 "MatrixModule.cs"
                double csharp2cuda_temp_419 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_419))))
                {
#line 1002 "MatrixModule.cs"
#line 1002 "MatrixModule.cs"
                    int* csharp2cuda_temp_420 = &((output)->valid);
                    (*(csharp2cuda_temp_420) = 0);
                }
#line 1001 "MatrixModule.cs"
                int* csharp2cuda_temp_418 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_418));
            }
        }
#line 1003 "MatrixModule.cs"
        return;
    }
#line 1006 "MatrixModule.cs"
    if (((opcode) == (29)))
#line 1007 "MatrixModule.cs"
    {
#line 1008 "MatrixModule.cs"
        int size = (first)->rows;
#line 1009 "MatrixModule.cs"
#line 1009 "MatrixModule.cs"
        int csharp2cuda_temp_421 = (first)->columns;
#line 1009 "MatrixModule.cs"
        bool csharp2cuda_temp_422;
#line 1009 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_421))))
        {
#line 1009 "MatrixModule.cs"
            csharp2cuda_temp_422 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1009 "MatrixModule.cs"
            csharp2cuda_temp_422 = true;
        }
        if (csharp2cuda_temp_422)
#line 1010 "MatrixModule.cs"
        {
#line 1011 "MatrixModule.cs"
#line 1011 "MatrixModule.cs"
            int* csharp2cuda_temp_423 = &((output)->valid);
            (*(csharp2cuda_temp_423) = 0);
#line 1012 "MatrixModule.cs"
            return;
        }
#line 1014 "MatrixModule.cs"
#line 1014 "MatrixModule.cs"
        bool csharp2cuda_temp_424 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_424)))
        {
#line 1015 "MatrixModule.cs"
            return;
        }
#line 1016 "MatrixModule.cs"
        double* augmented = scratch;
#line 1017 "MatrixModule.cs"
        double* solution = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, csharp2cuda_i32_add(size, 1)));
#line 1018 "MatrixModule.cs"
        {
#line 1018 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (size))))
                    break;
#line 1019 "MatrixModule.cs"
                {
#line 1020 "MatrixModule.cs"
#line 1020 "MatrixModule.cs"
                    bool csharp2cuda_temp_426 = mathblocks_matrix_try_solve_basis(a, size, column, augmented, solution);
                    if ((!(csharp2cuda_temp_426)))
#line 1021 "MatrixModule.cs"
                    {
#line 1022 "MatrixModule.cs"
#line 1022 "MatrixModule.cs"
                        int* csharp2cuda_temp_427 = &((output)->valid);
                        (*(csharp2cuda_temp_427) = 0);
#line 1023 "MatrixModule.cs"
                        return;
                    }
#line 1025 "MatrixModule.cs"
                    {
#line 1025 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1026 "MatrixModule.cs"
#line 1026 "MatrixModule.cs"
                            double* csharp2cuda_temp_429 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 1026 "MatrixModule.cs"
                            double csharp2cuda_temp_430 = (solution)[row];
                            (*(csharp2cuda_temp_429) = csharp2cuda_temp_430);
#line 1025 "MatrixModule.cs"
                            int* csharp2cuda_temp_428 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_428));
                        }
                    }
                }
#line 1018 "MatrixModule.cs"
                int* csharp2cuda_temp_425 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_425));
            }
        }
#line 1028 "MatrixModule.cs"
        return;
    }
#line 1031 "MatrixModule.cs"
    if (((opcode) == (30)))
#line 1032 "MatrixModule.cs"
    {
#line 1034 "MatrixModule.cs"
#line 1034 "MatrixModule.cs"
        int csharp2cuda_temp_431 = (first)->rows;
#line 1034 "MatrixModule.cs"
        int csharp2cuda_temp_432 = (first)->columns;
#line 1034 "MatrixModule.cs"
        bool csharp2cuda_temp_433;
#line 1034 "MatrixModule.cs"
        if (((csharp2cuda_temp_431) == (csharp2cuda_temp_432)))
        {
#line 1034 "MatrixModule.cs"
            int csharp2cuda_temp_434 = (first)->rows;
#line 1034 "MatrixModule.cs"
            csharp2cuda_temp_433 = ((csharp2cuda_temp_434) > (0));
        }
        else
        {
#line 1034 "MatrixModule.cs"
            csharp2cuda_temp_433 = false;
        }
#line 1034 "MatrixModule.cs"
        bool csharp2cuda_temp_435;
#line 1034 "MatrixModule.cs"
        if (csharp2cuda_temp_433)
        {
#line 1034 "MatrixModule.cs"
            csharp2cuda_temp_435 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1034 "MatrixModule.cs"
            csharp2cuda_temp_435 = false;
        }
        if (csharp2cuda_temp_435)
#line 1035 "MatrixModule.cs"
        {
#line 1036 "MatrixModule.cs"
#line 1036 "MatrixModule.cs"
            int* csharp2cuda_temp_436 = &((output)->valid);
            (*(csharp2cuda_temp_436) = 0);
#line 1037 "MatrixModule.cs"
            return;
        }
#line 1039 "MatrixModule.cs"
#line 1039 "MatrixModule.cs"
        int* csharp2cuda_temp_437 = &((output)->boolean_value);
#line 1039 "MatrixModule.cs"
        int csharp2cuda_temp_438 = (first)->rows;
#line 1039 "MatrixModule.cs"
        int csharp2cuda_temp_439 = (first)->columns;
#line 1039 "MatrixModule.cs"
        bool csharp2cuda_temp_440;
#line 1039 "MatrixModule.cs"
        if (((csharp2cuda_temp_438) == (csharp2cuda_temp_439)))
        {
#line 1040 "MatrixModule.cs"
            int csharp2cuda_temp_441 = (first)->rows;
#line 1039 "MatrixModule.cs"
            csharp2cuda_temp_440 = mathblocks_matrix_is_positive_definite(a, csharp2cuda_temp_441, scratch);
        }
        else
        {
#line 1039 "MatrixModule.cs"
            csharp2cuda_temp_440 = false;
        }
        (*(csharp2cuda_temp_437) = csharp2cuda_temp_440);
#line 1041 "MatrixModule.cs"
        return;
    }
#line 1044 "MatrixModule.cs"
    if (((opcode) == (31)))
#line 1045 "MatrixModule.cs"
    {
#line 1046 "MatrixModule.cs"
#line 1046 "MatrixModule.cs"
        int* csharp2cuda_temp_442 = &((output)->boolean_value);
#line 1046 "MatrixModule.cs"
        int csharp2cuda_temp_443 = (first)->rows;
#line 1046 "MatrixModule.cs"
        int csharp2cuda_temp_444 = (first)->columns;
#line 1046 "MatrixModule.cs"
        int csharp2cuda_temp_445 = mathblocks_matrix_is_symmetric(a, csharp2cuda_temp_443, csharp2cuda_temp_444);
        (*(csharp2cuda_temp_442) = csharp2cuda_temp_445);
#line 1047 "MatrixModule.cs"
        return;
    }
#line 1050 "MatrixModule.cs"
    if (((opcode) == (32)))
#line 1051 "MatrixModule.cs"
    {
#line 1052 "MatrixModule.cs"
#line 1052 "MatrixModule.cs"
        int csharp2cuda_temp_446 = (first)->rows;
#line 1052 "MatrixModule.cs"
        bool csharp2cuda_temp_447;
#line 1052 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_446) > (8))))
        {
#line 1052 "MatrixModule.cs"
            int csharp2cuda_temp_448 = (first)->columns;
#line 1052 "MatrixModule.cs"
            csharp2cuda_temp_447 = ((csharp2cuda_temp_448) > (8));
        }
        else
        {
#line 1052 "MatrixModule.cs"
            csharp2cuda_temp_447 = true;
        }
#line 1052 "MatrixModule.cs"
        bool csharp2cuda_temp_449;
#line 1052 "MatrixModule.cs"
        if (!(csharp2cuda_temp_447))
        {
#line 1052 "MatrixModule.cs"
            csharp2cuda_temp_449 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1052 "MatrixModule.cs"
            csharp2cuda_temp_449 = true;
        }
        if (csharp2cuda_temp_449)
#line 1053 "MatrixModule.cs"
        {
#line 1054 "MatrixModule.cs"
#line 1054 "MatrixModule.cs"
            int* csharp2cuda_temp_450 = &((output)->valid);
            (*(csharp2cuda_temp_450) = 0);
#line 1055 "MatrixModule.cs"
            return;
        }
#line 1057 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1058 "MatrixModule.cs"
        int csharp2cuda_temp_451 = (first)->count;
#line 1058 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_451);
#line 1059 "MatrixModule.cs"
#line 1059 "MatrixModule.cs"
        int* csharp2cuda_temp_452 = &((output)->boolean_value);
        (*(csharp2cuda_temp_452) = 1);
#line 1060 "MatrixModule.cs"
        {
#line 1060 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
#line 1060 "MatrixModule.cs"
                bool csharp2cuda_temp_454 = (output)->boolean_value;
#line 1060 "MatrixModule.cs"
                bool csharp2cuda_temp_455;
#line 1060 "MatrixModule.cs"
                if (csharp2cuda_temp_454)
                {
#line 1061 "MatrixModule.cs"
                    int csharp2cuda_temp_456 = (first)->rows;
#line 1061 "MatrixModule.cs"
                    int csharp2cuda_temp_457 = (first)->columns;
#line 1061 "MatrixModule.cs"
                    int csharp2cuda_temp_458;
#line 1061 "MatrixModule.cs"
                    if (((csharp2cuda_temp_456) < (csharp2cuda_temp_457)))
                    {
#line 1061 "MatrixModule.cs"
                        csharp2cuda_temp_458 = (first)->rows;
                    }
                    else
                    {
#line 1061 "MatrixModule.cs"
                        csharp2cuda_temp_458 = (first)->columns;
                    }
#line 1060 "MatrixModule.cs"
                    csharp2cuda_temp_455 = ((order) <= (csharp2cuda_temp_458));
                }
                else
                {
#line 1060 "MatrixModule.cs"
                    csharp2cuda_temp_455 = false;
                }
                if (!(csharp2cuda_temp_455))
                    break;
#line 1062 "MatrixModule.cs"
                {
#line 1063 "MatrixModule.cs"
                    int csharp2cuda_temp_459 = (first)->rows;
#line 1063 "MatrixModule.cs"
                    int row_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_459);
#line 1064 "MatrixModule.cs"
                    int csharp2cuda_temp_460 = (first)->columns;
#line 1064 "MatrixModule.cs"
                    int column_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_460);
#line 1065 "MatrixModule.cs"
                    {
#line 1065 "MatrixModule.cs"
                        int row_mask = 1;
                        while (true)
                        {
#line 1065 "MatrixModule.cs"
                            bool csharp2cuda_temp_462 = (output)->boolean_value;
#line 1065 "MatrixModule.cs"
                            bool csharp2cuda_temp_463;
#line 1065 "MatrixModule.cs"
                            if (csharp2cuda_temp_462)
                            {
#line 1065 "MatrixModule.cs"
                                csharp2cuda_temp_463 = ((row_mask) < (row_limit));
                            }
                            else
                            {
#line 1065 "MatrixModule.cs"
                                csharp2cuda_temp_463 = false;
                            }
                            if (!(csharp2cuda_temp_463))
                                break;
#line 1066 "MatrixModule.cs"
                            {
#line 1067 "MatrixModule.cs"
                                if (((mathblocks_pop_count(row_mask)) != (order)))
                                {
#line 1068 "MatrixModule.cs"
                                    goto csharp2cuda_for_continue_42;
                                }
#line 1069 "MatrixModule.cs"
                                {
#line 1069 "MatrixModule.cs"
                                    int column_mask = 1;
                                    while (true)
                                    {
                                        if (!(((column_mask) < (column_limit))))
                                            break;
#line 1070 "MatrixModule.cs"
                                        {
#line 1071 "MatrixModule.cs"
                                            if (((mathblocks_pop_count(column_mask)) != (order)))
                                            {
#line 1072 "MatrixModule.cs"
                                                goto csharp2cuda_for_continue_41;
                                            }
#line 1073 "MatrixModule.cs"
#line 1075 "MatrixModule.cs"
                                            int csharp2cuda_temp_465 = (first)->columns;
                                            mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_465, row_mask, column_mask, order, submatrix);
#line 1080 "MatrixModule.cs"
#line 1080 "MatrixModule.cs"
                                            double csharp2cuda_temp_466 = mathblocks_matrix_determinant(submatrix, order, work);
                                            if (((csharp2cuda_temp_466) < (0.0)))
#line 1081 "MatrixModule.cs"
                                            {
#line 1082 "MatrixModule.cs"
#line 1082 "MatrixModule.cs"
                                                int* csharp2cuda_temp_467 = &((output)->boolean_value);
                                                (*(csharp2cuda_temp_467) = 0);
#line 1083 "MatrixModule.cs"
                                                break;
                                            }
                                        }
                                        csharp2cuda_for_continue_41:
#line 1069 "MatrixModule.cs"
                                        int* csharp2cuda_temp_464 = &(column_mask);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_464));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_42:
#line 1065 "MatrixModule.cs"
                            int* csharp2cuda_temp_461 = &(row_mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_461));
                        }
                    }
                }
#line 1061 "MatrixModule.cs"
                int* csharp2cuda_temp_453 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_453));
            }
        }
#line 1088 "MatrixModule.cs"
        return;
    }
#line 1091 "MatrixModule.cs"
#line 1091 "MatrixModule.cs"
    bool csharp2cuda_temp_468;
#line 1091 "MatrixModule.cs"
    if (!(((opcode) == (33))))
    {
#line 1091 "MatrixModule.cs"
        csharp2cuda_temp_468 = ((opcode) == (40));
    }
    else
    {
#line 1091 "MatrixModule.cs"
        csharp2cuda_temp_468 = true;
    }
#line 1091 "MatrixModule.cs"
    bool csharp2cuda_temp_469;
#line 1091 "MatrixModule.cs"
    if (!(csharp2cuda_temp_468))
    {
#line 1091 "MatrixModule.cs"
        csharp2cuda_temp_469 = ((opcode) == (43));
    }
    else
    {
#line 1091 "MatrixModule.cs"
        csharp2cuda_temp_469 = true;
    }
    if (csharp2cuda_temp_469)
#line 1092 "MatrixModule.cs"
    {
#line 1093 "MatrixModule.cs"
        int size = (first)->rows;
#line 1094 "MatrixModule.cs"
#line 1094 "MatrixModule.cs"
        int csharp2cuda_temp_470 = (first)->columns;
#line 1094 "MatrixModule.cs"
        bool csharp2cuda_temp_471;
#line 1094 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_470))))
        {
#line 1094 "MatrixModule.cs"
            csharp2cuda_temp_471 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1094 "MatrixModule.cs"
            csharp2cuda_temp_471 = true;
        }
        if (csharp2cuda_temp_471)
#line 1095 "MatrixModule.cs"
        {
#line 1096 "MatrixModule.cs"
#line 1096 "MatrixModule.cs"
            int* csharp2cuda_temp_472 = &((output)->valid);
            (*(csharp2cuda_temp_472) = 0);
#line 1097 "MatrixModule.cs"
            return;
        }
#line 1099 "MatrixModule.cs"
        double* csharp2cuda_temp_473;
#line 1099 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1099 "MatrixModule.cs"
            csharp2cuda_temp_473 = result;
        }
        else
        {
#line 1099 "MatrixModule.cs"
            int csharp2cuda_temp_474 = (first)->count;
#line 1099 "MatrixModule.cs"
            csharp2cuda_temp_473 = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_474);
        }
#line 1099 "MatrixModule.cs"
        double* eigenvalues = csharp2cuda_temp_473;
#line 1100 "MatrixModule.cs"
#line 1100 "MatrixModule.cs"
        bool csharp2cuda_temp_475;
#line 1100 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1100 "MatrixModule.cs"
            bool csharp2cuda_temp_476 = mathblocks_matrix_is_symmetric(a, size, size);
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_475 = (!(csharp2cuda_temp_476));
        }
        else
        {
#line 1100 "MatrixModule.cs"
            csharp2cuda_temp_475 = false;
        }
        if (csharp2cuda_temp_475)
#line 1101 "MatrixModule.cs"
        {
#line 1102 "MatrixModule.cs"
#line 1102 "MatrixModule.cs"
            int* csharp2cuda_temp_477 = &((output)->valid);
            (*(csharp2cuda_temp_477) = 0);
#line 1103 "MatrixModule.cs"
            return;
        }
#line 1105 "MatrixModule.cs"
#line 1105 "MatrixModule.cs"
        bool csharp2cuda_temp_478;
#line 1105 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1105 "MatrixModule.cs"
            bool csharp2cuda_temp_479 = mathblocks_set_vector_shape(output, size);
#line 1105 "MatrixModule.cs"
            csharp2cuda_temp_478 = (!(csharp2cuda_temp_479));
        }
        else
        {
#line 1105 "MatrixModule.cs"
            csharp2cuda_temp_478 = false;
        }
        if (csharp2cuda_temp_478)
        {
#line 1106 "MatrixModule.cs"
            return;
        }
#line 1107 "MatrixModule.cs"
#line 1107 "MatrixModule.cs"
        int csharp2cuda_temp_480 = (first)->count;
#line 1107 "MatrixModule.cs"
        int csharp2cuda_temp_481;
#line 1107 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1107 "MatrixModule.cs"
            csharp2cuda_temp_481 = 0;
        }
        else
        {
#line 1107 "MatrixModule.cs"
            csharp2cuda_temp_481 = size;
        }
        mathblocks_matrix_symmetric_eigenvalues(a, size, scratch, eigenvalues, csharp2cuda_pointer_add(csharp2cuda_pointer_add(scratch, csharp2cuda_temp_480), csharp2cuda_temp_481));
#line 1108 "MatrixModule.cs"
        if (((opcode) == (33)))
        {
#line 1108 "MatrixModule.cs"
#line 1108 "MatrixModule.cs"
            double* csharp2cuda_temp_482 = &((output)->scalar_value);
#line 1108 "MatrixModule.cs"
            double csharp2cuda_temp_483 = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
            (*(csharp2cuda_temp_482) = csharp2cuda_temp_483);
        }
        else
        {
#line 1109 "MatrixModule.cs"
            if (((opcode) == (40)))
            {
#line 1109 "MatrixModule.cs"
#line 1109 "MatrixModule.cs"
                double* csharp2cuda_temp_484 = &((output)->scalar_value);
#line 1109 "MatrixModule.cs"
                double csharp2cuda_temp_485 = (eigenvalues)[0];
                (*(csharp2cuda_temp_484) = csharp2cuda_temp_485);
            }
        }
#line 1110 "MatrixModule.cs"
        {
#line 1110 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1111 "MatrixModule.cs"
#line 1111 "MatrixModule.cs"
                double csharp2cuda_temp_487 = (eigenvalues)[index];
                if ((!(isfinite(csharp2cuda_temp_487))))
                {
#line 1111 "MatrixModule.cs"
#line 1111 "MatrixModule.cs"
                    int* csharp2cuda_temp_488 = &((output)->valid);
                    (*(csharp2cuda_temp_488) = 0);
                }
#line 1110 "MatrixModule.cs"
                int* csharp2cuda_temp_486 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_486));
            }
        }
#line 1112 "MatrixModule.cs"
        return;
    }
#line 1115 "MatrixModule.cs"
    if (((opcode) == (34)))
#line 1116 "MatrixModule.cs"
    {
#line 1117 "MatrixModule.cs"
#line 1117 "MatrixModule.cs"
        int csharp2cuda_temp_489 = (first)->rows;
#line 1117 "MatrixModule.cs"
        int csharp2cuda_temp_490 = (first)->columns;
#line 1117 "MatrixModule.cs"
        bool csharp2cuda_temp_491;
#line 1117 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_489) > (csharp2cuda_temp_490))))
        {
#line 1117 "MatrixModule.cs"
            int csharp2cuda_temp_492 = (first)->columns;
#line 1117 "MatrixModule.cs"
            csharp2cuda_temp_491 = ((csharp2cuda_temp_492) > (20));
        }
        else
        {
#line 1117 "MatrixModule.cs"
            csharp2cuda_temp_491 = true;
        }
#line 1117 "MatrixModule.cs"
        bool csharp2cuda_temp_493;
#line 1117 "MatrixModule.cs"
        if (!(csharp2cuda_temp_491))
        {
#line 1117 "MatrixModule.cs"
            csharp2cuda_temp_493 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1117 "MatrixModule.cs"
            csharp2cuda_temp_493 = true;
        }
        if (csharp2cuda_temp_493)
#line 1118 "MatrixModule.cs"
        {
#line 1119 "MatrixModule.cs"
#line 1119 "MatrixModule.cs"
            int* csharp2cuda_temp_494 = &((output)->valid);
            (*(csharp2cuda_temp_494) = 0);
#line 1120 "MatrixModule.cs"
            return;
        }
#line 1122 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1123 "MatrixModule.cs"
        int csharp2cuda_temp_495 = (first)->count;
#line 1123 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_495);
#line 1124 "MatrixModule.cs"
        int csharp2cuda_temp_496 = (first)->rows;
#line 1124 "MatrixModule.cs"
        int row_mask = csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_496), 1);
#line 1125 "MatrixModule.cs"
        int csharp2cuda_temp_497 = (first)->columns;
#line 1125 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_497);
#line 1126 "MatrixModule.cs"
        int output_index = 0;
#line 1127 "MatrixModule.cs"
        {
#line 1127 "MatrixModule.cs"
            int column_mask = 1;
            while (true)
            {
                if (!(((column_mask) < (limit))))
                    break;
#line 1128 "MatrixModule.cs"
                {
#line 1129 "MatrixModule.cs"
#line 1129 "MatrixModule.cs"
                    int csharp2cuda_temp_499 = (first)->rows;
                    if (((mathblocks_pop_count(column_mask)) != (csharp2cuda_temp_499)))
                    {
#line 1130 "MatrixModule.cs"
                        goto csharp2cuda_for_continue_45;
                    }
#line 1131 "MatrixModule.cs"
#line 1133 "MatrixModule.cs"
                    int csharp2cuda_temp_500 = (first)->columns;
#line 1136 "MatrixModule.cs"
                    int csharp2cuda_temp_501 = (first)->rows;
                    mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_500, row_mask, column_mask, csharp2cuda_temp_501, submatrix);
#line 1140 "MatrixModule.cs"
                    int csharp2cuda_temp_502 = (first)->rows;
#line 1138 "MatrixModule.cs"
                    double minor = mathblocks_matrix_determinant(submatrix, csharp2cuda_temp_502, work);
#line 1143 "MatrixModule.cs"
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(output_index)), ((long long)(1)))))
                    {
#line 1144 "MatrixModule.cs"
#line 1144 "MatrixModule.cs"
                        double* csharp2cuda_temp_503 = &((result)[output_index]);
                        (*(csharp2cuda_temp_503) = minor);
                    }
#line 1145 "MatrixModule.cs"
#line 1145 "MatrixModule.cs"
                    int* csharp2cuda_temp_504 = &(output_index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_504));
                }
                csharp2cuda_for_continue_45:
#line 1127 "MatrixModule.cs"
                int* csharp2cuda_temp_498 = &(column_mask);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_498));
            }
        }
#line 1147 "MatrixModule.cs"
#line 1147 "MatrixModule.cs"
        bool csharp2cuda_temp_505 = mathblocks_set_vector_shape(output, output_index);
        if ((!(csharp2cuda_temp_505)))
        {
#line 1148 "MatrixModule.cs"
            return;
        }
#line 1149 "MatrixModule.cs"
        {
#line 1149 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (output_index))))
                    break;
#line 1150 "MatrixModule.cs"
#line 1150 "MatrixModule.cs"
                double csharp2cuda_temp_507 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_507))))
                {
#line 1150 "MatrixModule.cs"
#line 1150 "MatrixModule.cs"
                    int* csharp2cuda_temp_508 = &((output)->valid);
                    (*(csharp2cuda_temp_508) = 0);
                }
#line 1149 "MatrixModule.cs"
                int* csharp2cuda_temp_506 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_506));
            }
        }
#line 1151 "MatrixModule.cs"
        return;
    }
#line 1154 "MatrixModule.cs"
#line 1154 "MatrixModule.cs"
    bool csharp2cuda_temp_509;
#line 1154 "MatrixModule.cs"
    if (!(((opcode) == (35))))
    {
#line 1154 "MatrixModule.cs"
        csharp2cuda_temp_509 = ((opcode) == (36));
    }
    else
    {
#line 1154 "MatrixModule.cs"
        csharp2cuda_temp_509 = true;
    }
    if (csharp2cuda_temp_509)
#line 1155 "MatrixModule.cs"
    {
#line 1156 "MatrixModule.cs"
        int iterations = 0;
#line 1157 "MatrixModule.cs"
        int size = (first)->rows;
#line 1158 "MatrixModule.cs"
#line 1158 "MatrixModule.cs"
        int csharp2cuda_temp_510 = (first)->columns;
#line 1158 "MatrixModule.cs"
        bool csharp2cuda_temp_511;
#line 1158 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_510))))
        {
#line 1159 "MatrixModule.cs"
            double csharp2cuda_temp_512 = (second)->scalar_value;
#line 1159 "MatrixModule.cs"
            int* csharp2cuda_temp_513 = &(iterations);
#line 1159 "MatrixModule.cs"
            bool csharp2cuda_temp_514 = mathblocks_nonnegative_integer(csharp2cuda_temp_512, csharp2cuda_temp_513);
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_511 = (!(csharp2cuda_temp_514));
        }
        else
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_511 = true;
        }
#line 1158 "MatrixModule.cs"
        bool csharp2cuda_temp_515;
#line 1158 "MatrixModule.cs"
        if (!(csharp2cuda_temp_511))
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_515 = ((iterations) <= (0));
        }
        else
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_515 = true;
        }
#line 1158 "MatrixModule.cs"
        bool csharp2cuda_temp_516;
#line 1158 "MatrixModule.cs"
        if (!(csharp2cuda_temp_515))
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_516 = ((iterations) > (10000));
        }
        else
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_516 = true;
        }
#line 1158 "MatrixModule.cs"
        bool csharp2cuda_temp_517;
#line 1158 "MatrixModule.cs"
        if (!(csharp2cuda_temp_516))
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_517 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1158 "MatrixModule.cs"
            csharp2cuda_temp_517 = true;
        }
        if (csharp2cuda_temp_517)
#line 1161 "MatrixModule.cs"
        {
#line 1162 "MatrixModule.cs"
#line 1162 "MatrixModule.cs"
            int* csharp2cuda_temp_518 = &((output)->valid);
            (*(csharp2cuda_temp_518) = 0);
#line 1163 "MatrixModule.cs"
            return;
        }
#line 1165 "MatrixModule.cs"
        {
#line 1165 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
#line 1165 "MatrixModule.cs"
                int csharp2cuda_temp_520 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_520))))
                    break;
#line 1166 "MatrixModule.cs"
#line 1166 "MatrixModule.cs"
                double csharp2cuda_temp_521 = (a)[index];
                if (((csharp2cuda_temp_521) < (0.0)))
                {
#line 1166 "MatrixModule.cs"
#line 1166 "MatrixModule.cs"
                    int* csharp2cuda_temp_522 = &((output)->valid);
                    (*(csharp2cuda_temp_522) = 0);
                }
#line 1165 "MatrixModule.cs"
                int* csharp2cuda_temp_519 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_519));
            }
        }
#line 1167 "MatrixModule.cs"
#line 1167 "MatrixModule.cs"
        bool csharp2cuda_temp_523 = (output)->valid;
        if ((!(csharp2cuda_temp_523)))
        {
#line 1168 "MatrixModule.cs"
            return;
        }
#line 1169 "MatrixModule.cs"
#line 1169 "MatrixModule.cs"
        bool csharp2cuda_temp_524;
#line 1169 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1169 "MatrixModule.cs"
            bool csharp2cuda_temp_525 = mathblocks_set_vector_shape(output, size);
#line 1169 "MatrixModule.cs"
            csharp2cuda_temp_524 = (!(csharp2cuda_temp_525));
        }
        else
        {
#line 1169 "MatrixModule.cs"
            csharp2cuda_temp_524 = false;
        }
        if (csharp2cuda_temp_524)
        {
#line 1170 "MatrixModule.cs"
            return;
        }
#line 1171 "MatrixModule.cs"
        double* csharp2cuda_temp_526;
#line 1171 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1171 "MatrixModule.cs"
            csharp2cuda_temp_526 = result;
        }
        else
        {
#line 1171 "MatrixModule.cs"
            csharp2cuda_temp_526 = scratch;
        }
#line 1171 "MatrixModule.cs"
        double* vector = csharp2cuda_temp_526;
#line 1172 "MatrixModule.cs"
        double* csharp2cuda_temp_527;
#line 1172 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1172 "MatrixModule.cs"
            csharp2cuda_temp_527 = scratch;
        }
        else
        {
#line 1172 "MatrixModule.cs"
            csharp2cuda_temp_527 = csharp2cuda_pointer_add(scratch, size);
        }
#line 1172 "MatrixModule.cs"
        double* next = csharp2cuda_temp_527;
#line 1173 "MatrixModule.cs"
        double* csharp2cuda_temp_528;
#line 1173 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1173 "MatrixModule.cs"
            csharp2cuda_temp_528 = csharp2cuda_pointer_add(scratch, size);
        }
        else
        {
#line 1173 "MatrixModule.cs"
            csharp2cuda_temp_528 = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, 2));
        }
#line 1173 "MatrixModule.cs"
        double* products = csharp2cuda_temp_528;
#line 1174 "MatrixModule.cs"
        {
#line 1174 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1175 "MatrixModule.cs"
#line 1175 "MatrixModule.cs"
                double* csharp2cuda_temp_530 = &((vector)[index]);
#line 1175 "MatrixModule.cs"
                double csharp2cuda_temp_531 = __ddiv_rn(1.0, ((double)(size)));
                (*(csharp2cuda_temp_530) = csharp2cuda_temp_531);
#line 1174 "MatrixModule.cs"
                int* csharp2cuda_temp_529 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_529));
            }
        }
#line 1176 "MatrixModule.cs"
        {
#line 1176 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (iterations))))
                    break;
#line 1177 "MatrixModule.cs"
                {
#line 1178 "MatrixModule.cs"
                    {
#line 1178 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1179 "MatrixModule.cs"
                            {
#line 1180 "MatrixModule.cs"
                                double sum = 0.0;
#line 1181 "MatrixModule.cs"
                                {
#line 1181 "MatrixModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 1182 "MatrixModule.cs"
#line 1182 "MatrixModule.cs"
                                        double* csharp2cuda_temp_535 = &(sum);
#line 1182 "MatrixModule.cs"
                                        double csharp2cuda_temp_536 = *(csharp2cuda_temp_535);
#line 1182 "MatrixModule.cs"
                                        double csharp2cuda_temp_537 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1182 "MatrixModule.cs"
                                        double csharp2cuda_temp_538 = (vector)[column];
                                        (*(csharp2cuda_temp_535) = __dadd_rn(csharp2cuda_temp_536, __dmul_rn(csharp2cuda_temp_537, csharp2cuda_temp_538)));
#line 1181 "MatrixModule.cs"
                                        int* csharp2cuda_temp_534 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_534));
                                    }
                                }
#line 1183 "MatrixModule.cs"
#line 1183 "MatrixModule.cs"
                                double* csharp2cuda_temp_539 = &((next)[row]);
#line 1183 "MatrixModule.cs"
                                double csharp2cuda_temp_540 = (vector)[row];
                                (*(csharp2cuda_temp_539) = __dadd_rn(sum, csharp2cuda_temp_540));
                            }
#line 1178 "MatrixModule.cs"
                            int* csharp2cuda_temp_533 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_533));
                        }
                    }
#line 1185 "MatrixModule.cs"
                    double norm = mathblocks_compensated_sum(next, size);
#line 1186 "MatrixModule.cs"
                    {
#line 1186 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 1187 "MatrixModule.cs"
#line 1187 "MatrixModule.cs"
                            double* csharp2cuda_temp_542 = &((vector)[index]);
#line 1187 "MatrixModule.cs"
                            double csharp2cuda_temp_543 = (next)[index];
#line 1187 "MatrixModule.cs"
                            double csharp2cuda_temp_544 = __ddiv_rn(csharp2cuda_temp_543, norm);
                            (*(csharp2cuda_temp_542) = csharp2cuda_temp_544);
#line 1186 "MatrixModule.cs"
                            int* csharp2cuda_temp_541 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_541));
                        }
                    }
                }
#line 1176 "MatrixModule.cs"
                int* csharp2cuda_temp_532 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_532));
            }
        }
#line 1189 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1190 "MatrixModule.cs"
        {
#line 1191 "MatrixModule.cs"
            {
#line 1191 "MatrixModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (size))))
                        break;
#line 1192 "MatrixModule.cs"
#line 1192 "MatrixModule.cs"
                    double csharp2cuda_temp_546 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_546))))
                    {
#line 1192 "MatrixModule.cs"
#line 1192 "MatrixModule.cs"
                        int* csharp2cuda_temp_547 = &((output)->valid);
                        (*(csharp2cuda_temp_547) = 0);
                    }
#line 1191 "MatrixModule.cs"
                    int* csharp2cuda_temp_545 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_545));
                }
            }
#line 1193 "MatrixModule.cs"
            return;
        }
#line 1195 "MatrixModule.cs"
        {
#line 1195 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1196 "MatrixModule.cs"
                {
#line 1197 "MatrixModule.cs"
                    double sum = 0.0;
#line 1198 "MatrixModule.cs"
                    {
#line 1198 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1199 "MatrixModule.cs"
#line 1199 "MatrixModule.cs"
                            double* csharp2cuda_temp_550 = &(sum);
#line 1199 "MatrixModule.cs"
                            double csharp2cuda_temp_551 = *(csharp2cuda_temp_550);
#line 1199 "MatrixModule.cs"
                            double csharp2cuda_temp_552 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1199 "MatrixModule.cs"
                            double csharp2cuda_temp_553 = (vector)[column];
                            (*(csharp2cuda_temp_550) = __dadd_rn(csharp2cuda_temp_551, __dmul_rn(csharp2cuda_temp_552, csharp2cuda_temp_553)));
#line 1198 "MatrixModule.cs"
                            int* csharp2cuda_temp_549 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_549));
                        }
                    }
#line 1200 "MatrixModule.cs"
#line 1200 "MatrixModule.cs"
                    double* csharp2cuda_temp_554 = &((next)[row]);
                    (*(csharp2cuda_temp_554) = sum);
                }
#line 1195 "MatrixModule.cs"
                int* csharp2cuda_temp_548 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_548));
            }
        }
#line 1202 "MatrixModule.cs"
        {
#line 1202 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1203 "MatrixModule.cs"
#line 1203 "MatrixModule.cs"
                double* csharp2cuda_temp_556 = &((products)[index]);
#line 1203 "MatrixModule.cs"
                double csharp2cuda_temp_557 = (vector)[index];
#line 1203 "MatrixModule.cs"
                double csharp2cuda_temp_558 = (next)[index];
                (*(csharp2cuda_temp_556) = __dmul_rn(csharp2cuda_temp_557, csharp2cuda_temp_558));
#line 1202 "MatrixModule.cs"
                int* csharp2cuda_temp_555 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_555));
            }
        }
#line 1204 "MatrixModule.cs"
        double numerator = mathblocks_compensated_sum(products, size);
#line 1205 "MatrixModule.cs"
        {
#line 1205 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1206 "MatrixModule.cs"
#line 1206 "MatrixModule.cs"
                double* csharp2cuda_temp_560 = &((products)[index]);
#line 1206 "MatrixModule.cs"
                double csharp2cuda_temp_561 = (vector)[index];
#line 1206 "MatrixModule.cs"
                double csharp2cuda_temp_562 = (vector)[index];
                (*(csharp2cuda_temp_560) = __dmul_rn(csharp2cuda_temp_561, csharp2cuda_temp_562));
#line 1205 "MatrixModule.cs"
                int* csharp2cuda_temp_559 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_559));
            }
        }
#line 1207 "MatrixModule.cs"
        double denominator = mathblocks_compensated_sum(products, size);
#line 1208 "MatrixModule.cs"
#line 1208 "MatrixModule.cs"
        double* csharp2cuda_temp_563 = &((output)->scalar_value);
#line 1208 "MatrixModule.cs"
        double csharp2cuda_temp_564 = __ddiv_rn(numerator, denominator);
        (*(csharp2cuda_temp_563) = csharp2cuda_temp_564);
#line 1209 "MatrixModule.cs"
#line 1209 "MatrixModule.cs"
        double csharp2cuda_temp_565 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_565))))
        {
#line 1209 "MatrixModule.cs"
#line 1209 "MatrixModule.cs"
            int* csharp2cuda_temp_566 = &((output)->valid);
            (*(csharp2cuda_temp_566) = 0);
        }
#line 1210 "MatrixModule.cs"
        return;
    }
#line 1213 "MatrixModule.cs"
    if (((opcode) == (37)))
#line 1214 "MatrixModule.cs"
    {
#line 1215 "MatrixModule.cs"
        int size = (first)->rows;
#line 1216 "MatrixModule.cs"
#line 1216 "MatrixModule.cs"
        int csharp2cuda_temp_567 = (first)->columns;
#line 1216 "MatrixModule.cs"
        bool csharp2cuda_temp_568;
#line 1216 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_567))))
        {
#line 1216 "MatrixModule.cs"
            csharp2cuda_temp_568 = ((size) > (20));
        }
        else
        {
#line 1216 "MatrixModule.cs"
            csharp2cuda_temp_568 = true;
        }
#line 1216 "MatrixModule.cs"
        bool csharp2cuda_temp_569;
#line 1216 "MatrixModule.cs"
        if (!(csharp2cuda_temp_568))
        {
#line 1216 "MatrixModule.cs"
            csharp2cuda_temp_569 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1216 "MatrixModule.cs"
            csharp2cuda_temp_569 = true;
        }
        if (csharp2cuda_temp_569)
#line 1217 "MatrixModule.cs"
        {
#line 1218 "MatrixModule.cs"
#line 1218 "MatrixModule.cs"
            int* csharp2cuda_temp_570 = &((output)->valid);
            (*(csharp2cuda_temp_570) = 0);
#line 1219 "MatrixModule.cs"
            return;
        }
#line 1221 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, size);
#line 1222 "MatrixModule.cs"
#line 1222 "MatrixModule.cs"
        bool csharp2cuda_temp_571 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(limit, 1));
        if ((!(csharp2cuda_temp_571)))
        {
#line 1223 "MatrixModule.cs"
            return;
        }
#line 1224 "MatrixModule.cs"
        double* submatrix = scratch;
#line 1225 "MatrixModule.cs"
        int csharp2cuda_temp_572 = (first)->count;
#line 1225 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_572);
#line 1226 "MatrixModule.cs"
        {
#line 1226 "MatrixModule.cs"
            int mask = 1;
            while (true)
            {
                if (!(((mask) < (limit))))
                    break;
#line 1227 "MatrixModule.cs"
                {
#line 1228 "MatrixModule.cs"
                    int order = mathblocks_pop_count(mask);
#line 1229 "MatrixModule.cs"
                    mathblocks_matrix_submatrix_from_masks(a, size, mask, mask, order, submatrix);
#line 1236 "MatrixModule.cs"
#line 1236 "MatrixModule.cs"
                    double* csharp2cuda_temp_574 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
#line 1236 "MatrixModule.cs"
                    double csharp2cuda_temp_575 = mathblocks_matrix_determinant(submatrix, order, work);
                    (*(csharp2cuda_temp_574) = csharp2cuda_temp_575);
#line 1237 "MatrixModule.cs"
#line 1237 "MatrixModule.cs"
                    double csharp2cuda_temp_576 = (result)[csharp2cuda_i32_sub(mask, 1)];
                    if ((!(isfinite(csharp2cuda_temp_576))))
                    {
#line 1237 "MatrixModule.cs"
#line 1237 "MatrixModule.cs"
                        int* csharp2cuda_temp_577 = &((output)->valid);
                        (*(csharp2cuda_temp_577) = 0);
                    }
                }
#line 1226 "MatrixModule.cs"
                int* csharp2cuda_temp_573 = &(mask);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_573));
            }
        }
#line 1239 "MatrixModule.cs"
        return;
    }
#line 1242 "MatrixModule.cs"
    if (((opcode) == (38)))
#line 1243 "MatrixModule.cs"
    {
#line 1244 "MatrixModule.cs"
        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1245 "MatrixModule.cs"
        {
#line 1246 "MatrixModule.cs"
#line 1246 "MatrixModule.cs"
            int* csharp2cuda_temp_578 = &((output)->valid);
            (*(csharp2cuda_temp_578) = 0);
#line 1247 "MatrixModule.cs"
            return;
        }
#line 1249 "MatrixModule.cs"
#line 1249 "MatrixModule.cs"
        double* csharp2cuda_temp_579 = &((output)->scalar_value);
#line 1251 "MatrixModule.cs"
        int csharp2cuda_temp_580 = (first)->rows;
#line 1252 "MatrixModule.cs"
        int csharp2cuda_temp_581 = (first)->columns;
#line 1249 "MatrixModule.cs"
        int csharp2cuda_temp_582 = mathblocks_matrix_rank(a, csharp2cuda_temp_580, csharp2cuda_temp_581, scratch);
        (*(csharp2cuda_temp_579) = ((double)(csharp2cuda_temp_582)));
#line 1254 "MatrixModule.cs"
        return;
    }
#line 1257 "MatrixModule.cs"
    if (((opcode) == (39)))
#line 1258 "MatrixModule.cs"
    {
#line 1259 "MatrixModule.cs"
        int retained = 0;
#line 1260 "MatrixModule.cs"
        int size = (first)->rows;
#line 1261 "MatrixModule.cs"
#line 1261 "MatrixModule.cs"
        int csharp2cuda_temp_583 = (first)->columns;
#line 1261 "MatrixModule.cs"
        bool csharp2cuda_temp_584;
#line 1261 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_583))))
        {
#line 1262 "MatrixModule.cs"
            double csharp2cuda_temp_585 = (second)->scalar_value;
#line 1262 "MatrixModule.cs"
            int* csharp2cuda_temp_586 = &(retained);
#line 1262 "MatrixModule.cs"
            bool csharp2cuda_temp_587 = mathblocks_nonnegative_integer(csharp2cuda_temp_585, csharp2cuda_temp_586);
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_584 = (!(csharp2cuda_temp_587));
        }
        else
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_584 = true;
        }
#line 1261 "MatrixModule.cs"
        bool csharp2cuda_temp_588;
#line 1261 "MatrixModule.cs"
        if (!(csharp2cuda_temp_584))
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_588 = ((retained) <= (0));
        }
        else
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_588 = true;
        }
#line 1261 "MatrixModule.cs"
        bool csharp2cuda_temp_589;
#line 1261 "MatrixModule.cs"
        if (!(csharp2cuda_temp_588))
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_589 = ((retained) >= (size));
        }
        else
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_589 = true;
        }
#line 1261 "MatrixModule.cs"
        bool csharp2cuda_temp_590;
#line 1261 "MatrixModule.cs"
        if (!(csharp2cuda_temp_589))
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_590 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1261 "MatrixModule.cs"
            csharp2cuda_temp_590 = true;
        }
        if (csharp2cuda_temp_590)
#line 1264 "MatrixModule.cs"
        {
#line 1265 "MatrixModule.cs"
#line 1265 "MatrixModule.cs"
            int* csharp2cuda_temp_591 = &((output)->valid);
            (*(csharp2cuda_temp_591) = 0);
#line 1266 "MatrixModule.cs"
            return;
        }
#line 1268 "MatrixModule.cs"
        int eliminated = csharp2cuda_i32_sub(size, retained);
#line 1269 "MatrixModule.cs"
        double* leading = scratch;
#line 1270 "MatrixModule.cs"
        double* upper = csharp2cuda_pointer_add(leading, csharp2cuda_i32_mul(retained, retained));
#line 1271 "MatrixModule.cs"
        double* lower = csharp2cuda_pointer_add(upper, csharp2cuda_i32_mul(retained, eliminated));
#line 1272 "MatrixModule.cs"
        double* trailing = csharp2cuda_pointer_add(lower, csharp2cuda_i32_mul(eliminated, retained));
#line 1273 "MatrixModule.cs"
        double* inverse = csharp2cuda_pointer_add(trailing, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1274 "MatrixModule.cs"
        double* augmented = csharp2cuda_pointer_add(inverse, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1275 "MatrixModule.cs"
        double* solution = csharp2cuda_pointer_add(augmented, csharp2cuda_i32_mul(eliminated, csharp2cuda_i32_add(eliminated, 1)));
#line 1276 "MatrixModule.cs"
        double* upper_inverse = csharp2cuda_pointer_add(solution, eliminated);
#line 1277 "MatrixModule.cs"
        double* product = csharp2cuda_pointer_add(upper_inverse, csharp2cuda_i32_mul(retained, eliminated));
#line 1278 "MatrixModule.cs"
        {
#line 1278 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1279 "MatrixModule.cs"
                {
#line 1280 "MatrixModule.cs"
                    {
#line 1280 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1281 "MatrixModule.cs"
                            {
#line 1282 "MatrixModule.cs"
                                double value = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1283 "MatrixModule.cs"
#line 1283 "MatrixModule.cs"
                                bool csharp2cuda_temp_594;
#line 1283 "MatrixModule.cs"
                                if (((row) < (retained)))
                                {
#line 1283 "MatrixModule.cs"
                                    csharp2cuda_temp_594 = ((column) < (retained));
                                }
                                else
                                {
#line 1283 "MatrixModule.cs"
                                    csharp2cuda_temp_594 = false;
                                }
                                if (csharp2cuda_temp_594)
                                {
#line 1284 "MatrixModule.cs"
#line 1284 "MatrixModule.cs"
                                    double* csharp2cuda_temp_595 = &((leading)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                    (*(csharp2cuda_temp_595) = value);
                                }
                                else
                                {
#line 1285 "MatrixModule.cs"
                                    if (((row) < (retained)))
                                    {
#line 1286 "MatrixModule.cs"
#line 1286 "MatrixModule.cs"
                                        double* csharp2cuda_temp_596 = &((upper)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column), retained)]);
                                        (*(csharp2cuda_temp_596) = value);
                                    }
                                    else
                                    {
#line 1287 "MatrixModule.cs"
                                        if (((column) < (retained)))
                                        {
#line 1288 "MatrixModule.cs"
#line 1288 "MatrixModule.cs"
                                            double* csharp2cuda_temp_597 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), retained), column)]);
                                            (*(csharp2cuda_temp_597) = value);
                                        }
                                        else
                                        {
#line 1290 "MatrixModule.cs"
#line 1290 "MatrixModule.cs"
                                            double* csharp2cuda_temp_598 = &((trailing)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), eliminated), column), retained)]);
                                            (*(csharp2cuda_temp_598) = value);
                                        }
                                    }
                                }
                            }
#line 1280 "MatrixModule.cs"
                            int* csharp2cuda_temp_593 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_593));
                        }
                    }
                }
#line 1278 "MatrixModule.cs"
                int* csharp2cuda_temp_592 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_592));
            }
        }
#line 1293 "MatrixModule.cs"
        {
#line 1293 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (eliminated))))
                    break;
#line 1294 "MatrixModule.cs"
                {
#line 1295 "MatrixModule.cs"
#line 1295 "MatrixModule.cs"
                    bool csharp2cuda_temp_600 = mathblocks_matrix_try_solve_basis(trailing, eliminated, column, augmented, solution);
                    if ((!(csharp2cuda_temp_600)))
#line 1301 "MatrixModule.cs"
                    {
#line 1302 "MatrixModule.cs"
#line 1302 "MatrixModule.cs"
                        int* csharp2cuda_temp_601 = &((output)->valid);
                        (*(csharp2cuda_temp_601) = 0);
#line 1303 "MatrixModule.cs"
                        return;
                    }
#line 1305 "MatrixModule.cs"
                    {
#line 1305 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (eliminated))))
                                break;
#line 1306 "MatrixModule.cs"
#line 1306 "MatrixModule.cs"
                            double* csharp2cuda_temp_603 = &((inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
#line 1306 "MatrixModule.cs"
                            double csharp2cuda_temp_604 = (solution)[row];
                            (*(csharp2cuda_temp_603) = csharp2cuda_temp_604);
#line 1305 "MatrixModule.cs"
                            int* csharp2cuda_temp_602 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_602));
                        }
                    }
                }
#line 1293 "MatrixModule.cs"
                int* csharp2cuda_temp_599 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_599));
            }
        }
#line 1308 "MatrixModule.cs"
        {
#line 1308 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1309 "MatrixModule.cs"
                {
#line 1310 "MatrixModule.cs"
                    {
#line 1310 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (eliminated))))
                                break;
#line 1311 "MatrixModule.cs"
                            {
#line 1312 "MatrixModule.cs"
                                double sum = 0.0;
#line 1313 "MatrixModule.cs"
                                {
#line 1313 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1314 "MatrixModule.cs"
#line 1314 "MatrixModule.cs"
                                        double* csharp2cuda_temp_608 = &(sum);
#line 1314 "MatrixModule.cs"
                                        double csharp2cuda_temp_609 = *(csharp2cuda_temp_608);
#line 1314 "MatrixModule.cs"
                                        double csharp2cuda_temp_610 = (upper)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1315 "MatrixModule.cs"
                                        double csharp2cuda_temp_611 = (inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, eliminated), column)];
                                        (*(csharp2cuda_temp_608) = __dadd_rn(csharp2cuda_temp_609, __dmul_rn(csharp2cuda_temp_610, csharp2cuda_temp_611)));
#line 1313 "MatrixModule.cs"
                                        int* csharp2cuda_temp_607 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_607));
                                    }
                                }
#line 1316 "MatrixModule.cs"
#line 1316 "MatrixModule.cs"
                                double* csharp2cuda_temp_612 = &((upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
                                (*(csharp2cuda_temp_612) = sum);
                            }
#line 1310 "MatrixModule.cs"
                            int* csharp2cuda_temp_606 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_606));
                        }
                    }
                }
#line 1308 "MatrixModule.cs"
                int* csharp2cuda_temp_605 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_605));
            }
        }
#line 1319 "MatrixModule.cs"
        {
#line 1319 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1320 "MatrixModule.cs"
                {
#line 1321 "MatrixModule.cs"
                    {
#line 1321 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (retained))))
                                break;
#line 1322 "MatrixModule.cs"
                            {
#line 1323 "MatrixModule.cs"
                                double sum = 0.0;
#line 1324 "MatrixModule.cs"
                                {
#line 1324 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1325 "MatrixModule.cs"
#line 1325 "MatrixModule.cs"
                                        double* csharp2cuda_temp_616 = &(sum);
#line 1325 "MatrixModule.cs"
                                        double csharp2cuda_temp_617 = *(csharp2cuda_temp_616);
#line 1325 "MatrixModule.cs"
                                        double csharp2cuda_temp_618 = (upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1326 "MatrixModule.cs"
                                        double csharp2cuda_temp_619 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, retained), column)];
                                        (*(csharp2cuda_temp_616) = __dadd_rn(csharp2cuda_temp_617, __dmul_rn(csharp2cuda_temp_618, csharp2cuda_temp_619)));
#line 1324 "MatrixModule.cs"
                                        int* csharp2cuda_temp_615 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_615));
                                    }
                                }
#line 1327 "MatrixModule.cs"
#line 1327 "MatrixModule.cs"
                                double* csharp2cuda_temp_620 = &((product)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                (*(csharp2cuda_temp_620) = sum);
                            }
#line 1321 "MatrixModule.cs"
                            int* csharp2cuda_temp_614 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_614));
                        }
                    }
                }
#line 1319 "MatrixModule.cs"
                int* csharp2cuda_temp_613 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_613));
            }
        }
#line 1330 "MatrixModule.cs"
#line 1330 "MatrixModule.cs"
        bool csharp2cuda_temp_621 = mathblocks_matrix_shape(output, retained, retained);
        if ((!(csharp2cuda_temp_621)))
        {
#line 1331 "MatrixModule.cs"
            return;
        }
#line 1332 "MatrixModule.cs"
        {
#line 1332 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(retained, retained)))))
                    break;
#line 1333 "MatrixModule.cs"
                {
#line 1334 "MatrixModule.cs"
#line 1334 "MatrixModule.cs"
                    double* csharp2cuda_temp_623 = &((result)[index]);
#line 1334 "MatrixModule.cs"
                    double csharp2cuda_temp_624 = (leading)[index];
#line 1334 "MatrixModule.cs"
                    double csharp2cuda_temp_625 = (product)[index];
                    (*(csharp2cuda_temp_623) = __dsub_rn(csharp2cuda_temp_624, csharp2cuda_temp_625));
#line 1335 "MatrixModule.cs"
#line 1335 "MatrixModule.cs"
                    double csharp2cuda_temp_626 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_626))))
                    {
#line 1335 "MatrixModule.cs"
#line 1335 "MatrixModule.cs"
                        int* csharp2cuda_temp_627 = &((output)->valid);
                        (*(csharp2cuda_temp_627) = 0);
                    }
                }
#line 1332 "MatrixModule.cs"
                int* csharp2cuda_temp_622 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_622));
            }
        }
#line 1337 "MatrixModule.cs"
        return;
    }
#line 1340 "MatrixModule.cs"
    if (((opcode) == (41)))
#line 1341 "MatrixModule.cs"
    {
#line 1342 "MatrixModule.cs"
        int size = (first)->rows;
#line 1343 "MatrixModule.cs"
#line 1343 "MatrixModule.cs"
        int csharp2cuda_temp_628 = (first)->columns;
#line 1343 "MatrixModule.cs"
        bool csharp2cuda_temp_629;
#line 1343 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_628))))
        {
#line 1343 "MatrixModule.cs"
            int csharp2cuda_temp_630 = (second)->count;
#line 1343 "MatrixModule.cs"
            csharp2cuda_temp_629 = ((csharp2cuda_temp_630) != (size));
        }
        else
        {
#line 1343 "MatrixModule.cs"
            csharp2cuda_temp_629 = true;
        }
#line 1343 "MatrixModule.cs"
        bool csharp2cuda_temp_631;
#line 1343 "MatrixModule.cs"
        if (!(csharp2cuda_temp_629))
        {
#line 1343 "MatrixModule.cs"
            csharp2cuda_temp_631 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1343 "MatrixModule.cs"
            csharp2cuda_temp_631 = true;
        }
        if (csharp2cuda_temp_631)
#line 1344 "MatrixModule.cs"
        {
#line 1345 "MatrixModule.cs"
#line 1345 "MatrixModule.cs"
            int* csharp2cuda_temp_632 = &((output)->valid);
            (*(csharp2cuda_temp_632) = 0);
#line 1346 "MatrixModule.cs"
            return;
        }
#line 1348 "MatrixModule.cs"
#line 1348 "MatrixModule.cs"
        bool csharp2cuda_temp_633 = mathblocks_set_vector_shape(output, size);
        if ((!(csharp2cuda_temp_633)))
        {
#line 1349 "MatrixModule.cs"
            return;
        }
#line 1350 "MatrixModule.cs"
#line 1350 "MatrixModule.cs"
        bool csharp2cuda_temp_634 = mathblocks_matrix_try_solve(a, b, size, scratch, result);
        if ((!(csharp2cuda_temp_634)))
        {
#line 1351 "MatrixModule.cs"
#line 1351 "MatrixModule.cs"
            int* csharp2cuda_temp_635 = &((output)->valid);
            (*(csharp2cuda_temp_635) = 0);
        }
#line 1352 "MatrixModule.cs"
        return;
    }
#line 1355 "MatrixModule.cs"
    if (((opcode) == (42)))
#line 1356 "MatrixModule.cs"
    {
#line 1357 "MatrixModule.cs"
        int iterations = 0;
#line 1358 "MatrixModule.cs"
#line 1358 "MatrixModule.cs"
        double csharp2cuda_temp_636 = (second)->scalar_value;
#line 1358 "MatrixModule.cs"
        int* csharp2cuda_temp_637 = &(iterations);
#line 1358 "MatrixModule.cs"
        bool csharp2cuda_temp_638 = mathblocks_nonnegative_integer(csharp2cuda_temp_636, csharp2cuda_temp_637);
#line 1358 "MatrixModule.cs"
        bool csharp2cuda_temp_639;
#line 1358 "MatrixModule.cs"
        if (!((!(csharp2cuda_temp_638))))
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_639 = ((iterations) <= (0));
        }
        else
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_639 = true;
        }
#line 1358 "MatrixModule.cs"
        bool csharp2cuda_temp_640;
#line 1358 "MatrixModule.cs"
        if (!(csharp2cuda_temp_639))
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_640 = ((iterations) > (10000));
        }
        else
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_640 = true;
        }
#line 1358 "MatrixModule.cs"
        bool csharp2cuda_temp_641;
#line 1358 "MatrixModule.cs"
        if (!(csharp2cuda_temp_640))
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_641 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1358 "MatrixModule.cs"
            csharp2cuda_temp_641 = true;
        }
        if (csharp2cuda_temp_641)
#line 1360 "MatrixModule.cs"
        {
#line 1361 "MatrixModule.cs"
#line 1361 "MatrixModule.cs"
            int* csharp2cuda_temp_642 = &((output)->valid);
            (*(csharp2cuda_temp_642) = 0);
#line 1362 "MatrixModule.cs"
            return;
        }
#line 1364 "MatrixModule.cs"
        int size = (first)->columns;
#line 1365 "MatrixModule.cs"
        double* gram = scratch;
#line 1366 "MatrixModule.cs"
        double* work = csharp2cuda_pointer_add(gram, csharp2cuda_i32_mul(size, size));
#line 1367 "MatrixModule.cs"
        double* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(size, size));
#line 1368 "MatrixModule.cs"
        {
#line 1368 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1369 "MatrixModule.cs"
                {
#line 1370 "MatrixModule.cs"
                    {
#line 1370 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1371 "MatrixModule.cs"
                            {
#line 1372 "MatrixModule.cs"
                                double sum = 0.0;
#line 1373 "MatrixModule.cs"
                                {
#line 1373 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
#line 1373 "MatrixModule.cs"
                                        int csharp2cuda_temp_646 = (first)->rows;
                                        if (!(((inner) < (csharp2cuda_temp_646))))
                                            break;
#line 1374 "MatrixModule.cs"
#line 1374 "MatrixModule.cs"
                                        double* csharp2cuda_temp_647 = &(sum);
#line 1374 "MatrixModule.cs"
                                        double csharp2cuda_temp_648 = *(csharp2cuda_temp_647);
#line 1374 "MatrixModule.cs"
                                        int csharp2cuda_temp_649 = (first)->columns;
#line 1374 "MatrixModule.cs"
                                        double csharp2cuda_temp_650 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_649), row)];
#line 1375 "MatrixModule.cs"
                                        int csharp2cuda_temp_651 = (first)->columns;
#line 1375 "MatrixModule.cs"
                                        double csharp2cuda_temp_652 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_651), column)];
                                        (*(csharp2cuda_temp_647) = __dadd_rn(csharp2cuda_temp_648, __dmul_rn(csharp2cuda_temp_650, csharp2cuda_temp_652)));
#line 1373 "MatrixModule.cs"
                                        int* csharp2cuda_temp_645 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_645));
                                    }
                                }
#line 1377 "MatrixModule.cs"
                                if ((!(isfinite(sum))))
#line 1378 "MatrixModule.cs"
                                {
#line 1379 "MatrixModule.cs"
#line 1379 "MatrixModule.cs"
                                    int* csharp2cuda_temp_653 = &((output)->valid);
                                    (*(csharp2cuda_temp_653) = 0);
#line 1380 "MatrixModule.cs"
                                    return;
                                }
#line 1382 "MatrixModule.cs"
#line 1382 "MatrixModule.cs"
                                double* csharp2cuda_temp_654 = &((gram)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_654) = sum);
                            }
#line 1370 "MatrixModule.cs"
                            int* csharp2cuda_temp_644 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_644));
                        }
                    }
                }
#line 1368 "MatrixModule.cs"
                int* csharp2cuda_temp_643 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_643));
            }
        }
#line 1385 "MatrixModule.cs"
        mathblocks_matrix_symmetric_eigenvalues(gram, size, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, size));
#line 1386 "MatrixModule.cs"
        double largest = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
#line 1388 "MatrixModule.cs"
#line 1388 "MatrixModule.cs"
        double* csharp2cuda_temp_655 = &(largest);
        (*(csharp2cuda_temp_655) = mathblocks_maximum(0.0, largest));
#line 1389 "MatrixModule.cs"
#line 1389 "MatrixModule.cs"
        double* csharp2cuda_temp_656 = &((output)->scalar_value);
        (*(csharp2cuda_temp_656) = mathblocks_square_root(largest));
#line 1390 "MatrixModule.cs"
#line 1390 "MatrixModule.cs"
        double csharp2cuda_temp_657 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_657))))
        {
#line 1390 "MatrixModule.cs"
#line 1390 "MatrixModule.cs"
            int* csharp2cuda_temp_658 = &((output)->valid);
            (*(csharp2cuda_temp_658) = 0);
        }
    }
}

#line 252 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const double* values,
    int size,
    double* lower)
#line 257 "MatrixModule.cs"
{
#line 258 "MatrixModule.cs"
#line 258 "MatrixModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_matrix_is_symmetric(values, size, size);
    if ((!(csharp2cuda_temp_0)))
    {
#line 259 "MatrixModule.cs"
        return false;
    }
#line 260 "MatrixModule.cs"
    {
#line 260 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                break;
#line 261 "MatrixModule.cs"
#line 261 "MatrixModule.cs"
            double* csharp2cuda_temp_2 = &((lower)[index]);
            (*(csharp2cuda_temp_2) = 0.0);
#line 260 "MatrixModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 262 "MatrixModule.cs"
    {
#line 262 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 263 "MatrixModule.cs"
            {
#line 264 "MatrixModule.cs"
                {
#line 264 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) <= (row))))
                            break;
#line 265 "MatrixModule.cs"
                        {
#line 266 "MatrixModule.cs"
                            double sum = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 267 "MatrixModule.cs"
                            {
#line 267 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (column))))
                                        break;
#line 268 "MatrixModule.cs"
#line 268 "MatrixModule.cs"
                                    double* csharp2cuda_temp_6 = &(sum);
#line 268 "MatrixModule.cs"
                                    double csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 268 "MatrixModule.cs"
                                    double csharp2cuda_temp_8 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 268 "MatrixModule.cs"
                                    double csharp2cuda_temp_9 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), inner)];
                                    (*(csharp2cuda_temp_6) = __dsub_rn(csharp2cuda_temp_7, __dmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 267 "MatrixModule.cs"
                                    int* csharp2cuda_temp_5 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
                                }
                            }
#line 269 "MatrixModule.cs"
                            if (((row) == (column)))
#line 270 "MatrixModule.cs"
                            {
#line 271 "MatrixModule.cs"
                                if (((sum) <= (0.0)))
                                {
#line 272 "MatrixModule.cs"
                                    return false;
                                }
#line 273 "MatrixModule.cs"
#line 273 "MatrixModule.cs"
                                double* csharp2cuda_temp_10 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_10) = mathblocks_square_root(sum));
                            }
                            else
#line 276 "MatrixModule.cs"
                            {
#line 277 "MatrixModule.cs"
#line 277 "MatrixModule.cs"
                                double* csharp2cuda_temp_11 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 277 "MatrixModule.cs"
                                double csharp2cuda_temp_12 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), column)];
#line 277 "MatrixModule.cs"
                                double csharp2cuda_temp_13 = __ddiv_rn(sum, csharp2cuda_temp_12);
                                (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
                            }
                        }
#line 264 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 262 "MatrixModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 281 "MatrixModule.cs"
    return true;
}

#line 240 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const double* values, int rows, int columns)
#line 242 "MatrixModule.cs"
{
#line 243 "MatrixModule.cs"
    if (((rows) != (columns)))
    {
#line 244 "MatrixModule.cs"
        return false;
    }
#line 245 "MatrixModule.cs"
    {
#line 245 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 246 "MatrixModule.cs"
            {
#line 246 "MatrixModule.cs"
                int column = csharp2cuda_i32_add(row, 1);
                while (true)
                {
                    if (!(((column) < (columns))))
                        break;
#line 247 "MatrixModule.cs"
#line 247 "MatrixModule.cs"
                    double csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 247 "MatrixModule.cs"
                    double csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, columns), row)];
                    if (((csharp2cuda_temp_2) != (csharp2cuda_temp_3)))
                    {
#line 248 "MatrixModule.cs"
                        return false;
                    }
#line 246 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 245 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 249 "MatrixModule.cs"
    return true;
}

#line 387 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const double* left,
    const double* right,
    int size,
    double* destination)
#line 393 "MatrixModule.cs"
{
#line 394 "MatrixModule.cs"
    {
#line 394 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 395 "MatrixModule.cs"
            {
#line 396 "MatrixModule.cs"
                {
#line 396 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 397 "MatrixModule.cs"
                        {
#line 398 "MatrixModule.cs"
                            double sum = 0.0;
#line 399 "MatrixModule.cs"
                            {
#line 399 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (size))))
                                        break;
#line 400 "MatrixModule.cs"
#line 400 "MatrixModule.cs"
                                    double* csharp2cuda_temp_3 = &(sum);
#line 400 "MatrixModule.cs"
                                    double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 400 "MatrixModule.cs"
                                    double csharp2cuda_temp_5 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 400 "MatrixModule.cs"
                                    double csharp2cuda_temp_6 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, size), column)];
                                    (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, __dmul_rn(csharp2cuda_temp_5, csharp2cuda_temp_6)));
#line 399 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
#line 401 "MatrixModule.cs"
#line 401 "MatrixModule.cs"
                            double* csharp2cuda_temp_7 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                            (*(csharp2cuda_temp_7) = sum);
                        }
#line 396 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 394 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 353 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const double* source, int rows, int columns, double* work)
#line 355 "MatrixModule.cs"
{
#line 356 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(rows, columns));
#line 357 "MatrixModule.cs"
    int rank = 0;
#line 358 "MatrixModule.cs"
    int pivot_column = 0;
#line 359 "MatrixModule.cs"
    while (true)
    {
#line 359 "MatrixModule.cs"
        bool csharp2cuda_temp_0;
#line 359 "MatrixModule.cs"
        if (((rank) < (rows)))
        {
#line 359 "MatrixModule.cs"
            csharp2cuda_temp_0 = ((pivot_column) < (columns));
        }
        else
        {
#line 359 "MatrixModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 360 "MatrixModule.cs"
        {
#line 361 "MatrixModule.cs"
            int pivot_row = rank;
#line 362 "MatrixModule.cs"
            {
#line 362 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 363 "MatrixModule.cs"
#line 363 "MatrixModule.cs"
                    double csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 364 "MatrixModule.cs"
                    double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
                    if (((fabs(csharp2cuda_temp_2)) > (fabs(csharp2cuda_temp_3))))
#line 365 "MatrixModule.cs"
                    {
#line 366 "MatrixModule.cs"
#line 366 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(pivot_row);
                        (*(csharp2cuda_temp_4) = row);
                    }
#line 362 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 368 "MatrixModule.cs"
#line 368 "MatrixModule.cs"
            double csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
            if (((csharp2cuda_temp_5) == (0.0)))
#line 369 "MatrixModule.cs"
            {
#line 370 "MatrixModule.cs"
#line 370 "MatrixModule.cs"
                int* csharp2cuda_temp_6 = &(pivot_column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 371 "MatrixModule.cs"
                continue;
            }
#line 373 "MatrixModule.cs"
            mathblocks_matrix_swap_rows(work, columns, rank, pivot_row);
#line 374 "MatrixModule.cs"
            double pivot = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), pivot_column)];
#line 375 "MatrixModule.cs"
            {
#line 375 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 376 "MatrixModule.cs"
                    {
#line 377 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 377 "MatrixModule.cs"
                        double scale = __ddiv_rn(csharp2cuda_temp_8, pivot);
#line 378 "MatrixModule.cs"
                        {
#line 378 "MatrixModule.cs"
                            int column = pivot_column;
                            while (true)
                            {
                                if (!(((column) < (columns))))
                                    break;
#line 379 "MatrixModule.cs"
#line 379 "MatrixModule.cs"
                                double* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 379 "MatrixModule.cs"
                                double csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 379 "MatrixModule.cs"
                                double csharp2cuda_temp_12 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), column)];
                                (*(csharp2cuda_temp_10) = __dsub_rn(csharp2cuda_temp_11, __dmul_rn(scale, csharp2cuda_temp_12)));
#line 378 "MatrixModule.cs"
                                int* csharp2cuda_temp_9 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                            }
                        }
                    }
#line 375 "MatrixModule.cs"
                    int* csharp2cuda_temp_7 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                }
            }
#line 381 "MatrixModule.cs"
#line 381 "MatrixModule.cs"
            int* csharp2cuda_temp_13 = &(rank);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 382 "MatrixModule.cs"
#line 382 "MatrixModule.cs"
            int* csharp2cuda_temp_14 = &(pivot_column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 384 "MatrixModule.cs"
    return rank;
}

#line 59 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns)
#line 61 "MatrixModule.cs"
{
#line 62 "MatrixModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 63 "MatrixModule.cs"
    bool csharp2cuda_temp_0;
#line 63 "MatrixModule.cs"
    if (((rows) > (0)))
    {
#line 63 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((columns) > (0));
    }
    else
    {
#line 63 "MatrixModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 63 "MatrixModule.cs"
    bool csharp2cuda_temp_1;
#line 63 "MatrixModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 63 "MatrixModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 63 "MatrixModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 63 "MatrixModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 64 "MatrixModule.cs"
    if (((threadIdx.x) == (0)))
#line 65 "MatrixModule.cs"
    {
#line 66 "MatrixModule.cs"
#line 66 "MatrixModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 67 "MatrixModule.cs"
#line 67 "MatrixModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 68 "MatrixModule.cs"
#line 68 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 68 "MatrixModule.cs"
        int csharp2cuda_temp_5;
#line 68 "MatrixModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 68 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 68 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 69 "MatrixModule.cs"
        if ((!(fits)))
        {
#line 70 "MatrixModule.cs"
#line 70 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 72 "MatrixModule.cs"
    return fits;
}

#line 418 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const double* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    double* destination)
#line 426 "MatrixModule.cs"
{
#line 427 "MatrixModule.cs"
    int output_row = 0;
#line 428 "MatrixModule.cs"
    {
#line 428 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (31))))
                break;
#line 429 "MatrixModule.cs"
            {
#line 430 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(row_mask, csharp2cuda_i32_shl(1, row))) == (0)))
                {
#line 431 "MatrixModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 432 "MatrixModule.cs"
                int output_column = 0;
#line 433 "MatrixModule.cs"
                {
#line 433 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (31))))
                            break;
#line 434 "MatrixModule.cs"
                        {
#line 435 "MatrixModule.cs"
                            if (((csharp2cuda_i32_and(column_mask, csharp2cuda_i32_shl(1, column))) == (0)))
                            {
#line 436 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 437 "MatrixModule.cs"
#line 437 "MatrixModule.cs"
                            double* csharp2cuda_temp_2 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(output_row, order), output_column)]);
#line 438 "MatrixModule.cs"
                            double csharp2cuda_temp_3 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, source_columns), column)];
                            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 439 "MatrixModule.cs"
#line 439 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(output_column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                        }
                        csharp2cuda_for_continue_0:
#line 433 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 441 "MatrixModule.cs"
#line 441 "MatrixModule.cs"
                int* csharp2cuda_temp_5 = &(output_row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
            csharp2cuda_for_continue_1:
#line 428 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 90 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    double* values,
    int columns,
    int left,
    int right)
#line 96 "MatrixModule.cs"
{
#line 97 "MatrixModule.cs"
    if (((left) == (right)))
    {
#line 98 "MatrixModule.cs"
        return;
    }
#line 99 "MatrixModule.cs"
    {
#line 99 "MatrixModule.cs"
        int column = 0;
        while (true)
        {
            if (!(((column) < (columns))))
                break;
#line 100 "MatrixModule.cs"
            {
#line 101 "MatrixModule.cs"
                double temporary = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)];
#line 102 "MatrixModule.cs"
#line 102 "MatrixModule.cs"
                double* csharp2cuda_temp_1 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)]);
#line 102 "MatrixModule.cs"
                double csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 103 "MatrixModule.cs"
#line 103 "MatrixModule.cs"
                double* csharp2cuda_temp_3 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)]);
                (*(csharp2cuda_temp_3) = temporary);
            }
#line 99 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 287 "MatrixModule.cs"
__device__ void mathblocks_matrix_symmetric_eigenvalues(
    const double* source,
    int size,
    double* work,
    double* eigenvalues,
    double* buffer)
#line 294 "MatrixModule.cs"
{
#line 295 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 296 "MatrixModule.cs"
    {
#line 296 "MatrixModule.cs"
        int iteration = 0;
        while (true)
        {
            if (!(((iteration) < (csharp2cuda_i32_mul(csharp2cuda_i32_mul(64, size), size)))))
                break;
#line 297 "MatrixModule.cs"
            {
#line 298 "MatrixModule.cs"
                int pivot_row = 0;
#line 299 "MatrixModule.cs"
                int pivot_column = 0;
#line 300 "MatrixModule.cs"
                double largest = 0.0;
#line 301 "MatrixModule.cs"
                {
#line 301 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 302 "MatrixModule.cs"
                        {
#line 303 "MatrixModule.cs"
                            {
#line 303 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(row, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 304 "MatrixModule.cs"
                                    {
#line 305 "MatrixModule.cs"
                                        double csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 305 "MatrixModule.cs"
                                        double magnitude = fabs(csharp2cuda_temp_3);
#line 306 "MatrixModule.cs"
                                        if (((magnitude) <= (largest)))
                                        {
#line 307 "MatrixModule.cs"
                                            goto csharp2cuda_for_continue_0;
                                        }
#line 308 "MatrixModule.cs"
#line 308 "MatrixModule.cs"
                                        double* csharp2cuda_temp_4 = &(largest);
                                        (*(csharp2cuda_temp_4) = magnitude);
#line 309 "MatrixModule.cs"
#line 309 "MatrixModule.cs"
                                        int* csharp2cuda_temp_5 = &(pivot_row);
                                        (*(csharp2cuda_temp_5) = row);
#line 310 "MatrixModule.cs"
#line 310 "MatrixModule.cs"
                                        int* csharp2cuda_temp_6 = &(pivot_column);
                                        (*(csharp2cuda_temp_6) = column);
                                    }
                                    csharp2cuda_for_continue_0:
#line 303 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
                        }
#line 301 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 313 "MatrixModule.cs"
                if (((largest) == (0.0)))
                {
#line 314 "MatrixModule.cs"
                    break;
                }
#line 316 "MatrixModule.cs"
                double csharp2cuda_temp_7 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 317 "MatrixModule.cs"
                double csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 318 "MatrixModule.cs"
                double csharp2cuda_temp_9 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 315 "MatrixModule.cs"
                double angle = __dmul_rn(0.5, mathblocks_arc_tangent_2(__dmul_rn(2.0, csharp2cuda_temp_7), __dsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 319 "MatrixModule.cs"
                double cosine = mathblocks_cosine(angle);
#line 320 "MatrixModule.cs"
                double sine = mathblocks_sine(angle);
#line 321 "MatrixModule.cs"
                double aa = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 322 "MatrixModule.cs"
                double bb = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 323 "MatrixModule.cs"
                double ab = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 324 "MatrixModule.cs"
#line 324 "MatrixModule.cs"
                double* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)]);
                (*(csharp2cuda_temp_10) = __dadd_rn(__dsub_rn(__dmul_rn(__dmul_rn(cosine, cosine), aa), __dmul_rn(__dmul_rn(__dmul_rn(2.0, sine), cosine), ab)), __dmul_rn(__dmul_rn(sine, sine), bb)));
#line 326 "MatrixModule.cs"
#line 326 "MatrixModule.cs"
                double* csharp2cuda_temp_11 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)]);
                (*(csharp2cuda_temp_11) = __dadd_rn(__dadd_rn(__dmul_rn(__dmul_rn(sine, sine), aa), __dmul_rn(__dmul_rn(__dmul_rn(2.0, sine), cosine), ab)), __dmul_rn(__dmul_rn(cosine, cosine), bb)));
#line 328 "MatrixModule.cs"
#line 328 "MatrixModule.cs"
                double* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)]);
                (*(csharp2cuda_temp_12) = 0.0);
#line 329 "MatrixModule.cs"
#line 329 "MatrixModule.cs"
                double* csharp2cuda_temp_13 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_row)]);
                (*(csharp2cuda_temp_13) = 0.0);
#line 330 "MatrixModule.cs"
                {
#line 330 "MatrixModule.cs"
                    int other = 0;
                    while (true)
                    {
                        if (!(((other) < (size))))
                            break;
#line 331 "MatrixModule.cs"
                        {
#line 332 "MatrixModule.cs"
#line 332 "MatrixModule.cs"
                            bool csharp2cuda_temp_15;
#line 332 "MatrixModule.cs"
                            if (!(((other) == (pivot_row))))
                            {
#line 332 "MatrixModule.cs"
                                csharp2cuda_temp_15 = ((other) == (pivot_column));
                            }
                            else
                            {
#line 332 "MatrixModule.cs"
                                csharp2cuda_temp_15 = true;
                            }
                            if (csharp2cuda_temp_15)
                            {
#line 333 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_2;
                            }
#line 334 "MatrixModule.cs"
                            double first = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)];
#line 335 "MatrixModule.cs"
                            double second = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)];
#line 336 "MatrixModule.cs"
                            double first_value = __dsub_rn(__dmul_rn(cosine, first), __dmul_rn(sine, second));
#line 337 "MatrixModule.cs"
                            double second_value = __dadd_rn(__dmul_rn(sine, first), __dmul_rn(cosine, second));
#line 338 "MatrixModule.cs"
#line 338 "MatrixModule.cs"
                            double* csharp2cuda_temp_16 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)]);
                            (*(csharp2cuda_temp_16) = first_value);
#line 339 "MatrixModule.cs"
#line 339 "MatrixModule.cs"
                            double* csharp2cuda_temp_17 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), other)]);
                            (*(csharp2cuda_temp_17) = first_value);
#line 340 "MatrixModule.cs"
#line 340 "MatrixModule.cs"
                            double* csharp2cuda_temp_18 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)]);
                            (*(csharp2cuda_temp_18) = second_value);
#line 341 "MatrixModule.cs"
#line 341 "MatrixModule.cs"
                            double* csharp2cuda_temp_19 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), other)]);
                            (*(csharp2cuda_temp_19) = second_value);
                        }
                        csharp2cuda_for_continue_2:
#line 330 "MatrixModule.cs"
                        int* csharp2cuda_temp_14 = &(other);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                    }
                }
            }
#line 296 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(iteration);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 344 "MatrixModule.cs"
    {
#line 344 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (size))))
                break;
#line 345 "MatrixModule.cs"
#line 345 "MatrixModule.cs"
            double* csharp2cuda_temp_21 = &((eigenvalues)[index]);
#line 345 "MatrixModule.cs"
            double csharp2cuda_temp_22 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
            (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 344 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 347 "MatrixModule.cs"
    double* sorted = mathblocks_stable_merge_sort(eigenvalues, buffer, size, false);
#line 348 "MatrixModule.cs"
    if (((((void*)(sorted))) != (((void*)(eigenvalues)))))
    {
#line 349 "MatrixModule.cs"
        {
#line 349 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 350 "MatrixModule.cs"
#line 350 "MatrixModule.cs"
                double* csharp2cuda_temp_24 = &((eigenvalues)[index]);
#line 350 "MatrixModule.cs"
                double csharp2cuda_temp_25 = (sorted)[index];
                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
#line 349 "MatrixModule.cs"
                int* csharp2cuda_temp_23 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
            }
        }
    }
}

#line 140 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const double* matrix,
    const double* right,
    int size,
    double* augmented,
    double* solution)
#line 147 "MatrixModule.cs"
{
#line 148 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 149 "MatrixModule.cs"
    {
#line 149 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 150 "MatrixModule.cs"
            {
#line 151 "MatrixModule.cs"
                {
#line 151 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 152 "MatrixModule.cs"
#line 152 "MatrixModule.cs"
                        double* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 152 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 151 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 153 "MatrixModule.cs"
#line 153 "MatrixModule.cs"
                double* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 153 "MatrixModule.cs"
                double csharp2cuda_temp_5 = (right)[row];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 149 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 155 "MatrixModule.cs"
    {
#line 155 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 156 "MatrixModule.cs"
            {
#line 157 "MatrixModule.cs"
                int pivot_row = pivot;
#line 158 "MatrixModule.cs"
                {
#line 158 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 159 "MatrixModule.cs"
#line 159 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 160 "MatrixModule.cs"
                        double csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabs(csharp2cuda_temp_8)) > (fabs(csharp2cuda_temp_9))))
#line 161 "MatrixModule.cs"
                        {
#line 162 "MatrixModule.cs"
#line 162 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 158 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 164 "MatrixModule.cs"
#line 164 "MatrixModule.cs"
                double csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0)))
                {
#line 165 "MatrixModule.cs"
                    return false;
                }
#line 166 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 167 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 168 "MatrixModule.cs"
                double diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 169 "MatrixModule.cs"
                {
#line 169 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 170 "MatrixModule.cs"
#line 170 "MatrixModule.cs"
                        double* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 170 "MatrixModule.cs"
                        double csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __ddiv_rn(csharp2cuda_temp_14, diagonal));
#line 169 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 171 "MatrixModule.cs"
                {
#line 171 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 172 "MatrixModule.cs"
                        {
#line 173 "MatrixModule.cs"
                            if (((row) == (pivot)))
                            {
#line 174 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 175 "MatrixModule.cs"
                            double scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 176 "MatrixModule.cs"
                            {
#line 176 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 177 "MatrixModule.cs"
#line 177 "MatrixModule.cs"
                                    double* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 177 "MatrixModule.cs"
                                    double csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 178 "MatrixModule.cs"
                                    double csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __dsub_rn(csharp2cuda_temp_18, __dmul_rn(scale, csharp2cuda_temp_19)));
#line 176 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 171 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 155 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 181 "MatrixModule.cs"
    {
#line 181 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 182 "MatrixModule.cs"
            {
#line 183 "MatrixModule.cs"
#line 183 "MatrixModule.cs"
                double* csharp2cuda_temp_21 = &((solution)[row]);
#line 183 "MatrixModule.cs"
                double csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 184 "MatrixModule.cs"
#line 184 "MatrixModule.cs"
                double csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 185 "MatrixModule.cs"
                    return false;
                }
            }
#line 181 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 187 "MatrixModule.cs"
    return true;
}

#line 190 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const double* matrix,
    int size,
    int basis,
    double* augmented,
    double* solution)
#line 197 "MatrixModule.cs"
{
#line 198 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 199 "MatrixModule.cs"
    {
#line 199 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 200 "MatrixModule.cs"
            {
#line 201 "MatrixModule.cs"
                {
#line 201 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 202 "MatrixModule.cs"
#line 202 "MatrixModule.cs"
                        double* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 202 "MatrixModule.cs"
                        double csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 201 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 203 "MatrixModule.cs"
#line 203 "MatrixModule.cs"
                double* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 203 "MatrixModule.cs"
                double csharp2cuda_temp_5;
#line 203 "MatrixModule.cs"
                if (((row) == (basis)))
                {
#line 203 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 1.0;
                }
                else
                {
#line 203 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 0.0;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 199 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 205 "MatrixModule.cs"
    {
#line 205 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 206 "MatrixModule.cs"
            {
#line 207 "MatrixModule.cs"
                int pivot_row = pivot;
#line 208 "MatrixModule.cs"
                {
#line 208 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 209 "MatrixModule.cs"
#line 209 "MatrixModule.cs"
                        double csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 210 "MatrixModule.cs"
                        double csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabs(csharp2cuda_temp_8)) > (fabs(csharp2cuda_temp_9))))
#line 211 "MatrixModule.cs"
                        {
#line 212 "MatrixModule.cs"
#line 212 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 208 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 214 "MatrixModule.cs"
#line 214 "MatrixModule.cs"
                double csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0)))
                {
#line 215 "MatrixModule.cs"
                    return false;
                }
#line 216 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 217 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 218 "MatrixModule.cs"
                double diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 219 "MatrixModule.cs"
                {
#line 219 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 220 "MatrixModule.cs"
#line 220 "MatrixModule.cs"
                        double* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 220 "MatrixModule.cs"
                        double csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __ddiv_rn(csharp2cuda_temp_14, diagonal));
#line 219 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 221 "MatrixModule.cs"
                {
#line 221 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 222 "MatrixModule.cs"
                        {
#line 223 "MatrixModule.cs"
                            if (((row) == (pivot)))
                            {
#line 224 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 225 "MatrixModule.cs"
                            double scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 226 "MatrixModule.cs"
                            {
#line 226 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 227 "MatrixModule.cs"
#line 227 "MatrixModule.cs"
                                    double* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 227 "MatrixModule.cs"
                                    double csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 228 "MatrixModule.cs"
                                    double csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __dsub_rn(csharp2cuda_temp_18, __dmul_rn(scale, csharp2cuda_temp_19)));
#line 226 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 221 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 205 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 231 "MatrixModule.cs"
    {
#line 231 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 232 "MatrixModule.cs"
            {
#line 233 "MatrixModule.cs"
#line 233 "MatrixModule.cs"
                double* csharp2cuda_temp_21 = &((solution)[row]);
#line 233 "MatrixModule.cs"
                double csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 234 "MatrixModule.cs"
#line 234 "MatrixModule.cs"
                double csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 235 "MatrixModule.cs"
                    return false;
                }
            }
#line 231 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 237 "MatrixModule.cs"
    return true;
}

#line 406 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value)
#line 408 "MatrixModule.cs"
{
#line 409 "MatrixModule.cs"
    int count = 0;
#line 410 "MatrixModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 411 "MatrixModule.cs"
        {
#line 412 "MatrixModule.cs"
#line 412 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(count);
#line 412 "MatrixModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 413 "MatrixModule.cs"
#line 413 "MatrixModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 413 "MatrixModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 415 "MatrixModule.cs"
    return count;
}