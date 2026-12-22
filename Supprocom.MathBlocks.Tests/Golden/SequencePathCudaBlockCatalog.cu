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

#line 38 "SequencePathModule.cs"
struct MathBlockSequencePathRun
{
    int start;
    int length;
    double value;
};

#line 270 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 199 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum);

#line 293 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 235 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 211 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 185 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions);

#line 96 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 85 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(double value);

#line 436 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 45 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(double value, int* result);

#line 102 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const double* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output);

#line 336 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks);

#line 391 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const double* values,
    int count,
    int width,
    double* result,
    int* deque,
    bool minimum);

#line 418 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const double* values,
    int count,
    int width,
    double* result);

#line 66 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns);

#line 51 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count);

#line 270 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 280 "SequencePathModule.cs"
{
#line 281 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 281 "SequencePathModule.cs"
    int position = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 282 "SequencePathModule.cs"
#line 282 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((heap)[position]);
    (*(csharp2cuda_temp_1) = item);
#line 283 "SequencePathModule.cs"
#line 283 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((positions)[item]);
    (*(csharp2cuda_temp_2) = position);
#line 284 "SequencePathModule.cs"
#line 284 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((kinds)[item]);
    (*(csharp2cuda_temp_3) = kind);
#line 285 "SequencePathModule.cs"
    mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
}

#line 199 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum)
#line 205 "SequencePathModule.cs"
{
#line 206 "SequencePathModule.cs"
#line 206 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 206 "SequencePathModule.cs"
    if (maximum)
    {
#line 207 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = (ranks)[left];
#line 207 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = (ranks)[right];
#line 206 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
    }
    else
    {
#line 208 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (ranks)[left];
#line 208 "SequencePathModule.cs"
        int csharp2cuda_temp_4 = (ranks)[right];
#line 206 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_3) < (csharp2cuda_temp_4));
    }
    return csharp2cuda_temp_0;
}

#line 293 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 302 "SequencePathModule.cs"
{
#line 303 "SequencePathModule.cs"
    int position = (positions)[item];
#line 304 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 304 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_pre_decrement(*(csharp2cuda_temp_0));
#line 304 "SequencePathModule.cs"
    int replacement = (heap)[csharp2cuda_temp_1];
#line 305 "SequencePathModule.cs"
#line 305 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((kinds)[item]);
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_neg(1));
#line 306 "SequencePathModule.cs"
#line 306 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((positions)[item]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_neg(1));
#line 307 "SequencePathModule.cs"
#line 307 "SequencePathModule.cs"
    int csharp2cuda_temp_4 = *(count);
    if (((position) >= (csharp2cuda_temp_4)))
    {
#line 308 "SequencePathModule.cs"
        return;
    }
#line 309 "SequencePathModule.cs"
#line 309 "SequencePathModule.cs"
    int* csharp2cuda_temp_5 = &((heap)[position]);
    (*(csharp2cuda_temp_5) = replacement);
#line 310 "SequencePathModule.cs"
#line 310 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[replacement]);
    (*(csharp2cuda_temp_6) = position);
#line 311 "SequencePathModule.cs"
#line 311 "SequencePathModule.cs"
    bool csharp2cuda_temp_7;
#line 311 "SequencePathModule.cs"
    if (((position) > (0)))
    {
#line 312 "SequencePathModule.cs"
        int csharp2cuda_temp_8 = (heap)[position];
#line 313 "SequencePathModule.cs"
        int csharp2cuda_temp_9 = (heap)[csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1)];
#line 311 "SequencePathModule.cs"
        csharp2cuda_temp_7 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_8, csharp2cuda_temp_9, ranks, maximum);
    }
    else
    {
#line 311 "SequencePathModule.cs"
        csharp2cuda_temp_7 = false;
    }
    if (csharp2cuda_temp_7)
#line 316 "SequencePathModule.cs"
    {
#line 317 "SequencePathModule.cs"
        mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
    }
    else
#line 325 "SequencePathModule.cs"
    {
#line 326 "SequencePathModule.cs"
#line 328 "SequencePathModule.cs"
        int csharp2cuda_temp_10 = *(count);
        mathblocks_sequence_heap_sift_down(heap, csharp2cuda_temp_10, position, positions, ranks, maximum);
    }
}

#line 235 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 243 "SequencePathModule.cs"
{
#line 244 "SequencePathModule.cs"
    while (true)
    {
        if (!(true))
            break;
#line 245 "SequencePathModule.cs"
        {
#line 246 "SequencePathModule.cs"
            int left = csharp2cuda_i32_add(csharp2cuda_i32_mul(position, 2), 1);
#line 247 "SequencePathModule.cs"
            if (((left) >= (count)))
            {
#line 248 "SequencePathModule.cs"
                return;
            }
#line 249 "SequencePathModule.cs"
            int right = csharp2cuda_i32_add(left, 1);
#line 250 "SequencePathModule.cs"
            bool csharp2cuda_temp_0;
#line 250 "SequencePathModule.cs"
            if (((right) < (count)))
            {
#line 251 "SequencePathModule.cs"
                int csharp2cuda_temp_1 = (heap)[right];
#line 252 "SequencePathModule.cs"
                int csharp2cuda_temp_2 = (heap)[left];
#line 250 "SequencePathModule.cs"
                csharp2cuda_temp_0 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_1, csharp2cuda_temp_2, ranks, maximum);
            }
            else
            {
#line 250 "SequencePathModule.cs"
                csharp2cuda_temp_0 = false;
            }
#line 250 "SequencePathModule.cs"
            int csharp2cuda_temp_3;
#line 250 "SequencePathModule.cs"
            if (csharp2cuda_temp_0)
            {
#line 250 "SequencePathModule.cs"
                csharp2cuda_temp_3 = right;
            }
            else
            {
#line 250 "SequencePathModule.cs"
                csharp2cuda_temp_3 = left;
            }
#line 250 "SequencePathModule.cs"
            int selected = csharp2cuda_temp_3;
#line 257 "SequencePathModule.cs"
#line 258 "SequencePathModule.cs"
            int csharp2cuda_temp_4 = (heap)[selected];
#line 259 "SequencePathModule.cs"
            int csharp2cuda_temp_5 = (heap)[position];
#line 257 "SequencePathModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_4, csharp2cuda_temp_5, ranks, maximum);
            if ((!(csharp2cuda_temp_6)))
#line 262 "SequencePathModule.cs"
            {
#line 263 "SequencePathModule.cs"
                return;
            }
#line 265 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
#line 266 "SequencePathModule.cs"
#line 266 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &(position);
            (*(csharp2cuda_temp_7) = selected);
        }
    }
}

#line 211 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 218 "SequencePathModule.cs"
{
#line 219 "SequencePathModule.cs"
    while (true)
    {
        if (!(((position) > (0))))
            break;
#line 220 "SequencePathModule.cs"
        {
#line 221 "SequencePathModule.cs"
            int parent = csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1);
#line 222 "SequencePathModule.cs"
#line 223 "SequencePathModule.cs"
            int csharp2cuda_temp_0 = (heap)[position];
#line 224 "SequencePathModule.cs"
            int csharp2cuda_temp_1 = (heap)[parent];
#line 222 "SequencePathModule.cs"
            bool csharp2cuda_temp_2 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_0, csharp2cuda_temp_1, ranks, maximum);
            if ((!(csharp2cuda_temp_2)))
#line 227 "SequencePathModule.cs"
            {
#line 228 "SequencePathModule.cs"
                break;
            }
#line 230 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
#line 231 "SequencePathModule.cs"
#line 231 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &(position);
            (*(csharp2cuda_temp_3) = parent);
        }
    }
}

#line 185 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions)
#line 191 "SequencePathModule.cs"
{
#line 192 "SequencePathModule.cs"
    int value = (heap)[left];
#line 193 "SequencePathModule.cs"
#line 193 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((heap)[left]);
#line 193 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (heap)[right];
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 194 "SequencePathModule.cs"
#line 194 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((heap)[right]);
    (*(csharp2cuda_temp_2) = value);
#line 195 "SequencePathModule.cs"
#line 195 "SequencePathModule.cs"
    int csharp2cuda_temp_3 = (heap)[left];
#line 195 "SequencePathModule.cs"
    int* csharp2cuda_temp_4 = &((positions)[csharp2cuda_temp_3]);
    (*(csharp2cuda_temp_4) = left);
#line 196 "SequencePathModule.cs"
#line 196 "SequencePathModule.cs"
    int csharp2cuda_temp_5 = (heap)[right];
#line 196 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[csharp2cuda_temp_5]);
    (*(csharp2cuda_temp_6) = right);
}

#line 96 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value)
#line 98 "SequencePathModule.cs"
{
#line 99 "SequencePathModule.cs"
#line 99 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 99 "SequencePathModule.cs"
    if (((value) > (0)))
    {
#line 99 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 99 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 85 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(double value)
#line 87 "SequencePathModule.cs"
{
#line 88 "SequencePathModule.cs"
    unsigned long long bits = ((unsigned long long)(__double_as_longlong(value)));
#line 89 "SequencePathModule.cs"
    if (((value) == (0.0)))
    {
#line 90 "SequencePathModule.cs"
#line 90 "SequencePathModule.cs"
        unsigned long long* csharp2cuda_temp_0 = &(bits);
        (*(csharp2cuda_temp_0) = 0ull);
    }
#line 91 "SequencePathModule.cs"
#line 91 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_1;
#line 91 "SequencePathModule.cs"
    if (((((bits) & (9223372036854775808ull))) != (0ull)))
    {
#line 91 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (~(bits));
    }
    else
    {
#line 91 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((bits) ^ (9223372036854775808ull));
    }
    return csharp2cuda_temp_1;
}

#line 436 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 442 "SequencePathModule.cs"
{
#line 443 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 444 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 444 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 444 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 444 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 444 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 445 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 445 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 445 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 445 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 445 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 446 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 446 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 446 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 446 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 446 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 447 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 448 "SequencePathModule.cs"
    {
#line 449 "SequencePathModule.cs"
#line 449 "SequencePathModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 450 "SequencePathModule.cs"
#line 450 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 451 "SequencePathModule.cs"
#line 451 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 452 "SequencePathModule.cs"
#line 452 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 453 "SequencePathModule.cs"
#line 453 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 454 "SequencePathModule.cs"
#line 454 "SequencePathModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 454 "SequencePathModule.cs"
        bool csharp2cuda_temp_9;
#line 454 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 454 "SequencePathModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 454 "SequencePathModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 455 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 456 "SequencePathModule.cs"
#line 456 "SequencePathModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 456 "SequencePathModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 456 "SequencePathModule.cs"
            bool csharp2cuda_temp_12;
#line 456 "SequencePathModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 456 "SequencePathModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 456 "SequencePathModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 457 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 458 "SequencePathModule.cs"
#line 458 "SequencePathModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 458 "SequencePathModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 458 "SequencePathModule.cs"
            bool csharp2cuda_temp_15;
#line 458 "SequencePathModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 458 "SequencePathModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 458 "SequencePathModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 460 "SequencePathModule.cs"
    __syncthreads();
#line 461 "SequencePathModule.cs"
#line 461 "SequencePathModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 462 "SequencePathModule.cs"
        return;
    }
#line 464 "SequencePathModule.cs"
    double* csharp2cuda_temp_17;
#line 464 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 464 "SequencePathModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 464 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 464 "SequencePathModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 464 "SequencePathModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 465 "SequencePathModule.cs"
    double* csharp2cuda_temp_19;
#line 465 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 465 "SequencePathModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 465 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 465 "SequencePathModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 465 "SequencePathModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 466 "SequencePathModule.cs"
    int* csharp2cuda_temp_21;
#line 466 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 466 "SequencePathModule.cs"
        csharp2cuda_temp_21 = ((int*)(nullptr));
    }
    else
    {
#line 466 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_22 = (first)->data_pointer;
#line 466 "SequencePathModule.cs"
        csharp2cuda_temp_21 = ((int*)(csharp2cuda_temp_22));
    }
#line 466 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_21;
#line 467 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->data_pointer;
#line 467 "SequencePathModule.cs"
    double* result = ((double*)(csharp2cuda_temp_23));
#line 468 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->scratch_pointer;
#line 468 "SequencePathModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_24));
#line 470 "SequencePathModule.cs"
    switch (opcode)
    {
#line 472 "SequencePathModule.cs"
        case 0:
#line 473 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 474 "SequencePathModule.cs"
            {
#line 475 "SequencePathModule.cs"
                int csharp2cuda_temp_25 = (first)->count;
#line 475 "SequencePathModule.cs"
                int csharp2cuda_temp_26 = (second)->count;
#line 475 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26), 1);
#line 476 "SequencePathModule.cs"
#line 476 "SequencePathModule.cs"
                bool csharp2cuda_temp_27 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_27)))
                {
#line 477 "SequencePathModule.cs"
                    break;
                }
#line 478 "SequencePathModule.cs"
#line 478 "SequencePathModule.cs"
                int csharp2cuda_temp_28 = (first)->count;
#line 478 "SequencePathModule.cs"
                bool csharp2cuda_temp_29;
#line 478 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_28) <= (0))))
                {
#line 478 "SequencePathModule.cs"
                    int csharp2cuda_temp_30 = (second)->count;
#line 478 "SequencePathModule.cs"
                    csharp2cuda_temp_29 = ((csharp2cuda_temp_30) <= (0));
                }
                else
                {
#line 478 "SequencePathModule.cs"
                    csharp2cuda_temp_29 = true;
                }
                if (csharp2cuda_temp_29)
                {
#line 479 "SequencePathModule.cs"
#line 479 "SequencePathModule.cs"
                    int* csharp2cuda_temp_31 = &((output)->valid);
                    (*(csharp2cuda_temp_31) = 0);
                }
#line 480 "SequencePathModule.cs"
                {
#line 480 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 480 "SequencePathModule.cs"
                        bool csharp2cuda_temp_33 = (output)->valid;
#line 480 "SequencePathModule.cs"
                        bool csharp2cuda_temp_34;
#line 480 "SequencePathModule.cs"
                        if (csharp2cuda_temp_33)
                        {
#line 480 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = ((index) < (count));
                        }
                        else
                        {
#line 480 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = false;
                        }
                        if (!(csharp2cuda_temp_34))
                            break;
#line 481 "SequencePathModule.cs"
#line 481 "SequencePathModule.cs"
                        double* csharp2cuda_temp_35 = &((result)[index]);
                        (*(csharp2cuda_temp_35) = 0.0);
#line 480 "SequencePathModule.cs"
                        int* csharp2cuda_temp_32 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                    }
                }
#line 482 "SequencePathModule.cs"
                {
#line 482 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 482 "SequencePathModule.cs"
                        bool csharp2cuda_temp_37 = (output)->valid;
#line 482 "SequencePathModule.cs"
                        bool csharp2cuda_temp_38;
#line 482 "SequencePathModule.cs"
                        if (csharp2cuda_temp_37)
                        {
#line 482 "SequencePathModule.cs"
                            int csharp2cuda_temp_39 = (first)->count;
#line 482 "SequencePathModule.cs"
                            csharp2cuda_temp_38 = ((left) < (csharp2cuda_temp_39));
                        }
                        else
                        {
#line 482 "SequencePathModule.cs"
                            csharp2cuda_temp_38 = false;
                        }
                        if (!(csharp2cuda_temp_38))
                            break;
#line 483 "SequencePathModule.cs"
                        {
#line 484 "SequencePathModule.cs"
                            {
#line 484 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 484 "SequencePathModule.cs"
                                    int csharp2cuda_temp_41 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_41))))
                                        break;
#line 485 "SequencePathModule.cs"
                                    {
#line 486 "SequencePathModule.cs"
#line 486 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_42 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 486 "SequencePathModule.cs"
                                        double csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 486 "SequencePathModule.cs"
                                        double csharp2cuda_temp_44 = (a)[left];
#line 486 "SequencePathModule.cs"
                                        double csharp2cuda_temp_45 = (b)[right];
                                        (*(csharp2cuda_temp_42) = __dadd_rn(csharp2cuda_temp_43, __dmul_rn(csharp2cuda_temp_44, csharp2cuda_temp_45)));
#line 487 "SequencePathModule.cs"
#line 487 "SequencePathModule.cs"
                                        double csharp2cuda_temp_46 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_46))))
                                        {
#line 488 "SequencePathModule.cs"
#line 488 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_47 = &((output)->valid);
                                            (*(csharp2cuda_temp_47) = 0);
                                        }
                                    }
#line 484 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_40 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_40));
                                }
                            }
                        }
#line 482 "SequencePathModule.cs"
                        int* csharp2cuda_temp_36 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
                    }
                }
            }
#line 492 "SequencePathModule.cs"
            break;
#line 493 "SequencePathModule.cs"
        case 1:
#line 494 "SequencePathModule.cs"
            {
#line 495 "SequencePathModule.cs"
                int lag = 0;
#line 496 "SequencePathModule.cs"
#line 496 "SequencePathModule.cs"
                double csharp2cuda_temp_48 = (second)->scalar_value;
#line 496 "SequencePathModule.cs"
                int* csharp2cuda_temp_49 = &(lag);
#line 496 "SequencePathModule.cs"
                bool csharp2cuda_temp_50 = mathblocks_sequence_positive_integer(csharp2cuda_temp_48, csharp2cuda_temp_49);
#line 496 "SequencePathModule.cs"
                bool csharp2cuda_temp_51;
#line 496 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_50))))
                {
#line 496 "SequencePathModule.cs"
                    int csharp2cuda_temp_52 = (first)->count;
#line 496 "SequencePathModule.cs"
                    csharp2cuda_temp_51 = ((lag) >= (csharp2cuda_temp_52));
                }
                else
                {
#line 496 "SequencePathModule.cs"
                    csharp2cuda_temp_51 = true;
                }
                if (csharp2cuda_temp_51)
#line 497 "SequencePathModule.cs"
                {
#line 498 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 498 "SequencePathModule.cs"
#line 498 "SequencePathModule.cs"
                        int* csharp2cuda_temp_53 = &((output)->valid);
                        (*(csharp2cuda_temp_53) = 0);
                    }
#line 499 "SequencePathModule.cs"
                    break;
                }
#line 501 "SequencePathModule.cs"
#line 501 "SequencePathModule.cs"
                int csharp2cuda_temp_54 = (first)->count;
#line 501 "SequencePathModule.cs"
                bool csharp2cuda_temp_55 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_54, lag));
                if ((!(csharp2cuda_temp_55)))
                {
#line 502 "SequencePathModule.cs"
                    break;
                }
