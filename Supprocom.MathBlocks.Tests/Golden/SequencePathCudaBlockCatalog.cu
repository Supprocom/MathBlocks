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

struct MathBlockSequencePathRun;

#line 42 "SequencePathModule.cs"
struct MathBlockSequencePathRun
{
    int start;
    int length;
    float value;
};

#line 478 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value);

#line 444 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above);

#line 278 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 207 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum);

#line 301 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 243 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 219 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 193 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions);

#line 95 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 463 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count);

#line 568 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result);

#line 578 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset);

#line 596 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_row(
    int kind,
    const float* values,
    const int* values_valid,
    const float* counts,
    int count,
    int row,
    int start,
    int end,
    float no_match,
    float* result);

#line 669 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 84 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value);

#line 742 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 49 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result);

#line 101 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output);

#line 344 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks);

#line 525 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value);

#line 399 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum);

#line 426 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result);

#line 67 "SequencePathModule.cs"
__device__ void mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns);

#line 55 "SequencePathModule.cs"
__device__ void mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count);

#line 545 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced);

#line 503 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value);

#line 478 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value)
#line 484 "SequencePathModule.cs"
{
#line 485 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 486 "SequencePathModule.cs"
        return false;
    }
#line 487 "SequencePathModule.cs"
    float maximum = (values)[0];
#line 488 "SequencePathModule.cs"
    float decline = 0.0f;
#line 489 "SequencePathModule.cs"
    {
#line 489 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 490 "SequencePathModule.cs"
            {
#line 492 "SequencePathModule.cs"
#line 492 "SequencePathModule.cs"
                float* csharp2cuda_temp_1 = &(maximum);
#line 492 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_maximum(maximum, csharp2cuda_temp_2));
#line 493 "SequencePathModule.cs"
                float csharp2cuda_temp_3;
#line 493 "SequencePathModule.cs"
                if ((!(relative)))
                {
#line 494 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[index];
#line 493 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fsub_rn(maximum, csharp2cuda_temp_4);
                }
                else
                {
#line 495 "SequencePathModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
#line 493 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fdiv_rn(__fsub_rn(maximum, csharp2cuda_temp_5), maximum);
                }
#line 493 "SequencePathModule.cs"
                float candidate = csharp2cuda_temp_3;
#line 496 "SequencePathModule.cs"
#line 496 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(decline);
                (*(csharp2cuda_temp_6) = mathblocks_maximum(decline, candidate));
            }
#line 489 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 498 "SequencePathModule.cs"
#line 498 "SequencePathModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = decline);
#line 499 "SequencePathModule.cs"
    return isfinite(decline);
}

#line 444 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above)
#line 450 "SequencePathModule.cs"
{
#line 451 "SequencePathModule.cs"
    int result_index = -1;
#line 452 "SequencePathModule.cs"
    {
#line 452 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 453 "SequencePathModule.cs"
            {
#line 454 "SequencePathModule.cs"
#line 454 "SequencePathModule.cs"
                bool csharp2cuda_temp_1;
#line 454 "SequencePathModule.cs"
                if (at_or_above)
                {
#line 454 "SequencePathModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 454 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_2) >= (threshold));
                }
                else
                {
#line 454 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 454 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) <= (threshold));
                }
                if (csharp2cuda_temp_1)
#line 455 "SequencePathModule.cs"
                {
#line 456 "SequencePathModule.cs"
#line 456 "SequencePathModule.cs"
                    int* csharp2cuda_temp_4 = &(result_index);
                    (*(csharp2cuda_temp_4) = index);
#line 457 "SequencePathModule.cs"
                    break;
                }
            }
#line 452 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 460 "SequencePathModule.cs"
    return ((float)(result_index));
}

#line 278 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 288 "SequencePathModule.cs"
{
#line 289 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 289 "SequencePathModule.cs"
    int position = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 290 "SequencePathModule.cs"
#line 290 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((heap)[position]);
    (*(csharp2cuda_temp_1) = item);
#line 291 "SequencePathModule.cs"
#line 291 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((positions)[item]);
    (*(csharp2cuda_temp_2) = position);
#line 292 "SequencePathModule.cs"
#line 292 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((kinds)[item]);
    (*(csharp2cuda_temp_3) = kind);
#line 293 "SequencePathModule.cs"
    mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
}

#line 207 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum)
#line 213 "SequencePathModule.cs"
{
#line 214 "SequencePathModule.cs"
#line 214 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 214 "SequencePathModule.cs"
    if (maximum)
    {
#line 215 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = (ranks)[left];
#line 215 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = (ranks)[right];
#line 214 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
    }
    else
    {
#line 216 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (ranks)[left];
#line 216 "SequencePathModule.cs"
        int csharp2cuda_temp_4 = (ranks)[right];
#line 214 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_3) < (csharp2cuda_temp_4));
    }
    return csharp2cuda_temp_0;
}

#line 301 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 310 "SequencePathModule.cs"
{
#line 311 "SequencePathModule.cs"
    int position = (positions)[item];
#line 312 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 312 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_pre_decrement(*(csharp2cuda_temp_0));
#line 312 "SequencePathModule.cs"
    int replacement = (heap)[csharp2cuda_temp_1];
#line 313 "SequencePathModule.cs"
#line 313 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((kinds)[item]);
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_neg(1));
#line 314 "SequencePathModule.cs"
#line 314 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((positions)[item]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_neg(1));
#line 315 "SequencePathModule.cs"
#line 315 "SequencePathModule.cs"
    int csharp2cuda_temp_4 = *(count);
    if (((position) >= (csharp2cuda_temp_4)))
    {
#line 316 "SequencePathModule.cs"
        return;
    }
#line 317 "SequencePathModule.cs"
#line 317 "SequencePathModule.cs"
    int* csharp2cuda_temp_5 = &((heap)[position]);
    (*(csharp2cuda_temp_5) = replacement);
#line 318 "SequencePathModule.cs"
#line 318 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[replacement]);
    (*(csharp2cuda_temp_6) = position);
#line 319 "SequencePathModule.cs"
#line 319 "SequencePathModule.cs"
    bool csharp2cuda_temp_7;
#line 319 "SequencePathModule.cs"
    if (((position) > (0)))
    {
#line 320 "SequencePathModule.cs"
        int csharp2cuda_temp_8 = (heap)[position];
#line 321 "SequencePathModule.cs"
        int csharp2cuda_temp_9 = (heap)[csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1)];
#line 319 "SequencePathModule.cs"
        csharp2cuda_temp_7 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_8, csharp2cuda_temp_9, ranks, maximum);
    }
    else
    {
#line 319 "SequencePathModule.cs"
        csharp2cuda_temp_7 = false;
    }
    if (csharp2cuda_temp_7)
#line 324 "SequencePathModule.cs"
    {
#line 325 "SequencePathModule.cs"
        mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
    }
    else
#line 333 "SequencePathModule.cs"
    {
#line 334 "SequencePathModule.cs"
#line 336 "SequencePathModule.cs"
        int csharp2cuda_temp_10 = *(count);
        mathblocks_sequence_heap_sift_down(heap, csharp2cuda_temp_10, position, positions, ranks, maximum);
    }
}

#line 243 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 251 "SequencePathModule.cs"
{
#line 252 "SequencePathModule.cs"
    while (true)
    {
        if (!(true))
            break;
#line 253 "SequencePathModule.cs"
        {
#line 254 "SequencePathModule.cs"
            int left = csharp2cuda_i32_add(csharp2cuda_i32_mul(position, 2), 1);
#line 255 "SequencePathModule.cs"
            if (((left) >= (count)))
            {
#line 256 "SequencePathModule.cs"
                return;
            }
#line 257 "SequencePathModule.cs"
            int right = csharp2cuda_i32_add(left, 1);
#line 258 "SequencePathModule.cs"
            bool csharp2cuda_temp_0;
#line 258 "SequencePathModule.cs"
            if (((right) < (count)))
            {
#line 259 "SequencePathModule.cs"
                int csharp2cuda_temp_1 = (heap)[right];
#line 260 "SequencePathModule.cs"
                int csharp2cuda_temp_2 = (heap)[left];
#line 258 "SequencePathModule.cs"
                csharp2cuda_temp_0 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_1, csharp2cuda_temp_2, ranks, maximum);
            }
            else
            {
#line 258 "SequencePathModule.cs"
                csharp2cuda_temp_0 = false;
            }
#line 258 "SequencePathModule.cs"
            int csharp2cuda_temp_3;
#line 258 "SequencePathModule.cs"
            if (csharp2cuda_temp_0)
            {
#line 258 "SequencePathModule.cs"
                csharp2cuda_temp_3 = right;
            }
            else
            {
#line 258 "SequencePathModule.cs"
                csharp2cuda_temp_3 = left;
            }
#line 258 "SequencePathModule.cs"
            int selected = csharp2cuda_temp_3;
#line 265 "SequencePathModule.cs"
#line 266 "SequencePathModule.cs"
            int csharp2cuda_temp_4 = (heap)[selected];
#line 267 "SequencePathModule.cs"
            int csharp2cuda_temp_5 = (heap)[position];
#line 265 "SequencePathModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_4, csharp2cuda_temp_5, ranks, maximum);
            if ((!(csharp2cuda_temp_6)))
#line 270 "SequencePathModule.cs"
            {
#line 271 "SequencePathModule.cs"
                return;
            }
#line 273 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
#line 274 "SequencePathModule.cs"
#line 274 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &(position);
            (*(csharp2cuda_temp_7) = selected);
        }
    }
}

#line 219 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 226 "SequencePathModule.cs"
{
#line 227 "SequencePathModule.cs"
    while (true)
    {
        if (!(((position) > (0))))
            break;
#line 228 "SequencePathModule.cs"
        {
#line 229 "SequencePathModule.cs"
            int parent = csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1);
#line 230 "SequencePathModule.cs"
#line 231 "SequencePathModule.cs"
            int csharp2cuda_temp_0 = (heap)[position];
#line 232 "SequencePathModule.cs"
            int csharp2cuda_temp_1 = (heap)[parent];
#line 230 "SequencePathModule.cs"
            bool csharp2cuda_temp_2 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_0, csharp2cuda_temp_1, ranks, maximum);
            if ((!(csharp2cuda_temp_2)))
#line 235 "SequencePathModule.cs"
            {
#line 236 "SequencePathModule.cs"
                break;
            }
#line 238 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
#line 239 "SequencePathModule.cs"
#line 239 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &(position);
            (*(csharp2cuda_temp_3) = parent);
        }
    }
}

#line 193 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions)
#line 199 "SequencePathModule.cs"
{
#line 200 "SequencePathModule.cs"
    int value = (heap)[left];
#line 201 "SequencePathModule.cs"
#line 201 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((heap)[left]);
#line 201 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (heap)[right];
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 202 "SequencePathModule.cs"
#line 202 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((heap)[right]);
    (*(csharp2cuda_temp_2) = value);
#line 203 "SequencePathModule.cs"
#line 203 "SequencePathModule.cs"
    int csharp2cuda_temp_3 = (heap)[left];
#line 203 "SequencePathModule.cs"
    int* csharp2cuda_temp_4 = &((positions)[csharp2cuda_temp_3]);
    (*(csharp2cuda_temp_4) = left);
#line 204 "SequencePathModule.cs"
#line 204 "SequencePathModule.cs"
    int csharp2cuda_temp_5 = (heap)[right];
#line 204 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[csharp2cuda_temp_5]);
    (*(csharp2cuda_temp_6) = right);
}

#line 95 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value)
#line 97 "SequencePathModule.cs"
{
#line 98 "SequencePathModule.cs"
#line 98 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 98 "SequencePathModule.cs"
    if (((value) > (0)))
    {
#line 98 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 98 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 463 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count)
#line 467 "SequencePathModule.cs"
{
#line 468 "SequencePathModule.cs"
    int maximum = 0;
#line 469 "SequencePathModule.cs"
    int current = 0;
#line 470 "SequencePathModule.cs"
    {
#line 470 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 471 "SequencePathModule.cs"
            {
#line 472 "SequencePathModule.cs"
#line 472 "SequencePathModule.cs"
                int* csharp2cuda_temp_1 = &(current);
#line 472 "SequencePathModule.cs"
                bool csharp2cuda_temp_2 = (values)[index];
#line 472 "SequencePathModule.cs"
                int csharp2cuda_temp_3;
#line 472 "SequencePathModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 472 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_add(current, 1);
                }
                else
                {
#line 472 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = 0;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 473 "SequencePathModule.cs"
#line 473 "SequencePathModule.cs"
                int* csharp2cuda_temp_4 = &(maximum);
#line 473 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 473 "SequencePathModule.cs"
                if (((maximum) > (current)))
                {
#line 473 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = maximum;
                }
                else
                {
#line 473 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = current;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 470 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 475 "SequencePathModule.cs"
    return ((float)(maximum));
}

#line 568 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result)
#line 570 "SequencePathModule.cs"
{
#line 571 "SequencePathModule.cs"
#line 571 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 571 "SequencePathModule.cs"
    if (!(((value) != (truncf(value)))))
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 571 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 571 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((value) < ((-(2.1474836E+09f))));
    }
    else
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 572 "SequencePathModule.cs"
        return false;
    }
#line 573 "SequencePathModule.cs"
#line 573 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 574 "SequencePathModule.cs"
    return true;
}

#line 578 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset)
#line 584 "SequencePathModule.cs"
{
#line 585 "SequencePathModule.cs"
    long long target = csharp2cuda_i64_add(((long long)(row)), offset);
#line 586 "SequencePathModule.cs"
#line 586 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 586 "SequencePathModule.cs"
    if (!(((target) < (((long long)(0))))))
    {
#line 586 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((target) >= (((long long)(count))));
    }
    else
    {
#line 586 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 587 "SequencePathModule.cs"
        return false;
    }
#line 588 "SequencePathModule.cs"
    if (((offset) < (((long long)(0)))))
    {
#line 589 "SequencePathModule.cs"
#line 589 "SequencePathModule.cs"
        float csharp2cuda_temp_1 = (counts)[row];
        return ((csharp2cuda_temp_1) >= (((float)(csharp2cuda_i64_neg(offset)))));
    }
#line 590 "SequencePathModule.cs"
#line 590 "SequencePathModule.cs"
    float csharp2cuda_temp_2 = (counts)[csharp2cuda_i32_from_bits(target)];
    return ((csharp2cuda_temp_2) >= (((float)(offset))));
}

#line 596 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_row(
    int kind,
    const float* values,
    const int* values_valid,
    const float* counts,
    int count,
    int row,
    int start,
    int end,
    float no_match,
    float* result)
#line 608 "SequencePathModule.cs"
{
#line 609 "SequencePathModule.cs"
#line 609 "SequencePathModule.cs"
    float* csharp2cuda_temp_0 = result;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 610 "SequencePathModule.cs"
    if (((kind) == (0)))
#line 611 "SequencePathModule.cs"
    {
#line 612 "SequencePathModule.cs"
        {
#line 612 "SequencePathModule.cs"
            long long offset = ((long long)(start));
            while (true)
            {
                if (!(((offset) <= (((long long)(end))))))
                    break;
#line 613 "SequencePathModule.cs"
                {
#line 614 "SequencePathModule.cs"
#line 614 "SequencePathModule.cs"
                    bool csharp2cuda_temp_2 = mathblocks_sequence_offset_reachable(counts, count, row, offset);
                    if ((!(csharp2cuda_temp_2)))
                    {
#line 615 "SequencePathModule.cs"
                        return false;
                    }
#line 616 "SequencePathModule.cs"
                    int target = csharp2cuda_i32_from_bits(csharp2cuda_i64_add(((long long)(row)), offset));
#line 617 "SequencePathModule.cs"
#line 617 "SequencePathModule.cs"
                    bool csharp2cuda_temp_3 = (values_valid)[target];
                    if ((!(csharp2cuda_temp_3)))
                    {
#line 618 "SequencePathModule.cs"
                        return false;
                    }
#line 619 "SequencePathModule.cs"
#line 619 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[target];
                    if (((csharp2cuda_temp_4) != (0.0f)))
#line 620 "SequencePathModule.cs"
                    {
#line 621 "SequencePathModule.cs"
#line 621 "SequencePathModule.cs"
                        float* csharp2cuda_temp_5 = result;
                        (*(csharp2cuda_temp_5) = ((float)(offset)));
#line 622 "SequencePathModule.cs"
                        return true;
                    }
                }
#line 612 "SequencePathModule.cs"
                long long* csharp2cuda_temp_1 = &(offset);
                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 625 "SequencePathModule.cs"
#line 625 "SequencePathModule.cs"
        float* csharp2cuda_temp_6 = result;
        (*(csharp2cuda_temp_6) = no_match);
#line 626 "SequencePathModule.cs"
        return true;
    }
#line 628 "SequencePathModule.cs"
    long long before = 0LL;
#line 629 "SequencePathModule.cs"
    if (((start) < (0)))
    {
#line 630 "SequencePathModule.cs"
#line 630 "SequencePathModule.cs"
        long long* csharp2cuda_temp_7 = &(before);
        (*(csharp2cuda_temp_7) = csharp2cuda_i64_neg(((long long)(start))));
    }
#line 631 "SequencePathModule.cs"
    long long after = 0LL;
#line 632 "SequencePathModule.cs"
    if (((end) > (0)))
    {
#line 633 "SequencePathModule.cs"
#line 633 "SequencePathModule.cs"
        long long* csharp2cuda_temp_8 = &(after);
        (*(csharp2cuda_temp_8) = ((long long)(end)));
    }
#line 634 "SequencePathModule.cs"
#line 634 "SequencePathModule.cs"
    bool csharp2cuda_temp_9;
#line 634 "SequencePathModule.cs"
    if (!(((csharp2cuda_i64_add(((long long)(row)), ((long long)(start)))) < (((long long)(0))))))
    {
#line 634 "SequencePathModule.cs"
        float csharp2cuda_temp_10 = (counts)[row];
#line 634 "SequencePathModule.cs"
        csharp2cuda_temp_9 = ((csharp2cuda_temp_10) < (((float)(before))));
    }
    else
    {
#line 634 "SequencePathModule.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
    {
#line 635 "SequencePathModule.cs"
        return false;
    }
#line 636 "SequencePathModule.cs"
    long long last = csharp2cuda_i64_add(((long long)(row)), after);
#line 637 "SequencePathModule.cs"
#line 637 "SequencePathModule.cs"
    bool csharp2cuda_temp_11;
#line 637 "SequencePathModule.cs"
    if (!(((last) >= (((long long)(count))))))
    {
#line 637 "SequencePathModule.cs"
        float csharp2cuda_temp_12 = (counts)[csharp2cuda_i32_from_bits(last)];
#line 637 "SequencePathModule.cs"
        csharp2cuda_temp_11 = ((csharp2cuda_temp_12) < (((float)(after))));
    }
    else
    {
#line 637 "SequencePathModule.cs"
        csharp2cuda_temp_11 = true;
    }
    if (csharp2cuda_temp_11)
    {
#line 638 "SequencePathModule.cs"
        return false;
    }
#line 639 "SequencePathModule.cs"
    long long first = csharp2cuda_i64_add(((long long)(row)), ((long long)(start)));
#line 640 "SequencePathModule.cs"
    float accumulator = 0.0f;
#line 641 "SequencePathModule.cs"
    {
#line 641 "SequencePathModule.cs"
        long long index = first;
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i64_add(((long long)(row)), ((long long)(end)))))))
                break;
#line 642 "SequencePathModule.cs"
            {
#line 643 "SequencePathModule.cs"
#line 643 "SequencePathModule.cs"
                bool csharp2cuda_temp_14 = (values_valid)[csharp2cuda_i32_from_bits(index)];
                if ((!(csharp2cuda_temp_14)))
                {
#line 644 "SequencePathModule.cs"
                    return false;
                }
#line 645 "SequencePathModule.cs"
                if (((kind) == (1)))
#line 646 "SequencePathModule.cs"
                {
#line 647 "SequencePathModule.cs"
#line 647 "SequencePathModule.cs"
                    float* csharp2cuda_temp_15 = &(accumulator);
#line 647 "SequencePathModule.cs"
                    float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 647 "SequencePathModule.cs"
                    float csharp2cuda_temp_17 = (values)[csharp2cuda_i32_from_bits(index)];
                    (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 648 "SequencePathModule.cs"
                    if ((!(isfinite(accumulator))))
                    {
#line 649 "SequencePathModule.cs"
                        return false;
                    }
                }
                else
                {
#line 651 "SequencePathModule.cs"
                    if (((index) == (first)))
#line 652 "SequencePathModule.cs"
                    {
#line 653 "SequencePathModule.cs"
#line 653 "SequencePathModule.cs"
                        float* csharp2cuda_temp_18 = &(accumulator);
#line 653 "SequencePathModule.cs"
                        float csharp2cuda_temp_19 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                    }
                    else
#line 656 "SequencePathModule.cs"
                    {
#line 657 "SequencePathModule.cs"
#line 657 "SequencePathModule.cs"
                        float* csharp2cuda_temp_20 = &(accumulator);
#line 657 "SequencePathModule.cs"
                        float csharp2cuda_temp_21 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_20) = csharp2cuda_f32_maximum(accumulator, csharp2cuda_temp_21));
                    }
                }
            }
#line 641 "SequencePathModule.cs"
            long long* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 660 "SequencePathModule.cs"
#line 660 "SequencePathModule.cs"
    float* csharp2cuda_temp_22 = result;
    (*(csharp2cuda_temp_22) = accumulator);
#line 661 "SequencePathModule.cs"
    return true;
}

#line 669 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 675 "SequencePathModule.cs"
{
#line 676 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 677 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0 = (inputs)[0];
#line 677 "SequencePathModule.cs"
    const MathBlockSlot* series = csharp2cuda_temp_0;
#line 678 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1 = (inputs)[1];
#line 678 "SequencePathModule.cs"
    const MathBlockSlot* flags = csharp2cuda_temp_1;
#line 679 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2 = (inputs)[2];
#line 679 "SequencePathModule.cs"
    const MathBlockSlot* counts_slot = csharp2cuda_temp_2;
#line 680 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_3 = (inputs)[3];
#line 680 "SequencePathModule.cs"
    const MathBlockSlot* start_slot = csharp2cuda_temp_3;
#line 681 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_4 = (inputs)[4];
#line 681 "SequencePathModule.cs"
    const MathBlockSlot* end_slot = csharp2cuda_temp_4;
#line 682 "SequencePathModule.cs"
    int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 37), 2);
#line 683 "SequencePathModule.cs"
    bool validity = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 684 "SequencePathModule.cs"
    int start = 0;
#line 685 "SequencePathModule.cs"
    int end = 0;
#line 686 "SequencePathModule.cs"
    float csharp2cuda_temp_5 = (start_slot)->scalar_value;
#line 686 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &(start);
#line 686 "SequencePathModule.cs"
    bool offsets_valid = mathblocks_sequence_offset(csharp2cuda_temp_5, csharp2cuda_temp_6);
#line 687 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 688 "SequencePathModule.cs"
#line 688 "SequencePathModule.cs"
        bool* csharp2cuda_temp_7 = &(offsets_valid);
#line 688 "SequencePathModule.cs"
        float csharp2cuda_temp_8 = (end_slot)->scalar_value;
#line 688 "SequencePathModule.cs"
        int* csharp2cuda_temp_9 = &(end);
#line 688 "SequencePathModule.cs"
        bool csharp2cuda_temp_10 = mathblocks_sequence_offset(csharp2cuda_temp_8, csharp2cuda_temp_9);
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_10);
    }
#line 689 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 690 "SequencePathModule.cs"
#line 690 "SequencePathModule.cs"
        bool* csharp2cuda_temp_11 = &(offsets_valid);
        (*(csharp2cuda_temp_11) = ((start) <= (end)));
    }
#line 691 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 692 "SequencePathModule.cs"
    {
#line 693 "SequencePathModule.cs"
#line 693 "SequencePathModule.cs"
        int* csharp2cuda_temp_12 = &((output)->valid);
#line 693 "SequencePathModule.cs"
        bool csharp2cuda_temp_13 = (series)->valid;
#line 693 "SequencePathModule.cs"
        bool csharp2cuda_temp_14;
#line 693 "SequencePathModule.cs"
        if (csharp2cuda_temp_13)
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_14 = (flags)->valid;
        }
        else
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_14 = false;
        }
#line 693 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 693 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_15 = (counts_slot)->valid;
        }
        else
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
#line 693 "SequencePathModule.cs"
        bool csharp2cuda_temp_16;
#line 693 "SequencePathModule.cs"
        if (csharp2cuda_temp_15)
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_16 = (start_slot)->valid;
        }
        else
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_16 = false;
        }
#line 693 "SequencePathModule.cs"
        bool csharp2cuda_temp_17;
