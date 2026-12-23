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

#line 48 "SequencePathModule.cs"
struct MathBlockSequencePathRun
{
    int start;
    int length;
    float value;
};

#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_AbsentSlot_266a34573e852804(int* present, int slot);

#line 56 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Expanding_e39840e81377067f(
    int kind,
    int validity,
    float* x,
    int* present,
    int n,
    float first,
    float second,
    int width,
    int maxMissing,
    float fill,
    float* decayTable,
    float* values,
    int* valid);

#line 32 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_IsFinite_5fb6c452404d2756(float value);

#line 35 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Minimum_eb4eae68d45315b7(float left, float right);

#line 488 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value);

#line 454 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above);

#line 288 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 217 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum);

#line 311 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 253 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 229 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 203 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions);

#line 105 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 473 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count);

#line 773 "SequencePathModule.cs"
__device__ void mathblocks_sequence_masked(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 578 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result);

#line 588 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset);

#line 606 "SequencePathModule.cs"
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

#line 679 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 94 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value);

#line 862 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 55 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result);

#line 111 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output);

#line 354 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks);

#line 535 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value);

#line 409 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum);

#line 436 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result);

#line 75 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns);

#line 61 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count);

#line 555 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced);

#line 513 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value);

#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_AbsentSlot_266a34573e852804(int* present, int slot)
#line 45 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
{
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool csharp2cuda_temp_0;
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    if (((slot) >= (0)))
    {
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        int csharp2cuda_temp_1 = (present)[slot];
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) != (0));
    }
    else
    {
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_0 = false;
    }
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool usable = csharp2cuda_temp_0;
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    int csharp2cuda_temp_2;
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    if (usable)
    {
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_2 = 1;
    }
    return csharp2cuda_temp_2;
}

#line 56 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Expanding_e39840e81377067f(
    int kind,
    int validity,
    float* x,
    int* present,
    int n,
    float first,
    float second,
    int width,
    int maxMissing,
    float fill,
    float* decayTable,
    float* values,
    int* valid)
#line 59 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
{
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    float decay = __fsub_rn(1.0f, first);
#line 61 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    if (((kind) == (0)))
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    {
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        float* csharp2cuda_temp_0 = &((decayTable)[0]);
        (*(csharp2cuda_temp_0) = 1.0f);
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        {
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            int d = 1;
            while (true)
            {
                if (!(((d) <= (csharp2cuda_i32_add(maxMissing, 1)))))
                    break;
#line 65 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float* csharp2cuda_temp_2 = &((decayTable)[d]);
#line 65 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_3 = (decayTable)[csharp2cuda_i32_sub(d, 1)];
                (*(csharp2cuda_temp_2) = __fmul_rn(csharp2cuda_temp_3, decay));
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int* csharp2cuda_temp_1 = &(d);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
    }
#line 68 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool seeded = false;
#line 69 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    int seed = 0;
#line 70 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    int last = 0;
#line 71 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    float state = 0.0f;
#line 72 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    float minimum = 0.0f;
#line 73 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    int absent = width;
#line 74 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    int finite = 1;
#line 75 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    {
#line 75 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        int t = 0;
        while (true)
        {
            if (!(((t) < (n))))
                break;
#line 76 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            {
#line 77 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float value = (x)[t];
#line 78 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_5 = (present)[t];
#line 78 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool here = ((csharp2cuda_temp_5) != (0));
#line 79 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int delta = csharp2cuda_i32_sub(t, last);
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_6;
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (!((!(seeded))))
                {
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_6 = ((csharp2cuda_i32_sub(delta, 1)) > (maxMissing));
                }
                else
                {
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_6 = true;
                }
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool reseed = csharp2cuda_temp_6;
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float a = 1.0f;
#line 85 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((kind) == (0)))
                {
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float* csharp2cuda_temp_7 = &(a);
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    int csharp2cuda_temp_8;
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (((delta) < (csharp2cuda_i32_add(maxMissing, 1))))
                    {
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_8 = delta;
                    }
                    else
                    {
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_8 = csharp2cuda_i32_add(maxMissing, 1);
                    }
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float csharp2cuda_temp_9 = (decayTable)[csharp2cuda_temp_8];
                    (*(csharp2cuda_temp_7) = csharp2cuda_temp_9);
                }
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_10;
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((delta) == (1)))
                {
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_10 = first;
                }
                else
                {
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_10 = __fsub_rn(1.0f, a);
                }
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float c = csharp2cuda_temp_10;
#line 88 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_11;
#line 88 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (reseed)
                {
#line 88 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_11 = value;
                }
                else
                {
#line 88 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_11 = __fadd_rn(__fmul_rn(c, value), __fmul_rn(a, state));
                }
#line 88 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float average = csharp2cuda_temp_11;
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_12;
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (reseed)
                {
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_12 = 0.0f;
                }
                else
                {
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_12 = state;
                }
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float baseState = csharp2cuda_temp_12;
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_13;
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (reseed)
                {
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_13 = 0.0f;
                }
                else
                {
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_13 = minimum;
                }
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float baseMinimum = csharp2cuda_temp_13;
#line 93 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float summed = __fadd_rn(baseState, value);
#line 94 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float deviated = __fadd_rn(baseState, __fsub_rn(value, first));
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_14;
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((value) >= (second)))
                {
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_14 = 1.0f;
                }
                else
                {
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float csharp2cuda_temp_15;
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (((value) <= (first)))
                    {
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_15 = (-(1.0f));
                    }
                    else
                    {
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_15 = baseState;
                    }
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_14 = csharp2cuda_temp_15;
                }
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float raised = csharp2cuda_temp_14;
#line 96 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float reflectedMinimum = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Minimum_eb4eae68d45315b7(baseMinimum, summed);
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_16;
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((kind) == (0)))
                {
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_16 = average;
                }
                else
                {
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    bool csharp2cuda_temp_17;
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (!(((kind) == (1))))
                    {
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_17 = ((kind) == (4));
                    }
                    else
                    {
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_17 = true;
                    }
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float csharp2cuda_temp_18;
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (csharp2cuda_temp_17)
                    {
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_18 = summed;
                    }
                    else
                    {
#line 99 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        float csharp2cuda_temp_19;
#line 99 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        if (((kind) == (2)))
                        {
#line 99 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                            csharp2cuda_temp_19 = deviated;
                        }
                        else
                        {
#line 99 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                            csharp2cuda_temp_19 = raised;
                        }
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_18 = csharp2cuda_temp_19;
                    }
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_16 = csharp2cuda_temp_18;
                }
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float updated = csharp2cuda_temp_16;
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_20;
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((kind) == (4)))
                {
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_20 = __fsub_rn(summed, reflectedMinimum);
                }
                else
                {
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_20 = updated;
                }
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float output = csharp2cuda_temp_20;
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float* csharp2cuda_temp_21 = &(state);
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_22;
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_22 = updated;
                }
                else
                {
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_22 = state;
                }
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float* csharp2cuda_temp_23 = &(minimum);
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                float csharp2cuda_temp_24;
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float csharp2cuda_temp_25;
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (((kind) == (4)))
                    {
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_25 = reflectedMinimum;
                    }
                    else
                    {
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_25 = baseMinimum;
                    }
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_24 = csharp2cuda_temp_25;
                }
                else
                {
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_24 = minimum;
                }
                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int* csharp2cuda_temp_26 = &(seed);
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_27;
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_27 = reseed;
                }
                else
                {
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_27 = false;
                }
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_28;
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (csharp2cuda_temp_27)
                {
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_28 = t;
                }
                else
                {
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_28 = seed;
                }
                (*(csharp2cuda_temp_26) = csharp2cuda_temp_28);
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool* csharp2cuda_temp_29 = &(seeded);
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_30;
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (!(seeded))
                {
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_30 = here;
                }
                else
                {
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_30 = true;
                }
                (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int* csharp2cuda_temp_31 = &(last);
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_32;
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_32 = t;
                }
                else
                {
#line 106 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_32 = last;
                }
                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int* csharp2cuda_temp_33 = &(absent);
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_35 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_AbsentSlot_266a34573e852804(present, t);
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_36 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_AbsentSlot_266a34573e852804(present, csharp2cuda_i32_sub(t, width));
                (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, csharp2cuda_i32_sub(csharp2cuda_temp_35, csharp2cuda_temp_36)));
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int* csharp2cuda_temp_37 = &(finite);
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_38;
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    bool csharp2cuda_temp_39 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_IsFinite_5fb6c452404d2756(value);
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    bool csharp2cuda_temp_40;
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (csharp2cuda_temp_39)
                    {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_40 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_IsFinite_5fb6c452404d2756(output);
                    }
                    else
                    {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_40 = false;
                    }
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_38 = (!(csharp2cuda_temp_40));
                }
                else
                {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_38 = false;
                }
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                int csharp2cuda_temp_41;
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (csharp2cuda_temp_38)
                {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_41 = 0;
                }
                else
                {
#line 110 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_41 = finite;
                }
                (*(csharp2cuda_temp_37) = csharp2cuda_temp_41);
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_42;
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (here)
                {
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_42 = ((csharp2cuda_i32_add(csharp2cuda_i32_sub(t, seed), 1)) >= (width));
                }
                else
                {
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_42 = false;
                }
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool csharp2cuda_temp_43;
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (csharp2cuda_temp_42)
                {
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_43 = ((absent) <= (maxMissing));
                }
                else
                {
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    csharp2cuda_temp_43 = false;
                }
#line 111 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                bool ok = csharp2cuda_temp_43;
#line 112 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                if (((validity) == (0)))
                {
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float* csharp2cuda_temp_44 = &((values)[t]);
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    float csharp2cuda_temp_45;
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (ok)
                    {
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_45 = output;
                    }
                    else
                    {
#line 113 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_45 = fill;
                    }
                    (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
                }
                else
                {
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    int* csharp2cuda_temp_46 = &((valid)[t]);
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    int csharp2cuda_temp_47;
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                    if (ok)
                    {
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_47 = 1;
                    }
                    else
                    {
#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                        csharp2cuda_temp_47 = 0;
                    }
                    (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                }
            }
#line 75 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            int* csharp2cuda_temp_4 = &(t);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    return finite;
}

#line 32 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_IsFinite_5fb6c452404d2756(float value)
#line 32 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
{
#line 32 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    return ((__fsub_rn(value, value)) == (0.0f));
}

#line 35 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Minimum_eb4eae68d45315b7(float left, float right)
#line 36 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
{
#line 37 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool leftSmaller = ((left) < (right));
#line 38 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool rightSmaller = ((right) < (left));
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool csharp2cuda_temp_0;
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    if (((left) == (0.0f)))
    {
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(1.0f, left);
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) < (0.0f));
    }
    else
    {
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_0 = false;
    }
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    bool leftNegativeZero = csharp2cuda_temp_0;
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    float csharp2cuda_temp_2;
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
    if (leftSmaller)
    {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_2 = left;
    }
    else
    {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        float csharp2cuda_temp_3;
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        if (rightSmaller)
        {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            csharp2cuda_temp_3 = right;
        }
        else
        {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            float csharp2cuda_temp_4;
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            if (leftNegativeZero)
            {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                csharp2cuda_temp_4 = left;
            }
            else
            {
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
                csharp2cuda_temp_4 = right;
            }
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
            csharp2cuda_temp_3 = csharp2cuda_temp_4;
        }
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedWindow.cs"
        csharp2cuda_temp_2 = csharp2cuda_temp_3;
    }
    return csharp2cuda_temp_2;
}

#line 488 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value)
#line 494 "SequencePathModule.cs"
{
#line 495 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 496 "SequencePathModule.cs"
        return false;
    }
#line 497 "SequencePathModule.cs"
    float maximum = (values)[0];
#line 498 "SequencePathModule.cs"
    float decline = 0.0f;
#line 499 "SequencePathModule.cs"
    {
#line 499 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 500 "SequencePathModule.cs"
            {
#line 502 "SequencePathModule.cs"
#line 502 "SequencePathModule.cs"
                float* csharp2cuda_temp_1 = &(maximum);
#line 502 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_maximum(maximum, csharp2cuda_temp_2));
#line 503 "SequencePathModule.cs"
                float csharp2cuda_temp_3;
#line 503 "SequencePathModule.cs"
                if ((!(relative)))
                {
#line 504 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[index];
#line 503 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fsub_rn(maximum, csharp2cuda_temp_4);
                }
                else
                {
#line 505 "SequencePathModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
#line 503 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fdiv_rn(__fsub_rn(maximum, csharp2cuda_temp_5), maximum);
                }
#line 503 "SequencePathModule.cs"
                float candidate = csharp2cuda_temp_3;
#line 506 "SequencePathModule.cs"
#line 506 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(decline);
                (*(csharp2cuda_temp_6) = mathblocks_maximum(decline, candidate));
            }
#line 499 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 508 "SequencePathModule.cs"
#line 508 "SequencePathModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = decline);
#line 509 "SequencePathModule.cs"
    return isfinite(decline);
}

#line 454 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above)
#line 460 "SequencePathModule.cs"
{
#line 461 "SequencePathModule.cs"
    int result_index = -1;
#line 462 "SequencePathModule.cs"
    {
#line 462 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 463 "SequencePathModule.cs"
            {
#line 464 "SequencePathModule.cs"
#line 464 "SequencePathModule.cs"
                bool csharp2cuda_temp_1;
#line 464 "SequencePathModule.cs"
                if (at_or_above)
                {
#line 464 "SequencePathModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 464 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_2) >= (threshold));
                }
                else
                {
#line 464 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 464 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) <= (threshold));
                }
                if (csharp2cuda_temp_1)
#line 465 "SequencePathModule.cs"
                {
#line 466 "SequencePathModule.cs"
#line 466 "SequencePathModule.cs"
                    int* csharp2cuda_temp_4 = &(result_index);
                    (*(csharp2cuda_temp_4) = index);
#line 467 "SequencePathModule.cs"
                    break;
                }
            }
#line 462 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 470 "SequencePathModule.cs"
    return ((float)(result_index));
}

#line 288 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 298 "SequencePathModule.cs"
{
#line 299 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 299 "SequencePathModule.cs"
    int position = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 300 "SequencePathModule.cs"
#line 300 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((heap)[position]);
    (*(csharp2cuda_temp_1) = item);
#line 301 "SequencePathModule.cs"
#line 301 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((positions)[item]);
    (*(csharp2cuda_temp_2) = position);
#line 302 "SequencePathModule.cs"
#line 302 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((kinds)[item]);
    (*(csharp2cuda_temp_3) = kind);
#line 303 "SequencePathModule.cs"
    mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
}

#line 217 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum)
#line 223 "SequencePathModule.cs"
{
#line 224 "SequencePathModule.cs"
#line 224 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 224 "SequencePathModule.cs"
    if (maximum)
    {
#line 225 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = (ranks)[left];
#line 225 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = (ranks)[right];
#line 224 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
    }
    else
    {
#line 226 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (ranks)[left];
#line 226 "SequencePathModule.cs"
        int csharp2cuda_temp_4 = (ranks)[right];
#line 224 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_3) < (csharp2cuda_temp_4));
    }
    return csharp2cuda_temp_0;
}

#line 311 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 320 "SequencePathModule.cs"
{
#line 321 "SequencePathModule.cs"
    int position = (positions)[item];
#line 322 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 322 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_pre_decrement(*(csharp2cuda_temp_0));
#line 322 "SequencePathModule.cs"
    int replacement = (heap)[csharp2cuda_temp_1];
#line 323 "SequencePathModule.cs"
#line 323 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((kinds)[item]);
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_neg(1));
#line 324 "SequencePathModule.cs"
#line 324 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((positions)[item]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_neg(1));
#line 325 "SequencePathModule.cs"
#line 325 "SequencePathModule.cs"
    int csharp2cuda_temp_4 = *(count);
    if (((position) >= (csharp2cuda_temp_4)))
    {
#line 326 "SequencePathModule.cs"
        return;
    }
#line 327 "SequencePathModule.cs"
#line 327 "SequencePathModule.cs"
    int* csharp2cuda_temp_5 = &((heap)[position]);
    (*(csharp2cuda_temp_5) = replacement);
#line 328 "SequencePathModule.cs"
#line 328 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[replacement]);
    (*(csharp2cuda_temp_6) = position);
#line 329 "SequencePathModule.cs"
#line 329 "SequencePathModule.cs"
    bool csharp2cuda_temp_7;
#line 329 "SequencePathModule.cs"
    if (((position) > (0)))
    {
#line 330 "SequencePathModule.cs"
        int csharp2cuda_temp_8 = (heap)[position];
#line 331 "SequencePathModule.cs"
        int csharp2cuda_temp_9 = (heap)[csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1)];
#line 329 "SequencePathModule.cs"
        csharp2cuda_temp_7 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_8, csharp2cuda_temp_9, ranks, maximum);
    }
    else
    {
#line 329 "SequencePathModule.cs"
        csharp2cuda_temp_7 = false;
    }
    if (csharp2cuda_temp_7)
#line 334 "SequencePathModule.cs"
    {
#line 335 "SequencePathModule.cs"
        mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
    }
    else
#line 343 "SequencePathModule.cs"
    {
#line 344 "SequencePathModule.cs"
#line 346 "SequencePathModule.cs"
        int csharp2cuda_temp_10 = *(count);
        mathblocks_sequence_heap_sift_down(heap, csharp2cuda_temp_10, position, positions, ranks, maximum);
    }
}

#line 253 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 261 "SequencePathModule.cs"
{
#line 262 "SequencePathModule.cs"
    while (true)
    {
        if (!(true))
            break;
#line 263 "SequencePathModule.cs"
        {
#line 264 "SequencePathModule.cs"
            int left = csharp2cuda_i32_add(csharp2cuda_i32_mul(position, 2), 1);
#line 265 "SequencePathModule.cs"
            if (((left) >= (count)))
            {
#line 266 "SequencePathModule.cs"
                return;
            }
#line 267 "SequencePathModule.cs"
            int right = csharp2cuda_i32_add(left, 1);
#line 268 "SequencePathModule.cs"
            bool csharp2cuda_temp_0;
#line 268 "SequencePathModule.cs"
            if (((right) < (count)))
            {
#line 269 "SequencePathModule.cs"
                int csharp2cuda_temp_1 = (heap)[right];
#line 270 "SequencePathModule.cs"
                int csharp2cuda_temp_2 = (heap)[left];
#line 268 "SequencePathModule.cs"
                csharp2cuda_temp_0 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_1, csharp2cuda_temp_2, ranks, maximum);
            }
            else
            {
#line 268 "SequencePathModule.cs"
                csharp2cuda_temp_0 = false;
            }
#line 268 "SequencePathModule.cs"
            int csharp2cuda_temp_3;
#line 268 "SequencePathModule.cs"
            if (csharp2cuda_temp_0)
            {
#line 268 "SequencePathModule.cs"
                csharp2cuda_temp_3 = right;
            }
            else
            {
#line 268 "SequencePathModule.cs"
                csharp2cuda_temp_3 = left;
            }
#line 268 "SequencePathModule.cs"
            int selected = csharp2cuda_temp_3;
#line 275 "SequencePathModule.cs"
#line 276 "SequencePathModule.cs"
            int csharp2cuda_temp_4 = (heap)[selected];
#line 277 "SequencePathModule.cs"
            int csharp2cuda_temp_5 = (heap)[position];
#line 275 "SequencePathModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_4, csharp2cuda_temp_5, ranks, maximum);
            if ((!(csharp2cuda_temp_6)))
#line 280 "SequencePathModule.cs"
            {
#line 281 "SequencePathModule.cs"
                return;
            }
#line 283 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
#line 284 "SequencePathModule.cs"
#line 284 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &(position);
            (*(csharp2cuda_temp_7) = selected);
        }
    }
}

#line 229 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 236 "SequencePathModule.cs"
{
#line 237 "SequencePathModule.cs"
    while (true)
    {
        if (!(((position) > (0))))
            break;
#line 238 "SequencePathModule.cs"
        {
#line 239 "SequencePathModule.cs"
            int parent = csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1);
#line 240 "SequencePathModule.cs"
#line 241 "SequencePathModule.cs"
            int csharp2cuda_temp_0 = (heap)[position];
#line 242 "SequencePathModule.cs"
            int csharp2cuda_temp_1 = (heap)[parent];
#line 240 "SequencePathModule.cs"
            bool csharp2cuda_temp_2 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_0, csharp2cuda_temp_1, ranks, maximum);
            if ((!(csharp2cuda_temp_2)))
#line 245 "SequencePathModule.cs"
            {
#line 246 "SequencePathModule.cs"
                break;
            }
#line 248 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
#line 249 "SequencePathModule.cs"
#line 249 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &(position);
            (*(csharp2cuda_temp_3) = parent);
        }
    }
}

#line 203 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions)
#line 209 "SequencePathModule.cs"
{
#line 210 "SequencePathModule.cs"
    int value = (heap)[left];
#line 211 "SequencePathModule.cs"
#line 211 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((heap)[left]);
#line 211 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (heap)[right];
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 212 "SequencePathModule.cs"
#line 212 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((heap)[right]);
    (*(csharp2cuda_temp_2) = value);
#line 213 "SequencePathModule.cs"
#line 213 "SequencePathModule.cs"
    int csharp2cuda_temp_3 = (heap)[left];
#line 213 "SequencePathModule.cs"
    int* csharp2cuda_temp_4 = &((positions)[csharp2cuda_temp_3]);
    (*(csharp2cuda_temp_4) = left);
#line 214 "SequencePathModule.cs"
#line 214 "SequencePathModule.cs"
    int csharp2cuda_temp_5 = (heap)[right];
#line 214 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[csharp2cuda_temp_5]);
    (*(csharp2cuda_temp_6) = right);
}

