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

#ifndef CSHARP2CUDA_ARRAY_VIEWS_0_3
#define CSHARP2CUDA_ARRAY_VIEWS_0_3
template <typename T>
struct csharp2cuda_readonly_array_view
{
    const T* data;
    int length;
    bool is_null;

    __device__ csharp2cuda_readonly_array_view()
        : data(nullptr), length(0), is_null(false)
    {
    }

    __device__ csharp2cuda_readonly_array_view(const T* address, int count)
        : data(address), length(count), is_null(false)
    {
        if (count < 0 || (address == nullptr && count != 0))
            asm volatile("trap;");
    }

    __device__ csharp2cuda_readonly_array_view(
        const T* address,
        int count,
        bool null_state)
        : data(address), length(count), is_null(null_state)
    {
        if (count < 0) asm volatile("trap;");
    }

    __device__ int get_length() const
    {
        if (is_null) asm volatile("trap;");
        return length;
    }

    __device__ bool is_empty() const
    {
        return get_length() == 0;
    }

    __device__ const T& operator[](int index) const
    {
        if (is_null || (unsigned int)index >= (unsigned int)length)
            asm volatile("trap;");
        return data[index];
    }

    __device__ csharp2cuda_readonly_array_view<T> slice(int start) const
    {
        if (is_null || (unsigned int)start > (unsigned int)length)
            asm volatile("trap;");
        return csharp2cuda_readonly_array_view<T>(
            data == nullptr ? nullptr : data + start,
            length - start);
    }

    __device__ csharp2cuda_readonly_array_view<T> slice(int start, int count) const
    {
        if (is_null ||
            (unsigned int)start > (unsigned int)length ||
            (unsigned int)count > (unsigned int)(length - start))
            asm volatile("trap;");
        return csharp2cuda_readonly_array_view<T>(
            data == nullptr ? nullptr : data + start,
            count);
    }

    template <typename TDestination>
    __device__ void copy_to(TDestination destination) const
    {
        if (!try_copy_to(destination)) asm volatile("trap;");
    }

    template <typename TDestination>
    __device__ bool try_copy_to(TDestination destination) const
    {
        if (is_null || destination.is_null) asm volatile("trap;");
        if (destination.length < length)
            return false;
        unsigned long long source_address = (unsigned long long)data;
        unsigned long long destination_address =
            (unsigned long long)destination.data;
        unsigned long long byte_length =
            (unsigned long long)length * (unsigned long long)sizeof(T);
        if (destination_address > source_address &&
            destination_address < source_address + byte_length)
        {
            for (int index = length; index-- > 0;)
                destination.data[index] = data[index];
        }
        else
        {
            for (int index = 0; index < length; index++)
                destination.data[index] = data[index];
        }
        return true;
    }
};

template <typename T>
struct csharp2cuda_array_view
{
    T* data;
    int length;
    bool is_null;

    __device__ csharp2cuda_array_view()
        : data(nullptr), length(0), is_null(false)
    {
    }

    __device__ csharp2cuda_array_view(T* address, int count)
        : data(address), length(count), is_null(false)
    {
        if (count < 0 || (address == nullptr && count != 0))
            asm volatile("trap;");
    }

    __device__ csharp2cuda_array_view(T* address, int count, bool null_state)
        : data(address), length(count), is_null(null_state)
    {
        if (count < 0) asm volatile("trap;");
    }

    __device__ int get_length() const
    {
        if (is_null) asm volatile("trap;");
        return length;
    }

    __device__ bool is_empty() const
    {
        return get_length() == 0;
    }

    __device__ T& operator[](int index) const
    {
        if (is_null || (unsigned int)index >= (unsigned int)length)
            asm volatile("trap;");
        return data[index];
    }

    __device__ csharp2cuda_array_view<T> slice(int start) const
    {
        if (is_null || (unsigned int)start > (unsigned int)length)
            asm volatile("trap;");
        return csharp2cuda_array_view<T>(
            data == nullptr ? nullptr : data + start,
            length - start);
    }

    __device__ csharp2cuda_array_view<T> slice(int start, int count) const
    {
        if (is_null ||
            (unsigned int)start > (unsigned int)length ||
            (unsigned int)count > (unsigned int)(length - start))
            asm volatile("trap;");
        return csharp2cuda_array_view<T>(
            data == nullptr ? nullptr : data + start,
            count);
    }

    __device__ csharp2cuda_array_view<T> as_span() const
    {
        return is_null
            ? csharp2cuda_array_view<T>(nullptr, 0, false)
            : csharp2cuda_array_view<T>(data, length, false);
    }

    __device__ void clear() const
    {
        if (is_null) asm volatile("trap;");
        for (int index = 0; index < length; index++)
            data[index] = T{};
    }

    __device__ void fill(T value) const
    {
        if (is_null) asm volatile("trap;");
        for (int index = 0; index < length; index++)
            data[index] = value;
    }

    __device__ void copy_to(csharp2cuda_array_view<T> destination) const
    {
        if (!try_copy_to(destination)) asm volatile("trap;");
    }

    __device__ bool try_copy_to(csharp2cuda_array_view<T> destination) const
    {
        if (is_null || destination.is_null) asm volatile("trap;");
        if (destination.length < length)
            return false;
        unsigned long long source_address = (unsigned long long)data;
        unsigned long long destination_address =
            (unsigned long long)destination.data;
        unsigned long long byte_length =
            (unsigned long long)length * (unsigned long long)sizeof(T);
        if (destination_address > source_address &&
            destination_address < source_address + byte_length)
        {
            for (int index = length; index-- > 0;)
                destination.data[index] = data[index];
        }
        else
        {
            for (int index = 0; index < length; index++)
                destination.data[index] = data[index];
        }
        return true;
    }

    __device__ operator csharp2cuda_readonly_array_view<T>() const
    {
        return csharp2cuda_readonly_array_view<T>(data, length, is_null);
    }
};

template <typename TSourceView, typename T>
static __device__ __forceinline__ csharp2cuda_array_view<T>
csharp2cuda_copy_array(
    TSourceView source,
    T* destination,
    int capacity)
{
    if (source.is_null || source.length < 0 || source.length > capacity)
        asm volatile("trap;");
    for (int index = 0; index < source.length; index++)
        destination[index] = source.data[index];
    return csharp2cuda_array_view<T>(destination, source.length, false);
}
#endif

#line 195 "ProbabilityModule.cs"
__device__ double mathblocks_probability_beta_fraction(double x, double left, double right);

#line 110 "ProbabilityModule.cs"
__device__ double mathblocks_probability_binomial(int n, int k);

#line 254 "ProbabilityModule.cs"
__device__ MathBlockComplexValue mathblocks_probability_complex_cube_root(
    MathBlockComplexValue value);

#line 265 "ProbabilityModule.cs"
__device__ void mathblocks_probability_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 123 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_distribution(const double* values, int count);

#line 133 "ProbabilityModule.cs"
__device__ double mathblocks_probability_entropy(const double* values, int count);

#line 235 "ProbabilityModule.cs"
__device__ double mathblocks_probability_incomplete_beta(
    double x,
    double left,
    double right);

#line 101 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_integer(double value, int* result);

#line 143 "ProbabilityModule.cs"
__device__ double mathblocks_probability_kl(
    const double* probabilities,
    const double* reference,
    int count);

#line 182 "ProbabilityModule.cs"
__device__ double mathblocks_probability_log_gamma(double value);

#line 157 "ProbabilityModule.cs"
__device__ double mathblocks_probability_log_gamma_core(double value);

