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

#line 276 "ProbabilityModule.cs"
__device__ float mathblocks_probability_beta_fraction(float x, float left, float right, bool* converged);

#line 138 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial(long long n, int k);

#line 183 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial_memo(long long n, int k);

#line 164 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial_ordered(long long n, int k);

#line 341 "ProbabilityModule.cs"
__device__ MathBlockComplexValue mathblocks_probability_complex_cube_root(
    MathBlockComplexValue value);

#line 512 "ProbabilityModule.cs"
__device__ void mathblocks_probability_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 199 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_distribution(const float* values, int count);

#line 209 "ProbabilityModule.cs"
__device__ float mathblocks_probability_entropy(const float* values, int count);

#line 320 "ProbabilityModule.cs"
__device__ float mathblocks_probability_incomplete_beta(
    float x,
    float left,
    float right,
    bool* converged);

#line 125 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_integer(float value, int* result);

#line 219 "ProbabilityModule.cs"
__device__ float mathblocks_probability_kl(
    const float* probabilities,
    const float* reference,
    int count);

#line 260 "ProbabilityModule.cs"
__device__ float mathblocks_probability_log_gamma(float value);

#line 233 "ProbabilityModule.cs"
__device__ float mathblocks_probability_log_gamma_core(float value);

#line 354 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_ordered_entropy_value(
    const float* values,
    int count,
    float order,
    bool renyi,
    float* value);

#line 384 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_scalar_value(int opcode, float a, float b, float c, float* value, bool* converged);

#line 276 "ProbabilityModule.cs"
__device__ float mathblocks_probability_beta_fraction(float x, float left, float right, bool* converged)
#line 278 "ProbabilityModule.cs"
{
#line 279 "ProbabilityModule.cs"
    int maximum_iterations = mathblocks_limit_incomplete_beta_maximum_iterations();
#line 280 "ProbabilityModule.cs"
    float tolerance = mathblocks_limit_incomplete_beta_tolerance();
#line 281 "ProbabilityModule.cs"
    const float minimum = 1E-30f;
#line 282 "ProbabilityModule.cs"
#line 282 "ProbabilityModule.cs"
    bool* csharp2cuda_temp_0 = converged;
    (*(csharp2cuda_temp_0) = false);
#line 283 "ProbabilityModule.cs"
    float qab = __fadd_rn(left, right);
#line 284 "ProbabilityModule.cs"
    float qap = __fadd_rn(left, 1.0f);
#line 285 "ProbabilityModule.cs"
    float qam = __fsub_rn(left, 1.0f);
#line 286 "ProbabilityModule.cs"
    float c = 1.0f;
#line 287 "ProbabilityModule.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(qab, x), qap);
#line 287 "ProbabilityModule.cs"
    float d = __fsub_rn(1.0f, csharp2cuda_temp_1);
#line 288 "ProbabilityModule.cs"
    if (((fabsf(d)) < (minimum)))
    {
#line 288 "ProbabilityModule.cs"
#line 288 "ProbabilityModule.cs"
        float* csharp2cuda_temp_2 = &(d);
        (*(csharp2cuda_temp_2) = minimum);
    }
#line 289 "ProbabilityModule.cs"
#line 289 "ProbabilityModule.cs"
    float* csharp2cuda_temp_3 = &(d);
#line 289 "ProbabilityModule.cs"
    float csharp2cuda_temp_4 = __fdiv_rn(1.0f, d);
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 290 "ProbabilityModule.cs"
    float result = d;
#line 291 "ProbabilityModule.cs"
    {
#line 291 "ProbabilityModule.cs"
        int iteration = 1;
        while (true)
        {
            if (!(((iteration) <= (maximum_iterations))))
                break;
#line 292 "ProbabilityModule.cs"
            {
#line 293 "ProbabilityModule.cs"
                float doubled = __fmul_rn(2.0f, ((float)(iteration)));
#line 294 "ProbabilityModule.cs"
                float coefficient = __fdiv_rn(__fmul_rn(__fmul_rn(((float)(iteration)), __fsub_rn(right, ((float)(iteration)))), x), __fmul_rn(__fadd_rn(qam, doubled), __fadd_rn(left, doubled)));
#line 296 "ProbabilityModule.cs"
#line 296 "ProbabilityModule.cs"
                float* csharp2cuda_temp_6 = &(d);
                (*(csharp2cuda_temp_6) = __fadd_rn(1.0f, __fmul_rn(coefficient, d)));
#line 297 "ProbabilityModule.cs"
                if (((fabsf(d)) < (minimum)))
                {
#line 297 "ProbabilityModule.cs"
#line 297 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_7 = &(d);
                    (*(csharp2cuda_temp_7) = minimum);
                }
#line 298 "ProbabilityModule.cs"
#line 298 "ProbabilityModule.cs"
                float* csharp2cuda_temp_8 = &(c);
#line 298 "ProbabilityModule.cs"
                float csharp2cuda_temp_9 = __fdiv_rn(coefficient, c);
                (*(csharp2cuda_temp_8) = __fadd_rn(1.0f, csharp2cuda_temp_9));
#line 299 "ProbabilityModule.cs"
                if (((fabsf(c)) < (minimum)))
                {
#line 299 "ProbabilityModule.cs"
#line 299 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_10 = &(c);
                    (*(csharp2cuda_temp_10) = minimum);
                }
#line 300 "ProbabilityModule.cs"
#line 300 "ProbabilityModule.cs"
                float* csharp2cuda_temp_11 = &(d);
#line 300 "ProbabilityModule.cs"
                float csharp2cuda_temp_12 = __fdiv_rn(1.0f, d);
                (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 301 "ProbabilityModule.cs"
#line 301 "ProbabilityModule.cs"
                float* csharp2cuda_temp_13 = &(result);
#line 301 "ProbabilityModule.cs"
                float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                (*(csharp2cuda_temp_13) = __fmul_rn(csharp2cuda_temp_14, __fmul_rn(d, c)));
#line 302 "ProbabilityModule.cs"
#line 302 "ProbabilityModule.cs"
                float* csharp2cuda_temp_15 = &(coefficient);
#line 302 "ProbabilityModule.cs"
                float csharp2cuda_temp_16 = __fdiv_rn(__fmul_rn(__fmul_rn((-(__fadd_rn(left, ((float)(iteration))))), __fadd_rn(qab, ((float)(iteration)))), x), __fmul_rn(__fadd_rn(left, doubled), __fadd_rn(qap, doubled)));
                (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 304 "ProbabilityModule.cs"
#line 304 "ProbabilityModule.cs"
                float* csharp2cuda_temp_17 = &(d);
                (*(csharp2cuda_temp_17) = __fadd_rn(1.0f, __fmul_rn(coefficient, d)));
#line 305 "ProbabilityModule.cs"
                if (((fabsf(d)) < (minimum)))
                {
#line 305 "ProbabilityModule.cs"
#line 305 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_18 = &(d);
                    (*(csharp2cuda_temp_18) = minimum);
                }
#line 306 "ProbabilityModule.cs"
#line 306 "ProbabilityModule.cs"
                float* csharp2cuda_temp_19 = &(c);
#line 306 "ProbabilityModule.cs"
                float csharp2cuda_temp_20 = __fdiv_rn(coefficient, c);
                (*(csharp2cuda_temp_19) = __fadd_rn(1.0f, csharp2cuda_temp_20));
#line 307 "ProbabilityModule.cs"
                if (((fabsf(c)) < (minimum)))
                {
#line 307 "ProbabilityModule.cs"
#line 307 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_21 = &(c);
                    (*(csharp2cuda_temp_21) = minimum);
                }
#line 308 "ProbabilityModule.cs"
#line 308 "ProbabilityModule.cs"
                float* csharp2cuda_temp_22 = &(d);
#line 308 "ProbabilityModule.cs"
                float csharp2cuda_temp_23 = __fdiv_rn(1.0f, d);
                (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
#line 309 "ProbabilityModule.cs"
                float delta = __fmul_rn(d, c);
#line 310 "ProbabilityModule.cs"
#line 310 "ProbabilityModule.cs"
                float* csharp2cuda_temp_24 = &(result);
#line 310 "ProbabilityModule.cs"
                float csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = __fmul_rn(csharp2cuda_temp_25, delta));
#line 311 "ProbabilityModule.cs"
                if (((fabsf(__fsub_rn(delta, 1.0f))) <= (tolerance)))
#line 312 "ProbabilityModule.cs"
                {
#line 313 "ProbabilityModule.cs"
#line 313 "ProbabilityModule.cs"
                    bool* csharp2cuda_temp_26 = converged;
                    (*(csharp2cuda_temp_26) = true);
#line 314 "ProbabilityModule.cs"
                    break;
                }
            }
#line 291 "ProbabilityModule.cs"
            int* csharp2cuda_temp_5 = &(iteration);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 317 "ProbabilityModule.cs"
    return result;
}

#line 138 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial(long long n, int k)
#line 140 "ProbabilityModule.cs"
{
#line 141 "ProbabilityModule.cs"
#line 141 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 141 "ProbabilityModule.cs"
    if (!(((k) < (0))))
    {
#line 141 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((((long long)(k))) > (n));
    }
    else
    {
#line 141 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 142 "ProbabilityModule.cs"
        return 0.0f;
    }
#line 143 "ProbabilityModule.cs"
    if (((((long long)(k))) > (csharp2cuda_i64_sub(n, ((long long)(k))))))
    {
#line 144 "ProbabilityModule.cs"
#line 144 "ProbabilityModule.cs"
        int* csharp2cuda_temp_1 = &(k);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(n, ((long long)(k)))));
    }
#line 145 "ProbabilityModule.cs"
    if (((k) >= (600)))
    {
#line 146 "ProbabilityModule.cs"
        return __int_as_float(2139095040);
    }
#line 147 "ProbabilityModule.cs"
    float result = 1.0f;
#line 148 "ProbabilityModule.cs"
    {
#line 148 "ProbabilityModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) <= (k))))
                break;
#line 149 "ProbabilityModule.cs"
            {
#line 150 "ProbabilityModule.cs"
#line 150 "ProbabilityModule.cs"
                float* csharp2cuda_temp_3 = &(result);
#line 150 "ProbabilityModule.cs"
                float csharp2cuda_temp_4 = __fdiv_rn(__fmul_rn(result, ((float)(csharp2cuda_i64_add(csharp2cuda_i64_sub(n, ((long long)(k))), ((long long)(index)))))), ((float)(index)));
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 152 "ProbabilityModule.cs"
                if (isinf(result))
                {
#line 153 "ProbabilityModule.cs"
                    break;
                }
            }
#line 148 "ProbabilityModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 156 "ProbabilityModule.cs"
    if (isinf(result))
    {
#line 157 "ProbabilityModule.cs"
        return mathblocks_probability_binomial_ordered(n, k);
    }
#line 158 "ProbabilityModule.cs"
    return result;
}

#line 183 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial_memo(long long n, int k)
#line 185 "ProbabilityModule.cs"
{
#line 186 "ProbabilityModule.cs"
#line 186 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 186 "ProbabilityModule.cs"
    if (!(((k) < (0))))
    {
#line 186 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((((long long)(k))) > (n));
    }
    else
    {
#line 186 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 186 "ProbabilityModule.cs"
    bool csharp2cuda_temp_1;
#line 186 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 186 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((n) > (((long long)(1023))));
    }
    else
    {
#line 186 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 187 "ProbabilityModule.cs"
        return mathblocks_probability_binomial(n, k);
    }
#line 188 "ProbabilityModule.cs"
    int row = csharp2cuda_i32_from_bits(n);
#line 189 "ProbabilityModule.cs"
    int csharp2cuda_temp_2;
#line 189 "ProbabilityModule.cs"
    if (((k) > (csharp2cuda_i32_sub(row, k))))
    {
#line 189 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_sub(row, k);
    }
    else
    {
#line 189 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = k;
    }
#line 189 "ProbabilityModule.cs"
    int half = csharp2cuda_temp_2;
#line 190 "ProbabilityModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_div(row, 2);
#line 190 "ProbabilityModule.cs"
    int csharp2cuda_temp_4 = csharp2cuda_i32_div(csharp2cuda_i32_sub(row, 1), 2);
#line 190 "ProbabilityModule.cs"
    int index = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_temp_3, csharp2cuda_temp_4), row), half);
#line 191 "ProbabilityModule.cs"
    float entry = mathblocks_binomial_table_load(index);
#line 192 "ProbabilityModule.cs"
    if (((entry) != (0.0f)))
    {
#line 193 "ProbabilityModule.cs"
        return entry;
    }
#line 194 "ProbabilityModule.cs"
#line 194 "ProbabilityModule.cs"
    float* csharp2cuda_temp_5 = &(entry);
    (*(csharp2cuda_temp_5) = mathblocks_probability_binomial(n, k));
#line 195 "ProbabilityModule.cs"
    mathblocks_binomial_table_store(index, entry);
#line 196 "ProbabilityModule.cs"
    return entry;
}

#line 164 "ProbabilityModule.cs"
__device__ float mathblocks_probability_binomial_ordered(long long n, int k)
#line 166 "ProbabilityModule.cs"
{
#line 167 "ProbabilityModule.cs"
    float result = 1.0f;
#line 168 "ProbabilityModule.cs"
    {
#line 168 "ProbabilityModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) <= (k))))
                break;
#line 169 "ProbabilityModule.cs"
            {
#line 170 "ProbabilityModule.cs"
#line 170 "ProbabilityModule.cs"
                float* csharp2cuda_temp_1 = &(result);
#line 170 "ProbabilityModule.cs"
                float csharp2cuda_temp_2 = __fdiv_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_sub(n, ((long long)(k))), ((long long)(index))))), ((float)(index)));
                (*(csharp2cuda_temp_1) = __fmul_rn(result, csharp2cuda_temp_2));
#line 172 "ProbabilityModule.cs"
                if (isinf(result))
                {
#line 173 "ProbabilityModule.cs"
                    break;
                }
            }
#line 168 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 175 "ProbabilityModule.cs"
    return result;
}

#line 341 "ProbabilityModule.cs"
__device__ MathBlockComplexValue mathblocks_probability_complex_cube_root(
    MathBlockComplexValue value)
#line 344 "ProbabilityModule.cs"
{
#line 345 "ProbabilityModule.cs"
#line 345 "ProbabilityModule.cs"
    float csharp2cuda_temp_0 = (value).real;
#line 345 "ProbabilityModule.cs"
    bool csharp2cuda_temp_1;
#line 345 "ProbabilityModule.cs"
    if (((csharp2cuda_temp_0) == (0.0f)))
    {
#line 345 "ProbabilityModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 345 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0f));
    }
    else
    {
#line 345 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 346 "ProbabilityModule.cs"
        return mathblocks_complex_make(0.0f, 0.0f);
    }
#line 347 "ProbabilityModule.cs"
#line 349 "ProbabilityModule.cs"
    float csharp2cuda_temp_3 = __fdiv_rn(mathblocks_complex_phase(value), 3.0f);
    return mathblocks_complex_from_polar(mathblocks_cube_root(mathblocks_complex_magnitude(value)), csharp2cuda_temp_3);
}