#line 503 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 503 "SequencePathModule.cs"
#line 503 "SequencePathModule.cs"
                    double* csharp2cuda_temp_56 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_56) = ((double)(lag)));
                }
#line 504 "SequencePathModule.cs"
                __syncthreads();
#line 505 "SequencePathModule.cs"
                {
#line 505 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 505 "SequencePathModule.cs"
                        bool csharp2cuda_temp_59 = (output)->valid;
#line 505 "SequencePathModule.cs"
                        bool csharp2cuda_temp_60;
#line 505 "SequencePathModule.cs"
                        if (csharp2cuda_temp_59)
                        {
#line 505 "SequencePathModule.cs"
                            int csharp2cuda_temp_61 = (output)->count;
#line 505 "SequencePathModule.cs"
                            csharp2cuda_temp_60 = ((index) < (csharp2cuda_temp_61));
                        }
                        else
                        {
#line 505 "SequencePathModule.cs"
                            csharp2cuda_temp_60 = false;
                        }
                        if (!(csharp2cuda_temp_60))
                            break;
#line 506 "SequencePathModule.cs"
#line 506 "SequencePathModule.cs"
                        double* csharp2cuda_temp_62 = &((result)[index]);
#line 506 "SequencePathModule.cs"
                        double csharp2cuda_temp_63 = (a)[csharp2cuda_i32_add(index, lag)];
#line 506 "SequencePathModule.cs"
                        double csharp2cuda_temp_64 = (a)[index];
                        (*(csharp2cuda_temp_62) = __dsub_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
#line 505 "SequencePathModule.cs"
                        int* csharp2cuda_temp_57 = &(index);
#line 505 "SequencePathModule.cs"
                        int csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
                        (*(csharp2cuda_temp_57) = csharp2cuda_i32_add(csharp2cuda_temp_58, blockDim.x));
                    }
                }
#line 507 "SequencePathModule.cs"
                break;
            }
#line 509 "SequencePathModule.cs"
        case 2:
#line 510 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 511 "SequencePathModule.cs"
            {
#line 512 "SequencePathModule.cs"
                double alpha = (second)->scalar_value;
#line 513 "SequencePathModule.cs"
#line 513 "SequencePathModule.cs"
                int csharp2cuda_temp_65 = (first)->count;
#line 513 "SequencePathModule.cs"
                bool csharp2cuda_temp_66 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_65);
                if ((!(csharp2cuda_temp_66)))
                {
#line 514 "SequencePathModule.cs"
                    break;
                }
#line 515 "SequencePathModule.cs"
#line 515 "SequencePathModule.cs"
                int csharp2cuda_temp_67 = (first)->count;
#line 515 "SequencePathModule.cs"
                bool csharp2cuda_temp_68;
#line 515 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_67) <= (0))))
                {
#line 515 "SequencePathModule.cs"
                    bool csharp2cuda_temp_69;
#line 515 "SequencePathModule.cs"
                    if (((alpha) > (0.0)))
                    {
#line 515 "SequencePathModule.cs"
                        csharp2cuda_temp_69 = ((alpha) <= (1.0));
                    }
                    else
                    {
#line 515 "SequencePathModule.cs"
                        csharp2cuda_temp_69 = false;
                    }
#line 515 "SequencePathModule.cs"
                    csharp2cuda_temp_68 = (!(csharp2cuda_temp_69));
                }
                else
                {
#line 515 "SequencePathModule.cs"
                    csharp2cuda_temp_68 = true;
                }
                if (csharp2cuda_temp_68)
                {
#line 516 "SequencePathModule.cs"
#line 516 "SequencePathModule.cs"
                    int* csharp2cuda_temp_70 = &((output)->valid);
                    (*(csharp2cuda_temp_70) = 0);
                }
#line 517 "SequencePathModule.cs"
                if ((output)->valid)
#line 518 "SequencePathModule.cs"
                {
#line 519 "SequencePathModule.cs"
#line 519 "SequencePathModule.cs"
                    double* csharp2cuda_temp_71 = &((result)[0]);
#line 519 "SequencePathModule.cs"
                    double csharp2cuda_temp_72 = (a)[0];
                    (*(csharp2cuda_temp_71) = csharp2cuda_temp_72);
#line 520 "SequencePathModule.cs"
                    {
#line 520 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 520 "SequencePathModule.cs"
                            int csharp2cuda_temp_74 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_74))))
                                break;
#line 521 "SequencePathModule.cs"
                            {
#line 522 "SequencePathModule.cs"
#line 522 "SequencePathModule.cs"
                                double* csharp2cuda_temp_75 = &((result)[index]);
#line 522 "SequencePathModule.cs"
                                double csharp2cuda_temp_76 = (a)[index];
#line 522 "SequencePathModule.cs"
                                double csharp2cuda_temp_77 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_75) = __dadd_rn(__dmul_rn(alpha, csharp2cuda_temp_76), __dmul_rn(__dsub_rn(1.0, alpha), csharp2cuda_temp_77)));
#line 523 "SequencePathModule.cs"
#line 523 "SequencePathModule.cs"
                                double csharp2cuda_temp_78 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_78))))
                                {
#line 524 "SequencePathModule.cs"
#line 524 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_79 = &((output)->valid);
                                    (*(csharp2cuda_temp_79) = 0);
                                }
                            }
#line 520 "SequencePathModule.cs"
                            int* csharp2cuda_temp_73 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_73));
                        }
                    }
                }
            }
#line 528 "SequencePathModule.cs"
            break;
#line 529 "SequencePathModule.cs"
        case 3:
        case 6:
#line 531 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 532 "SequencePathModule.cs"
            {
#line 533 "SequencePathModule.cs"
                int width = 0;
#line 534 "SequencePathModule.cs"
#line 534 "SequencePathModule.cs"
                double csharp2cuda_temp_80 = (second)->scalar_value;
#line 534 "SequencePathModule.cs"
                int* csharp2cuda_temp_81 = &(width);
#line 534 "SequencePathModule.cs"
                bool csharp2cuda_temp_82 = mathblocks_sequence_positive_integer(csharp2cuda_temp_80, csharp2cuda_temp_81);
#line 534 "SequencePathModule.cs"
                bool csharp2cuda_temp_83;
#line 534 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_82))))
                {
#line 535 "SequencePathModule.cs"
                    int csharp2cuda_temp_84 = (first)->count;
#line 534 "SequencePathModule.cs"
                    csharp2cuda_temp_83 = ((width) > (csharp2cuda_temp_84));
                }
                else
                {
#line 534 "SequencePathModule.cs"
                    csharp2cuda_temp_83 = true;
                }
#line 534 "SequencePathModule.cs"
                bool csharp2cuda_temp_85;
#line 534 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_83))
                {
#line 534 "SequencePathModule.cs"
                    csharp2cuda_temp_85 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 534 "SequencePathModule.cs"
                    csharp2cuda_temp_85 = true;
                }
                if (csharp2cuda_temp_85)
#line 536 "SequencePathModule.cs"
                {
#line 537 "SequencePathModule.cs"
#line 537 "SequencePathModule.cs"
                    int* csharp2cuda_temp_86 = &((output)->valid);
                    (*(csharp2cuda_temp_86) = 0);
                }
                else
#line 540 "SequencePathModule.cs"
                {
#line 541 "SequencePathModule.cs"
#line 541 "SequencePathModule.cs"
                    int csharp2cuda_temp_87 = (first)->count;
#line 541 "SequencePathModule.cs"
                    bool csharp2cuda_temp_88 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_87, width), 1));
                    if ((!(csharp2cuda_temp_88)))
                    {
#line 542 "SequencePathModule.cs"
                        break;
                    }
#line 543 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 544 "SequencePathModule.cs"
                    int head = 0;
#line 545 "SequencePathModule.cs"
                    int tail = 0;
#line 546 "SequencePathModule.cs"
                    {
#line 546 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 546 "SequencePathModule.cs"
                            int csharp2cuda_temp_90 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_90))))
                                break;
#line 547 "SequencePathModule.cs"
                            {
#line 548 "SequencePathModule.cs"
                                while (true)
                                {
#line 548 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_91;
#line 548 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 548 "SequencePathModule.cs"
                                        int csharp2cuda_temp_92 = (deque)[head];
#line 548 "SequencePathModule.cs"
                                        csharp2cuda_temp_91 = ((csharp2cuda_temp_92) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 548 "SequencePathModule.cs"
                                        csharp2cuda_temp_91 = false;
                                    }
                                    if (!(csharp2cuda_temp_91))
                                        break;
#line 549 "SequencePathModule.cs"
#line 549 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_93 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_93));
                                }
#line 550 "SequencePathModule.cs"
                                while (true)
                                {
#line 550 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_94;
#line 550 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 550 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_95;
#line 550 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 551 "SequencePathModule.cs"
                                            int csharp2cuda_temp_96 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 551 "SequencePathModule.cs"
                                            double csharp2cuda_temp_97 = (a)[csharp2cuda_temp_96];
#line 551 "SequencePathModule.cs"
                                            double csharp2cuda_temp_98 = (a)[index];
#line 550 "SequencePathModule.cs"
                                            csharp2cuda_temp_95 = ((csharp2cuda_temp_97) >= (csharp2cuda_temp_98));
                                        }
                                        else
                                        {
#line 552 "SequencePathModule.cs"
                                            int csharp2cuda_temp_99 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 552 "SequencePathModule.cs"
                                            double csharp2cuda_temp_100 = (a)[csharp2cuda_temp_99];
#line 552 "SequencePathModule.cs"
                                            double csharp2cuda_temp_101 = (a)[index];
#line 550 "SequencePathModule.cs"
                                            csharp2cuda_temp_95 = ((csharp2cuda_temp_100) <= (csharp2cuda_temp_101));
                                        }
#line 550 "SequencePathModule.cs"
                                        csharp2cuda_temp_94 = csharp2cuda_temp_95;
                                    }
                                    else
                                    {
#line 550 "SequencePathModule.cs"
                                        csharp2cuda_temp_94 = false;
                                    }
                                    if (!(csharp2cuda_temp_94))
                                        break;
#line 553 "SequencePathModule.cs"
                                    {
#line 554 "SequencePathModule.cs"
#line 554 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_102 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_102));
                                    }
                                }
#line 556 "SequencePathModule.cs"
#line 556 "SequencePathModule.cs"
                                int* csharp2cuda_temp_103 = &(tail);
#line 556 "SequencePathModule.cs"
                                int csharp2cuda_temp_104 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_103));
#line 556 "SequencePathModule.cs"
                                int* csharp2cuda_temp_105 = &((deque)[csharp2cuda_temp_104]);
                                (*(csharp2cuda_temp_105) = index);
#line 557 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 558 "SequencePathModule.cs"
#line 558 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_106 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 558 "SequencePathModule.cs"
                                    int csharp2cuda_temp_107 = (deque)[head];
#line 558 "SequencePathModule.cs"
                                    double csharp2cuda_temp_108 = (a)[csharp2cuda_temp_107];
                                    (*(csharp2cuda_temp_106) = csharp2cuda_temp_108);
                                }
                            }
#line 546 "SequencePathModule.cs"
                            int* csharp2cuda_temp_89 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_89));
                        }
                    }
                }
            }
#line 562 "SequencePathModule.cs"
            break;
#line 563 "SequencePathModule.cs"
        case 4:
        case 9:
#line 565 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 566 "SequencePathModule.cs"
            {
#line 567 "SequencePathModule.cs"
                int width = 0;
#line 568 "SequencePathModule.cs"
#line 568 "SequencePathModule.cs"
                double csharp2cuda_temp_109 = (second)->scalar_value;
#line 568 "SequencePathModule.cs"
                int* csharp2cuda_temp_110 = &(width);
#line 568 "SequencePathModule.cs"
                bool csharp2cuda_temp_111 = mathblocks_sequence_positive_integer(csharp2cuda_temp_109, csharp2cuda_temp_110);
#line 568 "SequencePathModule.cs"
                bool csharp2cuda_temp_112;
#line 568 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_111))))
                {
#line 568 "SequencePathModule.cs"
                    int csharp2cuda_temp_113 = (first)->count;
#line 568 "SequencePathModule.cs"
                    csharp2cuda_temp_112 = ((width) > (csharp2cuda_temp_113));
                }
                else
                {
#line 568 "SequencePathModule.cs"
                    csharp2cuda_temp_112 = true;
                }
                if (csharp2cuda_temp_112)
#line 569 "SequencePathModule.cs"
                {
#line 570 "SequencePathModule.cs"
#line 570 "SequencePathModule.cs"
                    int* csharp2cuda_temp_114 = &((output)->valid);
                    (*(csharp2cuda_temp_114) = 0);
                }
                else
#line 573 "SequencePathModule.cs"
                {
#line 574 "SequencePathModule.cs"
#line 574 "SequencePathModule.cs"
                    int csharp2cuda_temp_115 = (first)->count;
#line 574 "SequencePathModule.cs"
                    bool csharp2cuda_temp_116 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_115, width), 1));
                    if ((!(csharp2cuda_temp_116)))
                    {
#line 575 "SequencePathModule.cs"
                        break;
                    }
#line 576 "SequencePathModule.cs"
#line 576 "SequencePathModule.cs"
                    int csharp2cuda_temp_117 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_117, width, result);
#line 577 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 578 "SequencePathModule.cs"
                    {
#line 579 "SequencePathModule.cs"
                        double scale = __ddiv_rn(1.0, ((double)(width)));
#line 580 "SequencePathModule.cs"
                        {
#line 580 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 580 "SequencePathModule.cs"
                                int csharp2cuda_temp_119 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_119))))
                                    break;
#line 581 "SequencePathModule.cs"
#line 581 "SequencePathModule.cs"
                                double* csharp2cuda_temp_120 = &((result)[index]);
#line 581 "SequencePathModule.cs"
                                double csharp2cuda_temp_121 = *(csharp2cuda_temp_120);
                                (*(csharp2cuda_temp_120) = __dmul_rn(csharp2cuda_temp_121, scale));
#line 580 "SequencePathModule.cs"
                                int* csharp2cuda_temp_118 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
                            }
                        }
                    }
                }
            }
#line 585 "SequencePathModule.cs"
            break;
#line 586 "SequencePathModule.cs"
        case 5:
        case 7:
#line 588 "SequencePathModule.cs"
            {
#line 589 "SequencePathModule.cs"
                int width = 0;
#line 590 "SequencePathModule.cs"
                double csharp2cuda_temp_122;
#line 590 "SequencePathModule.cs"
                if (((opcode) == (5)))
                {
#line 590 "SequencePathModule.cs"
                    csharp2cuda_temp_122 = 0.5;
                }
                else
                {
#line 590 "SequencePathModule.cs"
                    csharp2cuda_temp_122 = (third)->scalar_value;
                }
#line 590 "SequencePathModule.cs"
                double probability = csharp2cuda_temp_122;
#line 591 "SequencePathModule.cs"
#line 591 "SequencePathModule.cs"
                double csharp2cuda_temp_123 = (second)->scalar_value;
#line 591 "SequencePathModule.cs"
                int* csharp2cuda_temp_124 = &(width);
#line 591 "SequencePathModule.cs"
                bool csharp2cuda_temp_125 = mathblocks_sequence_positive_integer(csharp2cuda_temp_123, csharp2cuda_temp_124);
#line 591 "SequencePathModule.cs"
                bool csharp2cuda_temp_126;
#line 591 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_125))))
                {
#line 592 "SequencePathModule.cs"
                    int csharp2cuda_temp_127 = (first)->count;
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_126 = ((width) > (csharp2cuda_temp_127));
                }
                else
                {
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_126 = true;
                }
#line 591 "SequencePathModule.cs"
                bool csharp2cuda_temp_128;
#line 591 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_126))
                {
#line 592 "SequencePathModule.cs"
                    bool csharp2cuda_temp_129;
#line 592 "SequencePathModule.cs"
                    if (((probability) >= (0.0)))
                    {
#line 592 "SequencePathModule.cs"
                        csharp2cuda_temp_129 = ((probability) <= (1.0));
                    }
                    else
                    {
#line 592 "SequencePathModule.cs"
                        csharp2cuda_temp_129 = false;
                    }
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_128 = (!(csharp2cuda_temp_129));
                }
                else
                {
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_128 = true;
                }
#line 591 "SequencePathModule.cs"
                bool csharp2cuda_temp_130;
#line 591 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_128))
                {
#line 593 "SequencePathModule.cs"
                    bool csharp2cuda_temp_131;
#line 593 "SequencePathModule.cs"
                    if (((width) > (1)))
                    {
#line 593 "SequencePathModule.cs"
                        csharp2cuda_temp_131 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 593 "SequencePathModule.cs"
                        csharp2cuda_temp_131 = false;
                    }
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_130 = csharp2cuda_temp_131;
                }
                else
                {
#line 591 "SequencePathModule.cs"
                    csharp2cuda_temp_130 = true;
                }
                if (csharp2cuda_temp_130)
#line 594 "SequencePathModule.cs"
                {
#line 595 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 595 "SequencePathModule.cs"
#line 595 "SequencePathModule.cs"
                        int* csharp2cuda_temp_132 = &((output)->valid);
                        (*(csharp2cuda_temp_132) = 0);
                    }
#line 596 "SequencePathModule.cs"
                    break;
                }
#line 598 "SequencePathModule.cs"
#line 598 "SequencePathModule.cs"
                int csharp2cuda_temp_133 = (first)->count;
#line 598 "SequencePathModule.cs"
                bool csharp2cuda_temp_134 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_133, width), 1));
                if ((!(csharp2cuda_temp_134)))
                {
#line 599 "SequencePathModule.cs"
                    break;
                }
#line 600 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 601 "SequencePathModule.cs"
                {
#line 603 "SequencePathModule.cs"
#line 603 "SequencePathModule.cs"
                    double* csharp2cuda_temp_135 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_135) = probability);
#line 604 "SequencePathModule.cs"
#line 604 "SequencePathModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_136) = width);
                }
#line 606 "SequencePathModule.cs"
                __syncthreads();
#line 607 "SequencePathModule.cs"
                if (((width) == (1)))
#line 608 "SequencePathModule.cs"
                {
#line 609 "SequencePathModule.cs"
                    {
#line 609 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 609 "SequencePathModule.cs"
                            int csharp2cuda_temp_139 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_139))))
                                break;
#line 610 "SequencePathModule.cs"
#line 610 "SequencePathModule.cs"
                            double* csharp2cuda_temp_140 = &((result)[index]);
#line 610 "SequencePathModule.cs"
                            double csharp2cuda_temp_141 = (a)[index];
                            (*(csharp2cuda_temp_140) = csharp2cuda_temp_141);