#line 105 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value)
#line 107 "SequencePathModule.cs"
{
#line 108 "SequencePathModule.cs"
#line 108 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 108 "SequencePathModule.cs"
    if (((value) > (0)))
    {
#line 108 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 108 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 473 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count)
#line 477 "SequencePathModule.cs"
{
#line 478 "SequencePathModule.cs"
    int maximum = 0;
#line 479 "SequencePathModule.cs"
    int current = 0;
#line 480 "SequencePathModule.cs"
    {
#line 480 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 481 "SequencePathModule.cs"
            {
#line 482 "SequencePathModule.cs"
#line 482 "SequencePathModule.cs"
                int* csharp2cuda_temp_1 = &(current);
#line 482 "SequencePathModule.cs"
                bool csharp2cuda_temp_2 = (values)[index];
#line 482 "SequencePathModule.cs"
                int csharp2cuda_temp_3;
#line 482 "SequencePathModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 482 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_add(current, 1);
                }
                else
                {
#line 482 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = 0;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 483 "SequencePathModule.cs"
#line 483 "SequencePathModule.cs"
                int* csharp2cuda_temp_4 = &(maximum);
#line 483 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 483 "SequencePathModule.cs"
                if (((maximum) > (current)))
                {
#line 483 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = maximum;
                }
                else
                {
#line 483 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = current;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 480 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 485 "SequencePathModule.cs"
    return ((float)(maximum));
}

#line 773 "SequencePathModule.cs"
__device__ void mathblocks_sequence_masked(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 779 "SequencePathModule.cs"
{
#line 780 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 781 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 782 "SequencePathModule.cs"
    {
#line 783 "SequencePathModule.cs"
        int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 45), 2);
#line 784 "SequencePathModule.cs"
        bool sibling = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 785 "SequencePathModule.cs"
        int csharp2cuda_temp_0;
#line 785 "SequencePathModule.cs"
        if (((kind) == (3)))
        {
#line 785 "SequencePathModule.cs"
            csharp2cuda_temp_0 = 2;
        }
        else
        {
#line 785 "SequencePathModule.cs"
            bool csharp2cuda_temp_1;
#line 785 "SequencePathModule.cs"
            if (!(((kind) == (0))))
            {
#line 785 "SequencePathModule.cs"
                csharp2cuda_temp_1 = ((kind) == (2));
            }
            else
            {
#line 785 "SequencePathModule.cs"
                csharp2cuda_temp_1 = true;
            }
#line 785 "SequencePathModule.cs"
            int csharp2cuda_temp_2;
#line 785 "SequencePathModule.cs"
            if (csharp2cuda_temp_1)
            {
#line 785 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 1;
            }
            else
            {
#line 785 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 0;
            }
#line 785 "SequencePathModule.cs"
            csharp2cuda_temp_0 = csharp2cuda_temp_2;
        }
#line 785 "SequencePathModule.cs"
        int parameter_count = csharp2cuda_temp_0;
#line 786 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_3 = (inputs)[0];
#line 786 "SequencePathModule.cs"
        const MathBlockSlot* series = csharp2cuda_temp_3;
#line 787 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_4 = (inputs)[1];
#line 787 "SequencePathModule.cs"
        const MathBlockSlot* presence = csharp2cuda_temp_4;
#line 788 "SequencePathModule.cs"
        int count = (series)->count;
#line 789 "SequencePathModule.cs"
#line 789 "SequencePathModule.cs"
        int csharp2cuda_temp_5;
#line 789 "SequencePathModule.cs"
        if (sibling)
        {
#line 789 "SequencePathModule.cs"
            csharp2cuda_temp_5 = 4;
        }
        else
        {
#line 789 "SequencePathModule.cs"
            csharp2cuda_temp_5 = 5;
        }
        if (((input_count) != (csharp2cuda_i32_add(csharp2cuda_temp_5, parameter_count))))
        {
#line 790 "SequencePathModule.cs"
#line 790 "SequencePathModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
#line 791 "SequencePathModule.cs"
        {
#line 791 "SequencePathModule.cs"
            int index = 0;
            while (true)
            {
#line 791 "SequencePathModule.cs"
                bool csharp2cuda_temp_8 = (output)->valid;
#line 791 "SequencePathModule.cs"
                bool csharp2cuda_temp_9;
#line 791 "SequencePathModule.cs"
                if (csharp2cuda_temp_8)
                {
#line 791 "SequencePathModule.cs"
                    csharp2cuda_temp_9 = ((index) < (input_count));
                }
                else
                {
#line 791 "SequencePathModule.cs"
                    csharp2cuda_temp_9 = false;
                }
                if (!(csharp2cuda_temp_9))
                    break;
#line 792 "SequencePathModule.cs"
                {
#line 793 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 793 "SequencePathModule.cs"
                    const MathBlockSlot* checked_input = csharp2cuda_temp_10;
#line 794 "SequencePathModule.cs"
#line 794 "SequencePathModule.cs"
                    bool csharp2cuda_temp_11 = (checked_input)->valid;
                    if ((!(csharp2cuda_temp_11)))
                    {
#line 795 "SequencePathModule.cs"
#line 795 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &((output)->valid);
                        (*(csharp2cuda_temp_12) = 0);
                    }
                }
#line 791 "SequencePathModule.cs"
                int* csharp2cuda_temp_7 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
            }
        }
#line 797 "SequencePathModule.cs"
#line 797 "SequencePathModule.cs"
        bool csharp2cuda_temp_13 = (output)->valid;
#line 797 "SequencePathModule.cs"
        bool csharp2cuda_temp_14;
#line 797 "SequencePathModule.cs"
        if (csharp2cuda_temp_13)
        {
#line 797 "SequencePathModule.cs"
            int csharp2cuda_temp_15 = (presence)->count;
#line 797 "SequencePathModule.cs"
            csharp2cuda_temp_14 = ((csharp2cuda_temp_15) != (count));
        }
        else
        {
#line 797 "SequencePathModule.cs"
            csharp2cuda_temp_14 = false;
        }
        if (csharp2cuda_temp_14)
        {
#line 798 "SequencePathModule.cs"
#line 798 "SequencePathModule.cs"
            int* csharp2cuda_temp_16 = &((output)->valid);
            (*(csharp2cuda_temp_16) = 0);
        }
#line 799 "SequencePathModule.cs"
        float first = 0.0f;
#line 800 "SequencePathModule.cs"
        float second = 0.0f;
#line 801 "SequencePathModule.cs"
        float width_value = 0.0f;
#line 802 "SequencePathModule.cs"
        float missing_value = 0.0f;
#line 803 "SequencePathModule.cs"
        float fill = 0.0f;
#line 804 "SequencePathModule.cs"
        if ((output)->valid)
#line 805 "SequencePathModule.cs"
        {
#line 806 "SequencePathModule.cs"
            if (((parameter_count) > (0)))
#line 807 "SequencePathModule.cs"
            {
#line 808 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_17 = (inputs)[2];
#line 808 "SequencePathModule.cs"
                const MathBlockSlot* first_slot = csharp2cuda_temp_17;
#line 809 "SequencePathModule.cs"
#line 809 "SequencePathModule.cs"
                float* csharp2cuda_temp_18 = &(first);
#line 809 "SequencePathModule.cs"
                float csharp2cuda_temp_19 = (first_slot)->scalar_value;
                (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
            }
#line 811 "SequencePathModule.cs"
            if (((parameter_count) > (1)))
#line 812 "SequencePathModule.cs"
            {
#line 813 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_20 = (inputs)[3];
#line 813 "SequencePathModule.cs"
                const MathBlockSlot* second_slot = csharp2cuda_temp_20;
#line 814 "SequencePathModule.cs"
#line 814 "SequencePathModule.cs"
                float* csharp2cuda_temp_21 = &(second);
#line 814 "SequencePathModule.cs"
                float csharp2cuda_temp_22 = (second_slot)->scalar_value;
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
            }
#line 816 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_23 = (inputs)[csharp2cuda_i32_add(2, parameter_count)];
#line 816 "SequencePathModule.cs"
            const MathBlockSlot* width_slot = csharp2cuda_temp_23;
#line 817 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_24 = (inputs)[csharp2cuda_i32_add(3, parameter_count)];
#line 817 "SequencePathModule.cs"
            const MathBlockSlot* missing_slot = csharp2cuda_temp_24;
#line 818 "SequencePathModule.cs"
#line 818 "SequencePathModule.cs"
            float* csharp2cuda_temp_25 = &(width_value);
#line 818 "SequencePathModule.cs"
            float csharp2cuda_temp_26 = (width_slot)->scalar_value;
            (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
#line 819 "SequencePathModule.cs"
#line 819 "SequencePathModule.cs"
            float* csharp2cuda_temp_27 = &(missing_value);
#line 819 "SequencePathModule.cs"
            float csharp2cuda_temp_28 = (missing_slot)->scalar_value;
            (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 820 "SequencePathModule.cs"
            if ((!(sibling)))
#line 821 "SequencePathModule.cs"
            {
#line 822 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_29 = (inputs)[csharp2cuda_i32_add(4, parameter_count)];
#line 822 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_29;
#line 823 "SequencePathModule.cs"
#line 823 "SequencePathModule.cs"
                float* csharp2cuda_temp_30 = &(fill);
#line 823 "SequencePathModule.cs"
                float csharp2cuda_temp_31 = (fill_slot)->scalar_value;
                (*(csharp2cuda_temp_30) = csharp2cuda_temp_31);
            }
#line 825 "SequencePathModule.cs"
#line 825 "SequencePathModule.cs"
            bool csharp2cuda_temp_32;
#line 825 "SequencePathModule.cs"
            if (((kind) == (0)))
            {
#line 825 "SequencePathModule.cs"
                bool csharp2cuda_temp_33;
#line 825 "SequencePathModule.cs"
                if (((first) > (0.0f)))
                {
#line 825 "SequencePathModule.cs"
                    csharp2cuda_temp_33 = ((first) <= (1.0f));
                }
                else
                {
#line 825 "SequencePathModule.cs"
                    csharp2cuda_temp_33 = false;
                }
#line 825 "SequencePathModule.cs"
                csharp2cuda_temp_32 = (!(csharp2cuda_temp_33));
            }
            else
            {
#line 825 "SequencePathModule.cs"
                csharp2cuda_temp_32 = false;
            }
            if (csharp2cuda_temp_32)
            {
#line 826 "SequencePathModule.cs"
#line 826 "SequencePathModule.cs"
                int* csharp2cuda_temp_34 = &((output)->valid);
                (*(csharp2cuda_temp_34) = 0);
            }
#line 827 "SequencePathModule.cs"
#line 827 "SequencePathModule.cs"
            bool csharp2cuda_temp_35;
#line 827 "SequencePathModule.cs"
            if (((kind) == (3)))
            {
#line 827 "SequencePathModule.cs"
                csharp2cuda_temp_35 = (!(((first) < (second))));
            }
            else
            {
#line 827 "SequencePathModule.cs"
                csharp2cuda_temp_35 = false;
            }
            if (csharp2cuda_temp_35)
            {
#line 828 "SequencePathModule.cs"
#line 828 "SequencePathModule.cs"
                int* csharp2cuda_temp_36 = &((output)->valid);
                (*(csharp2cuda_temp_36) = 0);
            }
#line 829 "SequencePathModule.cs"
#line 829 "SequencePathModule.cs"
            bool csharp2cuda_temp_37;
#line 829 "SequencePathModule.cs"
            if (!((!(((__fsub_rn(width_value, width_value)) == (0.0f))))))
            {
#line 829 "SequencePathModule.cs"
                csharp2cuda_temp_37 = (!(((width_value) >= (1.0f))));
            }
            else
            {
#line 829 "SequencePathModule.cs"
                csharp2cuda_temp_37 = true;
            }
#line 829 "SequencePathModule.cs"
            bool csharp2cuda_temp_38;
#line 829 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_37))
            {
#line 829 "SequencePathModule.cs"
                csharp2cuda_temp_38 = ((width_value) != (truncf(width_value)));
            }
            else
            {
#line 829 "SequencePathModule.cs"
                csharp2cuda_temp_38 = true;
            }
            if (csharp2cuda_temp_38)
            {
#line 830 "SequencePathModule.cs"
#line 830 "SequencePathModule.cs"
                int* csharp2cuda_temp_39 = &((output)->valid);
                (*(csharp2cuda_temp_39) = 0);
            }
#line 831 "SequencePathModule.cs"
#line 831 "SequencePathModule.cs"
            bool csharp2cuda_temp_40;
#line 831 "SequencePathModule.cs"
            if (!((!(((missing_value) >= (0.0f))))))
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_40 = ((missing_value) != (truncf(missing_value)));
            }
            else
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_40 = true;
            }
#line 831 "SequencePathModule.cs"
            bool csharp2cuda_temp_41;
#line 831 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_40))
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_41 = (!(((missing_value) < (width_value))));
            }
            else
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_41 = true;
            }
            if (csharp2cuda_temp_41)
            {
#line 832 "SequencePathModule.cs"
#line 832 "SequencePathModule.cs"
                int* csharp2cuda_temp_42 = &((output)->valid);
                (*(csharp2cuda_temp_42) = 0);
            }
        }
#line 834 "SequencePathModule.cs"
#line 834 "SequencePathModule.cs"
        bool csharp2cuda_temp_43 = (output)->valid;
        if ((!(csharp2cuda_temp_43)))
        {
#line 835 "SequencePathModule.cs"
            return;
        }
#line 836 "SequencePathModule.cs"
#line 836 "SequencePathModule.cs"
        bool csharp2cuda_temp_44 = mathblocks_sequence_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_44)))
        {
#line 837 "SequencePathModule.cs"
            return;
        }
#line 838 "SequencePathModule.cs"
        if ((output)->valid)
#line 839 "SequencePathModule.cs"
        {
#line 840 "SequencePathModule.cs"
            int csharp2cuda_temp_45;
#line 840 "SequencePathModule.cs"
            if (((width_value) < (__fadd_rn(((float)(count)), 1.0f))))
            {
#line 840 "SequencePathModule.cs"
                csharp2cuda_temp_45 = csharp2cuda_f64_to_i32(width_value);
            }
            else
            {
#line 840 "SequencePathModule.cs"
                csharp2cuda_temp_45 = csharp2cuda_i32_add(count, 1);
            }
#line 840 "SequencePathModule.cs"
            int width = csharp2cuda_temp_45;
#line 841 "SequencePathModule.cs"
            int csharp2cuda_temp_46;
#line 841 "SequencePathModule.cs"
            if (((missing_value) < (((float)(count)))))
            {
#line 841 "SequencePathModule.cs"
                csharp2cuda_temp_46 = csharp2cuda_f64_to_i32(missing_value);
            }
            else
            {
#line 841 "SequencePathModule.cs"
                csharp2cuda_temp_46 = count;
            }
#line 841 "SequencePathModule.cs"
            int missing = csharp2cuda_temp_46;
#line 844 "SequencePathModule.cs"
            int csharp2cuda_temp_47;
#line 844 "SequencePathModule.cs"
            if (sibling)
            {
#line 844 "SequencePathModule.cs"
                csharp2cuda_temp_47 = 1;
            }
            else
            {
#line 844 "SequencePathModule.cs"
                csharp2cuda_temp_47 = 0;
            }
#line 845 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_48 = (series)->data_pointer;
#line 846 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_49 = (presence)->data_pointer;
#line 853 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_50 = (output)->scratch_pointer;
#line 854 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_51 = (output)->data_pointer;
#line 855 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_52 = (output)->data_pointer;
#line 842 "SequencePathModule.cs"
            int masked_finite = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Expanding_e39840e81377067f(kind, csharp2cuda_temp_47, ((float*)(csharp2cuda_temp_48)), ((int*)(csharp2cuda_temp_49)), count, first, second, width, missing, fill, ((float*)(csharp2cuda_temp_50)), ((float*)(csharp2cuda_temp_51)), ((int*)(csharp2cuda_temp_52)));
#line 856 "SequencePathModule.cs"
            if (((masked_finite) == (0)))
            {
#line 857 "SequencePathModule.cs"
#line 857 "SequencePathModule.cs"
                int* csharp2cuda_temp_53 = &((output)->valid);
                (*(csharp2cuda_temp_53) = 0);
            }
        }
    }
}

#line 578 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result)
#line 580 "SequencePathModule.cs"
{
#line 581 "SequencePathModule.cs"
#line 581 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 581 "SequencePathModule.cs"
    if (!(((value) != (truncf(value)))))
    {
#line 581 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 581 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 581 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 581 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 581 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((value) < ((-(2.1474836E+09f))));
    }
    else
    {
#line 581 "SequencePathModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 582 "SequencePathModule.cs"
        return false;
    }
#line 583 "SequencePathModule.cs"
#line 583 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 584 "SequencePathModule.cs"
    return true;
}

#line 588 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset)
#line 594 "SequencePathModule.cs"
{
#line 595 "SequencePathModule.cs"
    long long target = csharp2cuda_i64_add(((long long)(row)), offset);
#line 596 "SequencePathModule.cs"
#line 596 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 596 "SequencePathModule.cs"
    if (!(((target) < (((long long)(0))))))
    {
#line 596 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((target) >= (((long long)(count))));
    }
    else
    {
#line 596 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 597 "SequencePathModule.cs"
        return false;
    }
#line 598 "SequencePathModule.cs"
    if (((offset) < (((long long)(0)))))
    {
#line 599 "SequencePathModule.cs"
#line 599 "SequencePathModule.cs"
        float csharp2cuda_temp_1 = (counts)[row];
        return ((csharp2cuda_temp_1) >= (((float)(csharp2cuda_i64_neg(offset)))));
    }
#line 600 "SequencePathModule.cs"
#line 600 "SequencePathModule.cs"
    float csharp2cuda_temp_2 = (counts)[csharp2cuda_i32_from_bits(target)];
    return ((csharp2cuda_temp_2) >= (((float)(offset))));
}

#line 606 "SequencePathModule.cs"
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
#line 618 "SequencePathModule.cs"
{
#line 619 "SequencePathModule.cs"
#line 619 "SequencePathModule.cs"
    float* csharp2cuda_temp_0 = result;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 620 "SequencePathModule.cs"
    if (((kind) == (0)))
#line 621 "SequencePathModule.cs"
    {
#line 622 "SequencePathModule.cs"
        {
#line 622 "SequencePathModule.cs"
            long long offset = ((long long)(start));
            while (true)
            {
                if (!(((offset) <= (((long long)(end))))))
                    break;
#line 623 "SequencePathModule.cs"
                {
#line 624 "SequencePathModule.cs"
#line 624 "SequencePathModule.cs"
                    bool csharp2cuda_temp_2 = mathblocks_sequence_offset_reachable(counts, count, row, offset);
                    if ((!(csharp2cuda_temp_2)))
                    {
#line 625 "SequencePathModule.cs"
                        return false;
                    }
#line 626 "SequencePathModule.cs"
                    int target = csharp2cuda_i32_from_bits(csharp2cuda_i64_add(((long long)(row)), offset));
#line 627 "SequencePathModule.cs"
#line 627 "SequencePathModule.cs"
                    bool csharp2cuda_temp_3 = (values_valid)[target];
                    if ((!(csharp2cuda_temp_3)))
                    {
#line 628 "SequencePathModule.cs"
                        return false;
                    }
#line 629 "SequencePathModule.cs"
#line 629 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[target];
                    if (((csharp2cuda_temp_4) != (0.0f)))
#line 630 "SequencePathModule.cs"
                    {
#line 631 "SequencePathModule.cs"
#line 631 "SequencePathModule.cs"
                        float* csharp2cuda_temp_5 = result;
                        (*(csharp2cuda_temp_5) = ((float)(offset)));
#line 632 "SequencePathModule.cs"
                        return true;
                    }
                }
#line 622 "SequencePathModule.cs"
                long long* csharp2cuda_temp_1 = &(offset);
                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 635 "SequencePathModule.cs"
#line 635 "SequencePathModule.cs"
        float* csharp2cuda_temp_6 = result;
        (*(csharp2cuda_temp_6) = no_match);
#line 636 "SequencePathModule.cs"
        return true;
    }
#line 638 "SequencePathModule.cs"
    long long before = 0LL;
#line 639 "SequencePathModule.cs"
    if (((start) < (0)))
    {
#line 640 "SequencePathModule.cs"
#line 640 "SequencePathModule.cs"
        long long* csharp2cuda_temp_7 = &(before);
        (*(csharp2cuda_temp_7) = csharp2cuda_i64_neg(((long long)(start))));
    }
#line 641 "SequencePathModule.cs"
    long long after = 0LL;
#line 642 "SequencePathModule.cs"
    if (((end) > (0)))
    {
#line 643 "SequencePathModule.cs"
#line 643 "SequencePathModule.cs"
        long long* csharp2cuda_temp_8 = &(after);
        (*(csharp2cuda_temp_8) = ((long long)(end)));
    }
#line 644 "SequencePathModule.cs"
#line 644 "SequencePathModule.cs"
    bool csharp2cuda_temp_9;
#line 644 "SequencePathModule.cs"
    if (!(((csharp2cuda_i64_add(((long long)(row)), ((long long)(start)))) < (((long long)(0))))))
    {
#line 644 "SequencePathModule.cs"
        float csharp2cuda_temp_10 = (counts)[row];
#line 644 "SequencePathModule.cs"
        csharp2cuda_temp_9 = ((csharp2cuda_temp_10) < (((float)(before))));
    }
    else
    {
#line 644 "SequencePathModule.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
    {
#line 645 "SequencePathModule.cs"
        return false;
    }
#line 646 "SequencePathModule.cs"
    long long last = csharp2cuda_i64_add(((long long)(row)), after);
#line 647 "SequencePathModule.cs"
#line 647 "SequencePathModule.cs"
    bool csharp2cuda_temp_11;
#line 647 "SequencePathModule.cs"
    if (!(((last) >= (((long long)(count))))))
    {
#line 647 "SequencePathModule.cs"
        float csharp2cuda_temp_12 = (counts)[csharp2cuda_i32_from_bits(last)];
#line 647 "SequencePathModule.cs"
        csharp2cuda_temp_11 = ((csharp2cuda_temp_12) < (((float)(after))));
    }
    else
    {
#line 647 "SequencePathModule.cs"
        csharp2cuda_temp_11 = true;
    }
    if (csharp2cuda_temp_11)
    {
#line 648 "SequencePathModule.cs"
        return false;
    }
#line 649 "SequencePathModule.cs"
    long long first = csharp2cuda_i64_add(((long long)(row)), ((long long)(start)));
#line 650 "SequencePathModule.cs"
    float accumulator = 0.0f;
#line 651 "SequencePathModule.cs"
    {
#line 651 "SequencePathModule.cs"
        long long index = first;
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i64_add(((long long)(row)), ((long long)(end)))))))
                break;
#line 652 "SequencePathModule.cs"
            {
#line 653 "SequencePathModule.cs"
#line 653 "SequencePathModule.cs"
                bool csharp2cuda_temp_14 = (values_valid)[csharp2cuda_i32_from_bits(index)];
                if ((!(csharp2cuda_temp_14)))
                {
#line 654 "SequencePathModule.cs"
                    return false;
                }
#line 655 "SequencePathModule.cs"
                if (((kind) == (1)))
#line 656 "SequencePathModule.cs"
                {
#line 657 "SequencePathModule.cs"
#line 657 "SequencePathModule.cs"
                    float* csharp2cuda_temp_15 = &(accumulator);
#line 657 "SequencePathModule.cs"
                    float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 657 "SequencePathModule.cs"
                    float csharp2cuda_temp_17 = (values)[csharp2cuda_i32_from_bits(index)];
                    (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 658 "SequencePathModule.cs"
                    if ((!(isfinite(accumulator))))
                    {
#line 659 "SequencePathModule.cs"
                        return false;
                    }
                }
                else
                {
#line 661 "SequencePathModule.cs"
                    if (((index) == (first)))
#line 662 "SequencePathModule.cs"
                    {
#line 663 "SequencePathModule.cs"
#line 663 "SequencePathModule.cs"
                        float* csharp2cuda_temp_18 = &(accumulator);
#line 663 "SequencePathModule.cs"
                        float csharp2cuda_temp_19 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                    }
                    else
#line 666 "SequencePathModule.cs"
                    {
#line 667 "SequencePathModule.cs"
#line 667 "SequencePathModule.cs"
                        float* csharp2cuda_temp_20 = &(accumulator);
#line 667 "SequencePathModule.cs"
                        float csharp2cuda_temp_21 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_20) = csharp2cuda_f32_maximum(accumulator, csharp2cuda_temp_21));
                    }
                }
            }
#line 651 "SequencePathModule.cs"
            long long* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 670 "SequencePathModule.cs"
#line 670 "SequencePathModule.cs"
    float* csharp2cuda_temp_22 = result;
    (*(csharp2cuda_temp_22) = accumulator);
#line 671 "SequencePathModule.cs"
    return true;
}

#line 679 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 685 "SequencePathModule.cs"
{
#line 686 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 687 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0 = (inputs)[0];
#line 687 "SequencePathModule.cs"
    const MathBlockSlot* series = csharp2cuda_temp_0;
#line 688 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1 = (inputs)[1];
#line 688 "SequencePathModule.cs"
    const MathBlockSlot* flags = csharp2cuda_temp_1;
#line 689 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2 = (inputs)[2];
#line 689 "SequencePathModule.cs"
    const MathBlockSlot* counts_slot = csharp2cuda_temp_2;
#line 690 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_3 = (inputs)[3];
#line 690 "SequencePathModule.cs"
    const MathBlockSlot* start_slot = csharp2cuda_temp_3;
#line 691 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_4 = (inputs)[4];
#line 691 "SequencePathModule.cs"
    const MathBlockSlot* end_slot = csharp2cuda_temp_4;
#line 692 "SequencePathModule.cs"
    int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 37), 2);
#line 693 "SequencePathModule.cs"
    bool validity = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 694 "SequencePathModule.cs"
    int start = 0;
#line 695 "SequencePathModule.cs"
    int end = 0;
#line 696 "SequencePathModule.cs"
    float csharp2cuda_temp_5 = (start_slot)->scalar_value;
#line 696 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &(start);
#line 696 "SequencePathModule.cs"
    bool offsets_valid = mathblocks_sequence_offset(csharp2cuda_temp_5, csharp2cuda_temp_6);
#line 697 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 698 "SequencePathModule.cs"
#line 698 "SequencePathModule.cs"
        bool* csharp2cuda_temp_7 = &(offsets_valid);
#line 698 "SequencePathModule.cs"
        float csharp2cuda_temp_8 = (end_slot)->scalar_value;
#line 698 "SequencePathModule.cs"
        int* csharp2cuda_temp_9 = &(end);
#line 698 "SequencePathModule.cs"
        bool csharp2cuda_temp_10 = mathblocks_sequence_offset(csharp2cuda_temp_8, csharp2cuda_temp_9);
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_10);
    }
#line 699 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 700 "SequencePathModule.cs"
#line 700 "SequencePathModule.cs"
        bool* csharp2cuda_temp_11 = &(offsets_valid);
        (*(csharp2cuda_temp_11) = ((start) <= (end)));
    }
#line 701 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 702 "SequencePathModule.cs"
    {
#line 703 "SequencePathModule.cs"
#line 703 "SequencePathModule.cs"
        int* csharp2cuda_temp_12 = &((output)->valid);
#line 703 "SequencePathModule.cs"
        bool csharp2cuda_temp_13 = (series)->valid;
#line 703 "SequencePathModule.cs"
        bool csharp2cuda_temp_14;
#line 703 "SequencePathModule.cs"
        if (csharp2cuda_temp_13)
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_14 = (flags)->valid;
        }
        else
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_14 = false;
        }
#line 703 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 703 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_15 = (counts_slot)->valid;
        }
        else
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
#line 703 "SequencePathModule.cs"
        bool csharp2cuda_temp_16;
#line 703 "SequencePathModule.cs"
        if (csharp2cuda_temp_15)
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_16 = (start_slot)->valid;
        }
        else
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_16 = false;
        }
#line 703 "SequencePathModule.cs"
        bool csharp2cuda_temp_17;
#line 703 "SequencePathModule.cs"
        if (csharp2cuda_temp_16)
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_17 = (end_slot)->valid;
        }
        else
        {
#line 703 "SequencePathModule.cs"
            csharp2cuda_temp_17 = false;
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_17);
#line 704 "SequencePathModule.cs"
        {
#line 704 "SequencePathModule.cs"
            int index = 5;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 705 "SequencePathModule.cs"
                {
#line 706 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_19 = (inputs)[index];
#line 706 "SequencePathModule.cs"
                    const MathBlockSlot* extra = csharp2cuda_temp_19;
#line 707 "SequencePathModule.cs"
#line 707 "SequencePathModule.cs"
                    int* csharp2cuda_temp_20 = &((output)->valid);
#line 707 "SequencePathModule.cs"
                    bool csharp2cuda_temp_21 = (output)->valid;
#line 707 "SequencePathModule.cs"
                    bool csharp2cuda_temp_22;
#line 707 "SequencePathModule.cs"
                    if (csharp2cuda_temp_21)
                    {
#line 707 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = (extra)->valid;
                    }
                    else
                    {
#line 707 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = false;
                    }
                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_22);
                }
#line 704 "SequencePathModule.cs"
                int* csharp2cuda_temp_18 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
            }
        }
    }
#line 710 "SequencePathModule.cs"
    int csharp2cuda_temp_23 = (flags)->count;
#line 710 "SequencePathModule.cs"
    int csharp2cuda_temp_24 = (series)->count;
#line 710 "SequencePathModule.cs"
    bool csharp2cuda_temp_25;
#line 710 "SequencePathModule.cs"
    if (!(((csharp2cuda_temp_23) != (csharp2cuda_temp_24))))
    {
#line 710 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (counts_slot)->count;
#line 710 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (series)->count;
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_25 = ((csharp2cuda_temp_26) != (csharp2cuda_temp_27));
    }
    else
    {
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_25 = true;
    }
#line 710 "SequencePathModule.cs"
    bool csharp2cuda_temp_28;
#line 710 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_25))
    {
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_28 = (!(offsets_valid));
    }
    else
    {
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_28 = true;
    }
#line 710 "SequencePathModule.cs"
    bool csharp2cuda_temp_29;
#line 710 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_28))
    {
#line 711 "SequencePathModule.cs"
        bool csharp2cuda_temp_30 = (start_slot)->valid;
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_29 = (!(csharp2cuda_temp_30));
    }
    else
    {
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_29 = true;
    }
#line 710 "SequencePathModule.cs"
    bool csharp2cuda_temp_31;
#line 710 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_29))
    {
#line 711 "SequencePathModule.cs"
        bool csharp2cuda_temp_32 = (end_slot)->valid;
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_31 = (!(csharp2cuda_temp_32));
    }
    else
    {
#line 710 "SequencePathModule.cs"
        csharp2cuda_temp_31 = true;
    }
#line 710 "SequencePathModule.cs"
    bool mismatch = csharp2cuda_temp_31;
#line 712 "SequencePathModule.cs"
    {
#line 712 "SequencePathModule.cs"
        int index = 5;
        while (true)
        {
            if (!(((index) < (input_count))))
                break;
#line 713 "SequencePathModule.cs"
#line 713 "SequencePathModule.cs"
            bool* csharp2cuda_temp_34 = &(mismatch);
#line 713 "SequencePathModule.cs"
            bool csharp2cuda_temp_35;
#line 713 "SequencePathModule.cs"
            if (!(mismatch))
            {
#line 713 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_36 = (inputs)[index];
#line 713 "SequencePathModule.cs"
                bool csharp2cuda_temp_37 = (csharp2cuda_temp_36)->valid;
#line 713 "SequencePathModule.cs"
                csharp2cuda_temp_35 = (!(csharp2cuda_temp_37));
            }
            else
            {
#line 713 "SequencePathModule.cs"
                csharp2cuda_temp_35 = true;
            }
            (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
#line 712 "SequencePathModule.cs"
            int* csharp2cuda_temp_33 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
        }
    }
#line 714 "SequencePathModule.cs"
    if (mismatch)
#line 715 "SequencePathModule.cs"
    {
#line 716 "SequencePathModule.cs"
        if (((thread) == (0)))
        {
#line 716 "SequencePathModule.cs"
#line 716 "SequencePathModule.cs"
            int* csharp2cuda_temp_38 = &((output)->valid);
            (*(csharp2cuda_temp_38) = 0);
        }
#line 717 "SequencePathModule.cs"
        return;
    }
#line 719 "SequencePathModule.cs"
#line 719 "SequencePathModule.cs"
    int csharp2cuda_temp_39 = (series)->count;
#line 719 "SequencePathModule.cs"
    bool csharp2cuda_temp_40 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_39);
    if ((!(csharp2cuda_temp_40)))
    {
#line 720 "SequencePathModule.cs"
        return;
    }
#line 721 "SequencePathModule.cs"
    __syncthreads();
#line 722 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_41 = (series)->data_pointer;
#line 722 "SequencePathModule.cs"
    const float* values = ((float*)(csharp2cuda_temp_41));
#line 723 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_42 = (flags)->data_pointer;
#line 723 "SequencePathModule.cs"
    const int* values_valid = ((int*)(csharp2cuda_temp_42));
#line 724 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_43 = (counts_slot)->data_pointer;
#line 724 "SequencePathModule.cs"
    const float* counts = ((float*)(csharp2cuda_temp_43));
#line 725 "SequencePathModule.cs"
    {
#line 725 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
#line 725 "SequencePathModule.cs"
            bool csharp2cuda_temp_46 = (output)->valid;
#line 725 "SequencePathModule.cs"
            bool csharp2cuda_temp_47;
#line 725 "SequencePathModule.cs"
            if (csharp2cuda_temp_46)
            {
#line 725 "SequencePathModule.cs"
                int csharp2cuda_temp_48 = (series)->count;
#line 725 "SequencePathModule.cs"
                csharp2cuda_temp_47 = ((index) < (csharp2cuda_temp_48));
            }
            else
            {
#line 725 "SequencePathModule.cs"
                csharp2cuda_temp_47 = false;
            }
            if (!(csharp2cuda_temp_47))
                break;
#line 726 "SequencePathModule.cs"
            {
#line 727 "SequencePathModule.cs"
#line 727 "SequencePathModule.cs"
                float csharp2cuda_temp_49 = (counts)[index];
#line 727 "SequencePathModule.cs"
                bool csharp2cuda_temp_50;
#line 727 "SequencePathModule.cs"
                if (!((!(((csharp2cuda_temp_49) >= (0.0f))))))
                {
#line 727 "SequencePathModule.cs"
                    float csharp2cuda_temp_51 = (counts)[index];
#line 727 "SequencePathModule.cs"
                    float csharp2cuda_temp_52 = (counts)[index];
#line 727 "SequencePathModule.cs"
                    csharp2cuda_temp_50 = ((csharp2cuda_temp_51) != (truncf(csharp2cuda_temp_52)));
                }
                else
                {
#line 727 "SequencePathModule.cs"
                    csharp2cuda_temp_50 = true;
                }
                if (csharp2cuda_temp_50)
                {
#line 728 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 725 "SequencePathModule.cs"
            int* csharp2cuda_temp_44 = &(index);
#line 725 "SequencePathModule.cs"
            int csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
            (*(csharp2cuda_temp_44) = csharp2cuda_i32_add(csharp2cuda_temp_45, blockDim.x));
        }
    }
#line 730 "SequencePathModule.cs"
    __syncthreads();
#line 731 "SequencePathModule.cs"
#line 731 "SequencePathModule.cs"
    bool csharp2cuda_temp_53 = (output)->valid;
    if ((!(csharp2cuda_temp_53)))
    {
#line 732 "SequencePathModule.cs"
        return;
    }
#line 734 "SequencePathModule.cs"
    float no_match = 0.0f;
#line 735 "SequencePathModule.cs"
    float fill = 0.0f;
#line 736 "SequencePathModule.cs"
    if ((!(validity)))
#line 737 "SequencePathModule.cs"
    {
#line 738 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_54 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 738 "SequencePathModule.cs"
        const MathBlockSlot* fill_slot = csharp2cuda_temp_54;
#line 739 "SequencePathModule.cs"
#line 739 "SequencePathModule.cs"
        float* csharp2cuda_temp_55 = &(fill);
#line 739 "SequencePathModule.cs"
        float csharp2cuda_temp_56 = (fill_slot)->scalar_value;
        (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
#line 740 "SequencePathModule.cs"
        if (((kind) == (0)))
#line 741 "SequencePathModule.cs"
        {
#line 742 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_57 = (inputs)[5];
#line 742 "SequencePathModule.cs"
            const MathBlockSlot* no_match_slot = csharp2cuda_temp_57;
#line 743 "SequencePathModule.cs"
#line 743 "SequencePathModule.cs"
            float* csharp2cuda_temp_58 = &(no_match);
#line 743 "SequencePathModule.cs"
            float csharp2cuda_temp_59 = (no_match_slot)->scalar_value;
            (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
        }
    }
#line 746 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_60 = (output)->data_pointer;
#line 746 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_60));
#line 747 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_61 = (output)->data_pointer;
#line 747 "SequencePathModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_61));
#line 748 "SequencePathModule.cs"
    {
#line 748 "SequencePathModule.cs"
        int row = thread;
        while (true)
        {
#line 748 "SequencePathModule.cs"
            int csharp2cuda_temp_64 = (series)->count;
            if (!(((row) < (csharp2cuda_temp_64))))
                break;
#line 749 "SequencePathModule.cs"
            {
#line 750 "SequencePathModule.cs"
                float value = 0.0f;
#line 752 "SequencePathModule.cs"
                int csharp2cuda_temp_65 = (series)->count;
#line 752 "SequencePathModule.cs"
                float* csharp2cuda_temp_66 = &(value);
#line 751 "SequencePathModule.cs"
                bool row_valid = mathblocks_sequence_offset_row(kind, values, values_valid, counts, csharp2cuda_temp_65, row, start, end, no_match, csharp2cuda_temp_66);
#line 753 "SequencePathModule.cs"
                if (validity)
                {
#line 754 "SequencePathModule.cs"
#line 754 "SequencePathModule.cs"
                    int* csharp2cuda_temp_67 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_67) = row_valid);
                }
                else
                {
#line 756 "SequencePathModule.cs"
#line 756 "SequencePathModule.cs"
                    float* csharp2cuda_temp_68 = &((result)[row]);
#line 756 "SequencePathModule.cs"
                    float csharp2cuda_temp_69;
#line 756 "SequencePathModule.cs"
                    if (row_valid)
                    {
#line 756 "SequencePathModule.cs"
                        csharp2cuda_temp_69 = value;
                    }
                    else
                    {
#line 756 "SequencePathModule.cs"
                        csharp2cuda_temp_69 = fill;
                    }
                    (*(csharp2cuda_temp_68) = csharp2cuda_temp_69);
                }
            }
#line 748 "SequencePathModule.cs"
            int* csharp2cuda_temp_62 = &(row);
#line 748 "SequencePathModule.cs"
            int csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
            (*(csharp2cuda_temp_62) = csharp2cuda_i32_add(csharp2cuda_temp_63, blockDim.x));
        }
    }
}