#line 512 "ProbabilityModule.cs"
__device__ void mathblocks_probability_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 518 "ProbabilityModule.cs"
{
#line 519 "ProbabilityModule.cs"
    int thread = threadIdx.x;
#line 520 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 520 "ProbabilityModule.cs"
    if (((input_count) > (0)))
    {
#line 520 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 520 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 520 "ProbabilityModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 521 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 521 "ProbabilityModule.cs"
    if (((input_count) > (1)))
    {
#line 521 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 521 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 521 "ProbabilityModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 522 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 522 "ProbabilityModule.cs"
    if (((input_count) > (2)))
    {
#line 522 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 522 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 522 "ProbabilityModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 523 "ProbabilityModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 523 "ProbabilityModule.cs"
    if (((input_count) > (3)))
    {
#line 523 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 523 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 523 "ProbabilityModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 524 "ProbabilityModule.cs"
    if (((thread) == (0)))
#line 525 "ProbabilityModule.cs"
    {
#line 526 "ProbabilityModule.cs"
#line 526 "ProbabilityModule.cs"
        float* csharp2cuda_temp_4 = &((output)->scalar_value);
        (*(csharp2cuda_temp_4) = 0.0f);
#line 527 "ProbabilityModule.cs"
#line 527 "ProbabilityModule.cs"
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
        (*(csharp2cuda_temp_5) = 0);
#line 528 "ProbabilityModule.cs"
#line 528 "ProbabilityModule.cs"
        int* csharp2cuda_temp_6 = &((output)->rows);
        (*(csharp2cuda_temp_6) = 0);
#line 529 "ProbabilityModule.cs"
#line 529 "ProbabilityModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 530 "ProbabilityModule.cs"
#line 530 "ProbabilityModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
        (*(csharp2cuda_temp_8) = 1);
#line 531 "ProbabilityModule.cs"
        {
#line 531 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 532 "ProbabilityModule.cs"
#line 532 "ProbabilityModule.cs"
                MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 532 "ProbabilityModule.cs"
                bool csharp2cuda_temp_11;
#line 532 "ProbabilityModule.cs"
                if (!(((((void*)(csharp2cuda_temp_10))) == (((void*)(nullptr))))))
                {
#line 532 "ProbabilityModule.cs"
                    MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 532 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_13 = (csharp2cuda_temp_12)->valid;
#line 532 "ProbabilityModule.cs"
                    csharp2cuda_temp_11 = (!(csharp2cuda_temp_13));
                }
                else
                {
#line 532 "ProbabilityModule.cs"
                    csharp2cuda_temp_11 = true;
                }
                if (csharp2cuda_temp_11)
                {
#line 532 "ProbabilityModule.cs"
#line 532 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_14 = &((output)->valid);
                    (*(csharp2cuda_temp_14) = 0);
                }
#line 531 "ProbabilityModule.cs"
                int* csharp2cuda_temp_9 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
            }
        }
    }
#line 534 "ProbabilityModule.cs"
    __syncthreads();
#line 535 "ProbabilityModule.cs"
#line 535 "ProbabilityModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 536 "ProbabilityModule.cs"
        return;
    }
#line 538 "ProbabilityModule.cs"
    float* csharp2cuda_temp_16;
#line 538 "ProbabilityModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 538 "ProbabilityModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 538 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 538 "ProbabilityModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 538 "ProbabilityModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 539 "ProbabilityModule.cs"
    float* csharp2cuda_temp_18;
#line 539 "ProbabilityModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 539 "ProbabilityModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 539 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 539 "ProbabilityModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 539 "ProbabilityModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 540 "ProbabilityModule.cs"
    unsigned long long csharp2cuda_temp_20 = (output)->data_pointer;
#line 540 "ProbabilityModule.cs"
    float* result = ((float*)(csharp2cuda_temp_20));
#line 541 "ProbabilityModule.cs"
    unsigned long long csharp2cuda_temp_21 = (output)->scratch_pointer;
#line 541 "ProbabilityModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_21));
#line 543 "ProbabilityModule.cs"
    if (((opcode) == (3)))
#line 544 "ProbabilityModule.cs"
    {
#line 546 "ProbabilityModule.cs"
#line 546 "ProbabilityModule.cs"
        int csharp2cuda_temp_22 = (first)->count;
        if (((csharp2cuda_temp_22) > (mathblocks_limit_explicit_subset_size())))
#line 547 "ProbabilityModule.cs"
        {
#line 548 "ProbabilityModule.cs"
            if (((thread) == (0)))
            {
#line 549 "ProbabilityModule.cs"
#line 549 "ProbabilityModule.cs"
                int* csharp2cuda_temp_23 = &((output)->valid);
                (*(csharp2cuda_temp_23) = 0);
            }
#line 550 "ProbabilityModule.cs"
            return;
        }
#line 552 "ProbabilityModule.cs"
#line 552 "ProbabilityModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 552 "ProbabilityModule.cs"
        bool csharp2cuda_temp_25 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_24), 1), thread);
        if ((!(csharp2cuda_temp_25)))
        {
#line 553 "ProbabilityModule.cs"
            return;
        }
#line 554 "ProbabilityModule.cs"
        __syncthreads();
#line 555 "ProbabilityModule.cs"
        {
#line 555 "ProbabilityModule.cs"
            int mask = csharp2cuda_i32_add(thread, 1);
            while (true)
            {
#line 555 "ProbabilityModule.cs"
                bool csharp2cuda_temp_28 = (output)->valid;
#line 555 "ProbabilityModule.cs"
                bool csharp2cuda_temp_29;
#line 555 "ProbabilityModule.cs"
                if (csharp2cuda_temp_28)
                {
#line 555 "ProbabilityModule.cs"
                    int csharp2cuda_temp_30 = (output)->count;
#line 555 "ProbabilityModule.cs"
                    csharp2cuda_temp_29 = ((mask) <= (csharp2cuda_temp_30));
                }
                else
                {
#line 555 "ProbabilityModule.cs"
                    csharp2cuda_temp_29 = false;
                }
                if (!(csharp2cuda_temp_29))
                    break;
#line 556 "ProbabilityModule.cs"
                {
#line 557 "ProbabilityModule.cs"
                    float sum = 0.0f;
#line 558 "ProbabilityModule.cs"
                    {
#line 558 "ProbabilityModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 558 "ProbabilityModule.cs"
                            int csharp2cuda_temp_32 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_32))))
                                break;
#line 559 "ProbabilityModule.cs"
                            if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, index))) != (0)))
                            {
#line 559 "ProbabilityModule.cs"
#line 559 "ProbabilityModule.cs"
                                float* csharp2cuda_temp_33 = &(sum);
#line 559 "ProbabilityModule.cs"
                                float csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 559 "ProbabilityModule.cs"
                                float csharp2cuda_temp_35 = (a)[index];
                                (*(csharp2cuda_temp_33) = __fadd_rn(csharp2cuda_temp_34, csharp2cuda_temp_35));
                            }
#line 558 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_31 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                        }
                    }
#line 560 "ProbabilityModule.cs"
#line 560 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_36 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
                    (*(csharp2cuda_temp_36) = sum);
#line 561 "ProbabilityModule.cs"
                    if ((!(isfinite(sum))))
                    {
#line 561 "ProbabilityModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
                }
#line 555 "ProbabilityModule.cs"
                int* csharp2cuda_temp_26 = &(mask);
#line 555 "ProbabilityModule.cs"
                int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
                (*(csharp2cuda_temp_26) = csharp2cuda_i32_add(csharp2cuda_temp_27, blockDim.x));
            }
        }
#line 563 "ProbabilityModule.cs"
        return;
    }
#line 566 "ProbabilityModule.cs"
    if (((opcode) == (19)))
#line 567 "ProbabilityModule.cs"
    {
#line 568 "ProbabilityModule.cs"
        int csharp2cuda_temp_37 = (first)->count;
#line 568 "ProbabilityModule.cs"
        int csharp2cuda_temp_38;
#line 568 "ProbabilityModule.cs"
        if (((csharp2cuda_temp_37) <= (1)))
        {
#line 568 "ProbabilityModule.cs"
            csharp2cuda_temp_38 = 1;
        }
        else
        {
#line 568 "ProbabilityModule.cs"
            int csharp2cuda_temp_39 = (first)->count;
#line 568 "ProbabilityModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_sub(csharp2cuda_temp_39, 1);
        }
#line 568 "ProbabilityModule.cs"
        int count = csharp2cuda_temp_38;
#line 569 "ProbabilityModule.cs"
#line 569 "ProbabilityModule.cs"
        bool csharp2cuda_temp_40 = mathblocks_set_vector_shape(output, count, thread);
        if ((!(csharp2cuda_temp_40)))
        {
#line 570 "ProbabilityModule.cs"
            return;
        }
#line 571 "ProbabilityModule.cs"
        __syncthreads();
#line 572 "ProbabilityModule.cs"
#line 572 "ProbabilityModule.cs"
        int csharp2cuda_temp_41 = (first)->count;
        if (((csharp2cuda_temp_41) <= (1)))
#line 573 "ProbabilityModule.cs"
        {
#line 574 "ProbabilityModule.cs"
            if (((thread) == (0)))
            {
#line 574 "ProbabilityModule.cs"
#line 574 "ProbabilityModule.cs"
                float* csharp2cuda_temp_42 = &((result)[0]);
                (*(csharp2cuda_temp_42) = 0.0f);
            }
        }
        else
#line 577 "ProbabilityModule.cs"
        {
#line 578 "ProbabilityModule.cs"
            {
#line 578 "ProbabilityModule.cs"
                int index = csharp2cuda_i32_add(thread, 1);
                while (true)
                {
#line 578 "ProbabilityModule.cs"
                    int csharp2cuda_temp_45 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_45))))
                        break;
#line 579 "ProbabilityModule.cs"
                    {
#line 580 "ProbabilityModule.cs"
#line 580 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_46 = &((result)[csharp2cuda_i32_sub(index, 1)]);
#line 580 "ProbabilityModule.cs"
                        float csharp2cuda_temp_47 = (a)[index];
                        (*(csharp2cuda_temp_46) = __fmul_rn(((float)(index)), csharp2cuda_temp_47));
#line 581 "ProbabilityModule.cs"
#line 581 "ProbabilityModule.cs"
                        float csharp2cuda_temp_48 = (result)[csharp2cuda_i32_sub(index, 1)];
                        if ((!(isfinite(csharp2cuda_temp_48))))
                        {
#line 581 "ProbabilityModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 578 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_43 = &(index);
#line 578 "ProbabilityModule.cs"
                    int csharp2cuda_temp_44 = *(csharp2cuda_temp_43);
                    (*(csharp2cuda_temp_43) = csharp2cuda_i32_add(csharp2cuda_temp_44, blockDim.x));
                }
            }
        }
#line 584 "ProbabilityModule.cs"
        return;
    }
#line 587 "ProbabilityModule.cs"
#line 587 "ProbabilityModule.cs"
    bool csharp2cuda_temp_49;
#line 587 "ProbabilityModule.cs"
    if (!(((opcode) == (24))))
    {
#line 587 "ProbabilityModule.cs"
        csharp2cuda_temp_49 = ((opcode) == (27));
    }
    else
    {
#line 587 "ProbabilityModule.cs"
        csharp2cuda_temp_49 = true;
    }
    if (csharp2cuda_temp_49)
#line 588 "ProbabilityModule.cs"
    {
#line 589 "ProbabilityModule.cs"
        if (((thread) == (0)))
#line 590 "ProbabilityModule.cs"
        {
#line 591 "ProbabilityModule.cs"
#line 591 "ProbabilityModule.cs"
            int csharp2cuda_temp_50 = (first)->count;
            if (((csharp2cuda_temp_50) <= (0)))
#line 592 "ProbabilityModule.cs"
            {
#line 593 "ProbabilityModule.cs"
#line 593 "ProbabilityModule.cs"
                int* csharp2cuda_temp_51 = &((output)->valid);
                (*(csharp2cuda_temp_51) = 0);
#line 594 "ProbabilityModule.cs"
                return;
            }
#line 596 "ProbabilityModule.cs"
            {
#line 596 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 596 "ProbabilityModule.cs"
                    int csharp2cuda_temp_53 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_53))))
                        break;
#line 597 "ProbabilityModule.cs"
#line 597 "ProbabilityModule.cs"
                    float csharp2cuda_temp_54 = (a)[index];
                    if (((csharp2cuda_temp_54) < (0.0f)))
                    {
#line 597 "ProbabilityModule.cs"
#line 597 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_55 = &((output)->valid);
                        (*(csharp2cuda_temp_55) = 0);
                    }
#line 596 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_52 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
                }
            }
#line 598 "ProbabilityModule.cs"
#line 598 "ProbabilityModule.cs"
            bool csharp2cuda_temp_56 = (output)->valid;
            if ((!(csharp2cuda_temp_56)))
            {
#line 599 "ProbabilityModule.cs"
                return;
            }
#line 600 "ProbabilityModule.cs"
#line 600 "ProbabilityModule.cs"
            int csharp2cuda_temp_57 = (first)->count;
#line 600 "ProbabilityModule.cs"
            bool csharp2cuda_temp_58 = mathblocks_set_vector_shape(output, csharp2cuda_temp_57, thread);
            if ((!(csharp2cuda_temp_58)))
            {
#line 601 "ProbabilityModule.cs"
                return;
            }
#line 602 "ProbabilityModule.cs"
            if (((opcode) == (24)))
#line 603 "ProbabilityModule.cs"
            {
#line 604 "ProbabilityModule.cs"
                int csharp2cuda_temp_59 = (first)->count;
#line 604 "ProbabilityModule.cs"
                float total = mathblocks_compensated_sum(a, csharp2cuda_temp_59);
#line 605 "ProbabilityModule.cs"
                {
#line 605 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 605 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_61 = (output)->valid;
#line 605 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_62;
#line 605 "ProbabilityModule.cs"
                        if (csharp2cuda_temp_61)
                        {
#line 605 "ProbabilityModule.cs"
                            int csharp2cuda_temp_63 = (first)->count;
#line 605 "ProbabilityModule.cs"
                            csharp2cuda_temp_62 = ((index) < (csharp2cuda_temp_63));
                        }
                        else
                        {
#line 605 "ProbabilityModule.cs"
                            csharp2cuda_temp_62 = false;
                        }
                        if (!(csharp2cuda_temp_62))
                            break;
#line 606 "ProbabilityModule.cs"
#line 606 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_64 = &((result)[index]);
#line 606 "ProbabilityModule.cs"
                        float csharp2cuda_temp_65 = (a)[index];
#line 606 "ProbabilityModule.cs"
                        float csharp2cuda_temp_66 = __fdiv_rn(1.0f, total);
                        (*(csharp2cuda_temp_64) = __fmul_rn(csharp2cuda_temp_65, csharp2cuda_temp_66));
#line 605 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_60 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_60));
                    }
                }
            }
            else
#line 609 "ProbabilityModule.cs"
            {
#line 610 "ProbabilityModule.cs"
                float maximum = (a)[0];
#line 611 "ProbabilityModule.cs"
                {
#line 611 "ProbabilityModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 611 "ProbabilityModule.cs"
                        int csharp2cuda_temp_68 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_68))))
                            break;
#line 612 "ProbabilityModule.cs"
#line 612 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_69 = &(maximum);
#line 612 "ProbabilityModule.cs"
                        float csharp2cuda_temp_70 = (a)[index];
                        (*(csharp2cuda_temp_69) = mathblocks_maximum(maximum, csharp2cuda_temp_70));
#line 611 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_67 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_67));
                    }
                }
#line 613 "ProbabilityModule.cs"
                {
#line 613 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 613 "ProbabilityModule.cs"
                        int csharp2cuda_temp_72 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_72))))
                            break;
#line 614 "ProbabilityModule.cs"
#line 614 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_73 = &((result)[index]);
#line 614 "ProbabilityModule.cs"
                        float csharp2cuda_temp_74 = (a)[index];
                        (*(csharp2cuda_temp_73) = mathblocks_exponential(__fsub_rn(csharp2cuda_temp_74, maximum)));
#line 613 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_71 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
                    }
                }
#line 615 "ProbabilityModule.cs"
                int csharp2cuda_temp_75 = (first)->count;