#line 609 "SequencePathModule.cs"
                            int* csharp2cuda_temp_137 = &(index);
#line 609 "SequencePathModule.cs"
                            int csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
                            (*(csharp2cuda_temp_137) = csharp2cuda_i32_add(csharp2cuda_temp_138, blockDim.x));
                        }
                    }
#line 611 "SequencePathModule.cs"
                    __syncthreads();
#line 612 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 613 "SequencePathModule.cs"
                    {
#line 614 "SequencePathModule.cs"
#line 614 "SequencePathModule.cs"
                        double* csharp2cuda_temp_142 = &((output)->scalar_value);
#line 614 "SequencePathModule.cs"
                        int csharp2cuda_temp_143 = (first)->count;
                        (*(csharp2cuda_temp_142) = ((double)(csharp2cuda_temp_143)));
#line 615 "SequencePathModule.cs"
#line 615 "SequencePathModule.cs"
                        int* csharp2cuda_temp_144 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_144) = 0);
                    }
#line 617 "SequencePathModule.cs"
                    break;
                }
#line 619 "SequencePathModule.cs"
#line 619 "SequencePathModule.cs"
                bool csharp2cuda_temp_145;
#line 619 "SequencePathModule.cs"
                if (!(((probability) == (0.0))))
                {
#line 619 "SequencePathModule.cs"
                    csharp2cuda_temp_145 = ((probability) == (1.0));
                }
                else
                {
#line 619 "SequencePathModule.cs"
                    csharp2cuda_temp_145 = true;
                }
                if (csharp2cuda_temp_145)
#line 620 "SequencePathModule.cs"
                {
#line 621 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 622 "SequencePathModule.cs"
                    {
#line 623 "SequencePathModule.cs"
#line 625 "SequencePathModule.cs"
                        int csharp2cuda_temp_146 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_146, width, result, ((int*)(scratch)), ((probability) == (0.0)));
#line 630 "SequencePathModule.cs"
#line 630 "SequencePathModule.cs"
                        double* csharp2cuda_temp_147 = &((output)->scalar_value);
#line 631 "SequencePathModule.cs"
                        int csharp2cuda_temp_148 = (first)->count;
#line 631 "SequencePathModule.cs"
                        int csharp2cuda_temp_149 = (output)->count;
                        (*(csharp2cuda_temp_147) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_148)), ((long long)(3))), ((long long)(csharp2cuda_temp_149))))));
#line 632 "SequencePathModule.cs"
#line 632 "SequencePathModule.cs"
                        int* csharp2cuda_temp_150 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_150) = 0);
                    }
#line 634 "SequencePathModule.cs"
                    __syncthreads();
#line 635 "SequencePathModule.cs"
                    break;
                }
#line 638 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 639 "SequencePathModule.cs"
#line 641 "SequencePathModule.cs"
                int csharp2cuda_temp_151 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_151, order_scratch, output);
#line 644 "SequencePathModule.cs"
#line 644 "SequencePathModule.cs"
                bool csharp2cuda_temp_152 = (output)->valid;
                if ((!(csharp2cuda_temp_152)))
                {
#line 645 "SequencePathModule.cs"
                    break;
                }
#line 646 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 647 "SequencePathModule.cs"
                int csharp2cuda_temp_153 = (first)->count;
#line 647 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_153);
#line 648 "SequencePathModule.cs"
                int csharp2cuda_temp_154 = (first)->count;
#line 648 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_154)));
#line 649 "SequencePathModule.cs"
                int csharp2cuda_temp_155 = (first)->count;
#line 649 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_155);
#line 650 "SequencePathModule.cs"
                int csharp2cuda_temp_156 = (first)->count;
#line 650 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_156);
#line 651 "SequencePathModule.cs"
                int csharp2cuda_temp_157 = (first)->count;
#line 651 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_157);
#line 652 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 653 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 654 "SequencePathModule.cs"
                int csharp2cuda_temp_158 = (first)->count;
#line 654 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_158);
#line 655 "SequencePathModule.cs"
                double quantile_position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(width, 1))));
#line 656 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floor(quantile_position));
#line 657 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceil(quantile_position));
#line 658 "SequencePathModule.cs"
                double weight = __dsub_rn(quantile_position, ((double)(lower_index)));
#line 660 "SequencePathModule.cs"
#line 660 "SequencePathModule.cs"
                int csharp2cuda_temp_159 = (output)->count;
                if (((csharp2cuda_temp_159) == (1)))
#line 661 "SequencePathModule.cs"
                {
#line 662 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 663 "SequencePathModule.cs"
                    {
#line 664 "SequencePathModule.cs"
                        int csharp2cuda_temp_160 = (first_indexes)[lower_index];
#line 664 "SequencePathModule.cs"
                        double lower_value = (a)[csharp2cuda_temp_160];
#line 665 "SequencePathModule.cs"
                        int csharp2cuda_temp_161 = (first_indexes)[upper_index];
#line 665 "SequencePathModule.cs"
                        double upper_value = (a)[csharp2cuda_temp_161];
#line 666 "SequencePathModule.cs"
#line 666 "SequencePathModule.cs"
                        double* csharp2cuda_temp_162 = &((result)[0]);
                        (*(csharp2cuda_temp_162) = __dadd_rn(__dmul_rn(lower_value, __dsub_rn(1.0, weight)), __dmul_rn(upper_value, weight)));
#line 667 "SequencePathModule.cs"
#line 667 "SequencePathModule.cs"
                        int* csharp2cuda_temp_163 = &((output)->valid);
#line 667 "SequencePathModule.cs"
                        double csharp2cuda_temp_164 = (result)[0];
                        (*(csharp2cuda_temp_163) = isfinite(csharp2cuda_temp_164));
#line 668 "SequencePathModule.cs"
#line 668 "SequencePathModule.cs"
                        double* csharp2cuda_temp_165 = &((output)->scalar_value);
#line 668 "SequencePathModule.cs"
                        int csharp2cuda_temp_166 = (first)->count;
                        (*(csharp2cuda_temp_165) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_166)), ((long long)(64))), ((long long)(2))))));
#line 669 "SequencePathModule.cs"
#line 669 "SequencePathModule.cs"
                        int* csharp2cuda_temp_167 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_167) = 64);
                    }
#line 671 "SequencePathModule.cs"
                    __syncthreads();
#line 672 "SequencePathModule.cs"
                    break;
                }
#line 675 "SequencePathModule.cs"
                {
#line 675 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 675 "SequencePathModule.cs"
                        int csharp2cuda_temp_170 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_170))))
                            break;
#line 676 "SequencePathModule.cs"
                        {
#line 677 "SequencePathModule.cs"
#line 677 "SequencePathModule.cs"
                            int* csharp2cuda_temp_171 = &((positions)[index]);
                            (*(csharp2cuda_temp_171) = csharp2cuda_i32_neg(1));
#line 678 "SequencePathModule.cs"
#line 678 "SequencePathModule.cs"
                            int* csharp2cuda_temp_172 = &((kinds)[index]);
                            (*(csharp2cuda_temp_172) = csharp2cuda_i32_neg(1));
                        }
#line 675 "SequencePathModule.cs"
                        int* csharp2cuda_temp_168 = &(index);
#line 675 "SequencePathModule.cs"
                        int csharp2cuda_temp_169 = *(csharp2cuda_temp_168);
                        (*(csharp2cuda_temp_168) = csharp2cuda_i32_add(csharp2cuda_temp_169, blockDim.x));
                    }
                }
#line 680 "SequencePathModule.cs"
                __syncthreads();
#line 681 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 682 "SequencePathModule.cs"
                {
#line 683 "SequencePathModule.cs"
                    int lower_count = 0;
#line 684 "SequencePathModule.cs"
                    int upper_count = 0;
#line 685 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 686 "SequencePathModule.cs"
                    {
#line 686 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 687 "SequencePathModule.cs"
                            {
#line 688 "SequencePathModule.cs"
#line 688 "SequencePathModule.cs"
                                bool csharp2cuda_temp_174;
#line 688 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 688 "SequencePathModule.cs"
                                    csharp2cuda_temp_174 = ((upper_count) == (0));
                                }
                                else
                                {
#line 688 "SequencePathModule.cs"
                                    csharp2cuda_temp_174 = false;
                                }
                                if (csharp2cuda_temp_174)
#line 689 "SequencePathModule.cs"
                                {
#line 690 "SequencePathModule.cs"
#line 692 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_175 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_175, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 700 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 701 "SequencePathModule.cs"
                                    {
#line 702 "SequencePathModule.cs"
#line 704 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_176 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_176, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 712 "SequencePathModule.cs"
#line 712 "SequencePathModule.cs"
                                        int csharp2cuda_temp_177 = (ranks)[index];
#line 712 "SequencePathModule.cs"
                                        int csharp2cuda_temp_178 = (lower_heap)[0];
#line 712 "SequencePathModule.cs"
                                        int csharp2cuda_temp_179 = (ranks)[csharp2cuda_temp_178];
                                        if (((csharp2cuda_temp_177) <= (csharp2cuda_temp_179)))
#line 713 "SequencePathModule.cs"
                                        {
#line 714 "SequencePathModule.cs"
#line 716 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_180 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_180, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 725 "SequencePathModule.cs"
                                        {
#line 726 "SequencePathModule.cs"
#line 728 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_181 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_181, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 736 "SequencePathModule.cs"
                                int csharp2cuda_temp_182;
#line 736 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 736 "SequencePathModule.cs"
                                    csharp2cuda_temp_182 = target_lower_count;
                                }
                                else
                                {
#line 736 "SequencePathModule.cs"
                                    csharp2cuda_temp_182 = csharp2cuda_i32_add(index, 1);
                                }
#line 736 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_182;
#line 739 "SequencePathModule.cs"
#line 741 "SequencePathModule.cs"
                                int* csharp2cuda_temp_183 = &(lower_count);
#line 743 "SequencePathModule.cs"
                                int* csharp2cuda_temp_184 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_183, upper_heap, csharp2cuda_temp_184, active_target, positions, kinds, ranks);
                            }
#line 686 "SequencePathModule.cs"
                            int* csharp2cuda_temp_173 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_173));
                        }
                    }
#line 749 "SequencePathModule.cs"
                    {
#line 749 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 749 "SequencePathModule.cs"
                            int csharp2cuda_temp_186 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_186))))
                                break;
#line 750 "SequencePathModule.cs"
                            {
#line 751 "SequencePathModule.cs"
                                int csharp2cuda_temp_187 = (lower_heap)[0];
#line 751 "SequencePathModule.cs"
                                double lower_value = (a)[csharp2cuda_temp_187];
#line 752 "SequencePathModule.cs"
                                double csharp2cuda_temp_188;
#line 752 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 752 "SequencePathModule.cs"
                                    csharp2cuda_temp_188 = lower_value;
                                }
                                else
                                {
#line 754 "SequencePathModule.cs"
                                    int csharp2cuda_temp_189 = (upper_heap)[0];
#line 752 "SequencePathModule.cs"
                                    csharp2cuda_temp_188 = (a)[csharp2cuda_temp_189];
                                }
#line 752 "SequencePathModule.cs"
                                double upper_value = csharp2cuda_temp_188;
#line 755 "SequencePathModule.cs"
#line 755 "SequencePathModule.cs"
                                double* csharp2cuda_temp_190 = &((result)[start]);
                                (*(csharp2cuda_temp_190) = __dadd_rn(__dmul_rn(lower_value, __dsub_rn(1.0, weight)), __dmul_rn(upper_value, weight)));
#line 756 "SequencePathModule.cs"
#line 756 "SequencePathModule.cs"
                                double csharp2cuda_temp_191 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_191))))
#line 757 "SequencePathModule.cs"
                                {
#line 758 "SequencePathModule.cs"
#line 758 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_192 = &((output)->valid);
                                    (*(csharp2cuda_temp_192) = 0);
#line 759 "SequencePathModule.cs"
                                    break;
                                }
#line 761 "SequencePathModule.cs"
#line 761 "SequencePathModule.cs"
                                int csharp2cuda_temp_193 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_193)))
                                {
#line 762 "SequencePathModule.cs"
                                    break;
                                }
#line 763 "SequencePathModule.cs"
                                int outgoing = start;
#line 764 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 765 "SequencePathModule.cs"
#line 765 "SequencePathModule.cs"
                                int csharp2cuda_temp_194 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_194) == (0)))
#line 766 "SequencePathModule.cs"
                                {
#line 767 "SequencePathModule.cs"
#line 769 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_195 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_195, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 777 "SequencePathModule.cs"
                                {
#line 778 "SequencePathModule.cs"
#line 780 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_196 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_196, outgoing, positions, kinds, ranks, false);
                                }
#line 787 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 788 "SequencePathModule.cs"
                                {
#line 789 "SequencePathModule.cs"
#line 791 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_197 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_197, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 799 "SequencePathModule.cs"
#line 799 "SequencePathModule.cs"
                                    int csharp2cuda_temp_198 = (ranks)[incoming];
#line 799 "SequencePathModule.cs"
                                    int csharp2cuda_temp_199 = (lower_heap)[0];
#line 799 "SequencePathModule.cs"
                                    int csharp2cuda_temp_200 = (ranks)[csharp2cuda_temp_199];
                                    if (((csharp2cuda_temp_198) <= (csharp2cuda_temp_200)))
#line 800 "SequencePathModule.cs"
                                    {
#line 801 "SequencePathModule.cs"
#line 803 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_201 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_201, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 812 "SequencePathModule.cs"
                                    {
#line 813 "SequencePathModule.cs"
#line 815 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_202 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_202, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 823 "SequencePathModule.cs"
#line 825 "SequencePathModule.cs"
                                int* csharp2cuda_temp_203 = &(lower_count);
#line 827 "SequencePathModule.cs"
                                int* csharp2cuda_temp_204 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_203, upper_heap, csharp2cuda_temp_204, target_lower_count, positions, kinds, ranks);
                            }
#line 749 "SequencePathModule.cs"
                            int* csharp2cuda_temp_185 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_185));
                        }
                    }
#line 833 "SequencePathModule.cs"
                    int heap_height = 1;
#line 834 "SequencePathModule.cs"
                    {
#line 834 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 835 "SequencePathModule.cs"
#line 835 "SequencePathModule.cs"
                            int* csharp2cuda_temp_206 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_206));
#line 834 "SequencePathModule.cs"
                            int* csharp2cuda_temp_205 = &(value);
                            (*(csharp2cuda_temp_205) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 837 "SequencePathModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 836 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_207, width))))), ((long long)(heap_height)));
#line 838 "SequencePathModule.cs"
                    int csharp2cuda_temp_208 = (output)->count;
#line 838 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_208)), ((long long)(2)));
#line 839 "SequencePathModule.cs"
#line 839 "SequencePathModule.cs"
                    double* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 840 "SequencePathModule.cs"
                    int csharp2cuda_temp_210 = (first)->count;
                    (*(csharp2cuda_temp_209) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_210)), ((long long)(64))), heap_bound), selection_bound))));
#line 841 "SequencePathModule.cs"
#line 841 "SequencePathModule.cs"
                    int* csharp2cuda_temp_211 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_211) = 64);
                }
#line 843 "SequencePathModule.cs"
                __syncthreads();
#line 844 "SequencePathModule.cs"
                break;
            }
#line 846 "SequencePathModule.cs"
        case 8:
        case 10:
#line 848 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 849 "SequencePathModule.cs"
            {
#line 850 "SequencePathModule.cs"
                int width = 0;
#line 851 "SequencePathModule.cs"
#line 851 "SequencePathModule.cs"
                double csharp2cuda_temp_212 = (second)->scalar_value;
#line 851 "SequencePathModule.cs"
                int* csharp2cuda_temp_213 = &(width);
#line 851 "SequencePathModule.cs"
                bool csharp2cuda_temp_214 = mathblocks_sequence_positive_integer(csharp2cuda_temp_212, csharp2cuda_temp_213);
#line 851 "SequencePathModule.cs"
                bool csharp2cuda_temp_215;
#line 851 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_214))))
                {
#line 851 "SequencePathModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 851 "SequencePathModule.cs"
                    csharp2cuda_temp_215 = ((width) > (csharp2cuda_temp_216));
                }
                else
                {
#line 851 "SequencePathModule.cs"
                    csharp2cuda_temp_215 = true;
                }
                if (csharp2cuda_temp_215)
#line 852 "SequencePathModule.cs"
                {
#line 853 "SequencePathModule.cs"
#line 853 "SequencePathModule.cs"
                    int* csharp2cuda_temp_217 = &((output)->valid);
                    (*(csharp2cuda_temp_217) = 0);
                }
                else
#line 856 "SequencePathModule.cs"
                {
#line 857 "SequencePathModule.cs"
#line 857 "SequencePathModule.cs"
                    int csharp2cuda_temp_218 = (first)->count;
#line 857 "SequencePathModule.cs"
                    bool csharp2cuda_temp_219 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_218, width), 1));
                    if ((!(csharp2cuda_temp_219)))
                    {
#line 858 "SequencePathModule.cs"
                        break;
                    }
#line 859 "SequencePathModule.cs"
                    {
#line 859 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 859 "SequencePathModule.cs"
                            int csharp2cuda_temp_221 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_221))))
                                break;
#line 860 "SequencePathModule.cs"
                            {
#line 861 "SequencePathModule.cs"
                                double mean = 0.0;
#line 862 "SequencePathModule.cs"
                                {
#line 862 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 863 "SequencePathModule.cs"
#line 863 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_223 = &(mean);
#line 863 "SequencePathModule.cs"
                                        double csharp2cuda_temp_224 = *(csharp2cuda_temp_223);
#line 863 "SequencePathModule.cs"
                                        double csharp2cuda_temp_225 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_223) = __dadd_rn(csharp2cuda_temp_224, csharp2cuda_temp_225));
#line 862 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_222 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_222));
                                    }
                                }
#line 864 "SequencePathModule.cs"
#line 864 "SequencePathModule.cs"
                                double* csharp2cuda_temp_226 = &(mean);
#line 864 "SequencePathModule.cs"
                                double csharp2cuda_temp_227 = *(csharp2cuda_temp_226);
                                (*(csharp2cuda_temp_226) = __ddiv_rn(csharp2cuda_temp_227, ((double)(width))));
#line 865 "SequencePathModule.cs"
                                double sum_squares = 0.0;