#line 195 "ProbabilityModule.cs"
__device__ double mathblocks_probability_beta_fraction(double x, double left, double right)
#line 197 "ProbabilityModule.cs"
{
#line 198 "ProbabilityModule.cs"
    const int maximum_iterations = 256;
#line 199 "ProbabilityModule.cs"
    const double tolerance = 3E-14;
#line 200 "ProbabilityModule.cs"
    const double minimum = 1E-300;
#line 201 "ProbabilityModule.cs"
    double qab = __dadd_rn(left, right);
#line 202 "ProbabilityModule.cs"
    double qap = __dadd_rn(left, 1.0);
#line 203 "ProbabilityModule.cs"
    double qam = __dsub_rn(left, 1.0);
#line 204 "ProbabilityModule.cs"
    double c = 1.0;
#line 205 "ProbabilityModule.cs"
    double csharp2cuda_temp_0 = __ddiv_rn(__dmul_rn(qab, x), qap);
#line 205 "ProbabilityModule.cs"
    double d = __dsub_rn(1.0, csharp2cuda_temp_0);
#line 206 "ProbabilityModule.cs"
    if (((fabs(d)) < (minimum)))
    {
#line 206 "ProbabilityModule.cs"
#line 206 "ProbabilityModule.cs"
        double* csharp2cuda_temp_1 = &(d);
        (*(csharp2cuda_temp_1) = minimum);
    }
#line 207 "ProbabilityModule.cs"
#line 207 "ProbabilityModule.cs"
    double* csharp2cuda_temp_2 = &(d);
#line 207 "ProbabilityModule.cs"
    double csharp2cuda_temp_3 = __ddiv_rn(1.0, d);
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 208 "ProbabilityModule.cs"
    double result = d;
#line 209 "ProbabilityModule.cs"
    {
#line 209 "ProbabilityModule.cs"
        int iteration = 1;
        while (true)
        {
            if (!(((iteration) <= (maximum_iterations))))
                break;
#line 210 "ProbabilityModule.cs"
            {
#line 211 "ProbabilityModule.cs"
                double doubled = __dmul_rn(2.0, ((double)(iteration)));
#line 212 "ProbabilityModule.cs"
                double coefficient = __ddiv_rn(__dmul_rn(__dmul_rn(((double)(iteration)), __dsub_rn(right, ((double)(iteration)))), x), __dmul_rn(__dadd_rn(qam, doubled), __dadd_rn(left, doubled)));
#line 214 "ProbabilityModule.cs"
#line 214 "ProbabilityModule.cs"
                double* csharp2cuda_temp_5 = &(d);
                (*(csharp2cuda_temp_5) = __dadd_rn(1.0, __dmul_rn(coefficient, d)));
#line 215 "ProbabilityModule.cs"
                if (((fabs(d)) < (minimum)))
                {
#line 215 "ProbabilityModule.cs"
#line 215 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_6 = &(d);
                    (*(csharp2cuda_temp_6) = minimum);
                }
#line 216 "ProbabilityModule.cs"
#line 216 "ProbabilityModule.cs"
                double* csharp2cuda_temp_7 = &(c);
#line 216 "ProbabilityModule.cs"
                double csharp2cuda_temp_8 = __ddiv_rn(coefficient, c);
                (*(csharp2cuda_temp_7) = __dadd_rn(1.0, csharp2cuda_temp_8));
#line 217 "ProbabilityModule.cs"
                if (((fabs(c)) < (minimum)))
                {
#line 217 "ProbabilityModule.cs"
#line 217 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_9 = &(c);
                    (*(csharp2cuda_temp_9) = minimum);
                }
#line 218 "ProbabilityModule.cs"
#line 218 "ProbabilityModule.cs"
                double* csharp2cuda_temp_10 = &(d);
#line 218 "ProbabilityModule.cs"
                double csharp2cuda_temp_11 = __ddiv_rn(1.0, d);
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 219 "ProbabilityModule.cs"
#line 219 "ProbabilityModule.cs"
                double* csharp2cuda_temp_12 = &(result);
#line 219 "ProbabilityModule.cs"
                double csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                (*(csharp2cuda_temp_12) = __dmul_rn(csharp2cuda_temp_13, __dmul_rn(d, c)));
#line 220 "ProbabilityModule.cs"
#line 220 "ProbabilityModule.cs"
                double* csharp2cuda_temp_14 = &(coefficient);
#line 220 "ProbabilityModule.cs"
                double csharp2cuda_temp_15 = __ddiv_rn(__dmul_rn(__dmul_rn((-(__dadd_rn(left, ((double)(iteration))))), __dadd_rn(qab, ((double)(iteration)))), x), __dmul_rn(__dadd_rn(left, doubled), __dadd_rn(qap, doubled)));
                (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 222 "ProbabilityModule.cs"
#line 222 "ProbabilityModule.cs"
                double* csharp2cuda_temp_16 = &(d);
                (*(csharp2cuda_temp_16) = __dadd_rn(1.0, __dmul_rn(coefficient, d)));
#line 223 "ProbabilityModule.cs"
                if (((fabs(d)) < (minimum)))
                {
#line 223 "ProbabilityModule.cs"
#line 223 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_17 = &(d);
                    (*(csharp2cuda_temp_17) = minimum);
                }
#line 224 "ProbabilityModule.cs"
#line 224 "ProbabilityModule.cs"
                double* csharp2cuda_temp_18 = &(c);
#line 224 "ProbabilityModule.cs"
                double csharp2cuda_temp_19 = __ddiv_rn(coefficient, c);
                (*(csharp2cuda_temp_18) = __dadd_rn(1.0, csharp2cuda_temp_19));
#line 225 "ProbabilityModule.cs"
                if (((fabs(c)) < (minimum)))
                {
#line 225 "ProbabilityModule.cs"
#line 225 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_20 = &(c);
                    (*(csharp2cuda_temp_20) = minimum);
                }
#line 226 "ProbabilityModule.cs"
#line 226 "ProbabilityModule.cs"
                double* csharp2cuda_temp_21 = &(d);
#line 226 "ProbabilityModule.cs"
                double csharp2cuda_temp_22 = __ddiv_rn(1.0, d);
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 227 "ProbabilityModule.cs"
                double delta = __dmul_rn(d, c);
#line 228 "ProbabilityModule.cs"
#line 228 "ProbabilityModule.cs"
                double* csharp2cuda_temp_23 = &(result);
#line 228 "ProbabilityModule.cs"
                double csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
                (*(csharp2cuda_temp_23) = __dmul_rn(csharp2cuda_temp_24, delta));
#line 229 "ProbabilityModule.cs"
                if (((fabs(__dsub_rn(delta, 1.0))) <= (tolerance)))
                {
#line 230 "ProbabilityModule.cs"
                    break;
                }
            }
#line 209 "ProbabilityModule.cs"
            int* csharp2cuda_temp_4 = &(iteration);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 232 "ProbabilityModule.cs"
    return result;
}

#line 110 "ProbabilityModule.cs"
__device__ double mathblocks_probability_binomial(int n, int k)
#line 112 "ProbabilityModule.cs"
{
#line 113 "ProbabilityModule.cs"
#line 113 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 113 "ProbabilityModule.cs"
    if (!(((k) < (0))))
    {
#line 113 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((k) > (n));
    }
    else
    {
#line 113 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 114 "ProbabilityModule.cs"
        return 0.0;
    }
#line 115 "ProbabilityModule.cs"
    if (((k) > (csharp2cuda_i32_sub(n, k))))
    {
#line 116 "ProbabilityModule.cs"
#line 116 "ProbabilityModule.cs"
        int* csharp2cuda_temp_1 = &(k);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(n, k));
    }
#line 117 "ProbabilityModule.cs"
    double result = 1.0;
#line 118 "ProbabilityModule.cs"
    {
#line 118 "ProbabilityModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) <= (k))))
                break;
#line 119 "ProbabilityModule.cs"
#line 119 "ProbabilityModule.cs"
            double* csharp2cuda_temp_3 = &(result);
#line 119 "ProbabilityModule.cs"
            double csharp2cuda_temp_4 = __ddiv_rn(__dmul_rn(result, ((double)(csharp2cuda_i32_add(csharp2cuda_i32_sub(n, k), index)))), ((double)(index)));
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 118 "ProbabilityModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 120 "ProbabilityModule.cs"
    return result;
}

#line 254 "ProbabilityModule.cs"
__device__ MathBlockComplexValue mathblocks_probability_complex_cube_root(
    MathBlockComplexValue value)
#line 257 "ProbabilityModule.cs"
{
#line 258 "ProbabilityModule.cs"
#line 258 "ProbabilityModule.cs"
    double csharp2cuda_temp_0 = (value).real;
#line 258 "ProbabilityModule.cs"
    bool csharp2cuda_temp_1;
#line 258 "ProbabilityModule.cs"
    if (((csharp2cuda_temp_0) == (0.0)))
    {
#line 258 "ProbabilityModule.cs"
        double csharp2cuda_temp_2 = (value).imaginary;
#line 258 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0));
    }
    else
    {
#line 258 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 259 "ProbabilityModule.cs"
        return mathblocks_complex_make(0.0, 0.0);
    }
#line 260 "ProbabilityModule.cs"
#line 262 "ProbabilityModule.cs"
    double csharp2cuda_temp_3 = __ddiv_rn(mathblocks_complex_phase(value), 3.0);
    return mathblocks_complex_from_polar(mathblocks_cube_root(mathblocks_complex_magnitude(value)), csharp2cuda_temp_3);
}

#line 265 "ProbabilityModule.cs"
__device__ void mathblocks_probability_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 271 "ProbabilityModule.cs"
{
#line 272 "ProbabilityModule.cs"
    int thread = threadIdx.x;
#line 273 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 273 "ProbabilityModule.cs"
    if (((input_count) > (0)))
    {
#line 273 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 273 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 273 "ProbabilityModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 274 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 274 "ProbabilityModule.cs"
    if (((input_count) > (1)))
    {
#line 274 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 274 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 274 "ProbabilityModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 275 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 275 "ProbabilityModule.cs"
    if (((input_count) > (2)))
    {
#line 275 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 275 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 275 "ProbabilityModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 276 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 276 "ProbabilityModule.cs"
    if (((input_count) > (3)))
    {
#line 276 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 276 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 276 "ProbabilityModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 277 "ProbabilityModule.cs"
    if (((thread) == (0)))
#line 278 "ProbabilityModule.cs"
    {
#line 279 "ProbabilityModule.cs"
#line 279 "ProbabilityModule.cs"
        double* csharp2cuda_temp_4 = &((output)->scalar_value);
        (*(csharp2cuda_temp_4) = 0.0);
#line 280 "ProbabilityModule.cs"
#line 280 "ProbabilityModule.cs"
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
        (*(csharp2cuda_temp_5) = 0);
#line 281 "ProbabilityModule.cs"
#line 281 "ProbabilityModule.cs"
        int* csharp2cuda_temp_6 = &((output)->rows);
        (*(csharp2cuda_temp_6) = 0);
#line 282 "ProbabilityModule.cs"
#line 282 "ProbabilityModule.cs"
        int* csharp2cuda_temp_7 = &((output)->columns);
        (*(csharp2cuda_temp_7) = 0);
#line 283 "ProbabilityModule.cs"
#line 283 "ProbabilityModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 284 "ProbabilityModule.cs"
#line 284 "ProbabilityModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
        (*(csharp2cuda_temp_9) = 1);
#line 285 "ProbabilityModule.cs"
        {
#line 285 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 286 "ProbabilityModule.cs"
#line 286 "ProbabilityModule.cs"
                MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 286 "ProbabilityModule.cs"
                bool csharp2cuda_temp_12;
#line 286 "ProbabilityModule.cs"
                if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
                {
#line 286 "ProbabilityModule.cs"
                    MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 286 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 286 "ProbabilityModule.cs"
                    csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
                }
                else
                {
#line 286 "ProbabilityModule.cs"
                    csharp2cuda_temp_12 = true;
                }
                if (csharp2cuda_temp_12)
                {
#line 286 "ProbabilityModule.cs"
#line 286 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_15 = &((output)->valid);
                    (*(csharp2cuda_temp_15) = 0);
                }
#line 285 "ProbabilityModule.cs"
                int* csharp2cuda_temp_10 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
            }
        }
    }
#line 288 "ProbabilityModule.cs"
    __syncthreads();
#line 289 "ProbabilityModule.cs"
#line 289 "ProbabilityModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 290 "ProbabilityModule.cs"
        return;
    }
#line 292 "ProbabilityModule.cs"
    double* csharp2cuda_temp_17;
#line 292 "ProbabilityModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 292 "ProbabilityModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 292 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 292 "ProbabilityModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 292 "ProbabilityModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 293 "ProbabilityModule.cs"
    double* csharp2cuda_temp_19;
#line 293 "ProbabilityModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 293 "ProbabilityModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 293 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 293 "ProbabilityModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 293 "ProbabilityModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 294 "ProbabilityModule.cs"
    unsigned long long csharp2cuda_temp_21 = (output)->data_pointer;
#line 294 "ProbabilityModule.cs"
    double* result = ((double*)(csharp2cuda_temp_21));
#line 295 "ProbabilityModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->scratch_pointer;
#line 295 "ProbabilityModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_22));
#line 297 "ProbabilityModule.cs"
    if (((opcode) == (3)))
#line 298 "ProbabilityModule.cs"
    {
#line 300 "ProbabilityModule.cs"
#line 300 "ProbabilityModule.cs"
        int csharp2cuda_temp_23 = (first)->count;
        if (((csharp2cuda_temp_23) > (20)))
#line 301 "ProbabilityModule.cs"
        {
#line 302 "ProbabilityModule.cs"
            if (((thread) == (0)))
            {
#line 303 "ProbabilityModule.cs"
#line 303 "ProbabilityModule.cs"
                int* csharp2cuda_temp_24 = &((output)->valid);
                (*(csharp2cuda_temp_24) = 0);
            }
#line 304 "ProbabilityModule.cs"
            return;
        }
#line 306 "ProbabilityModule.cs"
#line 306 "ProbabilityModule.cs"
        int csharp2cuda_temp_25 = (first)->count;
#line 306 "ProbabilityModule.cs"
        bool csharp2cuda_temp_26 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_25), 1));
        if ((!(csharp2cuda_temp_26)))
        {
#line 307 "ProbabilityModule.cs"
            return;
        }
#line 308 "ProbabilityModule.cs"
        __syncthreads();
#line 309 "ProbabilityModule.cs"
        {
#line 309 "ProbabilityModule.cs"
            int mask = csharp2cuda_i32_add(thread, 1);
            while (true)
            {
#line 309 "ProbabilityModule.cs"
                bool csharp2cuda_temp_29 = (output)->valid;
#line 309 "ProbabilityModule.cs"
                bool csharp2cuda_temp_30;
#line 309 "ProbabilityModule.cs"
                if (csharp2cuda_temp_29)
                {
#line 309 "ProbabilityModule.cs"
                    int csharp2cuda_temp_31 = (output)->count;
#line 309 "ProbabilityModule.cs"
                    csharp2cuda_temp_30 = ((mask) <= (csharp2cuda_temp_31));
                }
                else
                {
#line 309 "ProbabilityModule.cs"
                    csharp2cuda_temp_30 = false;
                }
                if (!(csharp2cuda_temp_30))
                    break;
#line 310 "ProbabilityModule.cs"
                {
#line 311 "ProbabilityModule.cs"
                    double sum = 0.0;
#line 312 "ProbabilityModule.cs"
                    {
#line 312 "ProbabilityModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 312 "ProbabilityModule.cs"
                            int csharp2cuda_temp_33 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_33))))
                                break;
#line 313 "ProbabilityModule.cs"
                            if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, index))) != (0)))
                            {
#line 313 "ProbabilityModule.cs"
#line 313 "ProbabilityModule.cs"
                                double* csharp2cuda_temp_34 = &(sum);
#line 313 "ProbabilityModule.cs"
                                double csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
#line 313 "ProbabilityModule.cs"
                                double csharp2cuda_temp_36 = (a)[index];
                                (*(csharp2cuda_temp_34) = __dadd_rn(csharp2cuda_temp_35, csharp2cuda_temp_36));
                            }
#line 312 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_32 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                        }
                    }
#line 314 "ProbabilityModule.cs"
#line 314 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_37 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
                    (*(csharp2cuda_temp_37) = sum);
                }
#line 309 "ProbabilityModule.cs"
                int* csharp2cuda_temp_27 = &(mask);
#line 309 "ProbabilityModule.cs"
                int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
                (*(csharp2cuda_temp_27) = csharp2cuda_i32_add(csharp2cuda_temp_28, blockDim.x));
            }
        }
#line 316 "ProbabilityModule.cs"
        return;
    }
#line 319 "ProbabilityModule.cs"
    if (((opcode) == (19)))
#line 320 "ProbabilityModule.cs"
    {
#line 321 "ProbabilityModule.cs"
        int csharp2cuda_temp_38 = (first)->count;
#line 321 "ProbabilityModule.cs"
        int csharp2cuda_temp_39;
#line 321 "ProbabilityModule.cs"
        if (((csharp2cuda_temp_38) <= (1)))
        {
#line 321 "ProbabilityModule.cs"
            csharp2cuda_temp_39 = 1;
        }
        else
        {
#line 321 "ProbabilityModule.cs"
            int csharp2cuda_temp_40 = (first)->count;
#line 321 "ProbabilityModule.cs"
            csharp2cuda_temp_39 = csharp2cuda_i32_sub(csharp2cuda_temp_40, 1);
        }
#line 321 "ProbabilityModule.cs"
        int count = csharp2cuda_temp_39;
#line 322 "ProbabilityModule.cs"
#line 322 "ProbabilityModule.cs"
        bool csharp2cuda_temp_41 = mathblocks_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_41)))
        {
#line 323 "ProbabilityModule.cs"
            return;
        }
#line 324 "ProbabilityModule.cs"
        __syncthreads();
#line 325 "ProbabilityModule.cs"
#line 325 "ProbabilityModule.cs"
        int csharp2cuda_temp_42 = (first)->count;
        if (((csharp2cuda_temp_42) <= (1)))
#line 326 "ProbabilityModule.cs"
        {
#line 327 "ProbabilityModule.cs"
            if (((thread) == (0)))
            {
#line 327 "ProbabilityModule.cs"
#line 327 "ProbabilityModule.cs"
                double* csharp2cuda_temp_43 = &((result)[0]);
                (*(csharp2cuda_temp_43) = 0.0);
            }
        }
        else
#line 330 "ProbabilityModule.cs"
        {
#line 331 "ProbabilityModule.cs"
            {
#line 331 "ProbabilityModule.cs"
                int index = csharp2cuda_i32_add(thread, 1);
                while (true)
                {
#line 331 "ProbabilityModule.cs"
                    int csharp2cuda_temp_46 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_46))))
                        break;
#line 332 "ProbabilityModule.cs"
#line 332 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_47 = &((result)[csharp2cuda_i32_sub(index, 1)]);
#line 332 "ProbabilityModule.cs"
                    double csharp2cuda_temp_48 = (a)[index];
                    (*(csharp2cuda_temp_47) = __dmul_rn(((double)(index)), csharp2cuda_temp_48));
#line 331 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_44 = &(index);
#line 331 "ProbabilityModule.cs"
                    int csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
                    (*(csharp2cuda_temp_44) = csharp2cuda_i32_add(csharp2cuda_temp_45, blockDim.x));
                }
            }
        }
#line 334 "ProbabilityModule.cs"
        return;
    }
#line 337 "ProbabilityModule.cs"
#line 337 "ProbabilityModule.cs"
    bool csharp2cuda_temp_49;
#line 337 "ProbabilityModule.cs"
    if (!(((opcode) == (24))))
    {
#line 337 "ProbabilityModule.cs"
        csharp2cuda_temp_49 = ((opcode) == (27));
    }
    else
    {
#line 337 "ProbabilityModule.cs"
        csharp2cuda_temp_49 = true;
    }
    if (csharp2cuda_temp_49)
#line 338 "ProbabilityModule.cs"
    {
#line 339 "ProbabilityModule.cs"
        if (((thread) == (0)))
#line 340 "ProbabilityModule.cs"
        {
#line 341 "ProbabilityModule.cs"
#line 341 "ProbabilityModule.cs"
            int csharp2cuda_temp_50 = (first)->count;
            if (((csharp2cuda_temp_50) <= (0)))
#line 342 "ProbabilityModule.cs"
            {
#line 343 "ProbabilityModule.cs"
#line 343 "ProbabilityModule.cs"
                int* csharp2cuda_temp_51 = &((output)->valid);
                (*(csharp2cuda_temp_51) = 0);
#line 344 "ProbabilityModule.cs"
                return;
            }
#line 346 "ProbabilityModule.cs"
            {
#line 346 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 346 "ProbabilityModule.cs"
                    int csharp2cuda_temp_53 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_53))))
                        break;
#line 347 "ProbabilityModule.cs"
#line 347 "ProbabilityModule.cs"
                    double csharp2cuda_temp_54 = (a)[index];
                    if (((csharp2cuda_temp_54) < (0.0)))
                    {
#line 347 "ProbabilityModule.cs"
#line 347 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_55 = &((output)->valid);
                        (*(csharp2cuda_temp_55) = 0);
                    }
#line 346 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_52 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
                }
            }
#line 348 "ProbabilityModule.cs"
#line 348 "ProbabilityModule.cs"
            int csharp2cuda_temp_56 = (first)->count;
#line 348 "ProbabilityModule.cs"
            bool csharp2cuda_temp_57 = mathblocks_set_vector_shape(output, csharp2cuda_temp_56);
            if ((!(csharp2cuda_temp_57)))
            {
#line 349 "ProbabilityModule.cs"
                return;
            }
#line 350 "ProbabilityModule.cs"
            if (((opcode) == (24)))
#line 351 "ProbabilityModule.cs"
            {
#line 352 "ProbabilityModule.cs"
                int csharp2cuda_temp_58 = (first)->count;
#line 352 "ProbabilityModule.cs"
                double total = mathblocks_compensated_sum(a, csharp2cuda_temp_58);
#line 353 "ProbabilityModule.cs"
                {
#line 353 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 353 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_60 = (output)->valid;
#line 353 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_61;
#line 353 "ProbabilityModule.cs"
                        if (csharp2cuda_temp_60)
                        {
#line 353 "ProbabilityModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
#line 353 "ProbabilityModule.cs"
                            csharp2cuda_temp_61 = ((index) < (csharp2cuda_temp_62));
                        }
                        else
                        {
#line 353 "ProbabilityModule.cs"
                            csharp2cuda_temp_61 = false;
                        }
                        if (!(csharp2cuda_temp_61))
                            break;
#line 354 "ProbabilityModule.cs"
#line 354 "ProbabilityModule.cs"
                        double* csharp2cuda_temp_63 = &((result)[index]);
#line 354 "ProbabilityModule.cs"
                        double csharp2cuda_temp_64 = (a)[index];
#line 354 "ProbabilityModule.cs"
                        double csharp2cuda_temp_65 = __ddiv_rn(1.0, total);
                        (*(csharp2cuda_temp_63) = __dmul_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 353 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_59 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
            }
            else
#line 357 "ProbabilityModule.cs"
            {
#line 358 "ProbabilityModule.cs"
                double maximum = (a)[0];
#line 359 "ProbabilityModule.cs"
                {
#line 359 "ProbabilityModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 359 "ProbabilityModule.cs"
                        int csharp2cuda_temp_67 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_67))))
                            break;
