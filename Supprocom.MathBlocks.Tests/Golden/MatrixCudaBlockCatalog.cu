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

#line 103 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right);

#line 111 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const float* source, float* destination, int count);

#line 135 "MatrixModule.cs"
__device__ float mathblocks_matrix_determinant(
    const float* source,
    int size,
    float* work);

#line 483 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 280 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const float* values,
    int size,
    float* lower);

#line 268 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const float* values, int rows, int columns);

#line 425 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const float* left,
    const float* right,
    int size,
    float* destination);

#line 391 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const float* source, int rows, int columns, float* work);

#line 87 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns);

#line 456 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const float* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    float* destination);

#line 118 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    float* values,
    int columns,
    int left,
    int right);

#line 315 "MatrixModule.cs"
__device__ bool mathblocks_matrix_symmetric_eigenvalues(
    const float* source,
    int size,
    float* work,
    float* eigenvalues,
    float* buffer);

#line 168 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const float* matrix,
    const float* right,
    int size,
    float* augmented,
    float* solution);

#line 218 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const float* matrix,
    int size,
    int basis,
    float* augmented,
    float* solution);

#line 444 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value);

#line 103 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right)
#line 107 "MatrixModule.cs"
{
#line 108 "MatrixModule.cs"
#line 108 "MatrixModule.cs"
    int csharp2cuda_temp_0 = (left)->rows;
#line 108 "MatrixModule.cs"
    int csharp2cuda_temp_1 = (right)->rows;
#line 108 "MatrixModule.cs"
    bool csharp2cuda_temp_2;
#line 108 "MatrixModule.cs"
    if (((csharp2cuda_temp_0) == (csharp2cuda_temp_1)))
    {
#line 108 "MatrixModule.cs"
        int csharp2cuda_temp_3 = (left)->columns;
#line 108 "MatrixModule.cs"
        int csharp2cuda_temp_4 = (right)->columns;
#line 108 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_3) == (csharp2cuda_temp_4));
    }
    else
    {
#line 108 "MatrixModule.cs"
        csharp2cuda_temp_2 = false;
    }
    return csharp2cuda_temp_2;
}

#line 111 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const float* source, float* destination, int count)
#line 113 "MatrixModule.cs"
{
#line 114 "MatrixModule.cs"
    {
#line 114 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 115 "MatrixModule.cs"
#line 115 "MatrixModule.cs"
            float* csharp2cuda_temp_1 = &((destination)[index]);
#line 115 "MatrixModule.cs"
            float csharp2cuda_temp_2 = (source)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 114 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 135 "MatrixModule.cs"
__device__ float mathblocks_matrix_determinant(
    const float* source,
    int size,
    float* work)
#line 140 "MatrixModule.cs"
{
#line 141 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 142 "MatrixModule.cs"
    float determinant = 1.0f;
#line 143 "MatrixModule.cs"
    {
#line 143 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 144 "MatrixModule.cs"
            {
#line 145 "MatrixModule.cs"
                int pivot_row = pivot;
#line 146 "MatrixModule.cs"
                {
#line 146 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 147 "MatrixModule.cs"
#line 147 "MatrixModule.cs"
                        float csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 147 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                        if (((fabsf(csharp2cuda_temp_2)) > (fabsf(csharp2cuda_temp_3))))
                        {
#line 148 "MatrixModule.cs"
#line 148 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(pivot_row);
                            (*(csharp2cuda_temp_4) = row);
                        }
#line 146 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 149 "MatrixModule.cs"
#line 149 "MatrixModule.cs"
                float csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
                if (((csharp2cuda_temp_5) == (0.0f)))
                {
#line 150 "MatrixModule.cs"
                    return 0.0f;
                }
#line 151 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
#line 152 "MatrixModule.cs"
                {
#line 153 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(work, size, pivot, pivot_row);
#line 154 "MatrixModule.cs"
#line 154 "MatrixModule.cs"
                    float* csharp2cuda_temp_6 = &(determinant);
                    (*(csharp2cuda_temp_6) = (-(determinant)));
                }
#line 156 "MatrixModule.cs"
                float diagonal = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), pivot)];
#line 157 "MatrixModule.cs"
#line 157 "MatrixModule.cs"
                float* csharp2cuda_temp_7 = &(determinant);
#line 157 "MatrixModule.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = __fmul_rn(csharp2cuda_temp_8, diagonal));
#line 158 "MatrixModule.cs"
                {
#line 158 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 159 "MatrixModule.cs"
                        {
#line 160 "MatrixModule.cs"
                            float csharp2cuda_temp_10 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 160 "MatrixModule.cs"
                            float scale = __fdiv_rn(csharp2cuda_temp_10, diagonal);
#line 161 "MatrixModule.cs"
                            {
#line 161 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(pivot, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 162 "MatrixModule.cs"
#line 162 "MatrixModule.cs"
                                    float* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 162 "MatrixModule.cs"
                                    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 162 "MatrixModule.cs"
                                    float csharp2cuda_temp_14 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), column)];
                                    (*(csharp2cuda_temp_12) = __fsub_rn(csharp2cuda_temp_13, __fmul_rn(scale, csharp2cuda_temp_14)));
#line 161 "MatrixModule.cs"
                                    int* csharp2cuda_temp_11 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                                }
                            }
                        }
#line 158 "MatrixModule.cs"
                        int* csharp2cuda_temp_9 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
            }
#line 143 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 165 "MatrixModule.cs"
    return determinant;
}

#line 483 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 489 "MatrixModule.cs"
{
#line 490 "MatrixModule.cs"
    int thread = threadIdx.x;
#line 491 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 491 "MatrixModule.cs"
    if (((input_count) > (0)))
    {
#line 491 "MatrixModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 491 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 491 "MatrixModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 492 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 492 "MatrixModule.cs"
    if (((input_count) > (1)))
    {
#line 492 "MatrixModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 492 "MatrixModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 492 "MatrixModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 493 "MatrixModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 493 "MatrixModule.cs"
    if (((input_count) > (2)))
    {
#line 493 "MatrixModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 493 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 493 "MatrixModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 494 "MatrixModule.cs"
    if (((thread) == (0)))
#line 495 "MatrixModule.cs"
    {
#line 496 "MatrixModule.cs"
#line 496 "MatrixModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 497 "MatrixModule.cs"
#line 497 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 498 "MatrixModule.cs"
#line 498 "MatrixModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 499 "MatrixModule.cs"
#line 499 "MatrixModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 500 "MatrixModule.cs"
#line 500 "MatrixModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
        (*(csharp2cuda_temp_7) = 1);
#line 501 "MatrixModule.cs"
        {
#line 501 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 502 "MatrixModule.cs"
#line 502 "MatrixModule.cs"
                MathBlockSlot* csharp2cuda_temp_9 = (inputs)[index];
#line 502 "MatrixModule.cs"
                bool csharp2cuda_temp_10;
#line 502 "MatrixModule.cs"
                if (!(((((void*)(csharp2cuda_temp_9))) == (((void*)(nullptr))))))
                {
#line 502 "MatrixModule.cs"
                    MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 502 "MatrixModule.cs"
                    bool csharp2cuda_temp_12 = (csharp2cuda_temp_11)->valid;
#line 502 "MatrixModule.cs"
                    csharp2cuda_temp_10 = (!(csharp2cuda_temp_12));
                }
                else
                {
#line 502 "MatrixModule.cs"
                    csharp2cuda_temp_10 = true;
                }
                if (csharp2cuda_temp_10)
                {
#line 502 "MatrixModule.cs"
#line 502 "MatrixModule.cs"
                    int* csharp2cuda_temp_13 = &((output)->valid);
                    (*(csharp2cuda_temp_13) = 0);
                }
#line 501 "MatrixModule.cs"
                int* csharp2cuda_temp_8 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
            }
        }
    }
#line 504 "MatrixModule.cs"
    __syncthreads();
#line 505 "MatrixModule.cs"
#line 505 "MatrixModule.cs"
    bool csharp2cuda_temp_14 = (output)->valid;
    if ((!(csharp2cuda_temp_14)))
    {
#line 506 "MatrixModule.cs"
        return;
    }
#line 508 "MatrixModule.cs"
    float* csharp2cuda_temp_15;
#line 508 "MatrixModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 508 "MatrixModule.cs"
        csharp2cuda_temp_15 = ((float*)(nullptr));
    }
    else
    {
#line 508 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_16 = (first)->data_pointer;
#line 508 "MatrixModule.cs"
        csharp2cuda_temp_15 = ((float*)(csharp2cuda_temp_16));
    }
#line 508 "MatrixModule.cs"
    const float* a = csharp2cuda_temp_15;
#line 509 "MatrixModule.cs"
    float* csharp2cuda_temp_17;
#line 509 "MatrixModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 509 "MatrixModule.cs"
        csharp2cuda_temp_17 = ((float*)(nullptr));
    }
    else
    {
#line 509 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_18 = (second)->data_pointer;
#line 509 "MatrixModule.cs"
        csharp2cuda_temp_17 = ((float*)(csharp2cuda_temp_18));
    }
#line 509 "MatrixModule.cs"
    const float* b = csharp2cuda_temp_17;
#line 510 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_19 = (output)->data_pointer;
#line 510 "MatrixModule.cs"
    float* result = ((float*)(csharp2cuda_temp_19));
#line 511 "MatrixModule.cs"
    unsigned long long csharp2cuda_temp_20 = (output)->scratch_pointer;
#line 511 "MatrixModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_20));
#line 513 "MatrixModule.cs"
#line 513 "MatrixModule.cs"
    bool csharp2cuda_temp_21;
#line 513 "MatrixModule.cs"
    if (!(((opcode) == (0))))
    {
#line 513 "MatrixModule.cs"
        csharp2cuda_temp_21 = ((opcode) == (10));
    }
    else
    {
#line 513 "MatrixModule.cs"
        csharp2cuda_temp_21 = true;
    }
#line 513 "MatrixModule.cs"
    bool csharp2cuda_temp_22;
#line 513 "MatrixModule.cs"
    if (!(csharp2cuda_temp_21))
    {
#line 513 "MatrixModule.cs"
        csharp2cuda_temp_22 = ((opcode) == (22));
    }
    else
    {
#line 513 "MatrixModule.cs"
        csharp2cuda_temp_22 = true;
    }
    if (csharp2cuda_temp_22)
#line 514 "MatrixModule.cs"
    {
#line 515 "MatrixModule.cs"
#line 515 "MatrixModule.cs"
        int csharp2cuda_temp_23 = (first)->rows;
#line 515 "MatrixModule.cs"
        int csharp2cuda_temp_24 = (first)->columns;
#line 515 "MatrixModule.cs"
        bool csharp2cuda_temp_25 = mathblocks_matrix_shape(output, csharp2cuda_temp_23, csharp2cuda_temp_24);
        if ((!(csharp2cuda_temp_25)))
        {
#line 516 "MatrixModule.cs"
            return;
        }
#line 517 "MatrixModule.cs"
        if (((thread) == (0)))
#line 518 "MatrixModule.cs"
        {
#line 519 "MatrixModule.cs"
#line 519 "MatrixModule.cs"
            bool csharp2cuda_temp_26 = mathblocks_matrix_compatible(first, second);
            if ((!(csharp2cuda_temp_26)))
            {
#line 519 "MatrixModule.cs"
#line 519 "MatrixModule.cs"
                int* csharp2cuda_temp_27 = &((output)->valid);
                (*(csharp2cuda_temp_27) = 0);
            }
        }
#line 521 "MatrixModule.cs"
        __syncthreads();
#line 522 "MatrixModule.cs"
        {
#line 522 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 522 "MatrixModule.cs"
                bool csharp2cuda_temp_30 = (output)->valid;
#line 522 "MatrixModule.cs"
                bool csharp2cuda_temp_31;
#line 522 "MatrixModule.cs"
                if (csharp2cuda_temp_30)
                {
#line 522 "MatrixModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
#line 522 "MatrixModule.cs"
                    csharp2cuda_temp_31 = ((index) < (csharp2cuda_temp_32));
                }
                else
                {
#line 522 "MatrixModule.cs"
                    csharp2cuda_temp_31 = false;
                }
                if (!(csharp2cuda_temp_31))
                    break;
#line 523 "MatrixModule.cs"
                {
#line 524 "MatrixModule.cs"
                    float csharp2cuda_temp_33;
#line 524 "MatrixModule.cs"
                    if (((opcode) == (0)))
                    {
#line 524 "MatrixModule.cs"
                        float csharp2cuda_temp_34 = (a)[index];
#line 524 "MatrixModule.cs"
                        float csharp2cuda_temp_35 = (b)[index];
#line 524 "MatrixModule.cs"
                        csharp2cuda_temp_33 = __fadd_rn(csharp2cuda_temp_34, csharp2cuda_temp_35);
                    }
                    else
                    {
#line 525 "MatrixModule.cs"
                        float csharp2cuda_temp_36;
#line 525 "MatrixModule.cs"
                        if (((opcode) == (10)))
                        {
#line 525 "MatrixModule.cs"
                            float csharp2cuda_temp_37 = (a)[index];
#line 525 "MatrixModule.cs"
                            float csharp2cuda_temp_38 = (b)[index];
#line 525 "MatrixModule.cs"
                            csharp2cuda_temp_36 = __fmul_rn(csharp2cuda_temp_37, csharp2cuda_temp_38);
                        }
                        else
                        {
#line 526 "MatrixModule.cs"
                            float csharp2cuda_temp_39 = (a)[index];
#line 526 "MatrixModule.cs"
                            float csharp2cuda_temp_40 = (b)[index];
#line 525 "MatrixModule.cs"
                            csharp2cuda_temp_36 = __fsub_rn(csharp2cuda_temp_39, csharp2cuda_temp_40);
                        }
#line 524 "MatrixModule.cs"
                        csharp2cuda_temp_33 = csharp2cuda_temp_36;
                    }
#line 524 "MatrixModule.cs"
                    float value = csharp2cuda_temp_33;
#line 527 "MatrixModule.cs"
#line 527 "MatrixModule.cs"
                    float* csharp2cuda_temp_41 = &((result)[index]);
                    (*(csharp2cuda_temp_41) = value);
#line 528 "MatrixModule.cs"
                    if ((!(isfinite(value))))
                    {
#line 528 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 522 "MatrixModule.cs"
                int* csharp2cuda_temp_28 = &(index);
#line 522 "MatrixModule.cs"
                int csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
                (*(csharp2cuda_temp_28) = csharp2cuda_i32_add(csharp2cuda_temp_29, blockDim.x));
            }
        }
#line 530 "MatrixModule.cs"
        return;
    }
#line 533 "MatrixModule.cs"
    if (((opcode) == (1)))
#line 534 "MatrixModule.cs"
    {
#line 535 "MatrixModule.cs"
#line 535 "MatrixModule.cs"
        int csharp2cuda_temp_42 = (first)->rows;
#line 535 "MatrixModule.cs"
        int csharp2cuda_temp_43 = (first)->columns;
#line 535 "MatrixModule.cs"
        bool csharp2cuda_temp_44 = mathblocks_matrix_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_42, 1), csharp2cuda_temp_43);
        if ((!(csharp2cuda_temp_44)))
        {
#line 536 "MatrixModule.cs"
            return;
        }
#line 537 "MatrixModule.cs"
        if (((thread) == (0)))
#line 538 "MatrixModule.cs"
        {
#line 539 "MatrixModule.cs"
#line 539 "MatrixModule.cs"
            int csharp2cuda_temp_45 = (second)->count;
#line 539 "MatrixModule.cs"
            int csharp2cuda_temp_46 = (first)->columns;
            if (((csharp2cuda_temp_45) != (csharp2cuda_temp_46)))
            {
#line 539 "MatrixModule.cs"
#line 539 "MatrixModule.cs"
                int* csharp2cuda_temp_47 = &((output)->valid);
                (*(csharp2cuda_temp_47) = 0);
            }
        }
#line 541 "MatrixModule.cs"
        __syncthreads();
#line 542 "MatrixModule.cs"
        {
#line 542 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 542 "MatrixModule.cs"
                bool csharp2cuda_temp_50 = (output)->valid;
#line 542 "MatrixModule.cs"
                bool csharp2cuda_temp_51;
#line 542 "MatrixModule.cs"
                if (csharp2cuda_temp_50)
                {
#line 542 "MatrixModule.cs"
                    int csharp2cuda_temp_52 = (output)->count;
#line 542 "MatrixModule.cs"
                    csharp2cuda_temp_51 = ((index) < (csharp2cuda_temp_52));
                }
                else
                {
#line 542 "MatrixModule.cs"
                    csharp2cuda_temp_51 = false;
                }
                if (!(csharp2cuda_temp_51))
                    break;
#line 543 "MatrixModule.cs"
#line 543 "MatrixModule.cs"
                float* csharp2cuda_temp_53 = &((result)[index]);
#line 543 "MatrixModule.cs"
                int csharp2cuda_temp_54 = (first)->count;
#line 543 "MatrixModule.cs"
                float csharp2cuda_temp_55;
#line 543 "MatrixModule.cs"
                if (((index) < (csharp2cuda_temp_54)))
                {
#line 543 "MatrixModule.cs"
                    csharp2cuda_temp_55 = (a)[index];
                }
                else
                {
#line 543 "MatrixModule.cs"
                    int csharp2cuda_temp_56 = (first)->count;
#line 543 "MatrixModule.cs"
                    csharp2cuda_temp_55 = (b)[csharp2cuda_i32_sub(index, csharp2cuda_temp_56)];
                }
                (*(csharp2cuda_temp_53) = csharp2cuda_temp_55);
#line 542 "MatrixModule.cs"
                int* csharp2cuda_temp_48 = &(index);
#line 542 "MatrixModule.cs"
                int csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
                (*(csharp2cuda_temp_48) = csharp2cuda_i32_add(csharp2cuda_temp_49, blockDim.x));
            }
        }
#line 544 "MatrixModule.cs"
        return;
    }
#line 547 "MatrixModule.cs"
#line 547 "MatrixModule.cs"
    bool csharp2cuda_temp_57;
#line 547 "MatrixModule.cs"
    if (!(((opcode) == (2))))
    {
#line 547 "MatrixModule.cs"
        csharp2cuda_temp_57 = ((opcode) == (18));
    }
    else
    {
#line 547 "MatrixModule.cs"
        csharp2cuda_temp_57 = true;
    }
    if (csharp2cuda_temp_57)
#line 548 "MatrixModule.cs"
    {
#line 549 "MatrixModule.cs"
        int csharp2cuda_temp_58;
#line 549 "MatrixModule.cs"
        if (((opcode) == (2)))
        {
#line 549 "MatrixModule.cs"
            csharp2cuda_temp_58 = (first)->columns;
        }
        else
        {
#line 549 "MatrixModule.cs"
            csharp2cuda_temp_58 = (first)->rows;
        }
#line 549 "MatrixModule.cs"
        int count = csharp2cuda_temp_58;
#line 550 "MatrixModule.cs"
#line 550 "MatrixModule.cs"
        bool csharp2cuda_temp_59 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_59)))
        {
#line 551 "MatrixModule.cs"
            return;
        }
#line 552 "MatrixModule.cs"
        __syncthreads();
#line 553 "MatrixModule.cs"
        {
#line 553 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 553 "MatrixModule.cs"
                bool csharp2cuda_temp_62 = (output)->valid;
#line 553 "MatrixModule.cs"
                bool csharp2cuda_temp_63;
#line 553 "MatrixModule.cs"
                if (csharp2cuda_temp_62)
                {
#line 553 "MatrixModule.cs"
                    csharp2cuda_temp_63 = ((index) < (count));
                }
                else
                {
#line 553 "MatrixModule.cs"
                    csharp2cuda_temp_63 = false;
                }
                if (!(csharp2cuda_temp_63))
                    break;
#line 554 "MatrixModule.cs"
                {
#line 555 "MatrixModule.cs"
                    float sum = 0.0f;
#line 556 "MatrixModule.cs"
                    if (((opcode) == (2)))
#line 557 "MatrixModule.cs"
                    {
#line 558 "MatrixModule.cs"
                        {
#line 558 "MatrixModule.cs"
                            int row = 0;
                            while (true)
                            {
#line 558 "MatrixModule.cs"
                                int csharp2cuda_temp_65 = (first)->rows;
                                if (!(((row) < (csharp2cuda_temp_65))))
                                    break;
#line 559 "MatrixModule.cs"
#line 559 "MatrixModule.cs"
                                float* csharp2cuda_temp_66 = &(sum);
#line 559 "MatrixModule.cs"
                                float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 559 "MatrixModule.cs"
                                int csharp2cuda_temp_68 = (first)->columns;
#line 559 "MatrixModule.cs"
                                float csharp2cuda_temp_69 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_68), index)];
                                (*(csharp2cuda_temp_66) = __fadd_rn(csharp2cuda_temp_67, csharp2cuda_temp_69));
#line 558 "MatrixModule.cs"
                                int* csharp2cuda_temp_64 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_64));
                            }
                        }
                    }
                    else
#line 562 "MatrixModule.cs"
                    {
#line 563 "MatrixModule.cs"
                        {
#line 563 "MatrixModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 563 "MatrixModule.cs"
                                int csharp2cuda_temp_71 = (first)->columns;
                                if (!(((column) < (csharp2cuda_temp_71))))
                                    break;
#line 564 "MatrixModule.cs"
#line 564 "MatrixModule.cs"
                                float* csharp2cuda_temp_72 = &(sum);
#line 564 "MatrixModule.cs"
                                float csharp2cuda_temp_73 = *(csharp2cuda_temp_72);
#line 564 "MatrixModule.cs"
                                int csharp2cuda_temp_74 = (first)->columns;
#line 564 "MatrixModule.cs"
                                float csharp2cuda_temp_75 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_74), column)];
                                (*(csharp2cuda_temp_72) = __fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_75));
#line 563 "MatrixModule.cs"
                                int* csharp2cuda_temp_70 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                            }
                        }
                    }
#line 566 "MatrixModule.cs"
#line 566 "MatrixModule.cs"
                    float* csharp2cuda_temp_76 = &((result)[index]);
                    (*(csharp2cuda_temp_76) = sum);
#line 567 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 567 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 553 "MatrixModule.cs"
                int* csharp2cuda_temp_60 = &(index);
#line 553 "MatrixModule.cs"
                int csharp2cuda_temp_61 = *(csharp2cuda_temp_60);
                (*(csharp2cuda_temp_60) = csharp2cuda_i32_add(csharp2cuda_temp_61, blockDim.x));
            }
        }
#line 569 "MatrixModule.cs"
        return;
    }
#line 572 "MatrixModule.cs"
#line 572 "MatrixModule.cs"
    bool csharp2cuda_temp_77;
#line 572 "MatrixModule.cs"
    if (!(((opcode) == (3))))
    {
#line 572 "MatrixModule.cs"
        csharp2cuda_temp_77 = ((opcode) == (19));
    }
    else
    {
#line 572 "MatrixModule.cs"
        csharp2cuda_temp_77 = true;
    }
    if (csharp2cuda_temp_77)
#line 573 "MatrixModule.cs"
    {
#line 574 "MatrixModule.cs"
        int selected = 0;
#line 575 "MatrixModule.cs"
        float csharp2cuda_temp_78 = (second)->scalar_value;
#line 575 "MatrixModule.cs"
        int* csharp2cuda_temp_79 = &(selected);
#line 575 "MatrixModule.cs"
        bool valid_index = mathblocks_nonnegative_integer(csharp2cuda_temp_78, csharp2cuda_temp_79);
#line 576 "MatrixModule.cs"
        int csharp2cuda_temp_80;
#line 576 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 576 "MatrixModule.cs"
            csharp2cuda_temp_80 = (first)->columns;
        }
        else
        {
#line 576 "MatrixModule.cs"
            csharp2cuda_temp_80 = (first)->rows;
        }
#line 576 "MatrixModule.cs"
        int limit = csharp2cuda_temp_80;
#line 577 "MatrixModule.cs"
        int csharp2cuda_temp_81;
#line 577 "MatrixModule.cs"
        if (((opcode) == (3)))
        {
#line 577 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->rows;
        }
        else
        {
#line 577 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->columns;
        }
#line 577 "MatrixModule.cs"
        int count = csharp2cuda_temp_81;
#line 578 "MatrixModule.cs"
#line 578 "MatrixModule.cs"
        bool csharp2cuda_temp_82 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_82)))
        {
#line 579 "MatrixModule.cs"
            return;
        }
#line 580 "MatrixModule.cs"
        if (((thread) == (0)))