#line 615 "ProbabilityModule.cs"
                float total = mathblocks_compensated_sum(result, csharp2cuda_temp_75);
#line 616 "ProbabilityModule.cs"
                float scale = __fdiv_rn(1.0f, total);
#line 617 "ProbabilityModule.cs"
                {
#line 617 "ProbabilityModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 617 "ProbabilityModule.cs"
                        int csharp2cuda_temp_77 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_77))))
                            break;
#line 618 "ProbabilityModule.cs"
#line 618 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_78 = &((result)[index]);
#line 618 "ProbabilityModule.cs"
                        float csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
                        (*(csharp2cuda_temp_78) = __fmul_rn(csharp2cuda_temp_79, scale));
#line 617 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_76 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_76));
                    }
                }
            }
#line 620 "ProbabilityModule.cs"
            {
#line 620 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 620 "ProbabilityModule.cs"
                    int csharp2cuda_temp_81 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_81))))
                        break;
#line 621 "ProbabilityModule.cs"
#line 621 "ProbabilityModule.cs"
                    float csharp2cuda_temp_82 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_82))))
                    {
#line 621 "ProbabilityModule.cs"
#line 621 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_83 = &((output)->valid);
                        (*(csharp2cuda_temp_83) = 0);
                    }
#line 620 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
                }
            }
        }
#line 623 "ProbabilityModule.cs"
        return;
    }
#line 626 "ProbabilityModule.cs"
    if (((thread) != (0)))
    {
#line 627 "ProbabilityModule.cs"
        return;
    }
#line 629 "ProbabilityModule.cs"
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_84;
#line 629 "ProbabilityModule.cs"
    if (!(((opcode) == (0))))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_84 = ((opcode) == (1));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_84 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_85;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_84))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_85 = ((opcode) == (2));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_85 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_86;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_85))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_86 = ((opcode) == (23));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_86 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_87;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_86))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_87 = ((opcode) == (25));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_87 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_88;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_87))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_88 = ((opcode) == (26));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_88 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_89;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_88))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_89 = ((opcode) == (28));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_89 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_90;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_89))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_90 = ((opcode) == (29));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_90 = true;
    }
#line 629 "ProbabilityModule.cs"
    bool csharp2cuda_temp_91;
#line 629 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_90))
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_91 = ((opcode) == (30));
    }
    else
    {
#line 629 "ProbabilityModule.cs"
        csharp2cuda_temp_91 = true;
    }
    if (csharp2cuda_temp_91)
#line 631 "ProbabilityModule.cs"
    {
#line 632 "ProbabilityModule.cs"
        float value = 0.0f;
#line 633 "ProbabilityModule.cs"
        bool converged = true;
#line 636 "ProbabilityModule.cs"
        float csharp2cuda_temp_92;
#line 636 "ProbabilityModule.cs"
        if (((((void*)(first))) == (((void*)(nullptr)))))
        {
#line 636 "ProbabilityModule.cs"
            csharp2cuda_temp_92 = 0.0f;
        }
        else
        {
#line 636 "ProbabilityModule.cs"
            csharp2cuda_temp_92 = (first)->scalar_value;
        }
#line 637 "ProbabilityModule.cs"
        float csharp2cuda_temp_93;
#line 637 "ProbabilityModule.cs"
        if (((((void*)(second))) == (((void*)(nullptr)))))
        {
#line 637 "ProbabilityModule.cs"
            csharp2cuda_temp_93 = 0.0f;
        }
        else
        {
#line 637 "ProbabilityModule.cs"
            csharp2cuda_temp_93 = (second)->scalar_value;
        }
#line 638 "ProbabilityModule.cs"
        float csharp2cuda_temp_94;
#line 638 "ProbabilityModule.cs"
        if (((((void*)(third))) == (((void*)(nullptr)))))
        {
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_94 = 0.0f;
        }
        else
        {
#line 638 "ProbabilityModule.cs"
            csharp2cuda_temp_94 = (third)->scalar_value;
        }
#line 639 "ProbabilityModule.cs"
        float* csharp2cuda_temp_95 = &(value);
#line 640 "ProbabilityModule.cs"
        bool* csharp2cuda_temp_96 = &(converged);
#line 634 "ProbabilityModule.cs"
        bool valid = mathblocks_probability_scalar_value(opcode, csharp2cuda_temp_92, csharp2cuda_temp_93, csharp2cuda_temp_94, csharp2cuda_temp_95, csharp2cuda_temp_96);
#line 641 "ProbabilityModule.cs"
        if ((!(converged)))
        {
#line 641 "ProbabilityModule.cs"
            mathblocks_nonconvergence_record_probability(opcode);
        }
#line 642 "ProbabilityModule.cs"
#line 642 "ProbabilityModule.cs"
        float* csharp2cuda_temp_97 = &((output)->scalar_value);
        (*(csharp2cuda_temp_97) = value);
#line 643 "ProbabilityModule.cs"
        if ((!(valid)))
        {
#line 643 "ProbabilityModule.cs"
#line 643 "ProbabilityModule.cs"
            int* csharp2cuda_temp_98 = &((output)->valid);
            (*(csharp2cuda_temp_98) = 0);
        }
#line 644 "ProbabilityModule.cs"
        return;
    }
#line 647 "ProbabilityModule.cs"
#line 647 "ProbabilityModule.cs"
    bool csharp2cuda_temp_99;
#line 647 "ProbabilityModule.cs"
    if (((opcode) >= (4)))
    {
#line 647 "ProbabilityModule.cs"
        csharp2cuda_temp_99 = ((opcode) <= (16));
    }
    else
    {
#line 647 "ProbabilityModule.cs"
        csharp2cuda_temp_99 = false;
    }
    if (csharp2cuda_temp_99)
#line 648 "ProbabilityModule.cs"
    {
#line 649 "ProbabilityModule.cs"
        bool csharp2cuda_temp_100;
#line 649 "ProbabilityModule.cs"
        if (((opcode) == (12)))
        {
#line 650 "ProbabilityModule.cs"
            int csharp2cuda_temp_101 = (first)->count;
#line 649 "ProbabilityModule.cs"
            csharp2cuda_temp_100 = mathblocks_probability_distribution(a, csharp2cuda_temp_101);
        }
        else
        {
#line 651 "ProbabilityModule.cs"
            int csharp2cuda_temp_102 = (first)->count;
#line 649 "ProbabilityModule.cs"
            csharp2cuda_temp_100 = mathblocks_probability_distribution(a, csharp2cuda_temp_102);
        }
#line 649 "ProbabilityModule.cs"
        bool first_distribution = csharp2cuda_temp_100;
#line 652 "ProbabilityModule.cs"
        bool csharp2cuda_temp_103;
#line 652 "ProbabilityModule.cs"
        if (!(((opcode) == (4))))
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_103 = ((opcode) == (7));
        }
        else
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_103 = true;
        }
#line 652 "ProbabilityModule.cs"
        bool csharp2cuda_temp_104;
#line 652 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_103))
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_104 = ((opcode) == (9));
        }
        else
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_104 = true;
        }
#line 652 "ProbabilityModule.cs"
        bool csharp2cuda_temp_105;
#line 652 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_104))
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_105 = ((opcode) == (10));
        }
        else
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_105 = true;
        }
#line 652 "ProbabilityModule.cs"
        bool csharp2cuda_temp_106;
#line 652 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_105))
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_106 = ((opcode) == (11));
        }
        else
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_106 = true;
        }
#line 652 "ProbabilityModule.cs"
        bool csharp2cuda_temp_107;
#line 652 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_106))
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_107 = ((opcode) == (15));
        }
        else
        {
#line 652 "ProbabilityModule.cs"
            csharp2cuda_temp_107 = true;
        }
#line 652 "ProbabilityModule.cs"
        bool pair = csharp2cuda_temp_107;
#line 654 "ProbabilityModule.cs"
#line 654 "ProbabilityModule.cs"
        bool csharp2cuda_temp_108;
#line 654 "ProbabilityModule.cs"
        if (!((!(first_distribution))))
        {
#line 654 "ProbabilityModule.cs"
            bool csharp2cuda_temp_109;
#line 654 "ProbabilityModule.cs"
            if (pair)
            {
#line 655 "ProbabilityModule.cs"
                int csharp2cuda_temp_110 = (first)->count;
#line 655 "ProbabilityModule.cs"
                int csharp2cuda_temp_111 = (second)->count;
#line 655 "ProbabilityModule.cs"
                bool csharp2cuda_temp_112;
#line 655 "ProbabilityModule.cs"
                if (!(((csharp2cuda_temp_110) != (csharp2cuda_temp_111))))
                {
#line 655 "ProbabilityModule.cs"
                    int csharp2cuda_temp_113 = (second)->count;
#line 655 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_114 = mathblocks_probability_distribution(b, csharp2cuda_temp_113);
#line 655 "ProbabilityModule.cs"
                    csharp2cuda_temp_112 = (!(csharp2cuda_temp_114));
                }
                else
                {
#line 655 "ProbabilityModule.cs"
                    csharp2cuda_temp_112 = true;
                }
#line 654 "ProbabilityModule.cs"
                csharp2cuda_temp_109 = csharp2cuda_temp_112;
            }
            else
            {
#line 654 "ProbabilityModule.cs"
                csharp2cuda_temp_109 = false;
            }
#line 654 "ProbabilityModule.cs"
            csharp2cuda_temp_108 = csharp2cuda_temp_109;
        }
        else
        {
#line 654 "ProbabilityModule.cs"
            csharp2cuda_temp_108 = true;
        }
        if (csharp2cuda_temp_108)
#line 656 "ProbabilityModule.cs"
        {
#line 657 "ProbabilityModule.cs"
#line 657 "ProbabilityModule.cs"
            int* csharp2cuda_temp_115 = &((output)->valid);
            (*(csharp2cuda_temp_115) = 0);
#line 658 "ProbabilityModule.cs"
            return;
        }
#line 660 "ProbabilityModule.cs"
        float value = 0.0f;
#line 661 "ProbabilityModule.cs"
        if (((opcode) == (4)))
#line 662 "ProbabilityModule.cs"
        {
#line 663 "ProbabilityModule.cs"
            {
#line 663 "ProbabilityModule.cs"
                int index = 0;
                while (true)
                {
#line 663 "ProbabilityModule.cs"
                    int csharp2cuda_temp_117 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_117))))
                        break;
#line 664 "ProbabilityModule.cs"
#line 664 "ProbabilityModule.cs"
                    float* csharp2cuda_temp_118 = &(value);
#line 664 "ProbabilityModule.cs"
                    float csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
#line 664 "ProbabilityModule.cs"
                    float csharp2cuda_temp_120 = (a)[index];
#line 664 "ProbabilityModule.cs"
                    float csharp2cuda_temp_121 = (b)[index];
                    (*(csharp2cuda_temp_118) = __fadd_rn(csharp2cuda_temp_119, mathblocks_square_root(__fmul_rn(csharp2cuda_temp_120, csharp2cuda_temp_121))));
#line 663 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_116 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                }
            }
        }
        else
        {
#line 666 "ProbabilityModule.cs"
            if (((opcode) == (5)))
#line 667 "ProbabilityModule.cs"
            {
#line 669 "ProbabilityModule.cs"
#line 669 "ProbabilityModule.cs"
                float* csharp2cuda_temp_122 = &(value);
#line 669 "ProbabilityModule.cs"
                int csharp2cuda_temp_123 = (first)->count;
#line 669 "ProbabilityModule.cs"
                float csharp2cuda_temp_124 = mathblocks_probability_entropy(a, csharp2cuda_temp_123);
#line 669 "ProbabilityModule.cs"
                float csharp2cuda_temp_125 = __fdiv_rn(csharp2cuda_temp_124, 0.6931472f);
                (*(csharp2cuda_temp_122) = csharp2cuda_temp_125);
            }
            else
            {
#line 671 "ProbabilityModule.cs"
                if (((opcode) == (6)))
#line 672 "ProbabilityModule.cs"
                {
#line 673 "ProbabilityModule.cs"
                    int first_count = 0;
#line 674 "ProbabilityModule.cs"
                    int second_count = 0;
#line 675 "ProbabilityModule.cs"
                    int condition_count = 0;
#line 676 "ProbabilityModule.cs"
#line 676 "ProbabilityModule.cs"
                    float csharp2cuda_temp_126 = (second)->scalar_value;
#line 676 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_127 = &(first_count);
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_128 = mathblocks_probability_integer(csharp2cuda_temp_126, csharp2cuda_temp_127);
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_129;
#line 676 "ProbabilityModule.cs"
                    if (!((!(csharp2cuda_temp_128))))
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_129 = ((first_count) <= (0));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_129 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_130;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_129))
                    {
#line 677 "ProbabilityModule.cs"
                        float csharp2cuda_temp_131 = (third)->scalar_value;
#line 677 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_132 = &(second_count);
#line 677 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_133 = mathblocks_probability_integer(csharp2cuda_temp_131, csharp2cuda_temp_132);
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_130 = (!(csharp2cuda_temp_133));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_130 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_134;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_130))
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_134 = ((second_count) <= (0));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_134 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_135;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_134))
                    {
#line 678 "ProbabilityModule.cs"
                        float csharp2cuda_temp_136 = (fourth)->scalar_value;
#line 678 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_137 = &(condition_count);
#line 678 "ProbabilityModule.cs"
                        bool csharp2cuda_temp_138 = mathblocks_probability_integer(csharp2cuda_temp_136, csharp2cuda_temp_137);
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_135 = (!(csharp2cuda_temp_138));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_135 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_139;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_135))
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_139 = ((condition_count) <= (0));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_139 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_140;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_139))
                    {
#line 679 "ProbabilityModule.cs"
                        int csharp2cuda_temp_141 = (first)->count;
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_140 = ((csharp2cuda_i64_mul(((long long)(first_count)), ((long long)(second_count)))) > (((long long)(csharp2cuda_temp_141))));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_140 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_142;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_140))
                    {
#line 680 "ProbabilityModule.cs"
                        int csharp2cuda_temp_143 = (first)->count;
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_142 = ((csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(first_count)), ((long long)(second_count))), ((long long)(condition_count)))) != (((long long)(csharp2cuda_temp_143))));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_142 = true;
                    }
#line 676 "ProbabilityModule.cs"
                    bool csharp2cuda_temp_144;
#line 676 "ProbabilityModule.cs"
                    if (!(csharp2cuda_temp_142))
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_144 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 676 "ProbabilityModule.cs"
                        csharp2cuda_temp_144 = true;
                    }
                    if (csharp2cuda_temp_144)
#line 681 "ProbabilityModule.cs"
                    {
#line 682 "ProbabilityModule.cs"
#line 682 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_145 = &((output)->valid);
                        (*(csharp2cuda_temp_145) = 0);
#line 683 "ProbabilityModule.cs"
                        return;
                    }
#line 685 "ProbabilityModule.cs"
                    int first_condition_count = csharp2cuda_i32_mul(first_count, condition_count);
#line 686 "ProbabilityModule.cs"
                    int second_condition_count = csharp2cuda_i32_mul(second_count, condition_count);
#line 687 "ProbabilityModule.cs"
                    float* first_condition = scratch;
#line 688 "ProbabilityModule.cs"
                    float* second_condition = csharp2cuda_pointer_add(first_condition, first_condition_count);
#line 689 "ProbabilityModule.cs"
                    float* condition = csharp2cuda_pointer_add(second_condition, second_condition_count);