#line 360 "ProbabilityModule.cs"
#line 360 "ProbabilityModule.cs"
                        double* csharp2cuda_temp_68 = &(maximum);
#line 360 "ProbabilityModule.cs"
                        double csharp2cuda_temp_69 = (a)[index];
                        (*(csharp2cuda_temp_68) = mathblocks_maximum(maximum, csharp2cuda_temp_69));
#line 359 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_66 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_66));
                    }
                }
#line 361 "ProbabilityModule.cs"
                {
#line 361 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 361 "ProbabilityModule.cs"
                        int csharp2cuda_temp_71 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_71))))
                            break;
#line 362 "ProbabilityModule.cs"
#line 362 "ProbabilityModule.cs"
                        double* csharp2cuda_temp_72 = &((result)[index]);
#line 362 "ProbabilityModule.cs"
                        double csharp2cuda_temp_73 = (a)[index];
                        (*(csharp2cuda_temp_72) = mathblocks_exponential(__dsub_rn(csharp2cuda_temp_73, maximum)));
#line 361 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_70 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                    }
                }
#line 363 "ProbabilityModule.cs"
                int csharp2cuda_temp_74 = (first)->count;
#line 363 "ProbabilityModule.cs"
                double total = mathblocks_compensated_sum(result, csharp2cuda_temp_74);
#line 364 "ProbabilityModule.cs"
                double scale = __ddiv_rn(1.0, total);
#line 365 "ProbabilityModule.cs"
                {
#line 365 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 365 "ProbabilityModule.cs"
                        int csharp2cuda_temp_76 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_76))))
                            break;
#line 366 "ProbabilityModule.cs"
#line 366 "ProbabilityModule.cs"
                        double* csharp2cuda_temp_77 = &((result)[index]);
#line 366 "ProbabilityModule.cs"
                        double csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
                        (*(csharp2cuda_temp_77) = __dmul_rn(csharp2cuda_temp_78, scale));
#line 365 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_75 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
                    }
                }
            }
#line 368 "ProbabilityModule.cs"
            {
#line 368 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 368 "ProbabilityModule.cs"
                    int csharp2cuda_temp_80 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_80))))
                        break;
#line 369 "ProbabilityModule.cs"
#line 369 "ProbabilityModule.cs"
                    double csharp2cuda_temp_81 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_81))))
                    {
#line 369 "ProbabilityModule.cs"
#line 369 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_82 = &((output)->valid);
                        (*(csharp2cuda_temp_82) = 0);
                    }
#line 368 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_79 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_79));
                }
            }
        }
#line 371 "ProbabilityModule.cs"
        return;
    }
#line 374 "ProbabilityModule.cs"
    if (((thread) != (0)))
    {
#line 375 "ProbabilityModule.cs"
        return;
    }
#line 377 "ProbabilityModule.cs"
#line 377 "ProbabilityModule.cs"
    bool csharp2cuda_temp_83;
#line 377 "ProbabilityModule.cs"
    if (!(((opcode) == (0))))
    {
#line 377 "ProbabilityModule.cs"
        csharp2cuda_temp_83 = ((opcode) == (1));
    }
    else
    {
#line 377 "ProbabilityModule.cs"
        csharp2cuda_temp_83 = true;
    }
#line 377 "ProbabilityModule.cs"
    bool csharp2cuda_temp_84;
#line 377 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_83))
    {
#line 377 "ProbabilityModule.cs"
        csharp2cuda_temp_84 = ((opcode) == (2));
    }
    else
    {
#line 377 "ProbabilityModule.cs"
        csharp2cuda_temp_84 = true;
    }
    if (csharp2cuda_temp_84)
#line 378 "ProbabilityModule.cs"
    {
#line 379 "ProbabilityModule.cs"
        int first_integer = 0;
#line 380 "ProbabilityModule.cs"
        int second_integer = 0;
#line 381 "ProbabilityModule.cs"
#line 381 "ProbabilityModule.cs"
        double csharp2cuda_temp_85 = (first)->scalar_value;
#line 381 "ProbabilityModule.cs"
        int* csharp2cuda_temp_86 = &(first_integer);
#line 381 "ProbabilityModule.cs"
        bool csharp2cuda_temp_87 = mathblocks_probability_integer(csharp2cuda_temp_85, csharp2cuda_temp_86);
#line 381 "ProbabilityModule.cs"
        bool csharp2cuda_temp_88;
#line 381 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_87))))
        {
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_88 = ((first_integer) < (0));
        }
        else
        {
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_88 = true;
        }
#line 381 "ProbabilityModule.cs"
        bool csharp2cuda_temp_89;
#line 381 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_88))
        {
#line 382 "ProbabilityModule.cs"
            bool csharp2cuda_temp_90;
#line 382 "ProbabilityModule.cs"
            if (((opcode) != (2)))
            {
#line 382 "ProbabilityModule.cs"
                double csharp2cuda_temp_91 = (second)->scalar_value;
#line 382 "ProbabilityModule.cs"
                int* csharp2cuda_temp_92 = &(second_integer);
#line 382 "ProbabilityModule.cs"
                bool csharp2cuda_temp_93 = mathblocks_probability_integer(csharp2cuda_temp_91, csharp2cuda_temp_92);
#line 382 "ProbabilityModule.cs"
                csharp2cuda_temp_90 = (!(csharp2cuda_temp_93));
            }
            else
            {
#line 382 "ProbabilityModule.cs"
                csharp2cuda_temp_90 = false;
            }
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_89 = csharp2cuda_temp_90;
        }
        else
        {
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_89 = true;
        }
#line 381 "ProbabilityModule.cs"
        bool csharp2cuda_temp_94;
#line 381 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_89))
        {
#line 383 "ProbabilityModule.cs"
            bool csharp2cuda_temp_95;
#line 383 "ProbabilityModule.cs"
            if (((opcode) == (2)))
            {
#line 383 "ProbabilityModule.cs"
                csharp2cuda_temp_95 = ((first_integer) > (170));
            }
            else
            {
#line 383 "ProbabilityModule.cs"
                csharp2cuda_temp_95 = false;
            }
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_94 = csharp2cuda_temp_95;
        }
        else
        {
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_94 = true;
        }
#line 381 "ProbabilityModule.cs"
        bool csharp2cuda_temp_96;
#line 381 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_94))
        {
#line 384 "ProbabilityModule.cs"
            bool csharp2cuda_temp_97;
#line 384 "ProbabilityModule.cs"
            if (((opcode) == (0)))
            {
#line 384 "ProbabilityModule.cs"
                bool csharp2cuda_temp_98;
#line 384 "ProbabilityModule.cs"
                if (!(((first_integer) <= (second_integer))))
                {
#line 384 "ProbabilityModule.cs"
                    csharp2cuda_temp_98 = ((second_integer) < (0));
                }
                else
                {
#line 384 "ProbabilityModule.cs"
                    csharp2cuda_temp_98 = true;
                }
#line 384 "ProbabilityModule.cs"
                csharp2cuda_temp_97 = csharp2cuda_temp_98;
            }
            else
            {
#line 384 "ProbabilityModule.cs"
                csharp2cuda_temp_97 = false;
            }
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_96 = csharp2cuda_temp_97;
        }
        else
        {
#line 381 "ProbabilityModule.cs"
            csharp2cuda_temp_96 = true;
        }
        if (csharp2cuda_temp_96)
#line 385 "ProbabilityModule.cs"
        {
#line 386 "ProbabilityModule.cs"
#line 386 "ProbabilityModule.cs"
            int* csharp2cuda_temp_99 = &((output)->valid);
            (*(csharp2cuda_temp_99) = 0);
#line 387 "ProbabilityModule.cs"
            return;
        }
#line 389 "ProbabilityModule.cs"
        if (((opcode) == (0)))
#line 390 "ProbabilityModule.cs"
        {
#line 391 "ProbabilityModule.cs"
#line 391 "ProbabilityModule.cs"
            double* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 391 "ProbabilityModule.cs"
            double csharp2cuda_temp_101 = __ddiv_rn(((double)(csharp2cuda_i32_sub(first_integer, second_integer))), ((double)(csharp2cuda_i32_add(first_integer, second_integer))));
            (*(csharp2cuda_temp_100) = __dmul_rn(csharp2cuda_temp_101, mathblocks_probability_binomial(csharp2cuda_i32_add(first_integer, second_integer), second_integer)));
        }
        else
        {
#line 395 "ProbabilityModule.cs"
            if (((opcode) == (1)))
#line 396 "ProbabilityModule.cs"
            {
#line 397 "ProbabilityModule.cs"
#line 397 "ProbabilityModule.cs"
                double* csharp2cuda_temp_102 = &((output)->scalar_value);
                (*(csharp2cuda_temp_102) = mathblocks_probability_binomial(first_integer, second_integer));
            }
            else
#line 400 "ProbabilityModule.cs"
            {
#line 401 "ProbabilityModule.cs"
                double factorial = 1.0;
#line 402 "ProbabilityModule.cs"
                {
#line 402 "ProbabilityModule.cs"
                    int index = 2;
                    while (true)
                    {
                        if (!(((index) <= (first_integer))))
                            break;
#line 402 "ProbabilityModule.cs"
#line 402 "ProbabilityModule.cs"
                        double* csharp2cuda_temp_104 = &(factorial);
#line 402 "ProbabilityModule.cs"
                        double csharp2cuda_temp_105 = *(csharp2cuda_temp_104);
                        (*(csharp2cuda_temp_104) = __dmul_rn(csharp2cuda_temp_105, ((double)(index))));
#line 402 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_103 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_103));
                    }
                }
#line 403 "ProbabilityModule.cs"
#line 403 "ProbabilityModule.cs"
                double* csharp2cuda_temp_106 = &((output)->scalar_value);
                (*(csharp2cuda_temp_106) = factorial);
            }
        }
#line 405 "ProbabilityModule.cs"
#line 405 "ProbabilityModule.cs"
        double csharp2cuda_temp_107 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_107))))
        {
#line 405 "ProbabilityModule.cs"
#line 405 "ProbabilityModule.cs"
            int* csharp2cuda_temp_108 = &((output)->valid);
            (*(csharp2cuda_temp_108) = 0);
        }
#line 406 "ProbabilityModule.cs"
        return;
    }
#line 409 "ProbabilityModule.cs"
#line 409 "ProbabilityModule.cs"
    bool csharp2cuda_temp_109;
#line 409 "ProbabilityModule.cs"
    if (((opcode) >= (4)))
    {
#line 409 "ProbabilityModule.cs"
        csharp2cuda_temp_109 = ((opcode) <= (16));
    }
    else
    {
#line 409 "ProbabilityModule.cs"
        csharp2cuda_temp_109 = false;
    }
    if (csharp2cuda_temp_109)
#line 410 "ProbabilityModule.cs"
    {
#line 411 "ProbabilityModule.cs"
        bool csharp2cuda_temp_110;
#line 411 "ProbabilityModule.cs"
        if (((opcode) == (12)))
        {
#line 412 "ProbabilityModule.cs"
            int csharp2cuda_temp_111 = (first)->count;
#line 411 "ProbabilityModule.cs"
            csharp2cuda_temp_110 = mathblocks_probability_distribution(a, csharp2cuda_temp_111);
        }
        else
        {
#line 413 "ProbabilityModule.cs"
            int csharp2cuda_temp_112 = (first)->count;
#line 411 "ProbabilityModule.cs"
            csharp2cuda_temp_110 = mathblocks_probability_distribution(a, csharp2cuda_temp_112);
        }
#line 411 "ProbabilityModule.cs"
        bool first_distribution = csharp2cuda_temp_110;
#line 414 "ProbabilityModule.cs"
        bool csharp2cuda_temp_113;
#line 414 "ProbabilityModule.cs"
        if (!(((opcode) == (4))))
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_113 = ((opcode) == (7));
        }
        else
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_113 = true;
        }
#line 414 "ProbabilityModule.cs"
        bool csharp2cuda_temp_114;
#line 414 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_113))
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_114 = ((opcode) == (9));
        }
        else
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_114 = true;
        }
#line 414 "ProbabilityModule.cs"
        bool csharp2cuda_temp_115;
#line 414 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_114))
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_115 = ((opcode) == (10));
        }
        else
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_115 = true;
        }
#line 414 "ProbabilityModule.cs"
        bool csharp2cuda_temp_116;
#line 414 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_115))
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_116 = ((opcode) == (11));
        }
        else
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_116 = true;
        }
#line 414 "ProbabilityModule.cs"
        bool csharp2cuda_temp_117;
#line 414 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_116))
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_117 = ((opcode) == (15));
        }
        else
        {
#line 414 "ProbabilityModule.cs"
            csharp2cuda_temp_117 = true;
        }
#line 414 "ProbabilityModule.cs"
        bool pair = csharp2cuda_temp_117;
#line 416 "ProbabilityModule.cs"
#line 416 "ProbabilityModule.cs"
        bool csharp2cuda_temp_118;
#line 416 "ProbabilityModule.cs"
        if (!((!(first_distribution))))
        {
#line 416 "ProbabilityModule.cs"
            bool csharp2cuda_temp_119;
#line 416 "ProbabilityModule.cs"
            if (pair)
            {
#line 417 "ProbabilityModule.cs"
                int csharp2cuda_temp_120 = (first)->count;
#line 417 "ProbabilityModule.cs"
                int csharp2cuda_temp_121 = (second)->count;
#line 417 "ProbabilityModule.cs"
                bool csharp2cuda_temp_122;
#line 417 "ProbabilityModule.cs"
                if (!(((csharp2cuda_temp_120) != (csharp2cuda_temp_121))))
                {
#line 417 "ProbabilityModule.cs"
                    int csharp2cuda_temp_123 = (second)->count;
#line 417 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_124 = mathblocks_probability_distribution(b, csharp2cuda_temp_123);
#line 417 "ProbabilityModule.cs"
                    csharp2cuda_temp_122 = (!(csharp2cuda_temp_124));
                }
                else
                {
#line 417 "ProbabilityModule.cs"
                    csharp2cuda_temp_122 = true;
                }
#line 416 "ProbabilityModule.cs"
                csharp2cuda_temp_119 = csharp2cuda_temp_122;
            }
            else
            {
#line 416 "ProbabilityModule.cs"
                csharp2cuda_temp_119 = false;
            }
#line 416 "ProbabilityModule.cs"
            csharp2cuda_temp_118 = csharp2cuda_temp_119;
        }
        else
        {
#line 416 "ProbabilityModule.cs"
            csharp2cuda_temp_118 = true;
        }
        if (csharp2cuda_temp_118)