#line 581 "MatrixModule.cs"
        {
#line 582 "MatrixModule.cs"
#line 582 "MatrixModule.cs"
            bool csharp2cuda_temp_83;
#line 582 "MatrixModule.cs"
            if (!((!(valid_index))))
            {
#line 582 "MatrixModule.cs"
                csharp2cuda_temp_83 = ((selected) >= (limit));
            }
            else
            {
#line 582 "MatrixModule.cs"
                csharp2cuda_temp_83 = true;
            }
            if (csharp2cuda_temp_83)
            {
#line 582 "MatrixModule.cs"
#line 582 "MatrixModule.cs"
                int* csharp2cuda_temp_84 = &((output)->valid);
                (*(csharp2cuda_temp_84) = 0);
            }
        }
#line 584 "MatrixModule.cs"
        __syncthreads();
#line 585 "MatrixModule.cs"
        {
#line 585 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 585 "MatrixModule.cs"
                bool csharp2cuda_temp_87 = (output)->valid;
#line 585 "MatrixModule.cs"
                bool csharp2cuda_temp_88;
#line 585 "MatrixModule.cs"
                if (csharp2cuda_temp_87)
                {
#line 585 "MatrixModule.cs"
                    csharp2cuda_temp_88 = ((index) < (count));
                }
                else
                {
#line 585 "MatrixModule.cs"
                    csharp2cuda_temp_88 = false;
                }
                if (!(csharp2cuda_temp_88))
                    break;
#line 586 "MatrixModule.cs"
#line 586 "MatrixModule.cs"
                float* csharp2cuda_temp_89 = &((result)[index]);
#line 586 "MatrixModule.cs"
                float csharp2cuda_temp_90;
#line 586 "MatrixModule.cs"
                if (((opcode) == (3)))
                {
#line 587 "MatrixModule.cs"
                    int csharp2cuda_temp_91 = (first)->columns;
#line 586 "MatrixModule.cs"
                    csharp2cuda_temp_90 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_91), selected)];
                }
                else
                {
#line 588 "MatrixModule.cs"
                    int csharp2cuda_temp_92 = (first)->columns;
#line 586 "MatrixModule.cs"
                    csharp2cuda_temp_90 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(selected, csharp2cuda_temp_92), index)];
                }
                (*(csharp2cuda_temp_89) = csharp2cuda_temp_90);
#line 585 "MatrixModule.cs"
                int* csharp2cuda_temp_85 = &(index);
#line 585 "MatrixModule.cs"
                int csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
                (*(csharp2cuda_temp_85) = csharp2cuda_i32_add(csharp2cuda_temp_86, blockDim.x));
            }
        }
#line 589 "MatrixModule.cs"
        return;
    }
#line 592 "MatrixModule.cs"
    if (((opcode) == (4)))
#line 593 "MatrixModule.cs"
    {
#line 594 "MatrixModule.cs"
#line 594 "MatrixModule.cs"
        int csharp2cuda_temp_93 = (first)->rows;
#line 594 "MatrixModule.cs"
        int csharp2cuda_temp_94 = (first)->columns;
#line 594 "MatrixModule.cs"
        bool csharp2cuda_temp_95 = mathblocks_matrix_shape(output, csharp2cuda_temp_93, csharp2cuda_temp_94);
        if ((!(csharp2cuda_temp_95)))
        {
#line 595 "MatrixModule.cs"
            return;
        }
#line 596 "MatrixModule.cs"
        if (((thread) == (0)))
#line 597 "MatrixModule.cs"
        {
#line 598 "MatrixModule.cs"
#line 598 "MatrixModule.cs"
            bool csharp2cuda_temp_96 = mathblocks_matrix_compatible(first, second);
#line 598 "MatrixModule.cs"
            bool csharp2cuda_temp_97;
#line 598 "MatrixModule.cs"
            if (!((!(csharp2cuda_temp_96))))
            {
#line 598 "MatrixModule.cs"
                int csharp2cuda_temp_98 = (first)->rows;
#line 598 "MatrixModule.cs"
                int csharp2cuda_temp_99 = (first)->columns;
#line 598 "MatrixModule.cs"
                csharp2cuda_temp_97 = ((csharp2cuda_temp_98) != (csharp2cuda_temp_99));
            }
            else
            {
#line 598 "MatrixModule.cs"
                csharp2cuda_temp_97 = true;
            }
            if (csharp2cuda_temp_97)
            {
#line 599 "MatrixModule.cs"
#line 599 "MatrixModule.cs"
                int* csharp2cuda_temp_100 = &((output)->valid);
                (*(csharp2cuda_temp_100) = 0);
            }
        }
#line 601 "MatrixModule.cs"
        __syncthreads();
#line 602 "MatrixModule.cs"
        {
#line 602 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 602 "MatrixModule.cs"
                bool csharp2cuda_temp_103 = (output)->valid;
#line 602 "MatrixModule.cs"
                bool csharp2cuda_temp_104;
#line 602 "MatrixModule.cs"
                if (csharp2cuda_temp_103)
                {
#line 602 "MatrixModule.cs"
                    int csharp2cuda_temp_105 = (output)->count;
#line 602 "MatrixModule.cs"
                    csharp2cuda_temp_104 = ((flat) < (csharp2cuda_temp_105));
                }
                else
                {
#line 602 "MatrixModule.cs"
                    csharp2cuda_temp_104 = false;
                }
                if (!(csharp2cuda_temp_104))
                    break;
#line 603 "MatrixModule.cs"
                {
#line 604 "MatrixModule.cs"
                    int csharp2cuda_temp_106 = (first)->columns;
#line 604 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_106);
#line 605 "MatrixModule.cs"
                    int csharp2cuda_temp_107 = (first)->columns;
#line 605 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_107));
#line 606 "MatrixModule.cs"
                    float left_product = 0.0f;
#line 607 "MatrixModule.cs"
                    float right_product = 0.0f;
#line 608 "MatrixModule.cs"
                    {
#line 608 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 608 "MatrixModule.cs"
                            int csharp2cuda_temp_109 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_109))))
                                break;
#line 609 "MatrixModule.cs"
                            {
#line 610 "MatrixModule.cs"
#line 610 "MatrixModule.cs"
                                float* csharp2cuda_temp_110 = &(left_product);
#line 610 "MatrixModule.cs"
                                float csharp2cuda_temp_111 = *(csharp2cuda_temp_110);
#line 610 "MatrixModule.cs"
                                int csharp2cuda_temp_112 = (first)->columns;
#line 610 "MatrixModule.cs"
                                float csharp2cuda_temp_113 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_112), inner)];
#line 611 "MatrixModule.cs"
                                int csharp2cuda_temp_114 = (second)->columns;
#line 611 "MatrixModule.cs"
                                float csharp2cuda_temp_115 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_114), column)];
                                (*(csharp2cuda_temp_110) = __fadd_rn(csharp2cuda_temp_111, __fmul_rn(csharp2cuda_temp_113, csharp2cuda_temp_115)));
#line 612 "MatrixModule.cs"
#line 612 "MatrixModule.cs"
                                float* csharp2cuda_temp_116 = &(right_product);
#line 612 "MatrixModule.cs"
                                float csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
#line 612 "MatrixModule.cs"
                                int csharp2cuda_temp_118 = (second)->columns;
#line 612 "MatrixModule.cs"
                                float csharp2cuda_temp_119 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_118), inner)];
#line 613 "MatrixModule.cs"
                                int csharp2cuda_temp_120 = (first)->columns;
#line 613 "MatrixModule.cs"
                                float csharp2cuda_temp_121 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_120), column)];
                                (*(csharp2cuda_temp_116) = __fadd_rn(csharp2cuda_temp_117, __fmul_rn(csharp2cuda_temp_119, csharp2cuda_temp_121)));
                            }
#line 608 "MatrixModule.cs"
                            int* csharp2cuda_temp_108 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_108));
                        }
                    }
#line 615 "MatrixModule.cs"
#line 615 "MatrixModule.cs"
                    float* csharp2cuda_temp_122 = &((result)[flat]);
                    (*(csharp2cuda_temp_122) = __fsub_rn(left_product, right_product));
#line 616 "MatrixModule.cs"
#line 616 "MatrixModule.cs"
                    float csharp2cuda_temp_123 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_123))))
                    {
#line 616 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 602 "MatrixModule.cs"
                int* csharp2cuda_temp_101 = &(flat);
#line 602 "MatrixModule.cs"
                int csharp2cuda_temp_102 = *(csharp2cuda_temp_101);
                (*(csharp2cuda_temp_101) = csharp2cuda_i32_add(csharp2cuda_temp_102, blockDim.x));
            }
        }
#line 618 "MatrixModule.cs"
        return;
    }
#line 621 "MatrixModule.cs"
    if (((opcode) == (5)))
#line 622 "MatrixModule.cs"
    {
#line 623 "MatrixModule.cs"
        int size = (first)->count;
#line 624 "MatrixModule.cs"
#line 624 "MatrixModule.cs"
        bool csharp2cuda_temp_124 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_124)))
        {
#line 625 "MatrixModule.cs"
            return;
        }
#line 626 "MatrixModule.cs"
        if (((thread) == (0)))
#line 627 "MatrixModule.cs"
        {
#line 628 "MatrixModule.cs"
            if (((size) <= (0)))
            {
#line 628 "MatrixModule.cs"
#line 628 "MatrixModule.cs"
                int* csharp2cuda_temp_125 = &((output)->valid);
                (*(csharp2cuda_temp_125) = 0);
            }
        }
#line 630 "MatrixModule.cs"
        __syncthreads();
#line 631 "MatrixModule.cs"
        {
#line 631 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 631 "MatrixModule.cs"
                bool csharp2cuda_temp_128 = (output)->valid;
#line 631 "MatrixModule.cs"
                bool csharp2cuda_temp_129;
#line 631 "MatrixModule.cs"
                if (csharp2cuda_temp_128)
                {
#line 631 "MatrixModule.cs"
                    csharp2cuda_temp_129 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 631 "MatrixModule.cs"
                    csharp2cuda_temp_129 = false;
                }
                if (!(csharp2cuda_temp_129))
                    break;
#line 632 "MatrixModule.cs"
                {
#line 633 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 634 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 635 "MatrixModule.cs"
#line 635 "MatrixModule.cs"
                    float* csharp2cuda_temp_130 = &((result)[flat]);
#line 635 "MatrixModule.cs"
                    float csharp2cuda_temp_131;
#line 635 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 635 "MatrixModule.cs"
                        csharp2cuda_temp_131 = (a)[row];
                    }
                    else
                    {
#line 635 "MatrixModule.cs"
                        csharp2cuda_temp_131 = 0.0f;
                    }
                    (*(csharp2cuda_temp_130) = csharp2cuda_temp_131);
                }
#line 631 "MatrixModule.cs"
                int* csharp2cuda_temp_126 = &(flat);
#line 631 "MatrixModule.cs"
                int csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
                (*(csharp2cuda_temp_126) = csharp2cuda_i32_add(csharp2cuda_temp_127, blockDim.x));
            }
        }
#line 637 "MatrixModule.cs"
        return;
    }
#line 640 "MatrixModule.cs"
    if (((opcode) == (6)))
#line 641 "MatrixModule.cs"
    {
#line 642 "MatrixModule.cs"
        int csharp2cuda_temp_132 = (first)->rows;
#line 642 "MatrixModule.cs"
        int csharp2cuda_temp_133 = (first)->columns;
#line 642 "MatrixModule.cs"
        int csharp2cuda_temp_134;
#line 642 "MatrixModule.cs"
        if (((csharp2cuda_temp_132) < (csharp2cuda_temp_133)))
        {
#line 642 "MatrixModule.cs"
            csharp2cuda_temp_134 = (first)->rows;
        }
        else
        {
#line 642 "MatrixModule.cs"
            csharp2cuda_temp_134 = (first)->columns;
        }
#line 642 "MatrixModule.cs"
        int count = csharp2cuda_temp_134;
#line 643 "MatrixModule.cs"
#line 643 "MatrixModule.cs"
        bool csharp2cuda_temp_135 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_135)))
        {
#line 644 "MatrixModule.cs"
            return;
        }
#line 645 "MatrixModule.cs"
        __syncthreads();
#line 646 "MatrixModule.cs"
        {
#line 646 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 646 "MatrixModule.cs"
                bool csharp2cuda_temp_138 = (output)->valid;
#line 646 "MatrixModule.cs"
                bool csharp2cuda_temp_139;
#line 646 "MatrixModule.cs"
                if (csharp2cuda_temp_138)
                {
#line 646 "MatrixModule.cs"
                    csharp2cuda_temp_139 = ((index) < (count));
                }
                else
                {
#line 646 "MatrixModule.cs"
                    csharp2cuda_temp_139 = false;
                }
                if (!(csharp2cuda_temp_139))
                    break;
#line 647 "MatrixModule.cs"
#line 647 "MatrixModule.cs"
                float* csharp2cuda_temp_140 = &((result)[index]);
#line 647 "MatrixModule.cs"
                int csharp2cuda_temp_141 = (first)->columns;
#line 647 "MatrixModule.cs"
                float csharp2cuda_temp_142 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_141), index)];
                (*(csharp2cuda_temp_140) = csharp2cuda_temp_142);
#line 646 "MatrixModule.cs"
                int* csharp2cuda_temp_136 = &(index);
#line 646 "MatrixModule.cs"
                int csharp2cuda_temp_137 = *(csharp2cuda_temp_136);
                (*(csharp2cuda_temp_136) = csharp2cuda_i32_add(csharp2cuda_temp_137, blockDim.x));
            }
        }
#line 648 "MatrixModule.cs"
        return;
    }
#line 651 "MatrixModule.cs"
    if (((opcode) == (7)))
#line 652 "MatrixModule.cs"
    {
#line 653 "MatrixModule.cs"
#line 653 "MatrixModule.cs"
        int csharp2cuda_temp_143 = (first)->count;
#line 653 "MatrixModule.cs"
        bool csharp2cuda_temp_144 = mathblocks_set_vector_shape(output, csharp2cuda_temp_143);
        if ((!(csharp2cuda_temp_144)))
        {
#line 654 "MatrixModule.cs"
            return;
        }
#line 655 "MatrixModule.cs"
        __syncthreads();
#line 656 "MatrixModule.cs"
        {
#line 656 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 656 "MatrixModule.cs"
                bool csharp2cuda_temp_147 = (output)->valid;
#line 656 "MatrixModule.cs"
                bool csharp2cuda_temp_148;
#line 656 "MatrixModule.cs"
                if (csharp2cuda_temp_147)
                {
#line 656 "MatrixModule.cs"
                    int csharp2cuda_temp_149 = (first)->count;
#line 656 "MatrixModule.cs"
                    csharp2cuda_temp_148 = ((index) < (csharp2cuda_temp_149));
                }
                else
                {
#line 656 "MatrixModule.cs"
                    csharp2cuda_temp_148 = false;
                }
                if (!(csharp2cuda_temp_148))
                    break;
#line 657 "MatrixModule.cs"
#line 657 "MatrixModule.cs"
                float* csharp2cuda_temp_150 = &((result)[index]);
#line 657 "MatrixModule.cs"
                float csharp2cuda_temp_151 = (a)[index];
                (*(csharp2cuda_temp_150) = csharp2cuda_temp_151);
#line 656 "MatrixModule.cs"
                int* csharp2cuda_temp_145 = &(index);
#line 656 "MatrixModule.cs"
                int csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
                (*(csharp2cuda_temp_145) = csharp2cuda_i32_add(csharp2cuda_temp_146, blockDim.x));
            }
        }
#line 658 "MatrixModule.cs"
        return;
    }
#line 661 "MatrixModule.cs"
    if (((opcode) == (8)))
#line 662 "MatrixModule.cs"
    {
#line 663 "MatrixModule.cs"
        if (((thread) == (0)))
#line 664 "MatrixModule.cs"
        {
#line 665 "MatrixModule.cs"
#line 665 "MatrixModule.cs"
            float* csharp2cuda_temp_152 = &((output)->scalar_value);
#line 666 "MatrixModule.cs"
            int csharp2cuda_temp_153 = (first)->count;
            (*(csharp2cuda_temp_152) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_153)));
#line 667 "MatrixModule.cs"
#line 667 "MatrixModule.cs"
            float csharp2cuda_temp_154 = (output)->scalar_value;
            if ((!(isfinite(csharp2cuda_temp_154))))
            {
#line 667 "MatrixModule.cs"
#line 667 "MatrixModule.cs"
                int* csharp2cuda_temp_155 = &((output)->valid);
                (*(csharp2cuda_temp_155) = 0);
            }
        }
#line 669 "MatrixModule.cs"
        return;
    }
#line 672 "MatrixModule.cs"
    if (((opcode) == (9)))
#line 673 "MatrixModule.cs"
    {
#line 674 "MatrixModule.cs"
        int size = (first)->columns;
#line 675 "MatrixModule.cs"
#line 675 "MatrixModule.cs"
        bool csharp2cuda_temp_156 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_156)))
        {
#line 676 "MatrixModule.cs"
            return;
        }
#line 677 "MatrixModule.cs"
        __syncthreads();
#line 678 "MatrixModule.cs"
        {
#line 678 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 678 "MatrixModule.cs"
                bool csharp2cuda_temp_159 = (output)->valid;
#line 678 "MatrixModule.cs"
                bool csharp2cuda_temp_160;
#line 678 "MatrixModule.cs"
                if (csharp2cuda_temp_159)
                {
#line 678 "MatrixModule.cs"
                    csharp2cuda_temp_160 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 678 "MatrixModule.cs"
                    csharp2cuda_temp_160 = false;
                }
                if (!(csharp2cuda_temp_160))
                    break;
#line 679 "MatrixModule.cs"
                {
#line 680 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 681 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 682 "MatrixModule.cs"
                    float sum = 0.0f;
#line 683 "MatrixModule.cs"
                    {
#line 683 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 683 "MatrixModule.cs"
                            int csharp2cuda_temp_162 = (first)->rows;
                            if (!(((inner) < (csharp2cuda_temp_162))))
                                break;
#line 684 "MatrixModule.cs"
#line 684 "MatrixModule.cs"
                            float* csharp2cuda_temp_163 = &(sum);
#line 684 "MatrixModule.cs"
                            float csharp2cuda_temp_164 = *(csharp2cuda_temp_163);
#line 684 "MatrixModule.cs"
                            int csharp2cuda_temp_165 = (first)->columns;
#line 684 "MatrixModule.cs"
                            float csharp2cuda_temp_166 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_165), row)];
#line 684 "MatrixModule.cs"
                            int csharp2cuda_temp_167 = (first)->columns;
#line 684 "MatrixModule.cs"
                            float csharp2cuda_temp_168 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_167), column)];
                            (*(csharp2cuda_temp_163) = __fadd_rn(csharp2cuda_temp_164, __fmul_rn(csharp2cuda_temp_166, csharp2cuda_temp_168)));
#line 683 "MatrixModule.cs"
                            int* csharp2cuda_temp_161 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_161));
                        }
                    }
#line 685 "MatrixModule.cs"
#line 685 "MatrixModule.cs"
                    float* csharp2cuda_temp_169 = &((result)[flat]);
                    (*(csharp2cuda_temp_169) = sum);
#line 686 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 686 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 678 "MatrixModule.cs"
                int* csharp2cuda_temp_157 = &(flat);
#line 678 "MatrixModule.cs"
                int csharp2cuda_temp_158 = *(csharp2cuda_temp_157);
                (*(csharp2cuda_temp_157) = csharp2cuda_i32_add(csharp2cuda_temp_158, blockDim.x));
            }
        }
#line 688 "MatrixModule.cs"
        return;
    }
#line 691 "MatrixModule.cs"
#line 691 "MatrixModule.cs"
    bool csharp2cuda_temp_170;
#line 691 "MatrixModule.cs"
    if (!(((opcode) == (11))))
    {
#line 691 "MatrixModule.cs"
        csharp2cuda_temp_170 = ((opcode) == (23));
    }
    else
    {
#line 691 "MatrixModule.cs"
        csharp2cuda_temp_170 = true;
    }
    if (csharp2cuda_temp_170)
#line 692 "MatrixModule.cs"
    {
#line 693 "MatrixModule.cs"
#line 693 "MatrixModule.cs"
        int csharp2cuda_temp_171 = (first)->count;
#line 693 "MatrixModule.cs"
        int csharp2cuda_temp_172 = (second)->count;
#line 693 "MatrixModule.cs"
        bool csharp2cuda_temp_173 = mathblocks_matrix_shape(output, csharp2cuda_temp_171, csharp2cuda_temp_172);
        if ((!(csharp2cuda_temp_173)))
        {
#line 694 "MatrixModule.cs"
            return;
        }
#line 695 "MatrixModule.cs"
        if (((thread) == (0)))
#line 696 "MatrixModule.cs"
        {
#line 697 "MatrixModule.cs"
#line 697 "MatrixModule.cs"
            int csharp2cuda_temp_174 = (first)->count;
#line 697 "MatrixModule.cs"
            bool csharp2cuda_temp_175;
#line 697 "MatrixModule.cs"
            if (!(((csharp2cuda_temp_174) <= (0))))
            {
#line 697 "MatrixModule.cs"
                int csharp2cuda_temp_176 = (second)->count;
#line 697 "MatrixModule.cs"
                csharp2cuda_temp_175 = ((csharp2cuda_temp_176) <= (0));
            }
            else
            {
#line 697 "MatrixModule.cs"
                csharp2cuda_temp_175 = true;
            }
#line 697 "MatrixModule.cs"
            bool csharp2cuda_temp_177;
#line 697 "MatrixModule.cs"
            if (!(csharp2cuda_temp_175))
            {
#line 698 "MatrixModule.cs"
                bool csharp2cuda_temp_178;
#line 698 "MatrixModule.cs"
                if (((opcode) == (11)))
                {
#line 698 "MatrixModule.cs"
                    int csharp2cuda_temp_179 = (first)->count;
#line 698 "MatrixModule.cs"
                    float csharp2cuda_temp_180 = (a)[csharp2cuda_i32_sub(csharp2cuda_temp_179, 1)];
#line 698 "MatrixModule.cs"
                    float csharp2cuda_temp_181 = (b)[0];
#line 698 "MatrixModule.cs"
                    csharp2cuda_temp_178 = ((csharp2cuda_temp_180) != (csharp2cuda_temp_181));
                }
                else
                {
#line 698 "MatrixModule.cs"
                    float csharp2cuda_temp_182 = (a)[0];
#line 698 "MatrixModule.cs"
                    float csharp2cuda_temp_183 = (b)[0];
#line 698 "MatrixModule.cs"
                    csharp2cuda_temp_178 = ((csharp2cuda_temp_182) != (csharp2cuda_temp_183));
                }
#line 697 "MatrixModule.cs"
                csharp2cuda_temp_177 = csharp2cuda_temp_178;
            }
            else
            {
#line 697 "MatrixModule.cs"
                csharp2cuda_temp_177 = true;
            }
            if (csharp2cuda_temp_177)
#line 699 "MatrixModule.cs"
            {
#line 700 "MatrixModule.cs"
#line 700 "MatrixModule.cs"
                int* csharp2cuda_temp_184 = &((output)->valid);
                (*(csharp2cuda_temp_184) = 0);
            }
        }
#line 703 "MatrixModule.cs"
        __syncthreads();
#line 704 "MatrixModule.cs"
        {
#line 704 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 704 "MatrixModule.cs"
                bool csharp2cuda_temp_187 = (output)->valid;
#line 704 "MatrixModule.cs"
                bool csharp2cuda_temp_188;
#line 704 "MatrixModule.cs"
                if (csharp2cuda_temp_187)
                {
#line 704 "MatrixModule.cs"
                    int csharp2cuda_temp_189 = (output)->count;
#line 704 "MatrixModule.cs"
                    csharp2cuda_temp_188 = ((flat) < (csharp2cuda_temp_189));
                }
                else
                {
#line 704 "MatrixModule.cs"
                    csharp2cuda_temp_188 = false;
                }
                if (!(csharp2cuda_temp_188))
                    break;
#line 705 "MatrixModule.cs"
                {
#line 706 "MatrixModule.cs"
                    int csharp2cuda_temp_190 = (second)->count;
#line 706 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_190);
#line 707 "MatrixModule.cs"
                    int csharp2cuda_temp_191 = (second)->count;
#line 707 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_191));
#line 708 "MatrixModule.cs"
                    if (((opcode) == (23)))
#line 709 "MatrixModule.cs"
                    {
#line 710 "MatrixModule.cs"
#line 710 "MatrixModule.cs"
                        float* csharp2cuda_temp_192 = &((result)[flat]);
#line 710 "MatrixModule.cs"
                        float csharp2cuda_temp_193;
#line 710 "MatrixModule.cs"
                        if (((column) >= (row)))
                        {
#line 710 "MatrixModule.cs"
                            csharp2cuda_temp_193 = (b)[csharp2cuda_i32_sub(column, row)];
                        }
                        else
                        {
#line 710 "MatrixModule.cs"
                            csharp2cuda_temp_193 = (a)[csharp2cuda_i32_sub(row, column)];
                        }
                        (*(csharp2cuda_temp_192) = csharp2cuda_temp_193);
                    }
                    else
#line 713 "MatrixModule.cs"
                    {
#line 714 "MatrixModule.cs"
                        int index = csharp2cuda_i32_add(row, column);
#line 715 "MatrixModule.cs"
#line 715 "MatrixModule.cs"
                        float* csharp2cuda_temp_194 = &((result)[flat]);
#line 715 "MatrixModule.cs"
                        int csharp2cuda_temp_195 = (first)->count;
#line 715 "MatrixModule.cs"
                        float csharp2cuda_temp_196;
#line 715 "MatrixModule.cs"
                        if (((index) < (csharp2cuda_temp_195)))
                        {
#line 715 "MatrixModule.cs"
                            csharp2cuda_temp_196 = (a)[index];
                        }
                        else
                        {
#line 715 "MatrixModule.cs"
                            int csharp2cuda_temp_197 = (first)->count;
#line 715 "MatrixModule.cs"
                            csharp2cuda_temp_196 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, csharp2cuda_temp_197), 1)];
                        }
                        (*(csharp2cuda_temp_194) = csharp2cuda_temp_196);
                    }
                }