#line 866 "SequencePathModule.cs"
                                {
#line 866 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 867 "SequencePathModule.cs"
                                        {
#line 868 "SequencePathModule.cs"
                                            double csharp2cuda_temp_229 = (a)[csharp2cuda_i32_add(start, index)];
#line 868 "SequencePathModule.cs"
                                            double difference = __dsub_rn(csharp2cuda_temp_229, mean);
#line 869 "SequencePathModule.cs"
#line 869 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_230 = &(sum_squares);
#line 869 "SequencePathModule.cs"
                                            double csharp2cuda_temp_231 = *(csharp2cuda_temp_230);
                                            (*(csharp2cuda_temp_230) = __dadd_rn(csharp2cuda_temp_231, __dmul_rn(difference, difference)));
                                        }
#line 866 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_228 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
                                    }
                                }
#line 871 "SequencePathModule.cs"
                                double csharp2cuda_temp_232 = __ddiv_rn(sum_squares, ((double)(width)));
#line 871 "SequencePathModule.cs"
                                double deviation = mathblocks_square_root(csharp2cuda_temp_232);
#line 872 "SequencePathModule.cs"
#line 872 "SequencePathModule.cs"
                                double* csharp2cuda_temp_233 = &((result)[start]);
#line 872 "SequencePathModule.cs"
                                double csharp2cuda_temp_234;
#line 872 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 872 "SequencePathModule.cs"
                                    csharp2cuda_temp_234 = deviation;
                                }
                                else
                                {
#line 872 "SequencePathModule.cs"
                                    csharp2cuda_temp_234 = __dmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_233) = csharp2cuda_temp_234);
#line 873 "SequencePathModule.cs"
#line 873 "SequencePathModule.cs"
                                double csharp2cuda_temp_235 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_235))))
                                {
#line 874 "SequencePathModule.cs"
#line 874 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_236 = &((output)->valid);
                                    (*(csharp2cuda_temp_236) = 0);
                                }
                            }
#line 859 "SequencePathModule.cs"
                            int* csharp2cuda_temp_220 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_220));
                        }
                    }
                }
            }
#line 878 "SequencePathModule.cs"
            break;
#line 879 "SequencePathModule.cs"
        case 11:
#line 880 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 881 "SequencePathModule.cs"
            {
#line 882 "SequencePathModule.cs"
#line 882 "SequencePathModule.cs"
                int csharp2cuda_temp_237 = (first)->count;
#line 882 "SequencePathModule.cs"
                bool csharp2cuda_temp_238 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_237);
                if ((!(csharp2cuda_temp_238)))
                {
#line 883 "SequencePathModule.cs"
                    break;
                }
#line 884 "SequencePathModule.cs"
#line 884 "SequencePathModule.cs"
                int csharp2cuda_temp_239 = (first)->count;
#line 884 "SequencePathModule.cs"
                bool csharp2cuda_temp_240;
#line 884 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_239)))))
                {
#line 884 "SequencePathModule.cs"
                    csharp2cuda_temp_240 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 884 "SequencePathModule.cs"
                    csharp2cuda_temp_240 = true;
                }
                if (csharp2cuda_temp_240)
#line 885 "SequencePathModule.cs"
                {
#line 886 "SequencePathModule.cs"
#line 886 "SequencePathModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->valid);
                    (*(csharp2cuda_temp_241) = 0);
                }
                else
#line 889 "SequencePathModule.cs"
                {
#line 890 "SequencePathModule.cs"
                    {
#line 890 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 890 "SequencePathModule.cs"
                            int csharp2cuda_temp_243 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_243))))
                                break;
#line 891 "SequencePathModule.cs"
#line 891 "SequencePathModule.cs"
                            double* csharp2cuda_temp_244 = &((result)[index]);
#line 891 "SequencePathModule.cs"
                            double csharp2cuda_temp_245 = (a)[index];
                            (*(csharp2cuda_temp_244) = csharp2cuda_temp_245);
#line 890 "SequencePathModule.cs"
                            int* csharp2cuda_temp_242 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_242));
                        }
                    }
#line 892 "SequencePathModule.cs"
                    int length = (first)->count;
#line 893 "SequencePathModule.cs"
                    double scale = __ddiv_rn(1.0, mathblocks_square_root(2.0));
#line 894 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 895 "SequencePathModule.cs"
                        {
#line 896 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 897 "SequencePathModule.cs"
                            {
#line 897 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 898 "SequencePathModule.cs"
                                    {
#line 899 "SequencePathModule.cs"
#line 899 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_247 = &((scratch)[index]);
#line 899 "SequencePathModule.cs"
                                        double csharp2cuda_temp_248 = (result)[csharp2cuda_i32_mul(2, index)];
#line 899 "SequencePathModule.cs"
                                        double csharp2cuda_temp_249 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_247) = __dmul_rn(__dadd_rn(csharp2cuda_temp_248, csharp2cuda_temp_249), scale));
#line 900 "SequencePathModule.cs"
#line 900 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_250 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 900 "SequencePathModule.cs"
                                        double csharp2cuda_temp_251 = (result)[csharp2cuda_i32_mul(2, index)];
#line 900 "SequencePathModule.cs"
                                        double csharp2cuda_temp_252 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_250) = __dmul_rn(__dsub_rn(csharp2cuda_temp_251, csharp2cuda_temp_252), scale));
                                    }
#line 897 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_246 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_246));
                                }
                            }
#line 902 "SequencePathModule.cs"
                            {
#line 902 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 903 "SequencePathModule.cs"
#line 903 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_254 = &((result)[index]);
#line 903 "SequencePathModule.cs"
                                    double csharp2cuda_temp_255 = (scratch)[index];
                                    (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
#line 902 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_253 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_253));
                                }
                            }
#line 904 "SequencePathModule.cs"
#line 904 "SequencePathModule.cs"
                            int* csharp2cuda_temp_256 = &(length);
                            (*(csharp2cuda_temp_256) = half);
                        }
                    }
                }
            }
#line 908 "SequencePathModule.cs"
            break;
#line 909 "SequencePathModule.cs"
        case 12:
#line 910 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 911 "SequencePathModule.cs"
            {
#line 912 "SequencePathModule.cs"
#line 912 "SequencePathModule.cs"
                int csharp2cuda_temp_257 = (first)->count;
#line 912 "SequencePathModule.cs"
                bool csharp2cuda_temp_258 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_257);
                if ((!(csharp2cuda_temp_258)))
                {
#line 913 "SequencePathModule.cs"
                    break;
                }
#line 914 "SequencePathModule.cs"
#line 914 "SequencePathModule.cs"
                int csharp2cuda_temp_259 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_259))))
#line 915 "SequencePathModule.cs"
                {
#line 916 "SequencePathModule.cs"
#line 916 "SequencePathModule.cs"
                    int* csharp2cuda_temp_260 = &((output)->valid);
                    (*(csharp2cuda_temp_260) = 0);
                }
                else
#line 919 "SequencePathModule.cs"
                {
#line 920 "SequencePathModule.cs"
                    {
#line 920 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 920 "SequencePathModule.cs"
                            int csharp2cuda_temp_262 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_262))))
                                break;
#line 921 "SequencePathModule.cs"
#line 921 "SequencePathModule.cs"
                            double* csharp2cuda_temp_263 = &((result)[index]);
#line 921 "SequencePathModule.cs"
                            double csharp2cuda_temp_264 = (a)[index];
                            (*(csharp2cuda_temp_263) = csharp2cuda_temp_264);
#line 920 "SequencePathModule.cs"
                            int* csharp2cuda_temp_261 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_261));
                        }
                    }
#line 922 "SequencePathModule.cs"
                    {
#line 922 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 922 "SequencePathModule.cs"
                            int csharp2cuda_temp_267 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_267))))
                                break;
#line 923 "SequencePathModule.cs"
                            {
#line 924 "SequencePathModule.cs"
                                {
#line 924 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 924 "SequencePathModule.cs"
                                        int csharp2cuda_temp_270 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_270))))
                                            break;
#line 925 "SequencePathModule.cs"
                                        {
#line 926 "SequencePathModule.cs"
                                            {
#line 926 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 927 "SequencePathModule.cs"
                                                    {
#line 928 "SequencePathModule.cs"
                                                        double left = (result)[csharp2cuda_i32_add(start, offset)];
#line 929 "SequencePathModule.cs"
                                                        double right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 930 "SequencePathModule.cs"
#line 930 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_272 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_272) = __dadd_rn(left, right));
#line 931 "SequencePathModule.cs"
#line 931 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_273 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_273) = __dsub_rn(left, right));
                                                    }
#line 926 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_271 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_271));
                                                }
                                            }
                                        }
#line 924 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_268 = &(start);
#line 924 "SequencePathModule.cs"
                                        int csharp2cuda_temp_269 = *(csharp2cuda_temp_268);
                                        (*(csharp2cuda_temp_268) = csharp2cuda_i32_add(csharp2cuda_temp_269, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 922 "SequencePathModule.cs"
                            int* csharp2cuda_temp_265 = &(width);
#line 922 "SequencePathModule.cs"
                            int csharp2cuda_temp_266 = *(csharp2cuda_temp_265);
                            (*(csharp2cuda_temp_265) = csharp2cuda_i32_mul(csharp2cuda_temp_266, 2));
                        }
                    }
#line 935 "SequencePathModule.cs"
                    int csharp2cuda_temp_274 = (first)->count;
#line 935 "SequencePathModule.cs"
                    double scale = __ddiv_rn(1.0, mathblocks_square_root(((double)(csharp2cuda_temp_274))));
#line 936 "SequencePathModule.cs"
                    {
#line 936 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 936 "SequencePathModule.cs"
                            int csharp2cuda_temp_276 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_276))))
                                break;
#line 937 "SequencePathModule.cs"
#line 937 "SequencePathModule.cs"
                            double* csharp2cuda_temp_277 = &((result)[index]);
#line 937 "SequencePathModule.cs"
                            double csharp2cuda_temp_278 = *(csharp2cuda_temp_277);
                            (*(csharp2cuda_temp_277) = __dmul_rn(csharp2cuda_temp_278, scale));
#line 936 "SequencePathModule.cs"
                            int* csharp2cuda_temp_275 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                        }
                    }
                }
            }
#line 940 "SequencePathModule.cs"
            break;
#line 941 "SequencePathModule.cs"
        case 13:
#line 942 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 943 "SequencePathModule.cs"
            {
#line 944 "SequencePathModule.cs"
#line 944 "SequencePathModule.cs"
                int csharp2cuda_temp_279 = (first)->count;
#line 944 "SequencePathModule.cs"
                bool csharp2cuda_temp_280 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_279);
                if ((!(csharp2cuda_temp_280)))
                {
#line 945 "SequencePathModule.cs"
                    break;
                }
#line 946 "SequencePathModule.cs"
                double sum = 0.0;
#line 947 "SequencePathModule.cs"
                {
#line 947 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 947 "SequencePathModule.cs"
                        int csharp2cuda_temp_282 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_282))))
                            break;
#line 948 "SequencePathModule.cs"
                        {
#line 949 "SequencePathModule.cs"
#line 949 "SequencePathModule.cs"
                            double* csharp2cuda_temp_283 = &(sum);
#line 949 "SequencePathModule.cs"
                            double csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
#line 949 "SequencePathModule.cs"
                            double csharp2cuda_temp_285 = (a)[index];
#line 949 "SequencePathModule.cs"
                            double csharp2cuda_temp_286 = (second)->scalar_value;
                            (*(csharp2cuda_temp_283) = __dadd_rn(csharp2cuda_temp_284, __dsub_rn(csharp2cuda_temp_285, csharp2cuda_temp_286)));
#line 950 "SequencePathModule.cs"
#line 950 "SequencePathModule.cs"
                            double* csharp2cuda_temp_287 = &((result)[index]);
                            (*(csharp2cuda_temp_287) = sum);
#line 951 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 952 "SequencePathModule.cs"
#line 952 "SequencePathModule.cs"
                                int* csharp2cuda_temp_288 = &((output)->valid);
                                (*(csharp2cuda_temp_288) = 0);
                            }
                        }
#line 947 "SequencePathModule.cs"
                        int* csharp2cuda_temp_281 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_281));
                    }
                }
            }
#line 955 "SequencePathModule.cs"
            break;
#line 956 "SequencePathModule.cs"
        case 14:
#line 957 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 958 "SequencePathModule.cs"
            {
#line 959 "SequencePathModule.cs"
#line 959 "SequencePathModule.cs"
                int csharp2cuda_temp_289 = (first)->count;
#line 959 "SequencePathModule.cs"
                bool csharp2cuda_temp_290;
#line 959 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_289) <= (0))))
                {
#line 959 "SequencePathModule.cs"
                    int csharp2cuda_temp_291 = (second)->count;
#line 959 "SequencePathModule.cs"
                    csharp2cuda_temp_290 = ((csharp2cuda_temp_291) <= (0));
                }
                else
                {
#line 959 "SequencePathModule.cs"
                    csharp2cuda_temp_290 = true;
                }
#line 959 "SequencePathModule.cs"
                bool csharp2cuda_temp_292;
#line 959 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_290))
                {
#line 959 "SequencePathModule.cs"
                    csharp2cuda_temp_292 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 959 "SequencePathModule.cs"
                    csharp2cuda_temp_292 = true;
                }
                if (csharp2cuda_temp_292)
#line 960 "SequencePathModule.cs"
                {
#line 961 "SequencePathModule.cs"
#line 961 "SequencePathModule.cs"
                    int* csharp2cuda_temp_293 = &((output)->valid);
                    (*(csharp2cuda_temp_293) = 0);
                }
                else
#line 964 "SequencePathModule.cs"
                {
#line 965 "SequencePathModule.cs"
                    int csharp2cuda_temp_294 = (second)->count;
#line 965 "SequencePathModule.cs"
                    int width = csharp2cuda_i32_add(csharp2cuda_temp_294, 1);
#line 966 "SequencePathModule.cs"
                    double* previous = scratch;
#line 967 "SequencePathModule.cs"
                    double* current = csharp2cuda_pointer_add(scratch, width);
#line 968 "SequencePathModule.cs"
                    {
#line 968 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 969 "SequencePathModule.cs"
#line 969 "SequencePathModule.cs"
                            double* csharp2cuda_temp_296 = &((previous)[index]);
                            (*(csharp2cuda_temp_296) = mathblocks_positive_infinity());
#line 968 "SequencePathModule.cs"
                            int* csharp2cuda_temp_295 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_295));
                        }
                    }
#line 970 "SequencePathModule.cs"
#line 970 "SequencePathModule.cs"
                    double* csharp2cuda_temp_297 = &((previous)[0]);
                    (*(csharp2cuda_temp_297) = 0.0);
#line 971 "SequencePathModule.cs"
                    {
#line 971 "SequencePathModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 971 "SequencePathModule.cs"
                            int csharp2cuda_temp_299 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_299))))
                                break;
#line 972 "SequencePathModule.cs"
                            {
#line 973 "SequencePathModule.cs"
#line 973 "SequencePathModule.cs"
                                double* csharp2cuda_temp_300 = &((current)[0]);
                                (*(csharp2cuda_temp_300) = mathblocks_positive_infinity());
#line 974 "SequencePathModule.cs"
                                {
#line 974 "SequencePathModule.cs"
                                    int right = 0;
                                    while (true)
                                    {
#line 974 "SequencePathModule.cs"
                                        int csharp2cuda_temp_302 = (second)->count;
                                        if (!(((right) < (csharp2cuda_temp_302))))
                                            break;
#line 975 "SequencePathModule.cs"
                                        {
#line 976 "SequencePathModule.cs"
                                            double csharp2cuda_temp_303 = (previous)[csharp2cuda_i32_add(right, 1)];
#line 976 "SequencePathModule.cs"
                                            double csharp2cuda_temp_304 = (current)[right];
#line 976 "SequencePathModule.cs"
                                            double csharp2cuda_temp_305;
#line 976 "SequencePathModule.cs"
                                            if (((csharp2cuda_temp_303) < (csharp2cuda_temp_304)))
                                            {
#line 976 "SequencePathModule.cs"
                                                csharp2cuda_temp_305 = (previous)[csharp2cuda_i32_add(right, 1)];
                                            }
                                            else
                                            {
#line 976 "SequencePathModule.cs"
                                                csharp2cuda_temp_305 = (current)[right];
                                            }
#line 976 "SequencePathModule.cs"
                                            double minimum = csharp2cuda_temp_305;
#line 979 "SequencePathModule.cs"
#line 979 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_306 = &(minimum);
#line 979 "SequencePathModule.cs"
                                            double csharp2cuda_temp_307 = (previous)[right];
#line 979 "SequencePathModule.cs"
                                            double csharp2cuda_temp_308;
#line 979 "SequencePathModule.cs"
                                            if (((minimum) < (csharp2cuda_temp_307)))
                                            {
#line 979 "SequencePathModule.cs"
                                                csharp2cuda_temp_308 = minimum;
                                            }
                                            else
                                            {
#line 979 "SequencePathModule.cs"
                                                csharp2cuda_temp_308 = (previous)[right];
                                            }
                                            (*(csharp2cuda_temp_306) = csharp2cuda_temp_308);
#line 980 "SequencePathModule.cs"
#line 980 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_309 = &((current)[csharp2cuda_i32_add(right, 1)]);
#line 980 "SequencePathModule.cs"
                                            double csharp2cuda_temp_310 = (a)[left];
#line 980 "SequencePathModule.cs"
                                            double csharp2cuda_temp_311 = (b)[right];
                                            (*(csharp2cuda_temp_309) = __dadd_rn(fabs(__dsub_rn(csharp2cuda_temp_310, csharp2cuda_temp_311)), minimum));
                                        }
#line 974 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_301 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_301));
                                    }
                                }
#line 982 "SequencePathModule.cs"
                                double* swap = previous;
#line 983 "SequencePathModule.cs"
#line 983 "SequencePathModule.cs"
                                double** csharp2cuda_temp_312 = &(previous);
                                (*(csharp2cuda_temp_312) = current);
#line 984 "SequencePathModule.cs"
#line 984 "SequencePathModule.cs"
                                double** csharp2cuda_temp_313 = &(current);
                                (*(csharp2cuda_temp_313) = swap);
                            }
#line 971 "SequencePathModule.cs"
                            int* csharp2cuda_temp_298 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_298));
                        }
                    }
#line 986 "SequencePathModule.cs"
#line 986 "SequencePathModule.cs"
                    double* csharp2cuda_temp_314 = &((output)->scalar_value);
#line 986 "SequencePathModule.cs"
                    int csharp2cuda_temp_315 = (second)->count;
#line 986 "SequencePathModule.cs"
                    double csharp2cuda_temp_316 = (previous)[csharp2cuda_temp_315];
                    (*(csharp2cuda_temp_314) = csharp2cuda_temp_316);