#line 418 "ProbabilityModule.cs"
        {
#line 419 "ProbabilityModule.cs"
#line 419 "ProbabilityModule.cs"
            int* csharp2cuda_temp_125 = &((output)->valid);
            (*(csharp2cuda_temp_125) = 0);
#line 420 "ProbabilityModule.cs"
            return;
        }
#line 422 "ProbabilityModule.cs"
        double value = 0.0;
#line 423 "ProbabilityModule.cs"
        if (((opcode) == (4)))
#line 424 "ProbabilityModule.cs"
        {
#line 425 "ProbabilityModule.cs"
            {
#line 425 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 425 "ProbabilityModule.cs"
                    int csharp2cuda_temp_127 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_127))))
                        break;
#line 426 "ProbabilityModule.cs"
#line 426 "ProbabilityModule.cs"
                    double* csharp2cuda_temp_128 = &(value);
#line 426 "ProbabilityModule.cs"
                    double csharp2cuda_temp_129 = *(csharp2cuda_temp_128);
#line 426 "ProbabilityModule.cs"
                    double csharp2cuda_temp_130 = (a)[index];
#line 426 "ProbabilityModule.cs"
                    double csharp2cuda_temp_131 = (b)[index];
                    (*(csharp2cuda_temp_128) = __dadd_rn(csharp2cuda_temp_129, mathblocks_square_root(__dmul_rn(csharp2cuda_temp_130, csharp2cuda_temp_131))));
#line 425 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_126 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_126));
                }
            }
        }
        else
        {
#line 428 "ProbabilityModule.cs"
            if (((opcode) == (5)))
#line 429 "ProbabilityModule.cs"
            {
#line 430 "ProbabilityModule.cs"
#line 430 "ProbabilityModule.cs"
                double* csharp2cuda_temp_132 = &(value);
#line 430 "ProbabilityModule.cs"
                int csharp2cuda_temp_133 = (first)->count;
#line 430 "ProbabilityModule.cs"
                double csharp2cuda_temp_134 = mathblocks_probability_entropy(a, csharp2cuda_temp_133);
#line 430 "ProbabilityModule.cs"
                double csharp2cuda_temp_135 = __ddiv_rn(csharp2cuda_temp_134, mathblocks_natural_logarithm(2.0));
                (*(csharp2cuda_temp_132) = csharp2cuda_temp_135);
            }
            else
            {
#line 433 "ProbabilityModule.cs"
                if (((opcode) == (6)))
#line 434 "ProbabilityModule.cs"
                {
#line 435 "ProbabilityModule.cs"
                    int first_count = 0;
#line 436 "ProbabilityModule.cs"
                    int second_count = 0;
#line 437 "ProbabilityModule.cs"
                    int condition_count = 0;
#line 438 "ProbabilityModule.cs"
#line 438 "ProbabilityModule.cs"
                    double csharp2cuda_temp_136 = (second)->scalar_value;
#line 438 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_137 = &(first_count);
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_138 = mathblocks_probability_integer(csharp2cuda_temp_136, csharp2cuda_temp_137);
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_139;
#line 438 "ProbabilityModule.cs"
                    if (!((!(csharp2cuda_temp_138))))
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_139 = ((first_count) <= (0));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_139 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_140;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_139))
                    {
#line 439 "ProbabilityModule.cs"
                        double csharp2cuda_temp_141 = (third)->scalar_value;
#line 439 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_142 = &(second_count);
#line 439 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_143 = mathblocks_probability_integer(csharp2cuda_temp_141, csharp2cuda_temp_142);
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_140 = (!(csharp2cuda_temp_143));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_140 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_144;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_140))
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_144 = ((second_count) <= (0));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_144 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_145;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_144))
                    {
#line 440 "ProbabilityModule.cs"
                        double csharp2cuda_temp_146 = (fourth)->scalar_value;
#line 440 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_147 = &(condition_count);
#line 440 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_148 = mathblocks_probability_integer(csharp2cuda_temp_146, csharp2cuda_temp_147);
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_145 = (!(csharp2cuda_temp_148));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_145 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_149;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_145))
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_149 = ((condition_count) <= (0));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_149 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_150;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_149))
                    {
#line 441 "ProbabilityModule.cs"
                        int csharp2cuda_temp_151 = (first)->count;
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_150 = ((csharp2cuda_i64_mul(((long long)(first_count)), ((long long)(second_count)))) > (((long long)(csharp2cuda_temp_151))));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_150 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_152;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_150))
                    {
#line 442 "ProbabilityModule.cs"
                        int csharp2cuda_temp_153 = (first)->count;
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_152 = ((csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(first_count)), ((long long)(second_count))), ((long long)(condition_count)))) != (((long long)(csharp2cuda_temp_153))));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_152 = true;
                    }
#line 438 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_154;
#line 438 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_152))
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_154 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 438 "ProbabilityModule.cs"
                        csharp2cuda_temp_154 = true;
                    }
                    if (csharp2cuda_temp_154)
#line 443 "ProbabilityModule.cs"
                    {
#line 444 "ProbabilityModule.cs"
#line 444 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_155 = &((output)->valid);
                        (*(csharp2cuda_temp_155) = 0);
#line 445 "ProbabilityModule.cs"
                        return;
                    }
#line 447 "ProbabilityModule.cs"
                    int first_condition_count = csharp2cuda_i32_mul(first_count, condition_count);
#line 448 "ProbabilityModule.cs"
                    int second_condition_count = csharp2cuda_i32_mul(second_count, condition_count);
#line 449 "ProbabilityModule.cs"
                    double* first_condition = scratch;
#line 450 "ProbabilityModule.cs"
                    double* second_condition = csharp2cuda_pointer_add(first_condition, first_condition_count);
#line 451 "ProbabilityModule.cs"
                    double* condition = csharp2cuda_pointer_add(second_condition, second_condition_count);
#line 452 "ProbabilityModule.cs"
                    {
#line 452 "ProbabilityModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_add(csharp2cuda_i32_add(first_condition_count, second_condition_count), condition_count)))))
                                break;
#line 453 "ProbabilityModule.cs"
#line 453 "ProbabilityModule.cs"
                            double* csharp2cuda_temp_157 = &((scratch)[index]);
                            (*(csharp2cuda_temp_157) = 0.0);
#line 452 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_156 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_156));
                        }
                    }
#line 454 "ProbabilityModule.cs"
                    {
#line 454 "ProbabilityModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (first_count))))
                                break;
#line 455 "ProbabilityModule.cs"
                            {
#line 455 "ProbabilityModule.cs"
                                int second_index = 0;
                                while (true)
                                {
                                    if (!(((second_index) < (second_count))))
                                        break;
#line 456 "ProbabilityModule.cs"
                                    {
#line 456 "ProbabilityModule.cs"
                                        int state = 0;
                                        while (true)
                                        {
                                            if (!(((state) < (condition_count))))
                                                break;
#line 457 "ProbabilityModule.cs"
                                            {
#line 458 "ProbabilityModule.cs"
                                                double probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, second_count), second_index), condition_count), state)];
#line 460 "ProbabilityModule.cs"
#line 460 "ProbabilityModule.cs"
                                                double* csharp2cuda_temp_161 = &((first_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, condition_count), state)]);
#line 460 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_162 = *(csharp2cuda_temp_161);
                                                (*(csharp2cuda_temp_161) = __dadd_rn(csharp2cuda_temp_162, probability));
#line 461 "ProbabilityModule.cs"
#line 461 "ProbabilityModule.cs"
                                                double* csharp2cuda_temp_163 = &((second_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, condition_count), state)]);
#line 461 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_164 = *(csharp2cuda_temp_163);
                                                (*(csharp2cuda_temp_163) = __dadd_rn(csharp2cuda_temp_164, probability));
#line 462 "ProbabilityModule.cs"
#line 462 "ProbabilityModule.cs"
                                                double* csharp2cuda_temp_165 = &((condition)[state]);
#line 462 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
                                                (*(csharp2cuda_temp_165) = __dadd_rn(csharp2cuda_temp_166, probability));
                                            }
#line 456 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_160 = &(state);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                                        }
                                    }
#line 455 "ProbabilityModule.cs"
                                    int* csharp2cuda_temp_159 = &(second_index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                                }
                            }
#line 454 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_158 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                        }
                    }
#line 464 "ProbabilityModule.cs"
                    {
#line 464 "ProbabilityModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (first_count))))
                                break;
#line 465 "ProbabilityModule.cs"
                            {
#line 465 "ProbabilityModule.cs"
                                int second_index = 0;
                                while (true)
                                {
                                    if (!(((second_index) < (second_count))))
                                        break;
#line 466 "ProbabilityModule.cs"
                                    {
#line 466 "ProbabilityModule.cs"
                                        int state = 0;
                                        while (true)
                                        {
                                            if (!(((state) < (condition_count))))
                                                break;
#line 467 "ProbabilityModule.cs"
                                            {
#line 468 "ProbabilityModule.cs"
                                                double probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, second_count), second_index), condition_count), state)];
#line 470 "ProbabilityModule.cs"
                                                if (((probability) == (0.0)))
                                                {
#line 470 "ProbabilityModule.cs"
                                                    goto csharp2cuda_for_continue_16;
                                                }
#line 471 "ProbabilityModule.cs"
#line 471 "ProbabilityModule.cs"
                                                double* csharp2cuda_temp_170 = &(value);
#line 471 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_171 = *(csharp2cuda_temp_170);
#line 472 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_172 = (condition)[state];
#line 473 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_173 = (first_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, condition_count), state)];
#line 474 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_174 = (second_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, condition_count), state)];
#line 472 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_175 = __ddiv_rn(__dmul_rn(probability, csharp2cuda_temp_172), __dmul_rn(csharp2cuda_temp_173, csharp2cuda_temp_174));
                                                (*(csharp2cuda_temp_170) = __dadd_rn(csharp2cuda_temp_171, __dmul_rn(probability, mathblocks_natural_logarithm(csharp2cuda_temp_175))));
                                            }
                                            csharp2cuda_for_continue_16:
#line 466 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_169 = &(state);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                                        }
                                    }
#line 465 "ProbabilityModule.cs"
                                    int* csharp2cuda_temp_168 = &(second_index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_168));
                                }
                            }
#line 464 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_167 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_167));
                        }
                    }
                }
                else
                {
#line 477 "ProbabilityModule.cs"
                    if (((opcode) == (7)))
#line 478 "ProbabilityModule.cs"
                    {
#line 479 "ProbabilityModule.cs"
                        {
#line 479 "ProbabilityModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 479 "ProbabilityModule.cs"
                                int csharp2cuda_temp_177 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_177))))
                                    break;
#line 480 "ProbabilityModule.cs"
                                {
#line 481 "ProbabilityModule.cs"
#line 481 "ProbabilityModule.cs"
                                    double csharp2cuda_temp_178 = (a)[index];
#line 481 "ProbabilityModule.cs"
                                    bool csharp2cuda_temp_179;
#line 481 "ProbabilityModule.cs"
                                    if (((csharp2cuda_temp_178) > (0.0)))
                                    {
#line 481 "ProbabilityModule.cs"
                                        double csharp2cuda_temp_180 = (b)[index];
#line 481 "ProbabilityModule.cs"
                                        csharp2cuda_temp_179 = ((csharp2cuda_temp_180) == (0.0));
                                    }
                                    else
                                    {
#line 481 "ProbabilityModule.cs"
                                        csharp2cuda_temp_179 = false;
                                    }
                                    if (csharp2cuda_temp_179)
#line 482 "ProbabilityModule.cs"
                                    {
#line 483 "ProbabilityModule.cs"
#line 483 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_181 = &((output)->valid);
                                        (*(csharp2cuda_temp_181) = 0);
#line 484 "ProbabilityModule.cs"
                                        return;
                                    }
#line 486 "ProbabilityModule.cs"
#line 486 "ProbabilityModule.cs"
                                    double csharp2cuda_temp_182 = (a)[index];
                                    if (((csharp2cuda_temp_182) > (0.0)))
                                    {
#line 487 "ProbabilityModule.cs"
#line 487 "ProbabilityModule.cs"
                                        double* csharp2cuda_temp_183 = &(value);
#line 487 "ProbabilityModule.cs"
                                        double csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
#line 487 "ProbabilityModule.cs"
                                        double csharp2cuda_temp_185 = (a)[index];
#line 487 "ProbabilityModule.cs"
                                        double csharp2cuda_temp_186 = (b)[index];
                                        (*(csharp2cuda_temp_183) = __dsub_rn(csharp2cuda_temp_184, __dmul_rn(csharp2cuda_temp_185, mathblocks_natural_logarithm(csharp2cuda_temp_186))));
                                    }
                                }
#line 479 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_176 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_176));
                            }
                        }
                    }
                    else
                    {
#line 490 "ProbabilityModule.cs"
                        if (((opcode) == (8)))
#line 491 "ProbabilityModule.cs"
                        {
#line 492 "ProbabilityModule.cs"
#line 492 "ProbabilityModule.cs"
                            double* csharp2cuda_temp_187 = &(value);
#line 492 "ProbabilityModule.cs"
                            int csharp2cuda_temp_188 = (first)->count;
                            (*(csharp2cuda_temp_187) = __dsub_rn(1.0, mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_188)));
                        }
                        else
                        {
#line 494 "ProbabilityModule.cs"
                            if (((opcode) == (9)))
#line 495 "ProbabilityModule.cs"
                            {
#line 496 "ProbabilityModule.cs"
                                {
#line 496 "ProbabilityModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 496 "ProbabilityModule.cs"
                                        int csharp2cuda_temp_190 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_190))))
                                            break;
#line 497 "ProbabilityModule.cs"
                                        {
#line 498 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_191 = (a)[index];
#line 498 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_192 = (b)[index];
#line 498 "ProbabilityModule.cs"
                                            double difference = __dsub_rn(mathblocks_square_root(csharp2cuda_temp_191), mathblocks_square_root(csharp2cuda_temp_192));
#line 499 "ProbabilityModule.cs"
#line 499 "ProbabilityModule.cs"
                                            double* csharp2cuda_temp_193 = &(value);
#line 499 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_194 = *(csharp2cuda_temp_193);
                                            (*(csharp2cuda_temp_193) = __dadd_rn(csharp2cuda_temp_194, __dmul_rn(difference, difference)));
                                        }
#line 496 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_189 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_189));
                                    }
                                }
#line 501 "ProbabilityModule.cs"
#line 501 "ProbabilityModule.cs"
                                double* csharp2cuda_temp_195 = &(value);