#line 94 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value)
#line 96 "SequencePathModule.cs"
{
#line 97 "SequencePathModule.cs"
    unsigned long long bits = ((unsigned long long)(__float_as_int(value)));
#line 98 "SequencePathModule.cs"
    if (((value) == (0.0f)))
    {
#line 99 "SequencePathModule.cs"
#line 99 "SequencePathModule.cs"
        unsigned long long* csharp2cuda_temp_0 = &(bits);
        (*(csharp2cuda_temp_0) = 0ull);
    }
#line 100 "SequencePathModule.cs"
#line 100 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_1;
#line 100 "SequencePathModule.cs"
    if (((((bits) & (9223372036854775808ull))) != (0ull)))
    {
#line 100 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (~(bits));
    }
    else
    {
#line 100 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((bits) ^ (9223372036854775808ull));
    }
    return csharp2cuda_temp_1;
}

#line 862 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 868 "SequencePathModule.cs"
{
#line 869 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 870 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 870 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 870 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 870 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 870 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 871 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 871 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 871 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 871 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 871 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 872 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 872 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 872 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 872 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 872 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 873 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 874 "SequencePathModule.cs"
    {
#line 875 "SequencePathModule.cs"
#line 875 "SequencePathModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 876 "SequencePathModule.cs"
#line 876 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 877 "SequencePathModule.cs"
#line 877 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 878 "SequencePathModule.cs"
#line 878 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 879 "SequencePathModule.cs"
#line 879 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 879 "SequencePathModule.cs"
        bool csharp2cuda_temp_8;
#line 879 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 879 "SequencePathModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 879 "SequencePathModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 880 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 881 "SequencePathModule.cs"
#line 881 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 881 "SequencePathModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 881 "SequencePathModule.cs"
            bool csharp2cuda_temp_11;
#line 881 "SequencePathModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 881 "SequencePathModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 881 "SequencePathModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 882 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 883 "SequencePathModule.cs"
#line 883 "SequencePathModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 883 "SequencePathModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 883 "SequencePathModule.cs"
            bool csharp2cuda_temp_14;
#line 883 "SequencePathModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 883 "SequencePathModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 883 "SequencePathModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 885 "SequencePathModule.cs"
    __syncthreads();
#line 886 "SequencePathModule.cs"
#line 886 "SequencePathModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 887 "SequencePathModule.cs"
        return;
    }
#line 889 "SequencePathModule.cs"
    float* csharp2cuda_temp_16;
#line 889 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 889 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 889 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 889 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 889 "SequencePathModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 890 "SequencePathModule.cs"
    float* csharp2cuda_temp_18;
#line 890 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 890 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 890 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 890 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 890 "SequencePathModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 891 "SequencePathModule.cs"
    int* csharp2cuda_temp_20;
#line 891 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 891 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 891 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_21 = (first)->data_pointer;
#line 891 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 891 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_20;
#line 892 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 892 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 893 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 893 "SequencePathModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 899 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 900 "SequencePathModule.cs"
    {
#line 901 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 901 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (second)->count;
#line 901 "SequencePathModule.cs"
        long long total = csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_24)), ((long long)(csharp2cuda_temp_25))), ((long long)(1)));
#line 902 "SequencePathModule.cs"
        int csharp2cuda_temp_26;
#line 902 "SequencePathModule.cs"
        if (((total) > (2147483647LL)))
        {
#line 902 "SequencePathModule.cs"
            csharp2cuda_temp_26 = 2147483647;
        }
        else
        {
#line 902 "SequencePathModule.cs"
            csharp2cuda_temp_26 = csharp2cuda_i32_from_bits(total);
        }
#line 902 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_temp_26;
#line 903 "SequencePathModule.cs"
#line 903 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (first)->count;
#line 903 "SequencePathModule.cs"
        bool csharp2cuda_temp_28;
#line 903 "SequencePathModule.cs"
        if (((csharp2cuda_temp_27) > (0)))
        {
#line 903 "SequencePathModule.cs"
            int csharp2cuda_temp_29 = (second)->count;
#line 903 "SequencePathModule.cs"
            csharp2cuda_temp_28 = ((csharp2cuda_temp_29) > (0));
        }
        else
        {
#line 903 "SequencePathModule.cs"
            csharp2cuda_temp_28 = false;
        }
#line 903 "SequencePathModule.cs"
        bool csharp2cuda_temp_30;
#line 903 "SequencePathModule.cs"
        if (csharp2cuda_temp_28)
        {
#line 903 "SequencePathModule.cs"
            csharp2cuda_temp_30 = mathblocks_result_fits(output, ((long long)(convolution_count)));
        }
        else
        {
#line 903 "SequencePathModule.cs"
            csharp2cuda_temp_30 = false;
        }
        if (csharp2cuda_temp_30)
#line 904 "SequencePathModule.cs"
        {
#line 905 "SequencePathModule.cs"
            {
#line 905 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 906 "SequencePathModule.cs"
                    {
#line 907 "SequencePathModule.cs"
                        int csharp2cuda_temp_33 = (second)->count;
#line 907 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_33, 1));
#line 908 "SequencePathModule.cs"
                        int csharp2cuda_temp_34;
#line 908 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 908 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = low;
                        }
                        else
                        {
#line 908 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = 0;
                        }
#line 908 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_34;
#line 909 "SequencePathModule.cs"
                        int csharp2cuda_temp_35 = (first)->count;
#line 909 "SequencePathModule.cs"
                        int csharp2cuda_temp_36;
#line 909 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_35, 1))))
                        {
#line 909 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = output_index;
                        }
                        else
                        {
#line 909 "SequencePathModule.cs"
                            int csharp2cuda_temp_37 = (first)->count;
#line 909 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = csharp2cuda_i32_sub(csharp2cuda_temp_37, 1);
                        }
#line 909 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_36;
#line 910 "SequencePathModule.cs"
                        float sum = 0.0f;
#line 911 "SequencePathModule.cs"
                        {
#line 911 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 912 "SequencePathModule.cs"
#line 912 "SequencePathModule.cs"
                                float* csharp2cuda_temp_39 = &(sum);
#line 912 "SequencePathModule.cs"
                                float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 912 "SequencePathModule.cs"
                                float csharp2cuda_temp_41 = (a)[left];
#line 912 "SequencePathModule.cs"
                                float csharp2cuda_temp_42 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, __fmul_rn(csharp2cuda_temp_41, csharp2cuda_temp_42)));
#line 911 "SequencePathModule.cs"
                                int* csharp2cuda_temp_38 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                            }
                        }
#line 913 "SequencePathModule.cs"
#line 913 "SequencePathModule.cs"
                        float* csharp2cuda_temp_43 = &((result)[output_index]);
                        (*(csharp2cuda_temp_43) = sum);
                    }
#line 905 "SequencePathModule.cs"
                    int* csharp2cuda_temp_31 = &(output_index);
#line 905 "SequencePathModule.cs"
                    int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                    (*(csharp2cuda_temp_31) = csharp2cuda_i32_add(csharp2cuda_temp_32, blockDim.x));
                }
            }
        }
#line 916 "SequencePathModule.cs"
        __syncthreads();
    }
#line 919 "SequencePathModule.cs"
    switch (opcode)
    {
#line 921 "SequencePathModule.cs"
        case 0:
#line 922 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 923 "SequencePathModule.cs"
            {
#line 924 "SequencePathModule.cs"
#line 924 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (first)->count;
#line 924 "SequencePathModule.cs"
                bool csharp2cuda_temp_45;
#line 924 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_44) <= (0))))
                {
#line 924 "SequencePathModule.cs"
                    int csharp2cuda_temp_46 = (second)->count;
#line 924 "SequencePathModule.cs"
                    csharp2cuda_temp_45 = ((csharp2cuda_temp_46) <= (0));
                }
                else
                {
#line 924 "SequencePathModule.cs"
                    csharp2cuda_temp_45 = true;
                }
                if (csharp2cuda_temp_45)
#line 925 "SequencePathModule.cs"
                {
#line 926 "SequencePathModule.cs"
#line 926 "SequencePathModule.cs"
                    int* csharp2cuda_temp_47 = &((output)->valid);
                    (*(csharp2cuda_temp_47) = 0);
#line 927 "SequencePathModule.cs"
                    break;
                }
#line 929 "SequencePathModule.cs"
                int csharp2cuda_temp_48 = (first)->count;
#line 929 "SequencePathModule.cs"
                int csharp2cuda_temp_49 = (second)->count;
#line 929 "SequencePathModule.cs"
                long long total = csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_48)), ((long long)(csharp2cuda_temp_49))), ((long long)(1)));
#line 930 "SequencePathModule.cs"
                int csharp2cuda_temp_50;
#line 930 "SequencePathModule.cs"
                if (((total) > (2147483647LL)))
                {
#line 930 "SequencePathModule.cs"
                    csharp2cuda_temp_50 = 2147483647;
                }
                else
                {
#line 930 "SequencePathModule.cs"
                    csharp2cuda_temp_50 = csharp2cuda_i32_from_bits(total);
                }
#line 930 "SequencePathModule.cs"
                int count = csharp2cuda_temp_50;
#line 931 "SequencePathModule.cs"
#line 931 "SequencePathModule.cs"
                bool csharp2cuda_temp_51 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_51)))
                {
#line 932 "SequencePathModule.cs"
                    break;
                }
#line 936 "SequencePathModule.cs"
                bool finite = true;
#line 937 "SequencePathModule.cs"
                {
#line 937 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 937 "SequencePathModule.cs"
                        bool csharp2cuda_temp_53 = (output)->valid;
#line 937 "SequencePathModule.cs"
                        bool csharp2cuda_temp_54;
#line 937 "SequencePathModule.cs"
                        if (csharp2cuda_temp_53)
                        {
#line 937 "SequencePathModule.cs"
                            csharp2cuda_temp_54 = ((index) < (count));
                        }
                        else
                        {
#line 937 "SequencePathModule.cs"
                            csharp2cuda_temp_54 = false;
                        }
                        if (!(csharp2cuda_temp_54))
                            break;
#line 938 "SequencePathModule.cs"
#line 938 "SequencePathModule.cs"
                        float csharp2cuda_temp_55 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_55))))
                        {
#line 939 "SequencePathModule.cs"
#line 939 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_56 = &(finite);
                            (*(csharp2cuda_temp_56) = false);
                        }
#line 937 "SequencePathModule.cs"
                        int* csharp2cuda_temp_52 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
                    }
                }
#line 940 "SequencePathModule.cs"
                if (finite)
                {
#line 941 "SequencePathModule.cs"
                    break;
                }
#line 942 "SequencePathModule.cs"
                {
#line 942 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 942 "SequencePathModule.cs"
                        bool csharp2cuda_temp_58 = (output)->valid;
#line 942 "SequencePathModule.cs"
                        bool csharp2cuda_temp_59;
#line 942 "SequencePathModule.cs"
                        if (csharp2cuda_temp_58)
                        {
#line 942 "SequencePathModule.cs"
                            csharp2cuda_temp_59 = ((index) < (count));
                        }
                        else
                        {
#line 942 "SequencePathModule.cs"
                            csharp2cuda_temp_59 = false;
                        }
                        if (!(csharp2cuda_temp_59))
                            break;
#line 943 "SequencePathModule.cs"
#line 943 "SequencePathModule.cs"
                        float* csharp2cuda_temp_60 = &((result)[index]);
                        (*(csharp2cuda_temp_60) = 0.0f);
#line 942 "SequencePathModule.cs"
                        int* csharp2cuda_temp_57 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_57));
                    }
                }
#line 944 "SequencePathModule.cs"
                {
#line 944 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 944 "SequencePathModule.cs"
                        bool csharp2cuda_temp_62 = (output)->valid;
#line 944 "SequencePathModule.cs"
                        bool csharp2cuda_temp_63;
#line 944 "SequencePathModule.cs"
                        if (csharp2cuda_temp_62)
                        {
#line 944 "SequencePathModule.cs"
                            int csharp2cuda_temp_64 = (first)->count;
#line 944 "SequencePathModule.cs"
                            csharp2cuda_temp_63 = ((left) < (csharp2cuda_temp_64));
                        }
                        else
                        {
#line 944 "SequencePathModule.cs"
                            csharp2cuda_temp_63 = false;
                        }
                        if (!(csharp2cuda_temp_63))
                            break;
#line 945 "SequencePathModule.cs"
                        {
#line 946 "SequencePathModule.cs"
                            {
#line 946 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 946 "SequencePathModule.cs"
                                    int csharp2cuda_temp_66 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_66))))
                                        break;
#line 947 "SequencePathModule.cs"
                                    {
#line 948 "SequencePathModule.cs"
#line 948 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_67 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 948 "SequencePathModule.cs"
                                        float csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 948 "SequencePathModule.cs"
                                        float csharp2cuda_temp_69 = (a)[left];
#line 948 "SequencePathModule.cs"
                                        float csharp2cuda_temp_70 = (b)[right];
                                        (*(csharp2cuda_temp_67) = __fadd_rn(csharp2cuda_temp_68, __fmul_rn(csharp2cuda_temp_69, csharp2cuda_temp_70)));
#line 949 "SequencePathModule.cs"
#line 949 "SequencePathModule.cs"
                                        float csharp2cuda_temp_71 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_71))))
                                        {
#line 950 "SequencePathModule.cs"
#line 950 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_72 = &((output)->valid);
                                            (*(csharp2cuda_temp_72) = 0);
                                        }
                                    }
#line 946 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_65 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_65));
                                }
                            }
                        }
#line 944 "SequencePathModule.cs"
                        int* csharp2cuda_temp_61 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
                    }
                }
            }
#line 954 "SequencePathModule.cs"
            break;
#line 955 "SequencePathModule.cs"
        case 1:
#line 956 "SequencePathModule.cs"
            {
#line 957 "SequencePathModule.cs"
                int lag = 0;
#line 958 "SequencePathModule.cs"
#line 958 "SequencePathModule.cs"
                float csharp2cuda_temp_73 = (second)->scalar_value;
#line 958 "SequencePathModule.cs"
                int* csharp2cuda_temp_74 = &(lag);
#line 958 "SequencePathModule.cs"
                bool csharp2cuda_temp_75 = mathblocks_sequence_positive_integer(csharp2cuda_temp_73, csharp2cuda_temp_74);
#line 958 "SequencePathModule.cs"
                bool csharp2cuda_temp_76;
#line 958 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_75))))
                {
#line 958 "SequencePathModule.cs"
                    int csharp2cuda_temp_77 = (first)->count;
#line 958 "SequencePathModule.cs"
                    csharp2cuda_temp_76 = ((lag) >= (csharp2cuda_temp_77));
                }
                else
                {
#line 958 "SequencePathModule.cs"
                    csharp2cuda_temp_76 = true;
                }
                if (csharp2cuda_temp_76)
#line 959 "SequencePathModule.cs"
                {
#line 960 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 960 "SequencePathModule.cs"
#line 960 "SequencePathModule.cs"
                        int* csharp2cuda_temp_78 = &((output)->valid);
                        (*(csharp2cuda_temp_78) = 0);
                    }
#line 961 "SequencePathModule.cs"
                    break;
                }
#line 963 "SequencePathModule.cs"
#line 963 "SequencePathModule.cs"
                int csharp2cuda_temp_79 = (first)->count;
#line 963 "SequencePathModule.cs"
                bool csharp2cuda_temp_80 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_79, lag));
                if ((!(csharp2cuda_temp_80)))
                {
#line 964 "SequencePathModule.cs"
                    break;
                }
#line 965 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 965 "SequencePathModule.cs"
#line 965 "SequencePathModule.cs"
                    float* csharp2cuda_temp_81 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_81) = ((float)(lag)));
                }
#line 966 "SequencePathModule.cs"
                __syncthreads();
#line 967 "SequencePathModule.cs"
                {
#line 967 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 967 "SequencePathModule.cs"
                        bool csharp2cuda_temp_84 = (output)->valid;
#line 967 "SequencePathModule.cs"
                        bool csharp2cuda_temp_85;
#line 967 "SequencePathModule.cs"
                        if (csharp2cuda_temp_84)
                        {
#line 967 "SequencePathModule.cs"
                            int csharp2cuda_temp_86 = (output)->count;
#line 967 "SequencePathModule.cs"
                            csharp2cuda_temp_85 = ((index) < (csharp2cuda_temp_86));
                        }
                        else
                        {
#line 967 "SequencePathModule.cs"
                            csharp2cuda_temp_85 = false;
                        }
                        if (!(csharp2cuda_temp_85))
                            break;
#line 968 "SequencePathModule.cs"
                        {
#line 969 "SequencePathModule.cs"
#line 969 "SequencePathModule.cs"
                            float* csharp2cuda_temp_87 = &((result)[index]);
#line 969 "SequencePathModule.cs"
                            float csharp2cuda_temp_88 = (a)[csharp2cuda_i32_add(index, lag)];
#line 969 "SequencePathModule.cs"
                            float csharp2cuda_temp_89 = (a)[index];
                            (*(csharp2cuda_temp_87) = __fsub_rn(csharp2cuda_temp_88, csharp2cuda_temp_89));
#line 970 "SequencePathModule.cs"
#line 970 "SequencePathModule.cs"
                            float csharp2cuda_temp_90 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_90))))
                            {
#line 970 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 967 "SequencePathModule.cs"
                        int* csharp2cuda_temp_82 = &(index);
#line 967 "SequencePathModule.cs"
                        int csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                        (*(csharp2cuda_temp_82) = csharp2cuda_i32_add(csharp2cuda_temp_83, blockDim.x));
                    }
                }
#line 972 "SequencePathModule.cs"
                break;
            }
#line 974 "SequencePathModule.cs"
        case 2:
#line 975 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 976 "SequencePathModule.cs"
            {
#line 977 "SequencePathModule.cs"
                float alpha = (second)->scalar_value;
#line 978 "SequencePathModule.cs"
#line 978 "SequencePathModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 978 "SequencePathModule.cs"
                bool csharp2cuda_temp_92;
#line 978 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_91) <= (0))))
                {
#line 978 "SequencePathModule.cs"
                    bool csharp2cuda_temp_93;
#line 978 "SequencePathModule.cs"
                    if (((alpha) > (0.0f)))
                    {
#line 978 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = ((alpha) <= (1.0f));
                    }
                    else
                    {
#line 978 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
#line 978 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = (!(csharp2cuda_temp_93));
                }
                else
                {
#line 978 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
#line 979 "SequencePathModule.cs"
                {
#line 980 "SequencePathModule.cs"
#line 980 "SequencePathModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
#line 981 "SequencePathModule.cs"
                    break;
                }
#line 983 "SequencePathModule.cs"
#line 983 "SequencePathModule.cs"
                int csharp2cuda_temp_95 = (first)->count;
#line 983 "SequencePathModule.cs"
                bool csharp2cuda_temp_96 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_95);
                if ((!(csharp2cuda_temp_96)))
                {
#line 984 "SequencePathModule.cs"
                    break;
                }
#line 985 "SequencePathModule.cs"
                if ((output)->valid)
#line 986 "SequencePathModule.cs"
                {
#line 987 "SequencePathModule.cs"
#line 987 "SequencePathModule.cs"
                    float* csharp2cuda_temp_97 = &((result)[0]);
#line 987 "SequencePathModule.cs"
                    float csharp2cuda_temp_98 = (a)[0];
                    (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
#line 988 "SequencePathModule.cs"
                    {
#line 988 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 988 "SequencePathModule.cs"
                            int csharp2cuda_temp_100 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_100))))
                                break;
#line 989 "SequencePathModule.cs"
                            {
#line 990 "SequencePathModule.cs"
#line 990 "SequencePathModule.cs"
                                float* csharp2cuda_temp_101 = &((result)[index]);
#line 990 "SequencePathModule.cs"
                                float csharp2cuda_temp_102 = (a)[index];
#line 990 "SequencePathModule.cs"
                                float csharp2cuda_temp_103 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_101) = __fadd_rn(__fmul_rn(alpha, csharp2cuda_temp_102), __fmul_rn(__fsub_rn(1.0f, alpha), csharp2cuda_temp_103)));
#line 991 "SequencePathModule.cs"
#line 991 "SequencePathModule.cs"
                                float csharp2cuda_temp_104 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_104))))
                                {
#line 992 "SequencePathModule.cs"
#line 992 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_105 = &((output)->valid);
                                    (*(csharp2cuda_temp_105) = 0);
                                }
                            }
#line 988 "SequencePathModule.cs"
                            int* csharp2cuda_temp_99 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_99));
                        }
                    }
                }
            }
#line 996 "SequencePathModule.cs"
            break;
#line 997 "SequencePathModule.cs"
        case 3:
        case 6:
#line 999 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1000 "SequencePathModule.cs"
            {
#line 1001 "SequencePathModule.cs"
                int width = 0;
#line 1002 "SequencePathModule.cs"
#line 1002 "SequencePathModule.cs"
                float csharp2cuda_temp_106 = (second)->scalar_value;
#line 1002 "SequencePathModule.cs"
                int* csharp2cuda_temp_107 = &(width);
#line 1002 "SequencePathModule.cs"
                bool csharp2cuda_temp_108 = mathblocks_sequence_positive_integer(csharp2cuda_temp_106, csharp2cuda_temp_107);
#line 1002 "SequencePathModule.cs"
                bool csharp2cuda_temp_109;
#line 1002 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_108))))
                {
#line 1003 "SequencePathModule.cs"
                    int csharp2cuda_temp_110 = (first)->count;
#line 1002 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = ((width) > (csharp2cuda_temp_110));
                }
                else
                {
#line 1002 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = true;
                }
#line 1002 "SequencePathModule.cs"
                bool csharp2cuda_temp_111;
#line 1002 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_109))
                {
#line 1002 "SequencePathModule.cs"
                    csharp2cuda_temp_111 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1002 "SequencePathModule.cs"
                    csharp2cuda_temp_111 = true;
                }
                if (csharp2cuda_temp_111)
#line 1004 "SequencePathModule.cs"
                {
#line 1005 "SequencePathModule.cs"
#line 1005 "SequencePathModule.cs"
                    int* csharp2cuda_temp_112 = &((output)->valid);
                    (*(csharp2cuda_temp_112) = 0);
                }
                else
#line 1008 "SequencePathModule.cs"
                {
#line 1009 "SequencePathModule.cs"
#line 1009 "SequencePathModule.cs"
                    int csharp2cuda_temp_113 = (first)->count;
#line 1009 "SequencePathModule.cs"
                    bool csharp2cuda_temp_114 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_113, width), 1));
                    if ((!(csharp2cuda_temp_114)))
                    {
#line 1010 "SequencePathModule.cs"
                        break;
                    }
#line 1011 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 1012 "SequencePathModule.cs"
                    int head = 0;
#line 1013 "SequencePathModule.cs"
                    int tail = 0;
#line 1014 "SequencePathModule.cs"
                    {
#line 1014 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1014 "SequencePathModule.cs"
                            int csharp2cuda_temp_116 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_116))))
                                break;
#line 1015 "SequencePathModule.cs"
                            {
#line 1016 "SequencePathModule.cs"
                                while (true)
                                {
#line 1016 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_117;
#line 1016 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 1016 "SequencePathModule.cs"
                                        int csharp2cuda_temp_118 = (deque)[head];
#line 1016 "SequencePathModule.cs"
                                        csharp2cuda_temp_117 = ((csharp2cuda_temp_118) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 1016 "SequencePathModule.cs"
                                        csharp2cuda_temp_117 = false;
                                    }
                                    if (!(csharp2cuda_temp_117))
                                        break;
#line 1017 "SequencePathModule.cs"
#line 1017 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_119 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                                }
#line 1018 "SequencePathModule.cs"
                                while (true)
                                {
#line 1018 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_120;
#line 1018 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 1018 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_121;
#line 1018 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 1019 "SequencePathModule.cs"
                                            int csharp2cuda_temp_122 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 1019 "SequencePathModule.cs"
                                            float csharp2cuda_temp_123 = (a)[csharp2cuda_temp_122];
#line 1019 "SequencePathModule.cs"
                                            float csharp2cuda_temp_124 = (a)[index];
#line 1018 "SequencePathModule.cs"
                                            csharp2cuda_temp_121 = ((csharp2cuda_temp_123) >= (csharp2cuda_temp_124));
                                        }
                                        else
                                        {
#line 1020 "SequencePathModule.cs"
                                            int csharp2cuda_temp_125 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 1020 "SequencePathModule.cs"
                                            float csharp2cuda_temp_126 = (a)[csharp2cuda_temp_125];
#line 1020 "SequencePathModule.cs"
                                            float csharp2cuda_temp_127 = (a)[index];
#line 1018 "SequencePathModule.cs"
                                            csharp2cuda_temp_121 = ((csharp2cuda_temp_126) <= (csharp2cuda_temp_127));
                                        }
#line 1018 "SequencePathModule.cs"
                                        csharp2cuda_temp_120 = csharp2cuda_temp_121;
                                    }
                                    else
                                    {
#line 1018 "SequencePathModule.cs"
                                        csharp2cuda_temp_120 = false;
                                    }
                                    if (!(csharp2cuda_temp_120))
                                        break;
#line 1021 "SequencePathModule.cs"
                                    {
#line 1022 "SequencePathModule.cs"
#line 1022 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_128 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_128));
                                    }
                                }
#line 1024 "SequencePathModule.cs"
#line 1024 "SequencePathModule.cs"
                                int* csharp2cuda_temp_129 = &(tail);
#line 1024 "SequencePathModule.cs"
                                int csharp2cuda_temp_130 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
#line 1024 "SequencePathModule.cs"
                                int* csharp2cuda_temp_131 = &((deque)[csharp2cuda_temp_130]);
                                (*(csharp2cuda_temp_131) = index);
#line 1025 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 1026 "SequencePathModule.cs"
#line 1026 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_132 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 1026 "SequencePathModule.cs"
                                    int csharp2cuda_temp_133 = (deque)[head];
#line 1026 "SequencePathModule.cs"
                                    float csharp2cuda_temp_134 = (a)[csharp2cuda_temp_133];
                                    (*(csharp2cuda_temp_132) = csharp2cuda_temp_134);
                                }
                            }
#line 1014 "SequencePathModule.cs"
                            int* csharp2cuda_temp_115 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
                        }
                    }
                }
            }
#line 1030 "SequencePathModule.cs"
            break;
#line 1031 "SequencePathModule.cs"
        case 4:
        case 9:
#line 1033 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1034 "SequencePathModule.cs"
            {
#line 1035 "SequencePathModule.cs"
                int width = 0;
#line 1036 "SequencePathModule.cs"
#line 1036 "SequencePathModule.cs"
                float csharp2cuda_temp_135 = (second)->scalar_value;
#line 1036 "SequencePathModule.cs"
                int* csharp2cuda_temp_136 = &(width);
#line 1036 "SequencePathModule.cs"
                bool csharp2cuda_temp_137 = mathblocks_sequence_positive_integer(csharp2cuda_temp_135, csharp2cuda_temp_136);
#line 1036 "SequencePathModule.cs"
                bool csharp2cuda_temp_138;
#line 1036 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_137))))
                {
#line 1036 "SequencePathModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 1036 "SequencePathModule.cs"
                    csharp2cuda_temp_138 = ((width) > (csharp2cuda_temp_139));
                }
                else
                {
#line 1036 "SequencePathModule.cs"
                    csharp2cuda_temp_138 = true;
                }
                if (csharp2cuda_temp_138)
#line 1037 "SequencePathModule.cs"
                {
#line 1038 "SequencePathModule.cs"
#line 1038 "SequencePathModule.cs"
                    int* csharp2cuda_temp_140 = &((output)->valid);
                    (*(csharp2cuda_temp_140) = 0);
                }
                else
#line 1041 "SequencePathModule.cs"
                {
#line 1042 "SequencePathModule.cs"
#line 1042 "SequencePathModule.cs"
                    int csharp2cuda_temp_141 = (first)->count;
#line 1042 "SequencePathModule.cs"
                    bool csharp2cuda_temp_142 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_141, width), 1));
                    if ((!(csharp2cuda_temp_142)))
                    {
#line 1043 "SequencePathModule.cs"
                        break;
                    }
#line 1044 "SequencePathModule.cs"
#line 1044 "SequencePathModule.cs"
                    int csharp2cuda_temp_143 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_143, width, result);