#line 704 "MatrixModule.cs"
                int* csharp2cuda_temp_185 = &(flat);
#line 704 "MatrixModule.cs"
                int csharp2cuda_temp_186 = *(csharp2cuda_temp_185);
                (*(csharp2cuda_temp_185) = csharp2cuda_i32_add(csharp2cuda_temp_186, blockDim.x));
            }
        }
#line 718 "MatrixModule.cs"
        return;
    }
#line 721 "MatrixModule.cs"
    if (((opcode) == (12)))
#line 722 "MatrixModule.cs"
    {
#line 723 "MatrixModule.cs"
        int size = 0;
#line 724 "MatrixModule.cs"
        float csharp2cuda_temp_198 = (first)->scalar_value;
#line 724 "MatrixModule.cs"
        int* csharp2cuda_temp_199 = &(size);
#line 724 "MatrixModule.cs"
        bool valid_size = mathblocks_nonnegative_integer(csharp2cuda_temp_198, csharp2cuda_temp_199);
#line 725 "MatrixModule.cs"
#line 725 "MatrixModule.cs"
        bool csharp2cuda_temp_200 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_200)))
        {
#line 726 "MatrixModule.cs"
            return;
        }
#line 727 "MatrixModule.cs"
        if (((thread) == (0)))
#line 728 "MatrixModule.cs"
        {
#line 729 "MatrixModule.cs"
#line 729 "MatrixModule.cs"
            bool csharp2cuda_temp_201;
#line 729 "MatrixModule.cs"
            if (!((!(valid_size))))
            {
#line 729 "MatrixModule.cs"
                csharp2cuda_temp_201 = ((size) <= (0));
            }
            else
            {
#line 729 "MatrixModule.cs"
                csharp2cuda_temp_201 = true;
            }
#line 729 "MatrixModule.cs"
            bool csharp2cuda_temp_202;
#line 729 "MatrixModule.cs"
            if (!(csharp2cuda_temp_201))
            {
#line 729 "MatrixModule.cs"
                csharp2cuda_temp_202 = ((size) > (mathblocks_limit_matrix_size()));
            }
            else
            {
#line 729 "MatrixModule.cs"
                csharp2cuda_temp_202 = true;
            }
            if (csharp2cuda_temp_202)
            {
#line 729 "MatrixModule.cs"
#line 729 "MatrixModule.cs"
                int* csharp2cuda_temp_203 = &((output)->valid);
                (*(csharp2cuda_temp_203) = 0);
            }
        }
#line 731 "MatrixModule.cs"
        __syncthreads();
#line 732 "MatrixModule.cs"
        {
#line 732 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 732 "MatrixModule.cs"
                bool csharp2cuda_temp_206 = (output)->valid;
#line 732 "MatrixModule.cs"
                bool csharp2cuda_temp_207;
#line 732 "MatrixModule.cs"
                if (csharp2cuda_temp_206)
                {
#line 732 "MatrixModule.cs"
                    csharp2cuda_temp_207 = ((flat) < (csharp2cuda_i32_mul(size, size)));
                }
                else
                {
#line 732 "MatrixModule.cs"
                    csharp2cuda_temp_207 = false;
                }
                if (!(csharp2cuda_temp_207))
                    break;
#line 733 "MatrixModule.cs"
                {
#line 734 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, size);
#line 735 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
#line 736 "MatrixModule.cs"
#line 736 "MatrixModule.cs"
                    float* csharp2cuda_temp_208 = &((result)[flat]);
#line 736 "MatrixModule.cs"
                    float csharp2cuda_temp_209;
#line 736 "MatrixModule.cs"
                    if (((row) == (column)))
                    {
#line 736 "MatrixModule.cs"
                        csharp2cuda_temp_209 = 1.0f;
                    }
                    else
                    {
#line 736 "MatrixModule.cs"
                        csharp2cuda_temp_209 = 0.0f;
                    }
                    (*(csharp2cuda_temp_208) = csharp2cuda_temp_209);
                }
#line 732 "MatrixModule.cs"
                int* csharp2cuda_temp_204 = &(flat);
#line 732 "MatrixModule.cs"
                int csharp2cuda_temp_205 = *(csharp2cuda_temp_204);
                (*(csharp2cuda_temp_204) = csharp2cuda_i32_add(csharp2cuda_temp_205, blockDim.x));
            }
        }
#line 738 "MatrixModule.cs"
        return;
    }
#line 741 "MatrixModule.cs"
    if (((opcode) == (13)))
#line 742 "MatrixModule.cs"
    {
#line 744 "MatrixModule.cs"
        int csharp2cuda_temp_210 = (first)->rows;
#line 744 "MatrixModule.cs"
        int csharp2cuda_temp_211 = (second)->rows;
#line 744 "MatrixModule.cs"
        long long tall = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_210)), ((long long)(csharp2cuda_temp_211)));
#line 745 "MatrixModule.cs"
        int csharp2cuda_temp_212 = (first)->columns;
#line 745 "MatrixModule.cs"
        int csharp2cuda_temp_213 = (second)->columns;
#line 745 "MatrixModule.cs"
        long long wide = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_212)), ((long long)(csharp2cuda_temp_213)));
#line 746 "MatrixModule.cs"
#line 746 "MatrixModule.cs"
        bool csharp2cuda_temp_214;
#line 746 "MatrixModule.cs"
        if (!(((tall) > (2147483647LL))))
        {
#line 746 "MatrixModule.cs"
            csharp2cuda_temp_214 = ((wide) > (2147483647LL));
        }
        else
        {
#line 746 "MatrixModule.cs"
            csharp2cuda_temp_214 = true;
        }
        if (csharp2cuda_temp_214)
#line 747 "MatrixModule.cs"
        {
#line 748 "MatrixModule.cs"
            if (((thread) == (0)))
#line 749 "MatrixModule.cs"
            {
#line 750 "MatrixModule.cs"
#line 750 "MatrixModule.cs"
                int* csharp2cuda_temp_215 = &((output)->count);
                (*(csharp2cuda_temp_215) = csharp2cuda_i32_neg(1));
#line 751 "MatrixModule.cs"
#line 751 "MatrixModule.cs"
                int* csharp2cuda_temp_216 = &((output)->valid);
                (*(csharp2cuda_temp_216) = 0);
            }
#line 753 "MatrixModule.cs"
            return;
        }
#line 755 "MatrixModule.cs"
        int rows = csharp2cuda_i32_from_bits(tall);
#line 756 "MatrixModule.cs"
        int columns = csharp2cuda_i32_from_bits(wide);
#line 757 "MatrixModule.cs"
#line 757 "MatrixModule.cs"
        bool csharp2cuda_temp_217 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_217)))
        {
#line 758 "MatrixModule.cs"
            return;
        }
#line 759 "MatrixModule.cs"
        __syncthreads();
#line 760 "MatrixModule.cs"
        {
#line 760 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 760 "MatrixModule.cs"
                bool csharp2cuda_temp_220 = (output)->valid;
#line 760 "MatrixModule.cs"
                bool csharp2cuda_temp_221;
#line 760 "MatrixModule.cs"
                if (csharp2cuda_temp_220)
                {
#line 760 "MatrixModule.cs"
                    csharp2cuda_temp_221 = ((flat) < (csharp2cuda_i32_mul(rows, columns)));
                }
                else
                {
#line 760 "MatrixModule.cs"
                    csharp2cuda_temp_221 = false;
                }
                if (!(csharp2cuda_temp_221))
                    break;
#line 761 "MatrixModule.cs"
                {
#line 762 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, columns);
#line 763 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, columns));
#line 764 "MatrixModule.cs"
                    int csharp2cuda_temp_222 = (second)->rows;
#line 764 "MatrixModule.cs"
                    int left_row = csharp2cuda_i32_div(row, csharp2cuda_temp_222);
#line 765 "MatrixModule.cs"
                    int csharp2cuda_temp_223 = (second)->rows;
#line 765 "MatrixModule.cs"
                    int right_row = csharp2cuda_i32_sub(row, csharp2cuda_i32_mul(left_row, csharp2cuda_temp_223));
#line 766 "MatrixModule.cs"
                    int csharp2cuda_temp_224 = (second)->columns;
#line 766 "MatrixModule.cs"
                    int left_column = csharp2cuda_i32_div(column, csharp2cuda_temp_224);
#line 767 "MatrixModule.cs"
                    int csharp2cuda_temp_225 = (second)->columns;
#line 767 "MatrixModule.cs"
                    int right_column = csharp2cuda_i32_sub(column, csharp2cuda_i32_mul(left_column, csharp2cuda_temp_225));
#line 768 "MatrixModule.cs"
#line 768 "MatrixModule.cs"
                    float* csharp2cuda_temp_226 = &((result)[flat]);
#line 768 "MatrixModule.cs"
                    int csharp2cuda_temp_227 = (first)->columns;
#line 768 "MatrixModule.cs"
                    float csharp2cuda_temp_228 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_row, csharp2cuda_temp_227), left_column)];
#line 769 "MatrixModule.cs"
                    int csharp2cuda_temp_229 = (second)->columns;
#line 769 "MatrixModule.cs"
                    float csharp2cuda_temp_230 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right_row, csharp2cuda_temp_229), right_column)];
                    (*(csharp2cuda_temp_226) = __fmul_rn(csharp2cuda_temp_228, csharp2cuda_temp_230));
#line 770 "MatrixModule.cs"
#line 770 "MatrixModule.cs"
                    float csharp2cuda_temp_231 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_231))))
                    {
#line 770 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 760 "MatrixModule.cs"
                int* csharp2cuda_temp_218 = &(flat);
#line 760 "MatrixModule.cs"
                int csharp2cuda_temp_219 = *(csharp2cuda_temp_218);
                (*(csharp2cuda_temp_218) = csharp2cuda_i32_add(csharp2cuda_temp_219, blockDim.x));
            }
        }
#line 772 "MatrixModule.cs"
        return;
    }
#line 775 "MatrixModule.cs"
    if (((opcode) == (14)))
#line 776 "MatrixModule.cs"
    {
#line 777 "MatrixModule.cs"
#line 777 "MatrixModule.cs"
        int csharp2cuda_temp_232 = (first)->rows;
#line 777 "MatrixModule.cs"
        bool csharp2cuda_temp_233 = mathblocks_set_vector_shape(output, csharp2cuda_temp_232);
        if ((!(csharp2cuda_temp_233)))
        {
#line 778 "MatrixModule.cs"
            return;
        }
#line 779 "MatrixModule.cs"
        if (((thread) == (0)))
#line 780 "MatrixModule.cs"
        {
#line 781 "MatrixModule.cs"
#line 781 "MatrixModule.cs"
            int csharp2cuda_temp_234 = (first)->columns;
#line 781 "MatrixModule.cs"
            int csharp2cuda_temp_235 = (second)->count;
            if (((csharp2cuda_temp_234) != (csharp2cuda_temp_235)))
            {
#line 781 "MatrixModule.cs"
#line 781 "MatrixModule.cs"
                int* csharp2cuda_temp_236 = &((output)->valid);
                (*(csharp2cuda_temp_236) = 0);
            }
        }
#line 783 "MatrixModule.cs"
        __syncthreads();
#line 784 "MatrixModule.cs"
        {
#line 784 "MatrixModule.cs"
            int row = thread;
            while (true)
            {
#line 784 "MatrixModule.cs"
                bool csharp2cuda_temp_239 = (output)->valid;
#line 784 "MatrixModule.cs"
                bool csharp2cuda_temp_240;
#line 784 "MatrixModule.cs"
                if (csharp2cuda_temp_239)
                {
#line 784 "MatrixModule.cs"
                    int csharp2cuda_temp_241 = (first)->rows;
#line 784 "MatrixModule.cs"
                    csharp2cuda_temp_240 = ((row) < (csharp2cuda_temp_241));
                }
                else
                {
#line 784 "MatrixModule.cs"
                    csharp2cuda_temp_240 = false;
                }
                if (!(csharp2cuda_temp_240))
                    break;
#line 785 "MatrixModule.cs"
                {
#line 786 "MatrixModule.cs"
                    float sum = 0.0f;
#line 787 "MatrixModule.cs"
                    {
#line 787 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 787 "MatrixModule.cs"
                            int csharp2cuda_temp_243 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_243))))
                                break;
#line 788 "MatrixModule.cs"
#line 788 "MatrixModule.cs"
                            float* csharp2cuda_temp_244 = &(sum);
#line 788 "MatrixModule.cs"
                            float csharp2cuda_temp_245 = *(csharp2cuda_temp_244);
#line 788 "MatrixModule.cs"
                            int csharp2cuda_temp_246 = (first)->columns;
#line 788 "MatrixModule.cs"
                            float csharp2cuda_temp_247 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_246), column)];
#line 788 "MatrixModule.cs"
                            float csharp2cuda_temp_248 = (b)[column];
                            (*(csharp2cuda_temp_244) = __fadd_rn(csharp2cuda_temp_245, __fmul_rn(csharp2cuda_temp_247, csharp2cuda_temp_248)));
#line 787 "MatrixModule.cs"
                            int* csharp2cuda_temp_242 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_242));
                        }
                    }
#line 789 "MatrixModule.cs"
#line 789 "MatrixModule.cs"
                    float* csharp2cuda_temp_249 = &((result)[row]);
                    (*(csharp2cuda_temp_249) = sum);
#line 790 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 790 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 784 "MatrixModule.cs"
                int* csharp2cuda_temp_237 = &(row);
#line 784 "MatrixModule.cs"
                int csharp2cuda_temp_238 = *(csharp2cuda_temp_237);
                (*(csharp2cuda_temp_237) = csharp2cuda_i32_add(csharp2cuda_temp_238, blockDim.x));
            }
        }
#line 792 "MatrixModule.cs"
        return;
    }
#line 795 "MatrixModule.cs"
    if (((opcode) == (15)))
#line 796 "MatrixModule.cs"
    {
#line 797 "MatrixModule.cs"
#line 797 "MatrixModule.cs"
        int csharp2cuda_temp_250 = (first)->rows;
#line 797 "MatrixModule.cs"
        int csharp2cuda_temp_251 = (second)->columns;
#line 797 "MatrixModule.cs"
        bool csharp2cuda_temp_252 = mathblocks_matrix_shape(output, csharp2cuda_temp_250, csharp2cuda_temp_251);
        if ((!(csharp2cuda_temp_252)))
        {
#line 798 "MatrixModule.cs"
            return;
        }
#line 799 "MatrixModule.cs"
        if (((thread) == (0)))
#line 800 "MatrixModule.cs"
        {
#line 801 "MatrixModule.cs"
#line 801 "MatrixModule.cs"
            int csharp2cuda_temp_253 = (first)->columns;
#line 801 "MatrixModule.cs"
            int csharp2cuda_temp_254 = (second)->rows;
            if (((csharp2cuda_temp_253) != (csharp2cuda_temp_254)))
            {
#line 801 "MatrixModule.cs"
#line 801 "MatrixModule.cs"
                int* csharp2cuda_temp_255 = &((output)->valid);
                (*(csharp2cuda_temp_255) = 0);
            }
        }
#line 803 "MatrixModule.cs"
        __syncthreads();
#line 804 "MatrixModule.cs"
        {
#line 804 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 804 "MatrixModule.cs"
                bool csharp2cuda_temp_258 = (output)->valid;
#line 804 "MatrixModule.cs"
                bool csharp2cuda_temp_259;
#line 804 "MatrixModule.cs"
                if (csharp2cuda_temp_258)
                {
#line 804 "MatrixModule.cs"
                    int csharp2cuda_temp_260 = (output)->count;
#line 804 "MatrixModule.cs"
                    csharp2cuda_temp_259 = ((flat) < (csharp2cuda_temp_260));
                }
                else
                {
#line 804 "MatrixModule.cs"
                    csharp2cuda_temp_259 = false;
                }
                if (!(csharp2cuda_temp_259))
                    break;
#line 805 "MatrixModule.cs"
                {
#line 806 "MatrixModule.cs"
                    int csharp2cuda_temp_261 = (second)->columns;
#line 806 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_261);
#line 807 "MatrixModule.cs"
                    int csharp2cuda_temp_262 = (second)->columns;
#line 807 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_262));
#line 808 "MatrixModule.cs"
                    float sum = 0.0f;
#line 809 "MatrixModule.cs"
                    {
#line 809 "MatrixModule.cs"
                        int inner = 0;
                        while (true)
                        {
#line 809 "MatrixModule.cs"
                            int csharp2cuda_temp_264 = (first)->columns;
                            if (!(((inner) < (csharp2cuda_temp_264))))
                                break;
#line 810 "MatrixModule.cs"
#line 810 "MatrixModule.cs"
                            float* csharp2cuda_temp_265 = &(sum);
#line 810 "MatrixModule.cs"
                            float csharp2cuda_temp_266 = *(csharp2cuda_temp_265);
#line 810 "MatrixModule.cs"
                            int csharp2cuda_temp_267 = (first)->columns;
#line 810 "MatrixModule.cs"
                            float csharp2cuda_temp_268 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_267), inner)];
#line 810 "MatrixModule.cs"
                            int csharp2cuda_temp_269 = (second)->columns;
#line 810 "MatrixModule.cs"
                            float csharp2cuda_temp_270 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_269), column)];
                            (*(csharp2cuda_temp_265) = __fadd_rn(csharp2cuda_temp_266, __fmul_rn(csharp2cuda_temp_268, csharp2cuda_temp_270)));
#line 809 "MatrixModule.cs"
                            int* csharp2cuda_temp_263 = &(inner);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_263));
                        }
                    }
#line 811 "MatrixModule.cs"
#line 811 "MatrixModule.cs"
                    float* csharp2cuda_temp_271 = &((result)[flat]);
                    (*(csharp2cuda_temp_271) = sum);
#line 812 "MatrixModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 812 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 804 "MatrixModule.cs"
                int* csharp2cuda_temp_256 = &(flat);
#line 804 "MatrixModule.cs"
                int csharp2cuda_temp_257 = *(csharp2cuda_temp_256);
                (*(csharp2cuda_temp_256) = csharp2cuda_i32_add(csharp2cuda_temp_257, blockDim.x));
            }
        }
#line 814 "MatrixModule.cs"
        return;
    }
#line 817 "MatrixModule.cs"
    if (((opcode) == (16)))
#line 818 "MatrixModule.cs"
    {
#line 819 "MatrixModule.cs"
#line 819 "MatrixModule.cs"
        int csharp2cuda_temp_272 = (first)->count;
#line 819 "MatrixModule.cs"
        int csharp2cuda_temp_273 = (second)->count;
#line 819 "MatrixModule.cs"
        bool csharp2cuda_temp_274 = mathblocks_matrix_shape(output, csharp2cuda_temp_272, csharp2cuda_temp_273);
        if ((!(csharp2cuda_temp_274)))
        {
#line 820 "MatrixModule.cs"
            return;
        }
#line 821 "MatrixModule.cs"
        __syncthreads();
#line 822 "MatrixModule.cs"
        {
#line 822 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 822 "MatrixModule.cs"
                bool csharp2cuda_temp_277 = (output)->valid;
#line 822 "MatrixModule.cs"
                bool csharp2cuda_temp_278;
#line 822 "MatrixModule.cs"
                if (csharp2cuda_temp_277)
                {
#line 822 "MatrixModule.cs"
                    int csharp2cuda_temp_279 = (output)->count;
#line 822 "MatrixModule.cs"
                    csharp2cuda_temp_278 = ((flat) < (csharp2cuda_temp_279));
                }
                else
                {
#line 822 "MatrixModule.cs"
                    csharp2cuda_temp_278 = false;
                }
                if (!(csharp2cuda_temp_278))
                    break;
#line 823 "MatrixModule.cs"
                {
#line 824 "MatrixModule.cs"
                    int csharp2cuda_temp_280 = (second)->count;
#line 824 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_280);
#line 825 "MatrixModule.cs"
                    int csharp2cuda_temp_281 = (second)->count;
#line 825 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_281));
#line 826 "MatrixModule.cs"
#line 826 "MatrixModule.cs"
                    float* csharp2cuda_temp_282 = &((result)[flat]);
#line 826 "MatrixModule.cs"
                    float csharp2cuda_temp_283 = (a)[row];
#line 826 "MatrixModule.cs"
                    float csharp2cuda_temp_284 = (b)[column];
                    (*(csharp2cuda_temp_282) = __fmul_rn(csharp2cuda_temp_283, csharp2cuda_temp_284));
#line 827 "MatrixModule.cs"
#line 827 "MatrixModule.cs"
                    float csharp2cuda_temp_285 = (result)[flat];
                    if ((!(isfinite(csharp2cuda_temp_285))))
                    {
#line 827 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 822 "MatrixModule.cs"
                int* csharp2cuda_temp_275 = &(flat);
#line 822 "MatrixModule.cs"
                int csharp2cuda_temp_276 = *(csharp2cuda_temp_275);
                (*(csharp2cuda_temp_275) = csharp2cuda_i32_add(csharp2cuda_temp_276, blockDim.x));
            }
        }
#line 829 "MatrixModule.cs"
        return;
    }
#line 832 "MatrixModule.cs"
    if (((opcode) == (17)))
#line 833 "MatrixModule.cs"
    {
#line 834 "MatrixModule.cs"
        int rows = 0;
#line 835 "MatrixModule.cs"
        int columns = 0;
#line 836 "MatrixModule.cs"
        float csharp2cuda_temp_286 = (second)->scalar_value;
#line 836 "MatrixModule.cs"
        int* csharp2cuda_temp_287 = &(rows);
#line 836 "MatrixModule.cs"
        bool valid_rows = mathblocks_nonnegative_integer(csharp2cuda_temp_286, csharp2cuda_temp_287);
#line 837 "MatrixModule.cs"
        float csharp2cuda_temp_288 = (third)->scalar_value;
#line 837 "MatrixModule.cs"
        int* csharp2cuda_temp_289 = &(columns);
#line 837 "MatrixModule.cs"
        bool valid_columns = mathblocks_nonnegative_integer(csharp2cuda_temp_288, csharp2cuda_temp_289);
#line 838 "MatrixModule.cs"
#line 838 "MatrixModule.cs"
        bool csharp2cuda_temp_290 = mathblocks_matrix_shape(output, rows, columns);
        if ((!(csharp2cuda_temp_290)))
        {
#line 839 "MatrixModule.cs"
            return;
        }
#line 840 "MatrixModule.cs"
        if (((thread) == (0)))
#line 841 "MatrixModule.cs"
        {
#line 842 "MatrixModule.cs"
#line 842 "MatrixModule.cs"
            bool csharp2cuda_temp_291;
#line 842 "MatrixModule.cs"
            if (!((!(valid_rows))))
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_291 = (!(valid_columns));
            }
            else
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_291 = true;
            }
#line 842 "MatrixModule.cs"
            bool csharp2cuda_temp_292;
#line 842 "MatrixModule.cs"
            if (!(csharp2cuda_temp_291))
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_292 = ((rows) <= (0));
            }
            else
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_292 = true;
            }
#line 842 "MatrixModule.cs"
            bool csharp2cuda_temp_293;
#line 842 "MatrixModule.cs"
            if (!(csharp2cuda_temp_292))
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_293 = ((columns) <= (0));
            }
            else
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_293 = true;
            }
#line 842 "MatrixModule.cs"
            bool csharp2cuda_temp_294;