#line 501 "ProbabilityModule.cs"
                                double csharp2cuda_temp_196 = __ddiv_rn(value, 2.0);
                                (*(csharp2cuda_temp_195) = mathblocks_square_root(csharp2cuda_temp_196));
                            }
                            else
                            {
#line 503 "ProbabilityModule.cs"
                                if (((opcode) == (10)))
#line 504 "ProbabilityModule.cs"
                                {
#line 505 "ProbabilityModule.cs"
                                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 506 "ProbabilityModule.cs"
                                    {
#line 507 "ProbabilityModule.cs"
#line 507 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_197 = &((output)->valid);
                                        (*(csharp2cuda_temp_197) = 0);
#line 508 "ProbabilityModule.cs"
                                        return;
                                    }
#line 510 "ProbabilityModule.cs"
                                    {
#line 510 "ProbabilityModule.cs"
                                        int index = 0;
                                        while (true)
                                        {
#line 510 "ProbabilityModule.cs"
                                            int csharp2cuda_temp_199 = (first)->count;
                                            if (!(((index) < (csharp2cuda_temp_199))))
                                                break;
#line 511 "ProbabilityModule.cs"
#line 511 "ProbabilityModule.cs"
                                            double* csharp2cuda_temp_200 = &((scratch)[index]);
#line 511 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_201 = (a)[index];
#line 511 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_202 = (b)[index];
#line 511 "ProbabilityModule.cs"
                                            double csharp2cuda_temp_203 = __ddiv_rn(__dadd_rn(csharp2cuda_temp_201, csharp2cuda_temp_202), 2.0);
                                            (*(csharp2cuda_temp_200) = csharp2cuda_temp_203);
#line 510 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_198 = &(index);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_198));
                                        }
                                    }
#line 512 "ProbabilityModule.cs"
#line 512 "ProbabilityModule.cs"
                                    double* csharp2cuda_temp_204 = &(value);
#line 512 "ProbabilityModule.cs"
                                    int csharp2cuda_temp_205 = (first)->count;
#line 512 "ProbabilityModule.cs"
                                    double csharp2cuda_temp_206 = mathblocks_probability_kl(a, scratch, csharp2cuda_temp_205);
#line 513 "ProbabilityModule.cs"
                                    int csharp2cuda_temp_207 = (first)->count;
#line 513 "ProbabilityModule.cs"
                                    double csharp2cuda_temp_208 = mathblocks_probability_kl(b, scratch, csharp2cuda_temp_207);
                                    (*(csharp2cuda_temp_204) = __dmul_rn(0.5, __dadd_rn(csharp2cuda_temp_206, csharp2cuda_temp_208)));
                                }
                                else
                                {
#line 515 "ProbabilityModule.cs"
                                    if (((opcode) == (11)))
#line 516 "ProbabilityModule.cs"
                                    {
#line 517 "ProbabilityModule.cs"
                                        {
#line 517 "ProbabilityModule.cs"
                                            int index = 0;
                                            while (true)
                                            {
#line 517 "ProbabilityModule.cs"
                                                int csharp2cuda_temp_210 = (first)->count;
                                                if (!(((index) < (csharp2cuda_temp_210))))
                                                    break;
#line 518 "ProbabilityModule.cs"
#line 518 "ProbabilityModule.cs"
                                                double csharp2cuda_temp_211 = (a)[index];
#line 518 "ProbabilityModule.cs"
                                                bool csharp2cuda_temp_212;
#line 518 "ProbabilityModule.cs"
                                                if (((csharp2cuda_temp_211) > (0.0)))
                                                {
#line 518 "ProbabilityModule.cs"
                                                    double csharp2cuda_temp_213 = (b)[index];
#line 518 "ProbabilityModule.cs"
                                                    csharp2cuda_temp_212 = ((csharp2cuda_temp_213) == (0.0));
                                                }
                                                else
                                                {
#line 518 "ProbabilityModule.cs"
                                                    csharp2cuda_temp_212 = false;
                                                }
                                                if (csharp2cuda_temp_212)
#line 519 "ProbabilityModule.cs"
                                                {
#line 520 "ProbabilityModule.cs"
#line 520 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_214 = &((output)->valid);
                                                    (*(csharp2cuda_temp_214) = 0);
#line 521 "ProbabilityModule.cs"
                                                    return;
                                                }
#line 517 "ProbabilityModule.cs"
                                                int* csharp2cuda_temp_209 = &(index);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_209));
                                            }
                                        }
#line 523 "ProbabilityModule.cs"
#line 523 "ProbabilityModule.cs"
                                        double* csharp2cuda_temp_215 = &(value);
#line 523 "ProbabilityModule.cs"
                                        int csharp2cuda_temp_216 = (first)->count;
#line 523 "ProbabilityModule.cs"
                                        double csharp2cuda_temp_217 = mathblocks_probability_kl(a, b, csharp2cuda_temp_216);
                                        (*(csharp2cuda_temp_215) = csharp2cuda_temp_217);
                                    }
                                    else
                                    {
#line 525 "ProbabilityModule.cs"
                                        if (((opcode) == (12)))
#line 526 "ProbabilityModule.cs"
                                        {
#line 527 "ProbabilityModule.cs"
                                            int rows = (first)->rows;
#line 528 "ProbabilityModule.cs"
                                            int columns = (first)->columns;
#line 529 "ProbabilityModule.cs"
                                            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 530 "ProbabilityModule.cs"
                                            {
#line 531 "ProbabilityModule.cs"
#line 531 "ProbabilityModule.cs"
                                                int* csharp2cuda_temp_218 = &((output)->valid);
                                                (*(csharp2cuda_temp_218) = 0);
#line 532 "ProbabilityModule.cs"
                                                return;
                                            }
#line 534 "ProbabilityModule.cs"
                                            double* row_totals = scratch;
#line 535 "ProbabilityModule.cs"
                                            double* column_totals = csharp2cuda_pointer_add(scratch, rows);
#line 536 "ProbabilityModule.cs"
                                            {
#line 536 "ProbabilityModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
                                                    if (!(((index) < (csharp2cuda_i32_add(rows, columns)))))
                                                        break;
#line 536 "ProbabilityModule.cs"
#line 536 "ProbabilityModule.cs"
                                                    double* csharp2cuda_temp_220 = &((scratch)[index]);
                                                    (*(csharp2cuda_temp_220) = 0.0);
#line 536 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_219 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_219));
                                                }
                                            }
#line 537 "ProbabilityModule.cs"
                                            {
#line 537 "ProbabilityModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 538 "ProbabilityModule.cs"
                                                    {
#line 538 "ProbabilityModule.cs"
                                                        int column = 0;
                                                        while (true)
                                                        {
                                                            if (!(((column) < (columns))))
                                                                break;
#line 539 "ProbabilityModule.cs"
                                                            {
#line 540 "ProbabilityModule.cs"
                                                                double probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 541 "ProbabilityModule.cs"
#line 541 "ProbabilityModule.cs"
                                                                double* csharp2cuda_temp_223 = &((row_totals)[row]);
#line 541 "ProbabilityModule.cs"
                                                                double csharp2cuda_temp_224 = *(csharp2cuda_temp_223);
                                                                (*(csharp2cuda_temp_223) = __dadd_rn(csharp2cuda_temp_224, probability));
#line 542 "ProbabilityModule.cs"
#line 542 "ProbabilityModule.cs"
                                                                double* csharp2cuda_temp_225 = &((column_totals)[column]);
#line 542 "ProbabilityModule.cs"
                                                                double csharp2cuda_temp_226 = *(csharp2cuda_temp_225);
                                                                (*(csharp2cuda_temp_225) = __dadd_rn(csharp2cuda_temp_226, probability));
                                                            }
#line 538 "ProbabilityModule.cs"
                                                            int* csharp2cuda_temp_222 = &(column);
                                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_222));
                                                        }
                                                    }
#line 537 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_221 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_221));
                                                }
                                            }
#line 544 "ProbabilityModule.cs"
                                            {
#line 544 "ProbabilityModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 545 "ProbabilityModule.cs"
                                                    {
#line 545 "ProbabilityModule.cs"
                                                        int column = 0;
                                                        while (true)
                                                        {
                                                            if (!(((column) < (columns))))
                                                                break;
#line 546 "ProbabilityModule.cs"
                                                            {
#line 547 "ProbabilityModule.cs"
                                                                double probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 548 "ProbabilityModule.cs"
                                                                if (((probability) > (0.0)))
                                                                {
#line 549 "ProbabilityModule.cs"
#line 549 "ProbabilityModule.cs"
                                                                    double* csharp2cuda_temp_229 = &(value);
#line 549 "ProbabilityModule.cs"
                                                                    double csharp2cuda_temp_230 = *(csharp2cuda_temp_229);
#line 550 "ProbabilityModule.cs"
                                                                    double csharp2cuda_temp_231 = (row_totals)[row];
#line 550 "ProbabilityModule.cs"
                                                                    double csharp2cuda_temp_232 = (column_totals)[column];
#line 550 "ProbabilityModule.cs"
                                                                    double csharp2cuda_temp_233 = __ddiv_rn(probability, __dmul_rn(csharp2cuda_temp_231, csharp2cuda_temp_232));
                                                                    (*(csharp2cuda_temp_229) = __dadd_rn(csharp2cuda_temp_230, __dmul_rn(probability, mathblocks_natural_logarithm(csharp2cuda_temp_233))));
                                                                }
                                                            }
#line 545 "ProbabilityModule.cs"
                                                            int* csharp2cuda_temp_228 = &(column);
                                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
                                                        }
                                                    }
#line 544 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_227 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
                                                }
                                            }
                                        }
                                        else
                                        {
#line 553 "ProbabilityModule.cs"
#line 553 "ProbabilityModule.cs"
                                            bool csharp2cuda_temp_234;
#line 553 "ProbabilityModule.cs"
                                            if (!(((opcode) == (13))))
                                            {
#line 553 "ProbabilityModule.cs"
                                                csharp2cuda_temp_234 = ((opcode) == (16));
                                            }
                                            else
                                            {
#line 553 "ProbabilityModule.cs"
                                                csharp2cuda_temp_234 = true;
                                            }
                                            if (csharp2cuda_temp_234)
#line 554 "ProbabilityModule.cs"
                                            {
#line 555 "ProbabilityModule.cs"
                                                double order = (second)->scalar_value;
#line 556 "ProbabilityModule.cs"
                                                if (((order) <= (0.0)))
#line 557 "ProbabilityModule.cs"
                                                {
#line 558 "ProbabilityModule.cs"
#line 558 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_235 = &((output)->valid);
                                                    (*(csharp2cuda_temp_235) = 0);
#line 559 "ProbabilityModule.cs"
                                                    return;
                                                }
#line 561 "ProbabilityModule.cs"
                                                if (((order) == (1.0)))
#line 562 "ProbabilityModule.cs"
                                                {
#line 563 "ProbabilityModule.cs"
#line 563 "ProbabilityModule.cs"
                                                    double* csharp2cuda_temp_236 = &(value);
#line 563 "ProbabilityModule.cs"
                                                    int csharp2cuda_temp_237 = (first)->count;
#line 563 "ProbabilityModule.cs"
                                                    double csharp2cuda_temp_238 = mathblocks_probability_entropy(a, csharp2cuda_temp_237);
                                                    (*(csharp2cuda_temp_236) = csharp2cuda_temp_238);
                                                }
                                                else
#line 566 "ProbabilityModule.cs"
                                                {
#line 567 "ProbabilityModule.cs"
                                                    double sum = 0.0;
#line 568 "ProbabilityModule.cs"
                                                    {
#line 568 "ProbabilityModule.cs"
                                                        int index = 0;
                                                        while (true)
                                                        {
#line 568 "ProbabilityModule.cs"
                                                            int csharp2cuda_temp_240 = (first)->count;
                                                            if (!(((index) < (csharp2cuda_temp_240))))
                                                                break;
#line 569 "ProbabilityModule.cs"
#line 569 "ProbabilityModule.cs"
                                                            double* csharp2cuda_temp_241 = &(sum);
#line 569 "ProbabilityModule.cs"
                                                            double csharp2cuda_temp_242 = *(csharp2cuda_temp_241);
#line 569 "ProbabilityModule.cs"
                                                            double csharp2cuda_temp_243 = (a)[index];
                                                            (*(csharp2cuda_temp_241) = __dadd_rn(csharp2cuda_temp_242, mathblocks_power(csharp2cuda_temp_243, order)));
#line 568 "ProbabilityModule.cs"
                                                            int* csharp2cuda_temp_239 = &(index);
                                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_239));
                                                        }
                                                    }
#line 570 "ProbabilityModule.cs"
#line 570 "ProbabilityModule.cs"
                                                    double* csharp2cuda_temp_244 = &(value);
#line 570 "ProbabilityModule.cs"
                                                    double csharp2cuda_temp_245;
#line 570 "ProbabilityModule.cs"
                                                    if (((opcode) == (13)))
                                                    {
#line 570 "ProbabilityModule.cs"
                                                        csharp2cuda_temp_245 = __ddiv_rn(mathblocks_natural_logarithm(sum), __dsub_rn(1.0, order));
                                                    }
                                                    else
                                                    {
#line 570 "ProbabilityModule.cs"
                                                        csharp2cuda_temp_245 = __ddiv_rn(__dsub_rn(1.0, sum), __dsub_rn(order, 1.0));
                                                    }
                                                    (*(csharp2cuda_temp_244) = csharp2cuda_temp_245);
                                                }
                                            }
                                            else
                                            {
#line 575 "ProbabilityModule.cs"
                                                if (((opcode) == (14)))
#line 576 "ProbabilityModule.cs"
                                                {
#line 577 "ProbabilityModule.cs"
#line 577 "ProbabilityModule.cs"
                                                    double* csharp2cuda_temp_246 = &(value);
#line 577 "ProbabilityModule.cs"
                                                    int csharp2cuda_temp_247 = (first)->count;
#line 577 "ProbabilityModule.cs"
                                                    double csharp2cuda_temp_248 = mathblocks_probability_entropy(a, csharp2cuda_temp_247);
                                                    (*(csharp2cuda_temp_246) = csharp2cuda_temp_248);
                                                }
                                                else
                                                {
#line 579 "ProbabilityModule.cs"
                                                    if (((opcode) == (15)))
#line 580 "ProbabilityModule.cs"
                                                    {
#line 581 "ProbabilityModule.cs"
                                                        {
#line 581 "ProbabilityModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
#line 581 "ProbabilityModule.cs"
                                                                int csharp2cuda_temp_250 = (first)->count;
                                                                if (!(((index) < (csharp2cuda_temp_250))))
                                                                    break;
#line 582 "ProbabilityModule.cs"
#line 582 "ProbabilityModule.cs"
                                                                double* csharp2cuda_temp_251 = &(value);
#line 582 "ProbabilityModule.cs"
                                                                double csharp2cuda_temp_252 = *(csharp2cuda_temp_251);
#line 582 "ProbabilityModule.cs"
                                                                double csharp2cuda_temp_253 = (a)[index];
#line 582 "ProbabilityModule.cs"
                                                                double csharp2cuda_temp_254 = (b)[index];
                                                                (*(csharp2cuda_temp_251) = __dadd_rn(csharp2cuda_temp_252, fabs(__dsub_rn(csharp2cuda_temp_253, csharp2cuda_temp_254))));
#line 581 "ProbabilityModule.cs"
                                                                int* csharp2cuda_temp_249 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_249));
                                                            }
                                                        }
#line 583 "ProbabilityModule.cs"
#line 583 "ProbabilityModule.cs"
                                                        double* csharp2cuda_temp_255 = &(value);
#line 583 "ProbabilityModule.cs"
                                                        double csharp2cuda_temp_256 = *(csharp2cuda_temp_255);
                                                        (*(csharp2cuda_temp_255) = __ddiv_rn(csharp2cuda_temp_256, 2.0));
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
#line 585 "ProbabilityModule.cs"
#line 585 "ProbabilityModule.cs"
        double* csharp2cuda_temp_257 = &((output)->scalar_value);
        (*(csharp2cuda_temp_257) = value);