#line 693 "SequencePathModule.cs"
        if (csharp2cuda_temp_16)
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_17 = (end_slot)->valid;
        }
        else
        {
#line 693 "SequencePathModule.cs"
            csharp2cuda_temp_17 = false;
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_17);
#line 694 "SequencePathModule.cs"
        {
#line 694 "SequencePathModule.cs"
            int index = 5;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 695 "SequencePathModule.cs"
                {
#line 696 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_19 = (inputs)[index];
#line 696 "SequencePathModule.cs"
                    const MathBlockSlot* extra = csharp2cuda_temp_19;
#line 697 "SequencePathModule.cs"
#line 697 "SequencePathModule.cs"
                    int* csharp2cuda_temp_20 = &((output)->valid);
#line 697 "SequencePathModule.cs"
                    bool csharp2cuda_temp_21 = (output)->valid;
#line 697 "SequencePathModule.cs"
                    bool csharp2cuda_temp_22;
#line 697 "SequencePathModule.cs"
                    if (csharp2cuda_temp_21)
                    {
#line 697 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = (extra)->valid;
                    }
                    else
                    {
#line 697 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = false;
                    }
                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_22);
                }
#line 694 "SequencePathModule.cs"
                int* csharp2cuda_temp_18 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
            }
        }
#line 699 "SequencePathModule.cs"
#line 699 "SequencePathModule.cs"
        int csharp2cuda_temp_23 = (series)->count;
        mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_23);
#line 700 "SequencePathModule.cs"
#line 700 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (flags)->count;
#line 700 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (series)->count;
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_26;
#line 700 "SequencePathModule.cs"
        if (!(((csharp2cuda_temp_24) != (csharp2cuda_temp_25))))
        {
#line 700 "SequencePathModule.cs"
            int csharp2cuda_temp_27 = (counts_slot)->count;
#line 700 "SequencePathModule.cs"
            int csharp2cuda_temp_28 = (series)->count;
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_26 = ((csharp2cuda_temp_27) != (csharp2cuda_temp_28));
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_26 = true;
        }
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_29;
#line 700 "SequencePathModule.cs"
        if (!(csharp2cuda_temp_26))
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_29 = (!(offsets_valid));
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_29 = true;
        }
        if (csharp2cuda_temp_29)
        {
#line 701 "SequencePathModule.cs"
#line 701 "SequencePathModule.cs"
            int* csharp2cuda_temp_30 = &((output)->valid);
            (*(csharp2cuda_temp_30) = 0);
        }
    }
#line 703 "SequencePathModule.cs"
    __syncthreads();
#line 704 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_31 = (series)->data_pointer;
#line 704 "SequencePathModule.cs"
    const float* values = ((float*)(csharp2cuda_temp_31));
#line 705 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_32 = (flags)->data_pointer;
#line 705 "SequencePathModule.cs"
    const int* values_valid = ((int*)(csharp2cuda_temp_32));
#line 706 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_33 = (counts_slot)->data_pointer;
#line 706 "SequencePathModule.cs"
    const float* counts = ((float*)(csharp2cuda_temp_33));
#line 707 "SequencePathModule.cs"
    {
#line 707 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
#line 707 "SequencePathModule.cs"
            bool csharp2cuda_temp_36 = (output)->valid;
#line 707 "SequencePathModule.cs"
            bool csharp2cuda_temp_37;
#line 707 "SequencePathModule.cs"
            if (csharp2cuda_temp_36)
            {
#line 707 "SequencePathModule.cs"
                int csharp2cuda_temp_38 = (series)->count;
#line 707 "SequencePathModule.cs"
                csharp2cuda_temp_37 = ((index) < (csharp2cuda_temp_38));
            }
            else
            {
#line 707 "SequencePathModule.cs"
                csharp2cuda_temp_37 = false;
            }
            if (!(csharp2cuda_temp_37))
                break;
#line 708 "SequencePathModule.cs"
            {
#line 709 "SequencePathModule.cs"
#line 709 "SequencePathModule.cs"
                float csharp2cuda_temp_39 = (counts)[index];
#line 709 "SequencePathModule.cs"
                bool csharp2cuda_temp_40;
#line 709 "SequencePathModule.cs"
                if (!((!(((csharp2cuda_temp_39) >= (0.0f))))))
                {
#line 709 "SequencePathModule.cs"
                    float csharp2cuda_temp_41 = (counts)[index];
#line 709 "SequencePathModule.cs"
                    float csharp2cuda_temp_42 = (counts)[index];
#line 709 "SequencePathModule.cs"
                    csharp2cuda_temp_40 = ((csharp2cuda_temp_41) != (truncf(csharp2cuda_temp_42)));
                }
                else
                {
#line 709 "SequencePathModule.cs"
                    csharp2cuda_temp_40 = true;
                }
                if (csharp2cuda_temp_40)
                {
#line 710 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 707 "SequencePathModule.cs"
            int* csharp2cuda_temp_34 = &(index);
#line 707 "SequencePathModule.cs"
            int csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
            (*(csharp2cuda_temp_34) = csharp2cuda_i32_add(csharp2cuda_temp_35, blockDim.x));
        }
    }
#line 712 "SequencePathModule.cs"
    __syncthreads();
#line 713 "SequencePathModule.cs"
#line 713 "SequencePathModule.cs"
    bool csharp2cuda_temp_43 = (output)->valid;
    if ((!(csharp2cuda_temp_43)))
    {
#line 714 "SequencePathModule.cs"
        return;
    }
#line 716 "SequencePathModule.cs"
    float no_match = 0.0f;
#line 717 "SequencePathModule.cs"
    float fill = 0.0f;
#line 718 "SequencePathModule.cs"
    if ((!(validity)))
#line 719 "SequencePathModule.cs"
    {
#line 720 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_44 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 720 "SequencePathModule.cs"
        const MathBlockSlot* fill_slot = csharp2cuda_temp_44;
#line 721 "SequencePathModule.cs"
#line 721 "SequencePathModule.cs"
        float* csharp2cuda_temp_45 = &(fill);
#line 721 "SequencePathModule.cs"
        float csharp2cuda_temp_46 = (fill_slot)->scalar_value;
        (*(csharp2cuda_temp_45) = csharp2cuda_temp_46);
#line 722 "SequencePathModule.cs"
        if (((kind) == (0)))
#line 723 "SequencePathModule.cs"
        {
#line 724 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_47 = (inputs)[5];
#line 724 "SequencePathModule.cs"
            const MathBlockSlot* no_match_slot = csharp2cuda_temp_47;
#line 725 "SequencePathModule.cs"
#line 725 "SequencePathModule.cs"
            float* csharp2cuda_temp_48 = &(no_match);
#line 725 "SequencePathModule.cs"
            float csharp2cuda_temp_49 = (no_match_slot)->scalar_value;
            (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
        }
    }
#line 728 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_50 = (output)->data_pointer;
#line 728 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_50));
#line 729 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_51 = (output)->data_pointer;
#line 729 "SequencePathModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_51));
#line 730 "SequencePathModule.cs"
    {
#line 730 "SequencePathModule.cs"
        int row = thread;
        while (true)
        {
#line 730 "SequencePathModule.cs"
            int csharp2cuda_temp_54 = (series)->count;
            if (!(((row) < (csharp2cuda_temp_54))))
                break;
#line 731 "SequencePathModule.cs"
            {
#line 732 "SequencePathModule.cs"
                float value = 0.0f;
#line 734 "SequencePathModule.cs"
                int csharp2cuda_temp_55 = (series)->count;
#line 734 "SequencePathModule.cs"
                float* csharp2cuda_temp_56 = &(value);
#line 733 "SequencePathModule.cs"
                bool row_valid = mathblocks_sequence_offset_row(kind, values, values_valid, counts, csharp2cuda_temp_55, row, start, end, no_match, csharp2cuda_temp_56);
#line 735 "SequencePathModule.cs"
                if (validity)
                {
#line 736 "SequencePathModule.cs"
#line 736 "SequencePathModule.cs"
                    int* csharp2cuda_temp_57 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_57) = row_valid);
                }
                else
                {
#line 738 "SequencePathModule.cs"
#line 738 "SequencePathModule.cs"
                    float* csharp2cuda_temp_58 = &((result)[row]);
#line 738 "SequencePathModule.cs"
                    float csharp2cuda_temp_59;
#line 738 "SequencePathModule.cs"
                    if (row_valid)
                    {
#line 738 "SequencePathModule.cs"
                        csharp2cuda_temp_59 = value;
                    }
                    else
                    {
#line 738 "SequencePathModule.cs"
                        csharp2cuda_temp_59 = fill;
                    }
                    (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
                }
            }
#line 730 "SequencePathModule.cs"
            int* csharp2cuda_temp_52 = &(row);
#line 730 "SequencePathModule.cs"
            int csharp2cuda_temp_53 = *(csharp2cuda_temp_52);
            (*(csharp2cuda_temp_52) = csharp2cuda_i32_add(csharp2cuda_temp_53, blockDim.x));
        }
    }
}

#line 84 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value)
#line 86 "SequencePathModule.cs"
{
#line 87 "SequencePathModule.cs"
    unsigned long long bits = ((unsigned long long)(__float_as_int(value)));
#line 88 "SequencePathModule.cs"
    if (((value) == (0.0f)))
    {
#line 89 "SequencePathModule.cs"
#line 89 "SequencePathModule.cs"
        unsigned long long* csharp2cuda_temp_0 = &(bits);
        (*(csharp2cuda_temp_0) = 0ull);
    }
#line 90 "SequencePathModule.cs"
#line 90 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_1;
#line 90 "SequencePathModule.cs"
    if (((((bits) & (9223372036854775808ull))) != (0ull)))
    {
#line 90 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (~(bits));
    }
    else
    {
#line 90 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((bits) ^ (9223372036854775808ull));
    }
    return csharp2cuda_temp_1;
}

#line 742 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 748 "SequencePathModule.cs"
{
#line 749 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 750 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 750 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 750 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 750 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 750 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 751 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 751 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 751 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 751 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 751 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 752 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 752 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 752 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 752 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 752 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 753 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 754 "SequencePathModule.cs"
    {
#line 755 "SequencePathModule.cs"
#line 755 "SequencePathModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 756 "SequencePathModule.cs"
#line 756 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 757 "SequencePathModule.cs"
#line 757 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 758 "SequencePathModule.cs"
#line 758 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 759 "SequencePathModule.cs"
#line 759 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 759 "SequencePathModule.cs"
        bool csharp2cuda_temp_8;
#line 759 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 759 "SequencePathModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 759 "SequencePathModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 760 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 761 "SequencePathModule.cs"
#line 761 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 761 "SequencePathModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 761 "SequencePathModule.cs"
            bool csharp2cuda_temp_11;
#line 761 "SequencePathModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 761 "SequencePathModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 761 "SequencePathModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 762 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 763 "SequencePathModule.cs"
#line 763 "SequencePathModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 763 "SequencePathModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 763 "SequencePathModule.cs"
            bool csharp2cuda_temp_14;
#line 763 "SequencePathModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 763 "SequencePathModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 763 "SequencePathModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 765 "SequencePathModule.cs"
    __syncthreads();
#line 766 "SequencePathModule.cs"
#line 766 "SequencePathModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 767 "SequencePathModule.cs"
        return;
    }
#line 769 "SequencePathModule.cs"
    float* csharp2cuda_temp_16;
#line 769 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 769 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 769 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 769 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 769 "SequencePathModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 770 "SequencePathModule.cs"
    float* csharp2cuda_temp_18;
#line 770 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 770 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 770 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 770 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 770 "SequencePathModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 771 "SequencePathModule.cs"
    int* csharp2cuda_temp_20;
#line 771 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 771 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 771 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_21 = (first)->data_pointer;
#line 771 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 771 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_20;
#line 772 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 772 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 773 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 773 "SequencePathModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 779 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 780 "SequencePathModule.cs"
    {
#line 781 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 781 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (second)->count;
#line 781 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_24, csharp2cuda_temp_25), 1);
#line 782 "SequencePathModule.cs"
#line 782 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (first)->count;
#line 782 "SequencePathModule.cs"
        bool csharp2cuda_temp_27;
#line 782 "SequencePathModule.cs"
        if (((csharp2cuda_temp_26) > (0)))
        {
#line 782 "SequencePathModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 782 "SequencePathModule.cs"
            csharp2cuda_temp_27 = ((csharp2cuda_temp_28) > (0));
        }
        else
        {
#line 782 "SequencePathModule.cs"
            csharp2cuda_temp_27 = false;
        }
#line 782 "SequencePathModule.cs"
        bool csharp2cuda_temp_29;
#line 782 "SequencePathModule.cs"
        if (csharp2cuda_temp_27)
        {
#line 782 "SequencePathModule.cs"
            int csharp2cuda_temp_30 = (output)->capacity;
#line 782 "SequencePathModule.cs"
            csharp2cuda_temp_29 = ((convolution_count) <= (csharp2cuda_temp_30));
        }
        else
        {
#line 782 "SequencePathModule.cs"
            csharp2cuda_temp_29 = false;
        }
        if (csharp2cuda_temp_29)
#line 783 "SequencePathModule.cs"
        {
#line 784 "SequencePathModule.cs"
            {
#line 784 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 785 "SequencePathModule.cs"
                    {
#line 786 "SequencePathModule.cs"
                        int csharp2cuda_temp_33 = (second)->count;
#line 786 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_33, 1));
#line 787 "SequencePathModule.cs"
                        int csharp2cuda_temp_34;
#line 787 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 787 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = low;
                        }
                        else
                        {
#line 787 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = 0;
                        }
#line 787 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_34;
#line 788 "SequencePathModule.cs"
                        int csharp2cuda_temp_35 = (first)->count;
#line 788 "SequencePathModule.cs"
                        int csharp2cuda_temp_36;
#line 788 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_35, 1))))
                        {
#line 788 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = output_index;
                        }
                        else
                        {
#line 788 "SequencePathModule.cs"
                            int csharp2cuda_temp_37 = (first)->count;
#line 788 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = csharp2cuda_i32_sub(csharp2cuda_temp_37, 1);
                        }
#line 788 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_36;
#line 789 "SequencePathModule.cs"
                        float sum = 0.0f;
#line 790 "SequencePathModule.cs"
                        {
#line 790 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 791 "SequencePathModule.cs"
#line 791 "SequencePathModule.cs"
                                float* csharp2cuda_temp_39 = &(sum);
#line 791 "SequencePathModule.cs"
                                float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 791 "SequencePathModule.cs"
                                float csharp2cuda_temp_41 = (a)[left];
#line 791 "SequencePathModule.cs"
                                float csharp2cuda_temp_42 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, __fmul_rn(csharp2cuda_temp_41, csharp2cuda_temp_42)));
#line 790 "SequencePathModule.cs"
                                int* csharp2cuda_temp_38 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                            }
                        }
#line 792 "SequencePathModule.cs"
#line 792 "SequencePathModule.cs"
                        float* csharp2cuda_temp_43 = &((result)[output_index]);
                        (*(csharp2cuda_temp_43) = sum);
                    }
#line 784 "SequencePathModule.cs"
                    int* csharp2cuda_temp_31 = &(output_index);
#line 784 "SequencePathModule.cs"
                    int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                    (*(csharp2cuda_temp_31) = csharp2cuda_i32_add(csharp2cuda_temp_32, blockDim.x));
                }
            }
        }
#line 795 "SequencePathModule.cs"
        __syncthreads();
    }
#line 798 "SequencePathModule.cs"
    switch (opcode)
    {
#line 800 "SequencePathModule.cs"
        case 0:
#line 801 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 802 "SequencePathModule.cs"
            {
#line 803 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (first)->count;
#line 803 "SequencePathModule.cs"
                int csharp2cuda_temp_45 = (second)->count;
#line 803 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_44, csharp2cuda_temp_45), 1);
#line 804 "SequencePathModule.cs"
                mathblocks_sequence_set_vector_shape(output, count);
#line 805 "SequencePathModule.cs"
#line 805 "SequencePathModule.cs"
                int csharp2cuda_temp_46 = (first)->count;
#line 805 "SequencePathModule.cs"
                bool csharp2cuda_temp_47;
#line 805 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_46) <= (0))))
                {
#line 805 "SequencePathModule.cs"
                    int csharp2cuda_temp_48 = (second)->count;
#line 805 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = ((csharp2cuda_temp_48) <= (0));
                }
                else
                {
#line 805 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = true;
                }
                if (csharp2cuda_temp_47)
                {
#line 806 "SequencePathModule.cs"
#line 806 "SequencePathModule.cs"
                    int* csharp2cuda_temp_49 = &((output)->valid);
                    (*(csharp2cuda_temp_49) = 0);
                }
#line 810 "SequencePathModule.cs"
                bool finite = true;
#line 811 "SequencePathModule.cs"
                {
#line 811 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 811 "SequencePathModule.cs"
                        bool csharp2cuda_temp_51 = (output)->valid;
#line 811 "SequencePathModule.cs"
                        bool csharp2cuda_temp_52;
#line 811 "SequencePathModule.cs"
                        if (csharp2cuda_temp_51)
                        {
#line 811 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = ((index) < (count));
                        }
                        else
                        {
#line 811 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = false;
                        }
                        if (!(csharp2cuda_temp_52))
                            break;
#line 812 "SequencePathModule.cs"
#line 812 "SequencePathModule.cs"
                        float csharp2cuda_temp_53 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_53))))
                        {
#line 813 "SequencePathModule.cs"
#line 813 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_54 = &(finite);
                            (*(csharp2cuda_temp_54) = false);
                        }
#line 811 "SequencePathModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 814 "SequencePathModule.cs"
                if (finite)
                {
#line 815 "SequencePathModule.cs"
                    break;
                }
#line 816 "SequencePathModule.cs"
                {
#line 816 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 816 "SequencePathModule.cs"
                        bool csharp2cuda_temp_56 = (output)->valid;
#line 816 "SequencePathModule.cs"
                        bool csharp2cuda_temp_57;
#line 816 "SequencePathModule.cs"
                        if (csharp2cuda_temp_56)
                        {
#line 816 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = ((index) < (count));
                        }
                        else
                        {
#line 816 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = false;
                        }
                        if (!(csharp2cuda_temp_57))
                            break;
#line 817 "SequencePathModule.cs"
#line 817 "SequencePathModule.cs"
                        float* csharp2cuda_temp_58 = &((result)[index]);
                        (*(csharp2cuda_temp_58) = 0.0f);
#line 816 "SequencePathModule.cs"
                        int* csharp2cuda_temp_55 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                    }
                }
#line 818 "SequencePathModule.cs"
                {
#line 818 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 818 "SequencePathModule.cs"
                        bool csharp2cuda_temp_60 = (output)->valid;
#line 818 "SequencePathModule.cs"
                        bool csharp2cuda_temp_61;
#line 818 "SequencePathModule.cs"
                        if (csharp2cuda_temp_60)
                        {
#line 818 "SequencePathModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
#line 818 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = ((left) < (csharp2cuda_temp_62));
                        }
                        else
                        {
#line 818 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = false;
                        }
                        if (!(csharp2cuda_temp_61))
                            break;
#line 819 "SequencePathModule.cs"
                        {
#line 820 "SequencePathModule.cs"
                            {
#line 820 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 820 "SequencePathModule.cs"
                                    int csharp2cuda_temp_64 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_64))))
                                        break;
#line 821 "SequencePathModule.cs"
                                    {
#line 822 "SequencePathModule.cs"
#line 822 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_65 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 822 "SequencePathModule.cs"
                                        float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
#line 822 "SequencePathModule.cs"
                                        float csharp2cuda_temp_67 = (a)[left];
#line 822 "SequencePathModule.cs"
                                        float csharp2cuda_temp_68 = (b)[right];
                                        (*(csharp2cuda_temp_65) = __fadd_rn(csharp2cuda_temp_66, __fmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68)));
#line 823 "SequencePathModule.cs"
#line 823 "SequencePathModule.cs"
                                        float csharp2cuda_temp_69 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_69))))
                                        {
#line 824 "SequencePathModule.cs"
#line 824 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_70 = &((output)->valid);
                                            (*(csharp2cuda_temp_70) = 0);
                                        }
                                    }
#line 820 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_63 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_63));
                                }
                            }
                        }
#line 818 "SequencePathModule.cs"
                        int* csharp2cuda_temp_59 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
            }
#line 828 "SequencePathModule.cs"
            break;
#line 829 "SequencePathModule.cs"
        case 1:
#line 830 "SequencePathModule.cs"
            {
#line 831 "SequencePathModule.cs"
                int lag = 0;
#line 832 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 833 "SequencePathModule.cs"
                {
#line 834 "SequencePathModule.cs"
#line 834 "SequencePathModule.cs"
                    float csharp2cuda_temp_71 = (second)->scalar_value;
#line 834 "SequencePathModule.cs"
                    int* csharp2cuda_temp_72 = &(lag);
#line 834 "SequencePathModule.cs"
                    bool csharp2cuda_temp_73 = mathblocks_sequence_positive_integer(csharp2cuda_temp_71, csharp2cuda_temp_72);
#line 834 "SequencePathModule.cs"
                    bool csharp2cuda_temp_74;
#line 834 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_73))))
                    {
#line 834 "SequencePathModule.cs"
                        int csharp2cuda_temp_75 = (first)->count;
#line 834 "SequencePathModule.cs"
                        csharp2cuda_temp_74 = ((lag) >= (csharp2cuda_temp_75));
                    }
                    else
                    {
#line 834 "SequencePathModule.cs"
                        csharp2cuda_temp_74 = true;
                    }
                    if (csharp2cuda_temp_74)
                    {
#line 835 "SequencePathModule.cs"
#line 835 "SequencePathModule.cs"
                        int* csharp2cuda_temp_76 = &((output)->valid);
                        (*(csharp2cuda_temp_76) = 0);
                    }
                    else
                    {
#line 837 "SequencePathModule.cs"
#line 837 "SequencePathModule.cs"
                        int csharp2cuda_temp_77 = (first)->count;
                        mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_77, lag));
                    }
#line 838 "SequencePathModule.cs"
#line 838 "SequencePathModule.cs"
                    float* csharp2cuda_temp_78 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_78) = ((float)(lag)));
                }
#line 840 "SequencePathModule.cs"
                __syncthreads();
#line 841 "SequencePathModule.cs"
#line 841 "SequencePathModule.cs"
                int* csharp2cuda_temp_79 = &(lag);
#line 841 "SequencePathModule.cs"
                float csharp2cuda_temp_80 = (output)->scalar_value;
                (*(csharp2cuda_temp_79) = csharp2cuda_f64_to_i32(csharp2cuda_temp_80));
#line 842 "SequencePathModule.cs"
                {
#line 842 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 842 "SequencePathModule.cs"
                        bool csharp2cuda_temp_83 = (output)->valid;
#line 842 "SequencePathModule.cs"
                        bool csharp2cuda_temp_84;
#line 842 "SequencePathModule.cs"
                        if (csharp2cuda_temp_83)
                        {
#line 842 "SequencePathModule.cs"
                            int csharp2cuda_temp_85 = (output)->count;
#line 842 "SequencePathModule.cs"
                            csharp2cuda_temp_84 = ((index) < (csharp2cuda_temp_85));
                        }
                        else
                        {
#line 842 "SequencePathModule.cs"
                            csharp2cuda_temp_84 = false;
                        }
                        if (!(csharp2cuda_temp_84))
                            break;
#line 843 "SequencePathModule.cs"
                        {
#line 844 "SequencePathModule.cs"
#line 844 "SequencePathModule.cs"
                            float* csharp2cuda_temp_86 = &((result)[index]);
#line 844 "SequencePathModule.cs"
                            float csharp2cuda_temp_87 = (a)[csharp2cuda_i32_add(index, lag)];
#line 844 "SequencePathModule.cs"
                            float csharp2cuda_temp_88 = (a)[index];
                            (*(csharp2cuda_temp_86) = __fsub_rn(csharp2cuda_temp_87, csharp2cuda_temp_88));
#line 845 "SequencePathModule.cs"
#line 845 "SequencePathModule.cs"
                            float csharp2cuda_temp_89 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_89))))
                            {
#line 845 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 842 "SequencePathModule.cs"
                        int* csharp2cuda_temp_81 = &(index);
#line 842 "SequencePathModule.cs"
                        int csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
                        (*(csharp2cuda_temp_81) = csharp2cuda_i32_add(csharp2cuda_temp_82, blockDim.x));
                    }
                }
#line 847 "SequencePathModule.cs"
                break;
            }
#line 849 "SequencePathModule.cs"
        case 2:
#line 850 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 851 "SequencePathModule.cs"
            {
#line 852 "SequencePathModule.cs"
                float alpha = (second)->scalar_value;
#line 853 "SequencePathModule.cs"
#line 853 "SequencePathModule.cs"
                int csharp2cuda_temp_90 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_90);
#line 854 "SequencePathModule.cs"
#line 854 "SequencePathModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 854 "SequencePathModule.cs"
                bool csharp2cuda_temp_92;
#line 854 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_91) <= (0))))
                {
#line 854 "SequencePathModule.cs"
                    bool csharp2cuda_temp_93;
#line 854 "SequencePathModule.cs"
                    if (((alpha) > (0.0f)))
                    {
#line 854 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = ((alpha) <= (1.0f));
                    }
                    else
                    {
#line 854 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
#line 854 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = (!(csharp2cuda_temp_93));
                }
                else
                {
#line 854 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
                {
#line 855 "SequencePathModule.cs"
#line 855 "SequencePathModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
                }
#line 856 "SequencePathModule.cs"
                if ((output)->valid)
#line 857 "SequencePathModule.cs"
                {
#line 858 "SequencePathModule.cs"
#line 858 "SequencePathModule.cs"
                    float* csharp2cuda_temp_95 = &((result)[0]);
#line 858 "SequencePathModule.cs"
                    float csharp2cuda_temp_96 = (a)[0];
                    (*(csharp2cuda_temp_95) = csharp2cuda_temp_96);
#line 859 "SequencePathModule.cs"
                    {
#line 859 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 859 "SequencePathModule.cs"
                            int csharp2cuda_temp_98 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_98))))
                                break;