#line 1045 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 1046 "SequencePathModule.cs"
                    {
#line 1047 "SequencePathModule.cs"
                        float scale = __fdiv_rn(1.0f, ((float)(width)));
#line 1048 "SequencePathModule.cs"
                        {
#line 1048 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 1048 "SequencePathModule.cs"
                                int csharp2cuda_temp_145 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_145))))
                                    break;
#line 1049 "SequencePathModule.cs"
#line 1049 "SequencePathModule.cs"
                                float* csharp2cuda_temp_146 = &((result)[index]);
#line 1049 "SequencePathModule.cs"
                                float csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
                                (*(csharp2cuda_temp_146) = __fmul_rn(csharp2cuda_temp_147, scale));
#line 1048 "SequencePathModule.cs"
                                int* csharp2cuda_temp_144 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
                            }
                        }
                    }
#line 1051 "SequencePathModule.cs"
                    {
#line 1051 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1051 "SequencePathModule.cs"
                            int csharp2cuda_temp_149 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_149))))
                                break;
#line 1052 "SequencePathModule.cs"
#line 1052 "SequencePathModule.cs"
                            float csharp2cuda_temp_150 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_150))))
                            {
#line 1052 "SequencePathModule.cs"
#line 1052 "SequencePathModule.cs"
                                int* csharp2cuda_temp_151 = &((output)->valid);
                                (*(csharp2cuda_temp_151) = 0);
                            }
#line 1051 "SequencePathModule.cs"
                            int* csharp2cuda_temp_148 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_148));
                        }
                    }
                }
            }
#line 1055 "SequencePathModule.cs"
            break;
#line 1056 "SequencePathModule.cs"
        case 5:
        case 7:
#line 1058 "SequencePathModule.cs"
            {
#line 1059 "SequencePathModule.cs"
                int width = 0;
#line 1060 "SequencePathModule.cs"
                float csharp2cuda_temp_152;
#line 1060 "SequencePathModule.cs"
                if (((opcode) == (5)))
                {
#line 1060 "SequencePathModule.cs"
                    csharp2cuda_temp_152 = 0.5f;
                }
                else
                {
#line 1060 "SequencePathModule.cs"
                    csharp2cuda_temp_152 = (third)->scalar_value;
                }
#line 1060 "SequencePathModule.cs"
                float probability = csharp2cuda_temp_152;
#line 1061 "SequencePathModule.cs"
#line 1061 "SequencePathModule.cs"
                float csharp2cuda_temp_153 = (second)->scalar_value;
#line 1061 "SequencePathModule.cs"
                int* csharp2cuda_temp_154 = &(width);
#line 1061 "SequencePathModule.cs"
                bool csharp2cuda_temp_155 = mathblocks_sequence_positive_integer(csharp2cuda_temp_153, csharp2cuda_temp_154);
#line 1061 "SequencePathModule.cs"
                bool csharp2cuda_temp_156;
#line 1061 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_155))))
                {
#line 1062 "SequencePathModule.cs"
                    int csharp2cuda_temp_157 = (first)->count;
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = ((width) > (csharp2cuda_temp_157));
                }
                else
                {
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = true;
                }
#line 1061 "SequencePathModule.cs"
                bool csharp2cuda_temp_158;
#line 1061 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_156))
                {
#line 1062 "SequencePathModule.cs"
                    bool csharp2cuda_temp_159;
#line 1062 "SequencePathModule.cs"
                    if (((probability) >= (0.0f)))
                    {
#line 1062 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = ((probability) <= (1.0f));
                    }
                    else
                    {
#line 1062 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = false;
                    }
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = (!(csharp2cuda_temp_159));
                }
                else
                {
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = true;
                }
#line 1061 "SequencePathModule.cs"
                bool csharp2cuda_temp_160;
#line 1061 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_158))
                {
#line 1063 "SequencePathModule.cs"
                    bool csharp2cuda_temp_161;
#line 1063 "SequencePathModule.cs"
                    if (((width) > (1)))
                    {
#line 1063 "SequencePathModule.cs"
                        csharp2cuda_temp_161 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1063 "SequencePathModule.cs"
                        csharp2cuda_temp_161 = false;
                    }
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_160 = csharp2cuda_temp_161;
                }
                else
                {
#line 1061 "SequencePathModule.cs"
                    csharp2cuda_temp_160 = true;
                }
                if (csharp2cuda_temp_160)
#line 1064 "SequencePathModule.cs"
                {
#line 1065 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1065 "SequencePathModule.cs"
#line 1065 "SequencePathModule.cs"
                        int* csharp2cuda_temp_162 = &((output)->valid);
                        (*(csharp2cuda_temp_162) = 0);
                    }
#line 1066 "SequencePathModule.cs"
                    break;
                }
#line 1068 "SequencePathModule.cs"
#line 1068 "SequencePathModule.cs"
                int csharp2cuda_temp_163 = (first)->count;
#line 1068 "SequencePathModule.cs"
                bool csharp2cuda_temp_164 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_163, width), 1));
                if ((!(csharp2cuda_temp_164)))
                {
#line 1069 "SequencePathModule.cs"
                    break;
                }
#line 1070 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1071 "SequencePathModule.cs"
                {
#line 1073 "SequencePathModule.cs"
#line 1073 "SequencePathModule.cs"
                    float* csharp2cuda_temp_165 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_165) = probability);
#line 1074 "SequencePathModule.cs"
#line 1074 "SequencePathModule.cs"
                    int* csharp2cuda_temp_166 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_166) = width);
                }
#line 1076 "SequencePathModule.cs"
                __syncthreads();
#line 1077 "SequencePathModule.cs"
                if (((width) == (1)))
#line 1078 "SequencePathModule.cs"
                {
#line 1079 "SequencePathModule.cs"
                    {
#line 1079 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 1079 "SequencePathModule.cs"
                            int csharp2cuda_temp_169 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_169))))
                                break;
#line 1080 "SequencePathModule.cs"
#line 1080 "SequencePathModule.cs"
                            float* csharp2cuda_temp_170 = &((result)[index]);
#line 1080 "SequencePathModule.cs"
                            float csharp2cuda_temp_171 = (a)[index];
                            (*(csharp2cuda_temp_170) = csharp2cuda_temp_171);
#line 1079 "SequencePathModule.cs"
                            int* csharp2cuda_temp_167 = &(index);
#line 1079 "SequencePathModule.cs"
                            int csharp2cuda_temp_168 = *(csharp2cuda_temp_167);
                            (*(csharp2cuda_temp_167) = csharp2cuda_i32_add(csharp2cuda_temp_168, blockDim.x));
                        }
                    }
#line 1081 "SequencePathModule.cs"
                    __syncthreads();
#line 1082 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1083 "SequencePathModule.cs"
                    {
#line 1084 "SequencePathModule.cs"
#line 1084 "SequencePathModule.cs"
                        float* csharp2cuda_temp_172 = &((output)->scalar_value);
#line 1084 "SequencePathModule.cs"
                        int csharp2cuda_temp_173 = (first)->count;
                        (*(csharp2cuda_temp_172) = ((float)(csharp2cuda_temp_173)));
#line 1085 "SequencePathModule.cs"
#line 1085 "SequencePathModule.cs"
                        int* csharp2cuda_temp_174 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_174) = 0);
                    }
#line 1087 "SequencePathModule.cs"
                    break;
                }
#line 1089 "SequencePathModule.cs"
#line 1089 "SequencePathModule.cs"
                bool csharp2cuda_temp_175;
#line 1089 "SequencePathModule.cs"
                if (!(((probability) == (0.0f))))
                {
#line 1089 "SequencePathModule.cs"
                    csharp2cuda_temp_175 = ((probability) == (1.0f));
                }
                else
                {
#line 1089 "SequencePathModule.cs"
                    csharp2cuda_temp_175 = true;
                }
                if (csharp2cuda_temp_175)
#line 1090 "SequencePathModule.cs"
                {
#line 1091 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1092 "SequencePathModule.cs"
                    {
#line 1093 "SequencePathModule.cs"
#line 1095 "SequencePathModule.cs"
                        int csharp2cuda_temp_176 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_176, width, result, ((int*)(scratch)), ((probability) == (0.0f)));
#line 1100 "SequencePathModule.cs"
#line 1100 "SequencePathModule.cs"
                        float* csharp2cuda_temp_177 = &((output)->scalar_value);
#line 1101 "SequencePathModule.cs"
                        int csharp2cuda_temp_178 = (first)->count;
#line 1101 "SequencePathModule.cs"
                        int csharp2cuda_temp_179 = (output)->count;
                        (*(csharp2cuda_temp_177) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_178)), ((long long)(3))), ((long long)(csharp2cuda_temp_179))))));
#line 1102 "SequencePathModule.cs"
#line 1102 "SequencePathModule.cs"
                        int* csharp2cuda_temp_180 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_180) = 0);
                    }
#line 1104 "SequencePathModule.cs"
                    __syncthreads();
#line 1105 "SequencePathModule.cs"
                    break;
                }
#line 1108 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 1109 "SequencePathModule.cs"
#line 1111 "SequencePathModule.cs"
                int csharp2cuda_temp_181 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_181, order_scratch, output);
#line 1114 "SequencePathModule.cs"
#line 1114 "SequencePathModule.cs"
                bool csharp2cuda_temp_182 = (output)->valid;
                if ((!(csharp2cuda_temp_182)))
                {
#line 1115 "SequencePathModule.cs"
                    break;
                }
#line 1116 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 1117 "SequencePathModule.cs"
                int csharp2cuda_temp_183 = (first)->count;
#line 1117 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_183);
#line 1118 "SequencePathModule.cs"
                int csharp2cuda_temp_184 = (first)->count;
#line 1118 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_184)));
#line 1119 "SequencePathModule.cs"
                int csharp2cuda_temp_185 = (first)->count;
#line 1119 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_185);
#line 1120 "SequencePathModule.cs"
                int csharp2cuda_temp_186 = (first)->count;
#line 1120 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_186);
#line 1121 "SequencePathModule.cs"
                int csharp2cuda_temp_187 = (first)->count;
#line 1121 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_187);
#line 1122 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 1123 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 1124 "SequencePathModule.cs"
                int csharp2cuda_temp_188 = (first)->count;
#line 1124 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_188);
#line 1125 "SequencePathModule.cs"
                float quantile_position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 1126 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floorf(quantile_position));
#line 1127 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceilf(quantile_position));
#line 1128 "SequencePathModule.cs"
                float weight = __fsub_rn(quantile_position, ((float)(lower_index)));
#line 1130 "SequencePathModule.cs"
#line 1130 "SequencePathModule.cs"
                int csharp2cuda_temp_189 = (output)->count;
                if (((csharp2cuda_temp_189) == (1)))
#line 1131 "SequencePathModule.cs"
                {
#line 1132 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1133 "SequencePathModule.cs"
                    {
#line 1134 "SequencePathModule.cs"
                        int csharp2cuda_temp_190 = (first_indexes)[lower_index];
#line 1134 "SequencePathModule.cs"
                        float lower_value = (a)[csharp2cuda_temp_190];
#line 1135 "SequencePathModule.cs"
                        int csharp2cuda_temp_191 = (first_indexes)[upper_index];
#line 1135 "SequencePathModule.cs"
                        float upper_value = (a)[csharp2cuda_temp_191];
#line 1136 "SequencePathModule.cs"
#line 1136 "SequencePathModule.cs"
                        float* csharp2cuda_temp_192 = &((result)[0]);
                        (*(csharp2cuda_temp_192) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1137 "SequencePathModule.cs"
#line 1137 "SequencePathModule.cs"
                        int* csharp2cuda_temp_193 = &((output)->valid);
#line 1137 "SequencePathModule.cs"
                        float csharp2cuda_temp_194 = (result)[0];
                        (*(csharp2cuda_temp_193) = isfinite(csharp2cuda_temp_194));
#line 1138 "SequencePathModule.cs"
#line 1138 "SequencePathModule.cs"
                        float* csharp2cuda_temp_195 = &((output)->scalar_value);
#line 1138 "SequencePathModule.cs"
                        int csharp2cuda_temp_196 = (first)->count;
                        (*(csharp2cuda_temp_195) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_196)), ((long long)(64))), ((long long)(2))))));
#line 1139 "SequencePathModule.cs"
#line 1139 "SequencePathModule.cs"
                        int* csharp2cuda_temp_197 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_197) = 64);
                    }
#line 1141 "SequencePathModule.cs"
                    __syncthreads();
#line 1142 "SequencePathModule.cs"
                    break;
                }
#line 1145 "SequencePathModule.cs"
                {
#line 1145 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 1145 "SequencePathModule.cs"
                        int csharp2cuda_temp_200 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_200))))
                            break;
#line 1146 "SequencePathModule.cs"
                        {
#line 1147 "SequencePathModule.cs"
#line 1147 "SequencePathModule.cs"
                            int* csharp2cuda_temp_201 = &((positions)[index]);
                            (*(csharp2cuda_temp_201) = csharp2cuda_i32_neg(1));
#line 1148 "SequencePathModule.cs"
#line 1148 "SequencePathModule.cs"
                            int* csharp2cuda_temp_202 = &((kinds)[index]);
                            (*(csharp2cuda_temp_202) = csharp2cuda_i32_neg(1));
                        }
#line 1145 "SequencePathModule.cs"
                        int* csharp2cuda_temp_198 = &(index);
#line 1145 "SequencePathModule.cs"
                        int csharp2cuda_temp_199 = *(csharp2cuda_temp_198);
                        (*(csharp2cuda_temp_198) = csharp2cuda_i32_add(csharp2cuda_temp_199, blockDim.x));
                    }
                }
#line 1150 "SequencePathModule.cs"
                __syncthreads();
#line 1151 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1152 "SequencePathModule.cs"
                {
#line 1153 "SequencePathModule.cs"
                    int lower_count = 0;
#line 1154 "SequencePathModule.cs"
                    int upper_count = 0;
#line 1155 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 1156 "SequencePathModule.cs"
                    {
#line 1156 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 1157 "SequencePathModule.cs"
                            {
#line 1158 "SequencePathModule.cs"
#line 1158 "SequencePathModule.cs"
                                bool csharp2cuda_temp_204;
#line 1158 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 1158 "SequencePathModule.cs"
                                    csharp2cuda_temp_204 = ((upper_count) == (0));
                                }
                                else
                                {
#line 1158 "SequencePathModule.cs"
                                    csharp2cuda_temp_204 = false;
                                }
                                if (csharp2cuda_temp_204)
#line 1159 "SequencePathModule.cs"
                                {
#line 1160 "SequencePathModule.cs"
#line 1162 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_205 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_205, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 1170 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 1171 "SequencePathModule.cs"
                                    {
#line 1172 "SequencePathModule.cs"
#line 1174 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_206 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_206, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 1182 "SequencePathModule.cs"
#line 1182 "SequencePathModule.cs"
                                        int csharp2cuda_temp_207 = (ranks)[index];
#line 1182 "SequencePathModule.cs"
                                        int csharp2cuda_temp_208 = (lower_heap)[0];
#line 1182 "SequencePathModule.cs"
                                        int csharp2cuda_temp_209 = (ranks)[csharp2cuda_temp_208];
                                        if (((csharp2cuda_temp_207) <= (csharp2cuda_temp_209)))
#line 1183 "SequencePathModule.cs"
                                        {
#line 1184 "SequencePathModule.cs"
#line 1186 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_210 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_210, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 1195 "SequencePathModule.cs"
                                        {
#line 1196 "SequencePathModule.cs"
#line 1198 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_211 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_211, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 1206 "SequencePathModule.cs"
                                int csharp2cuda_temp_212;
#line 1206 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 1206 "SequencePathModule.cs"
                                    csharp2cuda_temp_212 = target_lower_count;
                                }
                                else
                                {
#line 1206 "SequencePathModule.cs"
                                    csharp2cuda_temp_212 = csharp2cuda_i32_add(index, 1);
                                }
#line 1206 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_212;
#line 1209 "SequencePathModule.cs"
#line 1211 "SequencePathModule.cs"
                                int* csharp2cuda_temp_213 = &(lower_count);
#line 1213 "SequencePathModule.cs"
                                int* csharp2cuda_temp_214 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_213, upper_heap, csharp2cuda_temp_214, active_target, positions, kinds, ranks);
                            }
#line 1156 "SequencePathModule.cs"
                            int* csharp2cuda_temp_203 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_203));
                        }
                    }
#line 1219 "SequencePathModule.cs"
                    {
#line 1219 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1219 "SequencePathModule.cs"
                            int csharp2cuda_temp_216 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_216))))
                                break;
#line 1220 "SequencePathModule.cs"
                            {
#line 1221 "SequencePathModule.cs"
                                int csharp2cuda_temp_217 = (lower_heap)[0];
#line 1221 "SequencePathModule.cs"
                                float lower_value = (a)[csharp2cuda_temp_217];
#line 1222 "SequencePathModule.cs"
                                float csharp2cuda_temp_218;
#line 1222 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 1222 "SequencePathModule.cs"
                                    csharp2cuda_temp_218 = lower_value;
                                }
                                else
                                {
#line 1224 "SequencePathModule.cs"
                                    int csharp2cuda_temp_219 = (upper_heap)[0];
#line 1222 "SequencePathModule.cs"
                                    csharp2cuda_temp_218 = (a)[csharp2cuda_temp_219];
                                }
#line 1222 "SequencePathModule.cs"
                                float upper_value = csharp2cuda_temp_218;
#line 1225 "SequencePathModule.cs"
#line 1225 "SequencePathModule.cs"
                                float* csharp2cuda_temp_220 = &((result)[start]);
                                (*(csharp2cuda_temp_220) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1226 "SequencePathModule.cs"
#line 1226 "SequencePathModule.cs"
                                float csharp2cuda_temp_221 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_221))))
#line 1227 "SequencePathModule.cs"
                                {
#line 1228 "SequencePathModule.cs"
#line 1228 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_222 = &((output)->valid);
                                    (*(csharp2cuda_temp_222) = 0);
#line 1229 "SequencePathModule.cs"
                                    break;
                                }
#line 1231 "SequencePathModule.cs"
#line 1231 "SequencePathModule.cs"
                                int csharp2cuda_temp_223 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_223)))
                                {
#line 1232 "SequencePathModule.cs"
                                    break;
                                }
#line 1233 "SequencePathModule.cs"
                                int outgoing = start;
#line 1234 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 1235 "SequencePathModule.cs"
#line 1235 "SequencePathModule.cs"
                                int csharp2cuda_temp_224 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_224) == (0)))
#line 1236 "SequencePathModule.cs"
                                {
#line 1237 "SequencePathModule.cs"
#line 1239 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_225 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_225, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 1247 "SequencePathModule.cs"
                                {
#line 1248 "SequencePathModule.cs"
#line 1250 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_226 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_226, outgoing, positions, kinds, ranks, false);
                                }
#line 1257 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 1258 "SequencePathModule.cs"
                                {
#line 1259 "SequencePathModule.cs"
#line 1261 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_227 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_227, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 1269 "SequencePathModule.cs"
#line 1269 "SequencePathModule.cs"
                                    int csharp2cuda_temp_228 = (ranks)[incoming];
#line 1269 "SequencePathModule.cs"
                                    int csharp2cuda_temp_229 = (lower_heap)[0];
#line 1269 "SequencePathModule.cs"
                                    int csharp2cuda_temp_230 = (ranks)[csharp2cuda_temp_229];
                                    if (((csharp2cuda_temp_228) <= (csharp2cuda_temp_230)))
#line 1270 "SequencePathModule.cs"
                                    {
#line 1271 "SequencePathModule.cs"
#line 1273 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_231 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_231, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 1282 "SequencePathModule.cs"
                                    {
#line 1283 "SequencePathModule.cs"
#line 1285 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_232 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_232, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 1293 "SequencePathModule.cs"
#line 1295 "SequencePathModule.cs"
                                int* csharp2cuda_temp_233 = &(lower_count);
#line 1297 "SequencePathModule.cs"
                                int* csharp2cuda_temp_234 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_233, upper_heap, csharp2cuda_temp_234, target_lower_count, positions, kinds, ranks);
                            }
#line 1219 "SequencePathModule.cs"
                            int* csharp2cuda_temp_215 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_215));
                        }
                    }
#line 1303 "SequencePathModule.cs"
                    int heap_height = 1;
#line 1304 "SequencePathModule.cs"
                    {
#line 1304 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 1305 "SequencePathModule.cs"
#line 1305 "SequencePathModule.cs"
                            int* csharp2cuda_temp_236 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_236));
#line 1304 "SequencePathModule.cs"
                            int* csharp2cuda_temp_235 = &(value);
                            (*(csharp2cuda_temp_235) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 1307 "SequencePathModule.cs"
                    int csharp2cuda_temp_237 = (first)->count;
#line 1306 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_237, width))))), ((long long)(heap_height)));
#line 1308 "SequencePathModule.cs"
                    int csharp2cuda_temp_238 = (output)->count;
#line 1308 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_238)), ((long long)(2)));
#line 1309 "SequencePathModule.cs"
#line 1309 "SequencePathModule.cs"
                    float* csharp2cuda_temp_239 = &((output)->scalar_value);
#line 1310 "SequencePathModule.cs"
                    int csharp2cuda_temp_240 = (first)->count;
                    (*(csharp2cuda_temp_239) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_240)), ((long long)(64))), heap_bound), selection_bound))));
#line 1311 "SequencePathModule.cs"
#line 1311 "SequencePathModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_241) = 64);
                }
#line 1313 "SequencePathModule.cs"
                __syncthreads();
#line 1314 "SequencePathModule.cs"
                break;
            }
#line 1316 "SequencePathModule.cs"
        case 8:
        case 10:
#line 1318 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1319 "SequencePathModule.cs"
            {
#line 1320 "SequencePathModule.cs"
                int width = 0;
#line 1321 "SequencePathModule.cs"
#line 1321 "SequencePathModule.cs"
                float csharp2cuda_temp_242 = (second)->scalar_value;
#line 1321 "SequencePathModule.cs"
                int* csharp2cuda_temp_243 = &(width);
#line 1321 "SequencePathModule.cs"
                bool csharp2cuda_temp_244 = mathblocks_sequence_positive_integer(csharp2cuda_temp_242, csharp2cuda_temp_243);
#line 1321 "SequencePathModule.cs"
                bool csharp2cuda_temp_245;
#line 1321 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_244))))
                {
#line 1321 "SequencePathModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1321 "SequencePathModule.cs"
                    csharp2cuda_temp_245 = ((width) > (csharp2cuda_temp_246));
                }
                else
                {
#line 1321 "SequencePathModule.cs"
                    csharp2cuda_temp_245 = true;
                }
                if (csharp2cuda_temp_245)
#line 1322 "SequencePathModule.cs"
                {
#line 1323 "SequencePathModule.cs"
#line 1323 "SequencePathModule.cs"
                    int* csharp2cuda_temp_247 = &((output)->valid);
                    (*(csharp2cuda_temp_247) = 0);
                }
                else
#line 1326 "SequencePathModule.cs"
                {
#line 1327 "SequencePathModule.cs"
#line 1327 "SequencePathModule.cs"
                    int csharp2cuda_temp_248 = (first)->count;
#line 1327 "SequencePathModule.cs"
                    bool csharp2cuda_temp_249 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_248, width), 1));
                    if ((!(csharp2cuda_temp_249)))
                    {
#line 1328 "SequencePathModule.cs"
                        break;
                    }
#line 1329 "SequencePathModule.cs"
                    {
#line 1329 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1329 "SequencePathModule.cs"
                            int csharp2cuda_temp_251 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_251))))
                                break;
#line 1330 "SequencePathModule.cs"
                            {
#line 1331 "SequencePathModule.cs"
                                float largest = 0.0f;
#line 1332 "SequencePathModule.cs"
                                {
#line 1332 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1333 "SequencePathModule.cs"
                                        {
#line 1334 "SequencePathModule.cs"
                                            float csharp2cuda_temp_253 = (a)[csharp2cuda_i32_add(start, index)];
#line 1334 "SequencePathModule.cs"
                                            float magnitude = fabsf(csharp2cuda_temp_253);
#line 1335 "SequencePathModule.cs"
#line 1335 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_254;
#line 1335 "SequencePathModule.cs"
                                            if (!(((magnitude) > (largest))))
                                            {
#line 1335 "SequencePathModule.cs"
                                                csharp2cuda_temp_254 = isnan(magnitude);
                                            }
                                            else
                                            {
#line 1335 "SequencePathModule.cs"
                                                csharp2cuda_temp_254 = true;
                                            }
                                            if (csharp2cuda_temp_254)
                                            {
#line 1336 "SequencePathModule.cs"
#line 1336 "SequencePathModule.cs"
                                                float* csharp2cuda_temp_255 = &(largest);
                                                (*(csharp2cuda_temp_255) = magnitude);
                                            }
                                        }
#line 1332 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_252 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_252));
                                    }
                                }
#line 1338 "SequencePathModule.cs"
                                float scale = mathblocks_square_scale(largest, 16);
#line 1339 "SequencePathModule.cs"
                                float mean = 0.0f;
#line 1340 "SequencePathModule.cs"
                                {
#line 1340 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1341 "SequencePathModule.cs"
#line 1341 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_257 = &(mean);
#line 1341 "SequencePathModule.cs"
                                        float csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
#line 1341 "SequencePathModule.cs"
                                        float csharp2cuda_temp_259 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_257) = __fadd_rn(csharp2cuda_temp_258, __fmul_rn(csharp2cuda_temp_259, scale)));
#line 1340 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_256 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_256));
                                    }
                                }
#line 1342 "SequencePathModule.cs"
#line 1342 "SequencePathModule.cs"
                                float* csharp2cuda_temp_260 = &(mean);
#line 1342 "SequencePathModule.cs"
                                float csharp2cuda_temp_261 = *(csharp2cuda_temp_260);
                                (*(csharp2cuda_temp_260) = __fdiv_rn(csharp2cuda_temp_261, ((float)(width))));
#line 1343 "SequencePathModule.cs"
                                float sum_squares = 0.0f;
#line 1344 "SequencePathModule.cs"
                                {
#line 1344 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1345 "SequencePathModule.cs"
                                        {
#line 1346 "SequencePathModule.cs"
                                            float csharp2cuda_temp_263 = (a)[csharp2cuda_i32_add(start, index)];
#line 1346 "SequencePathModule.cs"
                                            float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_263, scale), mean);
#line 1347 "SequencePathModule.cs"
#line 1347 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_264 = &(sum_squares);
#line 1347 "SequencePathModule.cs"
                                            float csharp2cuda_temp_265 = *(csharp2cuda_temp_264);
                                            (*(csharp2cuda_temp_264) = __fadd_rn(csharp2cuda_temp_265, __fmul_rn(difference, difference)));
                                        }
#line 1344 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_262 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_262));
                                    }
                                }
#line 1349 "SequencePathModule.cs"
                                float csharp2cuda_temp_266 = __fdiv_rn(sum_squares, ((float)(width)));
#line 1349 "SequencePathModule.cs"
                                float deviation = __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_266), scale);
#line 1350 "SequencePathModule.cs"
#line 1350 "SequencePathModule.cs"
                                float* csharp2cuda_temp_267 = &((result)[start]);
#line 1350 "SequencePathModule.cs"
                                float csharp2cuda_temp_268;
#line 1350 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 1350 "SequencePathModule.cs"
                                    csharp2cuda_temp_268 = deviation;
                                }
                                else
                                {
#line 1350 "SequencePathModule.cs"
                                    csharp2cuda_temp_268 = __fmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
#line 1351 "SequencePathModule.cs"
#line 1351 "SequencePathModule.cs"
                                float csharp2cuda_temp_269 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_269))))
                                {
#line 1352 "SequencePathModule.cs"
#line 1352 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_270 = &((output)->valid);
                                    (*(csharp2cuda_temp_270) = 0);
                                }
                            }
#line 1329 "SequencePathModule.cs"
                            int* csharp2cuda_temp_250 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_250));
                        }
                    }
                }
            }
#line 1356 "SequencePathModule.cs"
            break;
#line 1357 "SequencePathModule.cs"
        case 11:
#line 1358 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1359 "SequencePathModule.cs"
            {
#line 1360 "SequencePathModule.cs"
#line 1360 "SequencePathModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_271))))
#line 1361 "SequencePathModule.cs"
                {
#line 1362 "SequencePathModule.cs"
#line 1362 "SequencePathModule.cs"
                    int* csharp2cuda_temp_272 = &((output)->valid);
                    (*(csharp2cuda_temp_272) = 0);
#line 1363 "SequencePathModule.cs"
                    break;
                }
#line 1365 "SequencePathModule.cs"
#line 1365 "SequencePathModule.cs"
                int csharp2cuda_temp_273 = (first)->count;
#line 1365 "SequencePathModule.cs"
                bool csharp2cuda_temp_274 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_273);
                if ((!(csharp2cuda_temp_274)))
                {
#line 1366 "SequencePathModule.cs"
                    break;
                }
#line 1367 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1368 "SequencePathModule.cs"
                {
#line 1369 "SequencePathModule.cs"
#line 1369 "SequencePathModule.cs"
                    int* csharp2cuda_temp_275 = &((output)->valid);
                    (*(csharp2cuda_temp_275) = 0);
                }
                else
#line 1372 "SequencePathModule.cs"
                {
#line 1373 "SequencePathModule.cs"
                    {
#line 1373 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1373 "SequencePathModule.cs"
                            int csharp2cuda_temp_277 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_277))))
                                break;
#line 1374 "SequencePathModule.cs"
#line 1374 "SequencePathModule.cs"
                            float* csharp2cuda_temp_278 = &((result)[index]);
#line 1374 "SequencePathModule.cs"
                            float csharp2cuda_temp_279 = (a)[index];
                            (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
#line 1373 "SequencePathModule.cs"
                            int* csharp2cuda_temp_276 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_276));
                        }
                    }
#line 1375 "SequencePathModule.cs"
                    int length = (first)->count;