#line 586 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 586 "ProbabilityModule.cs"
#line 586 "ProbabilityModule.cs"
            int* csharp2cuda_temp_258 = &((output)->valid);
            (*(csharp2cuda_temp_258) = 0);
        }
#line 587 "ProbabilityModule.cs"
        return;
    }
#line 590 "ProbabilityModule.cs"
    if (((opcode) == (17)))
#line 591 "ProbabilityModule.cs"
    {
#line 592 "ProbabilityModule.cs"
        double parameter = (second)->scalar_value;
#line 593 "ProbabilityModule.cs"
#line 593 "ProbabilityModule.cs"
        int csharp2cuda_temp_259 = (first)->count;
#line 593 "ProbabilityModule.cs"
        bool csharp2cuda_temp_260;
#line 593 "ProbabilityModule.cs"
        if (!(((csharp2cuda_temp_259) <= (0))))
        {
#line 593 "ProbabilityModule.cs"
            csharp2cuda_temp_260 = ((parameter) < (0.0));
        }
        else
        {
#line 593 "ProbabilityModule.cs"
            csharp2cuda_temp_260 = true;
        }
#line 593 "ProbabilityModule.cs"
        bool csharp2cuda_temp_261;
#line 593 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_260))
        {
#line 593 "ProbabilityModule.cs"
            csharp2cuda_temp_261 = ((parameter) > (1.0));
        }
        else
        {
#line 593 "ProbabilityModule.cs"
            csharp2cuda_temp_261 = true;
        }
        if (csharp2cuda_temp_261)
#line 594 "ProbabilityModule.cs"
        {
#line 595 "ProbabilityModule.cs"
#line 595 "ProbabilityModule.cs"
            int* csharp2cuda_temp_262 = &((output)->valid);
            (*(csharp2cuda_temp_262) = 0);
#line 596 "ProbabilityModule.cs"
            return;
        }
#line 598 "ProbabilityModule.cs"
        int csharp2cuda_temp_263 = (first)->count;
#line 598 "ProbabilityModule.cs"
        int degree = csharp2cuda_i32_sub(csharp2cuda_temp_263, 1);
#line 599 "ProbabilityModule.cs"
        double value = 0.0;
#line 600 "ProbabilityModule.cs"
        {
#line 600 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) <= (degree))))
                    break;
#line 601 "ProbabilityModule.cs"
#line 601 "ProbabilityModule.cs"
                double* csharp2cuda_temp_265 = &(value);
#line 601 "ProbabilityModule.cs"
                double csharp2cuda_temp_266 = *(csharp2cuda_temp_265);
#line 601 "ProbabilityModule.cs"
                double csharp2cuda_temp_267 = (a)[index];
                (*(csharp2cuda_temp_265) = __dadd_rn(csharp2cuda_temp_266, __dmul_rn(__dmul_rn(__dmul_rn(csharp2cuda_temp_267, mathblocks_probability_binomial(degree, index)), mathblocks_power(parameter, ((double)(index)))), mathblocks_power(__dsub_rn(1.0, parameter), ((double)(csharp2cuda_i32_sub(degree, index)))))));
#line 600 "ProbabilityModule.cs"
                int* csharp2cuda_temp_264 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_264));
            }
        }
#line 604 "ProbabilityModule.cs"
#line 604 "ProbabilityModule.cs"
        double* csharp2cuda_temp_268 = &((output)->scalar_value);
        (*(csharp2cuda_temp_268) = value);
#line 605 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 605 "ProbabilityModule.cs"
#line 605 "ProbabilityModule.cs"
            int* csharp2cuda_temp_269 = &((output)->valid);
            (*(csharp2cuda_temp_269) = 0);
        }
#line 606 "ProbabilityModule.cs"
        return;
    }
#line 609 "ProbabilityModule.cs"
    if (((opcode) == (18)))
#line 610 "ProbabilityModule.cs"
    {
#line 611 "ProbabilityModule.cs"
#line 611 "ProbabilityModule.cs"
        int csharp2cuda_temp_270 = (first)->count;
        if (((csharp2cuda_temp_270) != (4)))
#line 612 "ProbabilityModule.cs"
        {
#line 613 "ProbabilityModule.cs"
#line 613 "ProbabilityModule.cs"
            int* csharp2cuda_temp_271 = &((output)->valid);
            (*(csharp2cuda_temp_271) = 0);
#line 614 "ProbabilityModule.cs"
            return;
        }
#line 616 "ProbabilityModule.cs"
#line 616 "ProbabilityModule.cs"
        bool csharp2cuda_temp_272 = mathblocks_complex_shape(output, 3);
        if ((!(csharp2cuda_temp_272)))
        {
#line 617 "ProbabilityModule.cs"
            return;
        }
#line 618 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_273 = (output)->data_pointer;
#line 618 "ProbabilityModule.cs"
        MathBlockComplexValue* roots = ((MathBlockComplexValue*)(csharp2cuda_temp_273));
#line 619 "ProbabilityModule.cs"
        double constant = (a)[0];
#line 620 "ProbabilityModule.cs"
        double linear = (a)[1];
#line 621 "ProbabilityModule.cs"
        double quadratic = (a)[2];
#line 622 "ProbabilityModule.cs"
        double leading = (a)[3];
#line 623 "ProbabilityModule.cs"
        if (((leading) == (0.0)))
#line 624 "ProbabilityModule.cs"
        {
#line 625 "ProbabilityModule.cs"
#line 625 "ProbabilityModule.cs"
            int* csharp2cuda_temp_274 = &((output)->valid);
            (*(csharp2cuda_temp_274) = 0);
#line 626 "ProbabilityModule.cs"
            return;
        }
#line 628 "ProbabilityModule.cs"
        double normalized_a = __ddiv_rn(quadratic, leading);
#line 629 "ProbabilityModule.cs"
        double normalized_b = __ddiv_rn(linear, leading);
#line 630 "ProbabilityModule.cs"
        double normalized_c = __ddiv_rn(constant, leading);
#line 631 "ProbabilityModule.cs"
        double csharp2cuda_temp_275 = __ddiv_rn(__dmul_rn(normalized_a, normalized_a), 3.0);
#line 631 "ProbabilityModule.cs"
        double p = __dsub_rn(normalized_b, csharp2cuda_temp_275);
#line 632 "ProbabilityModule.cs"
        double csharp2cuda_temp_276 = __ddiv_rn(__dmul_rn(__dmul_rn(__dmul_rn(2.0, normalized_a), normalized_a), normalized_a), 27.0);
#line 633 "ProbabilityModule.cs"
        double csharp2cuda_temp_277 = __ddiv_rn(__dmul_rn(normalized_a, normalized_b), 3.0);
#line 632 "ProbabilityModule.cs"
        double q = __dadd_rn(__dsub_rn(csharp2cuda_temp_276, csharp2cuda_temp_277), normalized_c);
#line 635 "ProbabilityModule.cs"
        double csharp2cuda_temp_278 = __ddiv_rn(__dmul_rn(q, q), 4.0);
#line 635 "ProbabilityModule.cs"
        double csharp2cuda_temp_279 = __ddiv_rn(__dmul_rn(__dmul_rn(p, p), p), 27.0);
#line 634 "ProbabilityModule.cs"
        MathBlockComplexValue square_root = mathblocks_complex_square_root(mathblocks_complex_make(__dadd_rn(csharp2cuda_temp_278, csharp2cuda_temp_279), 0.0));
#line 637 "ProbabilityModule.cs"
        double csharp2cuda_temp_280 = __ddiv_rn((-(q)), 2.0);
#line 636 "ProbabilityModule.cs"
        MathBlockComplexValue u = mathblocks_probability_complex_cube_root(mathblocks_complex_add(mathblocks_complex_make(csharp2cuda_temp_280, 0.0), square_root));
#line 638 "ProbabilityModule.cs"
        double csharp2cuda_temp_281 = (u).real;
#line 638 "ProbabilityModule.cs"
        bool csharp2cuda_temp_282;
#line 638 "ProbabilityModule.cs"
        if (((csharp2cuda_temp_281) == (0.0)))
        {
#line 638 "ProbabilityModule.cs"
            double csharp2cuda_temp_283 = (u).imaginary;
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_282 = ((csharp2cuda_temp_283) == (0.0));
        }
        else
        {
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_282 = false;
        }
#line 638 "ProbabilityModule.cs"
        MathBlockComplexValue csharp2cuda_temp_284;
#line 638 "ProbabilityModule.cs"
        if (csharp2cuda_temp_282)
        {
#line 640 "ProbabilityModule.cs"
            double csharp2cuda_temp_285 = __ddiv_rn((-(q)), 2.0);
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_284 = mathblocks_probability_complex_cube_root(mathblocks_complex_subtract(mathblocks_complex_make(csharp2cuda_temp_285, 0.0), square_root));
        }
        else
        {
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_284 = mathblocks_complex_divide(mathblocks_complex_make((-(p)), 0.0), mathblocks_complex_multiply(mathblocks_complex_make(3.0, 0.0), u));
        }
#line 638 "ProbabilityModule.cs"
        MathBlockComplexValue v = csharp2cuda_temp_284;
#line 646 "ProbabilityModule.cs"
        double csharp2cuda_temp_286 = __ddiv_rn(mathblocks_square_root(3.0), 2.0);
#line 644 "ProbabilityModule.cs"
        MathBlockComplexValue omega = mathblocks_complex_make((-(0.5)), csharp2cuda_temp_286);
#line 647 "ProbabilityModule.cs"
#line 647 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_287 = &((roots)[0]);
#line 649 "ProbabilityModule.cs"
        double csharp2cuda_temp_288 = __ddiv_rn(normalized_a, 3.0);
        (*(csharp2cuda_temp_287) = mathblocks_complex_subtract(mathblocks_complex_add(u, v), mathblocks_complex_make(csharp2cuda_temp_288, 0.0)));
#line 650 "ProbabilityModule.cs"
#line 650 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_289 = &((roots)[1]);
#line 654 "ProbabilityModule.cs"
        double csharp2cuda_temp_290 = __ddiv_rn(normalized_a, 3.0);
        (*(csharp2cuda_temp_289) = mathblocks_complex_subtract(mathblocks_complex_add(mathblocks_complex_multiply(omega, u), mathblocks_complex_multiply(mathblocks_complex_conjugate(omega), v)), mathblocks_complex_make(csharp2cuda_temp_290, 0.0)));
#line 655 "ProbabilityModule.cs"
#line 655 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_291 = &((roots)[2]);
#line 659 "ProbabilityModule.cs"
        double csharp2cuda_temp_292 = __ddiv_rn(normalized_a, 3.0);
        (*(csharp2cuda_temp_291) = mathblocks_complex_subtract(mathblocks_complex_add(mathblocks_complex_multiply(mathblocks_complex_conjugate(omega), u), mathblocks_complex_multiply(omega, v)), mathblocks_complex_make(csharp2cuda_temp_292, 0.0)));
#line 660 "ProbabilityModule.cs"
        {
#line 660 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (3))))
                    break;
#line 661 "ProbabilityModule.cs"
#line 661 "ProbabilityModule.cs"
                MathBlockComplexValue csharp2cuda_temp_294 = (roots)[index];
                if ((!(mathblocks_complex_finite(csharp2cuda_temp_294))))
                {
#line 661 "ProbabilityModule.cs"
#line 661 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_295 = &((output)->valid);
                    (*(csharp2cuda_temp_295) = 0);
                }
#line 660 "ProbabilityModule.cs"
                int* csharp2cuda_temp_293 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_293));
            }
        }
#line 662 "ProbabilityModule.cs"
        return;
    }
#line 665 "ProbabilityModule.cs"
    if (((opcode) == (20)))
#line 666 "ProbabilityModule.cs"
    {
#line 667 "ProbabilityModule.cs"
        int order = 0;
#line 668 "ProbabilityModule.cs"
#line 668 "ProbabilityModule.cs"
        double csharp2cuda_temp_296 = (second)->scalar_value;
#line 668 "ProbabilityModule.cs"
        int* csharp2cuda_temp_297 = &(order);
#line 668 "ProbabilityModule.cs"
        bool csharp2cuda_temp_298 = mathblocks_probability_integer(csharp2cuda_temp_296, csharp2cuda_temp_297);
#line 668 "ProbabilityModule.cs"
        bool csharp2cuda_temp_299;
#line 668 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_298))))
        {
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_299 = ((order) < (0));
        }
        else
        {
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_299 = true;
        }
#line 668 "ProbabilityModule.cs"
        bool csharp2cuda_temp_300;
#line 668 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_299))
        {
#line 669 "ProbabilityModule.cs"
            int csharp2cuda_temp_301 = (first)->count;
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_300 = ((order) > (csharp2cuda_temp_301));
        }
        else
        {
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_300 = true;
        }
#line 668 "ProbabilityModule.cs"
        bool csharp2cuda_temp_302;
#line 668 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_300))
        {
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_302 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 668 "ProbabilityModule.cs"
            csharp2cuda_temp_302 = true;
        }
        if (csharp2cuda_temp_302)
#line 670 "ProbabilityModule.cs"
        {
#line 671 "ProbabilityModule.cs"
#line 671 "ProbabilityModule.cs"
            int* csharp2cuda_temp_303 = &((output)->valid);
            (*(csharp2cuda_temp_303) = 0);
#line 672 "ProbabilityModule.cs"
            return;
        }
#line 674 "ProbabilityModule.cs"
        {
#line 674 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) <= (order))))
                    break;
#line 674 "ProbabilityModule.cs"
#line 674 "ProbabilityModule.cs"
                double* csharp2cuda_temp_305 = &((scratch)[index]);
                (*(csharp2cuda_temp_305) = 0.0);
#line 674 "ProbabilityModule.cs"
                int* csharp2cuda_temp_304 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_304));
            }
        }
#line 675 "ProbabilityModule.cs"
#line 675 "ProbabilityModule.cs"
        double* csharp2cuda_temp_306 = &((scratch)[0]);
        (*(csharp2cuda_temp_306) = 1.0);