#line 860 "SequencePathModule.cs"
                            {
#line 861 "SequencePathModule.cs"
#line 861 "SequencePathModule.cs"
                                float* csharp2cuda_temp_99 = &((result)[index]);
#line 861 "SequencePathModule.cs"
                                float csharp2cuda_temp_100 = (a)[index];
#line 861 "SequencePathModule.cs"
                                float csharp2cuda_temp_101 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_99) = __fadd_rn(__fmul_rn(alpha, csharp2cuda_temp_100), __fmul_rn(__fsub_rn(1.0f, alpha), csharp2cuda_temp_101)));
#line 862 "SequencePathModule.cs"
#line 862 "SequencePathModule.cs"
                                float csharp2cuda_temp_102 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_102))))
                                {
#line 863 "SequencePathModule.cs"
#line 863 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_103 = &((output)->valid);
                                    (*(csharp2cuda_temp_103) = 0);
                                }
                            }
#line 859 "SequencePathModule.cs"
                            int* csharp2cuda_temp_97 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
                        }
                    }
                }
            }
#line 867 "SequencePathModule.cs"
            break;
#line 868 "SequencePathModule.cs"
        case 3:
        case 6:
#line 870 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 871 "SequencePathModule.cs"
            {
#line 872 "SequencePathModule.cs"
                int width = 0;
#line 873 "SequencePathModule.cs"
#line 873 "SequencePathModule.cs"
                float csharp2cuda_temp_104 = (second)->scalar_value;
#line 873 "SequencePathModule.cs"
                int* csharp2cuda_temp_105 = &(width);
#line 873 "SequencePathModule.cs"
                bool csharp2cuda_temp_106 = mathblocks_sequence_positive_integer(csharp2cuda_temp_104, csharp2cuda_temp_105);
#line 873 "SequencePathModule.cs"
                bool csharp2cuda_temp_107;
#line 873 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_106))))
                {
#line 874 "SequencePathModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 873 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = ((width) > (csharp2cuda_temp_108));
                }
                else
                {
#line 873 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = true;
                }
#line 873 "SequencePathModule.cs"
                bool csharp2cuda_temp_109;
#line 873 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_107))
                {
#line 873 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 873 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = true;
                }
                if (csharp2cuda_temp_109)
#line 875 "SequencePathModule.cs"
                {
#line 876 "SequencePathModule.cs"
#line 876 "SequencePathModule.cs"
                    int* csharp2cuda_temp_110 = &((output)->valid);
                    (*(csharp2cuda_temp_110) = 0);
                }
                else
#line 879 "SequencePathModule.cs"
                {
#line 880 "SequencePathModule.cs"
#line 880 "SequencePathModule.cs"
                    int csharp2cuda_temp_111 = (first)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_111, width), 1));
#line 881 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 882 "SequencePathModule.cs"
                    int head = 0;
#line 883 "SequencePathModule.cs"
                    int tail = 0;
#line 884 "SequencePathModule.cs"
                    {
#line 884 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 884 "SequencePathModule.cs"
                            int csharp2cuda_temp_113 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_113))))
                                break;
#line 885 "SequencePathModule.cs"
                            {
#line 886 "SequencePathModule.cs"
                                while (true)
                                {
#line 886 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_114;
#line 886 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 886 "SequencePathModule.cs"
                                        int csharp2cuda_temp_115 = (deque)[head];
#line 886 "SequencePathModule.cs"
                                        csharp2cuda_temp_114 = ((csharp2cuda_temp_115) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 886 "SequencePathModule.cs"
                                        csharp2cuda_temp_114 = false;
                                    }
                                    if (!(csharp2cuda_temp_114))
                                        break;
#line 887 "SequencePathModule.cs"
#line 887 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_116 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                                }
#line 888 "SequencePathModule.cs"
                                while (true)
                                {
#line 888 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_117;
#line 888 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 888 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_118;
#line 888 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 889 "SequencePathModule.cs"
                                            int csharp2cuda_temp_119 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 889 "SequencePathModule.cs"
                                            float csharp2cuda_temp_120 = (a)[csharp2cuda_temp_119];
#line 889 "SequencePathModule.cs"
                                            float csharp2cuda_temp_121 = (a)[index];
#line 888 "SequencePathModule.cs"
                                            csharp2cuda_temp_118 = ((csharp2cuda_temp_120) >= (csharp2cuda_temp_121));
                                        }
                                        else
                                        {
#line 890 "SequencePathModule.cs"
                                            int csharp2cuda_temp_122 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 890 "SequencePathModule.cs"
                                            float csharp2cuda_temp_123 = (a)[csharp2cuda_temp_122];
#line 890 "SequencePathModule.cs"
                                            float csharp2cuda_temp_124 = (a)[index];
#line 888 "SequencePathModule.cs"
                                            csharp2cuda_temp_118 = ((csharp2cuda_temp_123) <= (csharp2cuda_temp_124));
                                        }
#line 888 "SequencePathModule.cs"
                                        csharp2cuda_temp_117 = csharp2cuda_temp_118;
                                    }
                                    else
                                    {
#line 888 "SequencePathModule.cs"
                                        csharp2cuda_temp_117 = false;
                                    }
                                    if (!(csharp2cuda_temp_117))
                                        break;
#line 891 "SequencePathModule.cs"
                                    {
#line 892 "SequencePathModule.cs"
#line 892 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_125 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_125));
                                    }
                                }
#line 894 "SequencePathModule.cs"
#line 894 "SequencePathModule.cs"
                                int* csharp2cuda_temp_126 = &(tail);
#line 894 "SequencePathModule.cs"
                                int csharp2cuda_temp_127 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_126));
#line 894 "SequencePathModule.cs"
                                int* csharp2cuda_temp_128 = &((deque)[csharp2cuda_temp_127]);
                                (*(csharp2cuda_temp_128) = index);
#line 895 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 896 "SequencePathModule.cs"
#line 896 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_129 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 896 "SequencePathModule.cs"
                                    int csharp2cuda_temp_130 = (deque)[head];
#line 896 "SequencePathModule.cs"
                                    float csharp2cuda_temp_131 = (a)[csharp2cuda_temp_130];
                                    (*(csharp2cuda_temp_129) = csharp2cuda_temp_131);
                                }
                            }
#line 884 "SequencePathModule.cs"
                            int* csharp2cuda_temp_112 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
                        }
                    }
                }
            }
#line 900 "SequencePathModule.cs"
            break;
#line 901 "SequencePathModule.cs"
        case 4:
        case 9:
#line 903 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 904 "SequencePathModule.cs"
            {
#line 905 "SequencePathModule.cs"
                int width = 0;
#line 906 "SequencePathModule.cs"
#line 906 "SequencePathModule.cs"
                float csharp2cuda_temp_132 = (second)->scalar_value;
#line 906 "SequencePathModule.cs"
                int* csharp2cuda_temp_133 = &(width);
#line 906 "SequencePathModule.cs"
                bool csharp2cuda_temp_134 = mathblocks_sequence_positive_integer(csharp2cuda_temp_132, csharp2cuda_temp_133);
#line 906 "SequencePathModule.cs"
                bool csharp2cuda_temp_135;
#line 906 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_134))))
                {
#line 906 "SequencePathModule.cs"
                    int csharp2cuda_temp_136 = (first)->count;
#line 906 "SequencePathModule.cs"
                    csharp2cuda_temp_135 = ((width) > (csharp2cuda_temp_136));
                }
                else
                {
#line 906 "SequencePathModule.cs"
                    csharp2cuda_temp_135 = true;
                }
                if (csharp2cuda_temp_135)
#line 907 "SequencePathModule.cs"
                {
#line 908 "SequencePathModule.cs"
#line 908 "SequencePathModule.cs"
                    int* csharp2cuda_temp_137 = &((output)->valid);
                    (*(csharp2cuda_temp_137) = 0);
                }
                else
#line 911 "SequencePathModule.cs"
                {
#line 912 "SequencePathModule.cs"
#line 912 "SequencePathModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_138, width), 1));
#line 913 "SequencePathModule.cs"
#line 913 "SequencePathModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_139, width, result);
#line 914 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 915 "SequencePathModule.cs"
                    {
#line 916 "SequencePathModule.cs"
                        float scale = __fdiv_rn(1.0f, ((float)(width)));
#line 917 "SequencePathModule.cs"
                        {
#line 917 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 917 "SequencePathModule.cs"
                                int csharp2cuda_temp_141 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_141))))
                                    break;
#line 918 "SequencePathModule.cs"
#line 918 "SequencePathModule.cs"
                                float* csharp2cuda_temp_142 = &((result)[index]);
#line 918 "SequencePathModule.cs"
                                float csharp2cuda_temp_143 = *(csharp2cuda_temp_142);
                                (*(csharp2cuda_temp_142) = __fmul_rn(csharp2cuda_temp_143, scale));
#line 917 "SequencePathModule.cs"
                                int* csharp2cuda_temp_140 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_140));
                            }
                        }
                    }
#line 920 "SequencePathModule.cs"
                    {
#line 920 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 920 "SequencePathModule.cs"
                            int csharp2cuda_temp_145 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_145))))
                                break;
#line 921 "SequencePathModule.cs"
#line 921 "SequencePathModule.cs"
                            float csharp2cuda_temp_146 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_146))))
                            {
#line 921 "SequencePathModule.cs"
#line 921 "SequencePathModule.cs"
                                int* csharp2cuda_temp_147 = &((output)->valid);
                                (*(csharp2cuda_temp_147) = 0);
                            }
#line 920 "SequencePathModule.cs"
                            int* csharp2cuda_temp_144 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
                        }
                    }
                }
            }
#line 924 "SequencePathModule.cs"
            break;
#line 925 "SequencePathModule.cs"
        case 5:
        case 7:
#line 927 "SequencePathModule.cs"
            {
#line 928 "SequencePathModule.cs"
                int width = 0;
#line 929 "SequencePathModule.cs"
                float probability = 0.0f;
#line 930 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 931 "SequencePathModule.cs"
                {
#line 932 "SequencePathModule.cs"
#line 932 "SequencePathModule.cs"
                    float* csharp2cuda_temp_148 = &(probability);
#line 932 "SequencePathModule.cs"
                    float csharp2cuda_temp_149;
#line 932 "SequencePathModule.cs"
                    if (((opcode) == (5)))
                    {
#line 932 "SequencePathModule.cs"
                        csharp2cuda_temp_149 = 0.5f;
                    }
                    else
                    {
#line 932 "SequencePathModule.cs"
                        csharp2cuda_temp_149 = (third)->scalar_value;
                    }
                    (*(csharp2cuda_temp_148) = csharp2cuda_temp_149);
#line 933 "SequencePathModule.cs"
#line 933 "SequencePathModule.cs"
                    float csharp2cuda_temp_150 = (second)->scalar_value;
#line 933 "SequencePathModule.cs"
                    int* csharp2cuda_temp_151 = &(width);
#line 933 "SequencePathModule.cs"
                    bool csharp2cuda_temp_152 = mathblocks_sequence_positive_integer(csharp2cuda_temp_150, csharp2cuda_temp_151);
#line 933 "SequencePathModule.cs"
                    bool csharp2cuda_temp_153;
#line 933 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_152))))
                    {
#line 934 "SequencePathModule.cs"
                        int csharp2cuda_temp_154 = (first)->count;
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_153 = ((width) > (csharp2cuda_temp_154));
                    }
                    else
                    {
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_153 = true;
                    }
#line 933 "SequencePathModule.cs"
                    bool csharp2cuda_temp_155;
#line 933 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_153))
                    {
#line 934 "SequencePathModule.cs"
                        bool csharp2cuda_temp_156;
#line 934 "SequencePathModule.cs"
                        if (((probability) >= (0.0f)))
                        {
#line 934 "SequencePathModule.cs"
                            csharp2cuda_temp_156 = ((probability) <= (1.0f));
                        }
                        else
                        {
#line 934 "SequencePathModule.cs"
                            csharp2cuda_temp_156 = false;
                        }
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_155 = (!(csharp2cuda_temp_156));
                    }
                    else
                    {
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_155 = true;
                    }
#line 933 "SequencePathModule.cs"
                    bool csharp2cuda_temp_157;
#line 933 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_155))
                    {
#line 935 "SequencePathModule.cs"
                        bool csharp2cuda_temp_158;
#line 935 "SequencePathModule.cs"
                        if (((width) > (1)))
                        {
#line 935 "SequencePathModule.cs"
                            csharp2cuda_temp_158 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 935 "SequencePathModule.cs"
                            csharp2cuda_temp_158 = false;
                        }
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = csharp2cuda_temp_158;
                    }
                    else
                    {
#line 933 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = true;
                    }
                    if (csharp2cuda_temp_157)
#line 936 "SequencePathModule.cs"
                    {
#line 937 "SequencePathModule.cs"
#line 937 "SequencePathModule.cs"
                        int* csharp2cuda_temp_159 = &((output)->valid);
                        (*(csharp2cuda_temp_159) = 0);
                    }
                    else
#line 940 "SequencePathModule.cs"
                    {
#line 941 "SequencePathModule.cs"
#line 941 "SequencePathModule.cs"
                        int csharp2cuda_temp_160 = (first)->count;
                        mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_160, width), 1));
                    }
#line 943 "SequencePathModule.cs"
#line 943 "SequencePathModule.cs"
                    float* csharp2cuda_temp_161 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_161) = probability);
#line 944 "SequencePathModule.cs"
#line 944 "SequencePathModule.cs"
                    int* csharp2cuda_temp_162 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_162) = width);
                }
#line 946 "SequencePathModule.cs"
                __syncthreads();
#line 947 "SequencePathModule.cs"
#line 947 "SequencePathModule.cs"
                int* csharp2cuda_temp_163 = &(width);
#line 947 "SequencePathModule.cs"
                int csharp2cuda_temp_164 = (output)->boolean_value;
                (*(csharp2cuda_temp_163) = csharp2cuda_temp_164);
#line 948 "SequencePathModule.cs"
#line 948 "SequencePathModule.cs"
                float* csharp2cuda_temp_165 = &(probability);
#line 948 "SequencePathModule.cs"
                float csharp2cuda_temp_166 = (output)->scalar_value;
                (*(csharp2cuda_temp_165) = csharp2cuda_temp_166);
#line 950 "SequencePathModule.cs"
                __syncthreads();
#line 951 "SequencePathModule.cs"
#line 951 "SequencePathModule.cs"
                bool csharp2cuda_temp_167 = (output)->valid;
                if ((!(csharp2cuda_temp_167)))
                {
#line 952 "SequencePathModule.cs"
                    break;
                }
#line 953 "SequencePathModule.cs"
                if (((width) == (1)))
#line 954 "SequencePathModule.cs"
                {
#line 955 "SequencePathModule.cs"
                    {
#line 955 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 955 "SequencePathModule.cs"
                            int csharp2cuda_temp_170 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_170))))
                                break;
#line 956 "SequencePathModule.cs"
#line 956 "SequencePathModule.cs"
                            float* csharp2cuda_temp_171 = &((result)[index]);
#line 956 "SequencePathModule.cs"
                            float csharp2cuda_temp_172 = (a)[index];
                            (*(csharp2cuda_temp_171) = csharp2cuda_temp_172);
#line 955 "SequencePathModule.cs"
                            int* csharp2cuda_temp_168 = &(index);
#line 955 "SequencePathModule.cs"
                            int csharp2cuda_temp_169 = *(csharp2cuda_temp_168);
                            (*(csharp2cuda_temp_168) = csharp2cuda_i32_add(csharp2cuda_temp_169, blockDim.x));
                        }
                    }
#line 957 "SequencePathModule.cs"
                    __syncthreads();
#line 958 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 959 "SequencePathModule.cs"
                    {
#line 960 "SequencePathModule.cs"
#line 960 "SequencePathModule.cs"
                        float* csharp2cuda_temp_173 = &((output)->scalar_value);
#line 960 "SequencePathModule.cs"
                        int csharp2cuda_temp_174 = (first)->count;
                        (*(csharp2cuda_temp_173) = ((float)(csharp2cuda_temp_174)));
#line 961 "SequencePathModule.cs"
#line 961 "SequencePathModule.cs"
                        int* csharp2cuda_temp_175 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_175) = 0);
                    }
#line 963 "SequencePathModule.cs"
                    break;
                }
#line 965 "SequencePathModule.cs"
#line 965 "SequencePathModule.cs"
                bool csharp2cuda_temp_176;
#line 965 "SequencePathModule.cs"
                if (!(((probability) == (0.0f))))
                {
#line 965 "SequencePathModule.cs"
                    csharp2cuda_temp_176 = ((probability) == (1.0f));
                }
                else
                {
#line 965 "SequencePathModule.cs"
                    csharp2cuda_temp_176 = true;
                }
                if (csharp2cuda_temp_176)
#line 966 "SequencePathModule.cs"
                {
#line 967 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 968 "SequencePathModule.cs"
                    {
#line 969 "SequencePathModule.cs"
#line 971 "SequencePathModule.cs"
                        int csharp2cuda_temp_177 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_177, width, result, ((int*)(scratch)), ((probability) == (0.0f)));
#line 976 "SequencePathModule.cs"
#line 976 "SequencePathModule.cs"
                        float* csharp2cuda_temp_178 = &((output)->scalar_value);
#line 977 "SequencePathModule.cs"
                        int csharp2cuda_temp_179 = (first)->count;
#line 977 "SequencePathModule.cs"
                        int csharp2cuda_temp_180 = (output)->count;
                        (*(csharp2cuda_temp_178) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_179)), ((long long)(3))), ((long long)(csharp2cuda_temp_180))))));
#line 978 "SequencePathModule.cs"
#line 978 "SequencePathModule.cs"
                        int* csharp2cuda_temp_181 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_181) = 0);
                    }
#line 980 "SequencePathModule.cs"
                    __syncthreads();
#line 981 "SequencePathModule.cs"
                    break;
                }
#line 984 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 985 "SequencePathModule.cs"
#line 987 "SequencePathModule.cs"
                int csharp2cuda_temp_182 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_182, order_scratch, output);
#line 990 "SequencePathModule.cs"
#line 990 "SequencePathModule.cs"
                bool csharp2cuda_temp_183 = (output)->valid;
                if ((!(csharp2cuda_temp_183)))
                {
#line 991 "SequencePathModule.cs"
                    break;
                }
#line 992 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 993 "SequencePathModule.cs"
                int csharp2cuda_temp_184 = (first)->count;
#line 993 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_184);
#line 994 "SequencePathModule.cs"
                int csharp2cuda_temp_185 = (first)->count;
#line 994 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_185)));
#line 995 "SequencePathModule.cs"
                int csharp2cuda_temp_186 = (first)->count;
#line 995 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_186);
#line 996 "SequencePathModule.cs"
                int csharp2cuda_temp_187 = (first)->count;
#line 996 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_187);
#line 997 "SequencePathModule.cs"
                int csharp2cuda_temp_188 = (first)->count;
#line 997 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_188);
#line 998 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 999 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 1000 "SequencePathModule.cs"
                int csharp2cuda_temp_189 = (first)->count;
#line 1000 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_189);
#line 1001 "SequencePathModule.cs"
                float quantile_position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 1002 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floorf(quantile_position));
#line 1003 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceilf(quantile_position));
#line 1004 "SequencePathModule.cs"
                float weight = __fsub_rn(quantile_position, ((float)(lower_index)));
#line 1006 "SequencePathModule.cs"
#line 1006 "SequencePathModule.cs"
                int csharp2cuda_temp_190 = (output)->count;
                if (((csharp2cuda_temp_190) == (1)))
#line 1007 "SequencePathModule.cs"
                {
#line 1008 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1009 "SequencePathModule.cs"
                    {
#line 1010 "SequencePathModule.cs"
                        int csharp2cuda_temp_191 = (first_indexes)[lower_index];
#line 1010 "SequencePathModule.cs"
                        float lower_value = (a)[csharp2cuda_temp_191];
#line 1011 "SequencePathModule.cs"
                        int csharp2cuda_temp_192 = (first_indexes)[upper_index];
#line 1011 "SequencePathModule.cs"
                        float upper_value = (a)[csharp2cuda_temp_192];
#line 1012 "SequencePathModule.cs"
#line 1012 "SequencePathModule.cs"
                        float* csharp2cuda_temp_193 = &((result)[0]);
                        (*(csharp2cuda_temp_193) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1013 "SequencePathModule.cs"
#line 1013 "SequencePathModule.cs"
                        int* csharp2cuda_temp_194 = &((output)->valid);
#line 1013 "SequencePathModule.cs"
                        float csharp2cuda_temp_195 = (result)[0];
                        (*(csharp2cuda_temp_194) = isfinite(csharp2cuda_temp_195));
#line 1014 "SequencePathModule.cs"
#line 1014 "SequencePathModule.cs"
                        float* csharp2cuda_temp_196 = &((output)->scalar_value);
#line 1014 "SequencePathModule.cs"
                        int csharp2cuda_temp_197 = (first)->count;
                        (*(csharp2cuda_temp_196) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_197)), ((long long)(64))), ((long long)(2))))));
#line 1015 "SequencePathModule.cs"
#line 1015 "SequencePathModule.cs"
                        int* csharp2cuda_temp_198 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_198) = 64);
                    }
#line 1017 "SequencePathModule.cs"
                    __syncthreads();
#line 1018 "SequencePathModule.cs"
                    break;
                }
#line 1021 "SequencePathModule.cs"
                {
#line 1021 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 1021 "SequencePathModule.cs"
                        int csharp2cuda_temp_201 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_201))))
                            break;
#line 1022 "SequencePathModule.cs"
                        {
#line 1023 "SequencePathModule.cs"
#line 1023 "SequencePathModule.cs"
                            int* csharp2cuda_temp_202 = &((positions)[index]);
                            (*(csharp2cuda_temp_202) = csharp2cuda_i32_neg(1));
#line 1024 "SequencePathModule.cs"
#line 1024 "SequencePathModule.cs"
                            int* csharp2cuda_temp_203 = &((kinds)[index]);
                            (*(csharp2cuda_temp_203) = csharp2cuda_i32_neg(1));
                        }
#line 1021 "SequencePathModule.cs"
                        int* csharp2cuda_temp_199 = &(index);
#line 1021 "SequencePathModule.cs"
                        int csharp2cuda_temp_200 = *(csharp2cuda_temp_199);
                        (*(csharp2cuda_temp_199) = csharp2cuda_i32_add(csharp2cuda_temp_200, blockDim.x));
                    }
                }
#line 1026 "SequencePathModule.cs"
                __syncthreads();
#line 1027 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1028 "SequencePathModule.cs"
                {
#line 1029 "SequencePathModule.cs"
                    int lower_count = 0;
#line 1030 "SequencePathModule.cs"
                    int upper_count = 0;
#line 1031 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 1032 "SequencePathModule.cs"
                    {
#line 1032 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 1033 "SequencePathModule.cs"
                            {
#line 1034 "SequencePathModule.cs"
#line 1034 "SequencePathModule.cs"
                                bool csharp2cuda_temp_205;
#line 1034 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 1034 "SequencePathModule.cs"
                                    csharp2cuda_temp_205 = ((upper_count) == (0));
                                }
                                else
                                {
#line 1034 "SequencePathModule.cs"
                                    csharp2cuda_temp_205 = false;
                                }
                                if (csharp2cuda_temp_205)
#line 1035 "SequencePathModule.cs"
                                {
#line 1036 "SequencePathModule.cs"
#line 1038 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_206 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_206, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 1046 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 1047 "SequencePathModule.cs"
                                    {
#line 1048 "SequencePathModule.cs"
#line 1050 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_207 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_207, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 1058 "SequencePathModule.cs"
#line 1058 "SequencePathModule.cs"
                                        int csharp2cuda_temp_208 = (ranks)[index];
#line 1058 "SequencePathModule.cs"
                                        int csharp2cuda_temp_209 = (lower_heap)[0];
#line 1058 "SequencePathModule.cs"
                                        int csharp2cuda_temp_210 = (ranks)[csharp2cuda_temp_209];
                                        if (((csharp2cuda_temp_208) <= (csharp2cuda_temp_210)))
#line 1059 "SequencePathModule.cs"
                                        {
#line 1060 "SequencePathModule.cs"
#line 1062 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_211 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_211, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 1071 "SequencePathModule.cs"
                                        {
#line 1072 "SequencePathModule.cs"
#line 1074 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_212 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_212, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 1082 "SequencePathModule.cs"
                                int csharp2cuda_temp_213;
#line 1082 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 1082 "SequencePathModule.cs"
                                    csharp2cuda_temp_213 = target_lower_count;
                                }
                                else
                                {
#line 1082 "SequencePathModule.cs"
                                    csharp2cuda_temp_213 = csharp2cuda_i32_add(index, 1);
                                }
#line 1082 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_213;
#line 1085 "SequencePathModule.cs"
#line 1087 "SequencePathModule.cs"
                                int* csharp2cuda_temp_214 = &(lower_count);
#line 1089 "SequencePathModule.cs"
                                int* csharp2cuda_temp_215 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_214, upper_heap, csharp2cuda_temp_215, active_target, positions, kinds, ranks);
                            }
#line 1032 "SequencePathModule.cs"
                            int* csharp2cuda_temp_204 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_204));
                        }
                    }