#line 1376 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(2.0f));
#line 1377 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 1378 "SequencePathModule.cs"
                        {
#line 1379 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 1380 "SequencePathModule.cs"
                            {
#line 1380 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 1381 "SequencePathModule.cs"
                                    {
#line 1382 "SequencePathModule.cs"
#line 1382 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_281 = &((scratch)[index]);
#line 1382 "SequencePathModule.cs"
                                        float csharp2cuda_temp_282 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1382 "SequencePathModule.cs"
                                        float csharp2cuda_temp_283 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_281) = __fmul_rn(__fadd_rn(csharp2cuda_temp_282, csharp2cuda_temp_283), scale));
#line 1383 "SequencePathModule.cs"
#line 1383 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_284 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 1383 "SequencePathModule.cs"
                                        float csharp2cuda_temp_285 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1383 "SequencePathModule.cs"
                                        float csharp2cuda_temp_286 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_284) = __fmul_rn(__fsub_rn(csharp2cuda_temp_285, csharp2cuda_temp_286), scale));
                                    }
#line 1380 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_280 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_280));
                                }
                            }
#line 1385 "SequencePathModule.cs"
                            {
#line 1385 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 1386 "SequencePathModule.cs"
#line 1386 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_288 = &((result)[index]);
#line 1386 "SequencePathModule.cs"
                                    float csharp2cuda_temp_289 = (scratch)[index];
                                    (*(csharp2cuda_temp_288) = csharp2cuda_temp_289);
#line 1385 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_287 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_287));
                                }
                            }
#line 1387 "SequencePathModule.cs"
#line 1387 "SequencePathModule.cs"
                            int* csharp2cuda_temp_290 = &(length);
                            (*(csharp2cuda_temp_290) = half);
                        }
                    }
#line 1389 "SequencePathModule.cs"
                    {
#line 1389 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1389 "SequencePathModule.cs"
                            int csharp2cuda_temp_292 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_292))))
                                break;
#line 1390 "SequencePathModule.cs"
#line 1390 "SequencePathModule.cs"
                            float csharp2cuda_temp_293 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_293))))
                            {
#line 1390 "SequencePathModule.cs"
#line 1390 "SequencePathModule.cs"
                                int* csharp2cuda_temp_294 = &((output)->valid);
                                (*(csharp2cuda_temp_294) = 0);
                            }
#line 1389 "SequencePathModule.cs"
                            int* csharp2cuda_temp_291 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_291));
                        }
                    }
                }
            }
#line 1393 "SequencePathModule.cs"
            break;
#line 1394 "SequencePathModule.cs"
        case 12:
#line 1395 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1396 "SequencePathModule.cs"
            {
#line 1397 "SequencePathModule.cs"
#line 1397 "SequencePathModule.cs"
                int csharp2cuda_temp_295 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_295))))
#line 1398 "SequencePathModule.cs"
                {
#line 1399 "SequencePathModule.cs"
#line 1399 "SequencePathModule.cs"
                    int* csharp2cuda_temp_296 = &((output)->valid);
                    (*(csharp2cuda_temp_296) = 0);
#line 1400 "SequencePathModule.cs"
                    break;
                }
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                int csharp2cuda_temp_297 = (first)->count;
#line 1402 "SequencePathModule.cs"
                bool csharp2cuda_temp_298 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_297);
                if ((!(csharp2cuda_temp_298)))
                {
#line 1403 "SequencePathModule.cs"
                    break;
                }
#line 1404 "SequencePathModule.cs"
                {
#line 1404 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1404 "SequencePathModule.cs"
                        int csharp2cuda_temp_300 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_300))))
                            break;
#line 1405 "SequencePathModule.cs"
#line 1405 "SequencePathModule.cs"
                        float* csharp2cuda_temp_301 = &((result)[index]);
#line 1405 "SequencePathModule.cs"
                        float csharp2cuda_temp_302 = (a)[index];
                        (*(csharp2cuda_temp_301) = csharp2cuda_temp_302);
#line 1404 "SequencePathModule.cs"
                        int* csharp2cuda_temp_299 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_299));
                    }
                }
#line 1406 "SequencePathModule.cs"
                {
#line 1406 "SequencePathModule.cs"
                    int width = 1;
                    while (true)
                    {
#line 1406 "SequencePathModule.cs"
                        int csharp2cuda_temp_305 = (first)->count;
                        if (!(((width) < (csharp2cuda_temp_305))))
                            break;
#line 1407 "SequencePathModule.cs"
                        {
#line 1408 "SequencePathModule.cs"
                            {
#line 1408 "SequencePathModule.cs"
                                int start = 0;
                                while (true)
                                {
#line 1408 "SequencePathModule.cs"
                                    int csharp2cuda_temp_308 = (first)->count;
                                    if (!(((start) < (csharp2cuda_temp_308))))
                                        break;
#line 1409 "SequencePathModule.cs"
                                    {
#line 1410 "SequencePathModule.cs"
                                        {
#line 1410 "SequencePathModule.cs"
                                            int offset = 0;
                                            while (true)
                                            {
                                                if (!(((offset) < (width))))
                                                    break;
#line 1411 "SequencePathModule.cs"
                                                {
#line 1412 "SequencePathModule.cs"
                                                    float left = (result)[csharp2cuda_i32_add(start, offset)];
#line 1413 "SequencePathModule.cs"
                                                    float right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 1414 "SequencePathModule.cs"
#line 1414 "SequencePathModule.cs"
                                                    float* csharp2cuda_temp_310 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                    (*(csharp2cuda_temp_310) = __fadd_rn(left, right));
#line 1415 "SequencePathModule.cs"
#line 1415 "SequencePathModule.cs"
                                                    float* csharp2cuda_temp_311 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                    (*(csharp2cuda_temp_311) = __fsub_rn(left, right));
                                                }
#line 1410 "SequencePathModule.cs"
                                                int* csharp2cuda_temp_309 = &(offset);
                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                                            }
                                        }
                                    }
#line 1408 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_306 = &(start);
#line 1408 "SequencePathModule.cs"
                                    int csharp2cuda_temp_307 = *(csharp2cuda_temp_306);
                                    (*(csharp2cuda_temp_306) = csharp2cuda_i32_add(csharp2cuda_temp_307, csharp2cuda_i32_mul(2, width)));
                                }
                            }
                        }
#line 1406 "SequencePathModule.cs"
                        int* csharp2cuda_temp_303 = &(width);
#line 1406 "SequencePathModule.cs"
                        int csharp2cuda_temp_304 = *(csharp2cuda_temp_303);
                        (*(csharp2cuda_temp_303) = csharp2cuda_i32_mul(csharp2cuda_temp_304, 2));
                    }
                }
#line 1419 "SequencePathModule.cs"
                int csharp2cuda_temp_312 = (first)->count;
#line 1419 "SequencePathModule.cs"
                float scale = __fdiv_rn(1.0f, mathblocks_square_root(((float)(csharp2cuda_temp_312))));
#line 1420 "SequencePathModule.cs"
                {
#line 1420 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1420 "SequencePathModule.cs"
                        int csharp2cuda_temp_314 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_314))))
                            break;
#line 1421 "SequencePathModule.cs"
                        {
#line 1422 "SequencePathModule.cs"
#line 1422 "SequencePathModule.cs"
                            float* csharp2cuda_temp_315 = &((result)[index]);
#line 1422 "SequencePathModule.cs"
                            float csharp2cuda_temp_316 = *(csharp2cuda_temp_315);
                            (*(csharp2cuda_temp_315) = __fmul_rn(csharp2cuda_temp_316, scale));
#line 1423 "SequencePathModule.cs"
#line 1423 "SequencePathModule.cs"
                            float csharp2cuda_temp_317 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_317))))
                            {
#line 1423 "SequencePathModule.cs"
#line 1423 "SequencePathModule.cs"
                                int* csharp2cuda_temp_318 = &((output)->valid);
                                (*(csharp2cuda_temp_318) = 0);
                            }
                        }
#line 1420 "SequencePathModule.cs"
                        int* csharp2cuda_temp_313 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_313));
                    }
                }
            }
#line 1426 "SequencePathModule.cs"
            break;
#line 1427 "SequencePathModule.cs"
        case 13:
#line 1428 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1429 "SequencePathModule.cs"
            {
#line 1430 "SequencePathModule.cs"
#line 1430 "SequencePathModule.cs"
                int csharp2cuda_temp_319 = (first)->count;
#line 1430 "SequencePathModule.cs"
                bool csharp2cuda_temp_320 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_319);
                if ((!(csharp2cuda_temp_320)))
                {
#line 1431 "SequencePathModule.cs"
                    break;
                }
#line 1432 "SequencePathModule.cs"
                float sum = 0.0f;
#line 1433 "SequencePathModule.cs"
                {
#line 1433 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1433 "SequencePathModule.cs"
                        int csharp2cuda_temp_322 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_322))))
                            break;
#line 1434 "SequencePathModule.cs"
                        {
#line 1435 "SequencePathModule.cs"
#line 1435 "SequencePathModule.cs"
                            float* csharp2cuda_temp_323 = &(sum);
#line 1435 "SequencePathModule.cs"
                            float csharp2cuda_temp_324 = *(csharp2cuda_temp_323);
#line 1435 "SequencePathModule.cs"
                            float csharp2cuda_temp_325 = (a)[index];
#line 1435 "SequencePathModule.cs"
                            float csharp2cuda_temp_326 = (second)->scalar_value;
                            (*(csharp2cuda_temp_323) = __fadd_rn(csharp2cuda_temp_324, __fsub_rn(csharp2cuda_temp_325, csharp2cuda_temp_326)));
#line 1436 "SequencePathModule.cs"
#line 1436 "SequencePathModule.cs"
                            float* csharp2cuda_temp_327 = &((result)[index]);
                            (*(csharp2cuda_temp_327) = sum);
#line 1437 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 1438 "SequencePathModule.cs"
#line 1438 "SequencePathModule.cs"
                                int* csharp2cuda_temp_328 = &((output)->valid);
                                (*(csharp2cuda_temp_328) = 0);
                            }
                        }
#line 1433 "SequencePathModule.cs"
                        int* csharp2cuda_temp_321 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_321));
                    }
                }
            }
#line 1441 "SequencePathModule.cs"
            break;
#line 1442 "SequencePathModule.cs"
        case 14:
#line 1443 "SequencePathModule.cs"
            {
#line 1444 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 1445 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 1446 "SequencePathModule.cs"
#line 1446 "SequencePathModule.cs"
                bool csharp2cuda_temp_329;
#line 1446 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 1446 "SequencePathModule.cs"
                    csharp2cuda_temp_329 = ((columns_count) <= (0));
                }
                else
                {
#line 1446 "SequencePathModule.cs"
                    csharp2cuda_temp_329 = true;
                }
#line 1446 "SequencePathModule.cs"
                bool csharp2cuda_temp_330;
#line 1446 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_329))
                {
#line 1446 "SequencePathModule.cs"
                    csharp2cuda_temp_330 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1446 "SequencePathModule.cs"
                    csharp2cuda_temp_330 = true;
                }
                if (csharp2cuda_temp_330)
#line 1447 "SequencePathModule.cs"
                {
#line 1448 "SequencePathModule.cs"
                    __syncthreads();
#line 1449 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1450 "SequencePathModule.cs"
#line 1450 "SequencePathModule.cs"
                        int* csharp2cuda_temp_331 = &((output)->valid);
                        (*(csharp2cuda_temp_331) = 0);
                    }
#line 1451 "SequencePathModule.cs"
                    break;
                }
#line 1454 "SequencePathModule.cs"
                float* diagonal_even = scratch;
#line 1455 "SequencePathModule.cs"
                float* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 1456 "SequencePathModule.cs"
                {
#line 1456 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 1457 "SequencePathModule.cs"
                        {
#line 1458 "SequencePathModule.cs"
                            float* csharp2cuda_temp_333;
#line 1458 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1458 "SequencePathModule.cs"
                                csharp2cuda_temp_333 = diagonal_even;
                            }
                            else
                            {
#line 1458 "SequencePathModule.cs"
                                csharp2cuda_temp_333 = diagonal_odd;
                            }
#line 1458 "SequencePathModule.cs"
                            float* older = csharp2cuda_temp_333;
#line 1459 "SequencePathModule.cs"
                            float* csharp2cuda_temp_334;
#line 1459 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1459 "SequencePathModule.cs"
                                csharp2cuda_temp_334 = diagonal_odd;
                            }
                            else
                            {
#line 1459 "SequencePathModule.cs"
                                csharp2cuda_temp_334 = diagonal_even;
                            }
#line 1459 "SequencePathModule.cs"
                            float* newer = csharp2cuda_temp_334;
#line 1460 "SequencePathModule.cs"
                            int csharp2cuda_temp_335;
#line 1460 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 1460 "SequencePathModule.cs"
                                csharp2cuda_temp_335 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 1460 "SequencePathModule.cs"
                                csharp2cuda_temp_335 = 1;
                            }
#line 1460 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_335;
#line 1461 "SequencePathModule.cs"
                            int csharp2cuda_temp_336;
#line 1461 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 1461 "SequencePathModule.cs"
                                csharp2cuda_temp_336 = columns_count;
                            }
                            else
                            {
#line 1461 "SequencePathModule.cs"
                                csharp2cuda_temp_336 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 1461 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_336;
#line 1462 "SequencePathModule.cs"
                            {
#line 1462 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 1463 "SequencePathModule.cs"
                                    {
#line 1464 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 1465 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 1466 "SequencePathModule.cs"
                                        float value = 0.0f;
#line 1467 "SequencePathModule.cs"
                                        if (active)
#line 1468 "SequencePathModule.cs"
                                        {
#line 1469 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 1470 "SequencePathModule.cs"
                                            float csharp2cuda_temp_339;
#line 1470 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 1470 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1470 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = (newer)[right];
                                            }
#line 1470 "SequencePathModule.cs"
                                            float above = csharp2cuda_temp_339;
#line 1471 "SequencePathModule.cs"
                                            float csharp2cuda_temp_340;
#line 1471 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 1471 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1471 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1471 "SequencePathModule.cs"
                                            float before = csharp2cuda_temp_340;
#line 1472 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_341;
#line 1472 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 1472 "SequencePathModule.cs"
                                                csharp2cuda_temp_341 = ((right) == (1));
                                            }
                                            else
                                            {
#line 1472 "SequencePathModule.cs"
                                                csharp2cuda_temp_341 = true;
                                            }
#line 1472 "SequencePathModule.cs"
                                            float csharp2cuda_temp_342;
#line 1472 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_341)
                                            {
#line 1473 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_343;
#line 1473 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 1473 "SequencePathModule.cs"
                                                    csharp2cuda_temp_343 = ((right) == (1));
                                                }
                                                else
                                                {
#line 1473 "SequencePathModule.cs"
                                                    csharp2cuda_temp_343 = false;
                                                }
#line 1473 "SequencePathModule.cs"
                                                float csharp2cuda_temp_344;
#line 1473 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_343)
                                                {
#line 1473 "SequencePathModule.cs"
                                                    csharp2cuda_temp_344 = 0.0f;
                                                }
                                                else
                                                {
#line 1473 "SequencePathModule.cs"
                                                    csharp2cuda_temp_344 = mathblocks_positive_infinity();
                                                }
#line 1472 "SequencePathModule.cs"
                                                csharp2cuda_temp_342 = csharp2cuda_temp_344;
                                            }
                                            else
                                            {
#line 1472 "SequencePathModule.cs"
                                                csharp2cuda_temp_342 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1472 "SequencePathModule.cs"
                                            float corner = csharp2cuda_temp_342;
#line 1475 "SequencePathModule.cs"
                                            float csharp2cuda_temp_345;
#line 1475 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 1475 "SequencePathModule.cs"
                                                csharp2cuda_temp_345 = above;
                                            }
                                            else
                                            {
#line 1475 "SequencePathModule.cs"
                                                csharp2cuda_temp_345 = before;
                                            }
#line 1475 "SequencePathModule.cs"
                                            float minimum = csharp2cuda_temp_345;
#line 1476 "SequencePathModule.cs"
#line 1476 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_346 = &(minimum);
#line 1476 "SequencePathModule.cs"
                                            float csharp2cuda_temp_347;
#line 1476 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 1476 "SequencePathModule.cs"
                                                csharp2cuda_temp_347 = minimum;
                                            }
                                            else
                                            {
#line 1476 "SequencePathModule.cs"
                                                csharp2cuda_temp_347 = corner;
                                            }
                                            (*(csharp2cuda_temp_346) = csharp2cuda_temp_347);
#line 1477 "SequencePathModule.cs"
#line 1477 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_348 = &(value);
#line 1477 "SequencePathModule.cs"
                                            float csharp2cuda_temp_349 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 1477 "SequencePathModule.cs"
                                            float csharp2cuda_temp_350 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_348) = __fadd_rn(fabsf(__fsub_rn(csharp2cuda_temp_349, csharp2cuda_temp_350)), minimum));
                                        }
#line 1479 "SequencePathModule.cs"
                                        __syncthreads();
#line 1480 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 1481 "SequencePathModule.cs"
#line 1481 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_351 = &((older)[right]);
                                            (*(csharp2cuda_temp_351) = value);
                                        }
#line 1482 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 1462 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_337 = &(top);
#line 1462 "SequencePathModule.cs"
                                    int csharp2cuda_temp_338 = *(csharp2cuda_temp_337);
                                    (*(csharp2cuda_temp_337) = csharp2cuda_i32_sub(csharp2cuda_temp_338, blockDim.x));
                                }
                            }
                        }
#line 1456 "SequencePathModule.cs"
                        int* csharp2cuda_temp_332 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_332));
                    }
                }
#line 1486 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1487 "SequencePathModule.cs"
                {
#line 1488 "SequencePathModule.cs"
                    float* csharp2cuda_temp_352;
#line 1488 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 1488 "SequencePathModule.cs"
                        csharp2cuda_temp_352 = diagonal_even;
                    }
                    else
                    {
#line 1488 "SequencePathModule.cs"
                        csharp2cuda_temp_352 = diagonal_odd;
                    }
#line 1488 "SequencePathModule.cs"
                    float* last = csharp2cuda_temp_352;
#line 1489 "SequencePathModule.cs"
#line 1489 "SequencePathModule.cs"
                    float* csharp2cuda_temp_353 = &((output)->scalar_value);
#line 1489 "SequencePathModule.cs"
                    float csharp2cuda_temp_354 = (last)[columns_count];
                    (*(csharp2cuda_temp_353) = csharp2cuda_temp_354);
#line 1490 "SequencePathModule.cs"
#line 1490 "SequencePathModule.cs"
                    float csharp2cuda_temp_355 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_355))))
                    {
#line 1491 "SequencePathModule.cs"
#line 1491 "SequencePathModule.cs"
                        int* csharp2cuda_temp_356 = &((output)->valid);
                        (*(csharp2cuda_temp_356) = 0);
                    }
                }
            }
#line 1494 "SequencePathModule.cs"
            break;
#line 1495 "SequencePathModule.cs"
        case 15:
#line 1496 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1497 "SequencePathModule.cs"
            {
#line 1498 "SequencePathModule.cs"
#line 1498 "SequencePathModule.cs"
                float* csharp2cuda_temp_357 = &((output)->scalar_value);
#line 1500 "SequencePathModule.cs"
                int csharp2cuda_temp_358 = (first)->count;
#line 1501 "SequencePathModule.cs"
                float csharp2cuda_temp_359 = (second)->scalar_value;
#line 1502 "SequencePathModule.cs"
                int csharp2cuda_temp_360 = (third)->boolean_value;
#line 1498 "SequencePathModule.cs"
                float csharp2cuda_temp_361 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_358, csharp2cuda_temp_359, ((csharp2cuda_temp_360) != (0)));
                (*(csharp2cuda_temp_357) = csharp2cuda_temp_361);
            }
#line 1504 "SequencePathModule.cs"
            break;
#line 1505 "SequencePathModule.cs"
        case 16:
#line 1506 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1507 "SequencePathModule.cs"
            {
#line 1508 "SequencePathModule.cs"
                float lower = (second)->scalar_value;
#line 1509 "SequencePathModule.cs"
                float upper = (third)->scalar_value;
#line 1510 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1511 "SequencePathModule.cs"
                {
#line 1512 "SequencePathModule.cs"
#line 1512 "SequencePathModule.cs"
                    int* csharp2cuda_temp_362 = &((output)->valid);
                    (*(csharp2cuda_temp_362) = 0);
#line 1513 "SequencePathModule.cs"
                    break;
                }
#line 1515 "SequencePathModule.cs"
#line 1515 "SequencePathModule.cs"
                int csharp2cuda_temp_363 = (first)->count;
#line 1515 "SequencePathModule.cs"
                bool csharp2cuda_temp_364 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_363);
                if ((!(csharp2cuda_temp_364)))
                {
#line 1516 "SequencePathModule.cs"
                    break;
                }
#line 1517 "SequencePathModule.cs"
                float state = 0.0f;
#line 1518 "SequencePathModule.cs"
                {
#line 1518 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1518 "SequencePathModule.cs"
                        int csharp2cuda_temp_366 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_366))))
                            break;
#line 1519 "SequencePathModule.cs"
                        {
#line 1520 "SequencePathModule.cs"
#line 1520 "SequencePathModule.cs"
                            float csharp2cuda_temp_367 = (a)[index];
                            if (((csharp2cuda_temp_367) >= (upper)))
                            {
#line 1521 "SequencePathModule.cs"
#line 1521 "SequencePathModule.cs"
                                float* csharp2cuda_temp_368 = &(state);
                                (*(csharp2cuda_temp_368) = 1.0f);
                            }
                            else
                            {
#line 1522 "SequencePathModule.cs"
#line 1522 "SequencePathModule.cs"
                                float csharp2cuda_temp_369 = (a)[index];
                                if (((csharp2cuda_temp_369) <= (lower)))
                                {
#line 1523 "SequencePathModule.cs"
#line 1523 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_370 = &(state);
                                    (*(csharp2cuda_temp_370) = (-(1.0f)));
                                }
                            }
#line 1524 "SequencePathModule.cs"
#line 1524 "SequencePathModule.cs"
                            float* csharp2cuda_temp_371 = &((result)[index]);
                            (*(csharp2cuda_temp_371) = state);
                        }
#line 1518 "SequencePathModule.cs"
                        int* csharp2cuda_temp_365 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_365));
                    }
                }
            }
#line 1527 "SequencePathModule.cs"
            break;
#line 1528 "SequencePathModule.cs"
        case 17:
#line 1529 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1530 "SequencePathModule.cs"
            {
#line 1531 "SequencePathModule.cs"
                int csharp2cuda_temp_372 = (first)->count;
#line 1531 "SequencePathModule.cs"
                int csharp2cuda_temp_373;
#line 1531 "SequencePathModule.cs"
                if (((csharp2cuda_temp_372) == (0)))
                {
#line 1531 "SequencePathModule.cs"
                    csharp2cuda_temp_373 = 0;
                }
                else
                {
#line 1531 "SequencePathModule.cs"
                    int csharp2cuda_temp_374 = (first)->count;
#line 1531 "SequencePathModule.cs"
                    csharp2cuda_temp_373 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_374), 1);
                }
#line 1531 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_373;
#line 1532 "SequencePathModule.cs"
#line 1532 "SequencePathModule.cs"
                int csharp2cuda_temp_375 = (first)->count;
                if (((csharp2cuda_temp_375) <= (0)))
#line 1533 "SequencePathModule.cs"
                {
#line 1534 "SequencePathModule.cs"
#line 1534 "SequencePathModule.cs"
                    int* csharp2cuda_temp_376 = &((output)->valid);
                    (*(csharp2cuda_temp_376) = 0);
#line 1535 "SequencePathModule.cs"
                    break;
                }
#line 1537 "SequencePathModule.cs"
#line 1537 "SequencePathModule.cs"
                bool csharp2cuda_temp_377 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_377)))
                {
#line 1538 "SequencePathModule.cs"
                    break;
                }
#line 1539 "SequencePathModule.cs"
#line 1539 "SequencePathModule.cs"
                float* csharp2cuda_temp_378 = &((result)[0]);
#line 1539 "SequencePathModule.cs"
                float csharp2cuda_temp_379 = (a)[0];
                (*(csharp2cuda_temp_378) = csharp2cuda_temp_379);
#line 1540 "SequencePathModule.cs"
#line 1540 "SequencePathModule.cs"
                float* csharp2cuda_temp_380 = &((result)[1]);
#line 1540 "SequencePathModule.cs"
                float csharp2cuda_temp_381 = (a)[0];
                (*(csharp2cuda_temp_380) = csharp2cuda_temp_381);
#line 1541 "SequencePathModule.cs"
                int row = 0;
#line 1542 "SequencePathModule.cs"
                {
#line 1542 "SequencePathModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 1542 "SequencePathModule.cs"
                        int csharp2cuda_temp_383 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_383))))
                            break;
#line 1543 "SequencePathModule.cs"
                        {
#line 1544 "SequencePathModule.cs"
#line 1544 "SequencePathModule.cs"
                            int* csharp2cuda_temp_384 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_384));
#line 1545 "SequencePathModule.cs"
#line 1545 "SequencePathModule.cs"
                            float* csharp2cuda_temp_385 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1545 "SequencePathModule.cs"
                            float csharp2cuda_temp_386 = (a)[index];
                            (*(csharp2cuda_temp_385) = csharp2cuda_temp_386);
#line 1546 "SequencePathModule.cs"
#line 1546 "SequencePathModule.cs"
                            float* csharp2cuda_temp_387 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1546 "SequencePathModule.cs"
                            float csharp2cuda_temp_388 = (a)[csharp2cuda_i32_sub(index, 1)];
                            (*(csharp2cuda_temp_387) = csharp2cuda_temp_388);
#line 1547 "SequencePathModule.cs"
#line 1547 "SequencePathModule.cs"
                            int* csharp2cuda_temp_389 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_389));
#line 1548 "SequencePathModule.cs"
#line 1548 "SequencePathModule.cs"
                            float* csharp2cuda_temp_390 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1548 "SequencePathModule.cs"
                            float csharp2cuda_temp_391 = (a)[index];
                            (*(csharp2cuda_temp_390) = csharp2cuda_temp_391);
#line 1549 "SequencePathModule.cs"
#line 1549 "SequencePathModule.cs"
                            float* csharp2cuda_temp_392 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1549 "SequencePathModule.cs"
                            float csharp2cuda_temp_393 = (a)[index];
                            (*(csharp2cuda_temp_392) = csharp2cuda_temp_393);
                        }
#line 1542 "SequencePathModule.cs"
                        int* csharp2cuda_temp_382 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_382));
                    }
                }
            }
#line 1552 "SequencePathModule.cs"
            break;
#line 1553 "SequencePathModule.cs"
        case 18:
#line 1554 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1555 "SequencePathModule.cs"
#line 1555 "SequencePathModule.cs"
                float* csharp2cuda_temp_394 = &((output)->scalar_value);
#line 1555 "SequencePathModule.cs"
                int csharp2cuda_temp_395 = (first)->count;
#line 1555 "SequencePathModule.cs"
                float csharp2cuda_temp_396 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_395);
                (*(csharp2cuda_temp_394) = csharp2cuda_temp_396);
            }
#line 1556 "SequencePathModule.cs"
            break;
#line 1557 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1559 "SequencePathModule.cs"
#line 1559 "SequencePathModule.cs"
            bool csharp2cuda_temp_397;
#line 1559 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1560 "SequencePathModule.cs"
                int csharp2cuda_temp_398 = (first)->count;
#line 1560 "SequencePathModule.cs"
                float* csharp2cuda_temp_399 = &((output)->scalar_value);
#line 1560 "SequencePathModule.cs"
                bool csharp2cuda_temp_400 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_398, ((opcode) == (20)), csharp2cuda_temp_399);
#line 1559 "SequencePathModule.cs"
                csharp2cuda_temp_397 = (!(csharp2cuda_temp_400));
            }
            else
            {
#line 1559 "SequencePathModule.cs"
                csharp2cuda_temp_397 = false;
            }
            if (csharp2cuda_temp_397)
            {
#line 1561 "SequencePathModule.cs"
#line 1561 "SequencePathModule.cs"
                int* csharp2cuda_temp_401 = &((output)->valid);
                (*(csharp2cuda_temp_401) = 0);
            }
#line 1562 "SequencePathModule.cs"
            break;
#line 1563 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1566 "SequencePathModule.cs"
#line 1566 "SequencePathModule.cs"
            bool csharp2cuda_temp_402;
#line 1566 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1569 "SequencePathModule.cs"
                int csharp2cuda_temp_403 = (first)->count;
#line 1570 "SequencePathModule.cs"
                float csharp2cuda_temp_404;
#line 1570 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 1570 "SequencePathModule.cs"
                    csharp2cuda_temp_404 = 2.0f;
                }
                else
                {
#line 1570 "SequencePathModule.cs"
                    float csharp2cuda_temp_405;
#line 1570 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 1570 "SequencePathModule.cs"
                        csharp2cuda_temp_405 = 1.0f;
                    }
                    else
                    {
#line 1570 "SequencePathModule.cs"
                        csharp2cuda_temp_405 = (second)->scalar_value;
                    }
#line 1570 "SequencePathModule.cs"
                    csharp2cuda_temp_404 = csharp2cuda_temp_405;
                }
#line 1572 "SequencePathModule.cs"
                float* csharp2cuda_temp_406 = &((output)->scalar_value);
#line 1567 "SequencePathModule.cs"
                bool csharp2cuda_temp_407 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_403, csharp2cuda_temp_404, ((opcode) == (29)), csharp2cuda_temp_406);