#line 676 "ProbabilityModule.cs"
        {
#line 676 "ProbabilityModule.cs"
            int value_index = 0;
            while (true)
            {
#line 676 "ProbabilityModule.cs"
                int csharp2cuda_temp_308 = (first)->count;
                if (!(((value_index) < (csharp2cuda_temp_308))))
                    break;
#line 677 "ProbabilityModule.cs"
                {
#line 678 "ProbabilityModule.cs"
                    int csharp2cuda_temp_309;
#line 678 "ProbabilityModule.cs"
                    if (((order) < (csharp2cuda_i32_add(value_index, 1))))
                    {
#line 678 "ProbabilityModule.cs"
                        csharp2cuda_temp_309 = order;
                    }
                    else
                    {
#line 678 "ProbabilityModule.cs"
                        csharp2cuda_temp_309 = csharp2cuda_i32_add(value_index, 1);
                    }
#line 678 "ProbabilityModule.cs"
                    int maximum = csharp2cuda_temp_309;
#line 679 "ProbabilityModule.cs"
                    {
#line 679 "ProbabilityModule.cs"
                        int degree = maximum;
                        while (true)
                        {
                            if (!(((degree) >= (1))))
                                break;
#line 680 "ProbabilityModule.cs"
#line 680 "ProbabilityModule.cs"
                            double* csharp2cuda_temp_311 = &((scratch)[degree]);
#line 680 "ProbabilityModule.cs"
                            double csharp2cuda_temp_312 = *(csharp2cuda_temp_311);
#line 680 "ProbabilityModule.cs"
                            double csharp2cuda_temp_313 = (a)[value_index];
#line 680 "ProbabilityModule.cs"
                            double csharp2cuda_temp_314 = (scratch)[csharp2cuda_i32_sub(degree, 1)];
                            (*(csharp2cuda_temp_311) = __dadd_rn(csharp2cuda_temp_312, __dmul_rn(csharp2cuda_temp_313, csharp2cuda_temp_314)));
#line 679 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_310 = &(degree);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_310));
                        }
                    }
                }
#line 676 "ProbabilityModule.cs"
                int* csharp2cuda_temp_307 = &(value_index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
            }
        }
#line 682 "ProbabilityModule.cs"
#line 682 "ProbabilityModule.cs"
        double* csharp2cuda_temp_315 = &((output)->scalar_value);
#line 682 "ProbabilityModule.cs"
        double csharp2cuda_temp_316 = (scratch)[order];
        (*(csharp2cuda_temp_315) = csharp2cuda_temp_316);
#line 683 "ProbabilityModule.cs"
        return;
    }
#line 686 "ProbabilityModule.cs"
    if (((opcode) == (21)))
#line 687 "ProbabilityModule.cs"
    {
#line 688 "ProbabilityModule.cs"
        double value = 0.0;
#line 689 "ProbabilityModule.cs"
        {
#line 689 "ProbabilityModule.cs"
            int csharp2cuda_temp_317 = (first)->count;
#line 689 "ProbabilityModule.cs"
            int index = csharp2cuda_i32_sub(csharp2cuda_temp_317, 1);
            while (true)
            {
                if (!(((index) >= (0))))
                    break;
#line 690 "ProbabilityModule.cs"
#line 690 "ProbabilityModule.cs"
                double* csharp2cuda_temp_319 = &(value);
#line 690 "ProbabilityModule.cs"
                double csharp2cuda_temp_320 = (second)->scalar_value;
#line 690 "ProbabilityModule.cs"
                double csharp2cuda_temp_321 = (a)[index];
                (*(csharp2cuda_temp_319) = __dadd_rn(__dmul_rn(value, csharp2cuda_temp_320), csharp2cuda_temp_321));
#line 689 "ProbabilityModule.cs"
                int* csharp2cuda_temp_318 = &(index);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_318));
            }
        }
#line 691 "ProbabilityModule.cs"
#line 691 "ProbabilityModule.cs"
        double* csharp2cuda_temp_322 = &((output)->scalar_value);
        (*(csharp2cuda_temp_322) = value);
#line 692 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 692 "ProbabilityModule.cs"
#line 692 "ProbabilityModule.cs"
            int* csharp2cuda_temp_323 = &((output)->valid);
            (*(csharp2cuda_temp_323) = 0);
        }
#line 693 "ProbabilityModule.cs"
        return;
    }
#line 696 "ProbabilityModule.cs"
    if (((opcode) == (22)))
#line 697 "ProbabilityModule.cs"
    {
#line 698 "ProbabilityModule.cs"
#line 698 "ProbabilityModule.cs"
        int csharp2cuda_temp_324 = (first)->count;
        if (((csharp2cuda_temp_324) <= (0)))
#line 699 "ProbabilityModule.cs"
        {
#line 700 "ProbabilityModule.cs"
#line 700 "ProbabilityModule.cs"
            int* csharp2cuda_temp_325 = &((output)->valid);
            (*(csharp2cuda_temp_325) = 0);
#line 701 "ProbabilityModule.cs"
            return;
        }
#line 703 "ProbabilityModule.cs"
        double maximum = (a)[0];
#line 704 "ProbabilityModule.cs"
        {
#line 704 "ProbabilityModule.cs"
            int index = 1;
            while (true)
            {
#line 704 "ProbabilityModule.cs"
                int csharp2cuda_temp_327 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_327))))
                    break;
#line 705 "ProbabilityModule.cs"
#line 705 "ProbabilityModule.cs"
                double* csharp2cuda_temp_328 = &(maximum);
#line 705 "ProbabilityModule.cs"
                double csharp2cuda_temp_329 = (a)[index];
                (*(csharp2cuda_temp_328) = mathblocks_maximum(maximum, csharp2cuda_temp_329));
#line 704 "ProbabilityModule.cs"
                int* csharp2cuda_temp_326 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_326));
            }
        }
#line 706 "ProbabilityModule.cs"
        double sum = 0.0;
#line 707 "ProbabilityModule.cs"
        {
#line 707 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
#line 707 "ProbabilityModule.cs"
                int csharp2cuda_temp_331 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_331))))
                    break;
#line 708 "ProbabilityModule.cs"
#line 708 "ProbabilityModule.cs"
                double* csharp2cuda_temp_332 = &(sum);
#line 708 "ProbabilityModule.cs"
                double csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
#line 708 "ProbabilityModule.cs"
                double csharp2cuda_temp_334 = (a)[index];
                (*(csharp2cuda_temp_332) = __dadd_rn(csharp2cuda_temp_333, mathblocks_exponential(__dsub_rn(csharp2cuda_temp_334, maximum))));
#line 707 "ProbabilityModule.cs"
                int* csharp2cuda_temp_330 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
            }
        }
#line 709 "ProbabilityModule.cs"
#line 709 "ProbabilityModule.cs"
        double* csharp2cuda_temp_335 = &((output)->scalar_value);
        (*(csharp2cuda_temp_335) = __dadd_rn(maximum, mathblocks_natural_logarithm(sum)));
#line 710 "ProbabilityModule.cs"
#line 710 "ProbabilityModule.cs"
        double csharp2cuda_temp_336 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_336))))
        {
#line 710 "ProbabilityModule.cs"
#line 710 "ProbabilityModule.cs"
            int* csharp2cuda_temp_337 = &((output)->valid);
            (*(csharp2cuda_temp_337) = 0);
        }
#line 711 "ProbabilityModule.cs"
        return;
    }
#line 714 "ProbabilityModule.cs"
    if (((opcode) == (23)))
#line 715 "ProbabilityModule.cs"
    {
#line 716 "ProbabilityModule.cs"
#line 716 "ProbabilityModule.cs"
        double* csharp2cuda_temp_338 = &((output)->scalar_value);
#line 717 "ProbabilityModule.cs"
        double csharp2cuda_temp_339 = (first)->scalar_value;
#line 717 "ProbabilityModule.cs"
        double csharp2cuda_temp_340 = __ddiv_rn(csharp2cuda_temp_339, mathblocks_square_root(2.0));
        (*(csharp2cuda_temp_338) = __dmul_rn(0.5, __dadd_rn(1.0, mathblocks_error_function(csharp2cuda_temp_340))));
#line 718 "ProbabilityModule.cs"
#line 718 "ProbabilityModule.cs"
        double csharp2cuda_temp_341 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_341))))
        {
#line 718 "ProbabilityModule.cs"
#line 718 "ProbabilityModule.cs"
            int* csharp2cuda_temp_342 = &((output)->valid);
            (*(csharp2cuda_temp_342) = 0);
        }
#line 719 "ProbabilityModule.cs"
        return;
    }
#line 722 "ProbabilityModule.cs"
#line 722 "ProbabilityModule.cs"
    bool csharp2cuda_temp_343;
#line 722 "ProbabilityModule.cs"
    if (!(((opcode) == (25))))
    {
#line 722 "ProbabilityModule.cs"
        csharp2cuda_temp_343 = ((opcode) == (26));
    }
    else
    {
#line 722 "ProbabilityModule.cs"
        csharp2cuda_temp_343 = true;
    }
    if (csharp2cuda_temp_343)
#line 723 "ProbabilityModule.cs"
    {
#line 724 "ProbabilityModule.cs"
        int count = 0;
#line 725 "ProbabilityModule.cs"
        double rate = (first)->scalar_value;
#line 726 "ProbabilityModule.cs"
#line 726 "ProbabilityModule.cs"
        double csharp2cuda_temp_344 = (second)->scalar_value;
#line 726 "ProbabilityModule.cs"
        int* csharp2cuda_temp_345 = &(count);
#line 726 "ProbabilityModule.cs"
        bool csharp2cuda_temp_346 = mathblocks_probability_integer(csharp2cuda_temp_344, csharp2cuda_temp_345);
#line 726 "ProbabilityModule.cs"
        bool csharp2cuda_temp_347;
#line 726 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_346))))
        {
#line 726 "ProbabilityModule.cs"
            csharp2cuda_temp_347 = ((count) < (0));
        }
        else
        {
#line 726 "ProbabilityModule.cs"
            csharp2cuda_temp_347 = true;
        }
#line 726 "ProbabilityModule.cs"
        bool csharp2cuda_temp_348;
#line 726 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_347))
        {
#line 726 "ProbabilityModule.cs"
            csharp2cuda_temp_348 = ((rate) < (0.0));
        }
        else
        {
#line 726 "ProbabilityModule.cs"
            csharp2cuda_temp_348 = true;
        }
        if (csharp2cuda_temp_348)
#line 727 "ProbabilityModule.cs"
        {
#line 728 "ProbabilityModule.cs"
#line 728 "ProbabilityModule.cs"
            int* csharp2cuda_temp_349 = &((output)->valid);
            (*(csharp2cuda_temp_349) = 0);
#line 729 "ProbabilityModule.cs"
            return;
        }
#line 731 "ProbabilityModule.cs"
        double value = 0.0;
#line 732 "ProbabilityModule.cs"
#line 732 "ProbabilityModule.cs"
        bool csharp2cuda_temp_350;
#line 732 "ProbabilityModule.cs"
        if (((opcode) == (25)))
        {
#line 732 "ProbabilityModule.cs"
            csharp2cuda_temp_350 = ((rate) == (0.0));
        }
        else
        {
#line 732 "ProbabilityModule.cs"
            csharp2cuda_temp_350 = false;
        }
        if (csharp2cuda_temp_350)
#line 733 "ProbabilityModule.cs"
        {
#line 735 "ProbabilityModule.cs"
#line 735 "ProbabilityModule.cs"
            double* csharp2cuda_temp_351 = &(value);
            (*(csharp2cuda_temp_351) = 1.0);
        }
        else
        {
#line 737 "ProbabilityModule.cs"
#line 737 "ProbabilityModule.cs"
            bool csharp2cuda_temp_352;
#line 737 "ProbabilityModule.cs"
            if (((opcode) == (25)))
            {
#line 737 "ProbabilityModule.cs"
                csharp2cuda_temp_352 = isfinite(rate);
            }
            else
            {
#line 737 "ProbabilityModule.cs"
                csharp2cuda_temp_352 = false;
            }
            if (csharp2cuda_temp_352)
#line 738 "ProbabilityModule.cs"
            {
#line 742 "ProbabilityModule.cs"
                double log_rate = mathblocks_natural_logarithm(rate);
#line 743 "ProbabilityModule.cs"
                int csharp2cuda_temp_353;
#line 743 "ProbabilityModule.cs"
                if (((rate) < (((double)(count)))))
                {
#line 743 "ProbabilityModule.cs"
                    csharp2cuda_temp_353 = csharp2cuda_f64_to_i32(rate);
                }
                else
                {
#line 743 "ProbabilityModule.cs"
                    csharp2cuda_temp_353 = count;
                }
#line 743 "ProbabilityModule.cs"
                int peak = csharp2cuda_temp_353;
#line 744 "ProbabilityModule.cs"
                if (((__dsub_rn(__dadd_rn((-(rate)), __dmul_rn(((double)(peak)), log_rate)), mathblocks_probability_log_gamma(__dadd_rn(((double)(peak)), 1.0)))) >= ((-(800.0)))))
#line 745 "ProbabilityModule.cs"
                {
#line 746 "ProbabilityModule.cs"
                    int low = 0;
#line 747 "ProbabilityModule.cs"
                    int high = peak;
#line 748 "ProbabilityModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 749 "ProbabilityModule.cs"
                        {
#line 750 "ProbabilityModule.cs"
                            int csharp2cuda_temp_354 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 750 "ProbabilityModule.cs"
                            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_354);
#line 751 "ProbabilityModule.cs"
                            if (((__dsub_rn(__dadd_rn((-(rate)), __dmul_rn(((double)(middle)), log_rate)), mathblocks_probability_log_gamma(__dadd_rn(((double)(middle)), 1.0)))) >= ((-(800.0)))))
                            {
#line 752 "ProbabilityModule.cs"
#line 752 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_355 = &(high);
                                (*(csharp2cuda_temp_355) = middle);
                            }
                            else
                            {
#line 754 "ProbabilityModule.cs"
#line 754 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_356 = &(low);
                                (*(csharp2cuda_temp_356) = csharp2cuda_i32_add(middle, 1));
                            }
                        }
                    }
#line 756 "ProbabilityModule.cs"
                    {
#line 756 "ProbabilityModule.cs"
                        long long index = ((long long)(low));
                        while (true)
                        {
                            if (!(((index) <= (((long long)(count))))))
                                break;
#line 757 "ProbabilityModule.cs"
                            {
#line 758 "ProbabilityModule.cs"
                                double exponent = __dsub_rn(__dadd_rn((-(rate)), __dmul_rn(((double)(index)), log_rate)), mathblocks_probability_log_gamma(__dadd_rn(((double)(index)), 1.0)));
#line 759 "ProbabilityModule.cs"
#line 759 "ProbabilityModule.cs"
                                bool csharp2cuda_temp_358;
#line 759 "ProbabilityModule.cs"
                                if (((((double)(index))) > (rate)))
                                {
#line 759 "ProbabilityModule.cs"
                                    csharp2cuda_temp_358 = ((exponent) < ((-(800.0))));
                                }
                                else
                                {
#line 759 "ProbabilityModule.cs"
                                    csharp2cuda_temp_358 = false;
                                }
                                if (csharp2cuda_temp_358)
                                {
#line 760 "ProbabilityModule.cs"
                                    break;
                                }
#line 761 "ProbabilityModule.cs"
#line 761 "ProbabilityModule.cs"
                                double* csharp2cuda_temp_359 = &(value);
#line 761 "ProbabilityModule.cs"
                                double csharp2cuda_temp_360 = *(csharp2cuda_temp_359);
                                (*(csharp2cuda_temp_359) = __dadd_rn(csharp2cuda_temp_360, mathblocks_exponential(exponent)));
                            }
#line 756 "ProbabilityModule.cs"
                            long long* csharp2cuda_temp_357 = &(index);
                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_357));
                        }
                    }
                }
            }
            else