#line 1095 "SequencePathModule.cs"
                    {
#line 1095 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1095 "SequencePathModule.cs"
                            int csharp2cuda_temp_217 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_217))))
                                break;
#line 1096 "SequencePathModule.cs"
                            {
#line 1097 "SequencePathModule.cs"
                                int csharp2cuda_temp_218 = (lower_heap)[0];
#line 1097 "SequencePathModule.cs"
                                float lower_value = (a)[csharp2cuda_temp_218];
#line 1098 "SequencePathModule.cs"
                                float csharp2cuda_temp_219;
#line 1098 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 1098 "SequencePathModule.cs"
                                    csharp2cuda_temp_219 = lower_value;
                                }
                                else
                                {
#line 1100 "SequencePathModule.cs"
                                    int csharp2cuda_temp_220 = (upper_heap)[0];
#line 1098 "SequencePathModule.cs"
                                    csharp2cuda_temp_219 = (a)[csharp2cuda_temp_220];
                                }
#line 1098 "SequencePathModule.cs"
                                float upper_value = csharp2cuda_temp_219;
#line 1101 "SequencePathModule.cs"
#line 1101 "SequencePathModule.cs"
                                float* csharp2cuda_temp_221 = &((result)[start]);
                                (*(csharp2cuda_temp_221) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1102 "SequencePathModule.cs"
#line 1102 "SequencePathModule.cs"
                                float csharp2cuda_temp_222 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_222))))
#line 1103 "SequencePathModule.cs"
                                {
#line 1104 "SequencePathModule.cs"
#line 1104 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_223 = &((output)->valid);
                                    (*(csharp2cuda_temp_223) = 0);
#line 1105 "SequencePathModule.cs"
                                    break;
                                }
#line 1107 "SequencePathModule.cs"
#line 1107 "SequencePathModule.cs"
                                int csharp2cuda_temp_224 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_224)))
                                {
#line 1108 "SequencePathModule.cs"
                                    break;
                                }
#line 1109 "SequencePathModule.cs"
                                int outgoing = start;
#line 1110 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 1111 "SequencePathModule.cs"
#line 1111 "SequencePathModule.cs"
                                int csharp2cuda_temp_225 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_225) == (0)))
#line 1112 "SequencePathModule.cs"
                                {
#line 1113 "SequencePathModule.cs"
#line 1115 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_226 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_226, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 1123 "SequencePathModule.cs"
                                {
#line 1124 "SequencePathModule.cs"
#line 1126 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_227 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_227, outgoing, positions, kinds, ranks, false);
                                }
#line 1133 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 1134 "SequencePathModule.cs"
                                {
#line 1135 "SequencePathModule.cs"
#line 1137 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_228 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_228, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 1145 "SequencePathModule.cs"
#line 1145 "SequencePathModule.cs"
                                    int csharp2cuda_temp_229 = (ranks)[incoming];
#line 1145 "SequencePathModule.cs"
                                    int csharp2cuda_temp_230 = (lower_heap)[0];
#line 1145 "SequencePathModule.cs"
                                    int csharp2cuda_temp_231 = (ranks)[csharp2cuda_temp_230];
                                    if (((csharp2cuda_temp_229) <= (csharp2cuda_temp_231)))
#line 1146 "SequencePathModule.cs"
                                    {
#line 1147 "SequencePathModule.cs"
#line 1149 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_232 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_232, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 1158 "SequencePathModule.cs"
                                    {
#line 1159 "SequencePathModule.cs"
#line 1161 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_233 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_233, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 1169 "SequencePathModule.cs"
#line 1171 "SequencePathModule.cs"
                                int* csharp2cuda_temp_234 = &(lower_count);
#line 1173 "SequencePathModule.cs"
                                int* csharp2cuda_temp_235 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_234, upper_heap, csharp2cuda_temp_235, target_lower_count, positions, kinds, ranks);
                            }
#line 1095 "SequencePathModule.cs"
                            int* csharp2cuda_temp_216 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_216));
                        }
                    }
#line 1179 "SequencePathModule.cs"
                    int heap_height = 1;
#line 1180 "SequencePathModule.cs"
                    {
#line 1180 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 1181 "SequencePathModule.cs"
#line 1181 "SequencePathModule.cs"
                            int* csharp2cuda_temp_237 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
#line 1180 "SequencePathModule.cs"
                            int* csharp2cuda_temp_236 = &(value);
                            (*(csharp2cuda_temp_236) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 1183 "SequencePathModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
#line 1182 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_238, width))))), ((long long)(heap_height)));
#line 1184 "SequencePathModule.cs"
                    int csharp2cuda_temp_239 = (output)->count;
#line 1184 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_239)), ((long long)(2)));
#line 1185 "SequencePathModule.cs"
#line 1185 "SequencePathModule.cs"
                    float* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 1186 "SequencePathModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
                    (*(csharp2cuda_temp_240) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_241)), ((long long)(64))), heap_bound), selection_bound))));
#line 1187 "SequencePathModule.cs"
#line 1187 "SequencePathModule.cs"
                    int* csharp2cuda_temp_242 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_242) = 64);
                }
#line 1189 "SequencePathModule.cs"
                __syncthreads();
#line 1190 "SequencePathModule.cs"
                break;
            }
#line 1192 "SequencePathModule.cs"
        case 8:
        case 10:
#line 1194 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1195 "SequencePathModule.cs"
            {
#line 1196 "SequencePathModule.cs"
                int width = 0;
#line 1197 "SequencePathModule.cs"
#line 1197 "SequencePathModule.cs"
                float csharp2cuda_temp_243 = (second)->scalar_value;
#line 1197 "SequencePathModule.cs"
                int* csharp2cuda_temp_244 = &(width);
#line 1197 "SequencePathModule.cs"
                bool csharp2cuda_temp_245 = mathblocks_sequence_positive_integer(csharp2cuda_temp_243, csharp2cuda_temp_244);
#line 1197 "SequencePathModule.cs"
                bool csharp2cuda_temp_246;
#line 1197 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_245))))
                {
#line 1197 "SequencePathModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
#line 1197 "SequencePathModule.cs"
                    csharp2cuda_temp_246 = ((width) > (csharp2cuda_temp_247));
                }
                else
                {
#line 1197 "SequencePathModule.cs"
                    csharp2cuda_temp_246 = true;
                }
                if (csharp2cuda_temp_246)
#line 1198 "SequencePathModule.cs"
                {
#line 1199 "SequencePathModule.cs"
#line 1199 "SequencePathModule.cs"
                    int* csharp2cuda_temp_248 = &((output)->valid);
                    (*(csharp2cuda_temp_248) = 0);
                }
                else
#line 1202 "SequencePathModule.cs"
                {
#line 1203 "SequencePathModule.cs"
#line 1203 "SequencePathModule.cs"
                    int csharp2cuda_temp_249 = (first)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_249, width), 1));
#line 1204 "SequencePathModule.cs"
                    {
#line 1204 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1204 "SequencePathModule.cs"
                            int csharp2cuda_temp_251 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_251))))
                                break;
#line 1205 "SequencePathModule.cs"
                            {
#line 1206 "SequencePathModule.cs"
                                float mean = 0.0f;
#line 1207 "SequencePathModule.cs"
                                {
#line 1207 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1208 "SequencePathModule.cs"
#line 1208 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_253 = &(mean);
#line 1208 "SequencePathModule.cs"
                                        float csharp2cuda_temp_254 = *(csharp2cuda_temp_253);
#line 1208 "SequencePathModule.cs"
                                        float csharp2cuda_temp_255 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_253) = __fadd_rn(csharp2cuda_temp_254, csharp2cuda_temp_255));
#line 1207 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_252 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_252));
                                    }
                                }
#line 1209 "SequencePathModule.cs"
#line 1209 "SequencePathModule.cs"
                                float* csharp2cuda_temp_256 = &(mean);
#line 1209 "SequencePathModule.cs"
                                float csharp2cuda_temp_257 = *(csharp2cuda_temp_256);
                                (*(csharp2cuda_temp_256) = __fdiv_rn(csharp2cuda_temp_257, ((float)(width))));
#line 1210 "SequencePathModule.cs"
                                float sum_squares = 0.0f;
#line 1211 "SequencePathModule.cs"
                                {
#line 1211 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1212 "SequencePathModule.cs"
                                        {
#line 1213 "SequencePathModule.cs"
                                            float csharp2cuda_temp_259 = (a)[csharp2cuda_i32_add(start, index)];
#line 1213 "SequencePathModule.cs"
                                            float difference = __fsub_rn(csharp2cuda_temp_259, mean);
#line 1214 "SequencePathModule.cs"
#line 1214 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_260 = &(sum_squares);
#line 1214 "SequencePathModule.cs"
                                            float csharp2cuda_temp_261 = *(csharp2cuda_temp_260);
                                            (*(csharp2cuda_temp_260) = __fadd_rn(csharp2cuda_temp_261, __fmul_rn(difference, difference)));
                                        }
#line 1211 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_258 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_258));
                                    }
                                }
#line 1216 "SequencePathModule.cs"
                                float csharp2cuda_temp_262 = __fdiv_rn(sum_squares, ((float)(width)));
#line 1216 "SequencePathModule.cs"
                                float deviation = mathblocks_square_root(csharp2cuda_temp_262);
#line 1217 "SequencePathModule.cs"
#line 1217 "SequencePathModule.cs"
                                float* csharp2cuda_temp_263 = &((result)[start]);
#line 1217 "SequencePathModule.cs"
                                float csharp2cuda_temp_264;
#line 1217 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 1217 "SequencePathModule.cs"
                                    csharp2cuda_temp_264 = deviation;
                                }
                                else
                                {
#line 1217 "SequencePathModule.cs"
                                    csharp2cuda_temp_264 = __fmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_263) = csharp2cuda_temp_264);
#line 1218 "SequencePathModule.cs"
#line 1218 "SequencePathModule.cs"
                                float csharp2cuda_temp_265 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_265))))
                                {
#line 1219 "SequencePathModule.cs"
#line 1219 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_266 = &((output)->valid);
                                    (*(csharp2cuda_temp_266) = 0);
                                }
                            }
#line 1204 "SequencePathModule.cs"
                            int* csharp2cuda_temp_250 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_250));
                        }
                    }
                }
            }
#line 1223 "SequencePathModule.cs"
            break;
#line 1224 "SequencePathModule.cs"
        case 11:
#line 1225 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1226 "SequencePathModule.cs"
            {
#line 1227 "SequencePathModule.cs"
#line 1227 "SequencePathModule.cs"
                int csharp2cuda_temp_267 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_267);
#line 1228 "SequencePathModule.cs"
#line 1228 "SequencePathModule.cs"
                int csharp2cuda_temp_268 = (first)->count;
#line 1228 "SequencePathModule.cs"
                bool csharp2cuda_temp_269;
#line 1228 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_268)))))
                {
#line 1228 "SequencePathModule.cs"
                    csharp2cuda_temp_269 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1228 "SequencePathModule.cs"
                    csharp2cuda_temp_269 = true;
                }
                if (csharp2cuda_temp_269)
#line 1229 "SequencePathModule.cs"
                {
#line 1230 "SequencePathModule.cs"
#line 1230 "SequencePathModule.cs"
                    int* csharp2cuda_temp_270 = &((output)->valid);
                    (*(csharp2cuda_temp_270) = 0);
                }
                else
#line 1233 "SequencePathModule.cs"
                {
#line 1234 "SequencePathModule.cs"
                    {
#line 1234 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1234 "SequencePathModule.cs"
                            int csharp2cuda_temp_272 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_272))))
                                break;
#line 1235 "SequencePathModule.cs"
#line 1235 "SequencePathModule.cs"
                            float* csharp2cuda_temp_273 = &((result)[index]);
#line 1235 "SequencePathModule.cs"
                            float csharp2cuda_temp_274 = (a)[index];
                            (*(csharp2cuda_temp_273) = csharp2cuda_temp_274);
#line 1234 "SequencePathModule.cs"
                            int* csharp2cuda_temp_271 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_271));
                        }
                    }
#line 1236 "SequencePathModule.cs"
                    int length = (first)->count;
#line 1237 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(2.0f));
#line 1238 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 1239 "SequencePathModule.cs"
                        {
#line 1240 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 1241 "SequencePathModule.cs"
                            {
#line 1241 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 1242 "SequencePathModule.cs"
                                    {
#line 1243 "SequencePathModule.cs"
#line 1243 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_276 = &((scratch)[index]);
#line 1243 "SequencePathModule.cs"
                                        float csharp2cuda_temp_277 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1243 "SequencePathModule.cs"
                                        float csharp2cuda_temp_278 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_276) = __fmul_rn(__fadd_rn(csharp2cuda_temp_277, csharp2cuda_temp_278), scale));
#line 1244 "SequencePathModule.cs"
#line 1244 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_279 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 1244 "SequencePathModule.cs"
                                        float csharp2cuda_temp_280 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1244 "SequencePathModule.cs"
                                        float csharp2cuda_temp_281 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_279) = __fmul_rn(__fsub_rn(csharp2cuda_temp_280, csharp2cuda_temp_281), scale));
                                    }
#line 1241 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_275 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                                }
                            }
#line 1246 "SequencePathModule.cs"
                            {
#line 1246 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 1247 "SequencePathModule.cs"
#line 1247 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_283 = &((result)[index]);
#line 1247 "SequencePathModule.cs"
                                    float csharp2cuda_temp_284 = (scratch)[index];
                                    (*(csharp2cuda_temp_283) = csharp2cuda_temp_284);
#line 1246 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_282 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_282));
                                }
                            }
#line 1248 "SequencePathModule.cs"
#line 1248 "SequencePathModule.cs"
                            int* csharp2cuda_temp_285 = &(length);
                            (*(csharp2cuda_temp_285) = half);
                        }
                    }
#line 1250 "SequencePathModule.cs"
                    {
#line 1250 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1250 "SequencePathModule.cs"
                            int csharp2cuda_temp_287 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_287))))
                                break;
#line 1251 "SequencePathModule.cs"
#line 1251 "SequencePathModule.cs"
                            float csharp2cuda_temp_288 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_288))))
                            {
#line 1251 "SequencePathModule.cs"
#line 1251 "SequencePathModule.cs"
                                int* csharp2cuda_temp_289 = &((output)->valid);
                                (*(csharp2cuda_temp_289) = 0);
                            }
#line 1250 "SequencePathModule.cs"
                            int* csharp2cuda_temp_286 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_286));
                        }
                    }
                }
            }
#line 1254 "SequencePathModule.cs"
            break;
#line 1255 "SequencePathModule.cs"
        case 12:
#line 1256 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1257 "SequencePathModule.cs"
            {
#line 1258 "SequencePathModule.cs"
#line 1258 "SequencePathModule.cs"
                int csharp2cuda_temp_290 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_290);
#line 1259 "SequencePathModule.cs"
#line 1259 "SequencePathModule.cs"
                int csharp2cuda_temp_291 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_291))))
#line 1260 "SequencePathModule.cs"
                {
#line 1261 "SequencePathModule.cs"
#line 1261 "SequencePathModule.cs"
                    int* csharp2cuda_temp_292 = &((output)->valid);
                    (*(csharp2cuda_temp_292) = 0);
                }
                else
#line 1264 "SequencePathModule.cs"
                {
#line 1265 "SequencePathModule.cs"
                    {
#line 1265 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1265 "SequencePathModule.cs"
                            int csharp2cuda_temp_294 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_294))))
                                break;
#line 1266 "SequencePathModule.cs"
#line 1266 "SequencePathModule.cs"
                            float* csharp2cuda_temp_295 = &((result)[index]);
#line 1266 "SequencePathModule.cs"
                            float csharp2cuda_temp_296 = (a)[index];
                            (*(csharp2cuda_temp_295) = csharp2cuda_temp_296);
#line 1265 "SequencePathModule.cs"
                            int* csharp2cuda_temp_293 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_293));
                        }
                    }
#line 1267 "SequencePathModule.cs"
                    {
#line 1267 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 1267 "SequencePathModule.cs"
                            int csharp2cuda_temp_299 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_299))))
                                break;
#line 1268 "SequencePathModule.cs"
                            {
#line 1269 "SequencePathModule.cs"
                                {
#line 1269 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 1269 "SequencePathModule.cs"
                                        int csharp2cuda_temp_302 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_302))))
                                            break;
#line 1270 "SequencePathModule.cs"
                                        {
#line 1271 "SequencePathModule.cs"
                                            {
#line 1271 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 1272 "SequencePathModule.cs"
                                                    {
#line 1273 "SequencePathModule.cs"
                                                        float left = (result)[csharp2cuda_i32_add(start, offset)];
#line 1274 "SequencePathModule.cs"
                                                        float right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 1275 "SequencePathModule.cs"
#line 1275 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_304 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_304) = __fadd_rn(left, right));
#line 1276 "SequencePathModule.cs"
#line 1276 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_305 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_305) = __fsub_rn(left, right));
                                                    }
#line 1271 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_303 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
                                                }
                                            }
                                        }
#line 1269 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_300 = &(start);
#line 1269 "SequencePathModule.cs"
                                        int csharp2cuda_temp_301 = *(csharp2cuda_temp_300);
                                        (*(csharp2cuda_temp_300) = csharp2cuda_i32_add(csharp2cuda_temp_301, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 1267 "SequencePathModule.cs"
                            int* csharp2cuda_temp_297 = &(width);
#line 1267 "SequencePathModule.cs"
                            int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
                            (*(csharp2cuda_temp_297) = csharp2cuda_i32_mul(csharp2cuda_temp_298, 2));
                        }
                    }
#line 1280 "SequencePathModule.cs"
                    int csharp2cuda_temp_306 = (first)->count;
#line 1280 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(((float)(csharp2cuda_temp_306))));
#line 1281 "SequencePathModule.cs"
                    {
#line 1281 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1281 "SequencePathModule.cs"
                            int csharp2cuda_temp_308 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_308))))
                                break;
#line 1282 "SequencePathModule.cs"
                            {
#line 1283 "SequencePathModule.cs"
#line 1283 "SequencePathModule.cs"
                                float* csharp2cuda_temp_309 = &((result)[index]);
#line 1283 "SequencePathModule.cs"
                                float csharp2cuda_temp_310 = *(csharp2cuda_temp_309);
                                (*(csharp2cuda_temp_309) = __fmul_rn(csharp2cuda_temp_310, scale));
#line 1284 "SequencePathModule.cs"
#line 1284 "SequencePathModule.cs"
                                float csharp2cuda_temp_311 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_311))))
                                {
#line 1284 "SequencePathModule.cs"
#line 1284 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_312 = &((output)->valid);
                                    (*(csharp2cuda_temp_312) = 0);
                                }
                            }
#line 1281 "SequencePathModule.cs"
                            int* csharp2cuda_temp_307 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                        }
                    }
                }
            }
#line 1288 "SequencePathModule.cs"
            break;
#line 1289 "SequencePathModule.cs"
        case 13:
#line 1290 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1291 "SequencePathModule.cs"
            {
#line 1292 "SequencePathModule.cs"
#line 1292 "SequencePathModule.cs"
                int csharp2cuda_temp_313 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_313);
#line 1293 "SequencePathModule.cs"
                float sum = 0.0f;
#line 1294 "SequencePathModule.cs"
                {
#line 1294 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1294 "SequencePathModule.cs"
                        int csharp2cuda_temp_315 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_315))))
                            break;
#line 1295 "SequencePathModule.cs"
                        {
#line 1296 "SequencePathModule.cs"
#line 1296 "SequencePathModule.cs"
                            float* csharp2cuda_temp_316 = &(sum);
#line 1296 "SequencePathModule.cs"
                            float csharp2cuda_temp_317 = *(csharp2cuda_temp_316);
#line 1296 "SequencePathModule.cs"
                            float csharp2cuda_temp_318 = (a)[index];
#line 1296 "SequencePathModule.cs"
                            float csharp2cuda_temp_319 = (second)->scalar_value;
                            (*(csharp2cuda_temp_316) = __fadd_rn(csharp2cuda_temp_317, __fsub_rn(csharp2cuda_temp_318, csharp2cuda_temp_319)));
#line 1297 "SequencePathModule.cs"
#line 1297 "SequencePathModule.cs"
                            float* csharp2cuda_temp_320 = &((result)[index]);
                            (*(csharp2cuda_temp_320) = sum);
#line 1298 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 1299 "SequencePathModule.cs"
#line 1299 "SequencePathModule.cs"
                                int* csharp2cuda_temp_321 = &((output)->valid);
                                (*(csharp2cuda_temp_321) = 0);
                            }
                        }
#line 1294 "SequencePathModule.cs"
                        int* csharp2cuda_temp_314 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_314));
                    }
                }
            }
#line 1302 "SequencePathModule.cs"
            break;
#line 1303 "SequencePathModule.cs"
        case 14:
#line 1304 "SequencePathModule.cs"
            {
#line 1305 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 1306 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 1307 "SequencePathModule.cs"
#line 1307 "SequencePathModule.cs"
                bool csharp2cuda_temp_322;
#line 1307 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 1307 "SequencePathModule.cs"
                    csharp2cuda_temp_322 = ((columns_count) <= (0));
                }
                else
                {
#line 1307 "SequencePathModule.cs"
                    csharp2cuda_temp_322 = true;
                }
#line 1307 "SequencePathModule.cs"
                bool csharp2cuda_temp_323;
#line 1307 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_322))
                {
#line 1307 "SequencePathModule.cs"
                    csharp2cuda_temp_323 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1307 "SequencePathModule.cs"
                    csharp2cuda_temp_323 = true;
                }
                if (csharp2cuda_temp_323)
#line 1308 "SequencePathModule.cs"
                {
#line 1309 "SequencePathModule.cs"
                    __syncthreads();
#line 1310 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1311 "SequencePathModule.cs"
#line 1311 "SequencePathModule.cs"
                        int* csharp2cuda_temp_324 = &((output)->valid);
                        (*(csharp2cuda_temp_324) = 0);
                    }
#line 1312 "SequencePathModule.cs"
                    break;
                }
#line 1315 "SequencePathModule.cs"
                float* diagonal_even = scratch;
#line 1316 "SequencePathModule.cs"
                float* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 1317 "SequencePathModule.cs"
                {
#line 1317 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 1318 "SequencePathModule.cs"
                        {
#line 1319 "SequencePathModule.cs"
                            float* csharp2cuda_temp_326;
#line 1319 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1319 "SequencePathModule.cs"
                                csharp2cuda_temp_326 = diagonal_even;
                            }
                            else
                            {
#line 1319 "SequencePathModule.cs"
                                csharp2cuda_temp_326 = diagonal_odd;
                            }
#line 1319 "SequencePathModule.cs"
                            float* older = csharp2cuda_temp_326;
#line 1320 "SequencePathModule.cs"
                            float* csharp2cuda_temp_327;
#line 1320 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1320 "SequencePathModule.cs"
                                csharp2cuda_temp_327 = diagonal_odd;
                            }
                            else
                            {
#line 1320 "SequencePathModule.cs"
                                csharp2cuda_temp_327 = diagonal_even;
                            }
#line 1320 "SequencePathModule.cs"
                            float* newer = csharp2cuda_temp_327;
#line 1321 "SequencePathModule.cs"
                            int csharp2cuda_temp_328;
#line 1321 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 1321 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 1321 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = 1;
                            }
#line 1321 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_328;
#line 1322 "SequencePathModule.cs"
                            int csharp2cuda_temp_329;