#line 987 "SequencePathModule.cs"
#line 987 "SequencePathModule.cs"
                    double csharp2cuda_temp_317 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_317))))
                    {
#line 988 "SequencePathModule.cs"
#line 988 "SequencePathModule.cs"
                        int* csharp2cuda_temp_318 = &((output)->valid);
                        (*(csharp2cuda_temp_318) = 0);
                    }
                }
            }
#line 991 "SequencePathModule.cs"
            break;
#line 992 "SequencePathModule.cs"
        case 15:
#line 993 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 994 "SequencePathModule.cs"
            {
#line 995 "SequencePathModule.cs"
                int result_index = -1;
#line 996 "SequencePathModule.cs"
                double threshold = (second)->scalar_value;
#line 997 "SequencePathModule.cs"
                int csharp2cuda_temp_319 = (third)->boolean_value;
#line 997 "SequencePathModule.cs"
                bool at_or_above = ((csharp2cuda_temp_319) != (0));
#line 998 "SequencePathModule.cs"
                {
#line 998 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 998 "SequencePathModule.cs"
                        int csharp2cuda_temp_321 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_321))))
                            break;
#line 999 "SequencePathModule.cs"
                        {
#line 1000 "SequencePathModule.cs"
#line 1000 "SequencePathModule.cs"
                            bool csharp2cuda_temp_322;
#line 1000 "SequencePathModule.cs"
                            if (at_or_above)
                            {
#line 1000 "SequencePathModule.cs"
                                double csharp2cuda_temp_323 = (a)[index];
#line 1000 "SequencePathModule.cs"
                                csharp2cuda_temp_322 = ((csharp2cuda_temp_323) >= (threshold));
                            }
                            else
                            {
#line 1000 "SequencePathModule.cs"
                                double csharp2cuda_temp_324 = (a)[index];
#line 1000 "SequencePathModule.cs"
                                csharp2cuda_temp_322 = ((csharp2cuda_temp_324) <= (threshold));
                            }
                            if (csharp2cuda_temp_322)
#line 1001 "SequencePathModule.cs"
                            {
#line 1002 "SequencePathModule.cs"
#line 1002 "SequencePathModule.cs"
                                int* csharp2cuda_temp_325 = &(result_index);
                                (*(csharp2cuda_temp_325) = index);
#line 1003 "SequencePathModule.cs"
                                break;
                            }
                        }
#line 998 "SequencePathModule.cs"
                        int* csharp2cuda_temp_320 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_320));
                    }
                }
#line 1006 "SequencePathModule.cs"
#line 1006 "SequencePathModule.cs"
                double* csharp2cuda_temp_326 = &((output)->scalar_value);
                (*(csharp2cuda_temp_326) = ((double)(result_index)));
            }
#line 1008 "SequencePathModule.cs"
            break;
#line 1009 "SequencePathModule.cs"
        case 16:
#line 1010 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1011 "SequencePathModule.cs"
            {
#line 1012 "SequencePathModule.cs"
                double lower = (second)->scalar_value;
#line 1013 "SequencePathModule.cs"
                double upper = (third)->scalar_value;
#line 1014 "SequencePathModule.cs"
#line 1014 "SequencePathModule.cs"
                int csharp2cuda_temp_327 = (first)->count;
#line 1014 "SequencePathModule.cs"
                bool csharp2cuda_temp_328 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_327);
                if ((!(csharp2cuda_temp_328)))
                {
#line 1015 "SequencePathModule.cs"
                    break;
                }
#line 1016 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1017 "SequencePathModule.cs"
                {
#line 1018 "SequencePathModule.cs"
#line 1018 "SequencePathModule.cs"
                    int* csharp2cuda_temp_329 = &((output)->valid);
                    (*(csharp2cuda_temp_329) = 0);
                }
                else
#line 1021 "SequencePathModule.cs"
                {
#line 1022 "SequencePathModule.cs"
                    double state = 0.0;
#line 1023 "SequencePathModule.cs"
                    {
#line 1023 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1023 "SequencePathModule.cs"
                            int csharp2cuda_temp_331 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_331))))
                                break;
#line 1024 "SequencePathModule.cs"
                            {
#line 1025 "SequencePathModule.cs"
#line 1025 "SequencePathModule.cs"
                                double csharp2cuda_temp_332 = (a)[index];
                                if (((csharp2cuda_temp_332) >= (upper)))
                                {
#line 1026 "SequencePathModule.cs"
#line 1026 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_333 = &(state);
                                    (*(csharp2cuda_temp_333) = 1.0);
                                }
                                else
                                {
#line 1027 "SequencePathModule.cs"
#line 1027 "SequencePathModule.cs"
                                    double csharp2cuda_temp_334 = (a)[index];
                                    if (((csharp2cuda_temp_334) <= (lower)))
                                    {
#line 1028 "SequencePathModule.cs"
#line 1028 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_335 = &(state);
                                        (*(csharp2cuda_temp_335) = (-(1.0)));
                                    }
                                }
#line 1029 "SequencePathModule.cs"
#line 1029 "SequencePathModule.cs"
                                double* csharp2cuda_temp_336 = &((result)[index]);
                                (*(csharp2cuda_temp_336) = state);
                            }
#line 1023 "SequencePathModule.cs"
                            int* csharp2cuda_temp_330 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                        }
                    }
                }
            }
#line 1033 "SequencePathModule.cs"
            break;
#line 1034 "SequencePathModule.cs"
        case 17:
#line 1035 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1036 "SequencePathModule.cs"
            {
#line 1037 "SequencePathModule.cs"
                int csharp2cuda_temp_337 = (first)->count;
#line 1037 "SequencePathModule.cs"
                int csharp2cuda_temp_338;
#line 1037 "SequencePathModule.cs"
                if (((csharp2cuda_temp_337) == (0)))
                {
#line 1037 "SequencePathModule.cs"
                    csharp2cuda_temp_338 = 0;
                }
                else
                {
#line 1037 "SequencePathModule.cs"
                    int csharp2cuda_temp_339 = (first)->count;
#line 1037 "SequencePathModule.cs"
                    csharp2cuda_temp_338 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_339), 1);
                }
#line 1037 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_338;
#line 1038 "SequencePathModule.cs"
#line 1038 "SequencePathModule.cs"
                bool csharp2cuda_temp_340 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_340)))
                {
#line 1039 "SequencePathModule.cs"
                    break;
                }
#line 1040 "SequencePathModule.cs"
#line 1040 "SequencePathModule.cs"
                int csharp2cuda_temp_341 = (first)->count;
                if (((csharp2cuda_temp_341) <= (0)))
#line 1041 "SequencePathModule.cs"
                {
#line 1042 "SequencePathModule.cs"
#line 1042 "SequencePathModule.cs"
                    int* csharp2cuda_temp_342 = &((output)->valid);
                    (*(csharp2cuda_temp_342) = 0);
                }
                else
#line 1045 "SequencePathModule.cs"
                {
#line 1046 "SequencePathModule.cs"
#line 1046 "SequencePathModule.cs"
                    double* csharp2cuda_temp_343 = &((result)[0]);
#line 1046 "SequencePathModule.cs"
                    double csharp2cuda_temp_344 = (a)[0];
                    (*(csharp2cuda_temp_343) = csharp2cuda_temp_344);
#line 1047 "SequencePathModule.cs"
#line 1047 "SequencePathModule.cs"
                    double* csharp2cuda_temp_345 = &((result)[1]);
#line 1047 "SequencePathModule.cs"
                    double csharp2cuda_temp_346 = (a)[0];
                    (*(csharp2cuda_temp_345) = csharp2cuda_temp_346);
#line 1048 "SequencePathModule.cs"
                    int row = 0;
#line 1049 "SequencePathModule.cs"
                    {
#line 1049 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1049 "SequencePathModule.cs"
                            int csharp2cuda_temp_348 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_348))))
                                break;
#line 1050 "SequencePathModule.cs"
                            {
#line 1051 "SequencePathModule.cs"
#line 1051 "SequencePathModule.cs"
                                int* csharp2cuda_temp_349 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_349));
#line 1052 "SequencePathModule.cs"
#line 1052 "SequencePathModule.cs"
                                double* csharp2cuda_temp_350 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1052 "SequencePathModule.cs"
                                double csharp2cuda_temp_351 = (a)[index];
                                (*(csharp2cuda_temp_350) = csharp2cuda_temp_351);
#line 1053 "SequencePathModule.cs"
#line 1053 "SequencePathModule.cs"
                                double* csharp2cuda_temp_352 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1053 "SequencePathModule.cs"
                                double csharp2cuda_temp_353 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_352) = csharp2cuda_temp_353);
#line 1054 "SequencePathModule.cs"
#line 1054 "SequencePathModule.cs"
                                int* csharp2cuda_temp_354 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_354));
#line 1055 "SequencePathModule.cs"
#line 1055 "SequencePathModule.cs"
                                double* csharp2cuda_temp_355 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1055 "SequencePathModule.cs"
                                double csharp2cuda_temp_356 = (a)[index];
                                (*(csharp2cuda_temp_355) = csharp2cuda_temp_356);
#line 1056 "SequencePathModule.cs"
#line 1056 "SequencePathModule.cs"
                                double* csharp2cuda_temp_357 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1056 "SequencePathModule.cs"
                                double csharp2cuda_temp_358 = (a)[index];
                                (*(csharp2cuda_temp_357) = csharp2cuda_temp_358);
                            }
#line 1049 "SequencePathModule.cs"
                            int* csharp2cuda_temp_347 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_347));
                        }
                    }
                }
            }
#line 1060 "SequencePathModule.cs"
            break;
#line 1061 "SequencePathModule.cs"
        case 18:
#line 1062 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1063 "SequencePathModule.cs"
            {
#line 1064 "SequencePathModule.cs"
                int maximum = 0;
#line 1065 "SequencePathModule.cs"
                int current = 0;
#line 1066 "SequencePathModule.cs"
                {
#line 1066 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1066 "SequencePathModule.cs"
                        int csharp2cuda_temp_360 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_360))))
                            break;
#line 1067 "SequencePathModule.cs"
                        {
#line 1068 "SequencePathModule.cs"
#line 1068 "SequencePathModule.cs"
                            int* csharp2cuda_temp_361 = &(current);
#line 1068 "SequencePathModule.cs"
                            bool csharp2cuda_temp_362 = (boolean_a)[index];
#line 1068 "SequencePathModule.cs"
                            int csharp2cuda_temp_363;
#line 1068 "SequencePathModule.cs"
                            if (csharp2cuda_temp_362)
                            {
#line 1068 "SequencePathModule.cs"
                                csharp2cuda_temp_363 = csharp2cuda_i32_add(current, 1);
                            }
                            else
                            {
#line 1068 "SequencePathModule.cs"
                                csharp2cuda_temp_363 = 0;
                            }
                            (*(csharp2cuda_temp_361) = csharp2cuda_temp_363);
#line 1069 "SequencePathModule.cs"
#line 1069 "SequencePathModule.cs"
                            int* csharp2cuda_temp_364 = &(maximum);
#line 1069 "SequencePathModule.cs"
                            int csharp2cuda_temp_365;
#line 1069 "SequencePathModule.cs"
                            if (((maximum) > (current)))
                            {
#line 1069 "SequencePathModule.cs"
                                csharp2cuda_temp_365 = maximum;
                            }
                            else
                            {
#line 1069 "SequencePathModule.cs"
                                csharp2cuda_temp_365 = current;
                            }
                            (*(csharp2cuda_temp_364) = csharp2cuda_temp_365);
                        }
#line 1066 "SequencePathModule.cs"
                        int* csharp2cuda_temp_359 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_359));
                    }
                }
#line 1071 "SequencePathModule.cs"
#line 1071 "SequencePathModule.cs"
                double* csharp2cuda_temp_366 = &((output)->scalar_value);
                (*(csharp2cuda_temp_366) = ((double)(maximum)));
            }
#line 1073 "SequencePathModule.cs"
            break;
#line 1074 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1076 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1077 "SequencePathModule.cs"
            {
#line 1078 "SequencePathModule.cs"
#line 1078 "SequencePathModule.cs"
                int csharp2cuda_temp_367 = (first)->count;
                if (((csharp2cuda_temp_367) <= (0)))
#line 1079 "SequencePathModule.cs"
                {
#line 1080 "SequencePathModule.cs"
#line 1080 "SequencePathModule.cs"
                    int* csharp2cuda_temp_368 = &((output)->valid);
                    (*(csharp2cuda_temp_368) = 0);
                }
                else
#line 1083 "SequencePathModule.cs"
                {
#line 1084 "SequencePathModule.cs"
                    double maximum = (a)[0];
#line 1085 "SequencePathModule.cs"
                    double decline = 0.0;
#line 1086 "SequencePathModule.cs"
                    {
#line 1086 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1086 "SequencePathModule.cs"
                            int csharp2cuda_temp_370 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_370))))
                                break;
#line 1087 "SequencePathModule.cs"
                            {
#line 1088 "SequencePathModule.cs"
#line 1088 "SequencePathModule.cs"
                                double* csharp2cuda_temp_371 = &(maximum);
#line 1088 "SequencePathModule.cs"
                                double csharp2cuda_temp_372 = (a)[index];
#line 1088 "SequencePathModule.cs"
                                double csharp2cuda_temp_373;
#line 1088 "SequencePathModule.cs"
                                if (((maximum) > (csharp2cuda_temp_372)))
                                {
#line 1088 "SequencePathModule.cs"
                                    csharp2cuda_temp_373 = maximum;
                                }
                                else
                                {
#line 1088 "SequencePathModule.cs"
                                    csharp2cuda_temp_373 = (a)[index];
                                }
                                (*(csharp2cuda_temp_371) = csharp2cuda_temp_373);
#line 1089 "SequencePathModule.cs"
                                double csharp2cuda_temp_374;
#line 1089 "SequencePathModule.cs"
                                if (((opcode) == (19)))
                                {
#line 1090 "SequencePathModule.cs"
                                    double csharp2cuda_temp_375 = (a)[index];
#line 1089 "SequencePathModule.cs"
                                    csharp2cuda_temp_374 = __dsub_rn(maximum, csharp2cuda_temp_375);
                                }
                                else
                                {
#line 1091 "SequencePathModule.cs"
                                    double csharp2cuda_temp_376 = (a)[index];
#line 1089 "SequencePathModule.cs"
                                    csharp2cuda_temp_374 = __ddiv_rn(__dsub_rn(maximum, csharp2cuda_temp_376), maximum);
                                }
#line 1089 "SequencePathModule.cs"
                                double candidate = csharp2cuda_temp_374;
#line 1092 "SequencePathModule.cs"
#line 1092 "SequencePathModule.cs"
                                double* csharp2cuda_temp_377 = &(decline);
#line 1092 "SequencePathModule.cs"
                                double csharp2cuda_temp_378;
#line 1092 "SequencePathModule.cs"
                                if (((decline) > (candidate)))
                                {
#line 1092 "SequencePathModule.cs"
                                    csharp2cuda_temp_378 = decline;
                                }
                                else
                                {
#line 1092 "SequencePathModule.cs"
                                    csharp2cuda_temp_378 = candidate;
                                }
                                (*(csharp2cuda_temp_377) = csharp2cuda_temp_378);
                            }
#line 1086 "SequencePathModule.cs"
                            int* csharp2cuda_temp_369 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_369));
                        }
                    }
#line 1094 "SequencePathModule.cs"
#line 1094 "SequencePathModule.cs"
                    double* csharp2cuda_temp_379 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_379) = decline);
#line 1095 "SequencePathModule.cs"
                    if ((!(isfinite(decline))))
                    {
#line 1096 "SequencePathModule.cs"
#line 1096 "SequencePathModule.cs"
                        int* csharp2cuda_temp_380 = &((output)->valid);
                        (*(csharp2cuda_temp_380) = 0);
                    }
                }
            }
#line 1099 "SequencePathModule.cs"
            break;
#line 1100 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1103 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1104 "SequencePathModule.cs"
            {
#line 1105 "SequencePathModule.cs"
#line 1105 "SequencePathModule.cs"
                int csharp2cuda_temp_381 = (first)->count;
                if (((csharp2cuda_temp_381) <= (0)))
#line 1106 "SequencePathModule.cs"
                {
#line 1107 "SequencePathModule.cs"
#line 1107 "SequencePathModule.cs"
                    int* csharp2cuda_temp_382 = &((output)->valid);
                    (*(csharp2cuda_temp_382) = 0);
                }
                else
#line 1110 "SequencePathModule.cs"
                {
#line 1111 "SequencePathModule.cs"
                    double csharp2cuda_temp_383;
#line 1111 "SequencePathModule.cs"
                    if (((opcode) == (22)))
                    {
#line 1111 "SequencePathModule.cs"
                        csharp2cuda_temp_383 = 2.0;
                    }
                    else
                    {
#line 1111 "SequencePathModule.cs"
                        double csharp2cuda_temp_384;
#line 1111 "SequencePathModule.cs"
                        if (((((void*)(second))) == (((void*)(nullptr)))))
                        {
#line 1111 "SequencePathModule.cs"
                            csharp2cuda_temp_384 = 1.0;
                        }
                        else
                        {
#line 1111 "SequencePathModule.cs"
                            csharp2cuda_temp_384 = (second)->scalar_value;
                        }
#line 1111 "SequencePathModule.cs"
                        csharp2cuda_temp_383 = csharp2cuda_temp_384;
                    }
#line 1111 "SequencePathModule.cs"
                    double order = csharp2cuda_temp_383;
#line 1112 "SequencePathModule.cs"
                    if ((!(((order) > (0.0)))))
#line 1113 "SequencePathModule.cs"
                    {
#line 1114 "SequencePathModule.cs"
#line 1114 "SequencePathModule.cs"
                        int* csharp2cuda_temp_385 = &((output)->valid);
                        (*(csharp2cuda_temp_385) = 0);
                    }
                    else
#line 1117 "SequencePathModule.cs"
                    {
#line 1118 "SequencePathModule.cs"
                        double total = 0.0;
#line 1119 "SequencePathModule.cs"
                        {
#line 1119 "SequencePathModule.cs"
                            int index = 1;
                            while (true)
                            {
#line 1119 "SequencePathModule.cs"
                                int csharp2cuda_temp_387 = (first)->count;
                                if (!(((index) < (csharp2cuda_temp_387))))
                                    break;
#line 1120 "SequencePathModule.cs"
                                {
#line 1121 "SequencePathModule.cs"
                                    double csharp2cuda_temp_388 = (a)[index];
#line 1121 "SequencePathModule.cs"
                                    double csharp2cuda_temp_389 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1121 "SequencePathModule.cs"
                                    double change = fabs(__dsub_rn(csharp2cuda_temp_388, csharp2cuda_temp_389));
#line 1122 "SequencePathModule.cs"
#line 1122 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_390 = &(total);
#line 1122 "SequencePathModule.cs"
                                    double csharp2cuda_temp_391 = *(csharp2cuda_temp_390);
#line 1122 "SequencePathModule.cs"
                                    double csharp2cuda_temp_392;
#line 1122 "SequencePathModule.cs"
                                    if (((opcode) == (29)))
                                    {
#line 1122 "SequencePathModule.cs"
                                        csharp2cuda_temp_392 = change;
                                    }
                                    else
                                    {
#line 1122 "SequencePathModule.cs"
                                        csharp2cuda_temp_392 = mathblocks_power(change, order);
                                    }
                                    (*(csharp2cuda_temp_390) = __dadd_rn(csharp2cuda_temp_391, csharp2cuda_temp_392));
                                }
#line 1119 "SequencePathModule.cs"
                                int* csharp2cuda_temp_386 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_386));
                            }
                        }
#line 1124 "SequencePathModule.cs"
#line 1124 "SequencePathModule.cs"
                        double* csharp2cuda_temp_393 = &((output)->scalar_value);
                        (*(csharp2cuda_temp_393) = total);
#line 1125 "SequencePathModule.cs"
                        if ((!(isfinite(total))))
                        {
#line 1126 "SequencePathModule.cs"
#line 1126 "SequencePathModule.cs"
                            int* csharp2cuda_temp_394 = &((output)->valid);
                            (*(csharp2cuda_temp_394) = 0);
                        }
                    }
                }
            }