#line 842 "MatrixModule.cs"
            if (!(csharp2cuda_temp_293))
            {
#line 843 "MatrixModule.cs"
                int csharp2cuda_temp_295 = (first)->count;
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_294 = ((csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)))) != (((long long)(csharp2cuda_temp_295))));
            }
            else
            {
#line 842 "MatrixModule.cs"
                csharp2cuda_temp_294 = true;
            }
            if (csharp2cuda_temp_294)
#line 844 "MatrixModule.cs"
            {
#line 845 "MatrixModule.cs"
#line 845 "MatrixModule.cs"
                int* csharp2cuda_temp_296 = &((output)->valid);
                (*(csharp2cuda_temp_296) = 0);
            }
        }
#line 848 "MatrixModule.cs"
        __syncthreads();
#line 849 "MatrixModule.cs"
        {
#line 849 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 849 "MatrixModule.cs"
                bool csharp2cuda_temp_299 = (output)->valid;
#line 849 "MatrixModule.cs"
                bool csharp2cuda_temp_300;
#line 849 "MatrixModule.cs"
                if (csharp2cuda_temp_299)
                {
#line 849 "MatrixModule.cs"
                    int csharp2cuda_temp_301 = (first)->count;
#line 849 "MatrixModule.cs"
                    csharp2cuda_temp_300 = ((index) < (csharp2cuda_temp_301));
                }
                else
                {
#line 849 "MatrixModule.cs"
                    csharp2cuda_temp_300 = false;
                }
                if (!(csharp2cuda_temp_300))
                    break;
#line 850 "MatrixModule.cs"
#line 850 "MatrixModule.cs"
                float* csharp2cuda_temp_302 = &((result)[index]);
#line 850 "MatrixModule.cs"
                float csharp2cuda_temp_303 = (a)[index];
                (*(csharp2cuda_temp_302) = csharp2cuda_temp_303);
#line 849 "MatrixModule.cs"
                int* csharp2cuda_temp_297 = &(index);
#line 849 "MatrixModule.cs"
                int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
                (*(csharp2cuda_temp_297) = csharp2cuda_i32_add(csharp2cuda_temp_298, blockDim.x));
            }
        }
#line 851 "MatrixModule.cs"
        return;
    }
#line 854 "MatrixModule.cs"
    if (((opcode) == (20)))
#line 855 "MatrixModule.cs"
    {
#line 856 "MatrixModule.cs"
#line 856 "MatrixModule.cs"
        int csharp2cuda_temp_304 = (first)->rows;
#line 856 "MatrixModule.cs"
        int csharp2cuda_temp_305 = (first)->columns;
#line 856 "MatrixModule.cs"
        bool csharp2cuda_temp_306 = mathblocks_matrix_shape(output, csharp2cuda_temp_304, csharp2cuda_temp_305);
        if ((!(csharp2cuda_temp_306)))
        {
#line 857 "MatrixModule.cs"
            return;
        }
#line 858 "MatrixModule.cs"
        __syncthreads();
#line 859 "MatrixModule.cs"
        {
#line 859 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 859 "MatrixModule.cs"
                bool csharp2cuda_temp_309 = (output)->valid;
#line 859 "MatrixModule.cs"
                bool csharp2cuda_temp_310;
#line 859 "MatrixModule.cs"
                if (csharp2cuda_temp_309)
                {
#line 859 "MatrixModule.cs"
                    int csharp2cuda_temp_311 = (first)->count;
#line 859 "MatrixModule.cs"
                    csharp2cuda_temp_310 = ((index) < (csharp2cuda_temp_311));
                }
                else
                {
#line 859 "MatrixModule.cs"
                    csharp2cuda_temp_310 = false;
                }
                if (!(csharp2cuda_temp_310))
                    break;
#line 860 "MatrixModule.cs"
                {
#line 861 "MatrixModule.cs"
#line 861 "MatrixModule.cs"
                    float* csharp2cuda_temp_312 = &((result)[index]);
#line 861 "MatrixModule.cs"
                    float csharp2cuda_temp_313 = (a)[index];
#line 861 "MatrixModule.cs"
                    float csharp2cuda_temp_314 = (second)->scalar_value;
                    (*(csharp2cuda_temp_312) = __fmul_rn(csharp2cuda_temp_313, csharp2cuda_temp_314));
#line 862 "MatrixModule.cs"
#line 862 "MatrixModule.cs"
                    float csharp2cuda_temp_315 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_315))))
                    {
#line 862 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 859 "MatrixModule.cs"
                int* csharp2cuda_temp_307 = &(index);
#line 859 "MatrixModule.cs"
                int csharp2cuda_temp_308 = *(csharp2cuda_temp_307);
                (*(csharp2cuda_temp_307) = csharp2cuda_i32_add(csharp2cuda_temp_308, blockDim.x));
            }
        }
#line 864 "MatrixModule.cs"
        return;
    }
#line 867 "MatrixModule.cs"
    if (((opcode) == (21)))
#line 868 "MatrixModule.cs"
    {
#line 869 "MatrixModule.cs"
#line 869 "MatrixModule.cs"
        int csharp2cuda_temp_316 = (first)->count;
#line 869 "MatrixModule.cs"
        bool csharp2cuda_temp_317 = mathblocks_matrix_shape(output, 2, csharp2cuda_temp_316);
        if ((!(csharp2cuda_temp_317)))
        {
#line 870 "MatrixModule.cs"
            return;
        }
#line 871 "MatrixModule.cs"
        if (((thread) == (0)))
#line 872 "MatrixModule.cs"
        {
#line 873 "MatrixModule.cs"
#line 873 "MatrixModule.cs"
            int csharp2cuda_temp_318 = (first)->count;
#line 873 "MatrixModule.cs"
            int csharp2cuda_temp_319 = (second)->count;
            if (((csharp2cuda_temp_318) != (csharp2cuda_temp_319)))
            {
#line 873 "MatrixModule.cs"
#line 873 "MatrixModule.cs"
                int* csharp2cuda_temp_320 = &((output)->valid);
                (*(csharp2cuda_temp_320) = 0);
            }
        }
#line 875 "MatrixModule.cs"
        __syncthreads();
#line 876 "MatrixModule.cs"
        {
#line 876 "MatrixModule.cs"
            int index = thread;
            while (true)
            {
#line 876 "MatrixModule.cs"
                bool csharp2cuda_temp_323 = (output)->valid;
#line 876 "MatrixModule.cs"
                bool csharp2cuda_temp_324;
#line 876 "MatrixModule.cs"
                if (csharp2cuda_temp_323)
                {
#line 876 "MatrixModule.cs"
                    int csharp2cuda_temp_325 = (first)->count;
#line 876 "MatrixModule.cs"
                    csharp2cuda_temp_324 = ((index) < (csharp2cuda_temp_325));
                }
                else
                {
#line 876 "MatrixModule.cs"
                    csharp2cuda_temp_324 = false;
                }
                if (!(csharp2cuda_temp_324))
                    break;
#line 877 "MatrixModule.cs"
                {
#line 878 "MatrixModule.cs"
#line 878 "MatrixModule.cs"
                    float* csharp2cuda_temp_326 = &((result)[index]);
#line 878 "MatrixModule.cs"
                    float csharp2cuda_temp_327 = (a)[index];
                    (*(csharp2cuda_temp_326) = csharp2cuda_temp_327);
#line 879 "MatrixModule.cs"
#line 879 "MatrixModule.cs"
                    int csharp2cuda_temp_328 = (first)->count;
#line 879 "MatrixModule.cs"
                    float* csharp2cuda_temp_329 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_328, index)]);
#line 879 "MatrixModule.cs"
                    float csharp2cuda_temp_330 = (b)[index];
                    (*(csharp2cuda_temp_329) = csharp2cuda_temp_330);
                }
#line 876 "MatrixModule.cs"
                int* csharp2cuda_temp_321 = &(index);
#line 876 "MatrixModule.cs"
                int csharp2cuda_temp_322 = *(csharp2cuda_temp_321);
                (*(csharp2cuda_temp_321) = csharp2cuda_i32_add(csharp2cuda_temp_322, blockDim.x));
            }
        }
#line 881 "MatrixModule.cs"
        return;
    }
#line 884 "MatrixModule.cs"
    if (((opcode) == (24)))
#line 885 "MatrixModule.cs"
    {
#line 886 "MatrixModule.cs"
        if (((thread) == (0)))
#line 887 "MatrixModule.cs"
        {
#line 888 "MatrixModule.cs"
#line 888 "MatrixModule.cs"
            int csharp2cuda_temp_331 = (first)->rows;
#line 888 "MatrixModule.cs"
            int csharp2cuda_temp_332 = (first)->columns;
            if (((csharp2cuda_temp_331) != (csharp2cuda_temp_332)))
#line 889 "MatrixModule.cs"
            {
#line 890 "MatrixModule.cs"
#line 890 "MatrixModule.cs"
                int* csharp2cuda_temp_333 = &((output)->valid);
                (*(csharp2cuda_temp_333) = 0);
#line 891 "MatrixModule.cs"
                return;
            }
#line 893 "MatrixModule.cs"
            float trace = 0.0f;
#line 894 "MatrixModule.cs"
            {
#line 894 "MatrixModule.cs"
                int index = 0;
                while (true)
                {
#line 894 "MatrixModule.cs"
                    int csharp2cuda_temp_335 = (first)->rows;
                    if (!(((index) < (csharp2cuda_temp_335))))
                        break;
#line 895 "MatrixModule.cs"
#line 895 "MatrixModule.cs"
                    float* csharp2cuda_temp_336 = &(trace);
#line 895 "MatrixModule.cs"
                    float csharp2cuda_temp_337 = *(csharp2cuda_temp_336);
#line 895 "MatrixModule.cs"
                    int csharp2cuda_temp_338 = (first)->columns;
#line 895 "MatrixModule.cs"
                    float csharp2cuda_temp_339 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_338), index)];
                    (*(csharp2cuda_temp_336) = __fadd_rn(csharp2cuda_temp_337, csharp2cuda_temp_339));
#line 894 "MatrixModule.cs"
                    int* csharp2cuda_temp_334 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_334));
                }
            }
#line 896 "MatrixModule.cs"
#line 896 "MatrixModule.cs"
            float* csharp2cuda_temp_340 = &((output)->scalar_value);
            (*(csharp2cuda_temp_340) = trace);
#line 897 "MatrixModule.cs"
            if ((!(isfinite(trace))))
            {
#line 897 "MatrixModule.cs"
#line 897 "MatrixModule.cs"
                int* csharp2cuda_temp_341 = &((output)->valid);
                (*(csharp2cuda_temp_341) = 0);
            }
        }
#line 899 "MatrixModule.cs"
        return;
    }
#line 902 "MatrixModule.cs"
    if (((opcode) == (25)))
#line 903 "MatrixModule.cs"
    {
#line 904 "MatrixModule.cs"
#line 904 "MatrixModule.cs"
        int csharp2cuda_temp_342 = (first)->columns;
#line 904 "MatrixModule.cs"
        int csharp2cuda_temp_343 = (first)->rows;
#line 904 "MatrixModule.cs"
        bool csharp2cuda_temp_344 = mathblocks_matrix_shape(output, csharp2cuda_temp_342, csharp2cuda_temp_343);
        if ((!(csharp2cuda_temp_344)))
        {
#line 905 "MatrixModule.cs"
            return;
        }
#line 906 "MatrixModule.cs"
        __syncthreads();
#line 907 "MatrixModule.cs"
        {
#line 907 "MatrixModule.cs"
            int flat = thread;
            while (true)
            {
#line 907 "MatrixModule.cs"
                bool csharp2cuda_temp_347 = (output)->valid;
#line 907 "MatrixModule.cs"
                bool csharp2cuda_temp_348;
#line 907 "MatrixModule.cs"
                if (csharp2cuda_temp_347)
                {
#line 907 "MatrixModule.cs"
                    int csharp2cuda_temp_349 = (output)->count;
#line 907 "MatrixModule.cs"
                    csharp2cuda_temp_348 = ((flat) < (csharp2cuda_temp_349));
                }
                else
                {
#line 907 "MatrixModule.cs"
                    csharp2cuda_temp_348 = false;
                }
                if (!(csharp2cuda_temp_348))
                    break;
#line 908 "MatrixModule.cs"
                {
#line 909 "MatrixModule.cs"
                    int csharp2cuda_temp_350 = (first)->rows;
#line 909 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_350);
#line 910 "MatrixModule.cs"
                    int csharp2cuda_temp_351 = (first)->rows;
#line 910 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_351));
#line 911 "MatrixModule.cs"
#line 911 "MatrixModule.cs"
                    float* csharp2cuda_temp_352 = &((result)[flat]);
#line 911 "MatrixModule.cs"
                    int csharp2cuda_temp_353 = (first)->columns;
#line 911 "MatrixModule.cs"
                    float csharp2cuda_temp_354 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_353), row)];
                    (*(csharp2cuda_temp_352) = csharp2cuda_temp_354);
                }
#line 907 "MatrixModule.cs"
                int* csharp2cuda_temp_345 = &(flat);
#line 907 "MatrixModule.cs"
                int csharp2cuda_temp_346 = *(csharp2cuda_temp_345);
                (*(csharp2cuda_temp_345) = csharp2cuda_i32_add(csharp2cuda_temp_346, blockDim.x));
            }
        }
#line 913 "MatrixModule.cs"
        return;
    }
#line 916 "MatrixModule.cs"
    if (((thread) != (0)))
    {
#line 917 "MatrixModule.cs"
        return;
    }
#line 919 "MatrixModule.cs"
    if (((opcode) == (26)))
#line 920 "MatrixModule.cs"
    {
#line 921 "MatrixModule.cs"
#line 921 "MatrixModule.cs"
        int csharp2cuda_temp_355 = (first)->rows;
#line 921 "MatrixModule.cs"
        int csharp2cuda_temp_356 = (first)->columns;
#line 921 "MatrixModule.cs"
        bool csharp2cuda_temp_357;
#line 921 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_355) != (csharp2cuda_temp_356))))
        {
#line 921 "MatrixModule.cs"
            csharp2cuda_temp_357 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 921 "MatrixModule.cs"
            csharp2cuda_temp_357 = true;
        }
        if (csharp2cuda_temp_357)
#line 922 "MatrixModule.cs"
        {
#line 923 "MatrixModule.cs"
#line 923 "MatrixModule.cs"
            int* csharp2cuda_temp_358 = &((output)->valid);
            (*(csharp2cuda_temp_358) = 0);
#line 924 "MatrixModule.cs"
            return;
        }
#line 926 "MatrixModule.cs"
#line 926 "MatrixModule.cs"
        float* csharp2cuda_temp_359 = &((output)->scalar_value);
#line 926 "MatrixModule.cs"
        int csharp2cuda_temp_360 = (first)->rows;
#line 926 "MatrixModule.cs"
        float csharp2cuda_temp_361 = mathblocks_matrix_determinant(a, csharp2cuda_temp_360, scratch);
        (*(csharp2cuda_temp_359) = csharp2cuda_temp_361);
#line 927 "MatrixModule.cs"
#line 927 "MatrixModule.cs"
        float csharp2cuda_temp_362 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_362))))
        {
#line 927 "MatrixModule.cs"
#line 927 "MatrixModule.cs"
            int* csharp2cuda_temp_363 = &((output)->valid);
            (*(csharp2cuda_temp_363) = 0);
        }
#line 928 "MatrixModule.cs"
        return;
    }
#line 931 "MatrixModule.cs"
    if (((opcode) == (27)))
#line 932 "MatrixModule.cs"
    {
#line 933 "MatrixModule.cs"
        int size = (first)->rows;
#line 934 "MatrixModule.cs"
        int count = (first)->count;
#line 935 "MatrixModule.cs"
#line 935 "MatrixModule.cs"
        int csharp2cuda_temp_364 = (first)->columns;
#line 935 "MatrixModule.cs"
        bool csharp2cuda_temp_365;
#line 935 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_364))))
        {
#line 935 "MatrixModule.cs"
            csharp2cuda_temp_365 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 935 "MatrixModule.cs"
            csharp2cuda_temp_365 = true;
        }
        if (csharp2cuda_temp_365)
#line 936 "MatrixModule.cs"
        {
#line 937 "MatrixModule.cs"
#line 937 "MatrixModule.cs"
            int* csharp2cuda_temp_366 = &((output)->valid);
            (*(csharp2cuda_temp_366) = 0);
#line 938 "MatrixModule.cs"
            return;
        }
#line 940 "MatrixModule.cs"
#line 940 "MatrixModule.cs"
        bool csharp2cuda_temp_367 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_367)))
        {
#line 941 "MatrixModule.cs"
            return;
        }
#line 942 "MatrixModule.cs"
        float norm = 0.0f;
#line 943 "MatrixModule.cs"
        {
#line 943 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 944 "MatrixModule.cs"
                {
#line 945 "MatrixModule.cs"
                    float row_sum = 0.0f;
#line 946 "MatrixModule.cs"
                    {
#line 946 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 947 "MatrixModule.cs"
#line 947 "MatrixModule.cs"
                            float* csharp2cuda_temp_370 = &(row_sum);
#line 947 "MatrixModule.cs"
                            float csharp2cuda_temp_371 = *(csharp2cuda_temp_370);
#line 947 "MatrixModule.cs"
                            float csharp2cuda_temp_372 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                            (*(csharp2cuda_temp_370) = __fadd_rn(csharp2cuda_temp_371, fabsf(csharp2cuda_temp_372)));
#line 946 "MatrixModule.cs"
                            int* csharp2cuda_temp_369 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_369));
                        }
                    }
#line 948 "MatrixModule.cs"
                    if (((row_sum) > (norm)))
                    {
#line 948 "MatrixModule.cs"
#line 948 "MatrixModule.cs"
                        float* csharp2cuda_temp_373 = &(norm);
                        (*(csharp2cuda_temp_373) = row_sum);
                    }
                }
#line 943 "MatrixModule.cs"
                int* csharp2cuda_temp_368 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_368));
            }
        }
#line 951 "MatrixModule.cs"
        if ((!(isfinite(norm))))
#line 952 "MatrixModule.cs"
        {
#line 953 "MatrixModule.cs"
#line 953 "MatrixModule.cs"
            int* csharp2cuda_temp_374 = &((output)->valid);
            (*(csharp2cuda_temp_374) = 0);
#line 954 "MatrixModule.cs"
            return;
        }
#line 958 "MatrixModule.cs"
        float trace = 0.0f;
#line 959 "MatrixModule.cs"
        {
#line 959 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 960 "MatrixModule.cs"
#line 960 "MatrixModule.cs"
                float* csharp2cuda_temp_376 = &(trace);
#line 960 "MatrixModule.cs"
                float csharp2cuda_temp_377 = *(csharp2cuda_temp_376);
#line 960 "MatrixModule.cs"
                float csharp2cuda_temp_378 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
                (*(csharp2cuda_temp_376) = __fadd_rn(csharp2cuda_temp_377, csharp2cuda_temp_378));
#line 959 "MatrixModule.cs"
                int* csharp2cuda_temp_375 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_375));
            }
        }
#line 961 "MatrixModule.cs"
#line 961 "MatrixModule.cs"
        float csharp2cuda_temp_379 = __fdiv_rn(trace, ((float)(size)));
        if (((csharp2cuda_temp_379) > (__fadd_rn(88.72284f, __fmul_rn(0.5f, __fmul_rn(mathblocks_binary_logarithm(((float)(size))), 0.6931472f))))))
#line 962 "MatrixModule.cs"
        {
#line 963 "MatrixModule.cs"
#line 963 "MatrixModule.cs"
            int* csharp2cuda_temp_380 = &((output)->valid);
            (*(csharp2cuda_temp_380) = 0);
#line 964 "MatrixModule.cs"
            return;
        }
#line 966 "MatrixModule.cs"
        int csharp2cuda_temp_381;
#line 966 "MatrixModule.cs"
        if (((norm) > (1.0f)))
        {
#line 966 "MatrixModule.cs"
            csharp2cuda_temp_381 = csharp2cuda_f64_to_i32(ceilf(mathblocks_binary_logarithm(norm)));
        }
        else
        {
#line 966 "MatrixModule.cs"
            csharp2cuda_temp_381 = 0;
        }
#line 966 "MatrixModule.cs"
        int scaling = csharp2cuda_temp_381;
#line 967 "MatrixModule.cs"
        if (((scaling) < (0)))
        {
#line 967 "MatrixModule.cs"
#line 967 "MatrixModule.cs"
            int* csharp2cuda_temp_382 = &(scaling);
            (*(csharp2cuda_temp_382) = 0);
        }
#line 968 "MatrixModule.cs"
        float scale = mathblocks_power(2.0f, ((float)(csharp2cuda_i32_neg(scaling))));
#line 969 "MatrixModule.cs"
        float* scaled = scratch;
#line 970 "MatrixModule.cs"
        float* term = csharp2cuda_pointer_add(scratch, count);
#line 971 "MatrixModule.cs"
        float* temporary = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(count, 2));
#line 972 "MatrixModule.cs"
        {
#line 972 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 973 "MatrixModule.cs"
                {
#line 974 "MatrixModule.cs"
#line 974 "MatrixModule.cs"
                    float* csharp2cuda_temp_384 = &((scaled)[index]);
#line 974 "MatrixModule.cs"
                    float csharp2cuda_temp_385 = (a)[index];
                    (*(csharp2cuda_temp_384) = __fmul_rn(csharp2cuda_temp_385, scale));
#line 975 "MatrixModule.cs"
#line 975 "MatrixModule.cs"
                    float* csharp2cuda_temp_386 = &((result)[index]);
                    (*(csharp2cuda_temp_386) = 0.0f);
#line 976 "MatrixModule.cs"
#line 976 "MatrixModule.cs"
                    float* csharp2cuda_temp_387 = &((term)[index]);
                    (*(csharp2cuda_temp_387) = 0.0f);
                }
#line 972 "MatrixModule.cs"
                int* csharp2cuda_temp_383 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_383));
            }
        }
#line 978 "MatrixModule.cs"
        {
#line 978 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 979 "MatrixModule.cs"
                {
#line 980 "MatrixModule.cs"
#line 980 "MatrixModule.cs"
                    float* csharp2cuda_temp_389 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_389) = 1.0f);
#line 981 "MatrixModule.cs"
#line 981 "MatrixModule.cs"
                    float* csharp2cuda_temp_390 = &((term)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                    (*(csharp2cuda_temp_390) = 1.0f);
                }
#line 978 "MatrixModule.cs"
                int* csharp2cuda_temp_388 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_388));
            }
        }
#line 983 "MatrixModule.cs"
        {
#line 983 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
                if (!(((order) <= (mathblocks_limit_matrix_exponential_taylor_terms()))))
                    break;
#line 984 "MatrixModule.cs"
                {
#line 985 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(term, scaled, size, temporary);
#line 986 "MatrixModule.cs"
                    float order_scale = __fdiv_rn(1.0f, ((float)(order)));
#line 987 "MatrixModule.cs"
                    {
#line 987 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 988 "MatrixModule.cs"
                            {
#line 989 "MatrixModule.cs"
#line 989 "MatrixModule.cs"
                                float* csharp2cuda_temp_393 = &((term)[index]);
#line 989 "MatrixModule.cs"
                                float csharp2cuda_temp_394 = (temporary)[index];
                                (*(csharp2cuda_temp_393) = __fmul_rn(csharp2cuda_temp_394, order_scale));
#line 990 "MatrixModule.cs"
#line 990 "MatrixModule.cs"
                                float* csharp2cuda_temp_395 = &((result)[index]);
#line 990 "MatrixModule.cs"
                                float csharp2cuda_temp_396 = *(csharp2cuda_temp_395);
#line 990 "MatrixModule.cs"
                                float csharp2cuda_temp_397 = (term)[index];
                                (*(csharp2cuda_temp_395) = __fadd_rn(csharp2cuda_temp_396, csharp2cuda_temp_397));
                            }
#line 987 "MatrixModule.cs"
                            int* csharp2cuda_temp_392 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_392));
                        }
                    }
                }
#line 983 "MatrixModule.cs"
                int* csharp2cuda_temp_391 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_391));
            }
        }
#line 993 "MatrixModule.cs"
        {
#line 993 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (scaling))))
                    break;
#line 994 "MatrixModule.cs"
                {
#line 995 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, result, size, temporary);
#line 996 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 993 "MatrixModule.cs"
                int* csharp2cuda_temp_398 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_398));
            }
        }
#line 998 "MatrixModule.cs"
        {
#line 998 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 999 "MatrixModule.cs"
#line 999 "MatrixModule.cs"
                float csharp2cuda_temp_400 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_400))))
                {
#line 999 "MatrixModule.cs"
#line 999 "MatrixModule.cs"
                    int* csharp2cuda_temp_401 = &((output)->valid);
                    (*(csharp2cuda_temp_401) = 0);
                }