#line 1322 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 1322 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = columns_count;
                            }
                            else
                            {
#line 1322 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 1322 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_329;
#line 1323 "SequencePathModule.cs"
                            {
#line 1323 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 1324 "SequencePathModule.cs"
                                    {
#line 1325 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 1326 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 1327 "SequencePathModule.cs"
                                        float value = 0.0f;
#line 1328 "SequencePathModule.cs"
                                        if (active)
#line 1329 "SequencePathModule.cs"
                                        {
#line 1330 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 1331 "SequencePathModule.cs"
                                            float csharp2cuda_temp_332;
#line 1331 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 1331 "SequencePathModule.cs"
                                                csharp2cuda_temp_332 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1331 "SequencePathModule.cs"
                                                csharp2cuda_temp_332 = (newer)[right];
                                            }
#line 1331 "SequencePathModule.cs"
                                            float above = csharp2cuda_temp_332;
#line 1332 "SequencePathModule.cs"
                                            float csharp2cuda_temp_333;
#line 1332 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 1332 "SequencePathModule.cs"
                                                csharp2cuda_temp_333 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1332 "SequencePathModule.cs"
                                                csharp2cuda_temp_333 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1332 "SequencePathModule.cs"
                                            float before = csharp2cuda_temp_333;
#line 1333 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_334;
#line 1333 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 1333 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = ((right) == (1));
                                            }
                                            else
                                            {
#line 1333 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = true;
                                            }
#line 1333 "SequencePathModule.cs"
                                            float csharp2cuda_temp_335;
#line 1333 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_334)
                                            {
#line 1334 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_336;
#line 1334 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 1334 "SequencePathModule.cs"
                                                    csharp2cuda_temp_336 = ((right) == (1));
                                                }
                                                else
                                                {
#line 1334 "SequencePathModule.cs"
                                                    csharp2cuda_temp_336 = false;
                                                }
#line 1334 "SequencePathModule.cs"
                                                float csharp2cuda_temp_337;
#line 1334 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_336)
                                                {
#line 1334 "SequencePathModule.cs"
                                                    csharp2cuda_temp_337 = 0.0f;
                                                }
                                                else
                                                {
#line 1334 "SequencePathModule.cs"
                                                    csharp2cuda_temp_337 = mathblocks_positive_infinity();
                                                }
#line 1333 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = csharp2cuda_temp_337;
                                            }
                                            else
                                            {
#line 1333 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1333 "SequencePathModule.cs"
                                            float corner = csharp2cuda_temp_335;
#line 1336 "SequencePathModule.cs"
                                            float csharp2cuda_temp_338;
#line 1336 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 1336 "SequencePathModule.cs"
                                                csharp2cuda_temp_338 = above;
                                            }
                                            else
                                            {
#line 1336 "SequencePathModule.cs"
                                                csharp2cuda_temp_338 = before;
                                            }
#line 1336 "SequencePathModule.cs"
                                            float minimum = csharp2cuda_temp_338;
#line 1337 "SequencePathModule.cs"
#line 1337 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_339 = &(minimum);
#line 1337 "SequencePathModule.cs"
                                            float csharp2cuda_temp_340;
#line 1337 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 1337 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = minimum;
                                            }
                                            else
                                            {
#line 1337 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = corner;
                                            }
                                            (*(csharp2cuda_temp_339) = csharp2cuda_temp_340);
#line 1338 "SequencePathModule.cs"
#line 1338 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_341 = &(value);
#line 1338 "SequencePathModule.cs"
                                            float csharp2cuda_temp_342 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 1338 "SequencePathModule.cs"
                                            float csharp2cuda_temp_343 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_341) = __fadd_rn(fabsf(__fsub_rn(csharp2cuda_temp_342, csharp2cuda_temp_343)), minimum));
                                        }
#line 1340 "SequencePathModule.cs"
                                        __syncthreads();
#line 1341 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 1342 "SequencePathModule.cs"
#line 1342 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_344 = &((older)[right]);
                                            (*(csharp2cuda_temp_344) = value);
                                        }
#line 1343 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 1323 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_330 = &(top);
#line 1323 "SequencePathModule.cs"
                                    int csharp2cuda_temp_331 = *(csharp2cuda_temp_330);
                                    (*(csharp2cuda_temp_330) = csharp2cuda_i32_sub(csharp2cuda_temp_331, blockDim.x));
                                }
                            }
                        }
#line 1317 "SequencePathModule.cs"
                        int* csharp2cuda_temp_325 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_325));
                    }
                }
#line 1347 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1348 "SequencePathModule.cs"
                {
#line 1349 "SequencePathModule.cs"
                    float* csharp2cuda_temp_345;
#line 1349 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 1349 "SequencePathModule.cs"
                        csharp2cuda_temp_345 = diagonal_even;
                    }
                    else
                    {
#line 1349 "SequencePathModule.cs"
                        csharp2cuda_temp_345 = diagonal_odd;
                    }
#line 1349 "SequencePathModule.cs"
                    float* last = csharp2cuda_temp_345;
#line 1350 "SequencePathModule.cs"
#line 1350 "SequencePathModule.cs"
                    float* csharp2cuda_temp_346 = &((output)->scalar_value);
#line 1350 "SequencePathModule.cs"
                    float csharp2cuda_temp_347 = (last)[columns_count];
                    (*(csharp2cuda_temp_346) = csharp2cuda_temp_347);
#line 1351 "SequencePathModule.cs"
#line 1351 "SequencePathModule.cs"
                    float csharp2cuda_temp_348 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_348))))
                    {
#line 1352 "SequencePathModule.cs"
#line 1352 "SequencePathModule.cs"
                        int* csharp2cuda_temp_349 = &((output)->valid);
                        (*(csharp2cuda_temp_349) = 0);
                    }
                }
            }
#line 1355 "SequencePathModule.cs"
            break;
#line 1356 "SequencePathModule.cs"
        case 15:
#line 1357 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1358 "SequencePathModule.cs"
            {
#line 1359 "SequencePathModule.cs"
#line 1359 "SequencePathModule.cs"
                float* csharp2cuda_temp_350 = &((output)->scalar_value);
#line 1361 "SequencePathModule.cs"
                int csharp2cuda_temp_351 = (first)->count;
#line 1362 "SequencePathModule.cs"
                float csharp2cuda_temp_352 = (second)->scalar_value;
#line 1363 "SequencePathModule.cs"
                int csharp2cuda_temp_353 = (third)->boolean_value;
#line 1359 "SequencePathModule.cs"
                float csharp2cuda_temp_354 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_351, csharp2cuda_temp_352, ((csharp2cuda_temp_353) != (0)));
                (*(csharp2cuda_temp_350) = csharp2cuda_temp_354);
            }
#line 1365 "SequencePathModule.cs"
            break;
#line 1366 "SequencePathModule.cs"
        case 16:
#line 1367 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1368 "SequencePathModule.cs"
            {
#line 1369 "SequencePathModule.cs"
                float lower = (second)->scalar_value;
#line 1370 "SequencePathModule.cs"
                float upper = (third)->scalar_value;
#line 1371 "SequencePathModule.cs"
#line 1371 "SequencePathModule.cs"
                int csharp2cuda_temp_355 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_355);
#line 1372 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1373 "SequencePathModule.cs"
                {
#line 1374 "SequencePathModule.cs"
#line 1374 "SequencePathModule.cs"
                    int* csharp2cuda_temp_356 = &((output)->valid);
                    (*(csharp2cuda_temp_356) = 0);
                }
                else
#line 1377 "SequencePathModule.cs"
                {
#line 1378 "SequencePathModule.cs"
                    float state = 0.0f;
#line 1379 "SequencePathModule.cs"
                    {
#line 1379 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1379 "SequencePathModule.cs"
                            int csharp2cuda_temp_358 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_358))))
                                break;
#line 1380 "SequencePathModule.cs"
                            {
#line 1381 "SequencePathModule.cs"
#line 1381 "SequencePathModule.cs"
                                float csharp2cuda_temp_359 = (a)[index];
                                if (((csharp2cuda_temp_359) >= (upper)))
                                {
#line 1382 "SequencePathModule.cs"
#line 1382 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_360 = &(state);
                                    (*(csharp2cuda_temp_360) = 1.0f);
                                }
                                else
                                {
#line 1383 "SequencePathModule.cs"
#line 1383 "SequencePathModule.cs"
                                    float csharp2cuda_temp_361 = (a)[index];
                                    if (((csharp2cuda_temp_361) <= (lower)))
                                    {
#line 1384 "SequencePathModule.cs"
#line 1384 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_362 = &(state);
                                        (*(csharp2cuda_temp_362) = (-(1.0f)));
                                    }
                                }
#line 1385 "SequencePathModule.cs"
#line 1385 "SequencePathModule.cs"
                                float* csharp2cuda_temp_363 = &((result)[index]);
                                (*(csharp2cuda_temp_363) = state);
                            }
#line 1379 "SequencePathModule.cs"
                            int* csharp2cuda_temp_357 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_357));
                        }
                    }
                }
            }
#line 1389 "SequencePathModule.cs"
            break;
#line 1390 "SequencePathModule.cs"
        case 17:
#line 1391 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1392 "SequencePathModule.cs"
            {
#line 1393 "SequencePathModule.cs"
                int csharp2cuda_temp_364 = (first)->count;
#line 1393 "SequencePathModule.cs"
                int csharp2cuda_temp_365;
#line 1393 "SequencePathModule.cs"
                if (((csharp2cuda_temp_364) == (0)))
                {
#line 1393 "SequencePathModule.cs"
                    csharp2cuda_temp_365 = 0;
                }
                else
                {
#line 1393 "SequencePathModule.cs"
                    int csharp2cuda_temp_366 = (first)->count;
#line 1393 "SequencePathModule.cs"
                    csharp2cuda_temp_365 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_366), 1);
                }
#line 1393 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_365;
#line 1394 "SequencePathModule.cs"
                mathblocks_sequence_set_matrix_shape(output, rows, 2);
#line 1395 "SequencePathModule.cs"
#line 1395 "SequencePathModule.cs"
                int csharp2cuda_temp_367 = (first)->count;
                if (((csharp2cuda_temp_367) <= (0)))
#line 1396 "SequencePathModule.cs"
                {
#line 1397 "SequencePathModule.cs"
#line 1397 "SequencePathModule.cs"
                    int* csharp2cuda_temp_368 = &((output)->valid);
                    (*(csharp2cuda_temp_368) = 0);
                }
                else
#line 1400 "SequencePathModule.cs"
                {
#line 1401 "SequencePathModule.cs"
#line 1401 "SequencePathModule.cs"
                    float* csharp2cuda_temp_369 = &((result)[0]);
#line 1401 "SequencePathModule.cs"
                    float csharp2cuda_temp_370 = (a)[0];
                    (*(csharp2cuda_temp_369) = csharp2cuda_temp_370);
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                    float* csharp2cuda_temp_371 = &((result)[1]);
#line 1402 "SequencePathModule.cs"
                    float csharp2cuda_temp_372 = (a)[0];
                    (*(csharp2cuda_temp_371) = csharp2cuda_temp_372);
#line 1403 "SequencePathModule.cs"
                    int row = 0;
#line 1404 "SequencePathModule.cs"
                    {
#line 1404 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1404 "SequencePathModule.cs"
                            int csharp2cuda_temp_374 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_374))))
                                break;
#line 1405 "SequencePathModule.cs"
                            {
#line 1406 "SequencePathModule.cs"
#line 1406 "SequencePathModule.cs"
                                int* csharp2cuda_temp_375 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_375));
#line 1407 "SequencePathModule.cs"
#line 1407 "SequencePathModule.cs"
                                float* csharp2cuda_temp_376 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1407 "SequencePathModule.cs"
                                float csharp2cuda_temp_377 = (a)[index];
                                (*(csharp2cuda_temp_376) = csharp2cuda_temp_377);
#line 1408 "SequencePathModule.cs"
#line 1408 "SequencePathModule.cs"
                                float* csharp2cuda_temp_378 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1408 "SequencePathModule.cs"
                                float csharp2cuda_temp_379 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_378) = csharp2cuda_temp_379);
#line 1409 "SequencePathModule.cs"
#line 1409 "SequencePathModule.cs"
                                int* csharp2cuda_temp_380 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_380));
#line 1410 "SequencePathModule.cs"
#line 1410 "SequencePathModule.cs"
                                float* csharp2cuda_temp_381 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1410 "SequencePathModule.cs"
                                float csharp2cuda_temp_382 = (a)[index];
                                (*(csharp2cuda_temp_381) = csharp2cuda_temp_382);
#line 1411 "SequencePathModule.cs"
#line 1411 "SequencePathModule.cs"
                                float* csharp2cuda_temp_383 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1411 "SequencePathModule.cs"
                                float csharp2cuda_temp_384 = (a)[index];
                                (*(csharp2cuda_temp_383) = csharp2cuda_temp_384);
                            }
#line 1404 "SequencePathModule.cs"
                            int* csharp2cuda_temp_373 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_373));
                        }
                    }
                }
            }
#line 1415 "SequencePathModule.cs"
            break;
#line 1416 "SequencePathModule.cs"
        case 18:
#line 1417 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1418 "SequencePathModule.cs"
#line 1418 "SequencePathModule.cs"
                float* csharp2cuda_temp_385 = &((output)->scalar_value);
#line 1418 "SequencePathModule.cs"
                int csharp2cuda_temp_386 = (first)->count;
#line 1418 "SequencePathModule.cs"
                float csharp2cuda_temp_387 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_386);
                (*(csharp2cuda_temp_385) = csharp2cuda_temp_387);
            }
#line 1419 "SequencePathModule.cs"
            break;
#line 1420 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1422 "SequencePathModule.cs"
#line 1422 "SequencePathModule.cs"
            bool csharp2cuda_temp_388;
#line 1422 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1423 "SequencePathModule.cs"
                int csharp2cuda_temp_389 = (first)->count;
#line 1423 "SequencePathModule.cs"
                float* csharp2cuda_temp_390 = &((output)->scalar_value);
#line 1423 "SequencePathModule.cs"
                bool csharp2cuda_temp_391 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_389, ((opcode) == (20)), csharp2cuda_temp_390);
#line 1422 "SequencePathModule.cs"
                csharp2cuda_temp_388 = (!(csharp2cuda_temp_391));
            }
            else
            {
#line 1422 "SequencePathModule.cs"
                csharp2cuda_temp_388 = false;
            }
            if (csharp2cuda_temp_388)
            {
#line 1424 "SequencePathModule.cs"
#line 1424 "SequencePathModule.cs"
                int* csharp2cuda_temp_392 = &((output)->valid);
                (*(csharp2cuda_temp_392) = 0);
            }
#line 1425 "SequencePathModule.cs"
            break;
#line 1426 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1429 "SequencePathModule.cs"
#line 1429 "SequencePathModule.cs"
            bool csharp2cuda_temp_393;
#line 1429 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1432 "SequencePathModule.cs"
                int csharp2cuda_temp_394 = (first)->count;
#line 1433 "SequencePathModule.cs"
                float csharp2cuda_temp_395;
#line 1433 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 1433 "SequencePathModule.cs"
                    csharp2cuda_temp_395 = 2.0f;
                }
                else
                {
#line 1433 "SequencePathModule.cs"
                    float csharp2cuda_temp_396;
#line 1433 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 1433 "SequencePathModule.cs"
                        csharp2cuda_temp_396 = 1.0f;
                    }
                    else
                    {
#line 1433 "SequencePathModule.cs"
                        csharp2cuda_temp_396 = (second)->scalar_value;
                    }
#line 1433 "SequencePathModule.cs"
                    csharp2cuda_temp_395 = csharp2cuda_temp_396;
                }
#line 1435 "SequencePathModule.cs"
                float* csharp2cuda_temp_397 = &((output)->scalar_value);
#line 1430 "SequencePathModule.cs"
                bool csharp2cuda_temp_398 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_394, csharp2cuda_temp_395, ((opcode) == (29)), csharp2cuda_temp_397);
#line 1429 "SequencePathModule.cs"
                csharp2cuda_temp_393 = (!(csharp2cuda_temp_398));
            }
            else
            {
#line 1429 "SequencePathModule.cs"
                csharp2cuda_temp_393 = false;
            }
            if (csharp2cuda_temp_393)
            {
#line 1436 "SequencePathModule.cs"
#line 1436 "SequencePathModule.cs"
                int* csharp2cuda_temp_399 = &((output)->valid);
                (*(csharp2cuda_temp_399) = 0);
            }
#line 1437 "SequencePathModule.cs"
            break;
#line 1438 "SequencePathModule.cs"
        case 23:
#line 1439 "SequencePathModule.cs"
#line 1439 "SequencePathModule.cs"
            bool csharp2cuda_temp_400;
#line 1439 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1442 "SequencePathModule.cs"
                int csharp2cuda_temp_401 = (first)->count;
#line 1443 "SequencePathModule.cs"
                float csharp2cuda_temp_402 = (second)->scalar_value;
#line 1444 "SequencePathModule.cs"
                float* csharp2cuda_temp_403 = &((output)->scalar_value);
#line 1440 "SequencePathModule.cs"
                bool csharp2cuda_temp_404 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_401, csharp2cuda_temp_402, csharp2cuda_temp_403);
#line 1439 "SequencePathModule.cs"
                csharp2cuda_temp_400 = (!(csharp2cuda_temp_404));
            }
            else
            {
#line 1439 "SequencePathModule.cs"
                csharp2cuda_temp_400 = false;
            }
            if (csharp2cuda_temp_400)
            {
#line 1445 "SequencePathModule.cs"
#line 1445 "SequencePathModule.cs"
                int* csharp2cuda_temp_405 = &((output)->valid);
                (*(csharp2cuda_temp_405) = 0);
            }
#line 1446 "SequencePathModule.cs"
            break;
#line 1447 "SequencePathModule.cs"
        case 24:
#line 1448 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1449 "SequencePathModule.cs"
            {
#line 1450 "SequencePathModule.cs"
#line 1450 "SequencePathModule.cs"
                int csharp2cuda_temp_406 = (first)->count;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_406);
#line 1451 "SequencePathModule.cs"
#line 1451 "SequencePathModule.cs"
                int csharp2cuda_temp_407 = (first)->count;
                if (((csharp2cuda_temp_407) <= (0)))
#line 1452 "SequencePathModule.cs"
                {
#line 1453 "SequencePathModule.cs"
#line 1453 "SequencePathModule.cs"
                    int* csharp2cuda_temp_408 = &((output)->valid);
                    (*(csharp2cuda_temp_408) = 0);
                }
                else
#line 1456 "SequencePathModule.cs"
                {
#line 1457 "SequencePathModule.cs"
                    float cumulative = 0.0f;
#line 1458 "SequencePathModule.cs"
                    float minimum = 0.0f;
#line 1459 "SequencePathModule.cs"
                    {
#line 1459 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1459 "SequencePathModule.cs"
                            int csharp2cuda_temp_410 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_410))))
                                break;
#line 1460 "SequencePathModule.cs"
                            {
#line 1461 "SequencePathModule.cs"
#line 1461 "SequencePathModule.cs"
                                float* csharp2cuda_temp_411 = &(cumulative);
#line 1461 "SequencePathModule.cs"
                                float csharp2cuda_temp_412 = *(csharp2cuda_temp_411);
#line 1461 "SequencePathModule.cs"
                                float csharp2cuda_temp_413 = (a)[index];
                                (*(csharp2cuda_temp_411) = __fadd_rn(csharp2cuda_temp_412, csharp2cuda_temp_413));
#line 1462 "SequencePathModule.cs"
#line 1462 "SequencePathModule.cs"
                                float* csharp2cuda_temp_414 = &(minimum);
#line 1462 "SequencePathModule.cs"
                                float csharp2cuda_temp_415;
#line 1462 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1462 "SequencePathModule.cs"
                                    csharp2cuda_temp_415 = minimum;
                                }
                                else
                                {
#line 1462 "SequencePathModule.cs"
                                    csharp2cuda_temp_415 = cumulative;
                                }
                                (*(csharp2cuda_temp_414) = csharp2cuda_temp_415);
#line 1463 "SequencePathModule.cs"
#line 1463 "SequencePathModule.cs"
                                float* csharp2cuda_temp_416 = &((result)[index]);
                                (*(csharp2cuda_temp_416) = __fsub_rn(cumulative, minimum));
#line 1464 "SequencePathModule.cs"
#line 1464 "SequencePathModule.cs"
                                float csharp2cuda_temp_417 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_417))))
                                {
#line 1465 "SequencePathModule.cs"
#line 1465 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_418 = &((output)->valid);
                                    (*(csharp2cuda_temp_418) = 0);
                                }
                            }
#line 1459 "SequencePathModule.cs"
                            int* csharp2cuda_temp_409 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_409));
                        }
                    }
                }
            }
#line 1469 "SequencePathModule.cs"
            break;
#line 1470 "SequencePathModule.cs"
        case 25:
#line 1471 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1472 "SequencePathModule.cs"
            {
#line 1473 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_419 = (output)->data_pointer;
#line 1473 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_419));
#line 1474 "SequencePathModule.cs"
#line 1474 "SequencePathModule.cs"
                int csharp2cuda_temp_420 = (first)->count;
                if (((csharp2cuda_temp_420) == (0)))
#line 1475 "SequencePathModule.cs"
                {
#line 1476 "SequencePathModule.cs"
#line 1476 "SequencePathModule.cs"
                    int* csharp2cuda_temp_421 = &((output)->count);
                    (*(csharp2cuda_temp_421) = 0);
#line 1477 "SequencePathModule.cs"
#line 1477 "SequencePathModule.cs"
                    int* csharp2cuda_temp_422 = &((output)->rows);
                    (*(csharp2cuda_temp_422) = 0);
                }
                else
#line 1480 "SequencePathModule.cs"
                {
#line 1481 "SequencePathModule.cs"
                    int start = 0;
#line 1482 "SequencePathModule.cs"
                    int count = 0;
#line 1483 "SequencePathModule.cs"
                    {
#line 1483 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1483 "SequencePathModule.cs"
                            int csharp2cuda_temp_424 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_424))))
                                break;
#line 1484 "SequencePathModule.cs"
                            {
#line 1485 "SequencePathModule.cs"
#line 1485 "SequencePathModule.cs"
                                int csharp2cuda_temp_425 = (first)->count;
#line 1485 "SequencePathModule.cs"
                                bool csharp2cuda_temp_426;
#line 1485 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_425)))
                                {
#line 1485 "SequencePathModule.cs"
                                    float csharp2cuda_temp_427 = (a)[index];
#line 1485 "SequencePathModule.cs"
                                    float csharp2cuda_temp_428 = (a)[start];
#line 1485 "SequencePathModule.cs"
                                    csharp2cuda_temp_426 = ((csharp2cuda_temp_427) == (csharp2cuda_temp_428));
                                }
                                else
                                {
#line 1485 "SequencePathModule.cs"
                                    csharp2cuda_temp_426 = false;
                                }
                                if (csharp2cuda_temp_426)
                                {
#line 1486 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_34;
                                }
#line 1487 "SequencePathModule.cs"
#line 1487 "SequencePathModule.cs"
                                int csharp2cuda_temp_429 = (output)->capacity;
                                if (((count) >= (csharp2cuda_temp_429)))
#line 1488 "SequencePathModule.cs"
                                {
#line 1489 "SequencePathModule.cs"
#line 1489 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_430 = &((output)->count);
#line 1489 "SequencePathModule.cs"
                                    int csharp2cuda_temp_431 = (output)->capacity;
#line 1489 "SequencePathModule.cs"
                                    int csharp2cuda_temp_432;
#line 1489 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_431) == (2147483647)))
                                    {
#line 1489 "SequencePathModule.cs"
                                        csharp2cuda_temp_432 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1491 "SequencePathModule.cs"
                                        int csharp2cuda_temp_433 = (output)->capacity;
#line 1489 "SequencePathModule.cs"
                                        csharp2cuda_temp_432 = csharp2cuda_i32_add(csharp2cuda_temp_433, 1);
                                    }
                                    (*(csharp2cuda_temp_430) = csharp2cuda_temp_432);
#line 1492 "SequencePathModule.cs"
#line 1492 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_434 = &((output)->rows);
#line 1492 "SequencePathModule.cs"
                                    int csharp2cuda_temp_435 = (output)->count;
                                    (*(csharp2cuda_temp_434) = csharp2cuda_temp_435);
#line 1493 "SequencePathModule.cs"
#line 1493 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_436 = &((output)->valid);
                                    (*(csharp2cuda_temp_436) = 0);
#line 1494 "SequencePathModule.cs"
                                    break;
                                }
#line 1496 "SequencePathModule.cs"
#line 1496 "SequencePathModule.cs"
                                int* csharp2cuda_temp_437 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_437) = start);
#line 1497 "SequencePathModule.cs"
#line 1497 "SequencePathModule.cs"
                                int* csharp2cuda_temp_438 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_438) = csharp2cuda_i32_sub(index, start));
#line 1498 "SequencePathModule.cs"
#line 1498 "SequencePathModule.cs"
                                float* csharp2cuda_temp_439 = &(((runs)[count]).value);
#line 1498 "SequencePathModule.cs"
                                float csharp2cuda_temp_440 = (a)[start];
                                (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
#line 1499 "SequencePathModule.cs"
#line 1499 "SequencePathModule.cs"
                                int* csharp2cuda_temp_441 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_441));
#line 1500 "SequencePathModule.cs"
#line 1500 "SequencePathModule.cs"
                                int* csharp2cuda_temp_442 = &(start);
                                (*(csharp2cuda_temp_442) = index);
                            }
                            csharp2cuda_for_continue_34:
#line 1483 "SequencePathModule.cs"
                            int* csharp2cuda_temp_423 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_423));
                        }
                    }
#line 1502 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1503 "SequencePathModule.cs"
                    {
#line 1504 "SequencePathModule.cs"
#line 1504 "SequencePathModule.cs"
                        int* csharp2cuda_temp_443 = &((output)->count);
                        (*(csharp2cuda_temp_443) = count);
#line 1505 "SequencePathModule.cs"
#line 1505 "SequencePathModule.cs"
                        int* csharp2cuda_temp_444 = &((output)->rows);
                        (*(csharp2cuda_temp_444) = count);
                    }
                }
            }
#line 1509 "SequencePathModule.cs"
            break;
#line 1510 "SequencePathModule.cs"
        case 26:
#line 1511 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1512 "SequencePathModule.cs"
            {
#line 1513 "SequencePathModule.cs"
#line 1513 "SequencePathModule.cs"
                int csharp2cuda_temp_445 = (first)->columns;
                mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_445);