#line 766 "ProbabilityModule.cs"
            {
#line 768 "ProbabilityModule.cs"
                int csharp2cuda_temp_361;
#line 768 "ProbabilityModule.cs"
                if (((opcode) == (25)))
                {
#line 768 "ProbabilityModule.cs"
                    csharp2cuda_temp_361 = 0;
                }
                else
                {
#line 768 "ProbabilityModule.cs"
                    csharp2cuda_temp_361 = count;
                }
#line 768 "ProbabilityModule.cs"
                int index = csharp2cuda_temp_361;
#line 769 "ProbabilityModule.cs"
                double csharp2cuda_temp_362;
#line 769 "ProbabilityModule.cs"
                if (((rate) == (0.0)))
                {
#line 770 "ProbabilityModule.cs"
                    double csharp2cuda_temp_363;
#line 770 "ProbabilityModule.cs"
                    if (((index) == (0)))
                    {
#line 770 "ProbabilityModule.cs"
                        csharp2cuda_temp_363 = 1.0;
                    }
                    else
                    {
#line 770 "ProbabilityModule.cs"
                        csharp2cuda_temp_363 = 0.0;
                    }
#line 769 "ProbabilityModule.cs"
                    csharp2cuda_temp_362 = csharp2cuda_temp_363;
                }
                else
                {
#line 769 "ProbabilityModule.cs"
                    csharp2cuda_temp_362 = mathblocks_exponential(__dsub_rn(__dadd_rn((-(rate)), __dmul_rn(((double)(index)), mathblocks_natural_logarithm(rate))), mathblocks_probability_log_gamma(__dadd_rn(((double)(index)), 1.0))));
                }
#line 769 "ProbabilityModule.cs"
                double probability = csharp2cuda_temp_362;
#line 774 "ProbabilityModule.cs"
#line 774 "ProbabilityModule.cs"
                double* csharp2cuda_temp_364 = &(value);
#line 774 "ProbabilityModule.cs"
                double csharp2cuda_temp_365 = *(csharp2cuda_temp_364);
                (*(csharp2cuda_temp_364) = __dadd_rn(csharp2cuda_temp_365, probability));
            }
        }
#line 776 "ProbabilityModule.cs"
#line 776 "ProbabilityModule.cs"
        double* csharp2cuda_temp_366 = &((output)->scalar_value);
        (*(csharp2cuda_temp_366) = value);
#line 777 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 777 "ProbabilityModule.cs"
#line 777 "ProbabilityModule.cs"
            int* csharp2cuda_temp_367 = &((output)->valid);
            (*(csharp2cuda_temp_367) = 0);
        }
#line 778 "ProbabilityModule.cs"
        return;
    }
#line 781 "ProbabilityModule.cs"
    if (((opcode) == (28)))
#line 782 "ProbabilityModule.cs"
    {
#line 783 "ProbabilityModule.cs"
#line 783 "ProbabilityModule.cs"
        double* csharp2cuda_temp_368 = &((output)->scalar_value);
#line 784 "ProbabilityModule.cs"
        double csharp2cuda_temp_369 = (first)->scalar_value;
#line 785 "ProbabilityModule.cs"
        double csharp2cuda_temp_370 = (second)->scalar_value;
#line 786 "ProbabilityModule.cs"
        double csharp2cuda_temp_371 = (first)->scalar_value;
#line 786 "ProbabilityModule.cs"
        double csharp2cuda_temp_372 = (second)->scalar_value;
        (*(csharp2cuda_temp_368) = mathblocks_exponential(__dsub_rn(__dadd_rn(mathblocks_probability_log_gamma(csharp2cuda_temp_369), mathblocks_probability_log_gamma(csharp2cuda_temp_370)), mathblocks_probability_log_gamma(__dadd_rn(csharp2cuda_temp_371, csharp2cuda_temp_372)))));
    }
    else
    {
#line 788 "ProbabilityModule.cs"
        if (((opcode) == (29)))
#line 789 "ProbabilityModule.cs"
        {
#line 790 "ProbabilityModule.cs"
#line 790 "ProbabilityModule.cs"
            double* csharp2cuda_temp_373 = &((output)->scalar_value);
#line 790 "ProbabilityModule.cs"
            double csharp2cuda_temp_374 = (first)->scalar_value;
            (*(csharp2cuda_temp_373) = mathblocks_probability_log_gamma(csharp2cuda_temp_374));
        }
        else
        {
#line 792 "ProbabilityModule.cs"
            if (((opcode) == (30)))
#line 793 "ProbabilityModule.cs"
            {
#line 794 "ProbabilityModule.cs"
                double x = (first)->scalar_value;
#line 795 "ProbabilityModule.cs"
                double left = (second)->scalar_value;
#line 796 "ProbabilityModule.cs"
                double right = (third)->scalar_value;
#line 797 "ProbabilityModule.cs"
#line 797 "ProbabilityModule.cs"
                bool csharp2cuda_temp_375;
#line 797 "ProbabilityModule.cs"
                if (!(((x) < (0.0))))
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_375 = ((x) > (1.0));
                }
                else
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_375 = true;
                }
#line 797 "ProbabilityModule.cs"
                bool csharp2cuda_temp_376;
#line 797 "ProbabilityModule.cs"
                if (!(csharp2cuda_temp_375))
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_376 = ((left) <= (0.0));
                }
                else
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_376 = true;
                }
#line 797 "ProbabilityModule.cs"
                bool csharp2cuda_temp_377;
#line 797 "ProbabilityModule.cs"
                if (!(csharp2cuda_temp_376))
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_377 = ((right) <= (0.0));
                }
                else
                {
#line 797 "ProbabilityModule.cs"
                    csharp2cuda_temp_377 = true;
                }
                if (csharp2cuda_temp_377)
#line 798 "ProbabilityModule.cs"
                {
#line 799 "ProbabilityModule.cs"
#line 799 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_378 = &((output)->valid);
                    (*(csharp2cuda_temp_378) = 0);
#line 800 "ProbabilityModule.cs"
                    return;
                }
#line 802 "ProbabilityModule.cs"
#line 802 "ProbabilityModule.cs"
                double* csharp2cuda_temp_379 = &((output)->scalar_value);
                (*(csharp2cuda_temp_379) = mathblocks_probability_incomplete_beta(x, left, right));
            }
        }
    }
#line 804 "ProbabilityModule.cs"
#line 804 "ProbabilityModule.cs"
    double csharp2cuda_temp_380 = (output)->scalar_value;
    if ((!(isfinite(csharp2cuda_temp_380))))
    {
#line 804 "ProbabilityModule.cs"
#line 804 "ProbabilityModule.cs"
        int* csharp2cuda_temp_381 = &((output)->valid);
        (*(csharp2cuda_temp_381) = 0);
    }
}

#line 123 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_distribution(const double* values, int count)
#line 125 "ProbabilityModule.cs"
{
#line 126 "ProbabilityModule.cs"
    if (((count) <= (0)))
    {
#line 127 "ProbabilityModule.cs"
        return false;
    }
#line 128 "ProbabilityModule.cs"
    {
#line 128 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 129 "ProbabilityModule.cs"
#line 129 "ProbabilityModule.cs"
            double csharp2cuda_temp_1 = (values)[index];
            if (((csharp2cuda_temp_1) < (0.0)))
            {
#line 129 "ProbabilityModule.cs"
                return false;
            }
#line 128 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 130 "ProbabilityModule.cs"
    return ((fabs(__dsub_rn(mathblocks_compensated_sum(values, count), 1.0))) <= (1E-10));
}

#line 133 "ProbabilityModule.cs"
__device__ double mathblocks_probability_entropy(const double* values, int count)
#line 135 "ProbabilityModule.cs"
{
#line 136 "ProbabilityModule.cs"
    double entropy = 0.0;
#line 137 "ProbabilityModule.cs"
    {
#line 137 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 138 "ProbabilityModule.cs"
#line 138 "ProbabilityModule.cs"
            double csharp2cuda_temp_1 = (values)[index];
            if (((csharp2cuda_temp_1) > (0.0)))
            {
#line 139 "ProbabilityModule.cs"
#line 139 "ProbabilityModule.cs"
                double* csharp2cuda_temp_2 = &(entropy);
#line 139 "ProbabilityModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 139 "ProbabilityModule.cs"
                double csharp2cuda_temp_4 = (values)[index];
#line 139 "ProbabilityModule.cs"
                double csharp2cuda_temp_5 = (values)[index];
                (*(csharp2cuda_temp_2) = __dsub_rn(csharp2cuda_temp_3, __dmul_rn(csharp2cuda_temp_4, mathblocks_natural_logarithm(csharp2cuda_temp_5))));
            }
#line 137 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 140 "ProbabilityModule.cs"
    return entropy;
}

#line 235 "ProbabilityModule.cs"
__device__ double mathblocks_probability_incomplete_beta(
    double x,
    double left,
    double right)
#line 240 "ProbabilityModule.cs"
{
#line 241 "ProbabilityModule.cs"
    if (((x) == (0.0)))
    {
#line 241 "ProbabilityModule.cs"
        return 0.0;
    }
#line 242 "ProbabilityModule.cs"
    if (((x) == (1.0)))
    {
#line 242 "ProbabilityModule.cs"
        return 1.0;
    }
#line 243 "ProbabilityModule.cs"
    double front = mathblocks_exponential(__dadd_rn(__dadd_rn(__dsub_rn(__dsub_rn(mathblocks_probability_log_gamma(__dadd_rn(left, right)), mathblocks_probability_log_gamma(left)), mathblocks_probability_log_gamma(right)), __dmul_rn(left, mathblocks_natural_logarithm(x))), __dmul_rn(right, mathblocks_log_one_plus((-(x))))));
#line 249 "ProbabilityModule.cs"
#line 249 "ProbabilityModule.cs"
    double csharp2cuda_temp_0 = __ddiv_rn(__dadd_rn(left, 1.0), __dadd_rn(__dadd_rn(left, right), 2.0));
#line 249 "ProbabilityModule.cs"
    double csharp2cuda_temp_1;
#line 249 "ProbabilityModule.cs"
    if (((x) < (csharp2cuda_temp_0)))
    {
#line 249 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = __ddiv_rn(__dmul_rn(front, mathblocks_probability_beta_fraction(x, left, right)), left);
    }
    else
    {
#line 251 "ProbabilityModule.cs"
        double csharp2cuda_temp_2 = __ddiv_rn(__dmul_rn(front, mathblocks_probability_beta_fraction(__dsub_rn(1.0, x), right, left)), right);
#line 249 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = __dsub_rn(1.0, csharp2cuda_temp_2);
    }
    return csharp2cuda_temp_1;
}

#line 101 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_integer(double value, int* result)
#line 103 "ProbabilityModule.cs"
{
#line 104 "ProbabilityModule.cs"
#line 104 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 104 "ProbabilityModule.cs"
    if (!(((value) < ((-(2147483648.0))))))
    {
#line 104 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((value) > (2147483647.0));
    }
    else
    {
#line 104 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 104 "ProbabilityModule.cs"
    bool csharp2cuda_temp_1;
#line 104 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 104 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((value) != (trunc(value)));
    }
    else
    {
#line 104 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 105 "ProbabilityModule.cs"
        return false;
    }
#line 106 "ProbabilityModule.cs"
#line 106 "ProbabilityModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 107 "ProbabilityModule.cs"
    return true;
}

#line 143 "ProbabilityModule.cs"
__device__ double mathblocks_probability_kl(
    const double* probabilities,
    const double* reference,
    int count)
#line 148 "ProbabilityModule.cs"
{
#line 149 "ProbabilityModule.cs"
    double result = 0.0;
#line 150 "ProbabilityModule.cs"
    {
#line 150 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 151 "ProbabilityModule.cs"
#line 151 "ProbabilityModule.cs"
            double csharp2cuda_temp_1 = (probabilities)[index];
            if (((csharp2cuda_temp_1) > (0.0)))
            {
#line 152 "ProbabilityModule.cs"
#line 152 "ProbabilityModule.cs"
                double* csharp2cuda_temp_2 = &(result);
#line 152 "ProbabilityModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 152 "ProbabilityModule.cs"
                double csharp2cuda_temp_4 = (probabilities)[index];
#line 153 "ProbabilityModule.cs"
                double csharp2cuda_temp_5 = (probabilities)[index];
#line 153 "ProbabilityModule.cs"
                double csharp2cuda_temp_6 = (reference)[index];
#line 153 "ProbabilityModule.cs"
                double csharp2cuda_temp_7 = __ddiv_rn(csharp2cuda_temp_5, csharp2cuda_temp_6);
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, __dmul_rn(csharp2cuda_temp_4, mathblocks_natural_logarithm(csharp2cuda_temp_7))));
            }
#line 150 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 154 "ProbabilityModule.cs"
    return result;
}

#line 182 "ProbabilityModule.cs"
__device__ double mathblocks_probability_log_gamma(double value)
#line 184 "ProbabilityModule.cs"
{
#line 185 "ProbabilityModule.cs"
    if (((value) < (0.5)))
#line 186 "ProbabilityModule.cs"
    {
#line 187 "ProbabilityModule.cs"
        return __dsub_rn(__dsub_rn(mathblocks_natural_logarithm(3.141592653589793), mathblocks_natural_logarithm(mathblocks_sine(__dmul_rn(3.141592653589793, value)))), mathblocks_probability_log_gamma_core(__dsub_rn(1.0, value)));
    }
#line 192 "ProbabilityModule.cs"
    return mathblocks_probability_log_gamma_core(value);
}

#line 157 "ProbabilityModule.cs"
__device__ double mathblocks_probability_log_gamma_core(double value)
#line 159 "ProbabilityModule.cs"
{
#line 160 "ProbabilityModule.cs"
    const double csharp2cuda_temp_0_storage[8] = { 676.5203681218851, -1259.1392167224028, 771.3234287776531, -176.6150291621406, 12.507343278686905, -0.13857109526572012, 9.984369578019572E-06, 1.5056327351493116E-07 };
    csharp2cuda_readonly_array_view<double> coefficients(csharp2cuda_temp_0_storage, 8, false);
#line 171 "ProbabilityModule.cs"
#line 171 "ProbabilityModule.cs"
    double* csharp2cuda_temp_1 = &(value);
#line 171 "ProbabilityModule.cs"
    double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
    (*(csharp2cuda_temp_1) = __dsub_rn(csharp2cuda_temp_2, 1.0));
#line 172 "ProbabilityModule.cs"
    double sum = 0.9999999999998099;
#line 173 "ProbabilityModule.cs"
    {
#line 173 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (8))))
                break;
#line 174 "ProbabilityModule.cs"
#line 174 "ProbabilityModule.cs"
            double* csharp2cuda_temp_4 = &(sum);
#line 174 "ProbabilityModule.cs"
            double csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 174 "ProbabilityModule.cs"
            double csharp2cuda_temp_6 = (coefficients)[index];
#line 174 "ProbabilityModule.cs"
            double csharp2cuda_temp_7 = __ddiv_rn(csharp2cuda_temp_6, __dadd_rn(__dadd_rn(value, ((double)(index))), 1.0));
            (*(csharp2cuda_temp_4) = __dadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_7));
#line 173 "ProbabilityModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 175 "ProbabilityModule.cs"
    double t = __dadd_rn(value, 7.5);
#line 176 "ProbabilityModule.cs"
    return __dadd_rn(__dsub_rn(__dadd_rn(__dmul_rn(0.5, mathblocks_natural_logarithm(__dmul_rn(2.0, 3.141592653589793))), __dmul_rn(__dadd_rn(value, 0.5), mathblocks_natural_logarithm(t))), t), mathblocks_natural_logarithm(sum));
}