#line 998 "MatrixModule.cs"
                int* csharp2cuda_temp_399 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_399));
            }
        }
#line 1000 "MatrixModule.cs"
        return;
    }
#line 1003 "MatrixModule.cs"
    if (((opcode) == (28)))
#line 1004 "MatrixModule.cs"
    {
#line 1005 "MatrixModule.cs"
        int exponent = 0;
#line 1006 "MatrixModule.cs"
#line 1006 "MatrixModule.cs"
        int csharp2cuda_temp_402 = (first)->rows;
#line 1006 "MatrixModule.cs"
        int csharp2cuda_temp_403 = (first)->columns;
#line 1006 "MatrixModule.cs"
        bool csharp2cuda_temp_404;
#line 1006 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_402) != (csharp2cuda_temp_403))))
        {
#line 1007 "MatrixModule.cs"
            float csharp2cuda_temp_405 = (second)->scalar_value;
#line 1007 "MatrixModule.cs"
            int* csharp2cuda_temp_406 = &(exponent);
#line 1007 "MatrixModule.cs"
            bool csharp2cuda_temp_407 = mathblocks_nonnegative_integer(csharp2cuda_temp_405, csharp2cuda_temp_406);
#line 1006 "MatrixModule.cs"
            csharp2cuda_temp_404 = (!(csharp2cuda_temp_407));
        }
        else
        {
#line 1006 "MatrixModule.cs"
            csharp2cuda_temp_404 = true;
        }
#line 1006 "MatrixModule.cs"
        bool csharp2cuda_temp_408;
#line 1006 "MatrixModule.cs"
        if (!(csharp2cuda_temp_404))
        {
#line 1006 "MatrixModule.cs"
            csharp2cuda_temp_408 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1006 "MatrixModule.cs"
            csharp2cuda_temp_408 = true;
        }
        if (csharp2cuda_temp_408)
#line 1009 "MatrixModule.cs"
        {
#line 1010 "MatrixModule.cs"
#line 1010 "MatrixModule.cs"
            int* csharp2cuda_temp_409 = &((output)->valid);
            (*(csharp2cuda_temp_409) = 0);
#line 1011 "MatrixModule.cs"
            return;
        }
#line 1013 "MatrixModule.cs"
        int size = (first)->rows;
#line 1014 "MatrixModule.cs"
        int count = (first)->count;
#line 1015 "MatrixModule.cs"
#line 1015 "MatrixModule.cs"
        bool csharp2cuda_temp_410 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_410)))
        {
#line 1016 "MatrixModule.cs"
            return;
        }
#line 1017 "MatrixModule.cs"
        float* power = scratch;
#line 1018 "MatrixModule.cs"
        float* temporary = csharp2cuda_pointer_add(scratch, count);
#line 1019 "MatrixModule.cs"
        mathblocks_matrix_copy(a, power, count);
#line 1020 "MatrixModule.cs"
        {
#line 1020 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 1021 "MatrixModule.cs"
#line 1021 "MatrixModule.cs"
                float* csharp2cuda_temp_412 = &((result)[index]);
                (*(csharp2cuda_temp_412) = 0.0f);
#line 1020 "MatrixModule.cs"
                int* csharp2cuda_temp_411 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_411));
            }
        }
#line 1022 "MatrixModule.cs"
        {
#line 1022 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1023 "MatrixModule.cs"
#line 1023 "MatrixModule.cs"
                float* csharp2cuda_temp_414 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
                (*(csharp2cuda_temp_414) = 1.0f);
#line 1022 "MatrixModule.cs"
                int* csharp2cuda_temp_413 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_413));
            }
        }
#line 1024 "MatrixModule.cs"
        while (true)
        {
            if (!(((exponent) > (0))))
                break;
#line 1025 "MatrixModule.cs"
            {
#line 1026 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(exponent, 1)) != (0)))
#line 1027 "MatrixModule.cs"
                {
#line 1028 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(result, power, size, temporary);
#line 1029 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
                }
#line 1031 "MatrixModule.cs"
#line 1031 "MatrixModule.cs"
                int* csharp2cuda_temp_415 = &(exponent);
#line 1031 "MatrixModule.cs"
                int csharp2cuda_temp_416 = *(csharp2cuda_temp_415);
                (*(csharp2cuda_temp_415) = csharp2cuda_i32_shr(csharp2cuda_temp_416, 1));
#line 1032 "MatrixModule.cs"
                if (((exponent) > (0)))
#line 1033 "MatrixModule.cs"
                {
#line 1034 "MatrixModule.cs"
                    mathblocks_matrix_multiply_square(power, power, size, temporary);
#line 1035 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, power, count);
                }
            }
        }
#line 1038 "MatrixModule.cs"
        {
#line 1038 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 1039 "MatrixModule.cs"
#line 1039 "MatrixModule.cs"
                float csharp2cuda_temp_418 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_418))))
                {
#line 1039 "MatrixModule.cs"
#line 1039 "MatrixModule.cs"
                    int* csharp2cuda_temp_419 = &((output)->valid);
                    (*(csharp2cuda_temp_419) = 0);
                }
#line 1038 "MatrixModule.cs"
                int* csharp2cuda_temp_417 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_417));
            }
        }
#line 1040 "MatrixModule.cs"
        return;
    }
#line 1043 "MatrixModule.cs"
    if (((opcode) == (29)))
#line 1044 "MatrixModule.cs"
    {
#line 1045 "MatrixModule.cs"
        int size = (first)->rows;
#line 1046 "MatrixModule.cs"
#line 1046 "MatrixModule.cs"
        int csharp2cuda_temp_420 = (first)->columns;
#line 1046 "MatrixModule.cs"
        bool csharp2cuda_temp_421;
#line 1046 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_420))))
        {
#line 1046 "MatrixModule.cs"
            csharp2cuda_temp_421 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1046 "MatrixModule.cs"
            csharp2cuda_temp_421 = true;
        }
        if (csharp2cuda_temp_421)
#line 1047 "MatrixModule.cs"
        {
#line 1048 "MatrixModule.cs"
#line 1048 "MatrixModule.cs"
            int* csharp2cuda_temp_422 = &((output)->valid);
            (*(csharp2cuda_temp_422) = 0);
#line 1049 "MatrixModule.cs"
            return;
        }
#line 1051 "MatrixModule.cs"
#line 1051 "MatrixModule.cs"
        bool csharp2cuda_temp_423 = mathblocks_matrix_shape(output, size, size);
        if ((!(csharp2cuda_temp_423)))
        {
#line 1052 "MatrixModule.cs"
            return;
        }
#line 1053 "MatrixModule.cs"
        float* augmented = scratch;
#line 1054 "MatrixModule.cs"
        float* solution = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, csharp2cuda_i32_add(size, 1)));
#line 1055 "MatrixModule.cs"
        {
#line 1055 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (size))))
                    break;
#line 1056 "MatrixModule.cs"
                {
#line 1057 "MatrixModule.cs"
#line 1057 "MatrixModule.cs"
                    bool csharp2cuda_temp_425 = mathblocks_matrix_try_solve_basis(a, size, column, augmented, solution);
                    if ((!(csharp2cuda_temp_425)))
#line 1058 "MatrixModule.cs"
                    {
#line 1059 "MatrixModule.cs"
#line 1059 "MatrixModule.cs"
                        int* csharp2cuda_temp_426 = &((output)->valid);
                        (*(csharp2cuda_temp_426) = 0);
#line 1060 "MatrixModule.cs"
                        return;
                    }
#line 1062 "MatrixModule.cs"
                    {
#line 1062 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1063 "MatrixModule.cs"
#line 1063 "MatrixModule.cs"
                            float* csharp2cuda_temp_428 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 1063 "MatrixModule.cs"
                            float csharp2cuda_temp_429 = (solution)[row];
                            (*(csharp2cuda_temp_428) = csharp2cuda_temp_429);
#line 1062 "MatrixModule.cs"
                            int* csharp2cuda_temp_427 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_427));
                        }
                    }
                }
#line 1055 "MatrixModule.cs"
                int* csharp2cuda_temp_424 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
            }
        }
#line 1065 "MatrixModule.cs"
        return;
    }
#line 1068 "MatrixModule.cs"
    if (((opcode) == (30)))
#line 1069 "MatrixModule.cs"
    {
#line 1071 "MatrixModule.cs"
#line 1071 "MatrixModule.cs"
        int csharp2cuda_temp_430 = (first)->rows;
#line 1071 "MatrixModule.cs"
        int csharp2cuda_temp_431 = (first)->columns;
#line 1071 "MatrixModule.cs"
        bool csharp2cuda_temp_432;
#line 1071 "MatrixModule.cs"
        if (((csharp2cuda_temp_430) == (csharp2cuda_temp_431)))
        {
#line 1071 "MatrixModule.cs"
            int csharp2cuda_temp_433 = (first)->rows;
#line 1071 "MatrixModule.cs"
            csharp2cuda_temp_432 = ((csharp2cuda_temp_433) > (0));
        }
        else
        {
#line 1071 "MatrixModule.cs"
            csharp2cuda_temp_432 = false;
        }
#line 1071 "MatrixModule.cs"
        bool csharp2cuda_temp_434;
#line 1071 "MatrixModule.cs"
        if (csharp2cuda_temp_432)
        {
#line 1071 "MatrixModule.cs"
            csharp2cuda_temp_434 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1071 "MatrixModule.cs"
            csharp2cuda_temp_434 = false;
        }
        if (csharp2cuda_temp_434)
#line 1072 "MatrixModule.cs"
        {
#line 1073 "MatrixModule.cs"
#line 1073 "MatrixModule.cs"
            int* csharp2cuda_temp_435 = &((output)->valid);
            (*(csharp2cuda_temp_435) = 0);
#line 1074 "MatrixModule.cs"
            return;
        }
#line 1076 "MatrixModule.cs"
#line 1076 "MatrixModule.cs"
        int* csharp2cuda_temp_436 = &((output)->boolean_value);
#line 1076 "MatrixModule.cs"
        int csharp2cuda_temp_437 = (first)->rows;
#line 1076 "MatrixModule.cs"
        int csharp2cuda_temp_438 = (first)->columns;
#line 1076 "MatrixModule.cs"
        bool csharp2cuda_temp_439;
#line 1076 "MatrixModule.cs"
        if (((csharp2cuda_temp_437) == (csharp2cuda_temp_438)))
        {
#line 1077 "MatrixModule.cs"
            int csharp2cuda_temp_440 = (first)->rows;
#line 1076 "MatrixModule.cs"
            csharp2cuda_temp_439 = mathblocks_matrix_is_positive_definite(a, csharp2cuda_temp_440, scratch);
        }
        else
        {
#line 1076 "MatrixModule.cs"
            csharp2cuda_temp_439 = false;
        }
        (*(csharp2cuda_temp_436) = csharp2cuda_temp_439);
#line 1078 "MatrixModule.cs"
        return;
    }
#line 1081 "MatrixModule.cs"
    if (((opcode) == (31)))
#line 1082 "MatrixModule.cs"
    {
#line 1083 "MatrixModule.cs"
#line 1083 "MatrixModule.cs"
        int* csharp2cuda_temp_441 = &((output)->boolean_value);
#line 1083 "MatrixModule.cs"
        int csharp2cuda_temp_442 = (first)->rows;
#line 1083 "MatrixModule.cs"
        int csharp2cuda_temp_443 = (first)->columns;
#line 1083 "MatrixModule.cs"
        int csharp2cuda_temp_444 = mathblocks_matrix_is_symmetric(a, csharp2cuda_temp_442, csharp2cuda_temp_443);
        (*(csharp2cuda_temp_441) = csharp2cuda_temp_444);
#line 1084 "MatrixModule.cs"
        return;
    }
#line 1087 "MatrixModule.cs"
    if (((opcode) == (32)))
#line 1088 "MatrixModule.cs"
    {
#line 1089 "MatrixModule.cs"
#line 1089 "MatrixModule.cs"
        int csharp2cuda_temp_445 = (first)->rows;
#line 1089 "MatrixModule.cs"
        bool csharp2cuda_temp_446;
#line 1089 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_445) > (mathblocks_limit_totally_nonnegative_size()))))
        {
#line 1089 "MatrixModule.cs"
            int csharp2cuda_temp_447 = (first)->columns;
#line 1089 "MatrixModule.cs"
            csharp2cuda_temp_446 = ((csharp2cuda_temp_447) > (mathblocks_limit_totally_nonnegative_size()));
        }
        else
        {
#line 1089 "MatrixModule.cs"
            csharp2cuda_temp_446 = true;
        }
#line 1089 "MatrixModule.cs"
        bool csharp2cuda_temp_448;
#line 1089 "MatrixModule.cs"
        if (!(csharp2cuda_temp_446))
        {
#line 1089 "MatrixModule.cs"
            csharp2cuda_temp_448 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1089 "MatrixModule.cs"
            csharp2cuda_temp_448 = true;
        }
        if (csharp2cuda_temp_448)
#line 1090 "MatrixModule.cs"
        {
#line 1091 "MatrixModule.cs"
#line 1091 "MatrixModule.cs"
            int* csharp2cuda_temp_449 = &((output)->valid);
            (*(csharp2cuda_temp_449) = 0);
#line 1092 "MatrixModule.cs"
            return;
        }
#line 1094 "MatrixModule.cs"
        float* submatrix = scratch;
#line 1095 "MatrixModule.cs"
        int csharp2cuda_temp_450 = (first)->count;
#line 1095 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_450);
#line 1096 "MatrixModule.cs"
#line 1096 "MatrixModule.cs"
        int* csharp2cuda_temp_451 = &((output)->boolean_value);
        (*(csharp2cuda_temp_451) = 1);
#line 1097 "MatrixModule.cs"
        {
#line 1097 "MatrixModule.cs"
            int order = 1;
            while (true)
            {
#line 1097 "MatrixModule.cs"
                bool csharp2cuda_temp_453 = (output)->boolean_value;
#line 1097 "MatrixModule.cs"
                bool csharp2cuda_temp_454;
#line 1097 "MatrixModule.cs"
                if (csharp2cuda_temp_453)
                {
#line 1098 "MatrixModule.cs"
                    int csharp2cuda_temp_455 = (first)->rows;
#line 1098 "MatrixModule.cs"
                    int csharp2cuda_temp_456 = (first)->columns;
#line 1098 "MatrixModule.cs"
                    int csharp2cuda_temp_457;
#line 1098 "MatrixModule.cs"
                    if (((csharp2cuda_temp_455) < (csharp2cuda_temp_456)))
                    {
#line 1098 "MatrixModule.cs"
                        csharp2cuda_temp_457 = (first)->rows;
                    }
                    else
                    {
#line 1098 "MatrixModule.cs"
                        csharp2cuda_temp_457 = (first)->columns;
                    }
#line 1097 "MatrixModule.cs"
                    csharp2cuda_temp_454 = ((order) <= (csharp2cuda_temp_457));
                }
                else
                {
#line 1097 "MatrixModule.cs"
                    csharp2cuda_temp_454 = false;
                }
                if (!(csharp2cuda_temp_454))
                    break;
#line 1099 "MatrixModule.cs"
                {
#line 1100 "MatrixModule.cs"
                    int csharp2cuda_temp_458 = (first)->rows;
#line 1100 "MatrixModule.cs"
                    int row_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_458);
#line 1101 "MatrixModule.cs"
                    int csharp2cuda_temp_459 = (first)->columns;
#line 1101 "MatrixModule.cs"
                    int column_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_459);
#line 1102 "MatrixModule.cs"
                    {
#line 1102 "MatrixModule.cs"
                        int row_mask = 1;
                        while (true)
                        {
#line 1102 "MatrixModule.cs"
                            bool csharp2cuda_temp_461 = (output)->boolean_value;
#line 1102 "MatrixModule.cs"
                            bool csharp2cuda_temp_462;
#line 1102 "MatrixModule.cs"
                            if (csharp2cuda_temp_461)
                            {
#line 1102 "MatrixModule.cs"
                                csharp2cuda_temp_462 = ((row_mask) < (row_limit));
                            }
                            else
                            {
#line 1102 "MatrixModule.cs"
                                csharp2cuda_temp_462 = false;
                            }
                            if (!(csharp2cuda_temp_462))
                                break;
#line 1103 "MatrixModule.cs"
                            {
#line 1104 "MatrixModule.cs"
                                if (((mathblocks_pop_count(row_mask)) != (order)))
                                {
#line 1105 "MatrixModule.cs"
                                    goto csharp2cuda_for_continue_42;
                                }
#line 1106 "MatrixModule.cs"
                                {
#line 1106 "MatrixModule.cs"
                                    int column_mask = 1;
                                    while (true)
                                    {
                                        if (!(((column_mask) < (column_limit))))
                                            break;
#line 1107 "MatrixModule.cs"
                                        {
#line 1108 "MatrixModule.cs"
                                            if (((mathblocks_pop_count(column_mask)) != (order)))
                                            {
#line 1109 "MatrixModule.cs"
                                                goto csharp2cuda_for_continue_41;
                                            }
#line 1110 "MatrixModule.cs"
#line 1112 "MatrixModule.cs"
                                            int csharp2cuda_temp_464 = (first)->columns;
                                            mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_464, row_mask, column_mask, order, submatrix);
#line 1117 "MatrixModule.cs"
#line 1117 "MatrixModule.cs"
                                            float csharp2cuda_temp_465 = mathblocks_matrix_determinant(submatrix, order, work);
                                            if (((csharp2cuda_temp_465) < (0.0f)))
#line 1118 "MatrixModule.cs"
                                            {
#line 1119 "MatrixModule.cs"
#line 1119 "MatrixModule.cs"
                                                int* csharp2cuda_temp_466 = &((output)->boolean_value);
                                                (*(csharp2cuda_temp_466) = 0);
#line 1120 "MatrixModule.cs"
                                                break;
                                            }
                                        }
                                        csharp2cuda_for_continue_41:
#line 1106 "MatrixModule.cs"
                                        int* csharp2cuda_temp_463 = &(column_mask);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_463));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_42:
#line 1102 "MatrixModule.cs"
                            int* csharp2cuda_temp_460 = &(row_mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_460));
                        }
                    }
                }
#line 1098 "MatrixModule.cs"
                int* csharp2cuda_temp_452 = &(order);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_452));
            }
        }
#line 1125 "MatrixModule.cs"
        return;
    }
#line 1128 "MatrixModule.cs"
#line 1128 "MatrixModule.cs"
    bool csharp2cuda_temp_467;
#line 1128 "MatrixModule.cs"
    if (!(((opcode) == (33))))
    {
#line 1128 "MatrixModule.cs"
        csharp2cuda_temp_467 = ((opcode) == (40));
    }
    else
    {
#line 1128 "MatrixModule.cs"
        csharp2cuda_temp_467 = true;
    }
#line 1128 "MatrixModule.cs"
    bool csharp2cuda_temp_468;
#line 1128 "MatrixModule.cs"
    if (!(csharp2cuda_temp_467))
    {
#line 1128 "MatrixModule.cs"
        csharp2cuda_temp_468 = ((opcode) == (43));
    }
    else
    {
#line 1128 "MatrixModule.cs"
        csharp2cuda_temp_468 = true;
    }
    if (csharp2cuda_temp_468)
#line 1129 "MatrixModule.cs"
    {
#line 1130 "MatrixModule.cs"
        int size = (first)->rows;
#line 1131 "MatrixModule.cs"
#line 1131 "MatrixModule.cs"
        int csharp2cuda_temp_469 = (first)->columns;
#line 1131 "MatrixModule.cs"
        bool csharp2cuda_temp_470;
#line 1131 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_469))))
        {
#line 1131 "MatrixModule.cs"
            csharp2cuda_temp_470 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1131 "MatrixModule.cs"
            csharp2cuda_temp_470 = true;
        }
        if (csharp2cuda_temp_470)
#line 1132 "MatrixModule.cs"
        {
#line 1133 "MatrixModule.cs"
#line 1133 "MatrixModule.cs"
            int* csharp2cuda_temp_471 = &((output)->valid);
            (*(csharp2cuda_temp_471) = 0);
#line 1134 "MatrixModule.cs"
            return;
        }
#line 1136 "MatrixModule.cs"
        float* csharp2cuda_temp_472;
#line 1136 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1136 "MatrixModule.cs"
            csharp2cuda_temp_472 = result;
        }
        else
        {
#line 1136 "MatrixModule.cs"
            int csharp2cuda_temp_473 = (first)->count;
#line 1136 "MatrixModule.cs"
            csharp2cuda_temp_472 = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_473);
        }
#line 1136 "MatrixModule.cs"
        float* eigenvalues = csharp2cuda_temp_472;
#line 1137 "MatrixModule.cs"
#line 1137 "MatrixModule.cs"
        bool csharp2cuda_temp_474;
#line 1137 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1137 "MatrixModule.cs"
            bool csharp2cuda_temp_475 = mathblocks_matrix_is_symmetric(a, size, size);
#line 1137 "MatrixModule.cs"
            csharp2cuda_temp_474 = (!(csharp2cuda_temp_475));
        }
        else
        {
#line 1137 "MatrixModule.cs"
            csharp2cuda_temp_474 = false;
        }
        if (csharp2cuda_temp_474)
#line 1138 "MatrixModule.cs"
        {
#line 1139 "MatrixModule.cs"
#line 1139 "MatrixModule.cs"
            int* csharp2cuda_temp_476 = &((output)->valid);
            (*(csharp2cuda_temp_476) = 0);
#line 1140 "MatrixModule.cs"
            return;
        }
#line 1142 "MatrixModule.cs"
#line 1142 "MatrixModule.cs"
        bool csharp2cuda_temp_477;
#line 1142 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1142 "MatrixModule.cs"
            bool csharp2cuda_temp_478 = mathblocks_set_vector_shape(output, size);
#line 1142 "MatrixModule.cs"
            csharp2cuda_temp_477 = (!(csharp2cuda_temp_478));
        }
        else
        {
#line 1142 "MatrixModule.cs"
            csharp2cuda_temp_477 = false;
        }
        if (csharp2cuda_temp_477)
        {
#line 1143 "MatrixModule.cs"
            return;
        }
#line 1144 "MatrixModule.cs"
        int csharp2cuda_temp_479 = (first)->count;
#line 1144 "MatrixModule.cs"
        int csharp2cuda_temp_480;
#line 1144 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
#line 1144 "MatrixModule.cs"
            csharp2cuda_temp_480 = 0;
        }
        else
        {
#line 1144 "MatrixModule.cs"
            csharp2cuda_temp_480 = size;
        }
#line 1144 "MatrixModule.cs"
        bool converged = mathblocks_matrix_symmetric_eigenvalues(a, size, scratch, eigenvalues, csharp2cuda_pointer_add(csharp2cuda_pointer_add(scratch, csharp2cuda_temp_479), csharp2cuda_temp_480));
#line 1145 "MatrixModule.cs"
        if ((!(converged)))
#line 1146 "MatrixModule.cs"
        {
#line 1147 "MatrixModule.cs"
            mathblocks_nonconvergence_record_matrix(opcode);
#line 1148 "MatrixModule.cs"
            if (((mathblocks_limit_jacobi_policy()) == (1)))
#line 1149 "MatrixModule.cs"
            {
#line 1150 "MatrixModule.cs"
#line 1150 "MatrixModule.cs"
                int* csharp2cuda_temp_481 = &((output)->valid);
                (*(csharp2cuda_temp_481) = 0);
#line 1151 "MatrixModule.cs"
                return;
            }
        }
#line 1154 "MatrixModule.cs"
        if (((opcode) == (33)))
        {
#line 1154 "MatrixModule.cs"
#line 1154 "MatrixModule.cs"
            float* csharp2cuda_temp_482 = &((output)->scalar_value);
#line 1154 "MatrixModule.cs"
            float csharp2cuda_temp_483 = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
            (*(csharp2cuda_temp_482) = csharp2cuda_temp_483);
        }
        else
        {
#line 1155 "MatrixModule.cs"
            if (((opcode) == (40)))
            {
#line 1155 "MatrixModule.cs"
#line 1155 "MatrixModule.cs"
                float* csharp2cuda_temp_484 = &((output)->scalar_value);
#line 1155 "MatrixModule.cs"
                float csharp2cuda_temp_485 = (eigenvalues)[0];
                (*(csharp2cuda_temp_484) = csharp2cuda_temp_485);
            }
        }