#line 1130 "SequencePathModule.cs"
            break;
#line 1131 "SequencePathModule.cs"
        case 23:
#line 1132 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1133 "SequencePathModule.cs"
            {
#line 1134 "SequencePathModule.cs"
                double threshold = (second)->scalar_value;
#line 1135 "SequencePathModule.cs"
#line 1135 "SequencePathModule.cs"
                int csharp2cuda_temp_395 = (first)->count;
#line 1135 "SequencePathModule.cs"
                bool csharp2cuda_temp_396;
#line 1135 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_395) <= (0))))
                {
#line 1135 "SequencePathModule.cs"
                    csharp2cuda_temp_396 = ((threshold) < (0.0));
                }
                else
                {
#line 1135 "SequencePathModule.cs"
                    csharp2cuda_temp_396 = true;
                }
                if (csharp2cuda_temp_396)
#line 1136 "SequencePathModule.cs"
                {
#line 1137 "SequencePathModule.cs"
#line 1137 "SequencePathModule.cs"
                    int* csharp2cuda_temp_397 = &((output)->valid);
                    (*(csharp2cuda_temp_397) = 0);
                }
                else
#line 1140 "SequencePathModule.cs"
                {
#line 1141 "SequencePathModule.cs"
                    long long recurrent = ((long long)(0));
#line 1142 "SequencePathModule.cs"
                    int csharp2cuda_temp_398 = (first)->count;
#line 1142 "SequencePathModule.cs"
                    int csharp2cuda_temp_399 = (first)->count;
#line 1142 "SequencePathModule.cs"
                    long long total = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_398)), ((long long)(csharp2cuda_temp_399)));
#line 1143 "SequencePathModule.cs"
                    {
#line 1143 "SequencePathModule.cs"
                        int left = 0;
                        while (true)
                        {
#line 1143 "SequencePathModule.cs"
                            int csharp2cuda_temp_401 = (first)->count;
                            if (!(((left) < (csharp2cuda_temp_401))))
                                break;
#line 1144 "SequencePathModule.cs"
                            {
#line 1144 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 1144 "SequencePathModule.cs"
                                    int csharp2cuda_temp_403 = (first)->count;
                                    if (!(((right) < (csharp2cuda_temp_403))))
                                        break;
#line 1145 "SequencePathModule.cs"
#line 1145 "SequencePathModule.cs"
                                    double csharp2cuda_temp_404 = (a)[left];
#line 1145 "SequencePathModule.cs"
                                    double csharp2cuda_temp_405 = (a)[right];
                                    if (((fabs(__dsub_rn(csharp2cuda_temp_404, csharp2cuda_temp_405))) <= (threshold)))
                                    {
#line 1146 "SequencePathModule.cs"
#line 1146 "SequencePathModule.cs"
                                        long long* csharp2cuda_temp_406 = &(recurrent);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_406));
                                    }
#line 1144 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_402 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_402));
                                }
                            }
#line 1143 "SequencePathModule.cs"
                            int* csharp2cuda_temp_400 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_400));
                        }
                    }
#line 1147 "SequencePathModule.cs"
#line 1147 "SequencePathModule.cs"
                    double* csharp2cuda_temp_407 = &((output)->scalar_value);
#line 1147 "SequencePathModule.cs"
                    double csharp2cuda_temp_408 = __ddiv_rn(((double)(recurrent)), ((double)(total)));
                    (*(csharp2cuda_temp_407) = csharp2cuda_temp_408);
                }
            }
#line 1150 "SequencePathModule.cs"
            break;
#line 1151 "SequencePathModule.cs"
        case 24:
#line 1152 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1153 "SequencePathModule.cs"
            {
#line 1154 "SequencePathModule.cs"
#line 1154 "SequencePathModule.cs"
                int csharp2cuda_temp_409 = (first)->count;
#line 1154 "SequencePathModule.cs"
                bool csharp2cuda_temp_410 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_409);
                if ((!(csharp2cuda_temp_410)))
                {
#line 1155 "SequencePathModule.cs"
                    break;
                }
#line 1156 "SequencePathModule.cs"
#line 1156 "SequencePathModule.cs"
                int csharp2cuda_temp_411 = (first)->count;
                if (((csharp2cuda_temp_411) <= (0)))
#line 1157 "SequencePathModule.cs"
                {
#line 1158 "SequencePathModule.cs"
#line 1158 "SequencePathModule.cs"
                    int* csharp2cuda_temp_412 = &((output)->valid);
                    (*(csharp2cuda_temp_412) = 0);
                }
                else
#line 1161 "SequencePathModule.cs"
                {
#line 1162 "SequencePathModule.cs"
                    double cumulative = 0.0;
#line 1163 "SequencePathModule.cs"
                    double minimum = 0.0;
#line 1164 "SequencePathModule.cs"
                    {
#line 1164 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1164 "SequencePathModule.cs"
                            int csharp2cuda_temp_414 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_414))))
                                break;
#line 1165 "SequencePathModule.cs"
                            {
#line 1166 "SequencePathModule.cs"
#line 1166 "SequencePathModule.cs"
                                double* csharp2cuda_temp_415 = &(cumulative);
#line 1166 "SequencePathModule.cs"
                                double csharp2cuda_temp_416 = *(csharp2cuda_temp_415);
#line 1166 "SequencePathModule.cs"
                                double csharp2cuda_temp_417 = (a)[index];
                                (*(csharp2cuda_temp_415) = __dadd_rn(csharp2cuda_temp_416, csharp2cuda_temp_417));
#line 1167 "SequencePathModule.cs"
#line 1167 "SequencePathModule.cs"
                                double* csharp2cuda_temp_418 = &(minimum);
#line 1167 "SequencePathModule.cs"
                                double csharp2cuda_temp_419;
#line 1167 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1167 "SequencePathModule.cs"
                                    csharp2cuda_temp_419 = minimum;
                                }
                                else
                                {
#line 1167 "SequencePathModule.cs"
                                    csharp2cuda_temp_419 = cumulative;
                                }
                                (*(csharp2cuda_temp_418) = csharp2cuda_temp_419);
#line 1168 "SequencePathModule.cs"
#line 1168 "SequencePathModule.cs"
                                double* csharp2cuda_temp_420 = &((result)[index]);
                                (*(csharp2cuda_temp_420) = __dsub_rn(cumulative, minimum));
#line 1169 "SequencePathModule.cs"
#line 1169 "SequencePathModule.cs"
                                double csharp2cuda_temp_421 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_421))))
                                {
#line 1170 "SequencePathModule.cs"
#line 1170 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_422 = &((output)->valid);
                                    (*(csharp2cuda_temp_422) = 0);
                                }
                            }
#line 1164 "SequencePathModule.cs"
                            int* csharp2cuda_temp_413 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_413));
                        }
                    }
                }
            }
#line 1174 "SequencePathModule.cs"
            break;
#line 1175 "SequencePathModule.cs"
        case 25:
#line 1176 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1177 "SequencePathModule.cs"
            {
#line 1178 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_423 = (output)->data_pointer;
#line 1178 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_423));
#line 1179 "SequencePathModule.cs"
#line 1179 "SequencePathModule.cs"
                int csharp2cuda_temp_424 = (first)->count;
                if (((csharp2cuda_temp_424) == (0)))
#line 1180 "SequencePathModule.cs"
                {
#line 1181 "SequencePathModule.cs"
#line 1181 "SequencePathModule.cs"
                    int* csharp2cuda_temp_425 = &((output)->count);
                    (*(csharp2cuda_temp_425) = 0);
#line 1182 "SequencePathModule.cs"
#line 1182 "SequencePathModule.cs"
                    int* csharp2cuda_temp_426 = &((output)->rows);
                    (*(csharp2cuda_temp_426) = 0);
                }
                else
#line 1185 "SequencePathModule.cs"
                {
#line 1186 "SequencePathModule.cs"
                    int start = 0;
#line 1187 "SequencePathModule.cs"
                    int count = 0;
#line 1188 "SequencePathModule.cs"
                    {
#line 1188 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1188 "SequencePathModule.cs"
                            int csharp2cuda_temp_428 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_428))))
                                break;
#line 1189 "SequencePathModule.cs"
                            {
#line 1190 "SequencePathModule.cs"
#line 1190 "SequencePathModule.cs"
                                int csharp2cuda_temp_429 = (first)->count;
#line 1190 "SequencePathModule.cs"
                                bool csharp2cuda_temp_430;
#line 1190 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_429)))
                                {
#line 1190 "SequencePathModule.cs"
                                    double csharp2cuda_temp_431 = (a)[index];
#line 1190 "SequencePathModule.cs"
                                    double csharp2cuda_temp_432 = (a)[start];
#line 1190 "SequencePathModule.cs"
                                    csharp2cuda_temp_430 = ((csharp2cuda_temp_431) == (csharp2cuda_temp_432));
                                }
                                else
                                {
#line 1190 "SequencePathModule.cs"
                                    csharp2cuda_temp_430 = false;
                                }
                                if (csharp2cuda_temp_430)
                                {
#line 1191 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_36;
                                }
#line 1192 "SequencePathModule.cs"
#line 1192 "SequencePathModule.cs"
                                bool csharp2cuda_temp_433 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_433)))
#line 1193 "SequencePathModule.cs"
                                {
#line 1194 "SequencePathModule.cs"
#line 1194 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_434 = &((output)->count);
#line 1194 "SequencePathModule.cs"
                                    int csharp2cuda_temp_435 = (output)->capacity;
#line 1194 "SequencePathModule.cs"
                                    int csharp2cuda_temp_436;
#line 1194 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_435) == (2147483647)))
                                    {
#line 1194 "SequencePathModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1196 "SequencePathModule.cs"
                                        int csharp2cuda_temp_437 = (output)->capacity;
#line 1194 "SequencePathModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_add(csharp2cuda_temp_437, 1);
                                    }
                                    (*(csharp2cuda_temp_434) = csharp2cuda_temp_436);
#line 1197 "SequencePathModule.cs"
#line 1197 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_438 = &((output)->rows);
#line 1197 "SequencePathModule.cs"
                                    int csharp2cuda_temp_439 = (output)->count;
                                    (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
#line 1198 "SequencePathModule.cs"
#line 1198 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_440 = &((output)->valid);
                                    (*(csharp2cuda_temp_440) = 0);
#line 1199 "SequencePathModule.cs"
                                    break;
                                }
#line 1201 "SequencePathModule.cs"
#line 1201 "SequencePathModule.cs"
                                int* csharp2cuda_temp_441 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_441) = start);
#line 1202 "SequencePathModule.cs"
#line 1202 "SequencePathModule.cs"
                                int* csharp2cuda_temp_442 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_442) = csharp2cuda_i32_sub(index, start));
#line 1203 "SequencePathModule.cs"
#line 1203 "SequencePathModule.cs"
                                double* csharp2cuda_temp_443 = &(((runs)[count]).value);
#line 1203 "SequencePathModule.cs"
                                double csharp2cuda_temp_444 = (a)[start];
                                (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
#line 1204 "SequencePathModule.cs"
#line 1204 "SequencePathModule.cs"
                                int* csharp2cuda_temp_445 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_445));
#line 1205 "SequencePathModule.cs"
#line 1205 "SequencePathModule.cs"
                                int* csharp2cuda_temp_446 = &(start);
                                (*(csharp2cuda_temp_446) = index);
                            }
                            csharp2cuda_for_continue_36:
#line 1188 "SequencePathModule.cs"
                            int* csharp2cuda_temp_427 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_427));
                        }
                    }
#line 1207 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1208 "SequencePathModule.cs"
                    {
#line 1209 "SequencePathModule.cs"
#line 1209 "SequencePathModule.cs"
                        int* csharp2cuda_temp_447 = &((output)->count);
                        (*(csharp2cuda_temp_447) = count);
#line 1210 "SequencePathModule.cs"
#line 1210 "SequencePathModule.cs"
                        int* csharp2cuda_temp_448 = &((output)->rows);
                        (*(csharp2cuda_temp_448) = count);
                    }
                }
            }
#line 1214 "SequencePathModule.cs"
            break;
#line 1215 "SequencePathModule.cs"
        case 26:
#line 1216 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1217 "SequencePathModule.cs"
            {
#line 1218 "SequencePathModule.cs"
#line 1218 "SequencePathModule.cs"
                int csharp2cuda_temp_449 = (first)->columns;
#line 1218 "SequencePathModule.cs"
                bool csharp2cuda_temp_450 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_449);
                if ((!(csharp2cuda_temp_450)))
                {
#line 1219 "SequencePathModule.cs"
                    break;
                }
#line 1220 "SequencePathModule.cs"
#line 1220 "SequencePathModule.cs"
                int csharp2cuda_temp_451 = (first)->rows;
                if (((csharp2cuda_temp_451) <= (0)))
#line 1221 "SequencePathModule.cs"
                {
#line 1222 "SequencePathModule.cs"
#line 1222 "SequencePathModule.cs"
                    int* csharp2cuda_temp_452 = &((output)->valid);
                    (*(csharp2cuda_temp_452) = 0);
                }
                else
#line 1225 "SequencePathModule.cs"
                {
#line 1226 "SequencePathModule.cs"
                    {
#line 1226 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1226 "SequencePathModule.cs"
                            int csharp2cuda_temp_454 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_454))))
                                break;
#line 1227 "SequencePathModule.cs"
#line 1227 "SequencePathModule.cs"
                            double* csharp2cuda_temp_455 = &((result)[column]);
#line 1227 "SequencePathModule.cs"
                            int csharp2cuda_temp_456 = (first)->rows;
#line 1227 "SequencePathModule.cs"
                            int csharp2cuda_temp_457 = (first)->columns;
#line 1227 "SequencePathModule.cs"
                            double csharp2cuda_temp_458 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_456, 1), csharp2cuda_temp_457), column)];
#line 1227 "SequencePathModule.cs"
                            double csharp2cuda_temp_459 = (a)[column];
                            (*(csharp2cuda_temp_455) = __dsub_rn(csharp2cuda_temp_458, csharp2cuda_temp_459));
#line 1226 "SequencePathModule.cs"
                            int* csharp2cuda_temp_453 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_453));
                        }
                    }
                }
            }
#line 1230 "SequencePathModule.cs"
            break;
#line 1231 "SequencePathModule.cs"
        case 27:
#line 1232 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1233 "SequencePathModule.cs"
            {
#line 1234 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1236 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1237 "SequencePathModule.cs"
                long long csharp2cuda_temp_460;
#line 1237 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1237 "SequencePathModule.cs"
                    csharp2cuda_temp_460 = csharp2cuda_i64_neg(1LL);
                }
                else
                {
#line 1237 "SequencePathModule.cs"
                    csharp2cuda_temp_460 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1237 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_460;
#line 1238 "SequencePathModule.cs"
                int csharp2cuda_temp_461;
#line 1238 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1238 "SequencePathModule.cs"
                    csharp2cuda_temp_461 = csharp2cuda_i32_neg(1);
                }
                else
                {
#line 1238 "SequencePathModule.cs"
                    csharp2cuda_temp_461 = csharp2cuda_i32_from_bits(cells);
                }
#line 1238 "SequencePathModule.cs"
                int count = csharp2cuda_temp_461;
#line 1239 "SequencePathModule.cs"
#line 1239 "SequencePathModule.cs"
                bool csharp2cuda_temp_462 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_462)))
                {
#line 1240 "SequencePathModule.cs"
                    break;
                }
#line 1241 "SequencePathModule.cs"
#line 1241 "SequencePathModule.cs"
                int csharp2cuda_temp_463 = (first)->rows;
#line 1241 "SequencePathModule.cs"
                bool csharp2cuda_temp_464;
#line 1241 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_463) < (1))))
                {
#line 1241 "SequencePathModule.cs"
                    csharp2cuda_temp_464 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1241 "SequencePathModule.cs"
                    csharp2cuda_temp_464 = true;
                }
                if (csharp2cuda_temp_464)
#line 1242 "SequencePathModule.cs"
                {
#line 1243 "SequencePathModule.cs"
#line 1243 "SequencePathModule.cs"
                    int* csharp2cuda_temp_465 = &((output)->valid);
                    (*(csharp2cuda_temp_465) = 0);
                }
                else
#line 1246 "SequencePathModule.cs"
                {
#line 1247 "SequencePathModule.cs"
                    double* level_one = scratch;
#line 1248 "SequencePathModule.cs"
                    double* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1249 "SequencePathModule.cs"
                    double* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1250 "SequencePathModule.cs"
                    {
#line 1250 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1251 "SequencePathModule.cs"
#line 1251 "SequencePathModule.cs"
                            double* csharp2cuda_temp_467 = &((level_one)[index]);
                            (*(csharp2cuda_temp_467) = 0.0);
#line 1250 "SequencePathModule.cs"
                            int* csharp2cuda_temp_466 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_466));
                        }
                    }