#line 1514 "SequencePathModule.cs"
#line 1514 "SequencePathModule.cs"
                int csharp2cuda_temp_446 = (first)->rows;
                if (((csharp2cuda_temp_446) <= (0)))
#line 1515 "SequencePathModule.cs"
                {
#line 1516 "SequencePathModule.cs"
#line 1516 "SequencePathModule.cs"
                    int* csharp2cuda_temp_447 = &((output)->valid);
                    (*(csharp2cuda_temp_447) = 0);
                }
                else
#line 1519 "SequencePathModule.cs"
                {
#line 1520 "SequencePathModule.cs"
                    {
#line 1520 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1520 "SequencePathModule.cs"
                            int csharp2cuda_temp_449 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_449))))
                                break;
#line 1521 "SequencePathModule.cs"
                            {
#line 1522 "SequencePathModule.cs"
#line 1522 "SequencePathModule.cs"
                                float* csharp2cuda_temp_450 = &((result)[column]);
#line 1522 "SequencePathModule.cs"
                                int csharp2cuda_temp_451 = (first)->rows;
#line 1522 "SequencePathModule.cs"
                                int csharp2cuda_temp_452 = (first)->columns;
#line 1522 "SequencePathModule.cs"
                                float csharp2cuda_temp_453 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_451, 1), csharp2cuda_temp_452), column)];
#line 1522 "SequencePathModule.cs"
                                float csharp2cuda_temp_454 = (a)[column];
                                (*(csharp2cuda_temp_450) = __fsub_rn(csharp2cuda_temp_453, csharp2cuda_temp_454));
#line 1523 "SequencePathModule.cs"
#line 1523 "SequencePathModule.cs"
                                float csharp2cuda_temp_455 = (result)[column];
                                if ((!(isfinite(csharp2cuda_temp_455))))
                                {
#line 1523 "SequencePathModule.cs"
#line 1523 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_456 = &((output)->valid);
                                    (*(csharp2cuda_temp_456) = 0);
                                }
                            }
#line 1520 "SequencePathModule.cs"
                            int* csharp2cuda_temp_448 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
                        }
                    }
                }
            }
#line 1527 "SequencePathModule.cs"
            break;
#line 1528 "SequencePathModule.cs"
        case 27:
#line 1529 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1530 "SequencePathModule.cs"
            {
#line 1531 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1532 "SequencePathModule.cs"
                int count = csharp2cuda_i32_mul(csharp2cuda_i32_mul(dimension, dimension), dimension);
#line 1533 "SequencePathModule.cs"
                mathblocks_sequence_set_vector_shape(output, count);
#line 1534 "SequencePathModule.cs"
#line 1534 "SequencePathModule.cs"
                int csharp2cuda_temp_457 = (first)->rows;
#line 1534 "SequencePathModule.cs"
                bool csharp2cuda_temp_458;
#line 1534 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_457) < (1))))
                {
#line 1534 "SequencePathModule.cs"
                    csharp2cuda_temp_458 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1534 "SequencePathModule.cs"
                    csharp2cuda_temp_458 = true;
                }
                if (csharp2cuda_temp_458)
#line 1535 "SequencePathModule.cs"
                {
#line 1536 "SequencePathModule.cs"
#line 1536 "SequencePathModule.cs"
                    int* csharp2cuda_temp_459 = &((output)->valid);
                    (*(csharp2cuda_temp_459) = 0);
                }
                else
#line 1539 "SequencePathModule.cs"
                {
#line 1540 "SequencePathModule.cs"
                    float* level_one = scratch;
#line 1541 "SequencePathModule.cs"
                    float* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1542 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1543 "SequencePathModule.cs"
                    {
#line 1543 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1544 "SequencePathModule.cs"
#line 1544 "SequencePathModule.cs"
                            float* csharp2cuda_temp_461 = &((level_one)[index]);
                            (*(csharp2cuda_temp_461) = 0.0f);
#line 1543 "SequencePathModule.cs"
                            int* csharp2cuda_temp_460 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_460));
                        }
                    }
#line 1545 "SequencePathModule.cs"
                    {
#line 1545 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1546 "SequencePathModule.cs"
#line 1546 "SequencePathModule.cs"
                            float* csharp2cuda_temp_463 = &((level_two)[index]);
                            (*(csharp2cuda_temp_463) = 0.0f);
#line 1545 "SequencePathModule.cs"
                            int* csharp2cuda_temp_462 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_462));
                        }
                    }
#line 1547 "SequencePathModule.cs"
                    {
#line 1547 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1548 "SequencePathModule.cs"
#line 1548 "SequencePathModule.cs"
                            float* csharp2cuda_temp_465 = &((result)[index]);
                            (*(csharp2cuda_temp_465) = 0.0f);
#line 1547 "SequencePathModule.cs"
                            int* csharp2cuda_temp_464 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_464));
                        }
                    }
#line 1549 "SequencePathModule.cs"
                    {
#line 1549 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1549 "SequencePathModule.cs"
                            int csharp2cuda_temp_467 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_467))))
                                break;
#line 1550 "SequencePathModule.cs"
                            {
#line 1551 "SequencePathModule.cs"
                                {
#line 1551 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1552 "SequencePathModule.cs"
#line 1552 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_469 = &((increment)[index]);
#line 1552 "SequencePathModule.cs"
                                        float csharp2cuda_temp_470 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1552 "SequencePathModule.cs"
                                        float csharp2cuda_temp_471 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_469) = __fsub_rn(csharp2cuda_temp_470, csharp2cuda_temp_471));
#line 1551 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_468 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_468));
                                    }
                                }
#line 1553 "SequencePathModule.cs"
                                {
#line 1553 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1554 "SequencePathModule.cs"
                                        {
#line 1555 "SequencePathModule.cs"
                                            {
#line 1555 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1556 "SequencePathModule.cs"
                                                    {
#line 1557 "SequencePathModule.cs"
                                                        {
#line 1557 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1558 "SequencePathModule.cs"
                                                                {
#line 1559 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1560 "SequencePathModule.cs"
#line 1560 "SequencePathModule.cs"
                                                                    float* csharp2cuda_temp_475 = &((result)[target]);
#line 1560 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_476 = *(csharp2cuda_temp_475);
#line 1561 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_477 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1561 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_478 = (increment)[right];
#line 1562 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_479 = (level_one)[left];
#line 1562 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_480 = (increment)[middle];
#line 1562 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_481 = (increment)[right];
#line 1562 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_482 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_479, csharp2cuda_temp_480), csharp2cuda_temp_481), 2.0f);
#line 1563 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_483 = (increment)[left];
#line 1563 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_484 = (increment)[middle];
#line 1563 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_485 = (increment)[right];
#line 1563 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_486 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_483, csharp2cuda_temp_484), csharp2cuda_temp_485), 6.0f);
                                                                    (*(csharp2cuda_temp_475) = __fadd_rn(csharp2cuda_temp_476, __fadd_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_477, csharp2cuda_temp_478), csharp2cuda_temp_482), csharp2cuda_temp_486)));
                                                                }
#line 1557 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_474 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_474));
                                                            }
                                                        }
#line 1565 "SequencePathModule.cs"
#line 1565 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_487 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1565 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_488 = *(csharp2cuda_temp_487);
#line 1566 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_489 = (level_one)[left];
#line 1566 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_490 = (increment)[middle];
#line 1567 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_491 = (increment)[left];
#line 1567 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_492 = (increment)[middle];
#line 1567 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_493 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_491, csharp2cuda_temp_492), 2.0f);
                                                        (*(csharp2cuda_temp_487) = __fadd_rn(csharp2cuda_temp_488, __fadd_rn(__fmul_rn(csharp2cuda_temp_489, csharp2cuda_temp_490), csharp2cuda_temp_493)));
                                                    }
#line 1555 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_473 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_473));
                                                }
                                            }
#line 1569 "SequencePathModule.cs"
#line 1569 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_494 = &((level_one)[left]);
#line 1569 "SequencePathModule.cs"
                                            float csharp2cuda_temp_495 = *(csharp2cuda_temp_494);
#line 1569 "SequencePathModule.cs"
                                            float csharp2cuda_temp_496 = (increment)[left];
                                            (*(csharp2cuda_temp_494) = __fadd_rn(csharp2cuda_temp_495, csharp2cuda_temp_496));
                                        }
#line 1553 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_472 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_472));
                                    }
                                }
                            }
#line 1549 "SequencePathModule.cs"
                            int* csharp2cuda_temp_466 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_466));
                        }
                    }
#line 1572 "SequencePathModule.cs"
                    {
#line 1572 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1573 "SequencePathModule.cs"
#line 1573 "SequencePathModule.cs"
                            float csharp2cuda_temp_498 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_498))))
                            {
#line 1573 "SequencePathModule.cs"
#line 1573 "SequencePathModule.cs"
                                int* csharp2cuda_temp_499 = &((output)->valid);
                                (*(csharp2cuda_temp_499) = 0);
                            }
#line 1572 "SequencePathModule.cs"
                            int* csharp2cuda_temp_497 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_497));
                        }
                    }
                }
            }
#line 1576 "SequencePathModule.cs"
            break;
#line 1577 "SequencePathModule.cs"
        case 28:
#line 1578 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1579 "SequencePathModule.cs"
            {
#line 1580 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1581 "SequencePathModule.cs"
                mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
#line 1582 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1583 "SequencePathModule.cs"
                {
#line 1584 "SequencePathModule.cs"
#line 1584 "SequencePathModule.cs"
                    int* csharp2cuda_temp_500 = &((output)->valid);
                    (*(csharp2cuda_temp_500) = 0);
                }
                else
#line 1587 "SequencePathModule.cs"
                {
#line 1588 "SequencePathModule.cs"
                    float* cumulative = scratch;
#line 1589 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1590 "SequencePathModule.cs"
                    {
#line 1590 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1591 "SequencePathModule.cs"
#line 1591 "SequencePathModule.cs"
                            float* csharp2cuda_temp_502 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_502) = 0.0f);
#line 1590 "SequencePathModule.cs"
                            int* csharp2cuda_temp_501 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_501));
                        }
                    }
#line 1592 "SequencePathModule.cs"
                    {
#line 1592 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1593 "SequencePathModule.cs"
#line 1593 "SequencePathModule.cs"
                            float* csharp2cuda_temp_504 = &((result)[index]);
                            (*(csharp2cuda_temp_504) = 0.0f);
#line 1592 "SequencePathModule.cs"
                            int* csharp2cuda_temp_503 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_503));
                        }
                    }
#line 1594 "SequencePathModule.cs"
                    {
#line 1594 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1594 "SequencePathModule.cs"
                            int csharp2cuda_temp_506 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_506))))
                                break;
#line 1595 "SequencePathModule.cs"
                            {
#line 1596 "SequencePathModule.cs"
                                {
#line 1596 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1597 "SequencePathModule.cs"
#line 1597 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_508 = &((increment)[column]);
#line 1597 "SequencePathModule.cs"
                                        float csharp2cuda_temp_509 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1597 "SequencePathModule.cs"
                                        float csharp2cuda_temp_510 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_508) = __fsub_rn(csharp2cuda_temp_509, csharp2cuda_temp_510));
#line 1596 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_507 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_507));
                                    }
                                }
#line 1598 "SequencePathModule.cs"
                                {
#line 1598 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1599 "SequencePathModule.cs"
                                        {
#line 1600 "SequencePathModule.cs"
                                            {
#line 1600 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1601 "SequencePathModule.cs"
                                                    {
#line 1602 "SequencePathModule.cs"
#line 1602 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_513 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1602 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_514 = *(csharp2cuda_temp_513);
#line 1603 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_515 = (cumulative)[left];
#line 1603 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_516 = (increment)[right];
#line 1604 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_517 = (increment)[left];
#line 1604 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_518 = (increment)[right];
                                                        (*(csharp2cuda_temp_513) = __fadd_rn(csharp2cuda_temp_514, __fadd_rn(__fmul_rn(csharp2cuda_temp_515, csharp2cuda_temp_516), __fmul_rn(__fmul_rn(0.5f, csharp2cuda_temp_517), csharp2cuda_temp_518))));
                                                    }
#line 1600 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_512 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_512));
                                                }
                                            }
                                        }
#line 1598 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_511 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_511));
                                    }
                                }
#line 1607 "SequencePathModule.cs"
                                {
#line 1607 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1608 "SequencePathModule.cs"
#line 1608 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_520 = &((cumulative)[column]);
#line 1608 "SequencePathModule.cs"
                                        float csharp2cuda_temp_521 = *(csharp2cuda_temp_520);
#line 1608 "SequencePathModule.cs"
                                        float csharp2cuda_temp_522 = (increment)[column];
                                        (*(csharp2cuda_temp_520) = __fadd_rn(csharp2cuda_temp_521, csharp2cuda_temp_522));
#line 1607 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_519 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_519));
                                    }
                                }
                            }
#line 1594 "SequencePathModule.cs"
                            int* csharp2cuda_temp_505 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_505));
                        }
                    }
#line 1610 "SequencePathModule.cs"
                    {
#line 1610 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1611 "SequencePathModule.cs"
#line 1611 "SequencePathModule.cs"
                            float csharp2cuda_temp_524 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_524))))
                            {
#line 1611 "SequencePathModule.cs"
#line 1611 "SequencePathModule.cs"
                                int* csharp2cuda_temp_525 = &((output)->valid);
                                (*(csharp2cuda_temp_525) = 0);
                            }
#line 1610 "SequencePathModule.cs"
                            int* csharp2cuda_temp_523 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_523));
                        }
                    }
                }
            }
#line 1614 "SequencePathModule.cs"
            break;
#line 1615 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1617 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1618 "SequencePathModule.cs"
#line 1618 "SequencePathModule.cs"
                float* csharp2cuda_temp_526 = &((output)->scalar_value);
#line 1618 "SequencePathModule.cs"
                int csharp2cuda_temp_527 = (first)->count;
#line 1618 "SequencePathModule.cs"
                float csharp2cuda_temp_528 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_527, ((opcode) == (30)));
                (*(csharp2cuda_temp_526) = csharp2cuda_temp_528);
            }
#line 1619 "SequencePathModule.cs"
            break;
#line 1620 "SequencePathModule.cs"
        case 32:
#line 1621 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1622 "SequencePathModule.cs"
            {
#line 1623 "SequencePathModule.cs"
                int state_count = 0;
#line 1624 "SequencePathModule.cs"
#line 1624 "SequencePathModule.cs"
                float csharp2cuda_temp_529 = (second)->scalar_value;
#line 1624 "SequencePathModule.cs"
                int* csharp2cuda_temp_530 = &(state_count);
#line 1624 "SequencePathModule.cs"
                bool csharp2cuda_temp_531 = mathblocks_sequence_positive_integer(csharp2cuda_temp_529, csharp2cuda_temp_530);
#line 1624 "SequencePathModule.cs"
                bool csharp2cuda_temp_532;
#line 1624 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_531))))
                {
#line 1624 "SequencePathModule.cs"
                    csharp2cuda_temp_532 = ((state_count) > (mathblocks_limit_state_count()));
                }
                else
                {
#line 1624 "SequencePathModule.cs"
                    csharp2cuda_temp_532 = true;
                }
                if (csharp2cuda_temp_532)
#line 1625 "SequencePathModule.cs"
                {
#line 1626 "SequencePathModule.cs"
#line 1626 "SequencePathModule.cs"
                    int* csharp2cuda_temp_533 = &((output)->valid);
                    (*(csharp2cuda_temp_533) = 0);
                }
                else
#line 1629 "SequencePathModule.cs"
                {
#line 1630 "SequencePathModule.cs"
                    mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
#line 1631 "SequencePathModule.cs"
                    {
#line 1631 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1631 "SequencePathModule.cs"
                            bool csharp2cuda_temp_535 = (output)->valid;
#line 1631 "SequencePathModule.cs"
                            bool csharp2cuda_temp_536;
#line 1631 "SequencePathModule.cs"
                            if (csharp2cuda_temp_535)
                            {
#line 1631 "SequencePathModule.cs"
                                int csharp2cuda_temp_537 = (output)->count;
#line 1631 "SequencePathModule.cs"
                                csharp2cuda_temp_536 = ((index) < (csharp2cuda_temp_537));
                            }
                            else
                            {
#line 1631 "SequencePathModule.cs"
                                csharp2cuda_temp_536 = false;
                            }
                            if (!(csharp2cuda_temp_536))
                                break;
#line 1632 "SequencePathModule.cs"
#line 1632 "SequencePathModule.cs"
                            float* csharp2cuda_temp_538 = &((result)[index]);
                            (*(csharp2cuda_temp_538) = 0.0f);
#line 1631 "SequencePathModule.cs"
                            int* csharp2cuda_temp_534 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_534));
                        }
                    }
#line 1633 "SequencePathModule.cs"
                    {
#line 1633 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1633 "SequencePathModule.cs"
                            bool csharp2cuda_temp_540 = (output)->valid;
#line 1633 "SequencePathModule.cs"
                            bool csharp2cuda_temp_541;
#line 1633 "SequencePathModule.cs"
                            if (csharp2cuda_temp_540)
                            {
#line 1633 "SequencePathModule.cs"
                                int csharp2cuda_temp_542 = (first)->count;
#line 1633 "SequencePathModule.cs"
                                csharp2cuda_temp_541 = ((index) < (csharp2cuda_temp_542));
                            }
                            else
                            {
#line 1633 "SequencePathModule.cs"
                                csharp2cuda_temp_541 = false;
                            }
                            if (!(csharp2cuda_temp_541))
                                break;
#line 1634 "SequencePathModule.cs"
                            {
#line 1635 "SequencePathModule.cs"
                                int state = 0;
#line 1636 "SequencePathModule.cs"
#line 1636 "SequencePathModule.cs"
                                float csharp2cuda_temp_543 = (a)[index];
#line 1636 "SequencePathModule.cs"
                                int* csharp2cuda_temp_544 = &(state);
#line 1636 "SequencePathModule.cs"
                                bool csharp2cuda_temp_545 = mathblocks_nonnegative_integer(csharp2cuda_temp_543, csharp2cuda_temp_544);
#line 1636 "SequencePathModule.cs"
                                bool csharp2cuda_temp_546;
#line 1636 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_545))))
                                {
#line 1636 "SequencePathModule.cs"
                                    csharp2cuda_temp_546 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1636 "SequencePathModule.cs"
                                    csharp2cuda_temp_546 = true;
                                }
                                if (csharp2cuda_temp_546)
                                {
#line 1637 "SequencePathModule.cs"
#line 1637 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_547 = &((output)->valid);
                                    (*(csharp2cuda_temp_547) = 0);
                                }
                            }
#line 1633 "SequencePathModule.cs"
                            int* csharp2cuda_temp_539 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_539));
                        }
                    }
#line 1639 "SequencePathModule.cs"
                    {
#line 1639 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1639 "SequencePathModule.cs"
                            bool csharp2cuda_temp_549 = (output)->valid;
#line 1639 "SequencePathModule.cs"
                            bool csharp2cuda_temp_550;
#line 1639 "SequencePathModule.cs"
                            if (csharp2cuda_temp_549)
                            {
#line 1639 "SequencePathModule.cs"
                                int csharp2cuda_temp_551 = (first)->count;
#line 1639 "SequencePathModule.cs"
                                csharp2cuda_temp_550 = ((index) < (csharp2cuda_temp_551));
                            }
                            else
                            {
#line 1639 "SequencePathModule.cs"
                                csharp2cuda_temp_550 = false;
                            }
                            if (!(csharp2cuda_temp_550))
                                break;
#line 1640 "SequencePathModule.cs"
#line 1640 "SequencePathModule.cs"
                            float csharp2cuda_temp_552 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1640 "SequencePathModule.cs"
                            float csharp2cuda_temp_553 = (a)[index];
#line 1640 "SequencePathModule.cs"
                            float* csharp2cuda_temp_554 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_552), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_553))]);
#line 1640 "SequencePathModule.cs"
                            float csharp2cuda_temp_555 = *(csharp2cuda_temp_554);
                            (*(csharp2cuda_temp_554) = __fadd_rn(csharp2cuda_temp_555, 1.0f));
#line 1639 "SequencePathModule.cs"
                            int* csharp2cuda_temp_548 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_548));
                        }
                    }
                }
            }
#line 1643 "SequencePathModule.cs"
            break;
#line 1650 "SequencePathModule.cs"
        case 33:
        case 34:
        case 35:
        case 36:
#line 1654 "SequencePathModule.cs"
            {
#line 1655 "SequencePathModule.cs"
                bool shift_forward = ((opcode) < (35));
#line 1656 "SequencePathModule.cs"
                int csharp2cuda_temp_556 = csharp2cuda_i32_rem(opcode, 2);
#line 1656 "SequencePathModule.cs"
                bool shift_sibling = ((csharp2cuda_temp_556) == (0));
#line 1657 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_557;
#line 1657 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1657 "SequencePathModule.cs"
                    csharp2cuda_temp_557 = (inputs)[3];
                }
                else
                {
#line 1657 "SequencePathModule.cs"
                    csharp2cuda_temp_557 = ((MathBlockSlot*)(nullptr));
                }
#line 1657 "SequencePathModule.cs"
                const MathBlockSlot* shift_offset_input = csharp2cuda_temp_557;
#line 1658 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_558;
#line 1658 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1658 "SequencePathModule.cs"
                    csharp2cuda_temp_558 = (inputs)[4];
                }
                else
                {
#line 1658 "SequencePathModule.cs"
                    csharp2cuda_temp_558 = ((MathBlockSlot*)(nullptr));
                }
#line 1658 "SequencePathModule.cs"
                const MathBlockSlot* shift_fill_input = csharp2cuda_temp_558;
#line 1659 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_559 = (second)->data_pointer;
#line 1659 "SequencePathModule.cs"
                const int* shift_flags = ((int*)(csharp2cuda_temp_559));
#line 1660 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_560 = (third)->data_pointer;
#line 1660 "SequencePathModule.cs"
                const float* shift_counts = ((float*)(csharp2cuda_temp_560));
#line 1661 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_561 = (output)->data_pointer;
#line 1661 "SequencePathModule.cs"
                int* shift_boolean = ((int*)(csharp2cuda_temp_561));
#line 1662 "SequencePathModule.cs"
                int shift_rows = (first)->count;