#line 1156 "MatrixModule.cs"
        {
#line 1156 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1157 "MatrixModule.cs"
#line 1157 "MatrixModule.cs"
                float csharp2cuda_temp_487 = (eigenvalues)[index];
                if ((!(isfinite(csharp2cuda_temp_487))))
                {
#line 1157 "MatrixModule.cs"
#line 1157 "MatrixModule.cs"
                    int* csharp2cuda_temp_488 = &((output)->valid);
                    (*(csharp2cuda_temp_488) = 0);
                }
#line 1156 "MatrixModule.cs"
                int* csharp2cuda_temp_486 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_486));
            }
        }
#line 1158 "MatrixModule.cs"
        return;
    }
#line 1161 "MatrixModule.cs"
    if (((opcode) == (34)))
#line 1162 "MatrixModule.cs"
    {
#line 1163 "MatrixModule.cs"
#line 1163 "MatrixModule.cs"
        int csharp2cuda_temp_489 = (first)->rows;
#line 1163 "MatrixModule.cs"
        int csharp2cuda_temp_490 = (first)->columns;
#line 1163 "MatrixModule.cs"
        bool csharp2cuda_temp_491;
#line 1163 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_489) > (csharp2cuda_temp_490))))
        {
#line 1163 "MatrixModule.cs"
            int csharp2cuda_temp_492 = (first)->columns;
#line 1163 "MatrixModule.cs"
            csharp2cuda_temp_491 = ((csharp2cuda_temp_492) > (mathblocks_limit_maximal_minor_columns()));
        }
        else
        {
#line 1163 "MatrixModule.cs"
            csharp2cuda_temp_491 = true;
        }
#line 1163 "MatrixModule.cs"
        bool csharp2cuda_temp_493;
#line 1163 "MatrixModule.cs"
        if (!(csharp2cuda_temp_491))
        {
#line 1163 "MatrixModule.cs"
            csharp2cuda_temp_493 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1163 "MatrixModule.cs"
            csharp2cuda_temp_493 = true;
        }
        if (csharp2cuda_temp_493)
#line 1164 "MatrixModule.cs"
        {
#line 1165 "MatrixModule.cs"
#line 1165 "MatrixModule.cs"
            int* csharp2cuda_temp_494 = &((output)->valid);
            (*(csharp2cuda_temp_494) = 0);
#line 1166 "MatrixModule.cs"
            return;
        }
#line 1168 "MatrixModule.cs"
        float* submatrix = scratch;
#line 1169 "MatrixModule.cs"
        int csharp2cuda_temp_495 = (first)->count;
#line 1169 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_495);
#line 1170 "MatrixModule.cs"
        int csharp2cuda_temp_496 = (first)->rows;
#line 1170 "MatrixModule.cs"
        int row_mask = csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_496), 1);
#line 1171 "MatrixModule.cs"
        int csharp2cuda_temp_497 = (first)->columns;
#line 1171 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_497);
#line 1172 "MatrixModule.cs"
        int output_index = 0;
#line 1175 "MatrixModule.cs"
        int reversed_mask = csharp2cuda_i32_sub(limit, 1);
#line 1176 "MatrixModule.cs"
        while (true)
        {
            if (!(((reversed_mask) >= (1))))
                break;
#line 1177 "MatrixModule.cs"
            {
#line 1178 "MatrixModule.cs"
#line 1178 "MatrixModule.cs"
                int csharp2cuda_temp_498 = (first)->rows;
                if (((mathblocks_pop_count(reversed_mask)) == (csharp2cuda_temp_498)))
#line 1179 "MatrixModule.cs"
                {
#line 1180 "MatrixModule.cs"
                    int column_mask = 0;
#line 1181 "MatrixModule.cs"
                    {
#line 1181 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1181 "MatrixModule.cs"
                            int csharp2cuda_temp_500 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_500))))
                                break;
#line 1182 "MatrixModule.cs"
                            {
#line 1183 "MatrixModule.cs"
                                if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(reversed_mask, column), 1)) != (0)))
                                {
#line 1184 "MatrixModule.cs"
#line 1184 "MatrixModule.cs"
                                    int* csharp2cuda_temp_501 = &(column_mask);
#line 1184 "MatrixModule.cs"
                                    int csharp2cuda_temp_502 = *(csharp2cuda_temp_501);
#line 1184 "MatrixModule.cs"
                                    int csharp2cuda_temp_503 = (first)->columns;
                                    (*(csharp2cuda_temp_501) = csharp2cuda_i32_add(csharp2cuda_temp_502, csharp2cuda_i32_shl(1, csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_503, 1), column))));
                                }
                            }
#line 1181 "MatrixModule.cs"
                            int* csharp2cuda_temp_499 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_499));
                        }
                    }
#line 1186 "MatrixModule.cs"
#line 1188 "MatrixModule.cs"
                    int csharp2cuda_temp_504 = (first)->columns;
#line 1191 "MatrixModule.cs"
                    int csharp2cuda_temp_505 = (first)->rows;
                    mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_504, row_mask, column_mask, csharp2cuda_temp_505, submatrix);
#line 1195 "MatrixModule.cs"
                    int csharp2cuda_temp_506 = (first)->rows;
#line 1193 "MatrixModule.cs"
                    float minor = mathblocks_matrix_determinant(submatrix, csharp2cuda_temp_506, work);
#line 1198 "MatrixModule.cs"
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(output_index)), ((long long)(1)))))
                    {
#line 1199 "MatrixModule.cs"
#line 1199 "MatrixModule.cs"
                        float* csharp2cuda_temp_507 = &((result)[output_index]);
                        (*(csharp2cuda_temp_507) = minor);
                    }
#line 1200 "MatrixModule.cs"
#line 1200 "MatrixModule.cs"
                    int* csharp2cuda_temp_508 = &(output_index);
#line 1200 "MatrixModule.cs"
                    int csharp2cuda_temp_509 = *(csharp2cuda_temp_508);
                    (*(csharp2cuda_temp_508) = csharp2cuda_i32_add(csharp2cuda_temp_509, 1));
                }
#line 1202 "MatrixModule.cs"
#line 1202 "MatrixModule.cs"
                int* csharp2cuda_temp_510 = &(reversed_mask);
#line 1202 "MatrixModule.cs"
                int csharp2cuda_temp_511 = *(csharp2cuda_temp_510);
                (*(csharp2cuda_temp_510) = csharp2cuda_i32_sub(csharp2cuda_temp_511, 1));
            }
        }
#line 1204 "MatrixModule.cs"
#line 1204 "MatrixModule.cs"
        bool csharp2cuda_temp_512 = mathblocks_set_vector_shape(output, output_index);
        if ((!(csharp2cuda_temp_512)))
        {
#line 1205 "MatrixModule.cs"
            return;
        }
#line 1206 "MatrixModule.cs"
        {
#line 1206 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (output_index))))
                    break;
#line 1207 "MatrixModule.cs"
#line 1207 "MatrixModule.cs"
                float csharp2cuda_temp_514 = (result)[index];
                if ((!(isfinite(csharp2cuda_temp_514))))
                {
#line 1207 "MatrixModule.cs"
#line 1207 "MatrixModule.cs"
                    int* csharp2cuda_temp_515 = &((output)->valid);
                    (*(csharp2cuda_temp_515) = 0);
                }
#line 1206 "MatrixModule.cs"
                int* csharp2cuda_temp_513 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_513));
            }
        }
#line 1208 "MatrixModule.cs"
        return;
    }
#line 1211 "MatrixModule.cs"
#line 1211 "MatrixModule.cs"
    bool csharp2cuda_temp_516;
#line 1211 "MatrixModule.cs"
    if (!(((opcode) == (35))))
    {
#line 1211 "MatrixModule.cs"
        csharp2cuda_temp_516 = ((opcode) == (36));
    }
    else
    {
#line 1211 "MatrixModule.cs"
        csharp2cuda_temp_516 = true;
    }
    if (csharp2cuda_temp_516)
#line 1212 "MatrixModule.cs"
    {
#line 1213 "MatrixModule.cs"
        int iterations = 0;
#line 1214 "MatrixModule.cs"
        int size = (first)->rows;
#line 1215 "MatrixModule.cs"
#line 1215 "MatrixModule.cs"
        int csharp2cuda_temp_517 = (first)->columns;
#line 1215 "MatrixModule.cs"
        bool csharp2cuda_temp_518;
#line 1215 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_517))))
        {
#line 1216 "MatrixModule.cs"
            float csharp2cuda_temp_519 = (second)->scalar_value;
#line 1216 "MatrixModule.cs"
            int* csharp2cuda_temp_520 = &(iterations);
#line 1216 "MatrixModule.cs"
            bool csharp2cuda_temp_521 = mathblocks_nonnegative_integer(csharp2cuda_temp_519, csharp2cuda_temp_520);
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_518 = (!(csharp2cuda_temp_521));
        }
        else
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_518 = true;
        }
#line 1215 "MatrixModule.cs"
        bool csharp2cuda_temp_522;
#line 1215 "MatrixModule.cs"
        if (!(csharp2cuda_temp_518))
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_522 = ((iterations) <= (0));
        }
        else
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_522 = true;
        }
#line 1215 "MatrixModule.cs"
        bool csharp2cuda_temp_523;
#line 1215 "MatrixModule.cs"
        if (!(csharp2cuda_temp_522))
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_523 = ((iterations) > (mathblocks_limit_iteration_count()));
        }
        else
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_523 = true;
        }
#line 1215 "MatrixModule.cs"
        bool csharp2cuda_temp_524;
#line 1215 "MatrixModule.cs"
        if (!(csharp2cuda_temp_523))
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_524 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1215 "MatrixModule.cs"
            csharp2cuda_temp_524 = true;
        }
        if (csharp2cuda_temp_524)
#line 1218 "MatrixModule.cs"
        {
#line 1219 "MatrixModule.cs"
#line 1219 "MatrixModule.cs"
            int* csharp2cuda_temp_525 = &((output)->valid);
            (*(csharp2cuda_temp_525) = 0);
#line 1220 "MatrixModule.cs"
            return;
        }
#line 1222 "MatrixModule.cs"
        {
#line 1222 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
#line 1222 "MatrixModule.cs"
                int csharp2cuda_temp_527 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_527))))
                    break;
#line 1223 "MatrixModule.cs"
#line 1223 "MatrixModule.cs"
                float csharp2cuda_temp_528 = (a)[index];
                if (((csharp2cuda_temp_528) < (0.0f)))
                {
#line 1223 "MatrixModule.cs"
#line 1223 "MatrixModule.cs"
                    int* csharp2cuda_temp_529 = &((output)->valid);
                    (*(csharp2cuda_temp_529) = 0);
                }
#line 1222 "MatrixModule.cs"
                int* csharp2cuda_temp_526 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_526));
            }
        }
#line 1224 "MatrixModule.cs"
#line 1224 "MatrixModule.cs"
        bool csharp2cuda_temp_530 = (output)->valid;
        if ((!(csharp2cuda_temp_530)))
        {
#line 1225 "MatrixModule.cs"
            return;
        }
#line 1226 "MatrixModule.cs"
#line 1226 "MatrixModule.cs"
        bool csharp2cuda_temp_531;
#line 1226 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1226 "MatrixModule.cs"
            bool csharp2cuda_temp_532 = mathblocks_set_vector_shape(output, size);
#line 1226 "MatrixModule.cs"
            csharp2cuda_temp_531 = (!(csharp2cuda_temp_532));
        }
        else
        {
#line 1226 "MatrixModule.cs"
            csharp2cuda_temp_531 = false;
        }
        if (csharp2cuda_temp_531)
        {
#line 1227 "MatrixModule.cs"
            return;
        }
#line 1228 "MatrixModule.cs"
        float* csharp2cuda_temp_533;
#line 1228 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1228 "MatrixModule.cs"
            csharp2cuda_temp_533 = result;
        }
        else
        {
#line 1228 "MatrixModule.cs"
            csharp2cuda_temp_533 = scratch;
        }
#line 1228 "MatrixModule.cs"
        float* vector = csharp2cuda_temp_533;
#line 1229 "MatrixModule.cs"
        float* csharp2cuda_temp_534;
#line 1229 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1229 "MatrixModule.cs"
            csharp2cuda_temp_534 = scratch;
        }
        else
        {
#line 1229 "MatrixModule.cs"
            csharp2cuda_temp_534 = csharp2cuda_pointer_add(scratch, size);
        }
#line 1229 "MatrixModule.cs"
        float* next = csharp2cuda_temp_534;
#line 1230 "MatrixModule.cs"
        float* csharp2cuda_temp_535;
#line 1230 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
#line 1230 "MatrixModule.cs"
            csharp2cuda_temp_535 = csharp2cuda_pointer_add(scratch, size);
        }
        else
        {
#line 1230 "MatrixModule.cs"
            csharp2cuda_temp_535 = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, 2));
        }
#line 1230 "MatrixModule.cs"
        float* products = csharp2cuda_temp_535;
#line 1231 "MatrixModule.cs"
        {
#line 1231 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1232 "MatrixModule.cs"
#line 1232 "MatrixModule.cs"
                float* csharp2cuda_temp_537 = &((vector)[index]);
#line 1232 "MatrixModule.cs"
                float csharp2cuda_temp_538 = __fdiv_rn(1.0f, ((float)(size)));
                (*(csharp2cuda_temp_537) = csharp2cuda_temp_538);
#line 1231 "MatrixModule.cs"
                int* csharp2cuda_temp_536 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_536));
            }
        }
#line 1233 "MatrixModule.cs"
        {
#line 1233 "MatrixModule.cs"
            int iteration = 0;
            while (true)
            {
                if (!(((iteration) < (iterations))))
                    break;
#line 1234 "MatrixModule.cs"
                {
#line 1235 "MatrixModule.cs"
                    {
#line 1235 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (size))))
                                break;
#line 1236 "MatrixModule.cs"
                            {
#line 1237 "MatrixModule.cs"
                                float sum = 0.0f;
#line 1238 "MatrixModule.cs"
                                {
#line 1238 "MatrixModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 1239 "MatrixModule.cs"
#line 1239 "MatrixModule.cs"
                                        float* csharp2cuda_temp_542 = &(sum);
#line 1239 "MatrixModule.cs"
                                        float csharp2cuda_temp_543 = *(csharp2cuda_temp_542);
#line 1239 "MatrixModule.cs"
                                        float csharp2cuda_temp_544 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1239 "MatrixModule.cs"
                                        float csharp2cuda_temp_545 = (vector)[column];
                                        (*(csharp2cuda_temp_542) = __fadd_rn(csharp2cuda_temp_543, __fmul_rn(csharp2cuda_temp_544, csharp2cuda_temp_545)));
#line 1238 "MatrixModule.cs"
                                        int* csharp2cuda_temp_541 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_541));
                                    }
                                }
#line 1240 "MatrixModule.cs"
#line 1240 "MatrixModule.cs"
                                float* csharp2cuda_temp_546 = &((next)[row]);
#line 1240 "MatrixModule.cs"
                                float csharp2cuda_temp_547 = (vector)[row];
                                (*(csharp2cuda_temp_546) = __fadd_rn(sum, csharp2cuda_temp_547));
                            }
#line 1235 "MatrixModule.cs"
                            int* csharp2cuda_temp_540 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_540));
                        }
                    }
#line 1242 "MatrixModule.cs"
                    float norm = mathblocks_compensated_sum(next, size);
#line 1243 "MatrixModule.cs"
                    {
#line 1243 "MatrixModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (size))))
                                break;
#line 1244 "MatrixModule.cs"
#line 1244 "MatrixModule.cs"
                            float* csharp2cuda_temp_549 = &((vector)[index]);
#line 1244 "MatrixModule.cs"
                            float csharp2cuda_temp_550 = (next)[index];
#line 1244 "MatrixModule.cs"
                            float csharp2cuda_temp_551 = __fdiv_rn(csharp2cuda_temp_550, norm);
                            (*(csharp2cuda_temp_549) = csharp2cuda_temp_551);
#line 1243 "MatrixModule.cs"
                            int* csharp2cuda_temp_548 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_548));
                        }
                    }
                }
#line 1233 "MatrixModule.cs"
                int* csharp2cuda_temp_539 = &(iteration);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_539));
            }
        }
#line 1246 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1247 "MatrixModule.cs"
        {
#line 1248 "MatrixModule.cs"
            {
#line 1248 "MatrixModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (size))))
                        break;
#line 1249 "MatrixModule.cs"
#line 1249 "MatrixModule.cs"
                    float csharp2cuda_temp_553 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_553))))
                    {
#line 1249 "MatrixModule.cs"
#line 1249 "MatrixModule.cs"
                        int* csharp2cuda_temp_554 = &((output)->valid);
                        (*(csharp2cuda_temp_554) = 0);
                    }
#line 1248 "MatrixModule.cs"
                    int* csharp2cuda_temp_552 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_552));
                }
            }
#line 1250 "MatrixModule.cs"
            return;
        }
#line 1252 "MatrixModule.cs"
        {
#line 1252 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1253 "MatrixModule.cs"
                {
#line 1254 "MatrixModule.cs"
                    float sum = 0.0f;
#line 1255 "MatrixModule.cs"
                    {
#line 1255 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1256 "MatrixModule.cs"
#line 1256 "MatrixModule.cs"
                            float* csharp2cuda_temp_557 = &(sum);
#line 1256 "MatrixModule.cs"
                            float csharp2cuda_temp_558 = *(csharp2cuda_temp_557);
#line 1256 "MatrixModule.cs"
                            float csharp2cuda_temp_559 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1256 "MatrixModule.cs"
                            float csharp2cuda_temp_560 = (vector)[column];
                            (*(csharp2cuda_temp_557) = __fadd_rn(csharp2cuda_temp_558, __fmul_rn(csharp2cuda_temp_559, csharp2cuda_temp_560)));
#line 1255 "MatrixModule.cs"
                            int* csharp2cuda_temp_556 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_556));
                        }
                    }
#line 1257 "MatrixModule.cs"
#line 1257 "MatrixModule.cs"
                    float* csharp2cuda_temp_561 = &((next)[row]);
                    (*(csharp2cuda_temp_561) = sum);
                }
#line 1252 "MatrixModule.cs"
                int* csharp2cuda_temp_555 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_555));
            }
        }
#line 1259 "MatrixModule.cs"
        {
#line 1259 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1260 "MatrixModule.cs"
#line 1260 "MatrixModule.cs"
                float* csharp2cuda_temp_563 = &((products)[index]);
#line 1260 "MatrixModule.cs"
                float csharp2cuda_temp_564 = (vector)[index];
#line 1260 "MatrixModule.cs"
                float csharp2cuda_temp_565 = (next)[index];
                (*(csharp2cuda_temp_563) = __fmul_rn(csharp2cuda_temp_564, csharp2cuda_temp_565));
#line 1259 "MatrixModule.cs"
                int* csharp2cuda_temp_562 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_562));
            }
        }
#line 1261 "MatrixModule.cs"
        float numerator = mathblocks_compensated_sum(products, size);
#line 1262 "MatrixModule.cs"
        {
#line 1262 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 1263 "MatrixModule.cs"
#line 1263 "MatrixModule.cs"
                float* csharp2cuda_temp_567 = &((products)[index]);
#line 1263 "MatrixModule.cs"
                float csharp2cuda_temp_568 = (vector)[index];
#line 1263 "MatrixModule.cs"
                float csharp2cuda_temp_569 = (vector)[index];
                (*(csharp2cuda_temp_567) = __fmul_rn(csharp2cuda_temp_568, csharp2cuda_temp_569));
#line 1262 "MatrixModule.cs"
                int* csharp2cuda_temp_566 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_566));
            }
        }
#line 1264 "MatrixModule.cs"
        float denominator = mathblocks_compensated_sum(products, size);
#line 1265 "MatrixModule.cs"
#line 1265 "MatrixModule.cs"
        float* csharp2cuda_temp_570 = &((output)->scalar_value);
#line 1265 "MatrixModule.cs"
        float csharp2cuda_temp_571 = __fdiv_rn(numerator, denominator);
        (*(csharp2cuda_temp_570) = csharp2cuda_temp_571);
#line 1266 "MatrixModule.cs"
#line 1266 "MatrixModule.cs"
        float csharp2cuda_temp_572 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_572))))
        {
#line 1266 "MatrixModule.cs"
#line 1266 "MatrixModule.cs"
            int* csharp2cuda_temp_573 = &((output)->valid);
            (*(csharp2cuda_temp_573) = 0);
        }
#line 1267 "MatrixModule.cs"
        return;
    }
#line 1270 "MatrixModule.cs"
    if (((opcode) == (37)))
#line 1271 "MatrixModule.cs"
    {
#line 1272 "MatrixModule.cs"
        int size = (first)->rows;
#line 1273 "MatrixModule.cs"
#line 1273 "MatrixModule.cs"
        int csharp2cuda_temp_574 = (first)->columns;
#line 1273 "MatrixModule.cs"
        bool csharp2cuda_temp_575;
#line 1273 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_574))))
        {
#line 1273 "MatrixModule.cs"
            csharp2cuda_temp_575 = ((size) > (mathblocks_limit_explicit_subset_size()));
        }
        else
        {
#line 1273 "MatrixModule.cs"
            csharp2cuda_temp_575 = true;
        }
#line 1273 "MatrixModule.cs"
        bool csharp2cuda_temp_576;
#line 1273 "MatrixModule.cs"
        if (!(csharp2cuda_temp_575))
        {
#line 1273 "MatrixModule.cs"
            csharp2cuda_temp_576 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1273 "MatrixModule.cs"
            csharp2cuda_temp_576 = true;
        }
        if (csharp2cuda_temp_576)
#line 1274 "MatrixModule.cs"
        {
#line 1275 "MatrixModule.cs"
#line 1275 "MatrixModule.cs"
            int* csharp2cuda_temp_577 = &((output)->valid);
            (*(csharp2cuda_temp_577) = 0);
#line 1276 "MatrixModule.cs"
            return;
        }
#line 1278 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, size);
#line 1279 "MatrixModule.cs"
#line 1279 "MatrixModule.cs"
        bool csharp2cuda_temp_578 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(limit, 1));
        if ((!(csharp2cuda_temp_578)))
        {
#line 1280 "MatrixModule.cs"
            return;
        }
#line 1281 "MatrixModule.cs"
        float* submatrix = scratch;
#line 1282 "MatrixModule.cs"
        int csharp2cuda_temp_579 = (first)->count;
#line 1282 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_579);
#line 1283 "MatrixModule.cs"
        {
#line 1283 "MatrixModule.cs"
            int mask = 1;
            while (true)
            {
                if (!(((mask) < (limit))))
                    break;
#line 1284 "MatrixModule.cs"
                {
#line 1285 "MatrixModule.cs"
                    int order = mathblocks_pop_count(mask);
#line 1286 "MatrixModule.cs"
                    mathblocks_matrix_submatrix_from_masks(a, size, mask, mask, order, submatrix);
#line 1293 "MatrixModule.cs"
#line 1293 "MatrixModule.cs"
                    float* csharp2cuda_temp_581 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
#line 1293 "MatrixModule.cs"
                    float csharp2cuda_temp_582 = mathblocks_matrix_determinant(submatrix, order, work);
                    (*(csharp2cuda_temp_581) = csharp2cuda_temp_582);
#line 1294 "MatrixModule.cs"
#line 1294 "MatrixModule.cs"
                    float csharp2cuda_temp_583 = (result)[csharp2cuda_i32_sub(mask, 1)];
                    if ((!(isfinite(csharp2cuda_temp_583))))
                    {
#line 1294 "MatrixModule.cs"
#line 1294 "MatrixModule.cs"
                        int* csharp2cuda_temp_584 = &((output)->valid);
                        (*(csharp2cuda_temp_584) = 0);
                    }
                }
#line 1283 "MatrixModule.cs"
                int* csharp2cuda_temp_580 = &(mask);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_580));
            }
        }
#line 1296 "MatrixModule.cs"
        return;
    }
#line 1299 "MatrixModule.cs"
    if (((opcode) == (38)))
#line 1300 "MatrixModule.cs"
    {
#line 1301 "MatrixModule.cs"
        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1302 "MatrixModule.cs"
        {
#line 1303 "MatrixModule.cs"
#line 1303 "MatrixModule.cs"
            int* csharp2cuda_temp_585 = &((output)->valid);
            (*(csharp2cuda_temp_585) = 0);
#line 1304 "MatrixModule.cs"
            return;
        }
#line 1306 "MatrixModule.cs"
#line 1306 "MatrixModule.cs"
        float* csharp2cuda_temp_586 = &((output)->scalar_value);
#line 1308 "MatrixModule.cs"
        int csharp2cuda_temp_587 = (first)->rows;
#line 1309 "MatrixModule.cs"
        int csharp2cuda_temp_588 = (first)->columns;
#line 1306 "MatrixModule.cs"
        int csharp2cuda_temp_589 = mathblocks_matrix_rank(a, csharp2cuda_temp_587, csharp2cuda_temp_588, scratch);
        (*(csharp2cuda_temp_586) = ((float)(csharp2cuda_temp_589)));
#line 1311 "MatrixModule.cs"
        return;
    }