#line 1566 "SequencePathModule.cs"
                csharp2cuda_temp_402 = (!(csharp2cuda_temp_407));
            }
            else
            {
#line 1566 "SequencePathModule.cs"
                csharp2cuda_temp_402 = false;
            }
            if (csharp2cuda_temp_402)
            {
#line 1573 "SequencePathModule.cs"
#line 1573 "SequencePathModule.cs"
                int* csharp2cuda_temp_408 = &((output)->valid);
                (*(csharp2cuda_temp_408) = 0);
            }
#line 1574 "SequencePathModule.cs"
            break;
#line 1575 "SequencePathModule.cs"
        case 23:
#line 1576 "SequencePathModule.cs"
#line 1576 "SequencePathModule.cs"
            bool csharp2cuda_temp_409;
#line 1576 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1579 "SequencePathModule.cs"
                int csharp2cuda_temp_410 = (first)->count;
#line 1580 "SequencePathModule.cs"
                float csharp2cuda_temp_411 = (second)->scalar_value;
#line 1581 "SequencePathModule.cs"
                float* csharp2cuda_temp_412 = &((output)->scalar_value);
#line 1577 "SequencePathModule.cs"
                bool csharp2cuda_temp_413 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_410, csharp2cuda_temp_411, csharp2cuda_temp_412);
#line 1576 "SequencePathModule.cs"
                csharp2cuda_temp_409 = (!(csharp2cuda_temp_413));
            }
            else
            {
#line 1576 "SequencePathModule.cs"
                csharp2cuda_temp_409 = false;
            }
            if (csharp2cuda_temp_409)
            {
#line 1582 "SequencePathModule.cs"
#line 1582 "SequencePathModule.cs"
                int* csharp2cuda_temp_414 = &((output)->valid);
                (*(csharp2cuda_temp_414) = 0);
            }
#line 1583 "SequencePathModule.cs"
            break;
#line 1584 "SequencePathModule.cs"
        case 24:
#line 1585 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1586 "SequencePathModule.cs"
            {
#line 1587 "SequencePathModule.cs"
#line 1587 "SequencePathModule.cs"
                int csharp2cuda_temp_415 = (first)->count;
                if (((csharp2cuda_temp_415) <= (0)))
#line 1588 "SequencePathModule.cs"
                {
#line 1589 "SequencePathModule.cs"
#line 1589 "SequencePathModule.cs"
                    int* csharp2cuda_temp_416 = &((output)->valid);
                    (*(csharp2cuda_temp_416) = 0);
#line 1590 "SequencePathModule.cs"
                    break;
                }
#line 1592 "SequencePathModule.cs"
#line 1592 "SequencePathModule.cs"
                int csharp2cuda_temp_417 = (first)->count;
#line 1592 "SequencePathModule.cs"
                bool csharp2cuda_temp_418 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_417);
                if ((!(csharp2cuda_temp_418)))
                {
#line 1593 "SequencePathModule.cs"
                    break;
                }
#line 1594 "SequencePathModule.cs"
                float cumulative = 0.0f;
#line 1595 "SequencePathModule.cs"
                float minimum = 0.0f;
#line 1596 "SequencePathModule.cs"
                {
#line 1596 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1596 "SequencePathModule.cs"
                        int csharp2cuda_temp_420 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_420))))
                            break;
#line 1597 "SequencePathModule.cs"
                        {
#line 1598 "SequencePathModule.cs"
#line 1598 "SequencePathModule.cs"
                            float* csharp2cuda_temp_421 = &(cumulative);
#line 1598 "SequencePathModule.cs"
                            float csharp2cuda_temp_422 = *(csharp2cuda_temp_421);
#line 1598 "SequencePathModule.cs"
                            float csharp2cuda_temp_423 = (a)[index];
                            (*(csharp2cuda_temp_421) = __fadd_rn(csharp2cuda_temp_422, csharp2cuda_temp_423));
#line 1599 "SequencePathModule.cs"
#line 1599 "SequencePathModule.cs"
                            float* csharp2cuda_temp_424 = &(minimum);
#line 1599 "SequencePathModule.cs"
                            float csharp2cuda_temp_425;
#line 1599 "SequencePathModule.cs"
                            if (((minimum) < (cumulative)))
                            {
#line 1599 "SequencePathModule.cs"
                                csharp2cuda_temp_425 = minimum;
                            }
                            else
                            {
#line 1599 "SequencePathModule.cs"
                                csharp2cuda_temp_425 = cumulative;
                            }
                            (*(csharp2cuda_temp_424) = csharp2cuda_temp_425);
#line 1600 "SequencePathModule.cs"
#line 1600 "SequencePathModule.cs"
                            float* csharp2cuda_temp_426 = &((result)[index]);
                            (*(csharp2cuda_temp_426) = __fsub_rn(cumulative, minimum));
#line 1601 "SequencePathModule.cs"
#line 1601 "SequencePathModule.cs"
                            float csharp2cuda_temp_427 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_427))))
                            {
#line 1602 "SequencePathModule.cs"
#line 1602 "SequencePathModule.cs"
                                int* csharp2cuda_temp_428 = &((output)->valid);
                                (*(csharp2cuda_temp_428) = 0);
                            }
                        }
#line 1596 "SequencePathModule.cs"
                        int* csharp2cuda_temp_419 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_419));
                    }
                }
            }
#line 1605 "SequencePathModule.cs"
            break;
#line 1606 "SequencePathModule.cs"
        case 25:
#line 1607 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1608 "SequencePathModule.cs"
            {
#line 1609 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_429 = (output)->data_pointer;
#line 1609 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_429));
#line 1610 "SequencePathModule.cs"
#line 1610 "SequencePathModule.cs"
                int csharp2cuda_temp_430 = (first)->count;
                if (((csharp2cuda_temp_430) == (0)))
#line 1611 "SequencePathModule.cs"
                {
#line 1612 "SequencePathModule.cs"
#line 1612 "SequencePathModule.cs"
                    int* csharp2cuda_temp_431 = &((output)->count);
                    (*(csharp2cuda_temp_431) = 0);
#line 1613 "SequencePathModule.cs"
#line 1613 "SequencePathModule.cs"
                    int* csharp2cuda_temp_432 = &((output)->rows);
                    (*(csharp2cuda_temp_432) = 0);
                }
                else
#line 1616 "SequencePathModule.cs"
                {
#line 1617 "SequencePathModule.cs"
                    int start = 0;
#line 1618 "SequencePathModule.cs"
                    int count = 0;
#line 1619 "SequencePathModule.cs"
                    {
#line 1619 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1619 "SequencePathModule.cs"
                            int csharp2cuda_temp_434 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_434))))
                                break;
#line 1620 "SequencePathModule.cs"
                            {
#line 1621 "SequencePathModule.cs"
#line 1621 "SequencePathModule.cs"
                                int csharp2cuda_temp_435 = (first)->count;
#line 1621 "SequencePathModule.cs"
                                bool csharp2cuda_temp_436;
#line 1621 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_435)))
                                {
#line 1621 "SequencePathModule.cs"
                                    float csharp2cuda_temp_437 = (a)[index];
#line 1621 "SequencePathModule.cs"
                                    float csharp2cuda_temp_438 = (a)[start];
#line 1621 "SequencePathModule.cs"
                                    csharp2cuda_temp_436 = ((csharp2cuda_temp_437) == (csharp2cuda_temp_438));
                                }
                                else
                                {
#line 1621 "SequencePathModule.cs"
                                    csharp2cuda_temp_436 = false;
                                }
                                if (csharp2cuda_temp_436)
                                {
#line 1622 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_35;
                                }
#line 1623 "SequencePathModule.cs"
#line 1623 "SequencePathModule.cs"
                                bool csharp2cuda_temp_439 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_439)))
#line 1624 "SequencePathModule.cs"
                                {
#line 1625 "SequencePathModule.cs"
#line 1625 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_440 = &((output)->count);
#line 1625 "SequencePathModule.cs"
                                    int csharp2cuda_temp_441 = (output)->capacity;
#line 1625 "SequencePathModule.cs"
                                    int csharp2cuda_temp_442;
#line 1625 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_441) == (2147483647)))
                                    {
#line 1625 "SequencePathModule.cs"
                                        csharp2cuda_temp_442 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1627 "SequencePathModule.cs"
                                        int csharp2cuda_temp_443 = (output)->capacity;
#line 1625 "SequencePathModule.cs"
                                        csharp2cuda_temp_442 = csharp2cuda_i32_add(csharp2cuda_temp_443, 1);
                                    }
                                    (*(csharp2cuda_temp_440) = csharp2cuda_temp_442);
#line 1628 "SequencePathModule.cs"
#line 1628 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_444 = &((output)->rows);
#line 1628 "SequencePathModule.cs"
                                    int csharp2cuda_temp_445 = (output)->count;
                                    (*(csharp2cuda_temp_444) = csharp2cuda_temp_445);
#line 1629 "SequencePathModule.cs"
#line 1629 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_446 = &((output)->valid);
                                    (*(csharp2cuda_temp_446) = 0);
#line 1630 "SequencePathModule.cs"
                                    break;
                                }
#line 1632 "SequencePathModule.cs"
#line 1632 "SequencePathModule.cs"
                                int* csharp2cuda_temp_447 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_447) = start);
#line 1633 "SequencePathModule.cs"
#line 1633 "SequencePathModule.cs"
                                int* csharp2cuda_temp_448 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_448) = csharp2cuda_i32_sub(index, start));
#line 1634 "SequencePathModule.cs"
#line 1634 "SequencePathModule.cs"
                                float* csharp2cuda_temp_449 = &(((runs)[count]).value);
#line 1634 "SequencePathModule.cs"
                                float csharp2cuda_temp_450 = (a)[start];
                                (*(csharp2cuda_temp_449) = csharp2cuda_temp_450);
#line 1635 "SequencePathModule.cs"
#line 1635 "SequencePathModule.cs"
                                int* csharp2cuda_temp_451 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_451));
#line 1636 "SequencePathModule.cs"
#line 1636 "SequencePathModule.cs"
                                int* csharp2cuda_temp_452 = &(start);
                                (*(csharp2cuda_temp_452) = index);
                            }
                            csharp2cuda_for_continue_35:
#line 1619 "SequencePathModule.cs"
                            int* csharp2cuda_temp_433 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_433));
                        }
                    }
#line 1638 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1639 "SequencePathModule.cs"
                    {
#line 1640 "SequencePathModule.cs"
#line 1640 "SequencePathModule.cs"
                        int* csharp2cuda_temp_453 = &((output)->count);
                        (*(csharp2cuda_temp_453) = count);
#line 1641 "SequencePathModule.cs"
#line 1641 "SequencePathModule.cs"
                        int* csharp2cuda_temp_454 = &((output)->rows);
                        (*(csharp2cuda_temp_454) = count);
                    }
                }
            }
#line 1645 "SequencePathModule.cs"
            break;
#line 1646 "SequencePathModule.cs"
        case 26:
#line 1647 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1648 "SequencePathModule.cs"
            {
#line 1649 "SequencePathModule.cs"
#line 1649 "SequencePathModule.cs"
                int csharp2cuda_temp_455 = (first)->rows;
                if (((csharp2cuda_temp_455) <= (0)))
#line 1650 "SequencePathModule.cs"
                {
#line 1651 "SequencePathModule.cs"
#line 1651 "SequencePathModule.cs"
                    int* csharp2cuda_temp_456 = &((output)->valid);
                    (*(csharp2cuda_temp_456) = 0);
#line 1652 "SequencePathModule.cs"
                    break;
                }
#line 1654 "SequencePathModule.cs"
#line 1654 "SequencePathModule.cs"
                int csharp2cuda_temp_457 = (first)->columns;
#line 1654 "SequencePathModule.cs"
                bool csharp2cuda_temp_458 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_457);
                if ((!(csharp2cuda_temp_458)))
                {
#line 1655 "SequencePathModule.cs"
                    break;
                }
#line 1656 "SequencePathModule.cs"
                {
#line 1656 "SequencePathModule.cs"
                    int column = 0;
                    while (true)
                    {
#line 1656 "SequencePathModule.cs"
                        int csharp2cuda_temp_460 = (first)->columns;
                        if (!(((column) < (csharp2cuda_temp_460))))
                            break;
#line 1657 "SequencePathModule.cs"
                        {
#line 1658 "SequencePathModule.cs"
#line 1658 "SequencePathModule.cs"
                            float* csharp2cuda_temp_461 = &((result)[column]);
#line 1658 "SequencePathModule.cs"
                            int csharp2cuda_temp_462 = (first)->rows;
#line 1658 "SequencePathModule.cs"
                            int csharp2cuda_temp_463 = (first)->columns;
#line 1658 "SequencePathModule.cs"
                            float csharp2cuda_temp_464 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_462, 1), csharp2cuda_temp_463), column)];
#line 1658 "SequencePathModule.cs"
                            float csharp2cuda_temp_465 = (a)[column];
                            (*(csharp2cuda_temp_461) = __fsub_rn(csharp2cuda_temp_464, csharp2cuda_temp_465));
#line 1659 "SequencePathModule.cs"
#line 1659 "SequencePathModule.cs"
                            float csharp2cuda_temp_466 = (result)[column];
                            if ((!(isfinite(csharp2cuda_temp_466))))
                            {
#line 1659 "SequencePathModule.cs"
#line 1659 "SequencePathModule.cs"
                                int* csharp2cuda_temp_467 = &((output)->valid);
                                (*(csharp2cuda_temp_467) = 0);
                            }
                        }
#line 1656 "SequencePathModule.cs"
                        int* csharp2cuda_temp_459 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_459));
                    }
                }
            }
#line 1662 "SequencePathModule.cs"
            break;
#line 1663 "SequencePathModule.cs"
        case 27:
#line 1664 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1665 "SequencePathModule.cs"
            {
#line 1666 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1668 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1669 "SequencePathModule.cs"
                long long csharp2cuda_temp_468;
#line 1669 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1669 "SequencePathModule.cs"
                    csharp2cuda_temp_468 = square;
                }
                else
                {
#line 1669 "SequencePathModule.cs"
                    csharp2cuda_temp_468 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1669 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_468;
#line 1670 "SequencePathModule.cs"
                int csharp2cuda_temp_469;
#line 1670 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1670 "SequencePathModule.cs"
                    csharp2cuda_temp_469 = 2147483647;
                }
                else
                {
#line 1670 "SequencePathModule.cs"
                    csharp2cuda_temp_469 = csharp2cuda_i32_from_bits(cells);
                }
#line 1670 "SequencePathModule.cs"
                int count = csharp2cuda_temp_469;
#line 1671 "SequencePathModule.cs"
#line 1671 "SequencePathModule.cs"
                int csharp2cuda_temp_470 = (first)->rows;
                if (((csharp2cuda_temp_470) < (1)))
#line 1672 "SequencePathModule.cs"
                {
#line 1673 "SequencePathModule.cs"
#line 1673 "SequencePathModule.cs"
                    int* csharp2cuda_temp_471 = &((output)->valid);
                    (*(csharp2cuda_temp_471) = 0);
#line 1674 "SequencePathModule.cs"
                    break;
                }
#line 1676 "SequencePathModule.cs"
#line 1676 "SequencePathModule.cs"
                bool csharp2cuda_temp_472 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_472)))
                {
#line 1677 "SequencePathModule.cs"
                    break;
                }
#line 1678 "SequencePathModule.cs"
#line 1678 "SequencePathModule.cs"
                bool csharp2cuda_temp_473;
#line 1678 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
#line 1678 "SequencePathModule.cs"
                    csharp2cuda_temp_473 = ((dimension) > (0));
                }
                else
                {
#line 1678 "SequencePathModule.cs"
                    csharp2cuda_temp_473 = false;
                }
                if (csharp2cuda_temp_473)
#line 1679 "SequencePathModule.cs"
                {
#line 1680 "SequencePathModule.cs"
#line 1680 "SequencePathModule.cs"
                    int* csharp2cuda_temp_474 = &((output)->valid);
                    (*(csharp2cuda_temp_474) = 0);
                }
                else
#line 1683 "SequencePathModule.cs"
                {
#line 1684 "SequencePathModule.cs"
                    float* level_one = scratch;
#line 1685 "SequencePathModule.cs"
                    float* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1686 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1687 "SequencePathModule.cs"
                    {
#line 1687 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1688 "SequencePathModule.cs"
#line 1688 "SequencePathModule.cs"
                            float* csharp2cuda_temp_476 = &((level_one)[index]);
                            (*(csharp2cuda_temp_476) = 0.0f);
#line 1687 "SequencePathModule.cs"
                            int* csharp2cuda_temp_475 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
                        }
                    }
#line 1689 "SequencePathModule.cs"
                    {
#line 1689 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1690 "SequencePathModule.cs"
#line 1690 "SequencePathModule.cs"
                            float* csharp2cuda_temp_478 = &((level_two)[index]);
                            (*(csharp2cuda_temp_478) = 0.0f);
#line 1689 "SequencePathModule.cs"
                            int* csharp2cuda_temp_477 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
                        }
                    }
#line 1691 "SequencePathModule.cs"
                    {
#line 1691 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1692 "SequencePathModule.cs"
#line 1692 "SequencePathModule.cs"
                            float* csharp2cuda_temp_480 = &((result)[index]);
                            (*(csharp2cuda_temp_480) = 0.0f);
#line 1691 "SequencePathModule.cs"
                            int* csharp2cuda_temp_479 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_479));
                        }
                    }
#line 1693 "SequencePathModule.cs"
                    {
#line 1693 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1693 "SequencePathModule.cs"
                            int csharp2cuda_temp_482 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_482))))
                                break;
#line 1694 "SequencePathModule.cs"
                            {
#line 1695 "SequencePathModule.cs"
                                {
#line 1695 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1696 "SequencePathModule.cs"
#line 1696 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_484 = &((increment)[index]);
#line 1696 "SequencePathModule.cs"
                                        float csharp2cuda_temp_485 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1696 "SequencePathModule.cs"
                                        float csharp2cuda_temp_486 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_484) = __fsub_rn(csharp2cuda_temp_485, csharp2cuda_temp_486));
#line 1695 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_483 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_483));
                                    }
                                }
#line 1697 "SequencePathModule.cs"
                                {
#line 1697 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1698 "SequencePathModule.cs"
                                        {
#line 1699 "SequencePathModule.cs"
                                            {
#line 1699 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1700 "SequencePathModule.cs"
                                                    {
#line 1701 "SequencePathModule.cs"
                                                        {
#line 1701 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1702 "SequencePathModule.cs"
                                                                {
#line 1703 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1704 "SequencePathModule.cs"
#line 1704 "SequencePathModule.cs"
                                                                    float* csharp2cuda_temp_490 = &((result)[target]);
#line 1704 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_491 = *(csharp2cuda_temp_490);
#line 1705 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_492 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1705 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_493 = (increment)[right];
#line 1706 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_494 = (level_one)[left];
#line 1706 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_495 = (increment)[middle];
#line 1706 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_496 = (increment)[right];
#line 1706 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_497 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_494, csharp2cuda_temp_495), csharp2cuda_temp_496), 2.0f);
#line 1707 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_498 = (increment)[left];
#line 1707 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_499 = (increment)[middle];
#line 1707 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_500 = (increment)[right];
#line 1707 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_501 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_498, csharp2cuda_temp_499), csharp2cuda_temp_500), 6.0f);
                                                                    (*(csharp2cuda_temp_490) = __fadd_rn(csharp2cuda_temp_491, __fadd_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_492, csharp2cuda_temp_493), csharp2cuda_temp_497), csharp2cuda_temp_501)));
                                                                }
#line 1701 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_489 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_489));
                                                            }
                                                        }
#line 1709 "SequencePathModule.cs"
#line 1709 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_502 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1709 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_503 = *(csharp2cuda_temp_502);
#line 1710 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_504 = (level_one)[left];
#line 1710 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_505 = (increment)[middle];
#line 1711 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_506 = (increment)[left];
#line 1711 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_507 = (increment)[middle];
#line 1711 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_508 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_506, csharp2cuda_temp_507), 2.0f);
                                                        (*(csharp2cuda_temp_502) = __fadd_rn(csharp2cuda_temp_503, __fadd_rn(__fmul_rn(csharp2cuda_temp_504, csharp2cuda_temp_505), csharp2cuda_temp_508)));
                                                    }
#line 1699 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_488 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_488));
                                                }
                                            }
#line 1713 "SequencePathModule.cs"
#line 1713 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_509 = &((level_one)[left]);
#line 1713 "SequencePathModule.cs"
                                            float csharp2cuda_temp_510 = *(csharp2cuda_temp_509);
#line 1713 "SequencePathModule.cs"
                                            float csharp2cuda_temp_511 = (increment)[left];
                                            (*(csharp2cuda_temp_509) = __fadd_rn(csharp2cuda_temp_510, csharp2cuda_temp_511));
                                        }
#line 1697 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_487 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_487));
                                    }
                                }
                            }
#line 1693 "SequencePathModule.cs"
                            int* csharp2cuda_temp_481 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_481));
                        }
                    }
#line 1716 "SequencePathModule.cs"
                    {
#line 1716 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1717 "SequencePathModule.cs"
#line 1717 "SequencePathModule.cs"
                            float csharp2cuda_temp_513 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_513))))
                            {
#line 1717 "SequencePathModule.cs"
#line 1717 "SequencePathModule.cs"
                                int* csharp2cuda_temp_514 = &((output)->valid);
                                (*(csharp2cuda_temp_514) = 0);
                            }
#line 1716 "SequencePathModule.cs"
                            int* csharp2cuda_temp_512 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_512));
                        }
                    }
                }
            }
#line 1720 "SequencePathModule.cs"
            break;
#line 1721 "SequencePathModule.cs"
        case 28:
#line 1722 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1723 "SequencePathModule.cs"
            {
#line 1724 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1725 "SequencePathModule.cs"
#line 1725 "SequencePathModule.cs"
                bool csharp2cuda_temp_515 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_515)))
                {
#line 1726 "SequencePathModule.cs"
                    break;
                }
#line 1727 "SequencePathModule.cs"
#line 1727 "SequencePathModule.cs"
                bool csharp2cuda_temp_516;
#line 1727 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
#line 1727 "SequencePathModule.cs"
                    csharp2cuda_temp_516 = ((dimension) > (0));
                }
                else
                {
#line 1727 "SequencePathModule.cs"
                    csharp2cuda_temp_516 = false;
                }
                if (csharp2cuda_temp_516)
#line 1728 "SequencePathModule.cs"
                {
#line 1729 "SequencePathModule.cs"
#line 1729 "SequencePathModule.cs"
                    int* csharp2cuda_temp_517 = &((output)->valid);
                    (*(csharp2cuda_temp_517) = 0);
                }
                else
#line 1732 "SequencePathModule.cs"
                {
#line 1733 "SequencePathModule.cs"
                    float* cumulative = scratch;
#line 1734 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1735 "SequencePathModule.cs"
                    {
#line 1735 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1736 "SequencePathModule.cs"
#line 1736 "SequencePathModule.cs"
                            float* csharp2cuda_temp_519 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_519) = 0.0f);
#line 1735 "SequencePathModule.cs"
                            int* csharp2cuda_temp_518 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_518));
                        }
                    }
#line 1737 "SequencePathModule.cs"
                    {
#line 1737 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1738 "SequencePathModule.cs"
#line 1738 "SequencePathModule.cs"
                            float* csharp2cuda_temp_521 = &((result)[index]);
                            (*(csharp2cuda_temp_521) = 0.0f);
#line 1737 "SequencePathModule.cs"
                            int* csharp2cuda_temp_520 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_520));
                        }
                    }
#line 1739 "SequencePathModule.cs"
                    {
#line 1739 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1739 "SequencePathModule.cs"
                            int csharp2cuda_temp_523 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_523))))
                                break;
#line 1740 "SequencePathModule.cs"
                            {
#line 1741 "SequencePathModule.cs"
                                {
#line 1741 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1742 "SequencePathModule.cs"
#line 1742 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_525 = &((increment)[column]);
#line 1742 "SequencePathModule.cs"
                                        float csharp2cuda_temp_526 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1742 "SequencePathModule.cs"
                                        float csharp2cuda_temp_527 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_525) = __fsub_rn(csharp2cuda_temp_526, csharp2cuda_temp_527));
#line 1741 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_524 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_524));
                                    }
                                }
#line 1743 "SequencePathModule.cs"
                                {
#line 1743 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1744 "SequencePathModule.cs"
                                        {
#line 1745 "SequencePathModule.cs"
                                            {
#line 1745 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1746 "SequencePathModule.cs"
                                                    {
#line 1747 "SequencePathModule.cs"
#line 1747 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_530 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1747 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_531 = *(csharp2cuda_temp_530);
#line 1748 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_532 = (cumulative)[left];
#line 1748 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_533 = (increment)[right];
#line 1749 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_534 = (increment)[left];
#line 1749 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_535 = (increment)[right];
                                                        (*(csharp2cuda_temp_530) = __fadd_rn(csharp2cuda_temp_531, __fadd_rn(__fmul_rn(csharp2cuda_temp_532, csharp2cuda_temp_533), __fmul_rn(__fmul_rn(0.5f, csharp2cuda_temp_534), csharp2cuda_temp_535))));
                                                    }
#line 1745 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_529 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_529));
                                                }
                                            }
                                        }
#line 1743 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_528 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_528));
                                    }
                                }
#line 1752 "SequencePathModule.cs"
                                {
#line 1752 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1753 "SequencePathModule.cs"
#line 1753 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_537 = &((cumulative)[column]);
#line 1753 "SequencePathModule.cs"
                                        float csharp2cuda_temp_538 = *(csharp2cuda_temp_537);
#line 1753 "SequencePathModule.cs"
                                        float csharp2cuda_temp_539 = (increment)[column];
                                        (*(csharp2cuda_temp_537) = __fadd_rn(csharp2cuda_temp_538, csharp2cuda_temp_539));
#line 1752 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_536 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_536));
                                    }
                                }
                            }
#line 1739 "SequencePathModule.cs"
                            int* csharp2cuda_temp_522 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_522));
                        }
                    }
#line 1755 "SequencePathModule.cs"
                    {
#line 1755 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1756 "SequencePathModule.cs"
#line 1756 "SequencePathModule.cs"
                            float csharp2cuda_temp_541 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_541))))
                            {
#line 1756 "SequencePathModule.cs"
#line 1756 "SequencePathModule.cs"
                                int* csharp2cuda_temp_542 = &((output)->valid);
                                (*(csharp2cuda_temp_542) = 0);
                            }
#line 1755 "SequencePathModule.cs"
                            int* csharp2cuda_temp_540 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_540));
                        }
                    }
                }
            }
#line 1759 "SequencePathModule.cs"
            break;
#line 1760 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1762 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1763 "SequencePathModule.cs"
            {
#line 1765 "SequencePathModule.cs"
#line 1765 "SequencePathModule.cs"
                int csharp2cuda_temp_543 = (first)->count;
                if (((csharp2cuda_temp_543) <= (0)))
                {
#line 1766 "SequencePathModule.cs"
#line 1766 "SequencePathModule.cs"
                    int* csharp2cuda_temp_544 = &((output)->valid);
                    (*(csharp2cuda_temp_544) = 0);
                }
                else
                {
#line 1768 "SequencePathModule.cs"
#line 1768 "SequencePathModule.cs"
                    float* csharp2cuda_temp_545 = &((output)->scalar_value);
#line 1768 "SequencePathModule.cs"
                    int csharp2cuda_temp_546 = (first)->count;
#line 1768 "SequencePathModule.cs"
                    float csharp2cuda_temp_547 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_546, ((opcode) == (30)));
                    (*(csharp2cuda_temp_545) = csharp2cuda_temp_547);
                }
            }
#line 1770 "SequencePathModule.cs"
            break;
#line 1771 "SequencePathModule.cs"
        case 32:
#line 1772 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1773 "SequencePathModule.cs"
            {
#line 1774 "SequencePathModule.cs"
                int state_count = 0;
#line 1775 "SequencePathModule.cs"
#line 1775 "SequencePathModule.cs"
                float csharp2cuda_temp_548 = (second)->scalar_value;
#line 1775 "SequencePathModule.cs"
                int* csharp2cuda_temp_549 = &(state_count);
#line 1775 "SequencePathModule.cs"
                bool csharp2cuda_temp_550 = mathblocks_sequence_positive_integer(csharp2cuda_temp_548, csharp2cuda_temp_549);
#line 1775 "SequencePathModule.cs"
                bool csharp2cuda_temp_551;
#line 1775 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_550))))
                {
#line 1775 "SequencePathModule.cs"
                    csharp2cuda_temp_551 = ((state_count) > (mathblocks_limit_state_count()));
                }
                else
                {
#line 1775 "SequencePathModule.cs"
                    csharp2cuda_temp_551 = true;
                }
                if (csharp2cuda_temp_551)
#line 1776 "SequencePathModule.cs"
                {
#line 1777 "SequencePathModule.cs"
#line 1777 "SequencePathModule.cs"
                    int* csharp2cuda_temp_552 = &((output)->valid);
                    (*(csharp2cuda_temp_552) = 0);
                }
                else
#line 1780 "SequencePathModule.cs"
                {
#line 1781 "SequencePathModule.cs"
                    {
#line 1781 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1781 "SequencePathModule.cs"
                            bool csharp2cuda_temp_554 = (output)->valid;
#line 1781 "SequencePathModule.cs"
                            bool csharp2cuda_temp_555;
#line 1781 "SequencePathModule.cs"
                            if (csharp2cuda_temp_554)
                            {
#line 1781 "SequencePathModule.cs"
                                int csharp2cuda_temp_556 = (first)->count;
#line 1781 "SequencePathModule.cs"
                                csharp2cuda_temp_555 = ((index) < (csharp2cuda_temp_556));
                            }
                            else
                            {
#line 1781 "SequencePathModule.cs"
                                csharp2cuda_temp_555 = false;
                            }
                            if (!(csharp2cuda_temp_555))
                                break;
#line 1782 "SequencePathModule.cs"
                            {
#line 1783 "SequencePathModule.cs"
                                int state = 0;
#line 1784 "SequencePathModule.cs"
#line 1784 "SequencePathModule.cs"
                                float csharp2cuda_temp_557 = (a)[index];
#line 1784 "SequencePathModule.cs"
                                int* csharp2cuda_temp_558 = &(state);
#line 1784 "SequencePathModule.cs"
                                bool csharp2cuda_temp_559 = mathblocks_nonnegative_integer(csharp2cuda_temp_557, csharp2cuda_temp_558);
#line 1784 "SequencePathModule.cs"
                                bool csharp2cuda_temp_560;
#line 1784 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_559))))
                                {
#line 1784 "SequencePathModule.cs"
                                    csharp2cuda_temp_560 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1784 "SequencePathModule.cs"
                                    csharp2cuda_temp_560 = true;
                                }
                                if (csharp2cuda_temp_560)
                                {
#line 1785 "SequencePathModule.cs"
#line 1785 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_561 = &((output)->valid);
                                    (*(csharp2cuda_temp_561) = 0);
                                }
                            }
#line 1781 "SequencePathModule.cs"
                            int* csharp2cuda_temp_553 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_553));
                        }
                    }