#line 1663 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1664 "SequencePathModule.cs"
                {
#line 1665 "SequencePathModule.cs"
                    mathblocks_sequence_set_vector_shape(output, shift_rows);
#line 1666 "SequencePathModule.cs"
                    float csharp2cuda_temp_562;
#line 1666 "SequencePathModule.cs"
                    if (((((void*)(shift_offset_input))) == (((void*)(nullptr)))))
                    {
#line 1666 "SequencePathModule.cs"
                        csharp2cuda_temp_562 = 0.0f;
                    }
                    else
                    {
#line 1666 "SequencePathModule.cs"
                        csharp2cuda_temp_562 = (shift_offset_input)->scalar_value;
                    }
#line 1666 "SequencePathModule.cs"
                    float shift_offset_value = csharp2cuda_temp_562;
#line 1667 "SequencePathModule.cs"
#line 1667 "SequencePathModule.cs"
                    int csharp2cuda_temp_563;
#line 1667 "SequencePathModule.cs"
                    if (shift_sibling)
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_563 = 4;
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_563 = 5;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_564;
#line 1667 "SequencePathModule.cs"
                    if (!(((input_count) != (csharp2cuda_temp_563))))
                    {
#line 1667 "SequencePathModule.cs"
                        bool csharp2cuda_temp_565 = (shift_offset_input)->valid;
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_564 = (!(csharp2cuda_temp_565));
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_564 = true;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_566;
#line 1667 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_564))
                    {
#line 1667 "SequencePathModule.cs"
                        bool csharp2cuda_temp_567;
#line 1667 "SequencePathModule.cs"
                        if ((!(shift_sibling)))
                        {
#line 1667 "SequencePathModule.cs"
                            bool csharp2cuda_temp_568 = (shift_fill_input)->valid;
#line 1667 "SequencePathModule.cs"
                            csharp2cuda_temp_567 = (!(csharp2cuda_temp_568));
                        }
                        else
                        {
#line 1667 "SequencePathModule.cs"
                            csharp2cuda_temp_567 = false;
                        }
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_566 = csharp2cuda_temp_567;
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_566 = true;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_569;
#line 1667 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_566))
                    {
#line 1668 "SequencePathModule.cs"
                        int csharp2cuda_temp_570 = (second)->count;
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_569 = ((csharp2cuda_temp_570) != (shift_rows));
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_569 = true;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_571;
#line 1667 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_569))
                    {
#line 1668 "SequencePathModule.cs"
                        int csharp2cuda_temp_572 = (third)->count;
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_571 = ((csharp2cuda_temp_572) != (shift_rows));
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_571 = true;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_573;
#line 1667 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_571))
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_573 = (!(((shift_offset_value) >= (1.0f))));
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_573 = true;
                    }
#line 1667 "SequencePathModule.cs"
                    bool csharp2cuda_temp_574;
#line 1667 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_573))
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_574 = ((shift_offset_value) != (truncf(shift_offset_value)));
                    }
                    else
                    {
#line 1667 "SequencePathModule.cs"
                        csharp2cuda_temp_574 = true;
                    }
                    if (csharp2cuda_temp_574)
                    {
#line 1670 "SequencePathModule.cs"
#line 1670 "SequencePathModule.cs"
                        int* csharp2cuda_temp_575 = &((output)->valid);
                        (*(csharp2cuda_temp_575) = 0);
                    }
#line 1671 "SequencePathModule.cs"
#line 1671 "SequencePathModule.cs"
                    float* csharp2cuda_temp_576 = &((output)->scalar_value);
#line 1671 "SequencePathModule.cs"
                    float csharp2cuda_temp_577;
#line 1671 "SequencePathModule.cs"
                    if (((shift_offset_value) < (((float)(shift_rows)))))
                    {
#line 1671 "SequencePathModule.cs"
                        csharp2cuda_temp_577 = shift_offset_value;
                    }
                    else
                    {
#line 1671 "SequencePathModule.cs"
                        csharp2cuda_temp_577 = ((float)(shift_rows));
                    }
                    (*(csharp2cuda_temp_576) = csharp2cuda_temp_577);
                }
#line 1673 "SequencePathModule.cs"
                __syncthreads();
#line 1674 "SequencePathModule.cs"
                {
#line 1674 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1674 "SequencePathModule.cs"
                        bool csharp2cuda_temp_580 = (output)->valid;
#line 1674 "SequencePathModule.cs"
                        bool csharp2cuda_temp_581;
#line 1674 "SequencePathModule.cs"
                        if (csharp2cuda_temp_580)
                        {
#line 1674 "SequencePathModule.cs"
                            csharp2cuda_temp_581 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1674 "SequencePathModule.cs"
                            csharp2cuda_temp_581 = false;
                        }
                        if (!(csharp2cuda_temp_581))
                            break;
#line 1675 "SequencePathModule.cs"
                        {
#line 1676 "SequencePathModule.cs"
                            float shift_count_value = (shift_counts)[shift_index];
#line 1677 "SequencePathModule.cs"
#line 1677 "SequencePathModule.cs"
                            bool csharp2cuda_temp_582;
#line 1677 "SequencePathModule.cs"
                            if (!((!(((shift_count_value) >= (0.0f))))))
                            {
#line 1677 "SequencePathModule.cs"
                                csharp2cuda_temp_582 = ((shift_count_value) != (truncf(shift_count_value)));
                            }
                            else
                            {
#line 1677 "SequencePathModule.cs"
                                csharp2cuda_temp_582 = true;
                            }
#line 1677 "SequencePathModule.cs"
                            bool csharp2cuda_temp_583;
#line 1677 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_582))
                            {
#line 1677 "SequencePathModule.cs"
                                csharp2cuda_temp_583 = (!(isfinite(shift_count_value)));
                            }
                            else
                            {
#line 1677 "SequencePathModule.cs"
                                csharp2cuda_temp_583 = true;
                            }
                            if (csharp2cuda_temp_583)
                            {
#line 1678 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 1674 "SequencePathModule.cs"
                        int* csharp2cuda_temp_578 = &(shift_index);
#line 1674 "SequencePathModule.cs"
                        int csharp2cuda_temp_579 = *(csharp2cuda_temp_578);
                        (*(csharp2cuda_temp_578) = csharp2cuda_i32_add(csharp2cuda_temp_579, blockDim.x));
                    }
                }
#line 1680 "SequencePathModule.cs"
                __syncthreads();
#line 1681 "SequencePathModule.cs"
                float csharp2cuda_temp_584 = (output)->scalar_value;
#line 1681 "SequencePathModule.cs"
                int shift_offset = csharp2cuda_f64_to_i32(csharp2cuda_temp_584);
#line 1682 "SequencePathModule.cs"
                float shift_fill = 0.0f;
#line 1683 "SequencePathModule.cs"
#line 1683 "SequencePathModule.cs"
                bool csharp2cuda_temp_585 = (output)->valid;
#line 1683 "SequencePathModule.cs"
                bool csharp2cuda_temp_586;
#line 1683 "SequencePathModule.cs"
                if (csharp2cuda_temp_585)
                {
#line 1683 "SequencePathModule.cs"
                    csharp2cuda_temp_586 = (!(shift_sibling));
                }
                else
                {
#line 1683 "SequencePathModule.cs"
                    csharp2cuda_temp_586 = false;
                }
                if (csharp2cuda_temp_586)
                {
#line 1684 "SequencePathModule.cs"
#line 1684 "SequencePathModule.cs"
                    float* csharp2cuda_temp_587 = &(shift_fill);
#line 1684 "SequencePathModule.cs"
                    float csharp2cuda_temp_588 = (shift_fill_input)->scalar_value;
                    (*(csharp2cuda_temp_587) = csharp2cuda_temp_588);
                }
#line 1685 "SequencePathModule.cs"
                {
#line 1685 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1685 "SequencePathModule.cs"
                        bool csharp2cuda_temp_591 = (output)->valid;
#line 1685 "SequencePathModule.cs"
                        bool csharp2cuda_temp_592;
#line 1685 "SequencePathModule.cs"
                        if (csharp2cuda_temp_591)
                        {
#line 1685 "SequencePathModule.cs"
                            csharp2cuda_temp_592 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1685 "SequencePathModule.cs"
                            csharp2cuda_temp_592 = false;
                        }
                        if (!(csharp2cuda_temp_592))
                            break;
#line 1686 "SequencePathModule.cs"
                        {
#line 1687 "SequencePathModule.cs"
                            bool shift_available = false;
#line 1688 "SequencePathModule.cs"
                            int shift_source = 0;
#line 1689 "SequencePathModule.cs"
                            if (shift_forward)
#line 1690 "SequencePathModule.cs"
                            {
#line 1691 "SequencePathModule.cs"
                                if (((shift_index) < (csharp2cuda_i32_sub(shift_rows, shift_offset))))
#line 1692 "SequencePathModule.cs"
                                {
#line 1693 "SequencePathModule.cs"
#line 1693 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_593 = &(shift_source);
                                    (*(csharp2cuda_temp_593) = csharp2cuda_i32_add(shift_index, shift_offset));
#line 1694 "SequencePathModule.cs"
#line 1694 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_594 = &(shift_available);
#line 1694 "SequencePathModule.cs"
                                    float csharp2cuda_temp_595 = (shift_counts)[shift_source];
#line 1694 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_596;
#line 1694 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_595) >= (((float)(shift_offset)))))
                                    {
#line 1694 "SequencePathModule.cs"
                                        csharp2cuda_temp_596 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1694 "SequencePathModule.cs"
                                        csharp2cuda_temp_596 = false;
                                    }
                                    (*(csharp2cuda_temp_594) = csharp2cuda_temp_596);
                                }
                            }
                            else
                            {
#line 1697 "SequencePathModule.cs"
                                if (((shift_index) >= (shift_offset)))
#line 1698 "SequencePathModule.cs"
                                {
#line 1699 "SequencePathModule.cs"
#line 1699 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_597 = &(shift_source);
                                    (*(csharp2cuda_temp_597) = csharp2cuda_i32_sub(shift_index, shift_offset));
#line 1700 "SequencePathModule.cs"
#line 1700 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_598 = &(shift_available);
#line 1700 "SequencePathModule.cs"
                                    float csharp2cuda_temp_599 = (shift_counts)[shift_index];
#line 1700 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_600;
#line 1700 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_599) >= (((float)(shift_offset)))))
                                    {
#line 1700 "SequencePathModule.cs"
                                        csharp2cuda_temp_600 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1700 "SequencePathModule.cs"
                                        csharp2cuda_temp_600 = false;
                                    }
                                    (*(csharp2cuda_temp_598) = csharp2cuda_temp_600);
                                }
                            }
#line 1702 "SequencePathModule.cs"
                            if (shift_sibling)
                            {
#line 1703 "SequencePathModule.cs"
#line 1703 "SequencePathModule.cs"
                                int* csharp2cuda_temp_601 = &((shift_boolean)[shift_index]);
                                (*(csharp2cuda_temp_601) = shift_available);
                            }
                            else
                            {
#line 1705 "SequencePathModule.cs"
#line 1705 "SequencePathModule.cs"
                                float* csharp2cuda_temp_602 = &((result)[shift_index]);
#line 1705 "SequencePathModule.cs"
                                float csharp2cuda_temp_603;
#line 1705 "SequencePathModule.cs"
                                if (shift_available)
                                {
#line 1705 "SequencePathModule.cs"
                                    csharp2cuda_temp_603 = (a)[shift_source];
                                }
                                else
                                {
#line 1705 "SequencePathModule.cs"
                                    csharp2cuda_temp_603 = shift_fill;
                                }
                                (*(csharp2cuda_temp_602) = csharp2cuda_temp_603);
                            }
                        }
#line 1685 "SequencePathModule.cs"
                        int* csharp2cuda_temp_589 = &(shift_index);
#line 1685 "SequencePathModule.cs"
                        int csharp2cuda_temp_590 = *(csharp2cuda_temp_589);
                        (*(csharp2cuda_temp_589) = csharp2cuda_i32_add(csharp2cuda_temp_590, blockDim.x));
                    }
                }
#line 1707 "SequencePathModule.cs"
                break;
            }
#line 1709 "SequencePathModule.cs"
        case 37:
        case 38:
        case 39:
        case 40:
        case 41:
        case 42:
#line 1715 "SequencePathModule.cs"
            mathblocks_sequence_offsets(opcode, inputs, input_count, output);
#line 1716 "SequencePathModule.cs"
            break;
#line 1724 "SequencePathModule.cs"
        case 43:
        case 44:
#line 1726 "SequencePathModule.cs"
            {
#line 1727 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_604;
#line 1727 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1727 "SequencePathModule.cs"
                    csharp2cuda_temp_604 = (inputs)[3];
                }
                else
                {
#line 1727 "SequencePathModule.cs"
                    csharp2cuda_temp_604 = ((MathBlockSlot*)(nullptr));
                }
#line 1727 "SequencePathModule.cs"
                const MathBlockSlot* start_slot = csharp2cuda_temp_604;
#line 1728 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_605;
#line 1728 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1728 "SequencePathModule.cs"
                    csharp2cuda_temp_605 = (inputs)[4];
                }
                else
                {
#line 1728 "SequencePathModule.cs"
                    csharp2cuda_temp_605 = ((MathBlockSlot*)(nullptr));
                }
#line 1728 "SequencePathModule.cs"
                const MathBlockSlot* end_slot = csharp2cuda_temp_605;
#line 1729 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_606;
#line 1729 "SequencePathModule.cs"
                if (((input_count) > (5)))
                {
#line 1729 "SequencePathModule.cs"
                    csharp2cuda_temp_606 = (inputs)[5];
                }
                else
                {
#line 1729 "SequencePathModule.cs"
                    csharp2cuda_temp_606 = ((MathBlockSlot*)(nullptr));
                }
#line 1729 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_606;
#line 1730 "SequencePathModule.cs"
                int* csharp2cuda_temp_607;
#line 1730 "SequencePathModule.cs"
                if (((((void*)(second))) == (((void*)(nullptr)))))
                {
#line 1730 "SequencePathModule.cs"
                    csharp2cuda_temp_607 = ((int*)(nullptr));
                }
                else
                {
#line 1730 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_608 = (second)->data_pointer;
#line 1730 "SequencePathModule.cs"
                    csharp2cuda_temp_607 = ((int*)(csharp2cuda_temp_608));
                }
#line 1730 "SequencePathModule.cs"
                const int* available = csharp2cuda_temp_607;
#line 1731 "SequencePathModule.cs"
                float* csharp2cuda_temp_609;
#line 1731 "SequencePathModule.cs"
                if (((((void*)(third))) == (((void*)(nullptr)))))
                {
#line 1731 "SequencePathModule.cs"
                    csharp2cuda_temp_609 = ((float*)(nullptr));
                }
                else
                {
#line 1731 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_610 = (third)->data_pointer;
#line 1731 "SequencePathModule.cs"
                    csharp2cuda_temp_609 = ((float*)(csharp2cuda_temp_610));
                }
#line 1731 "SequencePathModule.cs"
                const float* counts = csharp2cuda_temp_609;
#line 1732 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_611 = (output)->data_pointer;
#line 1732 "SequencePathModule.cs"
                int* flags = ((int*)(csharp2cuda_temp_611));
#line 1733 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1734 "SequencePathModule.cs"
                {
#line 1735 "SequencePathModule.cs"
                    int count = (first)->count;
#line 1736 "SequencePathModule.cs"
                    float start = (start_slot)->scalar_value;
#line 1737 "SequencePathModule.cs"
                    float end = (end_slot)->scalar_value;
#line 1738 "SequencePathModule.cs"
                    float fill = 0.0f;
#line 1739 "SequencePathModule.cs"
                    if (((opcode) == (43)))
                    {
#line 1740 "SequencePathModule.cs"
#line 1740 "SequencePathModule.cs"
                        float* csharp2cuda_temp_612 = &(fill);
#line 1740 "SequencePathModule.cs"
                        float csharp2cuda_temp_613 = (fill_slot)->scalar_value;
                        (*(csharp2cuda_temp_612) = csharp2cuda_temp_613);
                    }
#line 1741 "SequencePathModule.cs"
                    mathblocks_sequence_set_vector_shape(output, count);
#line 1742 "SequencePathModule.cs"
#line 1742 "SequencePathModule.cs"
                    bool csharp2cuda_temp_614 = (start_slot)->valid;
#line 1742 "SequencePathModule.cs"
                    bool csharp2cuda_temp_615;
#line 1742 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_614))))
                    {
#line 1742 "SequencePathModule.cs"
                        bool csharp2cuda_temp_616 = (end_slot)->valid;
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_615 = (!(csharp2cuda_temp_616));
                    }
                    else
                    {
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_615 = true;
                    }
#line 1742 "SequencePathModule.cs"
                    bool csharp2cuda_temp_617;
#line 1742 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_615))
                    {
#line 1742 "SequencePathModule.cs"
                        bool csharp2cuda_temp_618;
#line 1742 "SequencePathModule.cs"
                        if (((opcode) == (43)))
                        {
#line 1742 "SequencePathModule.cs"
                            bool csharp2cuda_temp_619 = (fill_slot)->valid;
#line 1742 "SequencePathModule.cs"
                            csharp2cuda_temp_618 = (!(csharp2cuda_temp_619));
                        }
                        else
                        {
#line 1742 "SequencePathModule.cs"
                            csharp2cuda_temp_618 = false;
                        }
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_617 = csharp2cuda_temp_618;
                    }
                    else
                    {
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_617 = true;
                    }
#line 1742 "SequencePathModule.cs"
                    bool csharp2cuda_temp_620;
#line 1742 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_617))
                    {
#line 1743 "SequencePathModule.cs"
                        int csharp2cuda_temp_621 = (second)->count;
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_620 = ((csharp2cuda_temp_621) != (count));
                    }
                    else
                    {
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_620 = true;
                    }
#line 1742 "SequencePathModule.cs"
                    bool csharp2cuda_temp_622;
#line 1742 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_620))
                    {
#line 1743 "SequencePathModule.cs"
                        int csharp2cuda_temp_623 = (third)->count;
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_622 = ((csharp2cuda_temp_623) != (count));
                    }
                    else
                    {
#line 1742 "SequencePathModule.cs"
                        csharp2cuda_temp_622 = true;
                    }
                    if (csharp2cuda_temp_622)
#line 1744 "SequencePathModule.cs"
                    {
#line 1745 "SequencePathModule.cs"
#line 1745 "SequencePathModule.cs"
                        int* csharp2cuda_temp_624 = &((output)->valid);
                        (*(csharp2cuda_temp_624) = 0);
                    }
#line 1747 "SequencePathModule.cs"
#line 1747 "SequencePathModule.cs"
                    bool csharp2cuda_temp_625;
#line 1747 "SequencePathModule.cs"
                    if (!((!(isfinite(start)))))
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_625 = (!(isfinite(end)));
                    }
                    else
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_625 = true;
                    }
#line 1747 "SequencePathModule.cs"
                    bool csharp2cuda_temp_626;
#line 1747 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_625))
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_626 = ((start) != (floorf(start)));
                    }
                    else
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_626 = true;
                    }
#line 1747 "SequencePathModule.cs"
                    bool csharp2cuda_temp_627;
#line 1747 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_626))
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_627 = ((end) != (floorf(end)));
                    }
                    else
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_627 = true;
                    }
#line 1747 "SequencePathModule.cs"
                    bool csharp2cuda_temp_628;
#line 1747 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_627))
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_628 = ((start) > (end));
                    }
                    else
                    {
#line 1747 "SequencePathModule.cs"
                        csharp2cuda_temp_628 = true;
                    }
                    if (csharp2cuda_temp_628)
#line 1749 "SequencePathModule.cs"
                    {
#line 1750 "SequencePathModule.cs"
#line 1750 "SequencePathModule.cs"
                        int* csharp2cuda_temp_629 = &((output)->valid);
                        (*(csharp2cuda_temp_629) = 0);
                    }
#line 1752 "SequencePathModule.cs"
                    {
#line 1752 "SequencePathModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 1752 "SequencePathModule.cs"
                            bool csharp2cuda_temp_631 = (output)->valid;
#line 1752 "SequencePathModule.cs"
                            bool csharp2cuda_temp_632;
#line 1752 "SequencePathModule.cs"
                            if (csharp2cuda_temp_631)
                            {
#line 1752 "SequencePathModule.cs"
                                csharp2cuda_temp_632 = ((row) < (count));
                            }
                            else
                            {
#line 1752 "SequencePathModule.cs"
                                csharp2cuda_temp_632 = false;
                            }
                            if (!(csharp2cuda_temp_632))
                                break;
#line 1753 "SequencePathModule.cs"
#line 1753 "SequencePathModule.cs"
                            float csharp2cuda_temp_633 = (counts)[row];
#line 1753 "SequencePathModule.cs"
                            bool csharp2cuda_temp_634;
#line 1753 "SequencePathModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_633)))))
                            {
#line 1753 "SequencePathModule.cs"
                                float csharp2cuda_temp_635 = (counts)[row];
#line 1753 "SequencePathModule.cs"
                                csharp2cuda_temp_634 = ((csharp2cuda_temp_635) < (0.0f));
                            }
                            else
                            {
#line 1753 "SequencePathModule.cs"
                                csharp2cuda_temp_634 = true;
                            }
#line 1753 "SequencePathModule.cs"
                            bool csharp2cuda_temp_636;
#line 1753 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_634))
                            {
#line 1753 "SequencePathModule.cs"
                                float csharp2cuda_temp_637 = (counts)[row];
#line 1753 "SequencePathModule.cs"
                                float csharp2cuda_temp_638 = (counts)[row];
#line 1753 "SequencePathModule.cs"
                                csharp2cuda_temp_636 = ((csharp2cuda_temp_637) != (floorf(csharp2cuda_temp_638)));
                            }
                            else
                            {
#line 1753 "SequencePathModule.cs"
                                csharp2cuda_temp_636 = true;
                            }
                            if (csharp2cuda_temp_636)
                            {
#line 1754 "SequencePathModule.cs"
#line 1754 "SequencePathModule.cs"
                                int* csharp2cuda_temp_639 = &((output)->valid);
                                (*(csharp2cuda_temp_639) = 0);
                            }
#line 1752 "SequencePathModule.cs"
                            int* csharp2cuda_temp_630 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_630));
                        }
                    }
#line 1755 "SequencePathModule.cs"
                    int segment_start = 0;
#line 1756 "SequencePathModule.cs"
                    while (true)
                    {
#line 1756 "SequencePathModule.cs"
                        bool csharp2cuda_temp_640 = (output)->valid;
#line 1756 "SequencePathModule.cs"
                        bool csharp2cuda_temp_641;
#line 1756 "SequencePathModule.cs"
                        if (csharp2cuda_temp_640)
                        {
#line 1756 "SequencePathModule.cs"
                            csharp2cuda_temp_641 = ((segment_start) < (count));
                        }
                        else
                        {
#line 1756 "SequencePathModule.cs"
                            csharp2cuda_temp_641 = false;
                        }
                        if (!(csharp2cuda_temp_641))
                            break;
#line 1757 "SequencePathModule.cs"
                        {
#line 1758 "SequencePathModule.cs"
                            int segment_end = csharp2cuda_i32_add(segment_start, 1);
#line 1759 "SequencePathModule.cs"
                            while (true)
                            {
#line 1759 "SequencePathModule.cs"
                                bool csharp2cuda_temp_642;
#line 1759 "SequencePathModule.cs"
                                if (((segment_end) < (count)))
                                {
#line 1759 "SequencePathModule.cs"
                                    float csharp2cuda_temp_643 = (counts)[segment_end];
#line 1759 "SequencePathModule.cs"
                                    csharp2cuda_temp_642 = ((csharp2cuda_temp_643) != (0.0f));
                                }
                                else
                                {
#line 1759 "SequencePathModule.cs"
                                    csharp2cuda_temp_642 = false;
                                }
                                if (!(csharp2cuda_temp_642))
                                    break;
#line 1760 "SequencePathModule.cs"
#line 1760 "SequencePathModule.cs"
                                int* csharp2cuda_temp_644 = &(segment_end);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_644));
                            }
#line 1761 "SequencePathModule.cs"
                            int low_position = segment_start;
#line 1762 "SequencePathModule.cs"
                            float low_sum = 0.0f;
#line 1763 "SequencePathModule.cs"
                            int low_missing = 0;
#line 1764 "SequencePathModule.cs"
                            int high_position = segment_start;
#line 1765 "SequencePathModule.cs"
                            float high_sum = 0.0f;
#line 1766 "SequencePathModule.cs"
                            int high_missing = 0;
#line 1767 "SequencePathModule.cs"
                            {
#line 1767 "SequencePathModule.cs"
                                int row = segment_start;
                                while (true)
                                {
                                    if (!(((row) < (segment_end))))
                                        break;
#line 1768 "SequencePathModule.cs"
                                    {
#line 1769 "SequencePathModule.cs"
                                        float low = __fadd_rn(((float)(row)), start);
#line 1770 "SequencePathModule.cs"
                                        float high = __fadd_rn(((float)(row)), end);
#line 1771 "SequencePathModule.cs"
                                        bool row_valid = false;
#line 1772 "SequencePathModule.cs"
                                        float difference = 0.0f;
#line 1773 "SequencePathModule.cs"
#line 1773 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_646;
#line 1773 "SequencePathModule.cs"
                                        if (((low) >= (((float)(segment_start)))))
                                        {
#line 1773 "SequencePathModule.cs"
                                            csharp2cuda_temp_646 = ((high) < (((float)(segment_end))));
                                        }
                                        else
                                        {
#line 1773 "SequencePathModule.cs"
                                            csharp2cuda_temp_646 = false;
                                        }
                                        if (csharp2cuda_temp_646)
#line 1774 "SequencePathModule.cs"
                                        {
#line 1775 "SequencePathModule.cs"
                                            int low_target = csharp2cuda_f64_to_i32(low);
#line 1776 "SequencePathModule.cs"
                                            int high_target = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(high), 1);
#line 1777 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((low_position) < (low_target))))
                                                    break;
#line 1778 "SequencePathModule.cs"
                                                {
#line 1779 "SequencePathModule.cs"
#line 1779 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_647 = (available)[low_position];
                                                    if (((csharp2cuda_temp_647) != (0)))
                                                    {
#line 1780 "SequencePathModule.cs"
#line 1780 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_648 = &(low_sum);
#line 1780 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_649 = *(csharp2cuda_temp_648);
#line 1780 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_650 = (a)[low_position];
                                                        (*(csharp2cuda_temp_648) = __fadd_rn(csharp2cuda_temp_649, csharp2cuda_temp_650));
                                                    }
                                                    else
                                                    {
#line 1782 "SequencePathModule.cs"
#line 1782 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_651 = &(low_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_651));
                                                    }
#line 1783 "SequencePathModule.cs"
#line 1783 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_652 = &(low_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_652));
                                                }
                                            }
#line 1785 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((high_position) < (high_target))))
                                                    break;
#line 1786 "SequencePathModule.cs"
                                                {
#line 1787 "SequencePathModule.cs"
#line 1787 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_653 = (available)[high_position];
                                                    if (((csharp2cuda_temp_653) != (0)))
                                                    {
#line 1788 "SequencePathModule.cs"
#line 1788 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_654 = &(high_sum);
#line 1788 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_655 = *(csharp2cuda_temp_654);
#line 1788 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_656 = (a)[high_position];
                                                        (*(csharp2cuda_temp_654) = __fadd_rn(csharp2cuda_temp_655, csharp2cuda_temp_656));
                                                    }
                                                    else
                                                    {
#line 1790 "SequencePathModule.cs"
#line 1790 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_657 = &(high_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_657));
                                                    }
#line 1791 "SequencePathModule.cs"
#line 1791 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_658 = &(high_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_658));
                                                }
                                            }
#line 1793 "SequencePathModule.cs"
#line 1793 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_659 = &(difference);
                                            (*(csharp2cuda_temp_659) = __fsub_rn(high_sum, low_sum));
#line 1794 "SequencePathModule.cs"
#line 1794 "SequencePathModule.cs"
                                            bool* csharp2cuda_temp_660 = &(row_valid);
#line 1794 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_661;
#line 1794 "SequencePathModule.cs"
                                            if (((low_missing) == (high_missing)))
                                            {
#line 1794 "SequencePathModule.cs"
                                                csharp2cuda_temp_661 = isfinite(difference);
                                            }
                                            else
                                            {
#line 1794 "SequencePathModule.cs"
                                                csharp2cuda_temp_661 = false;
                                            }
                                            (*(csharp2cuda_temp_660) = csharp2cuda_temp_661);
                                        }