#line 1314 "MatrixModule.cs"
    if (((opcode) == (39)))
#line 1315 "MatrixModule.cs"
    {
#line 1316 "MatrixModule.cs"
        int retained = 0;
#line 1317 "MatrixModule.cs"
        int size = (first)->rows;
#line 1318 "MatrixModule.cs"
#line 1318 "MatrixModule.cs"
        int csharp2cuda_temp_590 = (first)->columns;
#line 1318 "MatrixModule.cs"
        bool csharp2cuda_temp_591;
#line 1318 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_590))))
        {
#line 1319 "MatrixModule.cs"
            float csharp2cuda_temp_592 = (second)->scalar_value;
#line 1319 "MatrixModule.cs"
            int* csharp2cuda_temp_593 = &(retained);
#line 1319 "MatrixModule.cs"
            bool csharp2cuda_temp_594 = mathblocks_nonnegative_integer(csharp2cuda_temp_592, csharp2cuda_temp_593);
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_591 = (!(csharp2cuda_temp_594));
        }
        else
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_591 = true;
        }
#line 1318 "MatrixModule.cs"
        bool csharp2cuda_temp_595;
#line 1318 "MatrixModule.cs"
        if (!(csharp2cuda_temp_591))
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_595 = ((retained) <= (0));
        }
        else
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_595 = true;
        }
#line 1318 "MatrixModule.cs"
        bool csharp2cuda_temp_596;
#line 1318 "MatrixModule.cs"
        if (!(csharp2cuda_temp_595))
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_596 = ((retained) >= (size));
        }
        else
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_596 = true;
        }
#line 1318 "MatrixModule.cs"
        bool csharp2cuda_temp_597;
#line 1318 "MatrixModule.cs"
        if (!(csharp2cuda_temp_596))
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_597 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1318 "MatrixModule.cs"
            csharp2cuda_temp_597 = true;
        }
        if (csharp2cuda_temp_597)
#line 1321 "MatrixModule.cs"
        {
#line 1322 "MatrixModule.cs"
#line 1322 "MatrixModule.cs"
            int* csharp2cuda_temp_598 = &((output)->valid);
            (*(csharp2cuda_temp_598) = 0);
#line 1323 "MatrixModule.cs"
            return;
        }
#line 1325 "MatrixModule.cs"
        int eliminated = csharp2cuda_i32_sub(size, retained);
#line 1326 "MatrixModule.cs"
        float* leading = scratch;
#line 1327 "MatrixModule.cs"
        float* upper = csharp2cuda_pointer_add(leading, csharp2cuda_i32_mul(retained, retained));
#line 1328 "MatrixModule.cs"
        float* lower = csharp2cuda_pointer_add(upper, csharp2cuda_i32_mul(retained, eliminated));
#line 1329 "MatrixModule.cs"
        float* trailing = csharp2cuda_pointer_add(lower, csharp2cuda_i32_mul(eliminated, retained));
#line 1330 "MatrixModule.cs"
        float* inverse = csharp2cuda_pointer_add(trailing, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1331 "MatrixModule.cs"
        float* augmented = csharp2cuda_pointer_add(inverse, csharp2cuda_i32_mul(eliminated, eliminated));
#line 1332 "MatrixModule.cs"
        float* solution = csharp2cuda_pointer_add(augmented, csharp2cuda_i32_mul(eliminated, csharp2cuda_i32_add(eliminated, 1)));
#line 1333 "MatrixModule.cs"
        float* upper_inverse = csharp2cuda_pointer_add(solution, eliminated);
#line 1334 "MatrixModule.cs"
        float* product = csharp2cuda_pointer_add(upper_inverse, csharp2cuda_i32_mul(retained, eliminated));
#line 1335 "MatrixModule.cs"
        {
#line 1335 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1336 "MatrixModule.cs"
                {
#line 1337 "MatrixModule.cs"
                    {
#line 1337 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1338 "MatrixModule.cs"
                            {
#line 1339 "MatrixModule.cs"
                                float value = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1340 "MatrixModule.cs"
#line 1340 "MatrixModule.cs"
                                bool csharp2cuda_temp_601;
#line 1340 "MatrixModule.cs"
                                if (((row) < (retained)))
                                {
#line 1340 "MatrixModule.cs"
                                    csharp2cuda_temp_601 = ((column) < (retained));
                                }
                                else
                                {
#line 1340 "MatrixModule.cs"
                                    csharp2cuda_temp_601 = false;
                                }
                                if (csharp2cuda_temp_601)
                                {
#line 1341 "MatrixModule.cs"
#line 1341 "MatrixModule.cs"
                                    float* csharp2cuda_temp_602 = &((leading)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                    (*(csharp2cuda_temp_602) = value);
                                }
                                else
                                {
#line 1342 "MatrixModule.cs"
                                    if (((row) < (retained)))
                                    {
#line 1343 "MatrixModule.cs"
#line 1343 "MatrixModule.cs"
                                        float* csharp2cuda_temp_603 = &((upper)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column), retained)]);
                                        (*(csharp2cuda_temp_603) = value);
                                    }
                                    else
                                    {
#line 1344 "MatrixModule.cs"
                                        if (((column) < (retained)))
                                        {
#line 1345 "MatrixModule.cs"
#line 1345 "MatrixModule.cs"
                                            float* csharp2cuda_temp_604 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), retained), column)]);
                                            (*(csharp2cuda_temp_604) = value);
                                        }
                                        else
                                        {
#line 1347 "MatrixModule.cs"
#line 1347 "MatrixModule.cs"
                                            float* csharp2cuda_temp_605 = &((trailing)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), eliminated), column), retained)]);
                                            (*(csharp2cuda_temp_605) = value);
                                        }
                                    }
                                }
                            }
#line 1337 "MatrixModule.cs"
                            int* csharp2cuda_temp_600 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_600));
                        }
                    }
                }
#line 1335 "MatrixModule.cs"
                int* csharp2cuda_temp_599 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_599));
            }
        }
#line 1350 "MatrixModule.cs"
        {
#line 1350 "MatrixModule.cs"
            int column = 0;
            while (true)
            {
                if (!(((column) < (eliminated))))
                    break;
#line 1351 "MatrixModule.cs"
                {
#line 1352 "MatrixModule.cs"
#line 1352 "MatrixModule.cs"
                    bool csharp2cuda_temp_607 = mathblocks_matrix_try_solve_basis(trailing, eliminated, column, augmented, solution);
                    if ((!(csharp2cuda_temp_607)))
#line 1358 "MatrixModule.cs"
                    {
#line 1359 "MatrixModule.cs"
#line 1359 "MatrixModule.cs"
                        int* csharp2cuda_temp_608 = &((output)->valid);
                        (*(csharp2cuda_temp_608) = 0);
#line 1360 "MatrixModule.cs"
                        return;
                    }
#line 1362 "MatrixModule.cs"
                    {
#line 1362 "MatrixModule.cs"
                        int row = 0;
                        while (true)
                        {
                            if (!(((row) < (eliminated))))
                                break;
#line 1363 "MatrixModule.cs"
#line 1363 "MatrixModule.cs"
                            float* csharp2cuda_temp_610 = &((inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
#line 1363 "MatrixModule.cs"
                            float csharp2cuda_temp_611 = (solution)[row];
                            (*(csharp2cuda_temp_610) = csharp2cuda_temp_611);
#line 1362 "MatrixModule.cs"
                            int* csharp2cuda_temp_609 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_609));
                        }
                    }
                }
#line 1350 "MatrixModule.cs"
                int* csharp2cuda_temp_606 = &(column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_606));
            }
        }
#line 1365 "MatrixModule.cs"
        {
#line 1365 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1366 "MatrixModule.cs"
                {
#line 1367 "MatrixModule.cs"
                    {
#line 1367 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (eliminated))))
                                break;
#line 1368 "MatrixModule.cs"
                            {
#line 1369 "MatrixModule.cs"
                                float sum = 0.0f;
#line 1370 "MatrixModule.cs"
                                {
#line 1370 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1371 "MatrixModule.cs"
#line 1371 "MatrixModule.cs"
                                        float* csharp2cuda_temp_615 = &(sum);
#line 1371 "MatrixModule.cs"
                                        float csharp2cuda_temp_616 = *(csharp2cuda_temp_615);
#line 1371 "MatrixModule.cs"
                                        float csharp2cuda_temp_617 = (upper)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1372 "MatrixModule.cs"
                                        float csharp2cuda_temp_618 = (inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, eliminated), column)];
                                        (*(csharp2cuda_temp_615) = __fadd_rn(csharp2cuda_temp_616, __fmul_rn(csharp2cuda_temp_617, csharp2cuda_temp_618)));
#line 1370 "MatrixModule.cs"
                                        int* csharp2cuda_temp_614 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_614));
                                    }
                                }
#line 1373 "MatrixModule.cs"
#line 1373 "MatrixModule.cs"
                                float* csharp2cuda_temp_619 = &((upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
                                (*(csharp2cuda_temp_619) = sum);
                            }
#line 1367 "MatrixModule.cs"
                            int* csharp2cuda_temp_613 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_613));
                        }
                    }
                }
#line 1365 "MatrixModule.cs"
                int* csharp2cuda_temp_612 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_612));
            }
        }
#line 1376 "MatrixModule.cs"
        {
#line 1376 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (retained))))
                    break;
#line 1377 "MatrixModule.cs"
                {
#line 1378 "MatrixModule.cs"
                    {
#line 1378 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (retained))))
                                break;
#line 1379 "MatrixModule.cs"
                            {
#line 1380 "MatrixModule.cs"
                                float sum = 0.0f;
#line 1381 "MatrixModule.cs"
                                {
#line 1381 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
                                        if (!(((inner) < (eliminated))))
                                            break;
#line 1382 "MatrixModule.cs"
#line 1382 "MatrixModule.cs"
                                        float* csharp2cuda_temp_623 = &(sum);
#line 1382 "MatrixModule.cs"
                                        float csharp2cuda_temp_624 = *(csharp2cuda_temp_623);
#line 1382 "MatrixModule.cs"
                                        float csharp2cuda_temp_625 = (upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
#line 1383 "MatrixModule.cs"
                                        float csharp2cuda_temp_626 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, retained), column)];
                                        (*(csharp2cuda_temp_623) = __fadd_rn(csharp2cuda_temp_624, __fmul_rn(csharp2cuda_temp_625, csharp2cuda_temp_626)));
#line 1381 "MatrixModule.cs"
                                        int* csharp2cuda_temp_622 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_622));
                                    }
                                }
#line 1384 "MatrixModule.cs"
#line 1384 "MatrixModule.cs"
                                float* csharp2cuda_temp_627 = &((product)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
                                (*(csharp2cuda_temp_627) = sum);
                            }
#line 1378 "MatrixModule.cs"
                            int* csharp2cuda_temp_621 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_621));
                        }
                    }
                }
#line 1376 "MatrixModule.cs"
                int* csharp2cuda_temp_620 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_620));
            }
        }
#line 1387 "MatrixModule.cs"
#line 1387 "MatrixModule.cs"
        bool csharp2cuda_temp_628 = mathblocks_matrix_shape(output, retained, retained);
        if ((!(csharp2cuda_temp_628)))
        {
#line 1388 "MatrixModule.cs"
            return;
        }
#line 1389 "MatrixModule.cs"
        {
#line 1389 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (csharp2cuda_i32_mul(retained, retained)))))
                    break;
#line 1390 "MatrixModule.cs"
                {
#line 1391 "MatrixModule.cs"
#line 1391 "MatrixModule.cs"
                    float* csharp2cuda_temp_630 = &((result)[index]);
#line 1391 "MatrixModule.cs"
                    float csharp2cuda_temp_631 = (leading)[index];
#line 1391 "MatrixModule.cs"
                    float csharp2cuda_temp_632 = (product)[index];
                    (*(csharp2cuda_temp_630) = __fsub_rn(csharp2cuda_temp_631, csharp2cuda_temp_632));
#line 1392 "MatrixModule.cs"
#line 1392 "MatrixModule.cs"
                    float csharp2cuda_temp_633 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_633))))
                    {
#line 1392 "MatrixModule.cs"
#line 1392 "MatrixModule.cs"
                        int* csharp2cuda_temp_634 = &((output)->valid);
                        (*(csharp2cuda_temp_634) = 0);
                    }
                }
#line 1389 "MatrixModule.cs"
                int* csharp2cuda_temp_629 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_629));
            }
        }
#line 1394 "MatrixModule.cs"
        return;
    }
#line 1397 "MatrixModule.cs"
    if (((opcode) == (41)))
#line 1398 "MatrixModule.cs"
    {
#line 1399 "MatrixModule.cs"
        int size = (first)->rows;
#line 1400 "MatrixModule.cs"
#line 1400 "MatrixModule.cs"
        int csharp2cuda_temp_635 = (first)->columns;
#line 1400 "MatrixModule.cs"
        bool csharp2cuda_temp_636;
#line 1400 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_635))))
        {
#line 1400 "MatrixModule.cs"
            int csharp2cuda_temp_637 = (second)->count;
#line 1400 "MatrixModule.cs"
            csharp2cuda_temp_636 = ((csharp2cuda_temp_637) != (size));
        }
        else
        {
#line 1400 "MatrixModule.cs"
            csharp2cuda_temp_636 = true;
        }
#line 1400 "MatrixModule.cs"
        bool csharp2cuda_temp_638;
#line 1400 "MatrixModule.cs"
        if (!(csharp2cuda_temp_636))
        {
#line 1400 "MatrixModule.cs"
            csharp2cuda_temp_638 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1400 "MatrixModule.cs"
            csharp2cuda_temp_638 = true;
        }
        if (csharp2cuda_temp_638)
#line 1401 "MatrixModule.cs"
        {
#line 1402 "MatrixModule.cs"
#line 1402 "MatrixModule.cs"
            int* csharp2cuda_temp_639 = &((output)->valid);
            (*(csharp2cuda_temp_639) = 0);
#line 1403 "MatrixModule.cs"
            return;
        }
#line 1405 "MatrixModule.cs"
#line 1405 "MatrixModule.cs"
        bool csharp2cuda_temp_640 = mathblocks_set_vector_shape(output, size);
        if ((!(csharp2cuda_temp_640)))
        {
#line 1406 "MatrixModule.cs"
            return;
        }
#line 1407 "MatrixModule.cs"
#line 1407 "MatrixModule.cs"
        bool csharp2cuda_temp_641 = mathblocks_matrix_try_solve(a, b, size, scratch, result);
        if ((!(csharp2cuda_temp_641)))
        {
#line 1408 "MatrixModule.cs"
#line 1408 "MatrixModule.cs"
            int* csharp2cuda_temp_642 = &((output)->valid);
            (*(csharp2cuda_temp_642) = 0);
        }
#line 1409 "MatrixModule.cs"
        return;
    }
#line 1412 "MatrixModule.cs"
    if (((opcode) == (42)))
#line 1413 "MatrixModule.cs"
    {
#line 1414 "MatrixModule.cs"
        int iterations = 0;
#line 1415 "MatrixModule.cs"
#line 1415 "MatrixModule.cs"
        float csharp2cuda_temp_643 = (second)->scalar_value;
#line 1415 "MatrixModule.cs"
        int* csharp2cuda_temp_644 = &(iterations);
#line 1415 "MatrixModule.cs"
        bool csharp2cuda_temp_645 = mathblocks_nonnegative_integer(csharp2cuda_temp_643, csharp2cuda_temp_644);
#line 1415 "MatrixModule.cs"
        bool csharp2cuda_temp_646;
#line 1415 "MatrixModule.cs"
        if (!((!(csharp2cuda_temp_645))))
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_646 = ((iterations) <= (0));
        }
        else
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_646 = true;
        }
#line 1415 "MatrixModule.cs"
        bool csharp2cuda_temp_647;
#line 1415 "MatrixModule.cs"
        if (!(csharp2cuda_temp_646))
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_647 = ((iterations) > (mathblocks_limit_iteration_count()));
        }
        else
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_647 = true;
        }
#line 1415 "MatrixModule.cs"
        bool csharp2cuda_temp_648;
#line 1415 "MatrixModule.cs"
        if (!(csharp2cuda_temp_647))
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_648 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 1415 "MatrixModule.cs"
            csharp2cuda_temp_648 = true;
        }
        if (csharp2cuda_temp_648)
#line 1417 "MatrixModule.cs"
        {
#line 1418 "MatrixModule.cs"
#line 1418 "MatrixModule.cs"
            int* csharp2cuda_temp_649 = &((output)->valid);
            (*(csharp2cuda_temp_649) = 0);
#line 1419 "MatrixModule.cs"
            return;
        }
#line 1421 "MatrixModule.cs"
        int size = (first)->columns;
#line 1422 "MatrixModule.cs"
        float* gram = scratch;
#line 1423 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(gram, csharp2cuda_i32_mul(size, size));
#line 1424 "MatrixModule.cs"
        float* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(size, size));
#line 1425 "MatrixModule.cs"
        {
#line 1425 "MatrixModule.cs"
            int row = 0;
            while (true)
            {
                if (!(((row) < (size))))
                    break;
#line 1426 "MatrixModule.cs"
                {
#line 1427 "MatrixModule.cs"
                    {
#line 1427 "MatrixModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (size))))
                                break;
#line 1428 "MatrixModule.cs"
                            {
#line 1429 "MatrixModule.cs"
                                float sum = 0.0f;
#line 1430 "MatrixModule.cs"
                                {
#line 1430 "MatrixModule.cs"
                                    int inner = 0;
                                    while (true)
                                    {
#line 1430 "MatrixModule.cs"
                                        int csharp2cuda_temp_653 = (first)->rows;
                                        if (!(((inner) < (csharp2cuda_temp_653))))
                                            break;
#line 1431 "MatrixModule.cs"
#line 1431 "MatrixModule.cs"
                                        float* csharp2cuda_temp_654 = &(sum);
#line 1431 "MatrixModule.cs"
                                        float csharp2cuda_temp_655 = *(csharp2cuda_temp_654);
#line 1431 "MatrixModule.cs"
                                        int csharp2cuda_temp_656 = (first)->columns;
#line 1431 "MatrixModule.cs"
                                        float csharp2cuda_temp_657 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_656), row)];
#line 1432 "MatrixModule.cs"
                                        int csharp2cuda_temp_658 = (first)->columns;
#line 1432 "MatrixModule.cs"
                                        float csharp2cuda_temp_659 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_658), column)];
                                        (*(csharp2cuda_temp_654) = __fadd_rn(csharp2cuda_temp_655, __fmul_rn(csharp2cuda_temp_657, csharp2cuda_temp_659)));
#line 1430 "MatrixModule.cs"
                                        int* csharp2cuda_temp_652 = &(inner);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_652));
                                    }
                                }
#line 1434 "MatrixModule.cs"
                                if ((!(isfinite(sum))))
#line 1435 "MatrixModule.cs"
                                {
#line 1436 "MatrixModule.cs"
#line 1436 "MatrixModule.cs"
                                    int* csharp2cuda_temp_660 = &((output)->valid);
                                    (*(csharp2cuda_temp_660) = 0);
#line 1437 "MatrixModule.cs"
                                    return;
                                }
#line 1439 "MatrixModule.cs"
#line 1439 "MatrixModule.cs"
                                float* csharp2cuda_temp_661 = &((gram)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_661) = sum);
                            }
#line 1427 "MatrixModule.cs"
                            int* csharp2cuda_temp_651 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_651));
                        }
                    }
                }
#line 1425 "MatrixModule.cs"
                int* csharp2cuda_temp_650 = &(row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_650));
            }
        }
#line 1442 "MatrixModule.cs"
        bool converged = mathblocks_matrix_symmetric_eigenvalues(gram, size, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, size));
#line 1443 "MatrixModule.cs"
        if ((!(converged)))
#line 1444 "MatrixModule.cs"
        {
#line 1445 "MatrixModule.cs"
            mathblocks_nonconvergence_record_matrix(opcode);
#line 1446 "MatrixModule.cs"
            if (((mathblocks_limit_jacobi_policy()) == (1)))
#line 1447 "MatrixModule.cs"
            {
#line 1448 "MatrixModule.cs"
#line 1448 "MatrixModule.cs"
                int* csharp2cuda_temp_662 = &((output)->valid);
                (*(csharp2cuda_temp_662) = 0);
#line 1449 "MatrixModule.cs"
                return;
            }
        }
#line 1452 "MatrixModule.cs"
        float largest = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
#line 1454 "MatrixModule.cs"
#line 1454 "MatrixModule.cs"
        float* csharp2cuda_temp_663 = &(largest);
        (*(csharp2cuda_temp_663) = mathblocks_maximum(0.0f, largest));
#line 1455 "MatrixModule.cs"
#line 1455 "MatrixModule.cs"
        float* csharp2cuda_temp_664 = &((output)->scalar_value);
        (*(csharp2cuda_temp_664) = mathblocks_square_root(largest));
#line 1456 "MatrixModule.cs"
#line 1456 "MatrixModule.cs"
        float csharp2cuda_temp_665 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_665))))
        {
#line 1456 "MatrixModule.cs"
#line 1456 "MatrixModule.cs"
            int* csharp2cuda_temp_666 = &((output)->valid);
            (*(csharp2cuda_temp_666) = 0);
        }
    }
}

#line 280 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const float* values,
    int size,
    float* lower)
#line 285 "MatrixModule.cs"
{
#line 286 "MatrixModule.cs"
#line 286 "MatrixModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_matrix_is_symmetric(values, size, size);
    if ((!(csharp2cuda_temp_0)))
    {
#line 287 "MatrixModule.cs"
        return false;
    }
#line 288 "MatrixModule.cs"
    {
#line 288 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
                break;
#line 289 "MatrixModule.cs"
#line 289 "MatrixModule.cs"
            float* csharp2cuda_temp_2 = &((lower)[index]);
            (*(csharp2cuda_temp_2) = 0.0f);
#line 288 "MatrixModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 290 "MatrixModule.cs"
    {
#line 290 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 291 "MatrixModule.cs"
            {
#line 292 "MatrixModule.cs"
                {
#line 292 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) <= (row))))
                            break;
#line 293 "MatrixModule.cs"
                        {
#line 294 "MatrixModule.cs"
                            float sum = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 295 "MatrixModule.cs"
                            {
#line 295 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (column))))
                                        break;
#line 296 "MatrixModule.cs"
#line 296 "MatrixModule.cs"
                                    float* csharp2cuda_temp_6 = &(sum);
#line 296 "MatrixModule.cs"
                                    float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 296 "MatrixModule.cs"
                                    float csharp2cuda_temp_8 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 296 "MatrixModule.cs"
                                    float csharp2cuda_temp_9 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), inner)];
                                    (*(csharp2cuda_temp_6) = __fsub_rn(csharp2cuda_temp_7, __fmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 295 "MatrixModule.cs"
                                    int* csharp2cuda_temp_5 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
                                }
                            }
#line 297 "MatrixModule.cs"
                            if (((row) == (column)))
#line 298 "MatrixModule.cs"
                            {
#line 299 "MatrixModule.cs"
                                if (((sum) <= (0.0f)))
                                {
#line 300 "MatrixModule.cs"
                                    return false;
                                }
#line 301 "MatrixModule.cs"
#line 301 "MatrixModule.cs"
                                float* csharp2cuda_temp_10 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                                (*(csharp2cuda_temp_10) = mathblocks_square_root(sum));
                            }
                            else
#line 304 "MatrixModule.cs"
                            {
#line 305 "MatrixModule.cs"
#line 305 "MatrixModule.cs"
                                float* csharp2cuda_temp_11 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 305 "MatrixModule.cs"
                                float csharp2cuda_temp_12 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), column)];
#line 305 "MatrixModule.cs"
                                float csharp2cuda_temp_13 = __fdiv_rn(sum, csharp2cuda_temp_12);
                                (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
                            }
                        }
#line 292 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 290 "MatrixModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 309 "MatrixModule.cs"
    return true;
}

#line 268 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const float* values, int rows, int columns)
#line 270 "MatrixModule.cs"
{
#line 271 "MatrixModule.cs"
    if (((rows) != (columns)))
    {
#line 272 "MatrixModule.cs"
        return false;
    }
#line 273 "MatrixModule.cs"
    {
#line 273 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (rows))))
                break;
#line 274 "MatrixModule.cs"
            {
#line 274 "MatrixModule.cs"
                int column = csharp2cuda_i32_add(row, 1);
                while (true)
                {
                    if (!(((column) < (columns))))
                        break;
#line 275 "MatrixModule.cs"
#line 275 "MatrixModule.cs"
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 275 "MatrixModule.cs"
                    float csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, columns), row)];
                    if (((csharp2cuda_temp_2) != (csharp2cuda_temp_3)))
                    {
#line 276 "MatrixModule.cs"
                        return false;
                    }
#line 274 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 273 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 277 "MatrixModule.cs"
    return true;
}