#line 690 "ProbabilityModule.cs"
                    {
#line 690 "ProbabilityModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_add(csharp2cuda_i32_add(first_condition_count, second_condition_count), condition_count)))))
                                break;
#line 691 "ProbabilityModule.cs"
#line 691 "ProbabilityModule.cs"
                            float* csharp2cuda_temp_147 = &((scratch)[index]);
                            (*(csharp2cuda_temp_147) = 0.0f);
#line 690 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_146 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
                        }
                    }
#line 692 "ProbabilityModule.cs"
                    {
#line 692 "ProbabilityModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (first_count))))
                                break;
#line 693 "ProbabilityModule.cs"
                            {
#line 693 "ProbabilityModule.cs"
                                int second_index = 0;
                                while (true)
                                {
                                    if (!(((second_index) < (second_count))))
                                        break;
#line 694 "ProbabilityModule.cs"
                                    {
#line 694 "ProbabilityModule.cs"
                                        int state = 0;
                                        while (true)
                                        {
                                            if (!(((state) < (condition_count))))
                                                break;
#line 695 "ProbabilityModule.cs"
                                            {
#line 696 "ProbabilityModule.cs"
                                                float probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, second_count), second_index), condition_count), state)];
#line 698 "ProbabilityModule.cs"
#line 698 "ProbabilityModule.cs"
                                                float* csharp2cuda_temp_151 = &((first_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, condition_count), state)]);
#line 698 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                                                (*(csharp2cuda_temp_151) = __fadd_rn(csharp2cuda_temp_152, probability));
#line 699 "ProbabilityModule.cs"
#line 699 "ProbabilityModule.cs"
                                                float* csharp2cuda_temp_153 = &((second_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, condition_count), state)]);
#line 699 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
                                                (*(csharp2cuda_temp_153) = __fadd_rn(csharp2cuda_temp_154, probability));
#line 700 "ProbabilityModule.cs"
#line 700 "ProbabilityModule.cs"
                                                float* csharp2cuda_temp_155 = &((condition)[state]);
#line 700 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_156 = *(csharp2cuda_temp_155);
                                                (*(csharp2cuda_temp_155) = __fadd_rn(csharp2cuda_temp_156, probability));
                                            }
#line 694 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_150 = &(state);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_150));
                                        }
                                    }
#line 693 "ProbabilityModule.cs"
                                    int* csharp2cuda_temp_149 = &(second_index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_149));
                                }
                            }
#line 692 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_148 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_148));
                        }
                    }
#line 702 "ProbabilityModule.cs"
                    {
#line 702 "ProbabilityModule.cs"
                        int first_index = 0;
                        while (true)
                        {
                            if (!(((first_index) < (first_count))))
                                break;
#line 703 "ProbabilityModule.cs"
                            {
#line 703 "ProbabilityModule.cs"
                                int second_index = 0;
                                while (true)
                                {
                                    if (!(((second_index) < (second_count))))
                                        break;
#line 704 "ProbabilityModule.cs"
                                    {
#line 704 "ProbabilityModule.cs"
                                        int state = 0;
                                        while (true)
                                        {
                                            if (!(((state) < (condition_count))))
                                                break;
#line 705 "ProbabilityModule.cs"
                                            {
#line 706 "ProbabilityModule.cs"
                                                float probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, second_count), second_index), condition_count), state)];
#line 708 "ProbabilityModule.cs"
                                                if (((probability) == (0.0f)))
                                                {
#line 708 "ProbabilityModule.cs"
                                                    goto csharp2cuda_for_continue_15;
                                                }
#line 709 "ProbabilityModule.cs"
#line 709 "ProbabilityModule.cs"
                                                float* csharp2cuda_temp_160 = &(value);
#line 709 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_161 = *(csharp2cuda_temp_160);
#line 710 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_162 = (condition)[state];
#line 711 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_163 = (first_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(first_index, condition_count), state)];
#line 712 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_164 = (second_condition)[csharp2cuda_i32_add(csharp2cuda_i32_mul(second_index, condition_count), state)];
#line 710 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_165 = __fdiv_rn(__fmul_rn(probability, csharp2cuda_temp_162), __fmul_rn(csharp2cuda_temp_163, csharp2cuda_temp_164));
                                                (*(csharp2cuda_temp_160) = __fadd_rn(csharp2cuda_temp_161, __fmul_rn(probability, mathblocks_natural_logarithm(csharp2cuda_temp_165))));
                                            }
                                            csharp2cuda_for_continue_15:
#line 704 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_159 = &(state);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                                        }
                                    }
#line 703 "ProbabilityModule.cs"
                                    int* csharp2cuda_temp_158 = &(second_index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                                }
                            }
#line 702 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_157 = &(first_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_157));
                        }
                    }
                }
                else
                {
#line 715 "ProbabilityModule.cs"
                    if (((opcode) == (7)))
#line 716 "ProbabilityModule.cs"
                    {
#line 717 "ProbabilityModule.cs"
                        {
#line 717 "ProbabilityModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 717 "ProbabilityModule.cs"
                                int csharp2cuda_temp_167 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_167))))
                                    break;
#line 718 "ProbabilityModule.cs"
                                {
#line 719 "ProbabilityModule.cs"
#line 719 "ProbabilityModule.cs"
                                    float csharp2cuda_temp_168 = (a)[index];
#line 719 "ProbabilityModule.cs"
                                    bool csharp2cuda_temp_169;
#line 719 "ProbabilityModule.cs"
                                    if (((csharp2cuda_temp_168) > (0.0f)))
                                    {
#line 719 "ProbabilityModule.cs"
                                        float csharp2cuda_temp_170 = (b)[index];
#line 719 "ProbabilityModule.cs"
                                        csharp2cuda_temp_169 = ((csharp2cuda_temp_170) == (0.0f));
                                    }
                                    else
                                    {
#line 719 "ProbabilityModule.cs"
                                        csharp2cuda_temp_169 = false;
                                    }
                                    if (csharp2cuda_temp_169)
#line 720 "ProbabilityModule.cs"
                                    {
#line 721 "ProbabilityModule.cs"
#line 721 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_171 = &((output)->valid);
                                        (*(csharp2cuda_temp_171) = 0);
#line 722 "ProbabilityModule.cs"
                                        return;
                                    }
#line 724 "ProbabilityModule.cs"
#line 724 "ProbabilityModule.cs"
                                    float csharp2cuda_temp_172 = (a)[index];
                                    if (((csharp2cuda_temp_172) > (0.0f)))
                                    {
#line 725 "ProbabilityModule.cs"
#line 725 "ProbabilityModule.cs"
                                        float* csharp2cuda_temp_173 = &(value);
#line 725 "ProbabilityModule.cs"
                                        float csharp2cuda_temp_174 = *(csharp2cuda_temp_173);
#line 725 "ProbabilityModule.cs"
                                        float csharp2cuda_temp_175 = (a)[index];
#line 725 "ProbabilityModule.cs"
                                        float csharp2cuda_temp_176 = (b)[index];
                                        (*(csharp2cuda_temp_173) = __fsub_rn(csharp2cuda_temp_174, __fmul_rn(csharp2cuda_temp_175, mathblocks_natural_logarithm(csharp2cuda_temp_176))));
                                    }
                                }
#line 717 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_166 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_166));
                            }
                        }
                    }
                    else
                    {
#line 728 "ProbabilityModule.cs"
                        if (((opcode) == (8)))
#line 729 "ProbabilityModule.cs"
                        {
#line 730 "ProbabilityModule.cs"
#line 730 "ProbabilityModule.cs"
                            float* csharp2cuda_temp_177 = &(value);
#line 730 "ProbabilityModule.cs"
                            int csharp2cuda_temp_178 = (first)->count;
                            (*(csharp2cuda_temp_177) = __fsub_rn(1.0f, mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_178)));
                        }
                        else
                        {
#line 732 "ProbabilityModule.cs"
                            if (((opcode) == (9)))
#line 733 "ProbabilityModule.cs"
                            {
#line 734 "ProbabilityModule.cs"
                                {
#line 734 "ProbabilityModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
#line 734 "ProbabilityModule.cs"
                                        int csharp2cuda_temp_180 = (first)->count;
                                        if (!(((index) < (csharp2cuda_temp_180))))
                                            break;
#line 735 "ProbabilityModule.cs"
                                        {
#line 736 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_181 = (a)[index];
#line 736 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_182 = (b)[index];
#line 736 "ProbabilityModule.cs"
                                            float difference = __fsub_rn(mathblocks_square_root(csharp2cuda_temp_181), mathblocks_square_root(csharp2cuda_temp_182));
#line 737 "ProbabilityModule.cs"
#line 737 "ProbabilityModule.cs"
                                            float* csharp2cuda_temp_183 = &(value);
#line 737 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
                                            (*(csharp2cuda_temp_183) = __fadd_rn(csharp2cuda_temp_184, __fmul_rn(difference, difference)));
                                        }
#line 734 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_179 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_179));
                                    }
                                }
#line 739 "ProbabilityModule.cs"
#line 739 "ProbabilityModule.cs"
                                float* csharp2cuda_temp_185 = &(value);
#line 739 "ProbabilityModule.cs"
                                float csharp2cuda_temp_186 = __fdiv_rn(value, 2.0f);
                                (*(csharp2cuda_temp_185) = mathblocks_square_root(csharp2cuda_temp_186));
                            }
                            else
                            {
#line 741 "ProbabilityModule.cs"
                                if (((opcode) == (10)))
#line 742 "ProbabilityModule.cs"
                                {
#line 743 "ProbabilityModule.cs"
                                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 744 "ProbabilityModule.cs"
                                    {
#line 745 "ProbabilityModule.cs"
#line 745 "ProbabilityModule.cs"
                                        int* csharp2cuda_temp_187 = &((output)->valid);
                                        (*(csharp2cuda_temp_187) = 0);
#line 746 "ProbabilityModule.cs"
                                        return;
                                    }
#line 748 "ProbabilityModule.cs"
                                    {
#line 748 "ProbabilityModule.cs"
                                        int index = 0;
                                        while (true)
                                        {
#line 748 "ProbabilityModule.cs"
                                            int csharp2cuda_temp_189 = (first)->count;
                                            if (!(((index) < (csharp2cuda_temp_189))))
                                                break;
#line 749 "ProbabilityModule.cs"
#line 749 "ProbabilityModule.cs"
                                            float* csharp2cuda_temp_190 = &((scratch)[index]);
#line 749 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_191 = (a)[index];
#line 749 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_192 = (b)[index];
#line 749 "ProbabilityModule.cs"
                                            float csharp2cuda_temp_193 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_191, csharp2cuda_temp_192), 2.0f);
                                            (*(csharp2cuda_temp_190) = csharp2cuda_temp_193);
#line 748 "ProbabilityModule.cs"
                                            int* csharp2cuda_temp_188 = &(index);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
                                        }
                                    }
#line 750 "ProbabilityModule.cs"
#line 750 "ProbabilityModule.cs"
                                    float* csharp2cuda_temp_194 = &(value);
#line 750 "ProbabilityModule.cs"
                                    int csharp2cuda_temp_195 = (first)->count;
#line 750 "ProbabilityModule.cs"
                                    float csharp2cuda_temp_196 = mathblocks_probability_kl(a, scratch, csharp2cuda_temp_195);
#line 751 "ProbabilityModule.cs"
                                    int csharp2cuda_temp_197 = (first)->count;
#line 751 "ProbabilityModule.cs"
                                    float csharp2cuda_temp_198 = mathblocks_probability_kl(b, scratch, csharp2cuda_temp_197);
                                    (*(csharp2cuda_temp_194) = __fmul_rn(0.5f, __fadd_rn(csharp2cuda_temp_196, csharp2cuda_temp_198)));
                                }
                                else
                                {
#line 753 "ProbabilityModule.cs"
                                    if (((opcode) == (11)))
#line 754 "ProbabilityModule.cs"
                                    {
#line 755 "ProbabilityModule.cs"
                                        {
#line 755 "ProbabilityModule.cs"
                                            int index = 0;
                                            while (true)
                                            {
#line 755 "ProbabilityModule.cs"
                                                int csharp2cuda_temp_200 = (first)->count;
                                                if (!(((index) < (csharp2cuda_temp_200))))
                                                    break;
#line 756 "ProbabilityModule.cs"
#line 756 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_201 = (a)[index];
#line 756 "ProbabilityModule.cs"
                                                bool csharp2cuda_temp_202;
#line 756 "ProbabilityModule.cs"
                                                if (((csharp2cuda_temp_201) > (0.0f)))
                                                {
#line 756 "ProbabilityModule.cs"
                                                    float csharp2cuda_temp_203 = (b)[index];
#line 756 "ProbabilityModule.cs"
                                                    csharp2cuda_temp_202 = ((csharp2cuda_temp_203) == (0.0f));
                                                }
                                                else
                                                {
#line 756 "ProbabilityModule.cs"
                                                    csharp2cuda_temp_202 = false;
                                                }
                                                if (csharp2cuda_temp_202)
#line 757 "ProbabilityModule.cs"
                                                {
#line 758 "ProbabilityModule.cs"
#line 758 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_204 = &((output)->valid);
                                                    (*(csharp2cuda_temp_204) = 0);
#line 759 "ProbabilityModule.cs"
                                                    return;
                                                }
#line 755 "ProbabilityModule.cs"
                                                int* csharp2cuda_temp_199 = &(index);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_199));
                                            }
                                        }
#line 761 "ProbabilityModule.cs"
#line 761 "ProbabilityModule.cs"
                                        float* csharp2cuda_temp_205 = &(value);
#line 761 "ProbabilityModule.cs"
                                        int csharp2cuda_temp_206 = (first)->count;
#line 761 "ProbabilityModule.cs"
                                        float csharp2cuda_temp_207 = mathblocks_probability_kl(a, b, csharp2cuda_temp_206);
                                        (*(csharp2cuda_temp_205) = csharp2cuda_temp_207);
                                    }
                                    else
                                    {
#line 763 "ProbabilityModule.cs"
                                        if (((opcode) == (12)))
#line 764 "ProbabilityModule.cs"
                                        {
#line 765 "ProbabilityModule.cs"
                                            int rows = (first)->rows;
#line 766 "ProbabilityModule.cs"
                                            int columns = (first)->columns;
#line 767 "ProbabilityModule.cs"
                                            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 768 "ProbabilityModule.cs"
                                            {
#line 769 "ProbabilityModule.cs"
#line 769 "ProbabilityModule.cs"
                                                int* csharp2cuda_temp_208 = &((output)->valid);
                                                (*(csharp2cuda_temp_208) = 0);
#line 770 "ProbabilityModule.cs"
                                                return;
                                            }
#line 772 "ProbabilityModule.cs"
                                            float* row_totals = scratch;
#line 773 "ProbabilityModule.cs"
                                            float* column_totals = csharp2cuda_pointer_add(scratch, rows);
#line 774 "ProbabilityModule.cs"
                                            {
#line 774 "ProbabilityModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
                                                    if (!(((index) < (csharp2cuda_i32_add(rows, columns)))))
                                                        break;
#line 774 "ProbabilityModule.cs"
#line 774 "ProbabilityModule.cs"
                                                    float* csharp2cuda_temp_210 = &((scratch)[index]);
                                                    (*(csharp2cuda_temp_210) = 0.0f);
#line 774 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_209 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_209));
                                                }
                                            }
#line 775 "ProbabilityModule.cs"
                                            {
#line 775 "ProbabilityModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 776 "ProbabilityModule.cs"
                                                    {
#line 776 "ProbabilityModule.cs"
                                                        int column = 0;
                                                        while (true)
                                                        {
                                                            if (!(((column) < (columns))))
                                                                break;
#line 777 "ProbabilityModule.cs"
                                                            {
#line 778 "ProbabilityModule.cs"
                                                                float probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 779 "ProbabilityModule.cs"
#line 779 "ProbabilityModule.cs"
                                                                float* csharp2cuda_temp_213 = &((row_totals)[row]);
#line 779 "ProbabilityModule.cs"
                                                                float csharp2cuda_temp_214 = *(csharp2cuda_temp_213);
                                                                (*(csharp2cuda_temp_213) = __fadd_rn(csharp2cuda_temp_214, probability));
#line 780 "ProbabilityModule.cs"
#line 780 "ProbabilityModule.cs"
                                                                float* csharp2cuda_temp_215 = &((column_totals)[column]);
#line 780 "ProbabilityModule.cs"
                                                                float csharp2cuda_temp_216 = *(csharp2cuda_temp_215);
                                                                (*(csharp2cuda_temp_215) = __fadd_rn(csharp2cuda_temp_216, probability));
                                                            }
#line 776 "ProbabilityModule.cs"
                                                            int* csharp2cuda_temp_212 = &(column);
                                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_212));
                                                        }
                                                    }