#line 1787 "SequencePathModule.cs"
#line 1787 "SequencePathModule.cs"
                    bool csharp2cuda_temp_562 = (output)->valid;
                    if ((!(csharp2cuda_temp_562)))
                    {
#line 1788 "SequencePathModule.cs"
                        break;
                    }
#line 1789 "SequencePathModule.cs"
#line 1789 "SequencePathModule.cs"
                    bool csharp2cuda_temp_563 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_563)))
                    {
#line 1790 "SequencePathModule.cs"
                        break;
                    }
#line 1791 "SequencePathModule.cs"
                    {
#line 1791 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1791 "SequencePathModule.cs"
                            bool csharp2cuda_temp_565 = (output)->valid;
#line 1791 "SequencePathModule.cs"
                            bool csharp2cuda_temp_566;
#line 1791 "SequencePathModule.cs"
                            if (csharp2cuda_temp_565)
                            {
#line 1791 "SequencePathModule.cs"
                                int csharp2cuda_temp_567 = (output)->count;
#line 1791 "SequencePathModule.cs"
                                csharp2cuda_temp_566 = ((index) < (csharp2cuda_temp_567));
                            }
                            else
                            {
#line 1791 "SequencePathModule.cs"
                                csharp2cuda_temp_566 = false;
                            }
                            if (!(csharp2cuda_temp_566))
                                break;
#line 1792 "SequencePathModule.cs"
#line 1792 "SequencePathModule.cs"
                            float* csharp2cuda_temp_568 = &((result)[index]);
                            (*(csharp2cuda_temp_568) = 0.0f);
#line 1791 "SequencePathModule.cs"
                            int* csharp2cuda_temp_564 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_564));
                        }
                    }
#line 1793 "SequencePathModule.cs"
                    {
#line 1793 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1793 "SequencePathModule.cs"
                            bool csharp2cuda_temp_570 = (output)->valid;
#line 1793 "SequencePathModule.cs"
                            bool csharp2cuda_temp_571;
#line 1793 "SequencePathModule.cs"
                            if (csharp2cuda_temp_570)
                            {
#line 1793 "SequencePathModule.cs"
                                int csharp2cuda_temp_572 = (first)->count;
#line 1793 "SequencePathModule.cs"
                                csharp2cuda_temp_571 = ((index) < (csharp2cuda_temp_572));
                            }
                            else
                            {
#line 1793 "SequencePathModule.cs"
                                csharp2cuda_temp_571 = false;
                            }
                            if (!(csharp2cuda_temp_571))
                                break;
#line 1794 "SequencePathModule.cs"
#line 1794 "SequencePathModule.cs"
                            float csharp2cuda_temp_573 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1794 "SequencePathModule.cs"
                            float csharp2cuda_temp_574 = (a)[index];
#line 1794 "SequencePathModule.cs"
                            float* csharp2cuda_temp_575 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_573), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_574))]);
#line 1794 "SequencePathModule.cs"
                            float csharp2cuda_temp_576 = *(csharp2cuda_temp_575);
                            (*(csharp2cuda_temp_575) = __fadd_rn(csharp2cuda_temp_576, 1.0f));
#line 1793 "SequencePathModule.cs"
                            int* csharp2cuda_temp_569 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_569));
                        }
                    }
                }
            }
#line 1797 "SequencePathModule.cs"
            break;
#line 1804 "SequencePathModule.cs"
        case 33:
        case 34:
        case 35:
        case 36:
#line 1808 "SequencePathModule.cs"
            {
#line 1809 "SequencePathModule.cs"
                bool shift_forward = ((opcode) < (35));
#line 1810 "SequencePathModule.cs"
                int csharp2cuda_temp_577 = csharp2cuda_i32_rem(opcode, 2);
#line 1810 "SequencePathModule.cs"
                bool shift_sibling = ((csharp2cuda_temp_577) == (0));
#line 1811 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_578;
#line 1811 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1811 "SequencePathModule.cs"
                    csharp2cuda_temp_578 = (inputs)[3];
                }
                else
                {
#line 1811 "SequencePathModule.cs"
                    csharp2cuda_temp_578 = ((MathBlockSlot*)(nullptr));
                }
#line 1811 "SequencePathModule.cs"
                const MathBlockSlot* shift_offset_input = csharp2cuda_temp_578;
#line 1812 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_579;
#line 1812 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1812 "SequencePathModule.cs"
                    csharp2cuda_temp_579 = (inputs)[4];
                }
                else
                {
#line 1812 "SequencePathModule.cs"
                    csharp2cuda_temp_579 = ((MathBlockSlot*)(nullptr));
                }
#line 1812 "SequencePathModule.cs"
                const MathBlockSlot* shift_fill_input = csharp2cuda_temp_579;
#line 1813 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_580 = (second)->data_pointer;
#line 1813 "SequencePathModule.cs"
                const int* shift_flags = ((int*)(csharp2cuda_temp_580));
#line 1814 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_581 = (third)->data_pointer;
#line 1814 "SequencePathModule.cs"
                const float* shift_counts = ((float*)(csharp2cuda_temp_581));
#line 1815 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_582 = (output)->data_pointer;
#line 1815 "SequencePathModule.cs"
                int* shift_boolean = ((int*)(csharp2cuda_temp_582));
#line 1816 "SequencePathModule.cs"
                int shift_rows = (first)->count;
#line 1817 "SequencePathModule.cs"
                float csharp2cuda_temp_583;
#line 1817 "SequencePathModule.cs"
                if (((((void*)(shift_offset_input))) == (((void*)(nullptr)))))
                {
#line 1817 "SequencePathModule.cs"
                    csharp2cuda_temp_583 = 0.0f;
                }
                else
                {
#line 1817 "SequencePathModule.cs"
                    csharp2cuda_temp_583 = (shift_offset_input)->scalar_value;
                }
#line 1817 "SequencePathModule.cs"
                float shift_offset_value = csharp2cuda_temp_583;
#line 1818 "SequencePathModule.cs"
#line 1818 "SequencePathModule.cs"
                int csharp2cuda_temp_584;
#line 1818 "SequencePathModule.cs"
                if (shift_sibling)
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_584 = 4;
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_584 = 5;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_585;
#line 1818 "SequencePathModule.cs"
                if (!(((input_count) != (csharp2cuda_temp_584))))
                {
#line 1818 "SequencePathModule.cs"
                    bool csharp2cuda_temp_586 = (shift_offset_input)->valid;
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_585 = (!(csharp2cuda_temp_586));
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_585 = true;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_587;
#line 1818 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_585))
                {
#line 1818 "SequencePathModule.cs"
                    bool csharp2cuda_temp_588;
#line 1818 "SequencePathModule.cs"
                    if ((!(shift_sibling)))
                    {
#line 1818 "SequencePathModule.cs"
                        bool csharp2cuda_temp_589 = (shift_fill_input)->valid;
#line 1818 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = (!(csharp2cuda_temp_589));
                    }
                    else
                    {
#line 1818 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = false;
                    }
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_587 = csharp2cuda_temp_588;
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_587 = true;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_590;
#line 1818 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_587))
                {
#line 1819 "SequencePathModule.cs"
                    int csharp2cuda_temp_591 = (second)->count;
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_590 = ((csharp2cuda_temp_591) != (shift_rows));
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_590 = true;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_592;
#line 1818 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_590))
                {
#line 1819 "SequencePathModule.cs"
                    int csharp2cuda_temp_593 = (third)->count;
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_592 = ((csharp2cuda_temp_593) != (shift_rows));
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_592 = true;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_594;
#line 1818 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_592))
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_594 = (!(((shift_offset_value) >= (1.0f))));
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_594 = true;
                }
#line 1818 "SequencePathModule.cs"
                bool csharp2cuda_temp_595;
#line 1818 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_594))
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_595 = ((shift_offset_value) != (truncf(shift_offset_value)));
                }
                else
                {
#line 1818 "SequencePathModule.cs"
                    csharp2cuda_temp_595 = true;
                }
                if (csharp2cuda_temp_595)
#line 1821 "SequencePathModule.cs"
                {
#line 1822 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1822 "SequencePathModule.cs"
#line 1822 "SequencePathModule.cs"
                        int* csharp2cuda_temp_596 = &((output)->valid);
                        (*(csharp2cuda_temp_596) = 0);
                    }
#line 1823 "SequencePathModule.cs"
                    break;
                }
#line 1825 "SequencePathModule.cs"
#line 1825 "SequencePathModule.cs"
                bool csharp2cuda_temp_597 = mathblocks_sequence_set_vector_shape(output, shift_rows);
                if ((!(csharp2cuda_temp_597)))
                {
#line 1826 "SequencePathModule.cs"
                    break;
                }
#line 1827 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1828 "SequencePathModule.cs"
                {
#line 1829 "SequencePathModule.cs"
#line 1829 "SequencePathModule.cs"
                    float* csharp2cuda_temp_598 = &((output)->scalar_value);
#line 1829 "SequencePathModule.cs"
                    float csharp2cuda_temp_599;
#line 1829 "SequencePathModule.cs"
                    if (((shift_offset_value) < (((float)(shift_rows)))))
                    {
#line 1829 "SequencePathModule.cs"
                        csharp2cuda_temp_599 = shift_offset_value;
                    }
                    else
                    {
#line 1829 "SequencePathModule.cs"
                        csharp2cuda_temp_599 = ((float)(shift_rows));
                    }
                    (*(csharp2cuda_temp_598) = csharp2cuda_temp_599);
                }
#line 1831 "SequencePathModule.cs"
                __syncthreads();
#line 1832 "SequencePathModule.cs"
                {
#line 1832 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1832 "SequencePathModule.cs"
                        bool csharp2cuda_temp_602 = (output)->valid;
#line 1832 "SequencePathModule.cs"
                        bool csharp2cuda_temp_603;
#line 1832 "SequencePathModule.cs"
                        if (csharp2cuda_temp_602)
                        {
#line 1832 "SequencePathModule.cs"
                            csharp2cuda_temp_603 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1832 "SequencePathModule.cs"
                            csharp2cuda_temp_603 = false;
                        }
                        if (!(csharp2cuda_temp_603))
                            break;
#line 1833 "SequencePathModule.cs"
                        {
#line 1834 "SequencePathModule.cs"
                            float shift_count_value = (shift_counts)[shift_index];
#line 1835 "SequencePathModule.cs"
#line 1835 "SequencePathModule.cs"
                            bool csharp2cuda_temp_604;
#line 1835 "SequencePathModule.cs"
                            if (!((!(((shift_count_value) >= (0.0f))))))
                            {
#line 1835 "SequencePathModule.cs"
                                csharp2cuda_temp_604 = ((shift_count_value) != (truncf(shift_count_value)));
                            }
                            else
                            {
#line 1835 "SequencePathModule.cs"
                                csharp2cuda_temp_604 = true;
                            }
#line 1835 "SequencePathModule.cs"
                            bool csharp2cuda_temp_605;
#line 1835 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_604))
                            {
#line 1835 "SequencePathModule.cs"
                                csharp2cuda_temp_605 = (!(isfinite(shift_count_value)));
                            }
                            else
                            {
#line 1835 "SequencePathModule.cs"
                                csharp2cuda_temp_605 = true;
                            }
                            if (csharp2cuda_temp_605)
                            {
#line 1836 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 1832 "SequencePathModule.cs"
                        int* csharp2cuda_temp_600 = &(shift_index);
#line 1832 "SequencePathModule.cs"
                        int csharp2cuda_temp_601 = *(csharp2cuda_temp_600);
                        (*(csharp2cuda_temp_600) = csharp2cuda_i32_add(csharp2cuda_temp_601, blockDim.x));
                    }
                }
#line 1838 "SequencePathModule.cs"
                __syncthreads();
#line 1839 "SequencePathModule.cs"
                float csharp2cuda_temp_606 = (output)->scalar_value;
#line 1839 "SequencePathModule.cs"
                int shift_offset = csharp2cuda_f64_to_i32(csharp2cuda_temp_606);
#line 1840 "SequencePathModule.cs"
                float shift_fill = 0.0f;
#line 1841 "SequencePathModule.cs"
#line 1841 "SequencePathModule.cs"
                bool csharp2cuda_temp_607 = (output)->valid;
#line 1841 "SequencePathModule.cs"
                bool csharp2cuda_temp_608;
#line 1841 "SequencePathModule.cs"
                if (csharp2cuda_temp_607)
                {
#line 1841 "SequencePathModule.cs"
                    csharp2cuda_temp_608 = (!(shift_sibling));
                }
                else
                {
#line 1841 "SequencePathModule.cs"
                    csharp2cuda_temp_608 = false;
                }
                if (csharp2cuda_temp_608)
                {
#line 1842 "SequencePathModule.cs"
#line 1842 "SequencePathModule.cs"
                    float* csharp2cuda_temp_609 = &(shift_fill);
#line 1842 "SequencePathModule.cs"
                    float csharp2cuda_temp_610 = (shift_fill_input)->scalar_value;
                    (*(csharp2cuda_temp_609) = csharp2cuda_temp_610);
                }
#line 1843 "SequencePathModule.cs"
                {
#line 1843 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1843 "SequencePathModule.cs"
                        bool csharp2cuda_temp_613 = (output)->valid;
#line 1843 "SequencePathModule.cs"
                        bool csharp2cuda_temp_614;
#line 1843 "SequencePathModule.cs"
                        if (csharp2cuda_temp_613)
                        {
#line 1843 "SequencePathModule.cs"
                            csharp2cuda_temp_614 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1843 "SequencePathModule.cs"
                            csharp2cuda_temp_614 = false;
                        }
                        if (!(csharp2cuda_temp_614))
                            break;
#line 1844 "SequencePathModule.cs"
                        {
#line 1845 "SequencePathModule.cs"
                            bool shift_available = false;
#line 1846 "SequencePathModule.cs"
                            int shift_source = 0;
#line 1847 "SequencePathModule.cs"
                            if (shift_forward)
#line 1848 "SequencePathModule.cs"
                            {
#line 1849 "SequencePathModule.cs"
                                if (((shift_index) < (csharp2cuda_i32_sub(shift_rows, shift_offset))))
#line 1850 "SequencePathModule.cs"
                                {
#line 1851 "SequencePathModule.cs"
#line 1851 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_615 = &(shift_source);
                                    (*(csharp2cuda_temp_615) = csharp2cuda_i32_add(shift_index, shift_offset));
#line 1852 "SequencePathModule.cs"
#line 1852 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_616 = &(shift_available);
#line 1852 "SequencePathModule.cs"
                                    float csharp2cuda_temp_617 = (shift_counts)[shift_source];
#line 1852 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_618;
#line 1852 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_617) >= (((float)(shift_offset)))))
                                    {
#line 1852 "SequencePathModule.cs"
                                        csharp2cuda_temp_618 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1852 "SequencePathModule.cs"
                                        csharp2cuda_temp_618 = false;
                                    }
                                    (*(csharp2cuda_temp_616) = csharp2cuda_temp_618);
                                }
                            }
                            else
                            {
#line 1855 "SequencePathModule.cs"
                                if (((shift_index) >= (shift_offset)))
#line 1856 "SequencePathModule.cs"
                                {
#line 1857 "SequencePathModule.cs"
#line 1857 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_619 = &(shift_source);
                                    (*(csharp2cuda_temp_619) = csharp2cuda_i32_sub(shift_index, shift_offset));
#line 1858 "SequencePathModule.cs"
#line 1858 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_620 = &(shift_available);
#line 1858 "SequencePathModule.cs"
                                    float csharp2cuda_temp_621 = (shift_counts)[shift_index];
#line 1858 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_622;
#line 1858 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_621) >= (((float)(shift_offset)))))
                                    {
#line 1858 "SequencePathModule.cs"
                                        csharp2cuda_temp_622 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1858 "SequencePathModule.cs"
                                        csharp2cuda_temp_622 = false;
                                    }
                                    (*(csharp2cuda_temp_620) = csharp2cuda_temp_622);
                                }
                            }
#line 1860 "SequencePathModule.cs"
                            if (shift_sibling)
                            {
#line 1861 "SequencePathModule.cs"
#line 1861 "SequencePathModule.cs"
                                int* csharp2cuda_temp_623 = &((shift_boolean)[shift_index]);
                                (*(csharp2cuda_temp_623) = shift_available);
                            }
                            else
                            {
#line 1863 "SequencePathModule.cs"
#line 1863 "SequencePathModule.cs"
                                float* csharp2cuda_temp_624 = &((result)[shift_index]);
#line 1863 "SequencePathModule.cs"
                                float csharp2cuda_temp_625;
#line 1863 "SequencePathModule.cs"
                                if (shift_available)
                                {
#line 1863 "SequencePathModule.cs"
                                    csharp2cuda_temp_625 = (a)[shift_source];
                                }
                                else
                                {
#line 1863 "SequencePathModule.cs"
                                    csharp2cuda_temp_625 = shift_fill;
                                }
                                (*(csharp2cuda_temp_624) = csharp2cuda_temp_625);
                            }
                        }
#line 1843 "SequencePathModule.cs"
                        int* csharp2cuda_temp_611 = &(shift_index);
#line 1843 "SequencePathModule.cs"
                        int csharp2cuda_temp_612 = *(csharp2cuda_temp_611);
                        (*(csharp2cuda_temp_611) = csharp2cuda_i32_add(csharp2cuda_temp_612, blockDim.x));
                    }
                }
#line 1865 "SequencePathModule.cs"
                break;
            }
#line 1867 "SequencePathModule.cs"
        case 37:
        case 38:
        case 39:
        case 40:
        case 41:
        case 42:
#line 1873 "SequencePathModule.cs"
            mathblocks_sequence_offsets(opcode, inputs, input_count, output);
#line 1874 "SequencePathModule.cs"
            break;
#line 1882 "SequencePathModule.cs"
        case 43:
        case 44:
#line 1884 "SequencePathModule.cs"
            {
#line 1885 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_626;
#line 1885 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1885 "SequencePathModule.cs"
                    csharp2cuda_temp_626 = (inputs)[3];
                }
                else
                {
#line 1885 "SequencePathModule.cs"
                    csharp2cuda_temp_626 = ((MathBlockSlot*)(nullptr));
                }
#line 1885 "SequencePathModule.cs"
                const MathBlockSlot* start_slot = csharp2cuda_temp_626;
#line 1886 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_627;
#line 1886 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1886 "SequencePathModule.cs"
                    csharp2cuda_temp_627 = (inputs)[4];
                }
                else
                {
#line 1886 "SequencePathModule.cs"
                    csharp2cuda_temp_627 = ((MathBlockSlot*)(nullptr));
                }
#line 1886 "SequencePathModule.cs"
                const MathBlockSlot* end_slot = csharp2cuda_temp_627;
#line 1887 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_628;
#line 1887 "SequencePathModule.cs"
                if (((input_count) > (5)))
                {
#line 1887 "SequencePathModule.cs"
                    csharp2cuda_temp_628 = (inputs)[5];
                }
                else
                {
#line 1887 "SequencePathModule.cs"
                    csharp2cuda_temp_628 = ((MathBlockSlot*)(nullptr));
                }
#line 1887 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_628;
#line 1888 "SequencePathModule.cs"
                int* csharp2cuda_temp_629;
#line 1888 "SequencePathModule.cs"
                if (((((void*)(second))) == (((void*)(nullptr)))))
                {
#line 1888 "SequencePathModule.cs"
                    csharp2cuda_temp_629 = ((int*)(nullptr));
                }
                else
                {
#line 1888 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_630 = (second)->data_pointer;
#line 1888 "SequencePathModule.cs"
                    csharp2cuda_temp_629 = ((int*)(csharp2cuda_temp_630));
                }
#line 1888 "SequencePathModule.cs"
                const int* available = csharp2cuda_temp_629;
#line 1889 "SequencePathModule.cs"
                float* csharp2cuda_temp_631;
#line 1889 "SequencePathModule.cs"
                if (((((void*)(third))) == (((void*)(nullptr)))))
                {
#line 1889 "SequencePathModule.cs"
                    csharp2cuda_temp_631 = ((float*)(nullptr));
                }
                else
                {
#line 1889 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_632 = (third)->data_pointer;
#line 1889 "SequencePathModule.cs"
                    csharp2cuda_temp_631 = ((float*)(csharp2cuda_temp_632));
                }
#line 1889 "SequencePathModule.cs"
                const float* counts = csharp2cuda_temp_631;
#line 1890 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_633 = (output)->data_pointer;
#line 1890 "SequencePathModule.cs"
                int* flags = ((int*)(csharp2cuda_temp_633));
#line 1891 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1892 "SequencePathModule.cs"
                {
#line 1893 "SequencePathModule.cs"
                    int count = (first)->count;
#line 1894 "SequencePathModule.cs"
                    float start = (start_slot)->scalar_value;
#line 1895 "SequencePathModule.cs"
                    float end = (end_slot)->scalar_value;
#line 1896 "SequencePathModule.cs"
                    float fill = 0.0f;
#line 1897 "SequencePathModule.cs"
                    if (((opcode) == (43)))
                    {
#line 1898 "SequencePathModule.cs"
#line 1898 "SequencePathModule.cs"
                        float* csharp2cuda_temp_634 = &(fill);
#line 1898 "SequencePathModule.cs"
                        float csharp2cuda_temp_635 = (fill_slot)->scalar_value;
                        (*(csharp2cuda_temp_634) = csharp2cuda_temp_635);
                    }
#line 1899 "SequencePathModule.cs"
#line 1899 "SequencePathModule.cs"
                    bool csharp2cuda_temp_636 = (start_slot)->valid;
#line 1899 "SequencePathModule.cs"
                    bool csharp2cuda_temp_637;
#line 1899 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_636))))
                    {
#line 1899 "SequencePathModule.cs"
                        bool csharp2cuda_temp_638 = (end_slot)->valid;
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = (!(csharp2cuda_temp_638));
                    }
                    else
                    {
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = true;
                    }
#line 1899 "SequencePathModule.cs"
                    bool csharp2cuda_temp_639;
#line 1899 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_637))
                    {
#line 1899 "SequencePathModule.cs"
                        bool csharp2cuda_temp_640;
#line 1899 "SequencePathModule.cs"
                        if (((opcode) == (43)))
                        {
#line 1899 "SequencePathModule.cs"
                            bool csharp2cuda_temp_641 = (fill_slot)->valid;
#line 1899 "SequencePathModule.cs"
                            csharp2cuda_temp_640 = (!(csharp2cuda_temp_641));
                        }
                        else
                        {
#line 1899 "SequencePathModule.cs"
                            csharp2cuda_temp_640 = false;
                        }
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_639 = csharp2cuda_temp_640;
                    }
                    else
                    {
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_639 = true;
                    }
#line 1899 "SequencePathModule.cs"
                    bool csharp2cuda_temp_642;
#line 1899 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_639))
                    {
#line 1900 "SequencePathModule.cs"
                        int csharp2cuda_temp_643 = (second)->count;
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_642 = ((csharp2cuda_temp_643) != (count));
                    }
                    else
                    {
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_642 = true;
                    }
#line 1899 "SequencePathModule.cs"
                    bool csharp2cuda_temp_644;
#line 1899 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_642))
                    {
#line 1900 "SequencePathModule.cs"
                        int csharp2cuda_temp_645 = (third)->count;
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_644 = ((csharp2cuda_temp_645) != (count));
                    }
                    else
                    {
#line 1899 "SequencePathModule.cs"
                        csharp2cuda_temp_644 = true;
                    }
                    if (csharp2cuda_temp_644)
#line 1901 "SequencePathModule.cs"
                    {
#line 1902 "SequencePathModule.cs"
#line 1902 "SequencePathModule.cs"
                        int* csharp2cuda_temp_646 = &((output)->valid);
                        (*(csharp2cuda_temp_646) = 0);
#line 1903 "SequencePathModule.cs"
                        break;
                    }
#line 1905 "SequencePathModule.cs"
#line 1905 "SequencePathModule.cs"
                    bool csharp2cuda_temp_647;
#line 1905 "SequencePathModule.cs"
                    if (!((!(isfinite(start)))))
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_647 = (!(isfinite(end)));
                    }
                    else
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_647 = true;
                    }
#line 1905 "SequencePathModule.cs"
                    bool csharp2cuda_temp_648;
#line 1905 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_647))
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_648 = ((start) != (floorf(start)));
                    }
                    else
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_648 = true;
                    }
#line 1905 "SequencePathModule.cs"
                    bool csharp2cuda_temp_649;
#line 1905 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_648))
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_649 = ((end) != (floorf(end)));
                    }
                    else
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_649 = true;
                    }
#line 1905 "SequencePathModule.cs"
                    bool csharp2cuda_temp_650;
#line 1905 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_649))
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_650 = ((start) > (end));
                    }
                    else
                    {
#line 1905 "SequencePathModule.cs"
                        csharp2cuda_temp_650 = true;
                    }
                    if (csharp2cuda_temp_650)
#line 1907 "SequencePathModule.cs"
                    {
#line 1908 "SequencePathModule.cs"
#line 1908 "SequencePathModule.cs"
                        int* csharp2cuda_temp_651 = &((output)->valid);
                        (*(csharp2cuda_temp_651) = 0);
#line 1909 "SequencePathModule.cs"
                        break;
                    }
#line 1911 "SequencePathModule.cs"
                    {
#line 1911 "SequencePathModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 1911 "SequencePathModule.cs"
                            bool csharp2cuda_temp_653 = (output)->valid;
#line 1911 "SequencePathModule.cs"
                            bool csharp2cuda_temp_654;
#line 1911 "SequencePathModule.cs"
                            if (csharp2cuda_temp_653)
                            {
#line 1911 "SequencePathModule.cs"
                                csharp2cuda_temp_654 = ((row) < (count));
                            }
                            else
                            {
#line 1911 "SequencePathModule.cs"
                                csharp2cuda_temp_654 = false;
                            }
                            if (!(csharp2cuda_temp_654))
                                break;
#line 1912 "SequencePathModule.cs"
#line 1912 "SequencePathModule.cs"
                            float csharp2cuda_temp_655 = (counts)[row];
#line 1912 "SequencePathModule.cs"
                            bool csharp2cuda_temp_656;
#line 1912 "SequencePathModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_655)))))
                            {
#line 1912 "SequencePathModule.cs"
                                float csharp2cuda_temp_657 = (counts)[row];
#line 1912 "SequencePathModule.cs"
                                csharp2cuda_temp_656 = ((csharp2cuda_temp_657) < (0.0f));
                            }
                            else
                            {
#line 1912 "SequencePathModule.cs"
                                csharp2cuda_temp_656 = true;
                            }
#line 1912 "SequencePathModule.cs"
                            bool csharp2cuda_temp_658;
#line 1912 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_656))
                            {
#line 1912 "SequencePathModule.cs"
                                float csharp2cuda_temp_659 = (counts)[row];
#line 1912 "SequencePathModule.cs"
                                float csharp2cuda_temp_660 = (counts)[row];
#line 1912 "SequencePathModule.cs"
                                csharp2cuda_temp_658 = ((csharp2cuda_temp_659) != (floorf(csharp2cuda_temp_660)));
                            }
                            else
                            {
#line 1912 "SequencePathModule.cs"
                                csharp2cuda_temp_658 = true;
                            }
                            if (csharp2cuda_temp_658)
                            {
#line 1913 "SequencePathModule.cs"
#line 1913 "SequencePathModule.cs"
                                int* csharp2cuda_temp_661 = &((output)->valid);
                                (*(csharp2cuda_temp_661) = 0);
                            }
#line 1911 "SequencePathModule.cs"
                            int* csharp2cuda_temp_652 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_652));
                        }
                    }
#line 1914 "SequencePathModule.cs"
#line 1914 "SequencePathModule.cs"
                    bool csharp2cuda_temp_662 = (output)->valid;
                    if ((!(csharp2cuda_temp_662)))
                    {
#line 1915 "SequencePathModule.cs"
                        break;
                    }
#line 1916 "SequencePathModule.cs"
#line 1916 "SequencePathModule.cs"
                    bool csharp2cuda_temp_663 = mathblocks_sequence_set_vector_shape(output, count);
                    if ((!(csharp2cuda_temp_663)))
                    {
#line 1917 "SequencePathModule.cs"
                        break;
                    }
#line 1918 "SequencePathModule.cs"
                    int segment_start = 0;