#line 425 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const float* left,
    const float* right,
    int size,
    float* destination)
#line 431 "MatrixModule.cs"
{
#line 432 "MatrixModule.cs"
    {
#line 432 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 433 "MatrixModule.cs"
            {
#line 434 "MatrixModule.cs"
                {
#line 434 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 435 "MatrixModule.cs"
                        {
#line 436 "MatrixModule.cs"
                            float sum = 0.0f;
#line 437 "MatrixModule.cs"
                            {
#line 437 "MatrixModule.cs"
                                int inner = 0;
                                while (true)
                                {
                                    if (!(((inner) < (size))))
                                        break;
#line 438 "MatrixModule.cs"
#line 438 "MatrixModule.cs"
                                    float* csharp2cuda_temp_3 = &(sum);
#line 438 "MatrixModule.cs"
                                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 438 "MatrixModule.cs"
                                    float csharp2cuda_temp_5 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 438 "MatrixModule.cs"
                                    float csharp2cuda_temp_6 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, size), column)];
                                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(csharp2cuda_temp_5, csharp2cuda_temp_6)));
#line 437 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(inner);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
#line 439 "MatrixModule.cs"
#line 439 "MatrixModule.cs"
                            float* csharp2cuda_temp_7 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
                            (*(csharp2cuda_temp_7) = sum);
                        }
#line 434 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 432 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 391 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const float* source, int rows, int columns, float* work)
#line 393 "MatrixModule.cs"
{
#line 394 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(rows, columns));
#line 395 "MatrixModule.cs"
    int rank = 0;
#line 396 "MatrixModule.cs"
    int pivot_column = 0;
#line 397 "MatrixModule.cs"
    while (true)
    {
#line 397 "MatrixModule.cs"
        bool csharp2cuda_temp_0;
#line 397 "MatrixModule.cs"
        if (((rank) < (rows)))
        {
#line 397 "MatrixModule.cs"
            csharp2cuda_temp_0 = ((pivot_column) < (columns));
        }
        else
        {
#line 397 "MatrixModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 398 "MatrixModule.cs"
        {
#line 399 "MatrixModule.cs"
            int pivot_row = rank;
#line 400 "MatrixModule.cs"
            {
#line 400 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 401 "MatrixModule.cs"
#line 401 "MatrixModule.cs"
                    float csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 402 "MatrixModule.cs"
                    float csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
                    if (((fabsf(csharp2cuda_temp_2)) > (fabsf(csharp2cuda_temp_3))))
#line 403 "MatrixModule.cs"
                    {
#line 404 "MatrixModule.cs"
#line 404 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(pivot_row);
                        (*(csharp2cuda_temp_4) = row);
                    }
#line 400 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 406 "MatrixModule.cs"
#line 406 "MatrixModule.cs"
            float csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
            if (((csharp2cuda_temp_5) == (0.0f)))
#line 407 "MatrixModule.cs"
            {
#line 408 "MatrixModule.cs"
#line 408 "MatrixModule.cs"
                int* csharp2cuda_temp_6 = &(pivot_column);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 409 "MatrixModule.cs"
                continue;
            }
#line 411 "MatrixModule.cs"
            mathblocks_matrix_swap_rows(work, columns, rank, pivot_row);
#line 412 "MatrixModule.cs"
            float pivot = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), pivot_column)];
#line 413 "MatrixModule.cs"
            {
#line 413 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
                while (true)
                {
                    if (!(((row) < (rows))))
                        break;
#line 414 "MatrixModule.cs"
                    {
#line 415 "MatrixModule.cs"
                        float csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 415 "MatrixModule.cs"
                        float scale = __fdiv_rn(csharp2cuda_temp_8, pivot);
#line 416 "MatrixModule.cs"
                        {
#line 416 "MatrixModule.cs"
                            int column = pivot_column;
                            while (true)
                            {
                                if (!(((column) < (columns))))
                                    break;
#line 417 "MatrixModule.cs"
#line 417 "MatrixModule.cs"
                                float* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 417 "MatrixModule.cs"
                                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 417 "MatrixModule.cs"
                                float csharp2cuda_temp_12 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), column)];
                                (*(csharp2cuda_temp_10) = __fsub_rn(csharp2cuda_temp_11, __fmul_rn(scale, csharp2cuda_temp_12)));
#line 416 "MatrixModule.cs"
                                int* csharp2cuda_temp_9 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                            }
                        }
                    }
#line 413 "MatrixModule.cs"
                    int* csharp2cuda_temp_7 = &(row);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                }
            }
#line 419 "MatrixModule.cs"
#line 419 "MatrixModule.cs"
            int* csharp2cuda_temp_13 = &(rank);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 420 "MatrixModule.cs"
#line 420 "MatrixModule.cs"
            int* csharp2cuda_temp_14 = &(pivot_column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 422 "MatrixModule.cs"
    return rank;
}

#line 87 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns)
#line 89 "MatrixModule.cs"
{
#line 90 "MatrixModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 91 "MatrixModule.cs"
    bool csharp2cuda_temp_0;
#line 91 "MatrixModule.cs"
    if (((rows) > (0)))
    {
#line 91 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((columns) > (0));
    }
    else
    {
#line 91 "MatrixModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 91 "MatrixModule.cs"
    bool csharp2cuda_temp_1;
#line 91 "MatrixModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 91 "MatrixModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 91 "MatrixModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 91 "MatrixModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 92 "MatrixModule.cs"
    if (((threadIdx.x) == (0)))
#line 93 "MatrixModule.cs"
    {
#line 94 "MatrixModule.cs"
#line 94 "MatrixModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 95 "MatrixModule.cs"
#line 95 "MatrixModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 96 "MatrixModule.cs"
#line 96 "MatrixModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 96 "MatrixModule.cs"
        int csharp2cuda_temp_5;
#line 96 "MatrixModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 96 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 96 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 97 "MatrixModule.cs"
        if ((!(fits)))
        {
#line 98 "MatrixModule.cs"
#line 98 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 100 "MatrixModule.cs"
    return fits;
}

#line 456 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const float* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    float* destination)
#line 464 "MatrixModule.cs"
{
#line 465 "MatrixModule.cs"
    int output_row = 0;
#line 466 "MatrixModule.cs"
    {
#line 466 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (31))))
                break;
#line 467 "MatrixModule.cs"
            {
#line 468 "MatrixModule.cs"
                if (((csharp2cuda_i32_and(row_mask, csharp2cuda_i32_shl(1, row))) == (0)))
                {
#line 469 "MatrixModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 470 "MatrixModule.cs"
                int output_column = 0;
#line 471 "MatrixModule.cs"
                {
#line 471 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (31))))
                            break;
#line 472 "MatrixModule.cs"
                        {
#line 473 "MatrixModule.cs"
                            if (((csharp2cuda_i32_and(column_mask, csharp2cuda_i32_shl(1, column))) == (0)))
                            {
#line 474 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 475 "MatrixModule.cs"
#line 475 "MatrixModule.cs"
                            float* csharp2cuda_temp_2 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(output_row, order), output_column)]);
#line 476 "MatrixModule.cs"
                            float csharp2cuda_temp_3 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, source_columns), column)];
                            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 477 "MatrixModule.cs"
#line 477 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(output_column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                        }
                        csharp2cuda_for_continue_0:
#line 471 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 479 "MatrixModule.cs"
#line 479 "MatrixModule.cs"
                int* csharp2cuda_temp_5 = &(output_row);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
            csharp2cuda_for_continue_1:
#line 466 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 118 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    float* values,
    int columns,
    int left,
    int right)
#line 124 "MatrixModule.cs"
{
#line 125 "MatrixModule.cs"
    if (((left) == (right)))
    {
#line 126 "MatrixModule.cs"
        return;
    }
#line 127 "MatrixModule.cs"
    {
#line 127 "MatrixModule.cs"
        int column = 0;
        while (true)
        {
            if (!(((column) < (columns))))
                break;
#line 128 "MatrixModule.cs"
            {
#line 129 "MatrixModule.cs"
                float temporary = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)];
#line 130 "MatrixModule.cs"
#line 130 "MatrixModule.cs"
                float* csharp2cuda_temp_1 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)]);
#line 130 "MatrixModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 131 "MatrixModule.cs"
#line 131 "MatrixModule.cs"
                float* csharp2cuda_temp_3 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)]);
                (*(csharp2cuda_temp_3) = temporary);
            }
#line 127 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(column);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 315 "MatrixModule.cs"
__device__ bool mathblocks_matrix_symmetric_eigenvalues(
    const float* source,
    int size,
    float* work,
    float* eigenvalues,
    float* buffer)
#line 322 "MatrixModule.cs"
{
#line 323 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
#line 324 "MatrixModule.cs"
    long long budget = mathblocks_limit_jacobi_rotation_budget(size);
#line 325 "MatrixModule.cs"
    bool converged = false;
#line 328 "MatrixModule.cs"
    {
#line 328 "MatrixModule.cs"
        long long iteration = ((long long)(0));
        while (true)
        {
            if (!(((iteration) <= (budget))))
                break;
#line 329 "MatrixModule.cs"
            {
#line 330 "MatrixModule.cs"
                int pivot_row = 0;
#line 331 "MatrixModule.cs"
                int pivot_column = 0;
#line 332 "MatrixModule.cs"
                float largest = 0.0f;
#line 333 "MatrixModule.cs"
                {
#line 333 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 334 "MatrixModule.cs"
                        {
#line 335 "MatrixModule.cs"
                            {
#line 335 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(row, 1);
                                while (true)
                                {
                                    if (!(((column) < (size))))
                                        break;
#line 336 "MatrixModule.cs"
                                    {
#line 337 "MatrixModule.cs"
                                        float csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 337 "MatrixModule.cs"
                                        float magnitude = fabsf(csharp2cuda_temp_3);
#line 338 "MatrixModule.cs"
                                        if (((magnitude) <= (largest)))
                                        {
#line 339 "MatrixModule.cs"
                                            goto csharp2cuda_for_continue_0;
                                        }
#line 340 "MatrixModule.cs"
#line 340 "MatrixModule.cs"
                                        float* csharp2cuda_temp_4 = &(largest);
                                        (*(csharp2cuda_temp_4) = magnitude);
#line 341 "MatrixModule.cs"
#line 341 "MatrixModule.cs"
                                        int* csharp2cuda_temp_5 = &(pivot_row);
                                        (*(csharp2cuda_temp_5) = row);
#line 342 "MatrixModule.cs"
#line 342 "MatrixModule.cs"
                                        int* csharp2cuda_temp_6 = &(pivot_column);
                                        (*(csharp2cuda_temp_6) = column);
                                    }
                                    csharp2cuda_for_continue_0:
#line 335 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                                }
                            }
                        }
#line 333 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 345 "MatrixModule.cs"
                if (((largest) == (0.0f)))
#line 346 "MatrixModule.cs"
                {
#line 347 "MatrixModule.cs"
#line 347 "MatrixModule.cs"
                    bool* csharp2cuda_temp_7 = &(converged);
                    (*(csharp2cuda_temp_7) = true);
#line 348 "MatrixModule.cs"
                    break;
                }
#line 350 "MatrixModule.cs"
                if (((iteration) >= (budget)))
                {
#line 351 "MatrixModule.cs"
                    break;
                }
#line 353 "MatrixModule.cs"
                float csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 354 "MatrixModule.cs"
                float csharp2cuda_temp_9 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 355 "MatrixModule.cs"
                float csharp2cuda_temp_10 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 352 "MatrixModule.cs"
                float angle = __fmul_rn(0.5f, mathblocks_arc_tangent_2(__fmul_rn(2.0f, csharp2cuda_temp_8), __fsub_rn(csharp2cuda_temp_9, csharp2cuda_temp_10)));
#line 356 "MatrixModule.cs"
                float cosine = mathblocks_cosine(angle);
#line 357 "MatrixModule.cs"
                float sine = mathblocks_sine(angle);
#line 358 "MatrixModule.cs"
                float aa = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 359 "MatrixModule.cs"
                float bb = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
#line 360 "MatrixModule.cs"
                float ab = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
#line 361 "MatrixModule.cs"
#line 361 "MatrixModule.cs"
                float* csharp2cuda_temp_11 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)]);
                (*(csharp2cuda_temp_11) = __fadd_rn(__fsub_rn(__fmul_rn(__fmul_rn(cosine, cosine), aa), __fmul_rn(__fmul_rn(__fmul_rn(2.0f, sine), cosine), ab)), __fmul_rn(__fmul_rn(sine, sine), bb)));
#line 363 "MatrixModule.cs"
#line 363 "MatrixModule.cs"
                float* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)]);
                (*(csharp2cuda_temp_12) = __fadd_rn(__fadd_rn(__fmul_rn(__fmul_rn(sine, sine), aa), __fmul_rn(__fmul_rn(__fmul_rn(2.0f, sine), cosine), ab)), __fmul_rn(__fmul_rn(cosine, cosine), bb)));
#line 365 "MatrixModule.cs"
#line 365 "MatrixModule.cs"
                float* csharp2cuda_temp_13 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)]);
                (*(csharp2cuda_temp_13) = 0.0f);
#line 366 "MatrixModule.cs"
#line 366 "MatrixModule.cs"
                float* csharp2cuda_temp_14 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_row)]);
                (*(csharp2cuda_temp_14) = 0.0f);
#line 367 "MatrixModule.cs"
                {
#line 367 "MatrixModule.cs"
                    int other = 0;
                    while (true)
                    {
                        if (!(((other) < (size))))
                            break;
#line 368 "MatrixModule.cs"
                        {
#line 369 "MatrixModule.cs"
#line 369 "MatrixModule.cs"
                            bool csharp2cuda_temp_16;
#line 369 "MatrixModule.cs"
                            if (!(((other) == (pivot_row))))
                            {
#line 369 "MatrixModule.cs"
                                csharp2cuda_temp_16 = ((other) == (pivot_column));
                            }
                            else
                            {
#line 369 "MatrixModule.cs"
                                csharp2cuda_temp_16 = true;
                            }
                            if (csharp2cuda_temp_16)
                            {
#line 370 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_2;
                            }
#line 371 "MatrixModule.cs"
                            float first = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)];
#line 372 "MatrixModule.cs"
                            float second = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)];
#line 373 "MatrixModule.cs"
                            float first_value = __fsub_rn(__fmul_rn(cosine, first), __fmul_rn(sine, second));
#line 374 "MatrixModule.cs"
                            float second_value = __fadd_rn(__fmul_rn(sine, first), __fmul_rn(cosine, second));
#line 375 "MatrixModule.cs"
#line 375 "MatrixModule.cs"
                            float* csharp2cuda_temp_17 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)]);
                            (*(csharp2cuda_temp_17) = first_value);
#line 376 "MatrixModule.cs"
#line 376 "MatrixModule.cs"
                            float* csharp2cuda_temp_18 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), other)]);
                            (*(csharp2cuda_temp_18) = first_value);
#line 377 "MatrixModule.cs"
#line 377 "MatrixModule.cs"
                            float* csharp2cuda_temp_19 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)]);
                            (*(csharp2cuda_temp_19) = second_value);
#line 378 "MatrixModule.cs"
#line 378 "MatrixModule.cs"
                            float* csharp2cuda_temp_20 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), other)]);
                            (*(csharp2cuda_temp_20) = second_value);
                        }
                        csharp2cuda_for_continue_2:
#line 367 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(other);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 328 "MatrixModule.cs"
            long long* csharp2cuda_temp_0 = &(iteration);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 381 "MatrixModule.cs"
    {
#line 381 "MatrixModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (size))))
                break;
#line 382 "MatrixModule.cs"
#line 382 "MatrixModule.cs"
            float* csharp2cuda_temp_22 = &((eigenvalues)[index]);
#line 382 "MatrixModule.cs"
            float csharp2cuda_temp_23 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
            (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
#line 381 "MatrixModule.cs"
            int* csharp2cuda_temp_21 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
        }
    }
#line 384 "MatrixModule.cs"
    float* sorted = mathblocks_stable_merge_sort(eigenvalues, buffer, size, false);
#line 385 "MatrixModule.cs"
    if (((((void*)(sorted))) != (((void*)(eigenvalues)))))
    {
#line 386 "MatrixModule.cs"
        {
#line 386 "MatrixModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (size))))
                    break;
#line 387 "MatrixModule.cs"
#line 387 "MatrixModule.cs"
                float* csharp2cuda_temp_25 = &((eigenvalues)[index]);
#line 387 "MatrixModule.cs"
                float csharp2cuda_temp_26 = (sorted)[index];
                (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 386 "MatrixModule.cs"
                int* csharp2cuda_temp_24 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
            }
        }
    }
#line 388 "MatrixModule.cs"
    return converged;
}

#line 168 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const float* matrix,
    const float* right,
    int size,
    float* augmented,
    float* solution)
#line 175 "MatrixModule.cs"
{
#line 176 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 177 "MatrixModule.cs"
    {
#line 177 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 178 "MatrixModule.cs"
            {
#line 179 "MatrixModule.cs"
                {
#line 179 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 180 "MatrixModule.cs"
#line 180 "MatrixModule.cs"
                        float* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 180 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 179 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 181 "MatrixModule.cs"
#line 181 "MatrixModule.cs"
                float* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 181 "MatrixModule.cs"
                float csharp2cuda_temp_5 = (right)[row];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 177 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 183 "MatrixModule.cs"
    {
#line 183 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 184 "MatrixModule.cs"
            {
#line 185 "MatrixModule.cs"
                int pivot_row = pivot;
#line 186 "MatrixModule.cs"
                {
#line 186 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 187 "MatrixModule.cs"
#line 187 "MatrixModule.cs"
                        float csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 188 "MatrixModule.cs"
                        float csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabsf(csharp2cuda_temp_8)) > (fabsf(csharp2cuda_temp_9))))
#line 189 "MatrixModule.cs"
                        {
#line 190 "MatrixModule.cs"
#line 190 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 186 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 192 "MatrixModule.cs"
#line 192 "MatrixModule.cs"
                float csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0f)))
                {
#line 193 "MatrixModule.cs"
                    return false;
                }
#line 194 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 195 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 196 "MatrixModule.cs"
                float diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 197 "MatrixModule.cs"
                {
#line 197 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 198 "MatrixModule.cs"
#line 198 "MatrixModule.cs"
                        float* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 198 "MatrixModule.cs"
                        float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __fdiv_rn(csharp2cuda_temp_14, diagonal));
#line 197 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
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
                            if (((row) == (pivot)))
                            {
#line 202 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 203 "MatrixModule.cs"
                            float scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 204 "MatrixModule.cs"
                            {
#line 204 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 205 "MatrixModule.cs"
#line 205 "MatrixModule.cs"
                                    float* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 205 "MatrixModule.cs"
                                    float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 206 "MatrixModule.cs"
                                    float csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __fsub_rn(csharp2cuda_temp_18, __fmul_rn(scale, csharp2cuda_temp_19)));
#line 204 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 199 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 183 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 209 "MatrixModule.cs"
    {
#line 209 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 210 "MatrixModule.cs"
            {
#line 211 "MatrixModule.cs"
#line 211 "MatrixModule.cs"
                float* csharp2cuda_temp_21 = &((solution)[row]);
#line 211 "MatrixModule.cs"
                float csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 212 "MatrixModule.cs"
#line 212 "MatrixModule.cs"
                float csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 213 "MatrixModule.cs"
                    return false;
                }
            }
#line 209 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 215 "MatrixModule.cs"
    return true;
}

#line 218 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const float* matrix,
    int size,
    int basis,
    float* augmented,
    float* solution)
#line 225 "MatrixModule.cs"
{
#line 226 "MatrixModule.cs"
    int columns = csharp2cuda_i32_add(size, 1);
#line 227 "MatrixModule.cs"
    {
#line 227 "MatrixModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (size))))
                break;
#line 228 "MatrixModule.cs"
            {
#line 229 "MatrixModule.cs"
                {
#line 229 "MatrixModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (size))))
                            break;
#line 230 "MatrixModule.cs"
#line 230 "MatrixModule.cs"
                        float* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 230 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 229 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
#line 231 "MatrixModule.cs"
#line 231 "MatrixModule.cs"
                float* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 231 "MatrixModule.cs"
                float csharp2cuda_temp_5;
#line 231 "MatrixModule.cs"
                if (((row) == (basis)))
                {
#line 231 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 1.0f;
                }
                else
                {
#line 231 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 0.0f;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 227 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 233 "MatrixModule.cs"
    {
#line 233 "MatrixModule.cs"
        int pivot = 0;
        while (true)
        {
            if (!(((pivot) < (size))))
                break;
#line 234 "MatrixModule.cs"
            {
#line 235 "MatrixModule.cs"
                int pivot_row = pivot;
#line 236 "MatrixModule.cs"
                {
#line 236 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 237 "MatrixModule.cs"
#line 237 "MatrixModule.cs"
                        float csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 238 "MatrixModule.cs"
                        float csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                        if (((fabsf(csharp2cuda_temp_8)) > (fabsf(csharp2cuda_temp_9))))
#line 239 "MatrixModule.cs"
                        {
#line 240 "MatrixModule.cs"
#line 240 "MatrixModule.cs"
                            int* csharp2cuda_temp_10 = &(pivot_row);
                            (*(csharp2cuda_temp_10) = row);
                        }
#line 236 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 242 "MatrixModule.cs"
#line 242 "MatrixModule.cs"
                float csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
                if (((csharp2cuda_temp_11) == (0.0f)))
                {
#line 243 "MatrixModule.cs"
                    return false;
                }
#line 244 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
#line 245 "MatrixModule.cs"
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
                }
#line 246 "MatrixModule.cs"
                float diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
#line 247 "MatrixModule.cs"
                {
#line 247 "MatrixModule.cs"
                    int column = pivot;
                    while (true)
                    {
                        if (!(((column) <= (size))))
                            break;
#line 248 "MatrixModule.cs"
#line 248 "MatrixModule.cs"
                        float* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 248 "MatrixModule.cs"
                        float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                        (*(csharp2cuda_temp_13) = __fdiv_rn(csharp2cuda_temp_14, diagonal));
#line 247 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 249 "MatrixModule.cs"
                {
#line 249 "MatrixModule.cs"
                    int row = 0;
                    while (true)
                    {
                        if (!(((row) < (size))))
                            break;
#line 250 "MatrixModule.cs"
                        {
#line 251 "MatrixModule.cs"
                            if (((row) == (pivot)))
                            {
#line 252 "MatrixModule.cs"
                                goto csharp2cuda_for_continue_5;
                            }
#line 253 "MatrixModule.cs"
                            float scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
#line 254 "MatrixModule.cs"
                            {
#line 254 "MatrixModule.cs"
                                int column = pivot;
                                while (true)
                                {
                                    if (!(((column) <= (size))))
                                        break;
#line 255 "MatrixModule.cs"
#line 255 "MatrixModule.cs"
                                    float* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 255 "MatrixModule.cs"
                                    float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 256 "MatrixModule.cs"
                                    float csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
                                    (*(csharp2cuda_temp_17) = __fsub_rn(csharp2cuda_temp_18, __fmul_rn(scale, csharp2cuda_temp_19)));
#line 254 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                }
                            }
                        }
                        csharp2cuda_for_continue_5:
#line 249 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
#line 233 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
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
#line 261 "MatrixModule.cs"
                float* csharp2cuda_temp_21 = &((solution)[row]);
#line 261 "MatrixModule.cs"
                float csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 262 "MatrixModule.cs"
#line 262 "MatrixModule.cs"
                float csharp2cuda_temp_23 = (solution)[row];
                if ((!(isfinite(csharp2cuda_temp_23))))
                {
#line 263 "MatrixModule.cs"
                    return false;
                }
            }
#line 259 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
        }
    }
#line 265 "MatrixModule.cs"
    return true;
}

#line 444 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value)
#line 446 "MatrixModule.cs"
{
#line 447 "MatrixModule.cs"
    int count = 0;
#line 448 "MatrixModule.cs"
    while (true)
    {
        if (!(((value) != (0))))
            break;
#line 449 "MatrixModule.cs"
        {
#line 450 "MatrixModule.cs"
#line 450 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(count);
#line 450 "MatrixModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
#line 451 "MatrixModule.cs"
#line 451 "MatrixModule.cs"
            int* csharp2cuda_temp_2 = &(value);
#line 451 "MatrixModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
        }
    }
#line 453 "MatrixModule.cs"
    return count;
}