#line 775 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_211 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_211));
                                                }
                                            }
#line 782 "ProbabilityModule.cs"
                                            {
#line 782 "ProbabilityModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 783 "ProbabilityModule.cs"
                                                    {
#line 783 "ProbabilityModule.cs"
                                                        int column = 0;
                                                        while (true)
                                                        {
                                                            if (!(((column) < (columns))))
                                                                break;
#line 784 "ProbabilityModule.cs"
                                                            {
#line 785 "ProbabilityModule.cs"
                                                                float probability = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 786 "ProbabilityModule.cs"
                                                                if (((probability) > (0.0f)))
                                                                {
#line 787 "ProbabilityModule.cs"
#line 787 "ProbabilityModule.cs"
                                                                    float* csharp2cuda_temp_219 = &(value);
#line 787 "ProbabilityModule.cs"
                                                                    float csharp2cuda_temp_220 = *(csharp2cuda_temp_219);
#line 788 "ProbabilityModule.cs"
                                                                    float csharp2cuda_temp_221 = (row_totals)[row];
#line 788 "ProbabilityModule.cs"
                                                                    float csharp2cuda_temp_222 = (column_totals)[column];
#line 788 "ProbabilityModule.cs"
                                                                    float csharp2cuda_temp_223 = __fdiv_rn(probability, __fmul_rn(csharp2cuda_temp_221, csharp2cuda_temp_222));
                                                                    (*(csharp2cuda_temp_219) = __fadd_rn(csharp2cuda_temp_220, __fmul_rn(probability, mathblocks_natural_logarithm(csharp2cuda_temp_223))));
                                                                }
                                                            }
#line 783 "ProbabilityModule.cs"
                                                            int* csharp2cuda_temp_218 = &(column);
                                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_218));
                                                        }
                                                    }
#line 782 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_217 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                                                }
                                            }
                                        }
                                        else
                                        {
#line 791 "ProbabilityModule.cs"
#line 791 "ProbabilityModule.cs"
                                            bool csharp2cuda_temp_224;
#line 791 "ProbabilityModule.cs"
                                            if (!(((opcode) == (13))))
                                            {
#line 791 "ProbabilityModule.cs"
                                                csharp2cuda_temp_224 = ((opcode) == (16));
                                            }
                                            else
                                            {
#line 791 "ProbabilityModule.cs"
                                                csharp2cuda_temp_224 = true;
                                            }
                                            if (csharp2cuda_temp_224)
#line 792 "ProbabilityModule.cs"
                                            {
#line 793 "ProbabilityModule.cs"
#line 795 "ProbabilityModule.cs"
                                                int csharp2cuda_temp_225 = (first)->count;
#line 796 "ProbabilityModule.cs"
                                                float csharp2cuda_temp_226 = (second)->scalar_value;
#line 798 "ProbabilityModule.cs"
                                                float* csharp2cuda_temp_227 = &(value);
#line 793 "ProbabilityModule.cs"
                                                bool csharp2cuda_temp_228 = mathblocks_probability_ordered_entropy_value(a, csharp2cuda_temp_225, csharp2cuda_temp_226, ((opcode) == (13)), csharp2cuda_temp_227);
                                                if ((!(csharp2cuda_temp_228)))
#line 799 "ProbabilityModule.cs"
                                                {
#line 800 "ProbabilityModule.cs"
#line 800 "ProbabilityModule.cs"
                                                    int* csharp2cuda_temp_229 = &((output)->valid);
                                                    (*(csharp2cuda_temp_229) = 0);
#line 801 "ProbabilityModule.cs"
                                                    return;
                                                }
                                            }
                                            else
                                            {
#line 804 "ProbabilityModule.cs"
                                                if (((opcode) == (14)))
#line 805 "ProbabilityModule.cs"
                                                {
#line 806 "ProbabilityModule.cs"
#line 806 "ProbabilityModule.cs"
                                                    float* csharp2cuda_temp_230 = &(value);
#line 806 "ProbabilityModule.cs"
                                                    int csharp2cuda_temp_231 = (first)->count;
#line 806 "ProbabilityModule.cs"
                                                    float csharp2cuda_temp_232 = mathblocks_probability_entropy(a, csharp2cuda_temp_231);
                                                    (*(csharp2cuda_temp_230) = csharp2cuda_temp_232);
                                                }
                                                else
                                                {
#line 808 "ProbabilityModule.cs"
                                                    if (((opcode) == (15)))
#line 809 "ProbabilityModule.cs"
                                                    {
#line 810 "ProbabilityModule.cs"
                                                        {
#line 810 "ProbabilityModule.cs"
                                                            int index = 0;
                                                            while (true)
                                                            {
#line 810 "ProbabilityModule.cs"
                                                                int csharp2cuda_temp_234 = (first)->count;
                                                                if (!(((index) < (csharp2cuda_temp_234))))
                                                                    break;
#line 811 "ProbabilityModule.cs"
#line 811 "ProbabilityModule.cs"
                                                                float* csharp2cuda_temp_235 = &(value);
#line 811 "ProbabilityModule.cs"
                                                                float csharp2cuda_temp_236 = *(csharp2cuda_temp_235);
#line 811 "ProbabilityModule.cs"
                                                                float csharp2cuda_temp_237 = (a)[index];
#line 811 "ProbabilityModule.cs"
                                                                float csharp2cuda_temp_238 = (b)[index];
                                                                (*(csharp2cuda_temp_235) = __fadd_rn(csharp2cuda_temp_236, fabsf(__fsub_rn(csharp2cuda_temp_237, csharp2cuda_temp_238))));
#line 810 "ProbabilityModule.cs"
                                                                int* csharp2cuda_temp_233 = &(index);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_233));
                                                            }
                                                        }
#line 812 "ProbabilityModule.cs"
#line 812 "ProbabilityModule.cs"
                                                        float* csharp2cuda_temp_239 = &(value);
#line 812 "ProbabilityModule.cs"
                                                        float csharp2cuda_temp_240 = *(csharp2cuda_temp_239);
                                                        (*(csharp2cuda_temp_239) = __fdiv_rn(csharp2cuda_temp_240, 2.0f));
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
#line 814 "ProbabilityModule.cs"
#line 814 "ProbabilityModule.cs"
        float* csharp2cuda_temp_241 = &((output)->scalar_value);
        (*(csharp2cuda_temp_241) = value);
#line 815 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 815 "ProbabilityModule.cs"
#line 815 "ProbabilityModule.cs"
            int* csharp2cuda_temp_242 = &((output)->valid);
            (*(csharp2cuda_temp_242) = 0);
        }
#line 816 "ProbabilityModule.cs"
        return;
    }
#line 819 "ProbabilityModule.cs"
    if (((opcode) == (17)))
#line 820 "ProbabilityModule.cs"
    {
#line 821 "ProbabilityModule.cs"
        float parameter = (second)->scalar_value;
#line 822 "ProbabilityModule.cs"
#line 822 "ProbabilityModule.cs"
        int csharp2cuda_temp_243 = (first)->count;
#line 822 "ProbabilityModule.cs"
        bool csharp2cuda_temp_244;
#line 822 "ProbabilityModule.cs"
        if (!(((csharp2cuda_temp_243) <= (0))))
        {
#line 822 "ProbabilityModule.cs"
            csharp2cuda_temp_244 = ((parameter) < (0.0f));
        }
        else
        {
#line 822 "ProbabilityModule.cs"
            csharp2cuda_temp_244 = true;
        }
#line 822 "ProbabilityModule.cs"
        bool csharp2cuda_temp_245;
#line 822 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_244))
        {
#line 822 "ProbabilityModule.cs"
            csharp2cuda_temp_245 = ((parameter) > (1.0f));
        }
        else
        {
#line 822 "ProbabilityModule.cs"
            csharp2cuda_temp_245 = true;
        }
        if (csharp2cuda_temp_245)
#line 823 "ProbabilityModule.cs"
        {
#line 824 "ProbabilityModule.cs"
#line 824 "ProbabilityModule.cs"
            int* csharp2cuda_temp_246 = &((output)->valid);
            (*(csharp2cuda_temp_246) = 0);
#line 825 "ProbabilityModule.cs"
            return;
        }
#line 827 "ProbabilityModule.cs"
        int csharp2cuda_temp_247 = (first)->count;
#line 827 "ProbabilityModule.cs"
        int degree = csharp2cuda_i32_sub(csharp2cuda_temp_247, 1);
#line 828 "ProbabilityModule.cs"
        float value = 0.0f;
#line 829 "ProbabilityModule.cs"
        {
#line 829 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) <= (degree))))
                    break;
#line 830 "ProbabilityModule.cs"
#line 830 "ProbabilityModule.cs"
                float* csharp2cuda_temp_249 = &(value);
#line 830 "ProbabilityModule.cs"
                float csharp2cuda_temp_250 = *(csharp2cuda_temp_249);
#line 830 "ProbabilityModule.cs"
                float csharp2cuda_temp_251 = (a)[index];
                (*(csharp2cuda_temp_249) = __fadd_rn(csharp2cuda_temp_250, __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_251, mathblocks_probability_binomial(((long long)(degree)), index)), mathblocks_power(parameter, ((float)(index)))), mathblocks_power(__fsub_rn(1.0f, parameter), ((float)(csharp2cuda_i32_sub(degree, index)))))));
#line 829 "ProbabilityModule.cs"
                int* csharp2cuda_temp_248 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
            }
        }
#line 833 "ProbabilityModule.cs"
#line 833 "ProbabilityModule.cs"
        float* csharp2cuda_temp_252 = &((output)->scalar_value);
        (*(csharp2cuda_temp_252) = value);
#line 834 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 834 "ProbabilityModule.cs"
#line 834 "ProbabilityModule.cs"
            int* csharp2cuda_temp_253 = &((output)->valid);
            (*(csharp2cuda_temp_253) = 0);
        }
#line 835 "ProbabilityModule.cs"
        return;
    }
#line 838 "ProbabilityModule.cs"
    if (((opcode) == (18)))
#line 839 "ProbabilityModule.cs"
    {
#line 840 "ProbabilityModule.cs"
#line 840 "ProbabilityModule.cs"
        int csharp2cuda_temp_254 = (first)->count;
        if (((csharp2cuda_temp_254) != (4)))
#line 841 "ProbabilityModule.cs"
        {
#line 842 "ProbabilityModule.cs"
#line 842 "ProbabilityModule.cs"
            int* csharp2cuda_temp_255 = &((output)->valid);
            (*(csharp2cuda_temp_255) = 0);
#line 843 "ProbabilityModule.cs"
            return;
        }
#line 845 "ProbabilityModule.cs"
        float leading = (a)[3];
#line 846 "ProbabilityModule.cs"
        if (((leading) == (0.0f)))
#line 847 "ProbabilityModule.cs"
        {
#line 848 "ProbabilityModule.cs"
#line 848 "ProbabilityModule.cs"
            int* csharp2cuda_temp_256 = &((output)->valid);
            (*(csharp2cuda_temp_256) = 0);
#line 849 "ProbabilityModule.cs"
            return;
        }
#line 851 "ProbabilityModule.cs"
#line 851 "ProbabilityModule.cs"
        bool csharp2cuda_temp_257 = mathblocks_complex_shape(output, 3);
        if ((!(csharp2cuda_temp_257)))
        {
#line 852 "ProbabilityModule.cs"
            return;
        }
#line 853 "ProbabilityModule.cs"
        unsigned long long csharp2cuda_temp_258 = (output)->data_pointer;
#line 853 "ProbabilityModule.cs"
        MathBlockComplexValue* roots = ((MathBlockComplexValue*)(csharp2cuda_temp_258));
#line 854 "ProbabilityModule.cs"
        float constant = (a)[0];
#line 855 "ProbabilityModule.cs"
        float linear = (a)[1];
#line 856 "ProbabilityModule.cs"
        float quadratic = (a)[2];
#line 857 "ProbabilityModule.cs"
        float normalized_a = __fdiv_rn(quadratic, leading);
#line 858 "ProbabilityModule.cs"
        float normalized_b = __fdiv_rn(linear, leading);
#line 859 "ProbabilityModule.cs"
        float normalized_c = __fdiv_rn(constant, leading);
#line 860 "ProbabilityModule.cs"
        float csharp2cuda_temp_259 = __fdiv_rn(__fmul_rn(normalized_a, normalized_a), 3.0f);
#line 860 "ProbabilityModule.cs"
        float p = __fsub_rn(normalized_b, csharp2cuda_temp_259);
#line 861 "ProbabilityModule.cs"
        float csharp2cuda_temp_260 = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn(2.0f, normalized_a), normalized_a), normalized_a), 27.0f);
#line 862 "ProbabilityModule.cs"
        float csharp2cuda_temp_261 = __fdiv_rn(__fmul_rn(normalized_a, normalized_b), 3.0f);
#line 861 "ProbabilityModule.cs"
        float q = __fadd_rn(__fsub_rn(csharp2cuda_temp_260, csharp2cuda_temp_261), normalized_c);
#line 864 "ProbabilityModule.cs"
        float csharp2cuda_temp_262 = __fdiv_rn(__fmul_rn(q, q), 4.0f);
#line 864 "ProbabilityModule.cs"
        float csharp2cuda_temp_263 = __fdiv_rn(__fmul_rn(__fmul_rn(p, p), p), 27.0f);
#line 863 "ProbabilityModule.cs"
        MathBlockComplexValue square_root = mathblocks_complex_square_root(mathblocks_complex_make(__fadd_rn(csharp2cuda_temp_262, csharp2cuda_temp_263), 0.0f));
#line 866 "ProbabilityModule.cs"
        float csharp2cuda_temp_264 = __fdiv_rn((-(q)), 2.0f);
#line 865 "ProbabilityModule.cs"
        MathBlockComplexValue u = mathblocks_probability_complex_cube_root(mathblocks_complex_add(mathblocks_complex_make(csharp2cuda_temp_264, 0.0f), square_root));
#line 867 "ProbabilityModule.cs"
        float csharp2cuda_temp_265 = (u).real;
#line 867 "ProbabilityModule.cs"
        bool csharp2cuda_temp_266;
#line 867 "ProbabilityModule.cs"
        if (((csharp2cuda_temp_265) == (0.0f)))
        {
#line 867 "ProbabilityModule.cs"
            float csharp2cuda_temp_267 = (u).imaginary;
#line 867 "ProbabilityModule.cs"
            csharp2cuda_temp_266 = ((csharp2cuda_temp_267) == (0.0f));
        }
        else
        {
#line 867 "ProbabilityModule.cs"
            csharp2cuda_temp_266 = false;
        }
#line 867 "ProbabilityModule.cs"
        MathBlockComplexValue csharp2cuda_temp_268;