#line 1919 "SequencePathModule.cs"
                    while (true)
                    {
#line 1919 "SequencePathModule.cs"
                        bool csharp2cuda_temp_664 = (output)->valid;
#line 1919 "SequencePathModule.cs"
                        bool csharp2cuda_temp_665;
#line 1919 "SequencePathModule.cs"
                        if (csharp2cuda_temp_664)
                        {
#line 1919 "SequencePathModule.cs"
                            csharp2cuda_temp_665 = ((segment_start) < (count));
                        }
                        else
                        {
#line 1919 "SequencePathModule.cs"
                            csharp2cuda_temp_665 = false;
                        }
                        if (!(csharp2cuda_temp_665))
                            break;
#line 1920 "SequencePathModule.cs"
                        {
#line 1921 "SequencePathModule.cs"
                            int segment_end = csharp2cuda_i32_add(segment_start, 1);
#line 1922 "SequencePathModule.cs"
                            while (true)
                            {
#line 1922 "SequencePathModule.cs"
                                bool csharp2cuda_temp_666;
#line 1922 "SequencePathModule.cs"
                                if (((segment_end) < (count)))
                                {
#line 1922 "SequencePathModule.cs"
                                    float csharp2cuda_temp_667 = (counts)[segment_end];
#line 1922 "SequencePathModule.cs"
                                    csharp2cuda_temp_666 = ((csharp2cuda_temp_667) != (0.0f));
                                }
                                else
                                {
#line 1922 "SequencePathModule.cs"
                                    csharp2cuda_temp_666 = false;
                                }
                                if (!(csharp2cuda_temp_666))
                                    break;
#line 1923 "SequencePathModule.cs"
#line 1923 "SequencePathModule.cs"
                                int* csharp2cuda_temp_668 = &(segment_end);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_668));
                            }
#line 1924 "SequencePathModule.cs"
                            int low_position = segment_start;
#line 1925 "SequencePathModule.cs"
                            float low_sum = 0.0f;
#line 1926 "SequencePathModule.cs"
                            int low_missing = 0;
#line 1927 "SequencePathModule.cs"
                            int high_position = segment_start;
#line 1928 "SequencePathModule.cs"
                            float high_sum = 0.0f;
#line 1929 "SequencePathModule.cs"
                            int high_missing = 0;
#line 1930 "SequencePathModule.cs"
                            {
#line 1930 "SequencePathModule.cs"
                                int row = segment_start;
                                while (true)
                                {
                                    if (!(((row) < (segment_end))))
                                        break;
#line 1931 "SequencePathModule.cs"
                                    {
#line 1932 "SequencePathModule.cs"
                                        float low = __fadd_rn(((float)(row)), start);
#line 1933 "SequencePathModule.cs"
                                        float high = __fadd_rn(((float)(row)), end);
#line 1934 "SequencePathModule.cs"
                                        bool row_valid = false;
#line 1935 "SequencePathModule.cs"
                                        float difference = 0.0f;
#line 1936 "SequencePathModule.cs"
#line 1936 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_670;
#line 1936 "SequencePathModule.cs"
                                        if (((low) >= (((float)(segment_start)))))
                                        {
#line 1936 "SequencePathModule.cs"
                                            csharp2cuda_temp_670 = ((high) < (((float)(segment_end))));
                                        }
                                        else
                                        {
#line 1936 "SequencePathModule.cs"
                                            csharp2cuda_temp_670 = false;
                                        }
                                        if (csharp2cuda_temp_670)
#line 1937 "SequencePathModule.cs"
                                        {
#line 1938 "SequencePathModule.cs"
                                            int low_target = csharp2cuda_f64_to_i32(low);
#line 1939 "SequencePathModule.cs"
                                            int high_target = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(high), 1);
#line 1940 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((low_position) < (low_target))))
                                                    break;
#line 1941 "SequencePathModule.cs"
                                                {
#line 1942 "SequencePathModule.cs"
#line 1942 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_671 = (available)[low_position];
                                                    if (((csharp2cuda_temp_671) != (0)))
                                                    {
#line 1943 "SequencePathModule.cs"
#line 1943 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_672 = &(low_sum);
#line 1943 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_673 = *(csharp2cuda_temp_672);
#line 1943 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_674 = (a)[low_position];
                                                        (*(csharp2cuda_temp_672) = __fadd_rn(csharp2cuda_temp_673, csharp2cuda_temp_674));
                                                    }
                                                    else
                                                    {
#line 1945 "SequencePathModule.cs"
#line 1945 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_675 = &(low_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_675));
                                                    }
#line 1946 "SequencePathModule.cs"
#line 1946 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_676 = &(low_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_676));
                                                }
                                            }
#line 1948 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((high_position) < (high_target))))
                                                    break;
#line 1949 "SequencePathModule.cs"
                                                {
#line 1950 "SequencePathModule.cs"
#line 1950 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_677 = (available)[high_position];
                                                    if (((csharp2cuda_temp_677) != (0)))
                                                    {
#line 1951 "SequencePathModule.cs"
#line 1951 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_678 = &(high_sum);
#line 1951 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_679 = *(csharp2cuda_temp_678);
#line 1951 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_680 = (a)[high_position];
                                                        (*(csharp2cuda_temp_678) = __fadd_rn(csharp2cuda_temp_679, csharp2cuda_temp_680));
                                                    }
                                                    else
                                                    {
#line 1953 "SequencePathModule.cs"
#line 1953 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_681 = &(high_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_681));
                                                    }
#line 1954 "SequencePathModule.cs"
#line 1954 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_682 = &(high_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_682));
                                                }
                                            }
#line 1956 "SequencePathModule.cs"
#line 1956 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_683 = &(difference);
                                            (*(csharp2cuda_temp_683) = __fsub_rn(high_sum, low_sum));
#line 1957 "SequencePathModule.cs"
#line 1957 "SequencePathModule.cs"
                                            bool* csharp2cuda_temp_684 = &(row_valid);
#line 1957 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_685;
#line 1957 "SequencePathModule.cs"
                                            if (((low_missing) == (high_missing)))
                                            {
#line 1957 "SequencePathModule.cs"
                                                csharp2cuda_temp_685 = isfinite(difference);
                                            }
                                            else
                                            {
#line 1957 "SequencePathModule.cs"
                                                csharp2cuda_temp_685 = false;
                                            }
                                            (*(csharp2cuda_temp_684) = csharp2cuda_temp_685);
                                        }
#line 1959 "SequencePathModule.cs"
                                        if (((opcode) == (44)))
                                        {
#line 1960 "SequencePathModule.cs"
#line 1960 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_686 = &((flags)[row]);
#line 1960 "SequencePathModule.cs"
                                            int csharp2cuda_temp_687;
#line 1960 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1960 "SequencePathModule.cs"
                                                csharp2cuda_temp_687 = 1;
                                            }
                                            else
                                            {
#line 1960 "SequencePathModule.cs"
                                                csharp2cuda_temp_687 = 0;
                                            }
                                            (*(csharp2cuda_temp_686) = csharp2cuda_temp_687);
                                        }
                                        else
                                        {
#line 1962 "SequencePathModule.cs"
#line 1962 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_688 = &((result)[row]);
#line 1962 "SequencePathModule.cs"
                                            float csharp2cuda_temp_689;
#line 1962 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1962 "SequencePathModule.cs"
                                                csharp2cuda_temp_689 = difference;
                                            }
                                            else
                                            {
#line 1962 "SequencePathModule.cs"
                                                csharp2cuda_temp_689 = fill;
                                            }
                                            (*(csharp2cuda_temp_688) = csharp2cuda_temp_689);
                                        }
                                    }
#line 1930 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_669 = &(row);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_669));
                                }
                            }
#line 1964 "SequencePathModule.cs"
#line 1964 "SequencePathModule.cs"
                            int* csharp2cuda_temp_690 = &(segment_start);
                            (*(csharp2cuda_temp_690) = segment_end);
                        }
                    }
                }
#line 1967 "SequencePathModule.cs"
                break;
            }
#line 1970 "SequencePathModule.cs"
        case 45:
        case 46:
        case 47:
        case 48:
        case 49:
        case 50:
        case 51:
        case 52:
        case 53:
        case 54:
#line 1980 "SequencePathModule.cs"
            mathblocks_sequence_masked(opcode, inputs, input_count, output);
#line 1981 "SequencePathModule.cs"
            break;
    }
}

#line 55 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result)
#line 57 "SequencePathModule.cs"
{
#line 58 "SequencePathModule.cs"
#line 58 "SequencePathModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_nonnegative_integer(value, result);
#line 58 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 58 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 58 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = *(result);
#line 58 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (0));
    }
    else
    {
#line 58 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 111 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output)
#line 117 "SequencePathModule.cs"
{
#line 118 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 119 "SequencePathModule.cs"
    unsigned long long* first_keys = ((unsigned long long*)(scratch));
#line 120 "SequencePathModule.cs"
    unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, count);
#line 121 "SequencePathModule.cs"
    int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, count)));
#line 122 "SequencePathModule.cs"
    int* second_indexes = csharp2cuda_pointer_add(first_indexes, count);
#line 123 "SequencePathModule.cs"
    int* ranks = csharp2cuda_pointer_add(second_indexes, count);
#line 124 "SequencePathModule.cs"
    int* lower_heap = csharp2cuda_pointer_add(ranks, count);
#line 125 "SequencePathModule.cs"
    int csharp2cuda_temp_0 = (output)->boolean_value;
#line 125 "SequencePathModule.cs"
    int* upper_heap = csharp2cuda_pointer_add(lower_heap, csharp2cuda_temp_0);
#line 126 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (output)->boolean_value;
#line 126 "SequencePathModule.cs"
    int* positions = csharp2cuda_pointer_add(upper_heap, csharp2cuda_temp_1);
#line 127 "SequencePathModule.cs"
    int* kinds = csharp2cuda_pointer_add(positions, count);
#line 131 "SequencePathModule.cs"
    const int virtual_lanes = 128;
#line 132 "SequencePathModule.cs"
    int* zero_counts = csharp2cuda_pointer_add(kinds, count);
#line 133 "SequencePathModule.cs"
    int* zero_prefix = csharp2cuda_pointer_add(zero_counts, virtual_lanes);
#line 135 "SequencePathModule.cs"
    {
#line 135 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 136 "SequencePathModule.cs"
            {
#line 137 "SequencePathModule.cs"
#line 137 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
                if ((!(isfinite(csharp2cuda_temp_4))))
                {
#line 138 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
#line 139 "SequencePathModule.cs"
#line 139 "SequencePathModule.cs"
                unsigned long long* csharp2cuda_temp_5 = &((first_keys)[index]);
#line 139 "SequencePathModule.cs"
                float csharp2cuda_temp_6 = (values)[index];
                (*(csharp2cuda_temp_5) = mathblocks_sequence_order_key(csharp2cuda_temp_6));
#line 140 "SequencePathModule.cs"
#line 140 "SequencePathModule.cs"
                int* csharp2cuda_temp_7 = &((first_indexes)[index]);
                (*(csharp2cuda_temp_7) = index);
            }
#line 135 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 135 "SequencePathModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, blockDim.x));
        }
    }
#line 142 "SequencePathModule.cs"
    __syncthreads();
#line 143 "SequencePathModule.cs"
#line 143 "SequencePathModule.cs"
    bool csharp2cuda_temp_8 = (output)->valid;
    if ((!(csharp2cuda_temp_8)))
    {
#line 144 "SequencePathModule.cs"
        return;
    }
#line 146 "SequencePathModule.cs"
    unsigned long long* source_keys = first_keys;
#line 147 "SequencePathModule.cs"
    unsigned long long* destination_keys = second_keys;
#line 148 "SequencePathModule.cs"
    int* source_indexes = first_indexes;
#line 149 "SequencePathModule.cs"
    int* destination_indexes = second_indexes;
#line 150 "SequencePathModule.cs"
    {
#line 150 "SequencePathModule.cs"
        int bit = 0;
        while (true)
        {
            if (!(((bit) < (64))))
                break;
#line 151 "SequencePathModule.cs"
            {
#line 152 "SequencePathModule.cs"
                {
#line 152 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 153 "SequencePathModule.cs"
                        {
#line 154 "SequencePathModule.cs"
                            long long csharp2cuda_temp_12 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 154 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_12);
#line 155 "SequencePathModule.cs"
                            long long csharp2cuda_temp_13 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 155 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_13);
#line 156 "SequencePathModule.cs"
                            int zeros = 0;
#line 157 "SequencePathModule.cs"
                            {
#line 157 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 158 "SequencePathModule.cs"
#line 158 "SequencePathModule.cs"
                                    unsigned long long csharp2cuda_temp_15 = (source_keys)[index];
                                    if (((((csharp2cuda_u64_shr(csharp2cuda_temp_15, bit)) & (1ull))) == (0ull)))
                                    {
#line 159 "SequencePathModule.cs"
#line 159 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_16 = &(zeros);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
#line 157 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_14 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                                }
                            }
#line 160 "SequencePathModule.cs"
#line 160 "SequencePathModule.cs"
                            int* csharp2cuda_temp_17 = &((zero_counts)[lane]);
                            (*(csharp2cuda_temp_17) = zeros);
                        }
#line 152 "SequencePathModule.cs"
                        int* csharp2cuda_temp_10 = &(lane);
#line 152 "SequencePathModule.cs"
                        int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                        (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, blockDim.x));
                    }
                }
#line 162 "SequencePathModule.cs"
                __syncthreads();
#line 163 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 164 "SequencePathModule.cs"
                {
#line 165 "SequencePathModule.cs"
                    int prefix = 0;
#line 166 "SequencePathModule.cs"
                    {
#line 166 "SequencePathModule.cs"
                        int lane = 0;
                        while (true)
                        {
                            if (!(((lane) < (virtual_lanes))))
                                break;
#line 167 "SequencePathModule.cs"
                            {
#line 168 "SequencePathModule.cs"
#line 168 "SequencePathModule.cs"
                                int* csharp2cuda_temp_19 = &((zero_prefix)[lane]);
                                (*(csharp2cuda_temp_19) = prefix);
#line 169 "SequencePathModule.cs"
#line 169 "SequencePathModule.cs"
                                int* csharp2cuda_temp_20 = &(prefix);
#line 169 "SequencePathModule.cs"
                                int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 169 "SequencePathModule.cs"
                                int csharp2cuda_temp_22 = (zero_counts)[lane];
                                (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, csharp2cuda_temp_22));
                            }
#line 166 "SequencePathModule.cs"
                            int* csharp2cuda_temp_18 = &(lane);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                        }
                    }
#line 171 "SequencePathModule.cs"
#line 171 "SequencePathModule.cs"
                    int* csharp2cuda_temp_23 = &((output)->columns);
                    (*(csharp2cuda_temp_23) = prefix);
                }
#line 173 "SequencePathModule.cs"
                __syncthreads();
#line 174 "SequencePathModule.cs"
                {
#line 174 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 175 "SequencePathModule.cs"
                        {
#line 176 "SequencePathModule.cs"
                            long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 176 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_26);
#line 177 "SequencePathModule.cs"
                            long long csharp2cuda_temp_27 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 177 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_27);
#line 178 "SequencePathModule.cs"
                            int zero_destination = (zero_prefix)[lane];
#line 179 "SequencePathModule.cs"
                            int csharp2cuda_temp_28 = (output)->columns;
#line 179 "SequencePathModule.cs"
                            int one_destination = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_28, begin), zero_destination);
#line 180 "SequencePathModule.cs"
                            {
#line 180 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 181 "SequencePathModule.cs"
                                    {
#line 182 "SequencePathModule.cs"
                                        unsigned long long key = (source_keys)[index];
#line 183 "SequencePathModule.cs"
                                        int csharp2cuda_temp_30;
#line 183 "SequencePathModule.cs"
                                        if (((((csharp2cuda_u64_shr(key, bit)) & (1ull))) == (0ull)))
                                        {
#line 184 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_31 = &(zero_destination);
#line 183 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                                        }
                                        else
                                        {
#line 185 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_32 = &(one_destination);
#line 183 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                                        }
#line 183 "SequencePathModule.cs"
                                        int destination = csharp2cuda_temp_30;
#line 186 "SequencePathModule.cs"
#line 186 "SequencePathModule.cs"
                                        unsigned long long* csharp2cuda_temp_33 = &((destination_keys)[destination]);
                                        (*(csharp2cuda_temp_33) = key);
#line 187 "SequencePathModule.cs"
#line 187 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_34 = &((destination_indexes)[destination]);
#line 187 "SequencePathModule.cs"
                                        int csharp2cuda_temp_35 = (source_indexes)[index];
                                        (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
                                    }
#line 180 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_29 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
                                }
                            }
                        }
#line 174 "SequencePathModule.cs"
                        int* csharp2cuda_temp_24 = &(lane);
#line 174 "SequencePathModule.cs"
                        int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                        (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
                    }
                }
#line 190 "SequencePathModule.cs"
                __syncthreads();
#line 191 "SequencePathModule.cs"
                unsigned long long* key_swap = source_keys;
#line 192 "SequencePathModule.cs"
#line 192 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_36 = &(source_keys);
                (*(csharp2cuda_temp_36) = destination_keys);
#line 193 "SequencePathModule.cs"
#line 193 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(destination_keys);
                (*(csharp2cuda_temp_37) = key_swap);
#line 194 "SequencePathModule.cs"
                int* index_swap = source_indexes;
#line 195 "SequencePathModule.cs"
#line 195 "SequencePathModule.cs"
                int** csharp2cuda_temp_38 = &(source_indexes);
                (*(csharp2cuda_temp_38) = destination_indexes);
#line 196 "SequencePathModule.cs"
#line 196 "SequencePathModule.cs"
                int** csharp2cuda_temp_39 = &(destination_indexes);
                (*(csharp2cuda_temp_39) = index_swap);
            }
#line 150 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &(bit);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 198 "SequencePathModule.cs"
    {
#line 198 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 199 "SequencePathModule.cs"
#line 199 "SequencePathModule.cs"
            int csharp2cuda_temp_42 = (source_indexes)[index];
#line 199 "SequencePathModule.cs"
            int* csharp2cuda_temp_43 = &((ranks)[csharp2cuda_temp_42]);
            (*(csharp2cuda_temp_43) = index);
#line 198 "SequencePathModule.cs"
            int* csharp2cuda_temp_40 = &(index);
#line 198 "SequencePathModule.cs"
            int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
            (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
        }
    }
#line 200 "SequencePathModule.cs"
    __syncthreads();
}

#line 354 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks)
#line 364 "SequencePathModule.cs"
{
#line 365 "SequencePathModule.cs"
    while (true)
    {
#line 365 "SequencePathModule.cs"
        int csharp2cuda_temp_0 = *(lower_count);
        if (!(((csharp2cuda_temp_0) > (target_lower_count))))
            break;
#line 366 "SequencePathModule.cs"
        {
#line 367 "SequencePathModule.cs"
            int item = (lower_heap)[0];
#line 368 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(lower_heap, lower_count, item, positions, kinds, ranks, true);
#line 376 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(upper_heap, upper_count, item, 1, positions, kinds, ranks, false);
        }
    }
#line 386 "SequencePathModule.cs"
    while (true)
    {
#line 386 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = *(lower_count);
        if (!(((csharp2cuda_temp_1) < (target_lower_count))))
            break;
#line 387 "SequencePathModule.cs"
        {
#line 388 "SequencePathModule.cs"
            int item = (upper_heap)[0];
#line 389 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(upper_heap, upper_count, item, positions, kinds, ranks, false);
#line 397 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(lower_heap, lower_count, item, 0, positions, kinds, ranks, true);
        }
    }
}

#line 535 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value)
#line 541 "SequencePathModule.cs"
{
#line 542 "SequencePathModule.cs"
#line 542 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 542 "SequencePathModule.cs"
    if (!(((count) <= (0))))
    {
#line 542 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((threshold) < (0.0f));
    }
    else
    {
#line 542 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 543 "SequencePathModule.cs"
        return false;
    }
#line 544 "SequencePathModule.cs"
    long long recurrent = ((long long)(0));
#line 545 "SequencePathModule.cs"
    long long total = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 546 "SequencePathModule.cs"
    {
#line 546 "SequencePathModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 547 "SequencePathModule.cs"
            {
#line 547 "SequencePathModule.cs"
                int right = 0;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 548 "SequencePathModule.cs"
#line 548 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[left];
#line 548 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[right];
                    if (((fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4))) <= (threshold)))
                    {
#line 549 "SequencePathModule.cs"
#line 549 "SequencePathModule.cs"
                        long long* csharp2cuda_temp_5 = &(recurrent);
                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                    }
#line 547 "SequencePathModule.cs"
                    int* csharp2cuda_temp_2 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                }
            }
#line 546 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 550 "SequencePathModule.cs"
#line 550 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
#line 550 "SequencePathModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(((float)(recurrent)), ((float)(total)));
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 551 "SequencePathModule.cs"
    return true;
}

#line 409 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum)
#line 417 "SequencePathModule.cs"
{
#line 418 "SequencePathModule.cs"
    int head = 0;
#line 419 "SequencePathModule.cs"
    int tail = 0;
#line 420 "SequencePathModule.cs"
    {
#line 420 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 421 "SequencePathModule.cs"
            {
#line 422 "SequencePathModule.cs"
                while (true)
                {
#line 422 "SequencePathModule.cs"
                    bool csharp2cuda_temp_1;
#line 422 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 422 "SequencePathModule.cs"
                        int csharp2cuda_temp_2 = (deque)[head];
#line 422 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) <= (csharp2cuda_i32_sub(index, width)));
                    }
                    else
                    {
#line 422 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 423 "SequencePathModule.cs"
#line 423 "SequencePathModule.cs"
                    int* csharp2cuda_temp_3 = &(head);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
#line 424 "SequencePathModule.cs"
                while (true)
                {
#line 424 "SequencePathModule.cs"
                    bool csharp2cuda_temp_4;
#line 424 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 424 "SequencePathModule.cs"
                        bool csharp2cuda_temp_5;
#line 424 "SequencePathModule.cs"
                        if (minimum)
                        {
#line 425 "SequencePathModule.cs"
                            int csharp2cuda_temp_6 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 425 "SequencePathModule.cs"
                            float csharp2cuda_temp_7 = (values)[csharp2cuda_temp_6];
#line 425 "SequencePathModule.cs"
                            float csharp2cuda_temp_8 = (values)[index];
#line 424 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_7) > (csharp2cuda_temp_8));
                        }
                        else
                        {
#line 426 "SequencePathModule.cs"
                            int csharp2cuda_temp_9 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 426 "SequencePathModule.cs"
                            float csharp2cuda_temp_10 = (values)[csharp2cuda_temp_9];
#line 426 "SequencePathModule.cs"
                            float csharp2cuda_temp_11 = (values)[index];
#line 424 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                        }
#line 424 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = csharp2cuda_temp_5;
                    }
                    else
                    {
#line 424 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = false;
                    }
                    if (!(csharp2cuda_temp_4))
                        break;
#line 427 "SequencePathModule.cs"
                    {
#line 428 "SequencePathModule.cs"
#line 428 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(tail);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                    }
                }
#line 430 "SequencePathModule.cs"
#line 430 "SequencePathModule.cs"
                int* csharp2cuda_temp_13 = &(tail);
#line 430 "SequencePathModule.cs"
                int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 430 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((deque)[csharp2cuda_temp_14]);
                (*(csharp2cuda_temp_15) = index);
#line 431 "SequencePathModule.cs"
                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 432 "SequencePathModule.cs"
#line 432 "SequencePathModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 432 "SequencePathModule.cs"
                    int csharp2cuda_temp_17 = (deque)[head];
#line 432 "SequencePathModule.cs"
                    float csharp2cuda_temp_18 = (values)[csharp2cuda_temp_17];
                    (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
                }
            }
#line 420 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 436 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result)
#line 442 "SequencePathModule.cs"
{
#line 443 "SequencePathModule.cs"
    float sum = 0.0f;
#line 444 "SequencePathModule.cs"
    {
#line 444 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 445 "SequencePathModule.cs"
#line 445 "SequencePathModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 445 "SequencePathModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 445 "SequencePathModule.cs"
            float csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 444 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 446 "SequencePathModule.cs"
#line 446 "SequencePathModule.cs"
    float* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 447 "SequencePathModule.cs"
    {
#line 447 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 448 "SequencePathModule.cs"
            {
#line 449 "SequencePathModule.cs"
#line 449 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 449 "SequencePathModule.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 449 "SequencePathModule.cs"
                float csharp2cuda_temp_8 = (values)[index];
#line 449 "SequencePathModule.cs"
                float csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, __fsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 450 "SequencePathModule.cs"
#line 450 "SequencePathModule.cs"
                float* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 447 "SequencePathModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
}

#line 75 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns)
#line 80 "SequencePathModule.cs"
{
#line 81 "SequencePathModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 82 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 82 "SequencePathModule.cs"
    if (((rows) >= (0)))
    {
#line 82 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((columns) >= (0));
    }
    else
    {
#line 82 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 82 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 82 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 82 "SequencePathModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 82 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 82 "SequencePathModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 83 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 84 "SequencePathModule.cs"
    {
#line 85 "SequencePathModule.cs"
#line 85 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 86 "SequencePathModule.cs"
#line 86 "SequencePathModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 87 "SequencePathModule.cs"
#line 87 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 87 "SequencePathModule.cs"
        int csharp2cuda_temp_5;
#line 87 "SequencePathModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 87 "SequencePathModule.cs"
            csharp2cuda_temp_5 = 2147483647;
        }
        else
        {
#line 87 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 88 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 89 "SequencePathModule.cs"
#line 89 "SequencePathModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 91 "SequencePathModule.cs"
    return fits;
}

#line 61 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
#line 63 "SequencePathModule.cs"
{
#line 64 "SequencePathModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 65 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 66 "SequencePathModule.cs"
    {
#line 67 "SequencePathModule.cs"
#line 67 "SequencePathModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 68 "SequencePathModule.cs"
#line 68 "SequencePathModule.cs"
        int* csharp2cuda_temp_1 = &((output)->count);
        (*(csharp2cuda_temp_1) = count);
#line 69 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 70 "SequencePathModule.cs"
#line 70 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &((output)->valid);
            (*(csharp2cuda_temp_2) = 0);
        }
    }
#line 72 "SequencePathModule.cs"
    return fits;
}

#line 555 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced)
#line 560 "SequencePathModule.cs"
{
#line 561 "SequencePathModule.cs"
    int changes = 0;
#line 562 "SequencePathModule.cs"
    int previous = 0;
#line 563 "SequencePathModule.cs"
    int csharp2cuda_temp_0;
#line 563 "SequencePathModule.cs"
    if (differenced)
    {
#line 563 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 563 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 0;
    }
#line 563 "SequencePathModule.cs"
    int start = csharp2cuda_temp_0;
#line 564 "SequencePathModule.cs"
    {
#line 564 "SequencePathModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 565 "SequencePathModule.cs"
            {
#line 566 "SequencePathModule.cs"
                float csharp2cuda_temp_2;
#line 566 "SequencePathModule.cs"
                if (differenced)
                {
#line 566 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 566 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 566 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = __fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 566 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
#line 566 "SequencePathModule.cs"
                float difference = csharp2cuda_temp_2;
#line 567 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 567 "SequencePathModule.cs"
                if (((difference) > (0.0f)))
                {
#line 567 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = 1;
                }
                else
                {
#line 567 "SequencePathModule.cs"
                    int csharp2cuda_temp_6;
#line 567 "SequencePathModule.cs"
                    if (((difference) < (0.0f)))
                    {
#line 567 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_i32_neg(1);
                    }
                    else
                    {
#line 567 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = 0;
                    }
#line 567 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = csharp2cuda_temp_6;
                }
#line 567 "SequencePathModule.cs"
                int current = csharp2cuda_temp_5;
#line 568 "SequencePathModule.cs"
                if (((current) == (0)))
                {
#line 569 "SequencePathModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 570 "SequencePathModule.cs"
#line 570 "SequencePathModule.cs"
                bool csharp2cuda_temp_7;
#line 570 "SequencePathModule.cs"
                if (((previous) != (0)))
                {
#line 570 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = ((current) != (previous));
                }
                else
                {
#line 570 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = false;
                }
                if (csharp2cuda_temp_7)
                {
#line 571 "SequencePathModule.cs"
#line 571 "SequencePathModule.cs"
                    int* csharp2cuda_temp_8 = &(changes);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
                }
#line 572 "SequencePathModule.cs"
#line 572 "SequencePathModule.cs"
                int* csharp2cuda_temp_9 = &(previous);
                (*(csharp2cuda_temp_9) = current);
            }
            csharp2cuda_for_continue_0:
#line 564 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 574 "SequencePathModule.cs"
    return ((float)(changes));
}

#line 513 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value)
#line 520 "SequencePathModule.cs"
{
#line 521 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 522 "SequencePathModule.cs"
        return false;
    }
#line 523 "SequencePathModule.cs"
    if ((!(((order) > (0.0f)))))
    {
#line 524 "SequencePathModule.cs"
        return false;
    }
#line 525 "SequencePathModule.cs"
    float total = 0.0f;
#line 526 "SequencePathModule.cs"
    {
#line 526 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 527 "SequencePathModule.cs"
            {
#line 528 "SequencePathModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 528 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 528 "SequencePathModule.cs"
                float change = fabsf(__fsub_rn(csharp2cuda_temp_1, csharp2cuda_temp_2));
#line 529 "SequencePathModule.cs"
#line 529 "SequencePathModule.cs"
                float* csharp2cuda_temp_3 = &(total);
#line 529 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 529 "SequencePathModule.cs"
                float csharp2cuda_temp_5;
#line 529 "SequencePathModule.cs"
                if (absolute)
                {
#line 529 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = change;
                }
                else
                {
#line 529 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = mathblocks_power(change, order);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
            }
#line 526 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 531 "SequencePathModule.cs"
#line 531 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
    (*(csharp2cuda_temp_6) = total);
#line 532 "SequencePathModule.cs"
    return isfinite(total);
}