#line 1252 "SequencePathModule.cs"
                    {
#line 1252 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1253 "SequencePathModule.cs"
#line 1253 "SequencePathModule.cs"
                            double* csharp2cuda_temp_469 = &((level_two)[index]);
                            (*(csharp2cuda_temp_469) = 0.0);
#line 1252 "SequencePathModule.cs"
                            int* csharp2cuda_temp_468 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_468));
                        }
                    }
#line 1254 "SequencePathModule.cs"
                    {
#line 1254 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1255 "SequencePathModule.cs"
#line 1255 "SequencePathModule.cs"
                            double* csharp2cuda_temp_471 = &((result)[index]);
                            (*(csharp2cuda_temp_471) = 0.0);
#line 1254 "SequencePathModule.cs"
                            int* csharp2cuda_temp_470 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_470));
                        }
                    }
#line 1256 "SequencePathModule.cs"
                    {
#line 1256 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1256 "SequencePathModule.cs"
                            int csharp2cuda_temp_473 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_473))))
                                break;
#line 1257 "SequencePathModule.cs"
                            {
#line 1258 "SequencePathModule.cs"
                                {
#line 1258 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1259 "SequencePathModule.cs"
#line 1259 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_475 = &((increment)[index]);
#line 1259 "SequencePathModule.cs"
                                        double csharp2cuda_temp_476 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1259 "SequencePathModule.cs"
                                        double csharp2cuda_temp_477 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_475) = __dsub_rn(csharp2cuda_temp_476, csharp2cuda_temp_477));
#line 1258 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_474 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_474));
                                    }
                                }
#line 1260 "SequencePathModule.cs"
                                {
#line 1260 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1261 "SequencePathModule.cs"
                                        {
#line 1262 "SequencePathModule.cs"
                                            {
#line 1262 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1263 "SequencePathModule.cs"
                                                    {
#line 1264 "SequencePathModule.cs"
                                                        {
#line 1264 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1265 "SequencePathModule.cs"
                                                                {
#line 1266 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1267 "SequencePathModule.cs"
#line 1267 "SequencePathModule.cs"
                                                                    double* csharp2cuda_temp_481 = &((result)[target]);
#line 1267 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_482 = *(csharp2cuda_temp_481);
#line 1268 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_483 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1268 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_484 = (increment)[right];
#line 1269 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_485 = (level_one)[left];
#line 1269 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_486 = (increment)[middle];
#line 1269 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_487 = (increment)[right];
#line 1269 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_488 = __ddiv_rn(__dmul_rn(__dmul_rn(csharp2cuda_temp_485, csharp2cuda_temp_486), csharp2cuda_temp_487), 2.0);
#line 1270 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_489 = (increment)[left];
#line 1270 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_490 = (increment)[middle];
#line 1270 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_491 = (increment)[right];
#line 1270 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_492 = __ddiv_rn(__dmul_rn(__dmul_rn(csharp2cuda_temp_489, csharp2cuda_temp_490), csharp2cuda_temp_491), 6.0);
                                                                    (*(csharp2cuda_temp_481) = __dadd_rn(csharp2cuda_temp_482, __dadd_rn(__dadd_rn(__dmul_rn(csharp2cuda_temp_483, csharp2cuda_temp_484), csharp2cuda_temp_488), csharp2cuda_temp_492)));
                                                                }
#line 1264 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_480 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_480));
                                                            }
                                                        }
#line 1272 "SequencePathModule.cs"
#line 1272 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_493 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1272 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_494 = *(csharp2cuda_temp_493);
#line 1273 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_495 = (level_one)[left];
#line 1273 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_496 = (increment)[middle];
#line 1274 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_497 = (increment)[left];
#line 1274 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_498 = (increment)[middle];
#line 1274 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_499 = __ddiv_rn(__dmul_rn(csharp2cuda_temp_497, csharp2cuda_temp_498), 2.0);
                                                        (*(csharp2cuda_temp_493) = __dadd_rn(csharp2cuda_temp_494, __dadd_rn(__dmul_rn(csharp2cuda_temp_495, csharp2cuda_temp_496), csharp2cuda_temp_499)));
                                                    }
#line 1262 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_479 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_479));
                                                }
                                            }
#line 1276 "SequencePathModule.cs"
#line 1276 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_500 = &((level_one)[left]);
#line 1276 "SequencePathModule.cs"
                                            double csharp2cuda_temp_501 = *(csharp2cuda_temp_500);
#line 1276 "SequencePathModule.cs"
                                            double csharp2cuda_temp_502 = (increment)[left];
                                            (*(csharp2cuda_temp_500) = __dadd_rn(csharp2cuda_temp_501, csharp2cuda_temp_502));
                                        }
#line 1260 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_478 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_478));
                                    }
                                }
                            }
#line 1256 "SequencePathModule.cs"
                            int* csharp2cuda_temp_472 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_472));
                        }
                    }
                }
            }
#line 1281 "SequencePathModule.cs"
            break;
#line 1282 "SequencePathModule.cs"
        case 28:
#line 1283 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1284 "SequencePathModule.cs"
            {
#line 1285 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1286 "SequencePathModule.cs"
#line 1286 "SequencePathModule.cs"
                bool csharp2cuda_temp_503 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_503)))
                {
#line 1287 "SequencePathModule.cs"
                    break;
                }
#line 1288 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1289 "SequencePathModule.cs"
                {
#line 1290 "SequencePathModule.cs"
#line 1290 "SequencePathModule.cs"
                    int* csharp2cuda_temp_504 = &((output)->valid);
                    (*(csharp2cuda_temp_504) = 0);
                }
                else
#line 1293 "SequencePathModule.cs"
                {
#line 1294 "SequencePathModule.cs"
                    double* cumulative = scratch;
#line 1295 "SequencePathModule.cs"
                    double* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1296 "SequencePathModule.cs"
                    {
#line 1296 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1297 "SequencePathModule.cs"
#line 1297 "SequencePathModule.cs"
                            double* csharp2cuda_temp_506 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_506) = 0.0);
#line 1296 "SequencePathModule.cs"
                            int* csharp2cuda_temp_505 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_505));
                        }
                    }
#line 1298 "SequencePathModule.cs"
                    {
#line 1298 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1299 "SequencePathModule.cs"
#line 1299 "SequencePathModule.cs"
                            double* csharp2cuda_temp_508 = &((result)[index]);
                            (*(csharp2cuda_temp_508) = 0.0);
#line 1298 "SequencePathModule.cs"
                            int* csharp2cuda_temp_507 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_507));
                        }
                    }
#line 1300 "SequencePathModule.cs"
                    {
#line 1300 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1300 "SequencePathModule.cs"
                            int csharp2cuda_temp_510 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_510))))
                                break;
#line 1301 "SequencePathModule.cs"
                            {
#line 1302 "SequencePathModule.cs"
                                {
#line 1302 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1303 "SequencePathModule.cs"
#line 1303 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_512 = &((increment)[column]);
#line 1303 "SequencePathModule.cs"
                                        double csharp2cuda_temp_513 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1303 "SequencePathModule.cs"
                                        double csharp2cuda_temp_514 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_512) = __dsub_rn(csharp2cuda_temp_513, csharp2cuda_temp_514));
#line 1302 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_511 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_511));
                                    }
                                }
#line 1304 "SequencePathModule.cs"
                                {
#line 1304 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1305 "SequencePathModule.cs"
                                        {
#line 1306 "SequencePathModule.cs"
                                            {
#line 1306 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1307 "SequencePathModule.cs"
                                                    {
#line 1308 "SequencePathModule.cs"
#line 1308 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_517 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1308 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_518 = *(csharp2cuda_temp_517);
#line 1309 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_519 = (cumulative)[left];
#line 1309 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_520 = (increment)[right];
#line 1310 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_521 = (increment)[left];
#line 1310 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_522 = (increment)[right];
                                                        (*(csharp2cuda_temp_517) = __dadd_rn(csharp2cuda_temp_518, __dadd_rn(__dmul_rn(csharp2cuda_temp_519, csharp2cuda_temp_520), __dmul_rn(__dmul_rn(0.5, csharp2cuda_temp_521), csharp2cuda_temp_522))));
                                                    }
#line 1306 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_516 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_516));
                                                }
                                            }
                                        }
#line 1304 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_515 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_515));
                                    }
                                }
#line 1313 "SequencePathModule.cs"
                                {
#line 1313 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1314 "SequencePathModule.cs"
#line 1314 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_524 = &((cumulative)[column]);
#line 1314 "SequencePathModule.cs"
                                        double csharp2cuda_temp_525 = *(csharp2cuda_temp_524);
#line 1314 "SequencePathModule.cs"
                                        double csharp2cuda_temp_526 = (increment)[column];
                                        (*(csharp2cuda_temp_524) = __dadd_rn(csharp2cuda_temp_525, csharp2cuda_temp_526));
#line 1313 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_523 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_523));
                                    }
                                }
                            }
#line 1300 "SequencePathModule.cs"
                            int* csharp2cuda_temp_509 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_509));
                        }
                    }
                }
            }
#line 1318 "SequencePathModule.cs"
            break;
#line 1319 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1321 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1322 "SequencePathModule.cs"
            {
#line 1323 "SequencePathModule.cs"
                int count = 0;
#line 1324 "SequencePathModule.cs"
                int previous = 0;
#line 1325 "SequencePathModule.cs"
                int csharp2cuda_temp_527;
#line 1325 "SequencePathModule.cs"
                if (((opcode) == (30)))
                {
#line 1325 "SequencePathModule.cs"
                    csharp2cuda_temp_527 = 1;
                }
                else
                {
#line 1325 "SequencePathModule.cs"
                    csharp2cuda_temp_527 = 0;
                }
#line 1325 "SequencePathModule.cs"
                int start = csharp2cuda_temp_527;
#line 1326 "SequencePathModule.cs"
                {
#line 1326 "SequencePathModule.cs"
                    int index = start;
                    while (true)
                    {
#line 1326 "SequencePathModule.cs"
                        int csharp2cuda_temp_529 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_529))))
                            break;
#line 1327 "SequencePathModule.cs"
                        {
#line 1328 "SequencePathModule.cs"
                            double csharp2cuda_temp_530;
#line 1328 "SequencePathModule.cs"
                            if (((opcode) == (30)))
                            {
#line 1328 "SequencePathModule.cs"
                                double csharp2cuda_temp_531 = (a)[index];
#line 1328 "SequencePathModule.cs"
                                double csharp2cuda_temp_532 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1328 "SequencePathModule.cs"
                                csharp2cuda_temp_530 = __dsub_rn(csharp2cuda_temp_531, csharp2cuda_temp_532);
                            }
                            else
                            {
#line 1328 "SequencePathModule.cs"
                                csharp2cuda_temp_530 = (a)[index];
                            }
#line 1328 "SequencePathModule.cs"
                            double difference = csharp2cuda_temp_530;
#line 1329 "SequencePathModule.cs"
                            int csharp2cuda_temp_533;
#line 1329 "SequencePathModule.cs"
                            if (((difference) > (0.0)))
                            {
#line 1329 "SequencePathModule.cs"
                                csharp2cuda_temp_533 = 1;
                            }
                            else
                            {
#line 1329 "SequencePathModule.cs"
                                int csharp2cuda_temp_534;
#line 1329 "SequencePathModule.cs"
                                if (((difference) < (0.0)))
                                {
#line 1329 "SequencePathModule.cs"
                                    csharp2cuda_temp_534 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 1329 "SequencePathModule.cs"
                                    csharp2cuda_temp_534 = 0;
                                }
#line 1329 "SequencePathModule.cs"
                                csharp2cuda_temp_533 = csharp2cuda_temp_534;
                            }
#line 1329 "SequencePathModule.cs"
                            int current = csharp2cuda_temp_533;
#line 1330 "SequencePathModule.cs"
                            if (((current) == (0)))
                            {
#line 1331 "SequencePathModule.cs"
                                goto csharp2cuda_for_continue_53;
                            }
#line 1332 "SequencePathModule.cs"
#line 1332 "SequencePathModule.cs"
                            bool csharp2cuda_temp_535;
#line 1332 "SequencePathModule.cs"
                            if (((previous) != (0)))
                            {
#line 1332 "SequencePathModule.cs"
                                csharp2cuda_temp_535 = ((current) != (previous));
                            }
                            else
                            {
#line 1332 "SequencePathModule.cs"
                                csharp2cuda_temp_535 = false;
                            }
                            if (csharp2cuda_temp_535)
                            {
#line 1333 "SequencePathModule.cs"
#line 1333 "SequencePathModule.cs"
                                int* csharp2cuda_temp_536 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_536));
                            }
#line 1334 "SequencePathModule.cs"
#line 1334 "SequencePathModule.cs"
                            int* csharp2cuda_temp_537 = &(previous);
                            (*(csharp2cuda_temp_537) = current);
                        }
                        csharp2cuda_for_continue_53:
#line 1326 "SequencePathModule.cs"
                        int* csharp2cuda_temp_528 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_528));
                    }
                }
#line 1336 "SequencePathModule.cs"
#line 1336 "SequencePathModule.cs"
                double* csharp2cuda_temp_538 = &((output)->scalar_value);
                (*(csharp2cuda_temp_538) = ((double)(count)));
            }
#line 1338 "SequencePathModule.cs"
            break;
#line 1339 "SequencePathModule.cs"
        case 32:
#line 1340 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1341 "SequencePathModule.cs"
            {
#line 1342 "SequencePathModule.cs"
                int state_count = 0;
#line 1343 "SequencePathModule.cs"
#line 1343 "SequencePathModule.cs"
                double csharp2cuda_temp_539 = (second)->scalar_value;
#line 1343 "SequencePathModule.cs"
                int* csharp2cuda_temp_540 = &(state_count);
#line 1343 "SequencePathModule.cs"
                bool csharp2cuda_temp_541 = mathblocks_sequence_positive_integer(csharp2cuda_temp_539, csharp2cuda_temp_540);
#line 1343 "SequencePathModule.cs"
                bool csharp2cuda_temp_542;
#line 1343 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_541))))
                {
#line 1343 "SequencePathModule.cs"
                    csharp2cuda_temp_542 = ((state_count) > (4096));
                }
                else
                {
#line 1343 "SequencePathModule.cs"
                    csharp2cuda_temp_542 = true;
                }
                if (csharp2cuda_temp_542)
#line 1344 "SequencePathModule.cs"
                {
#line 1345 "SequencePathModule.cs"
#line 1345 "SequencePathModule.cs"
                    int* csharp2cuda_temp_543 = &((output)->valid);
                    (*(csharp2cuda_temp_543) = 0);
                }
                else
#line 1348 "SequencePathModule.cs"
                {
#line 1349 "SequencePathModule.cs"
#line 1349 "SequencePathModule.cs"
                    bool csharp2cuda_temp_544 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_544)))
                    {
#line 1350 "SequencePathModule.cs"
                        break;
                    }
#line 1351 "SequencePathModule.cs"
                    {
#line 1351 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1351 "SequencePathModule.cs"
                            bool csharp2cuda_temp_546 = (output)->valid;
#line 1351 "SequencePathModule.cs"
                            bool csharp2cuda_temp_547;
#line 1351 "SequencePathModule.cs"
                            if (csharp2cuda_temp_546)
                            {
#line 1351 "SequencePathModule.cs"
                                int csharp2cuda_temp_548 = (output)->count;
#line 1351 "SequencePathModule.cs"
                                csharp2cuda_temp_547 = ((index) < (csharp2cuda_temp_548));
                            }
                            else
                            {
#line 1351 "SequencePathModule.cs"
                                csharp2cuda_temp_547 = false;
                            }
                            if (!(csharp2cuda_temp_547))
                                break;
#line 1352 "SequencePathModule.cs"
#line 1352 "SequencePathModule.cs"
                            double* csharp2cuda_temp_549 = &((result)[index]);
                            (*(csharp2cuda_temp_549) = 0.0);
#line 1351 "SequencePathModule.cs"
                            int* csharp2cuda_temp_545 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_545));
                        }
                    }
#line 1353 "SequencePathModule.cs"
                    {
#line 1353 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1353 "SequencePathModule.cs"
                            bool csharp2cuda_temp_551 = (output)->valid;
#line 1353 "SequencePathModule.cs"
                            bool csharp2cuda_temp_552;
#line 1353 "SequencePathModule.cs"
                            if (csharp2cuda_temp_551)
                            {
#line 1353 "SequencePathModule.cs"
                                int csharp2cuda_temp_553 = (first)->count;
#line 1353 "SequencePathModule.cs"
                                csharp2cuda_temp_552 = ((index) < (csharp2cuda_temp_553));
                            }
                            else
                            {
#line 1353 "SequencePathModule.cs"
                                csharp2cuda_temp_552 = false;
                            }
                            if (!(csharp2cuda_temp_552))
                                break;
#line 1354 "SequencePathModule.cs"
                            {
#line 1355 "SequencePathModule.cs"
                                int state = 0;
#line 1356 "SequencePathModule.cs"
#line 1356 "SequencePathModule.cs"
                                double csharp2cuda_temp_554 = (a)[index];
#line 1356 "SequencePathModule.cs"
                                int* csharp2cuda_temp_555 = &(state);
#line 1356 "SequencePathModule.cs"
                                bool csharp2cuda_temp_556 = mathblocks_nonnegative_integer(csharp2cuda_temp_554, csharp2cuda_temp_555);
#line 1356 "SequencePathModule.cs"
                                bool csharp2cuda_temp_557;
#line 1356 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_556))))
                                {
#line 1356 "SequencePathModule.cs"
                                    csharp2cuda_temp_557 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1356 "SequencePathModule.cs"
                                    csharp2cuda_temp_557 = true;
                                }
                                if (csharp2cuda_temp_557)
                                {
#line 1357 "SequencePathModule.cs"
#line 1357 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_558 = &((output)->valid);
                                    (*(csharp2cuda_temp_558) = 0);
                                }
                            }
#line 1353 "SequencePathModule.cs"
                            int* csharp2cuda_temp_550 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_550));
                        }
                    }
#line 1359 "SequencePathModule.cs"
                    {
#line 1359 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1359 "SequencePathModule.cs"
                            bool csharp2cuda_temp_560 = (output)->valid;
#line 1359 "SequencePathModule.cs"
                            bool csharp2cuda_temp_561;
#line 1359 "SequencePathModule.cs"
                            if (csharp2cuda_temp_560)
                            {
#line 1359 "SequencePathModule.cs"
                                int csharp2cuda_temp_562 = (first)->count;
#line 1359 "SequencePathModule.cs"
                                csharp2cuda_temp_561 = ((index) < (csharp2cuda_temp_562));
                            }
                            else
                            {
#line 1359 "SequencePathModule.cs"
                                csharp2cuda_temp_561 = false;
                            }
                            if (!(csharp2cuda_temp_561))
                                break;
#line 1360 "SequencePathModule.cs"
#line 1360 "SequencePathModule.cs"
                            double csharp2cuda_temp_563 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1360 "SequencePathModule.cs"
                            double csharp2cuda_temp_564 = (a)[index];
#line 1360 "SequencePathModule.cs"
                            double* csharp2cuda_temp_565 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_563), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_564))]);