#line 867 "ProbabilityModule.cs"
        if (csharp2cuda_temp_266)
        {
#line 869 "ProbabilityModule.cs"
            float csharp2cuda_temp_269 = __fdiv_rn((-(q)), 2.0f);
#line 867 "ProbabilityModule.cs"
            csharp2cuda_temp_268 = mathblocks_probability_complex_cube_root(mathblocks_complex_subtract(mathblocks_complex_make(csharp2cuda_temp_269, 0.0f), square_root));
        }
        else
        {
#line 867 "ProbabilityModule.cs"
            csharp2cuda_temp_268 = mathblocks_complex_divide(mathblocks_complex_make((-(p)), 0.0f), mathblocks_complex_multiply(mathblocks_complex_make(3.0f, 0.0f), u));
        }
#line 867 "ProbabilityModule.cs"
        MathBlockComplexValue v = csharp2cuda_temp_268;
#line 875 "ProbabilityModule.cs"
        float csharp2cuda_temp_270 = __fdiv_rn(mathblocks_square_root(3.0f), 2.0f);
#line 873 "ProbabilityModule.cs"
        MathBlockComplexValue omega = mathblocks_complex_make((-(0.5f)), csharp2cuda_temp_270);
#line 876 "ProbabilityModule.cs"
#line 876 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_271 = &((roots)[0]);
#line 878 "ProbabilityModule.cs"
        float csharp2cuda_temp_272 = __fdiv_rn(normalized_a, 3.0f);
        (*(csharp2cuda_temp_271) = mathblocks_complex_subtract(mathblocks_complex_add(u, v), mathblocks_complex_make(csharp2cuda_temp_272, 0.0f)));
#line 879 "ProbabilityModule.cs"
#line 879 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_273 = &((roots)[1]);
#line 883 "ProbabilityModule.cs"
        float csharp2cuda_temp_274 = __fdiv_rn(normalized_a, 3.0f);
        (*(csharp2cuda_temp_273) = mathblocks_complex_subtract(mathblocks_complex_add(mathblocks_complex_multiply(omega, u), mathblocks_complex_multiply(mathblocks_complex_conjugate(omega), v)), mathblocks_complex_make(csharp2cuda_temp_274, 0.0f)));
#line 884 "ProbabilityModule.cs"
#line 884 "ProbabilityModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_275 = &((roots)[2]);
#line 888 "ProbabilityModule.cs"
        float csharp2cuda_temp_276 = __fdiv_rn(normalized_a, 3.0f);
        (*(csharp2cuda_temp_275) = mathblocks_complex_subtract(mathblocks_complex_add(mathblocks_complex_multiply(mathblocks_complex_conjugate(omega), u), mathblocks_complex_multiply(omega, v)), mathblocks_complex_make(csharp2cuda_temp_276, 0.0f)));
#line 889 "ProbabilityModule.cs"
        {
#line 889 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (3))))
                    break;
#line 890 "ProbabilityModule.cs"
#line 890 "ProbabilityModule.cs"
                MathBlockComplexValue csharp2cuda_temp_278 = (roots)[index];
                if ((!(mathblocks_complex_finite(csharp2cuda_temp_278))))
                {
#line 890 "ProbabilityModule.cs"
#line 890 "ProbabilityModule.cs"
                    int* csharp2cuda_temp_279 = &((output)->valid);
                    (*(csharp2cuda_temp_279) = 0);
                }
#line 889 "ProbabilityModule.cs"
                int* csharp2cuda_temp_277 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_277));
            }
        }
#line 891 "ProbabilityModule.cs"
        return;
    }
#line 894 "ProbabilityModule.cs"
    if (((opcode) == (20)))
#line 895 "ProbabilityModule.cs"
    {
#line 896 "ProbabilityModule.cs"
        int order = 0;
#line 897 "ProbabilityModule.cs"
#line 897 "ProbabilityModule.cs"
        float csharp2cuda_temp_280 = (second)->scalar_value;
#line 897 "ProbabilityModule.cs"
        int* csharp2cuda_temp_281 = &(order);
#line 897 "ProbabilityModule.cs"
        bool csharp2cuda_temp_282 = mathblocks_probability_integer(csharp2cuda_temp_280, csharp2cuda_temp_281);
#line 897 "ProbabilityModule.cs"
        bool csharp2cuda_temp_283;
#line 897 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_282))))
        {
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_283 = ((order) < (0));
        }
        else
        {
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_283 = true;
        }
#line 897 "ProbabilityModule.cs"
        bool csharp2cuda_temp_284;
#line 897 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_283))
        {
#line 898 "ProbabilityModule.cs"
            int csharp2cuda_temp_285 = (first)->count;
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_284 = ((order) > (csharp2cuda_temp_285));
        }
        else
        {
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_284 = true;
        }
#line 897 "ProbabilityModule.cs"
        bool csharp2cuda_temp_286;
#line 897 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_284))
        {
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_286 = ((((void*)(scratch))) == (((void*)(nullptr))));
        }
        else
        {
#line 897 "ProbabilityModule.cs"
            csharp2cuda_temp_286 = true;
        }
        if (csharp2cuda_temp_286)
#line 899 "ProbabilityModule.cs"
        {
#line 900 "ProbabilityModule.cs"
#line 900 "ProbabilityModule.cs"
            int* csharp2cuda_temp_287 = &((output)->valid);
            (*(csharp2cuda_temp_287) = 0);
#line 901 "ProbabilityModule.cs"
            return;
        }
#line 903 "ProbabilityModule.cs"
        {
#line 903 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) <= (order))))
                    break;
#line 903 "ProbabilityModule.cs"
#line 903 "ProbabilityModule.cs"
                float* csharp2cuda_temp_289 = &((scratch)[index]);
                (*(csharp2cuda_temp_289) = 0.0f);
#line 903 "ProbabilityModule.cs"
                int* csharp2cuda_temp_288 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_288));
            }
        }
#line 904 "ProbabilityModule.cs"
#line 904 "ProbabilityModule.cs"
        float* csharp2cuda_temp_290 = &((scratch)[0]);
        (*(csharp2cuda_temp_290) = 1.0f);
#line 905 "ProbabilityModule.cs"
        {
#line 905 "ProbabilityModule.cs"
            int value_index = 0;
            while (true)
            {
#line 905 "ProbabilityModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
                if (!(((value_index) < (csharp2cuda_temp_292))))
                    break;
#line 906 "ProbabilityModule.cs"
                {
#line 907 "ProbabilityModule.cs"
                    int csharp2cuda_temp_293;
#line 907 "ProbabilityModule.cs"
                    if (((order) < (csharp2cuda_i32_add(value_index, 1))))
                    {
#line 907 "ProbabilityModule.cs"
                        csharp2cuda_temp_293 = order;
                    }
                    else
                    {
#line 907 "ProbabilityModule.cs"
                        csharp2cuda_temp_293 = csharp2cuda_i32_add(value_index, 1);
                    }
#line 907 "ProbabilityModule.cs"
                    int maximum = csharp2cuda_temp_293;
#line 908 "ProbabilityModule.cs"
                    {
#line 908 "ProbabilityModule.cs"
                        int degree = maximum;
                        while (true)
                        {
                            if (!(((degree) >= (1))))
                                break;
#line 909 "ProbabilityModule.cs"
#line 909 "ProbabilityModule.cs"
                            float* csharp2cuda_temp_295 = &((scratch)[degree]);
#line 909 "ProbabilityModule.cs"
                            float csharp2cuda_temp_296 = *(csharp2cuda_temp_295);
#line 909 "ProbabilityModule.cs"
                            float csharp2cuda_temp_297 = (a)[value_index];
#line 909 "ProbabilityModule.cs"
                            float csharp2cuda_temp_298 = (scratch)[csharp2cuda_i32_sub(degree, 1)];
                            (*(csharp2cuda_temp_295) = __fadd_rn(csharp2cuda_temp_296, __fmul_rn(csharp2cuda_temp_297, csharp2cuda_temp_298)));
#line 908 "ProbabilityModule.cs"
                            int* csharp2cuda_temp_294 = &(degree);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_294));
                        }
                    }
                }
#line 905 "ProbabilityModule.cs"
                int* csharp2cuda_temp_291 = &(value_index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_291));
            }
        }
#line 911 "ProbabilityModule.cs"
#line 911 "ProbabilityModule.cs"
        float* csharp2cuda_temp_299 = &((output)->scalar_value);
#line 911 "ProbabilityModule.cs"
        float csharp2cuda_temp_300 = (scratch)[order];
        (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
#line 912 "ProbabilityModule.cs"
#line 912 "ProbabilityModule.cs"
        float csharp2cuda_temp_301 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_301))))
        {
#line 912 "ProbabilityModule.cs"
#line 912 "ProbabilityModule.cs"
            int* csharp2cuda_temp_302 = &((output)->valid);
            (*(csharp2cuda_temp_302) = 0);
        }
#line 913 "ProbabilityModule.cs"
        return;
    }
#line 916 "ProbabilityModule.cs"
    if (((opcode) == (21)))
#line 917 "ProbabilityModule.cs"
    {
#line 918 "ProbabilityModule.cs"
        float value = 0.0f;
#line 919 "ProbabilityModule.cs"
        {
#line 919 "ProbabilityModule.cs"
            int csharp2cuda_temp_303 = (first)->count;
#line 919 "ProbabilityModule.cs"
            int index = csharp2cuda_i32_sub(csharp2cuda_temp_303, 1);
            while (true)
            {
                if (!(((index) >= (0))))
                    break;
#line 920 "ProbabilityModule.cs"
#line 920 "ProbabilityModule.cs"
                float* csharp2cuda_temp_305 = &(value);
#line 920 "ProbabilityModule.cs"
                float csharp2cuda_temp_306 = (second)->scalar_value;
#line 920 "ProbabilityModule.cs"
                float csharp2cuda_temp_307 = (a)[index];
                (*(csharp2cuda_temp_305) = __fadd_rn(__fmul_rn(value, csharp2cuda_temp_306), csharp2cuda_temp_307));
#line 919 "ProbabilityModule.cs"
                int* csharp2cuda_temp_304 = &(index);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_304));
            }
        }
#line 921 "ProbabilityModule.cs"
#line 921 "ProbabilityModule.cs"
        float* csharp2cuda_temp_308 = &((output)->scalar_value);
        (*(csharp2cuda_temp_308) = value);
#line 922 "ProbabilityModule.cs"
        if ((!(isfinite(value))))
        {
#line 922 "ProbabilityModule.cs"
#line 922 "ProbabilityModule.cs"
            int* csharp2cuda_temp_309 = &((output)->valid);
            (*(csharp2cuda_temp_309) = 0);
        }
#line 923 "ProbabilityModule.cs"
        return;
    }
#line 926 "ProbabilityModule.cs"
    if (((opcode) == (22)))
#line 927 "ProbabilityModule.cs"
    {
#line 928 "ProbabilityModule.cs"
#line 928 "ProbabilityModule.cs"
        int csharp2cuda_temp_310 = (first)->count;
        if (((csharp2cuda_temp_310) <= (0)))
#line 929 "ProbabilityModule.cs"
        {
#line 930 "ProbabilityModule.cs"
#line 930 "ProbabilityModule.cs"
            int* csharp2cuda_temp_311 = &((output)->valid);
            (*(csharp2cuda_temp_311) = 0);
#line 931 "ProbabilityModule.cs"
            return;
        }
#line 933 "ProbabilityModule.cs"
        float maximum = (a)[0];
#line 934 "ProbabilityModule.cs"
        {
#line 934 "ProbabilityModule.cs"
            int index = 1;
            while (true)
            {
#line 934 "ProbabilityModule.cs"
                int csharp2cuda_temp_313 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_313))))
                    break;
#line 935 "ProbabilityModule.cs"
#line 935 "ProbabilityModule.cs"
                float* csharp2cuda_temp_314 = &(maximum);
#line 935 "ProbabilityModule.cs"
                float csharp2cuda_temp_315 = (a)[index];
                (*(csharp2cuda_temp_314) = mathblocks_maximum(maximum, csharp2cuda_temp_315));
#line 934 "ProbabilityModule.cs"
                int* csharp2cuda_temp_312 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_312));
            }
        }
#line 936 "ProbabilityModule.cs"
        float sum = 0.0f;
#line 937 "ProbabilityModule.cs"
        {
#line 937 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
#line 937 "ProbabilityModule.cs"
                int csharp2cuda_temp_317 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_317))))
                    break;
#line 938 "ProbabilityModule.cs"
#line 938 "ProbabilityModule.cs"
                float* csharp2cuda_temp_318 = &(sum);
#line 938 "ProbabilityModule.cs"
                float csharp2cuda_temp_319 = *(csharp2cuda_temp_318);
#line 938 "ProbabilityModule.cs"
                float csharp2cuda_temp_320 = (a)[index];
                (*(csharp2cuda_temp_318) = __fadd_rn(csharp2cuda_temp_319, mathblocks_exponential(__fsub_rn(csharp2cuda_temp_320, maximum))));
#line 937 "ProbabilityModule.cs"
                int* csharp2cuda_temp_316 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_316));
            }
        }
#line 939 "ProbabilityModule.cs"
#line 939 "ProbabilityModule.cs"
        float* csharp2cuda_temp_321 = &((output)->scalar_value);
        (*(csharp2cuda_temp_321) = __fadd_rn(maximum, mathblocks_natural_logarithm(sum)));
#line 940 "ProbabilityModule.cs"
#line 940 "ProbabilityModule.cs"
        float csharp2cuda_temp_322 = (output)->scalar_value;
        if ((!(isfinite(csharp2cuda_temp_322))))
        {
#line 940 "ProbabilityModule.cs"
#line 940 "ProbabilityModule.cs"
            int* csharp2cuda_temp_323 = &((output)->valid);
            (*(csharp2cuda_temp_323) = 0);
        }
#line 941 "ProbabilityModule.cs"
        return;
    }
#line 944 "ProbabilityModule.cs"
#line 944 "ProbabilityModule.cs"
    int* csharp2cuda_temp_324 = &((output)->valid);
    (*(csharp2cuda_temp_324) = 0);
}