#line 1796 "SequencePathModule.cs"
                                        if (((opcode) == (44)))
                                        {
#line 1797 "SequencePathModule.cs"
#line 1797 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_662 = &((flags)[row]);
#line 1797 "SequencePathModule.cs"
                                            int csharp2cuda_temp_663;
#line 1797 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1797 "SequencePathModule.cs"
                                                csharp2cuda_temp_663 = 1;
                                            }
                                            else
                                            {
#line 1797 "SequencePathModule.cs"
                                                csharp2cuda_temp_663 = 0;
                                            }
                                            (*(csharp2cuda_temp_662) = csharp2cuda_temp_663);
                                        }
                                        else
                                        {
#line 1799 "SequencePathModule.cs"
#line 1799 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_664 = &((result)[row]);
#line 1799 "SequencePathModule.cs"
                                            float csharp2cuda_temp_665;
#line 1799 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1799 "SequencePathModule.cs"
                                                csharp2cuda_temp_665 = difference;
                                            }
                                            else
                                            {
#line 1799 "SequencePathModule.cs"
                                                csharp2cuda_temp_665 = fill;
                                            }
                                            (*(csharp2cuda_temp_664) = csharp2cuda_temp_665);
                                        }
                                    }
#line 1767 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_645 = &(row);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_645));
                                }
                            }
#line 1801 "SequencePathModule.cs"
#line 1801 "SequencePathModule.cs"
                            int* csharp2cuda_temp_666 = &(segment_start);
                            (*(csharp2cuda_temp_666) = segment_end);
                        }
                    }
                }
#line 1804 "SequencePathModule.cs"
                break;
            }
    }
}

#line 49 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result)
#line 51 "SequencePathModule.cs"
{
#line 52 "SequencePathModule.cs"
#line 52 "SequencePathModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_nonnegative_integer(value, result);
#line 52 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 52 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 52 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = *(result);
#line 52 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (0));
    }
    else
    {
#line 52 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 101 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output)
#line 107 "SequencePathModule.cs"
{
#line 108 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 109 "SequencePathModule.cs"
    unsigned long long* first_keys = ((unsigned long long*)(scratch));
#line 110 "SequencePathModule.cs"
    unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, count);
#line 111 "SequencePathModule.cs"
    int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, count)));
#line 112 "SequencePathModule.cs"
    int* second_indexes = csharp2cuda_pointer_add(first_indexes, count);
#line 113 "SequencePathModule.cs"
    int* ranks = csharp2cuda_pointer_add(second_indexes, count);
#line 114 "SequencePathModule.cs"
    int* lower_heap = csharp2cuda_pointer_add(ranks, count);
#line 115 "SequencePathModule.cs"
    int csharp2cuda_temp_0 = (output)->boolean_value;
#line 115 "SequencePathModule.cs"
    int* upper_heap = csharp2cuda_pointer_add(lower_heap, csharp2cuda_temp_0);
#line 116 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (output)->boolean_value;
#line 116 "SequencePathModule.cs"
    int* positions = csharp2cuda_pointer_add(upper_heap, csharp2cuda_temp_1);
#line 117 "SequencePathModule.cs"
    int* kinds = csharp2cuda_pointer_add(positions, count);
#line 121 "SequencePathModule.cs"
    const int virtual_lanes = 128;
#line 122 "SequencePathModule.cs"
    int* zero_counts = csharp2cuda_pointer_add(kinds, count);
#line 123 "SequencePathModule.cs"
    int* zero_prefix = csharp2cuda_pointer_add(zero_counts, virtual_lanes);
#line 125 "SequencePathModule.cs"
    {
#line 125 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 126 "SequencePathModule.cs"
            {
#line 127 "SequencePathModule.cs"
#line 127 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
                if ((!(isfinite(csharp2cuda_temp_4))))
                {
#line 128 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
#line 129 "SequencePathModule.cs"
#line 129 "SequencePathModule.cs"
                unsigned long long* csharp2cuda_temp_5 = &((first_keys)[index]);
#line 129 "SequencePathModule.cs"
                float csharp2cuda_temp_6 = (values)[index];
                (*(csharp2cuda_temp_5) = mathblocks_sequence_order_key(csharp2cuda_temp_6));
#line 130 "SequencePathModule.cs"
#line 130 "SequencePathModule.cs"
                int* csharp2cuda_temp_7 = &((first_indexes)[index]);
                (*(csharp2cuda_temp_7) = index);
            }
#line 125 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 125 "SequencePathModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, blockDim.x));
        }
    }
#line 132 "SequencePathModule.cs"
    __syncthreads();
#line 133 "SequencePathModule.cs"
#line 133 "SequencePathModule.cs"
    bool csharp2cuda_temp_8 = (output)->valid;
    if ((!(csharp2cuda_temp_8)))
    {
#line 134 "SequencePathModule.cs"
        return;
    }
#line 136 "SequencePathModule.cs"
    unsigned long long* source_keys = first_keys;
#line 137 "SequencePathModule.cs"
    unsigned long long* destination_keys = second_keys;
#line 138 "SequencePathModule.cs"
    int* source_indexes = first_indexes;
#line 139 "SequencePathModule.cs"
    int* destination_indexes = second_indexes;
#line 140 "SequencePathModule.cs"
    {
#line 140 "SequencePathModule.cs"
        int bit = 0;
        while (true)
        {
            if (!(((bit) < (64))))
                break;
#line 141 "SequencePathModule.cs"
            {
#line 142 "SequencePathModule.cs"
                {
#line 142 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 143 "SequencePathModule.cs"
                        {
#line 144 "SequencePathModule.cs"
                            long long csharp2cuda_temp_12 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 144 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_12);
#line 145 "SequencePathModule.cs"
                            long long csharp2cuda_temp_13 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 145 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_13);
#line 146 "SequencePathModule.cs"
                            int zeros = 0;
#line 147 "SequencePathModule.cs"
                            {
#line 147 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 148 "SequencePathModule.cs"
#line 148 "SequencePathModule.cs"
                                    unsigned long long csharp2cuda_temp_15 = (source_keys)[index];
                                    if (((((csharp2cuda_u64_shr(csharp2cuda_temp_15, bit)) & (1ull))) == (0ull)))
                                    {
#line 149 "SequencePathModule.cs"
#line 149 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_16 = &(zeros);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
#line 147 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_14 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                                }
                            }
#line 150 "SequencePathModule.cs"
#line 150 "SequencePathModule.cs"
                            int* csharp2cuda_temp_17 = &((zero_counts)[lane]);
                            (*(csharp2cuda_temp_17) = zeros);
                        }
#line 142 "SequencePathModule.cs"
                        int* csharp2cuda_temp_10 = &(lane);
#line 142 "SequencePathModule.cs"
                        int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                        (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, blockDim.x));
                    }
                }
#line 152 "SequencePathModule.cs"
                __syncthreads();
#line 153 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 154 "SequencePathModule.cs"
                {
#line 155 "SequencePathModule.cs"
                    int prefix = 0;
#line 156 "SequencePathModule.cs"
                    {
#line 156 "SequencePathModule.cs"
                        int lane = 0;
                        while (true)
                        {
                            if (!(((lane) < (virtual_lanes))))
                                break;
#line 157 "SequencePathModule.cs"
                            {
#line 158 "SequencePathModule.cs"
#line 158 "SequencePathModule.cs"
                                int* csharp2cuda_temp_19 = &((zero_prefix)[lane]);
                                (*(csharp2cuda_temp_19) = prefix);
#line 159 "SequencePathModule.cs"
#line 159 "SequencePathModule.cs"
                                int* csharp2cuda_temp_20 = &(prefix);
#line 159 "SequencePathModule.cs"
                                int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 159 "SequencePathModule.cs"
                                int csharp2cuda_temp_22 = (zero_counts)[lane];
                                (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, csharp2cuda_temp_22));
                            }
#line 156 "SequencePathModule.cs"
                            int* csharp2cuda_temp_18 = &(lane);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                        }
                    }
#line 161 "SequencePathModule.cs"
#line 161 "SequencePathModule.cs"
                    int* csharp2cuda_temp_23 = &((output)->columns);
                    (*(csharp2cuda_temp_23) = prefix);
                }
#line 163 "SequencePathModule.cs"
                __syncthreads();
#line 164 "SequencePathModule.cs"
                {
#line 164 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 165 "SequencePathModule.cs"
                        {
#line 166 "SequencePathModule.cs"
                            long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 166 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_26);
#line 167 "SequencePathModule.cs"
                            long long csharp2cuda_temp_27 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 167 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_27);
#line 168 "SequencePathModule.cs"
                            int zero_destination = (zero_prefix)[lane];
#line 169 "SequencePathModule.cs"
                            int csharp2cuda_temp_28 = (output)->columns;
#line 169 "SequencePathModule.cs"
                            int one_destination = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_28, begin), zero_destination);
#line 170 "SequencePathModule.cs"
                            {
#line 170 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 171 "SequencePathModule.cs"
                                    {
#line 172 "SequencePathModule.cs"
                                        unsigned long long key = (source_keys)[index];
#line 173 "SequencePathModule.cs"
                                        int csharp2cuda_temp_30;
#line 173 "SequencePathModule.cs"
                                        if (((((csharp2cuda_u64_shr(key, bit)) & (1ull))) == (0ull)))
                                        {
#line 174 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_31 = &(zero_destination);
#line 173 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                                        }
                                        else
                                        {
#line 175 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_32 = &(one_destination);
#line 173 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                                        }
#line 173 "SequencePathModule.cs"
                                        int destination = csharp2cuda_temp_30;
#line 176 "SequencePathModule.cs"
#line 176 "SequencePathModule.cs"
                                        unsigned long long* csharp2cuda_temp_33 = &((destination_keys)[destination]);
                                        (*(csharp2cuda_temp_33) = key);
#line 177 "SequencePathModule.cs"
#line 177 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_34 = &((destination_indexes)[destination]);
#line 177 "SequencePathModule.cs"
                                        int csharp2cuda_temp_35 = (source_indexes)[index];
                                        (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
                                    }
#line 170 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_29 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
                                }
                            }
                        }
#line 164 "SequencePathModule.cs"
                        int* csharp2cuda_temp_24 = &(lane);
#line 164 "SequencePathModule.cs"
                        int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                        (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
                    }
                }
#line 180 "SequencePathModule.cs"
                __syncthreads();
#line 181 "SequencePathModule.cs"
                unsigned long long* key_swap = source_keys;
#line 182 "SequencePathModule.cs"
#line 182 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_36 = &(source_keys);
                (*(csharp2cuda_temp_36) = destination_keys);
#line 183 "SequencePathModule.cs"
#line 183 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(destination_keys);
                (*(csharp2cuda_temp_37) = key_swap);
#line 184 "SequencePathModule.cs"
                int* index_swap = source_indexes;
#line 185 "SequencePathModule.cs"
#line 185 "SequencePathModule.cs"
                int** csharp2cuda_temp_38 = &(source_indexes);
                (*(csharp2cuda_temp_38) = destination_indexes);
#line 186 "SequencePathModule.cs"
#line 186 "SequencePathModule.cs"
                int** csharp2cuda_temp_39 = &(destination_indexes);
                (*(csharp2cuda_temp_39) = index_swap);
            }
#line 140 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &(bit);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 188 "SequencePathModule.cs"
    {
#line 188 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 189 "SequencePathModule.cs"
#line 189 "SequencePathModule.cs"
            int csharp2cuda_temp_42 = (source_indexes)[index];
#line 189 "SequencePathModule.cs"
            int* csharp2cuda_temp_43 = &((ranks)[csharp2cuda_temp_42]);
            (*(csharp2cuda_temp_43) = index);
#line 188 "SequencePathModule.cs"
            int* csharp2cuda_temp_40 = &(index);
#line 188 "SequencePathModule.cs"
            int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
            (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
        }
    }
#line 190 "SequencePathModule.cs"
    __syncthreads();
}

#line 344 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks)
#line 354 "SequencePathModule.cs"
{
#line 355 "SequencePathModule.cs"
    while (true)
    {
#line 355 "SequencePathModule.cs"
        int csharp2cuda_temp_0 = *(lower_count);
        if (!(((csharp2cuda_temp_0) > (target_lower_count))))
            break;
#line 356 "SequencePathModule.cs"
        {
#line 357 "SequencePathModule.cs"
            int item = (lower_heap)[0];
#line 358 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(lower_heap, lower_count, item, positions, kinds, ranks, true);
#line 366 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(upper_heap, upper_count, item, 1, positions, kinds, ranks, false);
        }
    }
#line 376 "SequencePathModule.cs"
    while (true)
    {
#line 376 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = *(lower_count);
        if (!(((csharp2cuda_temp_1) < (target_lower_count))))
            break;
#line 377 "SequencePathModule.cs"
        {
#line 378 "SequencePathModule.cs"
            int item = (upper_heap)[0];
#line 379 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(upper_heap, upper_count, item, positions, kinds, ranks, false);
#line 387 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(lower_heap, lower_count, item, 0, positions, kinds, ranks, true);
        }
    }
}

#line 525 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value)
#line 531 "SequencePathModule.cs"
{
#line 532 "SequencePathModule.cs"
#line 532 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 532 "SequencePathModule.cs"
    if (!(((count) <= (0))))
    {
#line 532 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((threshold) < (0.0f));
    }
    else
    {
#line 532 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 533 "SequencePathModule.cs"
        return false;
    }
#line 534 "SequencePathModule.cs"
    long long recurrent = ((long long)(0));
#line 535 "SequencePathModule.cs"
    long long total = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 536 "SequencePathModule.cs"
    {
#line 536 "SequencePathModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 537 "SequencePathModule.cs"
            {
#line 537 "SequencePathModule.cs"
                int right = 0;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 538 "SequencePathModule.cs"
#line 538 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[left];
#line 538 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[right];
                    if (((fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4))) <= (threshold)))
                    {
#line 539 "SequencePathModule.cs"
#line 539 "SequencePathModule.cs"
                        long long* csharp2cuda_temp_5 = &(recurrent);
                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                    }
#line 537 "SequencePathModule.cs"
                    int* csharp2cuda_temp_2 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                }
            }
#line 536 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 540 "SequencePathModule.cs"
#line 540 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
#line 540 "SequencePathModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(((float)(recurrent)), ((float)(total)));
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 541 "SequencePathModule.cs"
    return true;
}

#line 399 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum)
#line 407 "SequencePathModule.cs"
{
#line 408 "SequencePathModule.cs"
    int head = 0;
#line 409 "SequencePathModule.cs"
    int tail = 0;
#line 410 "SequencePathModule.cs"
    {
#line 410 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 411 "SequencePathModule.cs"
            {
#line 412 "SequencePathModule.cs"
                while (true)
                {
#line 412 "SequencePathModule.cs"
                    bool csharp2cuda_temp_1;
#line 412 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 412 "SequencePathModule.cs"
                        int csharp2cuda_temp_2 = (deque)[head];
#line 412 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) <= (csharp2cuda_i32_sub(index, width)));
                    }
                    else
                    {
#line 412 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 413 "SequencePathModule.cs"
#line 413 "SequencePathModule.cs"
                    int* csharp2cuda_temp_3 = &(head);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
#line 414 "SequencePathModule.cs"
                while (true)
                {
#line 414 "SequencePathModule.cs"
                    bool csharp2cuda_temp_4;
#line 414 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 414 "SequencePathModule.cs"
                        bool csharp2cuda_temp_5;
#line 414 "SequencePathModule.cs"
                        if (minimum)
                        {
#line 415 "SequencePathModule.cs"
                            int csharp2cuda_temp_6 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 415 "SequencePathModule.cs"
                            float csharp2cuda_temp_7 = (values)[csharp2cuda_temp_6];
#line 415 "SequencePathModule.cs"
                            float csharp2cuda_temp_8 = (values)[index];
#line 414 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_7) > (csharp2cuda_temp_8));
                        }
                        else
                        {
#line 416 "SequencePathModule.cs"
                            int csharp2cuda_temp_9 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 416 "SequencePathModule.cs"
                            float csharp2cuda_temp_10 = (values)[csharp2cuda_temp_9];
#line 416 "SequencePathModule.cs"
                            float csharp2cuda_temp_11 = (values)[index];
#line 414 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                        }
#line 414 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = csharp2cuda_temp_5;
                    }
                    else
                    {
#line 414 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = false;
                    }
                    if (!(csharp2cuda_temp_4))
                        break;
#line 417 "SequencePathModule.cs"
                    {
#line 418 "SequencePathModule.cs"
#line 418 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(tail);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                    }
                }
#line 420 "SequencePathModule.cs"
#line 420 "SequencePathModule.cs"
                int* csharp2cuda_temp_13 = &(tail);
#line 420 "SequencePathModule.cs"
                int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 420 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((deque)[csharp2cuda_temp_14]);
                (*(csharp2cuda_temp_15) = index);
#line 421 "SequencePathModule.cs"
                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 422 "SequencePathModule.cs"
#line 422 "SequencePathModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 422 "SequencePathModule.cs"
                    int csharp2cuda_temp_17 = (deque)[head];
#line 422 "SequencePathModule.cs"
                    float csharp2cuda_temp_18 = (values)[csharp2cuda_temp_17];
                    (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
                }
            }
#line 410 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 426 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result)
#line 432 "SequencePathModule.cs"
{
#line 433 "SequencePathModule.cs"
    float sum = 0.0f;
#line 434 "SequencePathModule.cs"
    {
#line 434 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 435 "SequencePathModule.cs"
#line 435 "SequencePathModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 435 "SequencePathModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 435 "SequencePathModule.cs"
            float csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 434 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 436 "SequencePathModule.cs"
#line 436 "SequencePathModule.cs"
    float* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 437 "SequencePathModule.cs"
    {
#line 437 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 438 "SequencePathModule.cs"
            {
#line 439 "SequencePathModule.cs"
#line 439 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 439 "SequencePathModule.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 439 "SequencePathModule.cs"
                float csharp2cuda_temp_8 = (values)[index];
#line 439 "SequencePathModule.cs"
                float csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, __fsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 440 "SequencePathModule.cs"
#line 440 "SequencePathModule.cs"
                float* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 437 "SequencePathModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
}

#line 67 "SequencePathModule.cs"
__device__ void mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns)
#line 72 "SequencePathModule.cs"
{
#line 73 "SequencePathModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 74 "SequencePathModule.cs"
#line 74 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((output)->rows);
    (*(csharp2cuda_temp_0) = rows);
#line 75 "SequencePathModule.cs"
#line 75 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((output)->columns);
    (*(csharp2cuda_temp_1) = columns);
#line 76 "SequencePathModule.cs"
#line 76 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((output)->count);
#line 76 "SequencePathModule.cs"
    int csharp2cuda_temp_3;
#line 76 "SequencePathModule.cs"
    if (((count) > (2147483647LL)))
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_neg(1);
    }
    else
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_from_bits(count);
    }
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 77 "SequencePathModule.cs"
#line 77 "SequencePathModule.cs"
    bool csharp2cuda_temp_4;
#line 77 "SequencePathModule.cs"
    if (!(((rows) < (0))))
    {
#line 77 "SequencePathModule.cs"
        csharp2cuda_temp_4 = ((columns) < (0));
    }
    else
    {
#line 77 "SequencePathModule.cs"
        csharp2cuda_temp_4 = true;
    }
#line 77 "SequencePathModule.cs"
    bool csharp2cuda_temp_5;
#line 77 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_4))
    {
#line 77 "SequencePathModule.cs"
        int csharp2cuda_temp_6 = (output)->capacity;
#line 77 "SequencePathModule.cs"
        csharp2cuda_temp_5 = ((count) > (((long long)(csharp2cuda_temp_6))));
    }
    else
    {
#line 77 "SequencePathModule.cs"
        csharp2cuda_temp_5 = true;
    }
    if (csharp2cuda_temp_5)
#line 78 "SequencePathModule.cs"
    {
#line 79 "SequencePathModule.cs"
#line 79 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
        (*(csharp2cuda_temp_7) = 0);
#line 80 "SequencePathModule.cs"
        return;
    }
}

#line 55 "SequencePathModule.cs"
__device__ void mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
#line 57 "SequencePathModule.cs"
{
#line 58 "SequencePathModule.cs"
#line 58 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((output)->rows);
    (*(csharp2cuda_temp_0) = count);
#line 59 "SequencePathModule.cs"
#line 59 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((output)->count);
    (*(csharp2cuda_temp_1) = count);
#line 60 "SequencePathModule.cs"
#line 60 "SequencePathModule.cs"
    bool csharp2cuda_temp_2;
#line 60 "SequencePathModule.cs"
    if (!(((count) < (0))))
    {
#line 60 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (output)->capacity;
#line 60 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((count) > (csharp2cuda_temp_3));
    }
    else
    {
#line 60 "SequencePathModule.cs"
        csharp2cuda_temp_2 = true;
    }
    if (csharp2cuda_temp_2)
#line 61 "SequencePathModule.cs"
    {
#line 62 "SequencePathModule.cs"
#line 62 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->valid);
        (*(csharp2cuda_temp_4) = 0);
#line 63 "SequencePathModule.cs"
        return;
    }
}

#line 545 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced)
#line 550 "SequencePathModule.cs"
{
#line 551 "SequencePathModule.cs"
    int changes = 0;
#line 552 "SequencePathModule.cs"
    int previous = 0;
#line 553 "SequencePathModule.cs"
    int csharp2cuda_temp_0;
#line 553 "SequencePathModule.cs"
    if (differenced)
    {
#line 553 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 553 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 0;
    }
#line 553 "SequencePathModule.cs"
    int start = csharp2cuda_temp_0;
#line 554 "SequencePathModule.cs"
    {
#line 554 "SequencePathModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 555 "SequencePathModule.cs"
            {
#line 556 "SequencePathModule.cs"
                float csharp2cuda_temp_2;
#line 556 "SequencePathModule.cs"
                if (differenced)
                {
#line 556 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 556 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 556 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = __fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 556 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
#line 556 "SequencePathModule.cs"
                float difference = csharp2cuda_temp_2;
#line 557 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 557 "SequencePathModule.cs"
                if (((difference) > (0.0f)))
                {
#line 557 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = 1;
                }
                else
                {
#line 557 "SequencePathModule.cs"
                    int csharp2cuda_temp_6;
#line 557 "SequencePathModule.cs"
                    if (((difference) < (0.0f)))
                    {
#line 557 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_i32_neg(1);
                    }
                    else
                    {
#line 557 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = 0;
                    }
#line 557 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = csharp2cuda_temp_6;
                }
#line 557 "SequencePathModule.cs"
                int current = csharp2cuda_temp_5;
#line 558 "SequencePathModule.cs"
                if (((current) == (0)))
                {
#line 559 "SequencePathModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 560 "SequencePathModule.cs"
#line 560 "SequencePathModule.cs"
                bool csharp2cuda_temp_7;
#line 560 "SequencePathModule.cs"
                if (((previous) != (0)))
                {
#line 560 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = ((current) != (previous));
                }
                else
                {
#line 560 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = false;
                }
                if (csharp2cuda_temp_7)
                {
#line 561 "SequencePathModule.cs"
#line 561 "SequencePathModule.cs"
                    int* csharp2cuda_temp_8 = &(changes);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
                }
#line 562 "SequencePathModule.cs"
#line 562 "SequencePathModule.cs"
                int* csharp2cuda_temp_9 = &(previous);
                (*(csharp2cuda_temp_9) = current);
            }
            csharp2cuda_for_continue_0:
#line 554 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 564 "SequencePathModule.cs"
    return ((float)(changes));
}

#line 503 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value)
#line 510 "SequencePathModule.cs"
{
#line 511 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 512 "SequencePathModule.cs"
        return false;
    }
#line 513 "SequencePathModule.cs"
    if ((!(((order) > (0.0f)))))
    {
#line 514 "SequencePathModule.cs"
        return false;
    }
#line 515 "SequencePathModule.cs"
    float total = 0.0f;
#line 516 "SequencePathModule.cs"
    {
#line 516 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 517 "SequencePathModule.cs"
            {
#line 518 "SequencePathModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 518 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 518 "SequencePathModule.cs"
                float change = fabsf(__fsub_rn(csharp2cuda_temp_1, csharp2cuda_temp_2));
#line 519 "SequencePathModule.cs"
#line 519 "SequencePathModule.cs"
                float* csharp2cuda_temp_3 = &(total);
#line 519 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 519 "SequencePathModule.cs"
                float csharp2cuda_temp_5;
#line 519 "SequencePathModule.cs"
                if (absolute)
                {
#line 519 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = change;
                }
                else
                {
#line 519 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = mathblocks_power(change, order);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
            }
#line 516 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 521 "SequencePathModule.cs"
#line 521 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
    (*(csharp2cuda_temp_6) = total);
#line 522 "SequencePathModule.cs"
    return isfinite(total);
}