#line 1360 "SequencePathModule.cs"
                            double csharp2cuda_temp_566 = *(csharp2cuda_temp_565);
                            (*(csharp2cuda_temp_565) = __dadd_rn(csharp2cuda_temp_566, 1.0));
#line 1359 "SequencePathModule.cs"
                            int* csharp2cuda_temp_559 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_559));
                        }
                    }
                }
            }
#line 1363 "SequencePathModule.cs"
            break;
    }
}

#line 45 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(double value, int* result)
#line 47 "SequencePathModule.cs"
{
#line 48 "SequencePathModule.cs"
#line 48 "SequencePathModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_nonnegative_integer(value, result);
#line 48 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 48 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 48 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = *(result);
#line 48 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (0));
    }
    else
    {
#line 48 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 102 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const double* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output)
#line 108 "SequencePathModule.cs"
{
#line 109 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 110 "SequencePathModule.cs"
    unsigned long long* first_keys = ((unsigned long long*)(scratch));
#line 111 "SequencePathModule.cs"
    unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, count);
#line 112 "SequencePathModule.cs"
    int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, count)));
#line 113 "SequencePathModule.cs"
    int* second_indexes = csharp2cuda_pointer_add(first_indexes, count);
#line 114 "SequencePathModule.cs"
    int* ranks = csharp2cuda_pointer_add(second_indexes, count);
#line 115 "SequencePathModule.cs"
    int* lower_heap = csharp2cuda_pointer_add(ranks, count);
#line 116 "SequencePathModule.cs"
    int csharp2cuda_temp_0 = (output)->boolean_value;
#line 116 "SequencePathModule.cs"
    int* upper_heap = csharp2cuda_pointer_add(lower_heap, csharp2cuda_temp_0);
#line 117 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (output)->boolean_value;
#line 117 "SequencePathModule.cs"
    int* positions = csharp2cuda_pointer_add(upper_heap, csharp2cuda_temp_1);
#line 118 "SequencePathModule.cs"
    int* kinds = csharp2cuda_pointer_add(positions, count);
#line 119 "SequencePathModule.cs"
    int* zero_counts = csharp2cuda_pointer_add(kinds, count);
#line 120 "SequencePathModule.cs"
    int* zero_prefix = csharp2cuda_pointer_add(zero_counts, 128);
#line 122 "SequencePathModule.cs"
    {
#line 122 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 123 "SequencePathModule.cs"
            {
#line 124 "SequencePathModule.cs"
#line 124 "SequencePathModule.cs"
                double csharp2cuda_temp_4 = (values)[index];
                if ((!(isfinite(csharp2cuda_temp_4))))
                {
#line 125 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
#line 126 "SequencePathModule.cs"
#line 126 "SequencePathModule.cs"
                unsigned long long* csharp2cuda_temp_5 = &((first_keys)[index]);
#line 126 "SequencePathModule.cs"
                double csharp2cuda_temp_6 = (values)[index];
                (*(csharp2cuda_temp_5) = mathblocks_sequence_order_key(csharp2cuda_temp_6));
#line 127 "SequencePathModule.cs"
#line 127 "SequencePathModule.cs"
                int* csharp2cuda_temp_7 = &((first_indexes)[index]);
                (*(csharp2cuda_temp_7) = index);
            }
#line 122 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 122 "SequencePathModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, blockDim.x));
        }
    }
#line 129 "SequencePathModule.cs"
    __syncthreads();
#line 130 "SequencePathModule.cs"
#line 130 "SequencePathModule.cs"
    bool csharp2cuda_temp_8 = (output)->valid;
    if ((!(csharp2cuda_temp_8)))
    {
#line 131 "SequencePathModule.cs"
        return;
    }
#line 133 "SequencePathModule.cs"
    unsigned long long* source_keys = first_keys;
#line 134 "SequencePathModule.cs"
    unsigned long long* destination_keys = second_keys;
#line 135 "SequencePathModule.cs"
    int* source_indexes = first_indexes;
#line 136 "SequencePathModule.cs"
    int* destination_indexes = second_indexes;
#line 137 "SequencePathModule.cs"
    {
#line 137 "SequencePathModule.cs"
        int bit = 0;
        while (true)
        {
            if (!(((bit) < (64))))
                break;
#line 138 "SequencePathModule.cs"
            {
#line 139 "SequencePathModule.cs"
                long long csharp2cuda_temp_10 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(thread))), ((long long)(blockDim.x)));
#line 139 "SequencePathModule.cs"
                int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_10);
#line 140 "SequencePathModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(thread, 1)))), ((long long)(blockDim.x)));
#line 140 "SequencePathModule.cs"
                int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_11);
#line 141 "SequencePathModule.cs"
                int zeros = 0;
#line 142 "SequencePathModule.cs"
                {
#line 142 "SequencePathModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (end))))
                            break;
#line 143 "SequencePathModule.cs"
#line 143 "SequencePathModule.cs"
                        unsigned long long csharp2cuda_temp_13 = (source_keys)[index];
                        if (((((csharp2cuda_u64_shr(csharp2cuda_temp_13, bit)) & (1ull))) == (0ull)))
                        {
#line 144 "SequencePathModule.cs"
#line 144 "SequencePathModule.cs"
                            int* csharp2cuda_temp_14 = &(zeros);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                        }
#line 142 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 145 "SequencePathModule.cs"
#line 145 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((zero_counts)[thread]);
                (*(csharp2cuda_temp_15) = zeros);
#line 146 "SequencePathModule.cs"
                __syncthreads();
#line 147 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 148 "SequencePathModule.cs"
                {
#line 149 "SequencePathModule.cs"
                    int prefix = 0;
#line 150 "SequencePathModule.cs"
                    {
#line 150 "SequencePathModule.cs"
                        int lane = 0;
                        while (true)
                        {
                            if (!(((lane) < (blockDim.x))))
                                break;
#line 151 "SequencePathModule.cs"
                            {
#line 152 "SequencePathModule.cs"
#line 152 "SequencePathModule.cs"
                                int* csharp2cuda_temp_17 = &((zero_prefix)[lane]);
                                (*(csharp2cuda_temp_17) = prefix);
#line 153 "SequencePathModule.cs"
#line 153 "SequencePathModule.cs"
                                int* csharp2cuda_temp_18 = &(prefix);
#line 153 "SequencePathModule.cs"
                                int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 153 "SequencePathModule.cs"
                                int csharp2cuda_temp_20 = (zero_counts)[lane];
                                (*(csharp2cuda_temp_18) = csharp2cuda_i32_add(csharp2cuda_temp_19, csharp2cuda_temp_20));
                            }
#line 150 "SequencePathModule.cs"
                            int* csharp2cuda_temp_16 = &(lane);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                        }
                    }
#line 155 "SequencePathModule.cs"
#line 155 "SequencePathModule.cs"
                    int* csharp2cuda_temp_21 = &((output)->columns);
                    (*(csharp2cuda_temp_21) = prefix);
                }
#line 157 "SequencePathModule.cs"
                __syncthreads();
#line 158 "SequencePathModule.cs"
                int zero_destination = (zero_prefix)[thread];
#line 159 "SequencePathModule.cs"
                int csharp2cuda_temp_22 = (output)->columns;
#line 159 "SequencePathModule.cs"
                int one_destination = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_22, begin), zero_destination);
#line 160 "SequencePathModule.cs"
                {
#line 160 "SequencePathModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (end))))
                            break;
#line 161 "SequencePathModule.cs"
                        {
#line 162 "SequencePathModule.cs"
                            unsigned long long key = (source_keys)[index];
#line 163 "SequencePathModule.cs"
                            int csharp2cuda_temp_24;
#line 163 "SequencePathModule.cs"
                            if (((((csharp2cuda_u64_shr(key, bit)) & (1ull))) == (0ull)))
                            {
#line 164 "SequencePathModule.cs"
                                int* csharp2cuda_temp_25 = &(zero_destination);
#line 163 "SequencePathModule.cs"
                                csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
                            }
                            else
                            {
#line 165 "SequencePathModule.cs"
                                int* csharp2cuda_temp_26 = &(one_destination);
#line 163 "SequencePathModule.cs"
                                csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
                            }
#line 163 "SequencePathModule.cs"
                            int destination = csharp2cuda_temp_24;
#line 166 "SequencePathModule.cs"
#line 166 "SequencePathModule.cs"
                            unsigned long long* csharp2cuda_temp_27 = &((destination_keys)[destination]);
                            (*(csharp2cuda_temp_27) = key);
#line 167 "SequencePathModule.cs"
#line 167 "SequencePathModule.cs"
                            int* csharp2cuda_temp_28 = &((destination_indexes)[destination]);
#line 167 "SequencePathModule.cs"
                            int csharp2cuda_temp_29 = (source_indexes)[index];
                            (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
                        }
#line 160 "SequencePathModule.cs"
                        int* csharp2cuda_temp_23 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
                    }
                }
#line 169 "SequencePathModule.cs"
                __syncthreads();
#line 170 "SequencePathModule.cs"
                unsigned long long* key_swap = source_keys;
#line 171 "SequencePathModule.cs"
#line 171 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_30 = &(source_keys);
                (*(csharp2cuda_temp_30) = destination_keys);
#line 172 "SequencePathModule.cs"
#line 172 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_31 = &(destination_keys);
                (*(csharp2cuda_temp_31) = key_swap);
#line 173 "SequencePathModule.cs"
                int* index_swap = source_indexes;
#line 174 "SequencePathModule.cs"
#line 174 "SequencePathModule.cs"
                int** csharp2cuda_temp_32 = &(source_indexes);
                (*(csharp2cuda_temp_32) = destination_indexes);
#line 175 "SequencePathModule.cs"
#line 175 "SequencePathModule.cs"
                int** csharp2cuda_temp_33 = &(destination_indexes);
                (*(csharp2cuda_temp_33) = index_swap);
            }
#line 137 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &(bit);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 177 "SequencePathModule.cs"
    {
#line 177 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 178 "SequencePathModule.cs"
#line 178 "SequencePathModule.cs"
            int csharp2cuda_temp_36 = (source_indexes)[index];
#line 178 "SequencePathModule.cs"
            int* csharp2cuda_temp_37 = &((ranks)[csharp2cuda_temp_36]);
            (*(csharp2cuda_temp_37) = index);
#line 177 "SequencePathModule.cs"
            int* csharp2cuda_temp_34 = &(index);
#line 177 "SequencePathModule.cs"
            int csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
            (*(csharp2cuda_temp_34) = csharp2cuda_i32_add(csharp2cuda_temp_35, blockDim.x));
        }
    }
#line 179 "SequencePathModule.cs"
    __syncthreads();
#line 180 "SequencePathModule.cs"
    if (((thread) == (0)))
    {
#line 181 "SequencePathModule.cs"
#line 181 "SequencePathModule.cs"
        int* csharp2cuda_temp_38 = &((output)->columns);
        (*(csharp2cuda_temp_38) = 0);
    }
#line 182 "SequencePathModule.cs"
    __syncthreads();
}

#line 336 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks)
#line 346 "SequencePathModule.cs"
{
#line 347 "SequencePathModule.cs"
    while (true)
    {
#line 347 "SequencePathModule.cs"
        int csharp2cuda_temp_0 = *(lower_count);
        if (!(((csharp2cuda_temp_0) > (target_lower_count))))
            break;
#line 348 "SequencePathModule.cs"
        {
#line 349 "SequencePathModule.cs"
            int item = (lower_heap)[0];
#line 350 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(lower_heap, lower_count, item, positions, kinds, ranks, true);
#line 358 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(upper_heap, upper_count, item, 1, positions, kinds, ranks, false);
        }
    }
#line 368 "SequencePathModule.cs"
    while (true)
    {
#line 368 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = *(lower_count);
        if (!(((csharp2cuda_temp_1) < (target_lower_count))))
            break;
#line 369 "SequencePathModule.cs"
        {
#line 370 "SequencePathModule.cs"
            int item = (upper_heap)[0];
#line 371 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(upper_heap, upper_count, item, positions, kinds, ranks, false);
#line 379 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(lower_heap, lower_count, item, 0, positions, kinds, ranks, true);
        }
    }
}

#line 391 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const double* values,
    int count,
    int width,
    double* result,
    int* deque,
    bool minimum)
#line 399 "SequencePathModule.cs"
{
#line 400 "SequencePathModule.cs"
    int head = 0;
#line 401 "SequencePathModule.cs"
    int tail = 0;
#line 402 "SequencePathModule.cs"
    {
#line 402 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 403 "SequencePathModule.cs"
            {
#line 404 "SequencePathModule.cs"
                while (true)
                {
#line 404 "SequencePathModule.cs"
                    bool csharp2cuda_temp_1;
#line 404 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 404 "SequencePathModule.cs"
                        int csharp2cuda_temp_2 = (deque)[head];
#line 404 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) <= (csharp2cuda_i32_sub(index, width)));
                    }
                    else
                    {
#line 404 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 405 "SequencePathModule.cs"
#line 405 "SequencePathModule.cs"
                    int* csharp2cuda_temp_3 = &(head);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
#line 406 "SequencePathModule.cs"
                while (true)
                {
#line 406 "SequencePathModule.cs"
                    bool csharp2cuda_temp_4;
#line 406 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 406 "SequencePathModule.cs"
                        bool csharp2cuda_temp_5;
#line 406 "SequencePathModule.cs"
                        if (minimum)
                        {
#line 407 "SequencePathModule.cs"
                            int csharp2cuda_temp_6 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 407 "SequencePathModule.cs"
                            double csharp2cuda_temp_7 = (values)[csharp2cuda_temp_6];
#line 407 "SequencePathModule.cs"
                            double csharp2cuda_temp_8 = (values)[index];
#line 406 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_7) > (csharp2cuda_temp_8));
                        }
                        else
                        {
#line 408 "SequencePathModule.cs"
                            int csharp2cuda_temp_9 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 408 "SequencePathModule.cs"
                            double csharp2cuda_temp_10 = (values)[csharp2cuda_temp_9];
#line 408 "SequencePathModule.cs"
                            double csharp2cuda_temp_11 = (values)[index];
#line 406 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                        }
#line 406 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = csharp2cuda_temp_5;
                    }
                    else
                    {
#line 406 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = false;
                    }
                    if (!(csharp2cuda_temp_4))
                        break;
#line 409 "SequencePathModule.cs"
                    {
#line 410 "SequencePathModule.cs"
#line 410 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(tail);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                    }
                }
#line 412 "SequencePathModule.cs"
#line 412 "SequencePathModule.cs"
                int* csharp2cuda_temp_13 = &(tail);
#line 412 "SequencePathModule.cs"
                int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 412 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((deque)[csharp2cuda_temp_14]);
                (*(csharp2cuda_temp_15) = index);
#line 413 "SequencePathModule.cs"
                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 414 "SequencePathModule.cs"
#line 414 "SequencePathModule.cs"
                    double* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 414 "SequencePathModule.cs"
                    int csharp2cuda_temp_17 = (deque)[head];
#line 414 "SequencePathModule.cs"
                    double csharp2cuda_temp_18 = (values)[csharp2cuda_temp_17];
                    (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
                }
            }
#line 402 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 418 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const double* values,
    int count,
    int width,
    double* result)
#line 424 "SequencePathModule.cs"
{
#line 425 "SequencePathModule.cs"
    double sum = 0.0;
#line 426 "SequencePathModule.cs"
    {
#line 426 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 427 "SequencePathModule.cs"
#line 427 "SequencePathModule.cs"
            double* csharp2cuda_temp_1 = &(sum);
#line 427 "SequencePathModule.cs"
            double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 427 "SequencePathModule.cs"
            double csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __dadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 426 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 428 "SequencePathModule.cs"
#line 428 "SequencePathModule.cs"
    double* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 429 "SequencePathModule.cs"
    {
#line 429 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 430 "SequencePathModule.cs"
            {
#line 431 "SequencePathModule.cs"
#line 431 "SequencePathModule.cs"
                double* csharp2cuda_temp_6 = &(sum);
#line 431 "SequencePathModule.cs"
                double csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 431 "SequencePathModule.cs"
                double csharp2cuda_temp_8 = (values)[index];
#line 431 "SequencePathModule.cs"
                double csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __dadd_rn(csharp2cuda_temp_7, __dsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 432 "SequencePathModule.cs"
#line 432 "SequencePathModule.cs"
                double* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 429 "SequencePathModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
}

#line 66 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns)
#line 71 "SequencePathModule.cs"
{
#line 72 "SequencePathModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 73 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 73 "SequencePathModule.cs"
    if (((rows) >= (0)))
    {
#line 73 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((columns) >= (0));
    }
    else
    {
#line 73 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 73 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 73 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 73 "SequencePathModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 73 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 73 "SequencePathModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 74 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 75 "SequencePathModule.cs"
    {
#line 76 "SequencePathModule.cs"
#line 76 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 77 "SequencePathModule.cs"
#line 77 "SequencePathModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 78 "SequencePathModule.cs"
#line 78 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 78 "SequencePathModule.cs"
        int csharp2cuda_temp_5;
#line 78 "SequencePathModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 78 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 78 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 79 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 80 "SequencePathModule.cs"
#line 80 "SequencePathModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 82 "SequencePathModule.cs"
    return fits;
}

#line 51 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
#line 53 "SequencePathModule.cs"
{
#line 54 "SequencePathModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 55 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 56 "SequencePathModule.cs"
    {
#line 57 "SequencePathModule.cs"
#line 57 "SequencePathModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 58 "SequencePathModule.cs"
#line 58 "SequencePathModule.cs"
        int* csharp2cuda_temp_1 = &((output)->columns);
        (*(csharp2cuda_temp_1) = 0);
#line 59 "SequencePathModule.cs"
#line 59 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->count);
        (*(csharp2cuda_temp_2) = count);
#line 60 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 61 "SequencePathModule.cs"
#line 61 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &((output)->valid);
            (*(csharp2cuda_temp_3) = 0);
        }
    }
#line 63 "SequencePathModule.cs"
    return fits;
}