#line 199 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_distribution(const float* values, int count)
#line 201 "ProbabilityModule.cs"
{
#line 202 "ProbabilityModule.cs"
    if (((count) <= (0)))
    {
#line 203 "ProbabilityModule.cs"
        return false;
    }
#line 204 "ProbabilityModule.cs"
    {
#line 204 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 205 "ProbabilityModule.cs"
#line 205 "ProbabilityModule.cs"
            float csharp2cuda_temp_1 = (values)[index];
            if (((csharp2cuda_temp_1) < (0.0f)))
            {
#line 205 "ProbabilityModule.cs"
                return false;
            }
#line 204 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 206 "ProbabilityModule.cs"
    return ((fabsf(__fsub_rn(mathblocks_compensated_sum(values, count), 1.0f))) <= (1E-05f));
}

#line 209 "ProbabilityModule.cs"
__device__ float mathblocks_probability_entropy(const float* values, int count)
#line 211 "ProbabilityModule.cs"
{
#line 212 "ProbabilityModule.cs"
    float entropy = 0.0f;
#line 213 "ProbabilityModule.cs"
    {
#line 213 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 214 "ProbabilityModule.cs"
#line 214 "ProbabilityModule.cs"
            float csharp2cuda_temp_1 = (values)[index];
            if (((csharp2cuda_temp_1) > (0.0f)))
            {
#line 215 "ProbabilityModule.cs"
#line 215 "ProbabilityModule.cs"
                float* csharp2cuda_temp_2 = &(entropy);
#line 215 "ProbabilityModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 215 "ProbabilityModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
#line 215 "ProbabilityModule.cs"
                float csharp2cuda_temp_5 = (values)[index];
                (*(csharp2cuda_temp_2) = __fsub_rn(csharp2cuda_temp_3, __fmul_rn(csharp2cuda_temp_4, mathblocks_natural_logarithm(csharp2cuda_temp_5))));
            }
#line 213 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 216 "ProbabilityModule.cs"
    return entropy;
}

#line 320 "ProbabilityModule.cs"
__device__ float mathblocks_probability_incomplete_beta(
    float x,
    float left,
    float right,
    bool* converged)
#line 326 "ProbabilityModule.cs"
{
#line 327 "ProbabilityModule.cs"
#line 327 "ProbabilityModule.cs"
    bool* csharp2cuda_temp_0 = converged;
    (*(csharp2cuda_temp_0) = true);
#line 328 "ProbabilityModule.cs"
    if (((x) == (0.0f)))
    {
#line 328 "ProbabilityModule.cs"
        return 0.0f;
    }
#line 329 "ProbabilityModule.cs"
    if (((x) == (1.0f)))
    {
#line 329 "ProbabilityModule.cs"
        return 1.0f;
    }
#line 330 "ProbabilityModule.cs"
    float front = mathblocks_exponential(__fadd_rn(__fadd_rn(__fsub_rn(__fsub_rn(mathblocks_probability_log_gamma(__fadd_rn(left, right)), mathblocks_probability_log_gamma(left)), mathblocks_probability_log_gamma(right)), __fmul_rn(left, mathblocks_natural_logarithm(x))), __fmul_rn(right, mathblocks_log_one_plus((-(x))))));
#line 336 "ProbabilityModule.cs"
#line 336 "ProbabilityModule.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(__fadd_rn(left, 1.0f), __fadd_rn(__fadd_rn(left, right), 2.0f));
#line 336 "ProbabilityModule.cs"
    float csharp2cuda_temp_2;
#line 336 "ProbabilityModule.cs"
    if (((x) < (csharp2cuda_temp_1)))
    {
#line 337 "ProbabilityModule.cs"
        float csharp2cuda_temp_3 = mathblocks_probability_beta_fraction(x, left, right, converged);
#line 336 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = __fdiv_rn(__fmul_rn(front, csharp2cuda_temp_3), left);
    }
    else
    {
#line 338 "ProbabilityModule.cs"
        float csharp2cuda_temp_4 = mathblocks_probability_beta_fraction(__fsub_rn(1.0f, x), right, left, converged);
#line 338 "ProbabilityModule.cs"
        float csharp2cuda_temp_5 = __fdiv_rn(__fmul_rn(front, csharp2cuda_temp_4), right);
#line 336 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = __fsub_rn(1.0f, csharp2cuda_temp_5);
    }
    return csharp2cuda_temp_2;
}

#line 125 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_integer(float value, int* result)
#line 127 "ProbabilityModule.cs"
{
#line 128 "ProbabilityModule.cs"
#line 128 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 128 "ProbabilityModule.cs"
    if (!(((value) < ((-(2.1474836E+09f))))))
    {
#line 128 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 128 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 128 "ProbabilityModule.cs"
    bool csharp2cuda_temp_1;
#line 128 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 128 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = ((value) != (truncf(value)));
    }
    else
    {
#line 128 "ProbabilityModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 129 "ProbabilityModule.cs"
        return false;
    }
#line 130 "ProbabilityModule.cs"
#line 130 "ProbabilityModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 131 "ProbabilityModule.cs"
    return true;
}

#line 219 "ProbabilityModule.cs"
__device__ float mathblocks_probability_kl(
    const float* probabilities,
    const float* reference,
    int count)
#line 224 "ProbabilityModule.cs"
{
#line 225 "ProbabilityModule.cs"
    float result = 0.0f;
#line 226 "ProbabilityModule.cs"
    {
#line 226 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 227 "ProbabilityModule.cs"
#line 227 "ProbabilityModule.cs"
            float csharp2cuda_temp_1 = (probabilities)[index];
            if (((csharp2cuda_temp_1) > (0.0f)))
            {
#line 228 "ProbabilityModule.cs"
#line 228 "ProbabilityModule.cs"
                float* csharp2cuda_temp_2 = &(result);
#line 228 "ProbabilityModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 228 "ProbabilityModule.cs"
                float csharp2cuda_temp_4 = (probabilities)[index];
#line 229 "ProbabilityModule.cs"
                float csharp2cuda_temp_5 = (probabilities)[index];
#line 229 "ProbabilityModule.cs"
                float csharp2cuda_temp_6 = (reference)[index];
#line 229 "ProbabilityModule.cs"
                float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_5, csharp2cuda_temp_6);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(csharp2cuda_temp_4, mathblocks_natural_logarithm(csharp2cuda_temp_7))));
            }
#line 226 "ProbabilityModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 230 "ProbabilityModule.cs"
    return result;
}

#line 260 "ProbabilityModule.cs"
__device__ float mathblocks_probability_log_gamma(float value)
#line 262 "ProbabilityModule.cs"
{
#line 264 "ProbabilityModule.cs"
#line 264 "ProbabilityModule.cs"
    bool csharp2cuda_temp_0;
#line 264 "ProbabilityModule.cs"
    if (((value) <= (0.0f)))
    {
#line 264 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = ((value) == (floorf(value)));
    }
    else
    {
#line 264 "ProbabilityModule.cs"
        csharp2cuda_temp_0 = false;
    }
    if (csharp2cuda_temp_0)
    {
#line 265 "ProbabilityModule.cs"
        return __int_as_float(2143289344);
    }
#line 266 "ProbabilityModule.cs"
    if (((value) < (0.5f)))
#line 267 "ProbabilityModule.cs"
    {
#line 268 "ProbabilityModule.cs"
        return __fsub_rn(__fsub_rn(mathblocks_natural_logarithm(3.1415927f), mathblocks_natural_logarithm(fabsf(mathblocks_sine(__fmul_rn(3.1415927f, value))))), mathblocks_probability_log_gamma_core(__fsub_rn(1.0f, value)));
    }
#line 273 "ProbabilityModule.cs"
    return mathblocks_probability_log_gamma_core(value);
}

#line 233 "ProbabilityModule.cs"
__device__ float mathblocks_probability_log_gamma_core(float value)
#line 235 "ProbabilityModule.cs"
{
#line 236 "ProbabilityModule.cs"
    const float csharp2cuda_temp_0_storage[8] = { 676.5204f, -1259.1392f, 771.3234f, -176.61504f, 12.507343f, -0.1385711f, 9.984369E-06f, 1.5056327E-07f };
    csharp2cuda_readonly_array_view<float> coefficients(csharp2cuda_temp_0_storage, 8, false);
#line 247 "ProbabilityModule.cs"
#line 247 "ProbabilityModule.cs"
    float* csharp2cuda_temp_1 = &(value);
#line 247 "ProbabilityModule.cs"
    float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
    (*(csharp2cuda_temp_1) = __fsub_rn(csharp2cuda_temp_2, 1.0f));
#line 248 "ProbabilityModule.cs"
    float sum = 1.0f;
#line 249 "ProbabilityModule.cs"
    {
#line 249 "ProbabilityModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (8))))
                break;
#line 250 "ProbabilityModule.cs"
#line 250 "ProbabilityModule.cs"
            float* csharp2cuda_temp_4 = &(sum);
#line 250 "ProbabilityModule.cs"
            float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 250 "ProbabilityModule.cs"
            float csharp2cuda_temp_6 = (coefficients)[index];
#line 250 "ProbabilityModule.cs"
            float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, __fadd_rn(__fadd_rn(value, ((float)(index))), 1.0f));
            (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_7));
#line 249 "ProbabilityModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 252 "ProbabilityModule.cs"
    float shifted = __fadd_rn(value, 8.0f);
#line 253 "ProbabilityModule.cs"
    float t = __fsub_rn(shifted, 0.5f);
#line 254 "ProbabilityModule.cs"
    return __fadd_rn(__fsub_rn(__fadd_rn(__fmul_rn(0.5f, mathblocks_natural_logarithm(__fmul_rn(2.0f, 3.1415927f))), __fmul_rn(__fadd_rn(value, 0.5f), mathblocks_natural_logarithm(t))), t), mathblocks_natural_logarithm(sum));
}

#line 354 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_ordered_entropy_value(
    const float* values,
    int count,
    float order,
    bool renyi,
    float* value)
#line 361 "ProbabilityModule.cs"
{
#line 362 "ProbabilityModule.cs"
    if (((order) <= (0.0f)))
    {
#line 363 "ProbabilityModule.cs"
        return false;
    }
#line 364 "ProbabilityModule.cs"
    if (((order) == (1.0f)))
#line 365 "ProbabilityModule.cs"
    {
#line 366 "ProbabilityModule.cs"
#line 366 "ProbabilityModule.cs"
        float* csharp2cuda_temp_0 = value;
#line 366 "ProbabilityModule.cs"
        float csharp2cuda_temp_1 = mathblocks_probability_entropy(values, count);
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    }
    else
#line 369 "ProbabilityModule.cs"
    {
#line 370 "ProbabilityModule.cs"
        float sum = 0.0f;
#line 371 "ProbabilityModule.cs"
        {
#line 371 "ProbabilityModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 372 "ProbabilityModule.cs"
#line 372 "ProbabilityModule.cs"
                float* csharp2cuda_temp_3 = &(sum);
#line 372 "ProbabilityModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 372 "ProbabilityModule.cs"
                float csharp2cuda_temp_5 = (values)[index];
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, mathblocks_power(csharp2cuda_temp_5, order)));
#line 371 "ProbabilityModule.cs"
                int* csharp2cuda_temp_2 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
            }
        }
#line 373 "ProbabilityModule.cs"
#line 373 "ProbabilityModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 373 "ProbabilityModule.cs"
        float csharp2cuda_temp_7;
#line 373 "ProbabilityModule.cs"
        if (renyi)
        {
#line 373 "ProbabilityModule.cs"
            csharp2cuda_temp_7 = __fdiv_rn(mathblocks_natural_logarithm(sum), __fsub_rn(1.0f, order));
        }
        else
        {
#line 373 "ProbabilityModule.cs"
            csharp2cuda_temp_7 = __fdiv_rn(__fsub_rn(1.0f, sum), __fsub_rn(order, 1.0f));
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 377 "ProbabilityModule.cs"
    return true;
}

#line 384 "ProbabilityModule.cs"
__device__ bool mathblocks_probability_scalar_value(int opcode, float a, float b, float c, float* value, bool* converged)
#line 386 "ProbabilityModule.cs"
{
#line 387 "ProbabilityModule.cs"
#line 387 "ProbabilityModule.cs"
    float* csharp2cuda_temp_0 = value;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 388 "ProbabilityModule.cs"
#line 388 "ProbabilityModule.cs"
    bool* csharp2cuda_temp_1 = converged;
    (*(csharp2cuda_temp_1) = true);
#line 389 "ProbabilityModule.cs"
#line 389 "ProbabilityModule.cs"
    bool csharp2cuda_temp_2;
#line 389 "ProbabilityModule.cs"
    if (!(((opcode) == (0))))
    {
#line 389 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = ((opcode) == (1));
    }
    else
    {
#line 389 "ProbabilityModule.cs"
        csharp2cuda_temp_2 = true;
    }
#line 389 "ProbabilityModule.cs"
    bool csharp2cuda_temp_3;
#line 389 "ProbabilityModule.cs"
    if (!(csharp2cuda_temp_2))
    {
#line 389 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = ((opcode) == (2));
    }
    else
    {
#line 389 "ProbabilityModule.cs"
        csharp2cuda_temp_3 = true;
    }
    if (csharp2cuda_temp_3)
#line 390 "ProbabilityModule.cs"
    {
#line 391 "ProbabilityModule.cs"
        int first_integer = 0;
#line 392 "ProbabilityModule.cs"
        int second_integer = 0;
#line 393 "ProbabilityModule.cs"
#line 393 "ProbabilityModule.cs"
        int* csharp2cuda_temp_4 = &(first_integer);
#line 393 "ProbabilityModule.cs"
        bool csharp2cuda_temp_5 = mathblocks_probability_integer(a, csharp2cuda_temp_4);
#line 393 "ProbabilityModule.cs"
        bool csharp2cuda_temp_6;
#line 393 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_5))))
        {
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_6 = ((first_integer) < (0));
        }
        else
        {
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_6 = true;
        }
#line 393 "ProbabilityModule.cs"
        bool csharp2cuda_temp_7;
#line 393 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_6))
        {
#line 394 "ProbabilityModule.cs"
            bool csharp2cuda_temp_8;
#line 394 "ProbabilityModule.cs"
            if (((opcode) != (2)))
            {
#line 394 "ProbabilityModule.cs"
                int* csharp2cuda_temp_9 = &(second_integer);
#line 394 "ProbabilityModule.cs"
                bool csharp2cuda_temp_10 = mathblocks_probability_integer(b, csharp2cuda_temp_9);
#line 394 "ProbabilityModule.cs"
                csharp2cuda_temp_8 = (!(csharp2cuda_temp_10));
            }
            else
            {
#line 394 "ProbabilityModule.cs"
                csharp2cuda_temp_8 = false;
            }
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_7 = csharp2cuda_temp_8;
        }
        else
        {
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_7 = true;
        }
#line 393 "ProbabilityModule.cs"
        bool csharp2cuda_temp_11;
#line 393 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_7))
        {
#line 395 "ProbabilityModule.cs"
            bool csharp2cuda_temp_12;
#line 395 "ProbabilityModule.cs"
            if (((opcode) == (2)))
            {
#line 395 "ProbabilityModule.cs"
                csharp2cuda_temp_12 = ((first_integer) > (170));
            }
            else
            {
#line 395 "ProbabilityModule.cs"
                csharp2cuda_temp_12 = false;
            }
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_11 = csharp2cuda_temp_12;
        }
        else
        {
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_11 = true;
        }
#line 393 "ProbabilityModule.cs"
        bool csharp2cuda_temp_13;
#line 393 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_11))
        {
#line 396 "ProbabilityModule.cs"
            bool csharp2cuda_temp_14;
#line 396 "ProbabilityModule.cs"
            if (((opcode) == (0)))
            {
#line 396 "ProbabilityModule.cs"
                bool csharp2cuda_temp_15;
#line 396 "ProbabilityModule.cs"
                if (!(((first_integer) <= (second_integer))))
                {
#line 396 "ProbabilityModule.cs"
                    csharp2cuda_temp_15 = ((second_integer) < (0));
                }
                else
                {
#line 396 "ProbabilityModule.cs"
                    csharp2cuda_temp_15 = true;
                }
#line 396 "ProbabilityModule.cs"
                csharp2cuda_temp_14 = csharp2cuda_temp_15;
            }
            else
            {
#line 396 "ProbabilityModule.cs"
                csharp2cuda_temp_14 = false;
            }
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_13 = csharp2cuda_temp_14;
        }
        else
        {
#line 393 "ProbabilityModule.cs"
            csharp2cuda_temp_13 = true;
        }
        if (csharp2cuda_temp_13)
#line 397 "ProbabilityModule.cs"
        {
#line 398 "ProbabilityModule.cs"
            return false;
        }
#line 400 "ProbabilityModule.cs"
        if (((opcode) == (0)))
#line 401 "ProbabilityModule.cs"
        {
#line 402 "ProbabilityModule.cs"
            long long total = csharp2cuda_i64_add(((long long)(first_integer)), ((long long)(second_integer)));
#line 403 "ProbabilityModule.cs"
#line 403 "ProbabilityModule.cs"
            float* csharp2cuda_temp_16 = value;
#line 403 "ProbabilityModule.cs"
            float csharp2cuda_temp_17 = __fdiv_rn(((float)(csharp2cuda_i32_sub(first_integer, second_integer))), ((float)(total)));
#line 405 "ProbabilityModule.cs"
            float csharp2cuda_temp_18 = mathblocks_probability_binomial_memo(total, second_integer);
            (*(csharp2cuda_temp_16) = __fmul_rn(csharp2cuda_temp_17, csharp2cuda_temp_18));
        }
        else
        {
#line 407 "ProbabilityModule.cs"
            if (((opcode) == (1)))
#line 408 "ProbabilityModule.cs"
            {
#line 409 "ProbabilityModule.cs"
#line 409 "ProbabilityModule.cs"
                float* csharp2cuda_temp_19 = value;
#line 409 "ProbabilityModule.cs"
                float csharp2cuda_temp_20 = mathblocks_probability_binomial_memo(((long long)(first_integer)), second_integer);
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
            }
            else
#line 412 "ProbabilityModule.cs"
            {
#line 413 "ProbabilityModule.cs"
                float factorial = 1.0f;
#line 414 "ProbabilityModule.cs"
                {
#line 414 "ProbabilityModule.cs"
                    int index = 2;
                    while (true)
                    {
                        if (!(((index) <= (first_integer))))
                            break;
#line 414 "ProbabilityModule.cs"
#line 414 "ProbabilityModule.cs"
                        float* csharp2cuda_temp_22 = &(factorial);
#line 414 "ProbabilityModule.cs"
                        float csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
                        (*(csharp2cuda_temp_22) = __fmul_rn(csharp2cuda_temp_23, ((float)(index))));
#line 414 "ProbabilityModule.cs"
                        int* csharp2cuda_temp_21 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
                    }
                }
#line 415 "ProbabilityModule.cs"
#line 415 "ProbabilityModule.cs"
                float* csharp2cuda_temp_24 = value;
                (*(csharp2cuda_temp_24) = factorial);
            }
        }
#line 417 "ProbabilityModule.cs"
#line 417 "ProbabilityModule.cs"
        float csharp2cuda_temp_25 = *(value);
        return isfinite(csharp2cuda_temp_25);
    }
#line 420 "ProbabilityModule.cs"
    if (((opcode) == (23)))
#line 421 "ProbabilityModule.cs"
    {
#line 422 "ProbabilityModule.cs"
#line 422 "ProbabilityModule.cs"
        float* csharp2cuda_temp_26 = value;
#line 422 "ProbabilityModule.cs"
        float csharp2cuda_temp_27 = __fdiv_rn(a, mathblocks_square_root(2.0f));
        (*(csharp2cuda_temp_26) = __fmul_rn(0.5f, __fadd_rn(1.0f, mathblocks_error_function(csharp2cuda_temp_27))));
#line 423 "ProbabilityModule.cs"
#line 423 "ProbabilityModule.cs"
        float csharp2cuda_temp_28 = *(value);
        return isfinite(csharp2cuda_temp_28);
    }
#line 426 "ProbabilityModule.cs"
#line 426 "ProbabilityModule.cs"
    bool csharp2cuda_temp_29;
#line 426 "ProbabilityModule.cs"
    if (!(((opcode) == (25))))
    {
#line 426 "ProbabilityModule.cs"
        csharp2cuda_temp_29 = ((opcode) == (26));
    }
    else
    {
#line 426 "ProbabilityModule.cs"
        csharp2cuda_temp_29 = true;
    }
    if (csharp2cuda_temp_29)
#line 427 "ProbabilityModule.cs"
    {
#line 428 "ProbabilityModule.cs"
        int count = 0;
#line 429 "ProbabilityModule.cs"
        float rate = a;
#line 430 "ProbabilityModule.cs"
#line 430 "ProbabilityModule.cs"
        int* csharp2cuda_temp_30 = &(count);
#line 430 "ProbabilityModule.cs"
        bool csharp2cuda_temp_31 = mathblocks_probability_integer(b, csharp2cuda_temp_30);
#line 430 "ProbabilityModule.cs"
        bool csharp2cuda_temp_32;
#line 430 "ProbabilityModule.cs"
        if (!((!(csharp2cuda_temp_31))))
        {
#line 430 "ProbabilityModule.cs"
            csharp2cuda_temp_32 = ((count) < (0));
        }
        else
        {
#line 430 "ProbabilityModule.cs"
            csharp2cuda_temp_32 = true;
        }
#line 430 "ProbabilityModule.cs"
        bool csharp2cuda_temp_33;
#line 430 "ProbabilityModule.cs"
        if (!(csharp2cuda_temp_32))
        {
#line 430 "ProbabilityModule.cs"
            csharp2cuda_temp_33 = ((rate) < (0.0f));
        }
        else
        {
#line 430 "ProbabilityModule.cs"
            csharp2cuda_temp_33 = true;
        }
        if (csharp2cuda_temp_33)
        {
#line 431 "ProbabilityModule.cs"
            return false;
        }
#line 432 "ProbabilityModule.cs"
        float sum = 0.0f;
#line 433 "ProbabilityModule.cs"
#line 433 "ProbabilityModule.cs"
        bool csharp2cuda_temp_34;
#line 433 "ProbabilityModule.cs"
        if (((opcode) == (25)))
        {
#line 433 "ProbabilityModule.cs"
            csharp2cuda_temp_34 = ((rate) == (0.0f));
        }
        else
        {
#line 433 "ProbabilityModule.cs"
            csharp2cuda_temp_34 = false;
        }
        if (csharp2cuda_temp_34)
#line 434 "ProbabilityModule.cs"
        {
#line 436 "ProbabilityModule.cs"
#line 436 "ProbabilityModule.cs"
            float* csharp2cuda_temp_35 = &(sum);
            (*(csharp2cuda_temp_35) = 1.0f);
        }
        else
        {
#line 438 "ProbabilityModule.cs"
            if (((opcode) == (25)))
#line 439 "ProbabilityModule.cs"
            {
#line 443 "ProbabilityModule.cs"
                float log_rate = mathblocks_natural_logarithm(rate);
#line 444 "ProbabilityModule.cs"
                int csharp2cuda_temp_36;
#line 444 "ProbabilityModule.cs"
                if (((rate) < (((float)(count)))))
                {
#line 444 "ProbabilityModule.cs"
                    csharp2cuda_temp_36 = csharp2cuda_f64_to_i32(rate);
                }
                else
                {
#line 444 "ProbabilityModule.cs"
                    csharp2cuda_temp_36 = count;
                }
#line 444 "ProbabilityModule.cs"
                int peak = csharp2cuda_temp_36;
#line 445 "ProbabilityModule.cs"
                int first = 0;
#line 446 "ProbabilityModule.cs"
                bool reached = ((__fsub_rn(__fadd_rn((-(rate)), __fmul_rn(((float)(peak)), log_rate)), mathblocks_probability_log_gamma(__fadd_rn(((float)(peak)), 1.0f)))) >= ((-(104.0f))));
#line 447 "ProbabilityModule.cs"
                if (reached)
#line 448 "ProbabilityModule.cs"
                {
#line 449 "ProbabilityModule.cs"
                    int high = peak;
#line 450 "ProbabilityModule.cs"
                    while (true)
                    {
                        if (!(((first) < (high))))
                            break;
#line 451 "ProbabilityModule.cs"
                        {
#line 452 "ProbabilityModule.cs"
                            int csharp2cuda_temp_37 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, first), 2);
#line 452 "ProbabilityModule.cs"
                            int middle = csharp2cuda_i32_add(first, csharp2cuda_temp_37);
#line 453 "ProbabilityModule.cs"
                            if (((__fsub_rn(__fadd_rn((-(rate)), __fmul_rn(((float)(middle)), log_rate)), mathblocks_probability_log_gamma(__fadd_rn(((float)(middle)), 1.0f)))) >= ((-(104.0f)))))
                            {
#line 454 "ProbabilityModule.cs"
#line 454 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_38 = &(high);
                                (*(csharp2cuda_temp_38) = middle);
                            }
                            else
                            {
#line 456 "ProbabilityModule.cs"
#line 456 "ProbabilityModule.cs"
                                int* csharp2cuda_temp_39 = &(first);
                                (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(middle, 1));
                            }
                        }
                    }
#line 458 "ProbabilityModule.cs"
                    {
#line 458 "ProbabilityModule.cs"
                        long long index = ((long long)(first));
                        while (true)
                        {
                            if (!(((index) <= (((long long)(count))))))
                                break;
#line 459 "ProbabilityModule.cs"
                            {
#line 460 "ProbabilityModule.cs"
                                float exponent = __fsub_rn(__fadd_rn((-(rate)), __fmul_rn(((float)(index)), log_rate)), mathblocks_probability_log_gamma(__fadd_rn(((float)(index)), 1.0f)));
#line 461 "ProbabilityModule.cs"
#line 461 "ProbabilityModule.cs"
                                bool csharp2cuda_temp_41;
#line 461 "ProbabilityModule.cs"
                                if (((((float)(index))) > (rate)))
                                {
#line 461 "ProbabilityModule.cs"
                                    csharp2cuda_temp_41 = ((exponent) < ((-(104.0f))));
                                }
                                else
                                {
#line 461 "ProbabilityModule.cs"
                                    csharp2cuda_temp_41 = false;
                                }
                                if (csharp2cuda_temp_41)
                                {
#line 462 "ProbabilityModule.cs"
                                    break;
                                }
#line 464 "ProbabilityModule.cs"
                                float next_sum = __fadd_rn(sum, mathblocks_exponential(exponent));
#line 465 "ProbabilityModule.cs"
#line 465 "ProbabilityModule.cs"
                                bool csharp2cuda_temp_42;
#line 465 "ProbabilityModule.cs"
                                if (((((float)(index))) > (rate)))
                                {
#line 465 "ProbabilityModule.cs"
                                    csharp2cuda_temp_42 = ((next_sum) == (sum));
                                }
                                else
                                {
#line 465 "ProbabilityModule.cs"
                                    csharp2cuda_temp_42 = false;
                                }
                                if (csharp2cuda_temp_42)
                                {
#line 466 "ProbabilityModule.cs"
                                    break;
                                }
#line 467 "ProbabilityModule.cs"
#line 467 "ProbabilityModule.cs"
                                float* csharp2cuda_temp_43 = &(sum);
                                (*(csharp2cuda_temp_43) = next_sum);
                            }
#line 458 "ProbabilityModule.cs"
                            long long* csharp2cuda_temp_40 = &(index);
                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_40));
                        }
                    }
                }
            }
            else
#line 472 "ProbabilityModule.cs"
            {
#line 474 "ProbabilityModule.cs"
                float csharp2cuda_temp_44;
#line 474 "ProbabilityModule.cs"
                if (((rate) == (0.0f)))
                {
#line 475 "ProbabilityModule.cs"
                    float csharp2cuda_temp_45;
#line 475 "ProbabilityModule.cs"
                    if (((count) == (0)))
                    {
#line 475 "ProbabilityModule.cs"
                        csharp2cuda_temp_45 = 1.0f;
                    }
                    else
                    {
#line 475 "ProbabilityModule.cs"
                        csharp2cuda_temp_45 = 0.0f;
                    }
#line 474 "ProbabilityModule.cs"
                    csharp2cuda_temp_44 = csharp2cuda_temp_45;
                }
                else
                {
#line 474 "ProbabilityModule.cs"
                    csharp2cuda_temp_44 = mathblocks_exponential(__fsub_rn(__fadd_rn((-(rate)), __fmul_rn(((float)(count)), mathblocks_natural_logarithm(rate))), mathblocks_probability_log_gamma(__fadd_rn(((float)(count)), 1.0f))));
                }
#line 474 "ProbabilityModule.cs"
                float probability = csharp2cuda_temp_44;
#line 479 "ProbabilityModule.cs"
#line 479 "ProbabilityModule.cs"
                float* csharp2cuda_temp_46 = &(sum);
#line 479 "ProbabilityModule.cs"
                float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
                (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, probability));
            }
        }
#line 481 "ProbabilityModule.cs"
#line 481 "ProbabilityModule.cs"
        float* csharp2cuda_temp_48 = value;
        (*(csharp2cuda_temp_48) = sum);
#line 482 "ProbabilityModule.cs"
        return isfinite(sum);
    }
#line 485 "ProbabilityModule.cs"
    if (((opcode) == (28)))
#line 486 "ProbabilityModule.cs"
    {
#line 487 "ProbabilityModule.cs"
#line 487 "ProbabilityModule.cs"
        float* csharp2cuda_temp_49 = value;
        (*(csharp2cuda_temp_49) = mathblocks_exponential(__fsub_rn(__fadd_rn(mathblocks_probability_log_gamma(a), mathblocks_probability_log_gamma(b)), mathblocks_probability_log_gamma(__fadd_rn(a, b)))));
    }
    else
    {
#line 492 "ProbabilityModule.cs"
        if (((opcode) == (29)))
#line 493 "ProbabilityModule.cs"
        {
#line 494 "ProbabilityModule.cs"
#line 494 "ProbabilityModule.cs"
            float* csharp2cuda_temp_50 = value;
            (*(csharp2cuda_temp_50) = mathblocks_probability_log_gamma(a));
        }
        else
        {
#line 496 "ProbabilityModule.cs"
            if (((opcode) == (30)))
#line 497 "ProbabilityModule.cs"
            {
#line 498 "ProbabilityModule.cs"
#line 498 "ProbabilityModule.cs"
                bool csharp2cuda_temp_51;
#line 498 "ProbabilityModule.cs"
                if (!(((a) < (0.0f))))
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_51 = ((a) > (1.0f));
                }
                else
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_51 = true;
                }
#line 498 "ProbabilityModule.cs"
                bool csharp2cuda_temp_52;
#line 498 "ProbabilityModule.cs"
                if (!(csharp2cuda_temp_51))
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_52 = ((b) <= (0.0f));
                }
                else
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_52 = true;
                }
#line 498 "ProbabilityModule.cs"
                bool csharp2cuda_temp_53;
#line 498 "ProbabilityModule.cs"
                if (!(csharp2cuda_temp_52))
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_53 = ((c) <= (0.0f));
                }
                else
                {
#line 498 "ProbabilityModule.cs"
                    csharp2cuda_temp_53 = true;
                }
                if (csharp2cuda_temp_53)
                {
#line 499 "ProbabilityModule.cs"
                    return false;
                }
#line 500 "ProbabilityModule.cs"
#line 500 "ProbabilityModule.cs"
                float* csharp2cuda_temp_54 = value;
#line 500 "ProbabilityModule.cs"
                float csharp2cuda_temp_55 = mathblocks_probability_incomplete_beta(a, b, c, converged);
                (*(csharp2cuda_temp_54) = csharp2cuda_temp_55);
#line 502 "ProbabilityModule.cs"
#line 502 "ProbabilityModule.cs"
                bool csharp2cuda_temp_56 = *(converged);
#line 502 "ProbabilityModule.cs"
                bool csharp2cuda_temp_57;
#line 502 "ProbabilityModule.cs"
                if ((!(csharp2cuda_temp_56)))
                {
#line 502 "ProbabilityModule.cs"
                    csharp2cuda_temp_57 = ((mathblocks_limit_incomplete_beta_policy()) == (1));
                }
                else
                {
#line 502 "ProbabilityModule.cs"
                    csharp2cuda_temp_57 = false;
                }
                if (csharp2cuda_temp_57)
                {
#line 503 "ProbabilityModule.cs"
                    return false;
                }
            }
            else
#line 506 "ProbabilityModule.cs"
            {
#line 507 "ProbabilityModule.cs"
                return false;
            }
        }
    }
#line 509 "ProbabilityModule.cs"
#line 509 "ProbabilityModule.cs"
    float csharp2cuda_temp_58 = *(value);
    return isfinite(csharp2cuda_temp_58);
}