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

#line 164 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value);

#line 130 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above);

#line 105 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 149 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count);

#line 442 "SequencePathModule.cs"
__device__ void mathblocks_sequence_masked(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 254 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result);

#line 264 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset);

#line 282 "SequencePathModule.cs"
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

#line 355 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 94 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value);

#line 529 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 55 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result);

#line 211 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value);

#line 112 "SequencePathModule.cs"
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

#line 231 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced);

#line 189 "SequencePathModule.cs"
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

#line 164 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value)
#line 170 "SequencePathModule.cs"
{
#line 171 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 172 "SequencePathModule.cs"
        return false;
    }
#line 173 "SequencePathModule.cs"
    float maximum = (values)[0];
#line 174 "SequencePathModule.cs"
    float decline = 0.0f;
#line 175 "SequencePathModule.cs"
    {
#line 175 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 176 "SequencePathModule.cs"
            {
#line 178 "SequencePathModule.cs"
#line 178 "SequencePathModule.cs"
                float* csharp2cuda_temp_1 = &(maximum);
#line 178 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_maximum(maximum, csharp2cuda_temp_2));
#line 179 "SequencePathModule.cs"
                float csharp2cuda_temp_3;
#line 179 "SequencePathModule.cs"
                if ((!(relative)))
                {
#line 180 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[index];
#line 179 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fsub_rn(maximum, csharp2cuda_temp_4);
                }
                else
                {
#line 181 "SequencePathModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
#line 179 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fdiv_rn(__fsub_rn(maximum, csharp2cuda_temp_5), maximum);
                }
#line 179 "SequencePathModule.cs"
                float candidate = csharp2cuda_temp_3;
#line 182 "SequencePathModule.cs"
#line 182 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(decline);
                (*(csharp2cuda_temp_6) = mathblocks_maximum(decline, candidate));
            }
#line 175 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 184 "SequencePathModule.cs"
#line 184 "SequencePathModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = decline);
#line 185 "SequencePathModule.cs"
    return isfinite(decline);
}

#line 130 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above)
#line 136 "SequencePathModule.cs"
{
#line 137 "SequencePathModule.cs"
    int result_index = -1;
#line 138 "SequencePathModule.cs"
    {
#line 138 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 139 "SequencePathModule.cs"
            {
#line 140 "SequencePathModule.cs"
#line 140 "SequencePathModule.cs"
                bool csharp2cuda_temp_1;
#line 140 "SequencePathModule.cs"
                if (at_or_above)
                {
#line 140 "SequencePathModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 140 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_2) >= (threshold));
                }
                else
                {
#line 140 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 140 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) <= (threshold));
                }
                if (csharp2cuda_temp_1)
#line 141 "SequencePathModule.cs"
                {
#line 142 "SequencePathModule.cs"
#line 142 "SequencePathModule.cs"
                    int* csharp2cuda_temp_4 = &(result_index);
                    (*(csharp2cuda_temp_4) = index);
#line 143 "SequencePathModule.cs"
                    break;
                }
            }
#line 138 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 146 "SequencePathModule.cs"
    return ((float)(result_index));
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

#line 149 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count)
#line 153 "SequencePathModule.cs"
{
#line 154 "SequencePathModule.cs"
    int maximum = 0;
#line 155 "SequencePathModule.cs"
    int current = 0;
#line 156 "SequencePathModule.cs"
    {
#line 156 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 157 "SequencePathModule.cs"
            {
#line 158 "SequencePathModule.cs"
#line 158 "SequencePathModule.cs"
                int* csharp2cuda_temp_1 = &(current);
#line 158 "SequencePathModule.cs"
                bool csharp2cuda_temp_2 = (values)[index];
#line 158 "SequencePathModule.cs"
                int csharp2cuda_temp_3;
#line 158 "SequencePathModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 158 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_add(current, 1);
                }
                else
                {
#line 158 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = 0;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 159 "SequencePathModule.cs"
#line 159 "SequencePathModule.cs"
                int* csharp2cuda_temp_4 = &(maximum);
#line 159 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 159 "SequencePathModule.cs"
                if (((maximum) > (current)))
                {
#line 159 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = maximum;
                }
                else
                {
#line 159 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = current;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 156 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 161 "SequencePathModule.cs"
    return ((float)(maximum));
}

#line 442 "SequencePathModule.cs"
__device__ void mathblocks_sequence_masked(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 448 "SequencePathModule.cs"
{
#line 449 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 450 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 451 "SequencePathModule.cs"
    {
#line 452 "SequencePathModule.cs"
        int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 45), 2);
#line 453 "SequencePathModule.cs"
        bool sibling = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 454 "SequencePathModule.cs"
        int csharp2cuda_temp_0;
#line 454 "SequencePathModule.cs"
        if (((kind) == (3)))
        {
#line 454 "SequencePathModule.cs"
            csharp2cuda_temp_0 = 2;
        }
        else
        {
#line 454 "SequencePathModule.cs"
            bool csharp2cuda_temp_1;
#line 454 "SequencePathModule.cs"
            if (!(((kind) == (0))))
            {
#line 454 "SequencePathModule.cs"
                csharp2cuda_temp_1 = ((kind) == (2));
            }
            else
            {
#line 454 "SequencePathModule.cs"
                csharp2cuda_temp_1 = true;
            }
#line 454 "SequencePathModule.cs"
            int csharp2cuda_temp_2;
#line 454 "SequencePathModule.cs"
            if (csharp2cuda_temp_1)
            {
#line 454 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 1;
            }
            else
            {
#line 454 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 0;
            }
#line 454 "SequencePathModule.cs"
            csharp2cuda_temp_0 = csharp2cuda_temp_2;
        }
#line 454 "SequencePathModule.cs"
        int parameter_count = csharp2cuda_temp_0;
#line 455 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_3 = (inputs)[0];
#line 455 "SequencePathModule.cs"
        const MathBlockSlot* series = csharp2cuda_temp_3;
#line 456 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_4 = (inputs)[1];
#line 456 "SequencePathModule.cs"
        const MathBlockSlot* presence = csharp2cuda_temp_4;
#line 457 "SequencePathModule.cs"
        int count = (series)->count;
#line 458 "SequencePathModule.cs"
#line 458 "SequencePathModule.cs"
        bool csharp2cuda_temp_5 = mathblocks_sequence_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_5)))
        {
#line 459 "SequencePathModule.cs"
            return;
        }
#line 460 "SequencePathModule.cs"
#line 460 "SequencePathModule.cs"
        int csharp2cuda_temp_6;
#line 460 "SequencePathModule.cs"
        if (sibling)
        {
#line 460 "SequencePathModule.cs"
            csharp2cuda_temp_6 = 4;
        }
        else
        {
#line 460 "SequencePathModule.cs"
            csharp2cuda_temp_6 = 5;
        }
        if (((input_count) != (csharp2cuda_i32_add(csharp2cuda_temp_6, parameter_count))))
        {
#line 461 "SequencePathModule.cs"
#line 461 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &((output)->valid);
            (*(csharp2cuda_temp_7) = 0);
        }
#line 462 "SequencePathModule.cs"
        {
#line 462 "SequencePathModule.cs"
            int index = 0;
            while (true)
            {
#line 462 "SequencePathModule.cs"
                bool csharp2cuda_temp_9 = (output)->valid;
#line 462 "SequencePathModule.cs"
                bool csharp2cuda_temp_10;
#line 462 "SequencePathModule.cs"
                if (csharp2cuda_temp_9)
                {
#line 462 "SequencePathModule.cs"
                    csharp2cuda_temp_10 = ((index) < (input_count));
                }
                else
                {
#line 462 "SequencePathModule.cs"
                    csharp2cuda_temp_10 = false;
                }
                if (!(csharp2cuda_temp_10))
                    break;
#line 463 "SequencePathModule.cs"
                {
#line 464 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 464 "SequencePathModule.cs"
                    const MathBlockSlot* checked_input = csharp2cuda_temp_11;
#line 465 "SequencePathModule.cs"
#line 465 "SequencePathModule.cs"
                    bool csharp2cuda_temp_12 = (checked_input)->valid;
                    if ((!(csharp2cuda_temp_12)))
                    {
#line 466 "SequencePathModule.cs"
#line 466 "SequencePathModule.cs"
                        int* csharp2cuda_temp_13 = &((output)->valid);
                        (*(csharp2cuda_temp_13) = 0);
                    }
                }
#line 462 "SequencePathModule.cs"
                int* csharp2cuda_temp_8 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
            }
        }
#line 468 "SequencePathModule.cs"
#line 468 "SequencePathModule.cs"
        bool csharp2cuda_temp_14 = (output)->valid;
#line 468 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 468 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 468 "SequencePathModule.cs"
            int csharp2cuda_temp_16 = (presence)->count;
#line 468 "SequencePathModule.cs"
            csharp2cuda_temp_15 = ((csharp2cuda_temp_16) != (count));
        }
        else
        {
#line 468 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
        if (csharp2cuda_temp_15)
        {
#line 469 "SequencePathModule.cs"
#line 469 "SequencePathModule.cs"
            int* csharp2cuda_temp_17 = &((output)->valid);
            (*(csharp2cuda_temp_17) = 0);
        }
#line 470 "SequencePathModule.cs"
        float first = 0.0f;
#line 471 "SequencePathModule.cs"
        float second = 0.0f;
#line 472 "SequencePathModule.cs"
        float width_value = 0.0f;
#line 473 "SequencePathModule.cs"
        float missing_value = 0.0f;
#line 474 "SequencePathModule.cs"
        float fill = 0.0f;
#line 475 "SequencePathModule.cs"
        if ((output)->valid)
#line 476 "SequencePathModule.cs"
        {
#line 477 "SequencePathModule.cs"
            if (((parameter_count) > (0)))
#line 478 "SequencePathModule.cs"
            {
#line 479 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_18 = (inputs)[2];
#line 479 "SequencePathModule.cs"
                const MathBlockSlot* first_slot = csharp2cuda_temp_18;
#line 480 "SequencePathModule.cs"
#line 480 "SequencePathModule.cs"
                float* csharp2cuda_temp_19 = &(first);
#line 480 "SequencePathModule.cs"
                float csharp2cuda_temp_20 = (first_slot)->scalar_value;
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
            }
#line 482 "SequencePathModule.cs"
            if (((parameter_count) > (1)))
#line 483 "SequencePathModule.cs"
            {
#line 484 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_21 = (inputs)[3];
#line 484 "SequencePathModule.cs"
                const MathBlockSlot* second_slot = csharp2cuda_temp_21;
#line 485 "SequencePathModule.cs"
#line 485 "SequencePathModule.cs"
                float* csharp2cuda_temp_22 = &(second);
#line 485 "SequencePathModule.cs"
                float csharp2cuda_temp_23 = (second_slot)->scalar_value;
                (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
            }
#line 487 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_24 = (inputs)[csharp2cuda_i32_add(2, parameter_count)];
#line 487 "SequencePathModule.cs"
            const MathBlockSlot* width_slot = csharp2cuda_temp_24;
#line 488 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_add(3, parameter_count)];
#line 488 "SequencePathModule.cs"
            const MathBlockSlot* missing_slot = csharp2cuda_temp_25;
#line 489 "SequencePathModule.cs"
#line 489 "SequencePathModule.cs"
            float* csharp2cuda_temp_26 = &(width_value);
#line 489 "SequencePathModule.cs"
            float csharp2cuda_temp_27 = (width_slot)->scalar_value;
            (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
#line 490 "SequencePathModule.cs"
#line 490 "SequencePathModule.cs"
            float* csharp2cuda_temp_28 = &(missing_value);
#line 490 "SequencePathModule.cs"
            float csharp2cuda_temp_29 = (missing_slot)->scalar_value;
            (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 491 "SequencePathModule.cs"
            if ((!(sibling)))
#line 492 "SequencePathModule.cs"
            {
#line 493 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_30 = (inputs)[csharp2cuda_i32_add(4, parameter_count)];
#line 493 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_30;
#line 494 "SequencePathModule.cs"
#line 494 "SequencePathModule.cs"
                float* csharp2cuda_temp_31 = &(fill);
#line 494 "SequencePathModule.cs"
                float csharp2cuda_temp_32 = (fill_slot)->scalar_value;
                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
            }
#line 496 "SequencePathModule.cs"
#line 496 "SequencePathModule.cs"
            bool csharp2cuda_temp_33;
#line 496 "SequencePathModule.cs"
            if (((kind) == (0)))
            {
#line 496 "SequencePathModule.cs"
                bool csharp2cuda_temp_34;
#line 496 "SequencePathModule.cs"
                if (((first) > (0.0f)))
                {
#line 496 "SequencePathModule.cs"
                    csharp2cuda_temp_34 = ((first) <= (1.0f));
                }
                else
                {
#line 496 "SequencePathModule.cs"
                    csharp2cuda_temp_34 = false;
                }
#line 496 "SequencePathModule.cs"
                csharp2cuda_temp_33 = (!(csharp2cuda_temp_34));
            }
            else
            {
#line 496 "SequencePathModule.cs"
                csharp2cuda_temp_33 = false;
            }
            if (csharp2cuda_temp_33)
            {
#line 497 "SequencePathModule.cs"
#line 497 "SequencePathModule.cs"
                int* csharp2cuda_temp_35 = &((output)->valid);
                (*(csharp2cuda_temp_35) = 0);
            }
#line 498 "SequencePathModule.cs"
#line 498 "SequencePathModule.cs"
            bool csharp2cuda_temp_36;
#line 498 "SequencePathModule.cs"
            if (((kind) == (3)))
            {
#line 498 "SequencePathModule.cs"
                csharp2cuda_temp_36 = (!(((first) < (second))));
            }
            else
            {
#line 498 "SequencePathModule.cs"
                csharp2cuda_temp_36 = false;
            }
            if (csharp2cuda_temp_36)
            {
#line 499 "SequencePathModule.cs"
#line 499 "SequencePathModule.cs"
                int* csharp2cuda_temp_37 = &((output)->valid);
                (*(csharp2cuda_temp_37) = 0);
            }
#line 500 "SequencePathModule.cs"
#line 500 "SequencePathModule.cs"
            bool csharp2cuda_temp_38;
#line 500 "SequencePathModule.cs"
            if (!((!(((__fsub_rn(width_value, width_value)) == (0.0f))))))
            {
#line 500 "SequencePathModule.cs"
                csharp2cuda_temp_38 = (!(((width_value) >= (1.0f))));
            }
            else
            {
#line 500 "SequencePathModule.cs"
                csharp2cuda_temp_38 = true;
            }
#line 500 "SequencePathModule.cs"
            bool csharp2cuda_temp_39;
#line 500 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_38))
            {
#line 500 "SequencePathModule.cs"
                csharp2cuda_temp_39 = ((width_value) != (truncf(width_value)));
            }
            else
            {
#line 500 "SequencePathModule.cs"
                csharp2cuda_temp_39 = true;
            }
            if (csharp2cuda_temp_39)
            {
#line 501 "SequencePathModule.cs"
#line 501 "SequencePathModule.cs"
                int* csharp2cuda_temp_40 = &((output)->valid);
                (*(csharp2cuda_temp_40) = 0);
            }
#line 502 "SequencePathModule.cs"
#line 502 "SequencePathModule.cs"
            bool csharp2cuda_temp_41;
#line 502 "SequencePathModule.cs"
            if (!((!(((missing_value) >= (0.0f))))))
            {
#line 502 "SequencePathModule.cs"
                csharp2cuda_temp_41 = ((missing_value) != (truncf(missing_value)));
            }
            else
            {
#line 502 "SequencePathModule.cs"
                csharp2cuda_temp_41 = true;
            }
#line 502 "SequencePathModule.cs"
            bool csharp2cuda_temp_42;
#line 502 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_41))
            {
#line 502 "SequencePathModule.cs"
                csharp2cuda_temp_42 = (!(((missing_value) < (width_value))));
            }
            else
            {
#line 502 "SequencePathModule.cs"
                csharp2cuda_temp_42 = true;
            }
            if (csharp2cuda_temp_42)
            {
#line 503 "SequencePathModule.cs"
#line 503 "SequencePathModule.cs"
                int* csharp2cuda_temp_43 = &((output)->valid);
                (*(csharp2cuda_temp_43) = 0);
            }
        }
#line 505 "SequencePathModule.cs"
        if ((output)->valid)
#line 506 "SequencePathModule.cs"
        {
#line 507 "SequencePathModule.cs"
            int csharp2cuda_temp_44;
#line 507 "SequencePathModule.cs"
            if (((width_value) < (__fadd_rn(((float)(count)), 1.0f))))
            {
#line 507 "SequencePathModule.cs"
                csharp2cuda_temp_44 = csharp2cuda_f64_to_i32(width_value);
            }
            else
            {
#line 507 "SequencePathModule.cs"
                csharp2cuda_temp_44 = csharp2cuda_i32_add(count, 1);
            }
#line 507 "SequencePathModule.cs"
            int width = csharp2cuda_temp_44;
#line 508 "SequencePathModule.cs"
            int csharp2cuda_temp_45;
#line 508 "SequencePathModule.cs"
            if (((missing_value) < (((float)(count)))))
            {
#line 508 "SequencePathModule.cs"
                csharp2cuda_temp_45 = csharp2cuda_f64_to_i32(missing_value);
            }
            else
            {
#line 508 "SequencePathModule.cs"
                csharp2cuda_temp_45 = count;
            }
#line 508 "SequencePathModule.cs"
            int missing = csharp2cuda_temp_45;
#line 511 "SequencePathModule.cs"
            int csharp2cuda_temp_46;
#line 511 "SequencePathModule.cs"
            if (sibling)
            {
#line 511 "SequencePathModule.cs"
                csharp2cuda_temp_46 = 1;
            }
            else
            {
#line 511 "SequencePathModule.cs"
                csharp2cuda_temp_46 = 0;
            }
#line 512 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_47 = (series)->data_pointer;
#line 513 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_48 = (presence)->data_pointer;
#line 520 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_49 = (output)->scratch_pointer;
#line 521 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_50 = (output)->data_pointer;
#line 522 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_51 = (output)->data_pointer;
#line 509 "SequencePathModule.cs"
            int masked_finite = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Expanding_e39840e81377067f(kind, csharp2cuda_temp_46, ((float*)(csharp2cuda_temp_47)), ((int*)(csharp2cuda_temp_48)), count, first, second, width, missing, fill, ((float*)(csharp2cuda_temp_49)), ((float*)(csharp2cuda_temp_50)), ((int*)(csharp2cuda_temp_51)));
#line 523 "SequencePathModule.cs"
            if (((masked_finite) == (0)))
            {
#line 524 "SequencePathModule.cs"
#line 524 "SequencePathModule.cs"
                int* csharp2cuda_temp_52 = &((output)->valid);
                (*(csharp2cuda_temp_52) = 0);
            }
        }
    }
}

#line 254 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result)
#line 256 "SequencePathModule.cs"
{
#line 257 "SequencePathModule.cs"
#line 257 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 257 "SequencePathModule.cs"
    if (!(((value) != (truncf(value)))))
    {
#line 257 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 257 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 257 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 257 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 257 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((value) < ((-(2.1474836E+09f))));
    }
    else
    {
#line 257 "SequencePathModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 258 "SequencePathModule.cs"
        return false;
    }
#line 259 "SequencePathModule.cs"
#line 259 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 260 "SequencePathModule.cs"
    return true;
}

#line 264 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset)
#line 270 "SequencePathModule.cs"
{
#line 271 "SequencePathModule.cs"
    long long target = csharp2cuda_i64_add(((long long)(row)), offset);
#line 272 "SequencePathModule.cs"
#line 272 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 272 "SequencePathModule.cs"
    if (!(((target) < (((long long)(0))))))
    {
#line 272 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((target) >= (((long long)(count))));
    }
    else
    {
#line 272 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 273 "SequencePathModule.cs"
        return false;
    }
#line 274 "SequencePathModule.cs"
    if (((offset) < (((long long)(0)))))
    {
#line 275 "SequencePathModule.cs"
#line 275 "SequencePathModule.cs"
        float csharp2cuda_temp_1 = (counts)[row];
        return ((csharp2cuda_temp_1) >= (((float)(csharp2cuda_i64_neg(offset)))));
    }
#line 276 "SequencePathModule.cs"
#line 276 "SequencePathModule.cs"
    float csharp2cuda_temp_2 = (counts)[csharp2cuda_i32_from_bits(target)];
    return ((csharp2cuda_temp_2) >= (((float)(offset))));
}

#line 282 "SequencePathModule.cs"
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
#line 294 "SequencePathModule.cs"
{
#line 295 "SequencePathModule.cs"
#line 295 "SequencePathModule.cs"
    float* csharp2cuda_temp_0 = result;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 296 "SequencePathModule.cs"
    if (((kind) == (0)))
#line 297 "SequencePathModule.cs"
    {
#line 298 "SequencePathModule.cs"
        {
#line 298 "SequencePathModule.cs"
            long long offset = ((long long)(start));
            while (true)
            {
                if (!(((offset) <= (((long long)(end))))))
                    break;
#line 299 "SequencePathModule.cs"
                {
#line 300 "SequencePathModule.cs"
#line 300 "SequencePathModule.cs"
                    bool csharp2cuda_temp_2 = mathblocks_sequence_offset_reachable(counts, count, row, offset);
                    if ((!(csharp2cuda_temp_2)))
                    {
#line 301 "SequencePathModule.cs"
                        return false;
                    }
#line 302 "SequencePathModule.cs"
                    int target = csharp2cuda_i32_from_bits(csharp2cuda_i64_add(((long long)(row)), offset));
#line 303 "SequencePathModule.cs"
#line 303 "SequencePathModule.cs"
                    bool csharp2cuda_temp_3 = (values_valid)[target];
                    if ((!(csharp2cuda_temp_3)))
                    {
#line 304 "SequencePathModule.cs"
                        return false;
                    }
#line 305 "SequencePathModule.cs"
#line 305 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[target];
                    if (((csharp2cuda_temp_4) != (0.0f)))
#line 306 "SequencePathModule.cs"
                    {
#line 307 "SequencePathModule.cs"
#line 307 "SequencePathModule.cs"
                        float* csharp2cuda_temp_5 = result;
                        (*(csharp2cuda_temp_5) = ((float)(offset)));
#line 308 "SequencePathModule.cs"
                        return true;
                    }
                }
#line 298 "SequencePathModule.cs"
                long long* csharp2cuda_temp_1 = &(offset);
                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 311 "SequencePathModule.cs"
#line 311 "SequencePathModule.cs"
        float* csharp2cuda_temp_6 = result;
        (*(csharp2cuda_temp_6) = no_match);
#line 312 "SequencePathModule.cs"
        return true;
    }
#line 314 "SequencePathModule.cs"
    long long before = 0LL;
#line 315 "SequencePathModule.cs"
    if (((start) < (0)))
    {
#line 316 "SequencePathModule.cs"
#line 316 "SequencePathModule.cs"
        long long* csharp2cuda_temp_7 = &(before);
        (*(csharp2cuda_temp_7) = csharp2cuda_i64_neg(((long long)(start))));
    }
#line 317 "SequencePathModule.cs"
    long long after = 0LL;
#line 318 "SequencePathModule.cs"
    if (((end) > (0)))
    {
#line 319 "SequencePathModule.cs"
#line 319 "SequencePathModule.cs"
        long long* csharp2cuda_temp_8 = &(after);
        (*(csharp2cuda_temp_8) = ((long long)(end)));
    }
#line 320 "SequencePathModule.cs"
#line 320 "SequencePathModule.cs"
    bool csharp2cuda_temp_9;
#line 320 "SequencePathModule.cs"
    if (!(((csharp2cuda_i64_add(((long long)(row)), ((long long)(start)))) < (((long long)(0))))))
    {
#line 320 "SequencePathModule.cs"
        float csharp2cuda_temp_10 = (counts)[row];
#line 320 "SequencePathModule.cs"
        csharp2cuda_temp_9 = ((csharp2cuda_temp_10) < (((float)(before))));
    }
    else
    {
#line 320 "SequencePathModule.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
    {
#line 321 "SequencePathModule.cs"
        return false;
    }
#line 322 "SequencePathModule.cs"
    long long last = csharp2cuda_i64_add(((long long)(row)), after);
#line 323 "SequencePathModule.cs"
#line 323 "SequencePathModule.cs"
    bool csharp2cuda_temp_11;
#line 323 "SequencePathModule.cs"
    if (!(((last) >= (((long long)(count))))))
    {
#line 323 "SequencePathModule.cs"
        float csharp2cuda_temp_12 = (counts)[csharp2cuda_i32_from_bits(last)];
#line 323 "SequencePathModule.cs"
        csharp2cuda_temp_11 = ((csharp2cuda_temp_12) < (((float)(after))));
    }
    else
    {
#line 323 "SequencePathModule.cs"
        csharp2cuda_temp_11 = true;
    }
    if (csharp2cuda_temp_11)
    {
#line 324 "SequencePathModule.cs"
        return false;
    }
#line 325 "SequencePathModule.cs"
    long long first = csharp2cuda_i64_add(((long long)(row)), ((long long)(start)));
#line 326 "SequencePathModule.cs"
    float accumulator = 0.0f;
#line 327 "SequencePathModule.cs"
    {
#line 327 "SequencePathModule.cs"
        long long index = first;
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i64_add(((long long)(row)), ((long long)(end)))))))
                break;
#line 328 "SequencePathModule.cs"
            {
#line 329 "SequencePathModule.cs"
#line 329 "SequencePathModule.cs"
                bool csharp2cuda_temp_14 = (values_valid)[csharp2cuda_i32_from_bits(index)];
                if ((!(csharp2cuda_temp_14)))
                {
#line 330 "SequencePathModule.cs"
                    return false;
                }
#line 331 "SequencePathModule.cs"
                if (((kind) == (1)))
#line 332 "SequencePathModule.cs"
                {
#line 333 "SequencePathModule.cs"
#line 333 "SequencePathModule.cs"
                    float* csharp2cuda_temp_15 = &(accumulator);
#line 333 "SequencePathModule.cs"
                    float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 333 "SequencePathModule.cs"
                    float csharp2cuda_temp_17 = (values)[csharp2cuda_i32_from_bits(index)];
                    (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 334 "SequencePathModule.cs"
                    if ((!(isfinite(accumulator))))
                    {
#line 335 "SequencePathModule.cs"
                        return false;
                    }
                }
                else
                {
#line 337 "SequencePathModule.cs"
                    if (((index) == (first)))
#line 338 "SequencePathModule.cs"
                    {
#line 339 "SequencePathModule.cs"
#line 339 "SequencePathModule.cs"
                        float* csharp2cuda_temp_18 = &(accumulator);
#line 339 "SequencePathModule.cs"
                        float csharp2cuda_temp_19 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                    }
                    else
#line 342 "SequencePathModule.cs"
                    {
#line 343 "SequencePathModule.cs"
#line 343 "SequencePathModule.cs"
                        float* csharp2cuda_temp_20 = &(accumulator);
#line 343 "SequencePathModule.cs"
                        float csharp2cuda_temp_21 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_20) = csharp2cuda_f32_maximum(accumulator, csharp2cuda_temp_21));
                    }
                }
            }
#line 327 "SequencePathModule.cs"
            long long* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 346 "SequencePathModule.cs"
#line 346 "SequencePathModule.cs"
    float* csharp2cuda_temp_22 = result;
    (*(csharp2cuda_temp_22) = accumulator);
#line 347 "SequencePathModule.cs"
    return true;
}

#line 355 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 361 "SequencePathModule.cs"
{
#line 362 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 363 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0 = (inputs)[0];
#line 363 "SequencePathModule.cs"
    const MathBlockSlot* series = csharp2cuda_temp_0;
#line 364 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1 = (inputs)[1];
#line 364 "SequencePathModule.cs"
    const MathBlockSlot* flags = csharp2cuda_temp_1;
#line 365 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2 = (inputs)[2];
#line 365 "SequencePathModule.cs"
    const MathBlockSlot* counts_slot = csharp2cuda_temp_2;
#line 366 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_3 = (inputs)[3];
#line 366 "SequencePathModule.cs"
    const MathBlockSlot* start_slot = csharp2cuda_temp_3;
#line 367 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_4 = (inputs)[4];
#line 367 "SequencePathModule.cs"
    const MathBlockSlot* end_slot = csharp2cuda_temp_4;
#line 368 "SequencePathModule.cs"
    int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 37), 2);
#line 369 "SequencePathModule.cs"
    bool validity = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 370 "SequencePathModule.cs"
    int start = 0;
#line 371 "SequencePathModule.cs"
    int end = 0;
#line 372 "SequencePathModule.cs"
    float csharp2cuda_temp_5 = (start_slot)->scalar_value;
#line 372 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &(start);
#line 372 "SequencePathModule.cs"
    bool offsets_valid = mathblocks_sequence_offset(csharp2cuda_temp_5, csharp2cuda_temp_6);
#line 373 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 374 "SequencePathModule.cs"
#line 374 "SequencePathModule.cs"
        bool* csharp2cuda_temp_7 = &(offsets_valid);
#line 374 "SequencePathModule.cs"
        float csharp2cuda_temp_8 = (end_slot)->scalar_value;
#line 374 "SequencePathModule.cs"
        int* csharp2cuda_temp_9 = &(end);
#line 374 "SequencePathModule.cs"
        bool csharp2cuda_temp_10 = mathblocks_sequence_offset(csharp2cuda_temp_8, csharp2cuda_temp_9);
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_10);
    }
#line 375 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 376 "SequencePathModule.cs"
#line 376 "SequencePathModule.cs"
        bool* csharp2cuda_temp_11 = &(offsets_valid);
        (*(csharp2cuda_temp_11) = ((start) <= (end)));
    }
#line 377 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 378 "SequencePathModule.cs"
    {
#line 379 "SequencePathModule.cs"
#line 379 "SequencePathModule.cs"
        int* csharp2cuda_temp_12 = &((output)->valid);
#line 379 "SequencePathModule.cs"
        bool csharp2cuda_temp_13 = (series)->valid;
#line 379 "SequencePathModule.cs"
        bool csharp2cuda_temp_14;
#line 379 "SequencePathModule.cs"
        if (csharp2cuda_temp_13)
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_14 = (flags)->valid;
        }
        else
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_14 = false;
        }
#line 379 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 379 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_15 = (counts_slot)->valid;
        }
        else
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
#line 379 "SequencePathModule.cs"
        bool csharp2cuda_temp_16;
#line 379 "SequencePathModule.cs"
        if (csharp2cuda_temp_15)
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_16 = (start_slot)->valid;
        }
        else
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_16 = false;
        }
#line 379 "SequencePathModule.cs"
        bool csharp2cuda_temp_17;
#line 379 "SequencePathModule.cs"
        if (csharp2cuda_temp_16)
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_17 = (end_slot)->valid;
        }
        else
        {
#line 379 "SequencePathModule.cs"
            csharp2cuda_temp_17 = false;
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_17);
#line 380 "SequencePathModule.cs"
        {
#line 380 "SequencePathModule.cs"
            int index = 5;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 381 "SequencePathModule.cs"
                {
#line 382 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_19 = (inputs)[index];
#line 382 "SequencePathModule.cs"
                    const MathBlockSlot* extra = csharp2cuda_temp_19;
#line 383 "SequencePathModule.cs"
#line 383 "SequencePathModule.cs"
                    int* csharp2cuda_temp_20 = &((output)->valid);
#line 383 "SequencePathModule.cs"
                    bool csharp2cuda_temp_21 = (output)->valid;
#line 383 "SequencePathModule.cs"
                    bool csharp2cuda_temp_22;
#line 383 "SequencePathModule.cs"
                    if (csharp2cuda_temp_21)
                    {
#line 383 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = (extra)->valid;
                    }
                    else
                    {
#line 383 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = false;
                    }
                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_22);
                }
#line 380 "SequencePathModule.cs"
                int* csharp2cuda_temp_18 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
            }
        }
    }
#line 386 "SequencePathModule.cs"
#line 386 "SequencePathModule.cs"
    int csharp2cuda_temp_23 = (series)->count;
#line 386 "SequencePathModule.cs"
    bool csharp2cuda_temp_24 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_23);
    if ((!(csharp2cuda_temp_24)))
    {
#line 387 "SequencePathModule.cs"
        return;
    }
#line 388 "SequencePathModule.cs"
#line 388 "SequencePathModule.cs"
    bool csharp2cuda_temp_25;
#line 388 "SequencePathModule.cs"
    if (((thread) == (0)))
    {
#line 388 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (flags)->count;
#line 388 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (series)->count;
#line 388 "SequencePathModule.cs"
        bool csharp2cuda_temp_28;
#line 388 "SequencePathModule.cs"
        if (!(((csharp2cuda_temp_26) != (csharp2cuda_temp_27))))
        {
#line 388 "SequencePathModule.cs"
            int csharp2cuda_temp_29 = (counts_slot)->count;
#line 388 "SequencePathModule.cs"
            int csharp2cuda_temp_30 = (series)->count;
#line 388 "SequencePathModule.cs"
            csharp2cuda_temp_28 = ((csharp2cuda_temp_29) != (csharp2cuda_temp_30));
        }
        else
        {
#line 388 "SequencePathModule.cs"
            csharp2cuda_temp_28 = true;
        }
#line 388 "SequencePathModule.cs"
        bool csharp2cuda_temp_31;
#line 388 "SequencePathModule.cs"
        if (!(csharp2cuda_temp_28))
        {
#line 388 "SequencePathModule.cs"
            csharp2cuda_temp_31 = (!(offsets_valid));
        }
        else
        {
#line 388 "SequencePathModule.cs"
            csharp2cuda_temp_31 = true;
        }
#line 388 "SequencePathModule.cs"
        csharp2cuda_temp_25 = csharp2cuda_temp_31;
    }
    else
    {
#line 388 "SequencePathModule.cs"
        csharp2cuda_temp_25 = false;
    }
    if (csharp2cuda_temp_25)
    {
#line 389 "SequencePathModule.cs"
#line 389 "SequencePathModule.cs"
        int* csharp2cuda_temp_32 = &((output)->valid);
        (*(csharp2cuda_temp_32) = 0);
    }
#line 390 "SequencePathModule.cs"
    __syncthreads();
#line 391 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_33 = (series)->data_pointer;
#line 391 "SequencePathModule.cs"
    const float* values = ((float*)(csharp2cuda_temp_33));
#line 392 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_34 = (flags)->data_pointer;
#line 392 "SequencePathModule.cs"
    const int* values_valid = ((int*)(csharp2cuda_temp_34));
#line 393 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_35 = (counts_slot)->data_pointer;
#line 393 "SequencePathModule.cs"
    const float* counts = ((float*)(csharp2cuda_temp_35));
#line 394 "SequencePathModule.cs"
    {
#line 394 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
#line 394 "SequencePathModule.cs"
            bool csharp2cuda_temp_38 = (output)->valid;
#line 394 "SequencePathModule.cs"
            bool csharp2cuda_temp_39;
#line 394 "SequencePathModule.cs"
            if (csharp2cuda_temp_38)
            {
#line 394 "SequencePathModule.cs"
                int csharp2cuda_temp_40 = (series)->count;
#line 394 "SequencePathModule.cs"
                csharp2cuda_temp_39 = ((index) < (csharp2cuda_temp_40));
            }
            else
            {
#line 394 "SequencePathModule.cs"
                csharp2cuda_temp_39 = false;
            }
            if (!(csharp2cuda_temp_39))
                break;
#line 395 "SequencePathModule.cs"
            {
#line 396 "SequencePathModule.cs"
#line 396 "SequencePathModule.cs"
                float csharp2cuda_temp_41 = (counts)[index];
#line 396 "SequencePathModule.cs"
                bool csharp2cuda_temp_42;
#line 396 "SequencePathModule.cs"
                if (!((!(((csharp2cuda_temp_41) >= (0.0f))))))
                {
#line 396 "SequencePathModule.cs"
                    float csharp2cuda_temp_43 = (counts)[index];
#line 396 "SequencePathModule.cs"
                    float csharp2cuda_temp_44 = (counts)[index];
#line 396 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (truncf(csharp2cuda_temp_44)));
                }
                else
                {
#line 396 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = true;
                }
                if (csharp2cuda_temp_42)
                {
#line 397 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 394 "SequencePathModule.cs"
            int* csharp2cuda_temp_36 = &(index);
#line 394 "SequencePathModule.cs"
            int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
            (*(csharp2cuda_temp_36) = csharp2cuda_i32_add(csharp2cuda_temp_37, blockDim.x));
        }
    }
#line 399 "SequencePathModule.cs"
    __syncthreads();
#line 400 "SequencePathModule.cs"
#line 400 "SequencePathModule.cs"
    bool csharp2cuda_temp_45 = (output)->valid;
    if ((!(csharp2cuda_temp_45)))
    {
#line 401 "SequencePathModule.cs"
        return;
    }
#line 403 "SequencePathModule.cs"
    float no_match = 0.0f;
#line 404 "SequencePathModule.cs"
    float fill = 0.0f;
#line 405 "SequencePathModule.cs"
    if ((!(validity)))
#line 406 "SequencePathModule.cs"
    {
#line 407 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_46 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 407 "SequencePathModule.cs"
        const MathBlockSlot* fill_slot = csharp2cuda_temp_46;
#line 408 "SequencePathModule.cs"
#line 408 "SequencePathModule.cs"
        float* csharp2cuda_temp_47 = &(fill);
#line 408 "SequencePathModule.cs"
        float csharp2cuda_temp_48 = (fill_slot)->scalar_value;
        (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 409 "SequencePathModule.cs"
        if (((kind) == (0)))
#line 410 "SequencePathModule.cs"
        {
#line 411 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_49 = (inputs)[5];
#line 411 "SequencePathModule.cs"
            const MathBlockSlot* no_match_slot = csharp2cuda_temp_49;
#line 412 "SequencePathModule.cs"
#line 412 "SequencePathModule.cs"
            float* csharp2cuda_temp_50 = &(no_match);
#line 412 "SequencePathModule.cs"
            float csharp2cuda_temp_51 = (no_match_slot)->scalar_value;
            (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
        }
    }
#line 415 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_52 = (output)->data_pointer;
#line 415 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_52));
#line 416 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_53 = (output)->data_pointer;
#line 416 "SequencePathModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_53));
#line 417 "SequencePathModule.cs"
    {
#line 417 "SequencePathModule.cs"
        int row = thread;
        while (true)
        {
#line 417 "SequencePathModule.cs"
            int csharp2cuda_temp_56 = (series)->count;
            if (!(((row) < (csharp2cuda_temp_56))))
                break;
#line 418 "SequencePathModule.cs"
            {
#line 419 "SequencePathModule.cs"
                float value = 0.0f;
#line 421 "SequencePathModule.cs"
                int csharp2cuda_temp_57 = (series)->count;
#line 421 "SequencePathModule.cs"
                float* csharp2cuda_temp_58 = &(value);
#line 420 "SequencePathModule.cs"
                bool row_valid = mathblocks_sequence_offset_row(kind, values, values_valid, counts, csharp2cuda_temp_57, row, start, end, no_match, csharp2cuda_temp_58);
#line 422 "SequencePathModule.cs"
                if (validity)
                {
#line 423 "SequencePathModule.cs"
#line 423 "SequencePathModule.cs"
                    int* csharp2cuda_temp_59 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_59) = row_valid);
                }
                else
                {
#line 425 "SequencePathModule.cs"
#line 425 "SequencePathModule.cs"
                    float* csharp2cuda_temp_60 = &((result)[row]);
#line 425 "SequencePathModule.cs"
                    float csharp2cuda_temp_61;
#line 425 "SequencePathModule.cs"
                    if (row_valid)
                    {
#line 425 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = value;
                    }
                    else
                    {
#line 425 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = fill;
                    }
                    (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
                }
            }
#line 417 "SequencePathModule.cs"
            int* csharp2cuda_temp_54 = &(row);
#line 417 "SequencePathModule.cs"
            int csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
            (*(csharp2cuda_temp_54) = csharp2cuda_i32_add(csharp2cuda_temp_55, blockDim.x));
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

#line 529 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 535 "SequencePathModule.cs"
{
#line 536 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 537 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 537 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 537 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 537 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 537 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 538 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 538 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 538 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 538 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 538 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 539 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 539 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 539 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 539 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 539 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 540 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 541 "SequencePathModule.cs"
    {
#line 542 "SequencePathModule.cs"
#line 542 "SequencePathModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 543 "SequencePathModule.cs"
#line 543 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 544 "SequencePathModule.cs"
#line 544 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 545 "SequencePathModule.cs"
#line 545 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 546 "SequencePathModule.cs"
#line 546 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 546 "SequencePathModule.cs"
        bool csharp2cuda_temp_8;
#line 546 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 546 "SequencePathModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 546 "SequencePathModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 547 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 548 "SequencePathModule.cs"
#line 548 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 548 "SequencePathModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 548 "SequencePathModule.cs"
            bool csharp2cuda_temp_11;
#line 548 "SequencePathModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 548 "SequencePathModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 548 "SequencePathModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 549 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 550 "SequencePathModule.cs"
#line 550 "SequencePathModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 550 "SequencePathModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 550 "SequencePathModule.cs"
            bool csharp2cuda_temp_14;
#line 550 "SequencePathModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 550 "SequencePathModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 550 "SequencePathModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 552 "SequencePathModule.cs"
    __syncthreads();
#line 553 "SequencePathModule.cs"
#line 553 "SequencePathModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 554 "SequencePathModule.cs"
        return;
    }
#line 556 "SequencePathModule.cs"
    float* csharp2cuda_temp_16;
#line 556 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 556 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 556 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 556 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 556 "SequencePathModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 557 "SequencePathModule.cs"
    float* csharp2cuda_temp_18;
#line 557 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 557 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 557 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 557 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 557 "SequencePathModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 558 "SequencePathModule.cs"
    int* csharp2cuda_temp_20;
#line 558 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 558 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 558 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_21 = (first)->data_pointer;
#line 558 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 558 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_20;
#line 559 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 559 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 560 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 560 "SequencePathModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 566 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 567 "SequencePathModule.cs"
    {
#line 568 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 568 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (second)->count;
#line 568 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_24, csharp2cuda_temp_25), 1);
#line 569 "SequencePathModule.cs"
#line 569 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (first)->count;
#line 569 "SequencePathModule.cs"
        bool csharp2cuda_temp_27;
#line 569 "SequencePathModule.cs"
        if (((csharp2cuda_temp_26) > (0)))
        {
#line 569 "SequencePathModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 569 "SequencePathModule.cs"
            csharp2cuda_temp_27 = ((csharp2cuda_temp_28) > (0));
        }
        else
        {
#line 569 "SequencePathModule.cs"
            csharp2cuda_temp_27 = false;
        }
#line 569 "SequencePathModule.cs"
        bool csharp2cuda_temp_29;
#line 569 "SequencePathModule.cs"
        if (csharp2cuda_temp_27)
        {
#line 569 "SequencePathModule.cs"
            csharp2cuda_temp_29 = mathblocks_result_fits(output, ((long long)(convolution_count)));
        }
        else
        {
#line 569 "SequencePathModule.cs"
            csharp2cuda_temp_29 = false;
        }
        if (csharp2cuda_temp_29)
#line 570 "SequencePathModule.cs"
        {
#line 571 "SequencePathModule.cs"
            {
#line 571 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 572 "SequencePathModule.cs"
                    {
#line 573 "SequencePathModule.cs"
                        int csharp2cuda_temp_32 = (second)->count;
#line 573 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_32, 1));
#line 574 "SequencePathModule.cs"
                        int csharp2cuda_temp_33;
#line 574 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 574 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = low;
                        }
                        else
                        {
#line 574 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = 0;
                        }
#line 574 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_33;
#line 575 "SequencePathModule.cs"
                        int csharp2cuda_temp_34 = (first)->count;
#line 575 "SequencePathModule.cs"
                        int csharp2cuda_temp_35;
#line 575 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_34, 1))))
                        {
#line 575 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = output_index;
                        }
                        else
                        {
#line 575 "SequencePathModule.cs"
                            int csharp2cuda_temp_36 = (first)->count;
#line 575 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = csharp2cuda_i32_sub(csharp2cuda_temp_36, 1);
                        }
#line 575 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_35;
#line 576 "SequencePathModule.cs"
                        float sum = 0.0f;
#line 577 "SequencePathModule.cs"
                        {
#line 577 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 578 "SequencePathModule.cs"
#line 578 "SequencePathModule.cs"
                                float* csharp2cuda_temp_38 = &(sum);
#line 578 "SequencePathModule.cs"
                                float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
#line 578 "SequencePathModule.cs"
                                float csharp2cuda_temp_40 = (a)[left];
#line 578 "SequencePathModule.cs"
                                float csharp2cuda_temp_41 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_38) = __fadd_rn(csharp2cuda_temp_39, __fmul_rn(csharp2cuda_temp_40, csharp2cuda_temp_41)));
#line 577 "SequencePathModule.cs"
                                int* csharp2cuda_temp_37 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
                            }
                        }
#line 579 "SequencePathModule.cs"
#line 579 "SequencePathModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[output_index]);
                        (*(csharp2cuda_temp_42) = sum);
                    }
#line 571 "SequencePathModule.cs"
                    int* csharp2cuda_temp_30 = &(output_index);
#line 571 "SequencePathModule.cs"
                    int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, blockDim.x));
                }
            }
        }
#line 582 "SequencePathModule.cs"
        __syncthreads();
    }
#line 585 "SequencePathModule.cs"
    switch (opcode)
    {
#line 587 "SequencePathModule.cs"
        case 0:
#line 588 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 589 "SequencePathModule.cs"
            {
#line 590 "SequencePathModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
#line 590 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (second)->count;
#line 590 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_43, csharp2cuda_temp_44), 1);
#line 591 "SequencePathModule.cs"
#line 591 "SequencePathModule.cs"
                bool csharp2cuda_temp_45 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_45)))
                {
#line 592 "SequencePathModule.cs"
                    break;
                }
#line 593 "SequencePathModule.cs"
#line 593 "SequencePathModule.cs"
                int csharp2cuda_temp_46 = (first)->count;
#line 593 "SequencePathModule.cs"
                bool csharp2cuda_temp_47;
#line 593 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_46) <= (0))))
                {
#line 593 "SequencePathModule.cs"
                    int csharp2cuda_temp_48 = (second)->count;
#line 593 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = ((csharp2cuda_temp_48) <= (0));
                }
                else
                {
#line 593 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = true;
                }
                if (csharp2cuda_temp_47)
                {
#line 594 "SequencePathModule.cs"
#line 594 "SequencePathModule.cs"
                    int* csharp2cuda_temp_49 = &((output)->valid);
                    (*(csharp2cuda_temp_49) = 0);
                }
#line 598 "SequencePathModule.cs"
                bool finite = true;
#line 599 "SequencePathModule.cs"
                {
#line 599 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 599 "SequencePathModule.cs"
                        bool csharp2cuda_temp_51 = (output)->valid;
#line 599 "SequencePathModule.cs"
                        bool csharp2cuda_temp_52;
#line 599 "SequencePathModule.cs"
                        if (csharp2cuda_temp_51)
                        {
#line 599 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = ((index) < (count));
                        }
                        else
                        {
#line 599 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = false;
                        }
                        if (!(csharp2cuda_temp_52))
                            break;
#line 600 "SequencePathModule.cs"
#line 600 "SequencePathModule.cs"
                        float csharp2cuda_temp_53 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_53))))
                        {
#line 601 "SequencePathModule.cs"
#line 601 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_54 = &(finite);
                            (*(csharp2cuda_temp_54) = false);
                        }
#line 599 "SequencePathModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 602 "SequencePathModule.cs"
                if (finite)
                {
#line 603 "SequencePathModule.cs"
                    break;
                }
#line 604 "SequencePathModule.cs"
                {
#line 604 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 604 "SequencePathModule.cs"
                        bool csharp2cuda_temp_56 = (output)->valid;
#line 604 "SequencePathModule.cs"
                        bool csharp2cuda_temp_57;
#line 604 "SequencePathModule.cs"
                        if (csharp2cuda_temp_56)
                        {
#line 604 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = ((index) < (count));
                        }
                        else
                        {
#line 604 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = false;
                        }
                        if (!(csharp2cuda_temp_57))
                            break;
#line 605 "SequencePathModule.cs"
#line 605 "SequencePathModule.cs"
                        float* csharp2cuda_temp_58 = &((result)[index]);
                        (*(csharp2cuda_temp_58) = 0.0f);
#line 604 "SequencePathModule.cs"
                        int* csharp2cuda_temp_55 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                    }
                }
#line 606 "SequencePathModule.cs"
                {
#line 606 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 606 "SequencePathModule.cs"
                        bool csharp2cuda_temp_60 = (output)->valid;
#line 606 "SequencePathModule.cs"
                        bool csharp2cuda_temp_61;
#line 606 "SequencePathModule.cs"
                        if (csharp2cuda_temp_60)
                        {
#line 606 "SequencePathModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
#line 606 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = ((left) < (csharp2cuda_temp_62));
                        }
                        else
                        {
#line 606 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = false;
                        }
                        if (!(csharp2cuda_temp_61))
                            break;
#line 607 "SequencePathModule.cs"
                        {
#line 608 "SequencePathModule.cs"
                            {
#line 608 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 608 "SequencePathModule.cs"
                                    int csharp2cuda_temp_64 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_64))))
                                        break;
#line 609 "SequencePathModule.cs"
                                    {
#line 610 "SequencePathModule.cs"
#line 610 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_65 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 610 "SequencePathModule.cs"
                                        float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
#line 610 "SequencePathModule.cs"
                                        float csharp2cuda_temp_67 = (a)[left];
#line 610 "SequencePathModule.cs"
                                        float csharp2cuda_temp_68 = (b)[right];
                                        (*(csharp2cuda_temp_65) = __fadd_rn(csharp2cuda_temp_66, __fmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68)));
#line 611 "SequencePathModule.cs"
#line 611 "SequencePathModule.cs"
                                        float csharp2cuda_temp_69 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_69))))
                                        {
#line 612 "SequencePathModule.cs"
#line 612 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_70 = &((output)->valid);
                                            (*(csharp2cuda_temp_70) = 0);
                                        }
                                    }
#line 608 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_63 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_63));
                                }
                            }
                        }
#line 606 "SequencePathModule.cs"
                        int* csharp2cuda_temp_59 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
            }
#line 616 "SequencePathModule.cs"
            break;
#line 617 "SequencePathModule.cs"
        case 1:
#line 618 "SequencePathModule.cs"
            {
#line 619 "SequencePathModule.cs"
                int lag = 0;
#line 620 "SequencePathModule.cs"
#line 620 "SequencePathModule.cs"
                float csharp2cuda_temp_71 = (second)->scalar_value;
#line 620 "SequencePathModule.cs"
                int* csharp2cuda_temp_72 = &(lag);
#line 620 "SequencePathModule.cs"
                bool csharp2cuda_temp_73 = mathblocks_sequence_positive_integer(csharp2cuda_temp_71, csharp2cuda_temp_72);
#line 620 "SequencePathModule.cs"
                bool csharp2cuda_temp_74;
#line 620 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_73))))
                {
#line 620 "SequencePathModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 620 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = ((lag) >= (csharp2cuda_temp_75));
                }
                else
                {
#line 620 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = true;
                }
                if (csharp2cuda_temp_74)
#line 621 "SequencePathModule.cs"
                {
#line 622 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 622 "SequencePathModule.cs"
#line 622 "SequencePathModule.cs"
                        int* csharp2cuda_temp_76 = &((output)->valid);
                        (*(csharp2cuda_temp_76) = 0);
                    }
#line 623 "SequencePathModule.cs"
                    break;
                }
#line 625 "SequencePathModule.cs"
#line 625 "SequencePathModule.cs"
                int csharp2cuda_temp_77 = (first)->count;
#line 625 "SequencePathModule.cs"
                bool csharp2cuda_temp_78 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_77, lag));
                if ((!(csharp2cuda_temp_78)))
                {
#line 626 "SequencePathModule.cs"
                    break;
                }
#line 627 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 627 "SequencePathModule.cs"
#line 627 "SequencePathModule.cs"
                    float* csharp2cuda_temp_79 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_79) = ((float)(lag)));
                }
#line 628 "SequencePathModule.cs"
                __syncthreads();
#line 629 "SequencePathModule.cs"
                {
#line 629 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 629 "SequencePathModule.cs"
                        bool csharp2cuda_temp_82 = (output)->valid;
#line 629 "SequencePathModule.cs"
                        bool csharp2cuda_temp_83;
#line 629 "SequencePathModule.cs"
                        if (csharp2cuda_temp_82)
                        {
#line 629 "SequencePathModule.cs"
                            int csharp2cuda_temp_84 = (output)->count;
#line 629 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = ((index) < (csharp2cuda_temp_84));
                        }
                        else
                        {
#line 629 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = false;
                        }
                        if (!(csharp2cuda_temp_83))
                            break;
#line 630 "SequencePathModule.cs"
                        {
#line 631 "SequencePathModule.cs"
#line 631 "SequencePathModule.cs"
                            float* csharp2cuda_temp_85 = &((result)[index]);
#line 631 "SequencePathModule.cs"
                            float csharp2cuda_temp_86 = (a)[csharp2cuda_i32_add(index, lag)];
#line 631 "SequencePathModule.cs"
                            float csharp2cuda_temp_87 = (a)[index];
                            (*(csharp2cuda_temp_85) = __fsub_rn(csharp2cuda_temp_86, csharp2cuda_temp_87));
#line 632 "SequencePathModule.cs"
#line 632 "SequencePathModule.cs"
                            float csharp2cuda_temp_88 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_88))))
                            {
#line 632 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 629 "SequencePathModule.cs"
                        int* csharp2cuda_temp_80 = &(index);
#line 629 "SequencePathModule.cs"
                        int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                        (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, blockDim.x));
                    }
                }
#line 634 "SequencePathModule.cs"
                break;
            }
#line 636 "SequencePathModule.cs"
        case 2:
#line 637 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 638 "SequencePathModule.cs"
            {
#line 639 "SequencePathModule.cs"
                float alpha = (second)->scalar_value;
#line 640 "SequencePathModule.cs"
#line 640 "SequencePathModule.cs"
                int csharp2cuda_temp_89 = (first)->count;
#line 640 "SequencePathModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_89);
                if ((!(csharp2cuda_temp_90)))
                {
#line 641 "SequencePathModule.cs"
                    break;
                }
#line 642 "SequencePathModule.cs"
#line 642 "SequencePathModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 642 "SequencePathModule.cs"
                bool csharp2cuda_temp_92;
#line 642 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_91) <= (0))))
                {
#line 642 "SequencePathModule.cs"
                    bool csharp2cuda_temp_93;
#line 642 "SequencePathModule.cs"
                    if (((alpha) > (0.0f)))
                    {
#line 642 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = ((alpha) <= (1.0f));
                    }
                    else
                    {
#line 642 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
#line 642 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = (!(csharp2cuda_temp_93));
                }
                else
                {
#line 642 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
                {
#line 643 "SequencePathModule.cs"
#line 643 "SequencePathModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
                }
#line 644 "SequencePathModule.cs"
                if ((output)->valid)
#line 645 "SequencePathModule.cs"
                {
#line 646 "SequencePathModule.cs"
#line 646 "SequencePathModule.cs"
                    float* csharp2cuda_temp_95 = &((result)[0]);
#line 646 "SequencePathModule.cs"
                    float csharp2cuda_temp_96 = (a)[0];
                    (*(csharp2cuda_temp_95) = csharp2cuda_temp_96);
#line 647 "SequencePathModule.cs"
                    {
#line 647 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 647 "SequencePathModule.cs"
                            int csharp2cuda_temp_98 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_98))))
                                break;
#line 648 "SequencePathModule.cs"
                            {
#line 649 "SequencePathModule.cs"
#line 649 "SequencePathModule.cs"
                                float* csharp2cuda_temp_99 = &((result)[index]);
#line 649 "SequencePathModule.cs"
                                float csharp2cuda_temp_100 = (a)[index];
#line 649 "SequencePathModule.cs"
                                float csharp2cuda_temp_101 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_99) = __fadd_rn(__fmul_rn(alpha, csharp2cuda_temp_100), __fmul_rn(__fsub_rn(1.0f, alpha), csharp2cuda_temp_101)));
#line 650 "SequencePathModule.cs"
#line 650 "SequencePathModule.cs"
                                float csharp2cuda_temp_102 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_102))))
                                {
#line 651 "SequencePathModule.cs"
#line 651 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_103 = &((output)->valid);
                                    (*(csharp2cuda_temp_103) = 0);
                                }
                            }
#line 647 "SequencePathModule.cs"
                            int* csharp2cuda_temp_97 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
                        }
                    }
                }
            }
#line 655 "SequencePathModule.cs"
            break;
#line 656 "SequencePathModule.cs"
        case 3:
        case 6:
#line 658 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 659 "SequencePathModule.cs"
            {
#line 660 "SequencePathModule.cs"
                int width = 0;
#line 661 "SequencePathModule.cs"
#line 661 "SequencePathModule.cs"
                float csharp2cuda_temp_104 = (second)->scalar_value;
#line 661 "SequencePathModule.cs"
                int* csharp2cuda_temp_105 = &(width);
#line 661 "SequencePathModule.cs"
                bool csharp2cuda_temp_106 = mathblocks_sequence_positive_integer(csharp2cuda_temp_104, csharp2cuda_temp_105);
#line 661 "SequencePathModule.cs"
                bool csharp2cuda_temp_107;
#line 661 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_106))))
                {
#line 662 "SequencePathModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 661 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = ((width) > (csharp2cuda_temp_108));
                }
                else
                {
#line 661 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = true;
                }
#line 661 "SequencePathModule.cs"
                bool csharp2cuda_temp_109;
#line 661 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_107))
                {
#line 661 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 661 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = true;
                }
                if (csharp2cuda_temp_109)
#line 663 "SequencePathModule.cs"
                {
#line 664 "SequencePathModule.cs"
#line 664 "SequencePathModule.cs"
                    int* csharp2cuda_temp_110 = &((output)->valid);
                    (*(csharp2cuda_temp_110) = 0);
                }
                else
#line 667 "SequencePathModule.cs"
                {
#line 668 "SequencePathModule.cs"
#line 668 "SequencePathModule.cs"
                    int csharp2cuda_temp_111 = (first)->count;
#line 668 "SequencePathModule.cs"
                    bool csharp2cuda_temp_112 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_111, width), 1));
                    if ((!(csharp2cuda_temp_112)))
                    {
#line 669 "SequencePathModule.cs"
                        break;
                    }
#line 670 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 671 "SequencePathModule.cs"
                    int head = 0;
#line 672 "SequencePathModule.cs"
                    int tail = 0;
#line 673 "SequencePathModule.cs"
                    {
#line 673 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 673 "SequencePathModule.cs"
                            int csharp2cuda_temp_114 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_114))))
                                break;
#line 674 "SequencePathModule.cs"
                            {
#line 675 "SequencePathModule.cs"
                                while (true)
                                {
#line 675 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_115;
#line 675 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 675 "SequencePathModule.cs"
                                        int csharp2cuda_temp_116 = (deque)[head];
#line 675 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = ((csharp2cuda_temp_116) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 675 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = false;
                                    }
                                    if (!(csharp2cuda_temp_115))
                                        break;
#line 676 "SequencePathModule.cs"
#line 676 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_117 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_117));
                                }
#line 677 "SequencePathModule.cs"
                                while (true)
                                {
#line 677 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_118;
#line 677 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 677 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_119;
#line 677 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 678 "SequencePathModule.cs"
                                            int csharp2cuda_temp_120 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 678 "SequencePathModule.cs"
                                            float csharp2cuda_temp_121 = (a)[csharp2cuda_temp_120];
#line 678 "SequencePathModule.cs"
                                            float csharp2cuda_temp_122 = (a)[index];
#line 677 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_121) >= (csharp2cuda_temp_122));
                                        }
                                        else
                                        {
#line 679 "SequencePathModule.cs"
                                            int csharp2cuda_temp_123 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 679 "SequencePathModule.cs"
                                            float csharp2cuda_temp_124 = (a)[csharp2cuda_temp_123];
#line 679 "SequencePathModule.cs"
                                            float csharp2cuda_temp_125 = (a)[index];
#line 677 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_124) <= (csharp2cuda_temp_125));
                                        }
#line 677 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = csharp2cuda_temp_119;
                                    }
                                    else
                                    {
#line 677 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = false;
                                    }
                                    if (!(csharp2cuda_temp_118))
                                        break;
#line 680 "SequencePathModule.cs"
                                    {
#line 681 "SequencePathModule.cs"
#line 681 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_126 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_126));
                                    }
                                }
#line 683 "SequencePathModule.cs"
#line 683 "SequencePathModule.cs"
                                int* csharp2cuda_temp_127 = &(tail);
#line 683 "SequencePathModule.cs"
                                int csharp2cuda_temp_128 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
#line 683 "SequencePathModule.cs"
                                int* csharp2cuda_temp_129 = &((deque)[csharp2cuda_temp_128]);
                                (*(csharp2cuda_temp_129) = index);
#line 684 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 685 "SequencePathModule.cs"
#line 685 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_130 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 685 "SequencePathModule.cs"
                                    int csharp2cuda_temp_131 = (deque)[head];
#line 685 "SequencePathModule.cs"
                                    float csharp2cuda_temp_132 = (a)[csharp2cuda_temp_131];
                                    (*(csharp2cuda_temp_130) = csharp2cuda_temp_132);
                                }
                            }
#line 673 "SequencePathModule.cs"
                            int* csharp2cuda_temp_113 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                        }
                    }
                }
            }
#line 689 "SequencePathModule.cs"
            break;
#line 690 "SequencePathModule.cs"
        case 4:
        case 9:
#line 692 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 693 "SequencePathModule.cs"
            {
#line 694 "SequencePathModule.cs"
                int width = 0;
#line 695 "SequencePathModule.cs"
#line 695 "SequencePathModule.cs"
                float csharp2cuda_temp_133 = (second)->scalar_value;
#line 695 "SequencePathModule.cs"
                int* csharp2cuda_temp_134 = &(width);
#line 695 "SequencePathModule.cs"
                bool csharp2cuda_temp_135 = mathblocks_sequence_positive_integer(csharp2cuda_temp_133, csharp2cuda_temp_134);
#line 695 "SequencePathModule.cs"
                bool csharp2cuda_temp_136;
#line 695 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_135))))
                {
#line 695 "SequencePathModule.cs"
                    int csharp2cuda_temp_137 = (first)->count;
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = ((width) > (csharp2cuda_temp_137));
                }
                else
                {
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = true;
                }
                if (csharp2cuda_temp_136)
#line 696 "SequencePathModule.cs"
                {
#line 697 "SequencePathModule.cs"
#line 697 "SequencePathModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
                }
                else
#line 700 "SequencePathModule.cs"
                {
#line 701 "SequencePathModule.cs"
#line 701 "SequencePathModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 701 "SequencePathModule.cs"
                    bool csharp2cuda_temp_140 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_139, width), 1));
                    if ((!(csharp2cuda_temp_140)))
                    {
#line 702 "SequencePathModule.cs"
                        break;
                    }
#line 703 "SequencePathModule.cs"
#line 703 "SequencePathModule.cs"
                    int csharp2cuda_temp_141 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_141, width, result);
#line 704 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 705 "SequencePathModule.cs"
                    {
#line 706 "SequencePathModule.cs"
                        float scale = __fdiv_rn(1.0f, ((float)(width)));
#line 707 "SequencePathModule.cs"
                        {
#line 707 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 707 "SequencePathModule.cs"
                                int csharp2cuda_temp_143 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_143))))
                                    break;
#line 708 "SequencePathModule.cs"
#line 708 "SequencePathModule.cs"
                                float* csharp2cuda_temp_144 = &((result)[index]);
#line 708 "SequencePathModule.cs"
                                float csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
                                (*(csharp2cuda_temp_144) = __fmul_rn(csharp2cuda_temp_145, scale));
#line 707 "SequencePathModule.cs"
                                int* csharp2cuda_temp_142 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                            }
                        }
                    }
#line 710 "SequencePathModule.cs"
                    {
#line 710 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 710 "SequencePathModule.cs"
                            int csharp2cuda_temp_147 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_147))))
                                break;
#line 711 "SequencePathModule.cs"
#line 711 "SequencePathModule.cs"
                            float csharp2cuda_temp_148 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_148))))
                            {
#line 711 "SequencePathModule.cs"
#line 711 "SequencePathModule.cs"
                                int* csharp2cuda_temp_149 = &((output)->valid);
                                (*(csharp2cuda_temp_149) = 0);
                            }
#line 710 "SequencePathModule.cs"
                            int* csharp2cuda_temp_146 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
                        }
                    }
                }
            }
#line 714 "SequencePathModule.cs"
            break;
#line 715 "SequencePathModule.cs"
        case 8:
        case 10:
#line 717 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 718 "SequencePathModule.cs"
            {
#line 719 "SequencePathModule.cs"
                int width = 0;
#line 720 "SequencePathModule.cs"
#line 720 "SequencePathModule.cs"
                float csharp2cuda_temp_150 = (second)->scalar_value;
#line 720 "SequencePathModule.cs"
                int* csharp2cuda_temp_151 = &(width);
#line 720 "SequencePathModule.cs"
                bool csharp2cuda_temp_152 = mathblocks_sequence_positive_integer(csharp2cuda_temp_150, csharp2cuda_temp_151);
#line 720 "SequencePathModule.cs"
                bool csharp2cuda_temp_153;
#line 720 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_152))))
                {
#line 720 "SequencePathModule.cs"
                    int csharp2cuda_temp_154 = (first)->count;
#line 720 "SequencePathModule.cs"
                    csharp2cuda_temp_153 = ((width) > (csharp2cuda_temp_154));
                }
                else
                {
#line 720 "SequencePathModule.cs"
                    csharp2cuda_temp_153 = true;
                }
                if (csharp2cuda_temp_153)
#line 721 "SequencePathModule.cs"
                {
#line 722 "SequencePathModule.cs"
#line 722 "SequencePathModule.cs"
                    int* csharp2cuda_temp_155 = &((output)->valid);
                    (*(csharp2cuda_temp_155) = 0);
                }
                else
#line 725 "SequencePathModule.cs"
                {
#line 726 "SequencePathModule.cs"
#line 726 "SequencePathModule.cs"
                    int csharp2cuda_temp_156 = (first)->count;
#line 726 "SequencePathModule.cs"
                    bool csharp2cuda_temp_157 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_156, width), 1));
                    if ((!(csharp2cuda_temp_157)))
                    {
#line 727 "SequencePathModule.cs"
                        break;
                    }
#line 728 "SequencePathModule.cs"
                    {
#line 728 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 728 "SequencePathModule.cs"
                            int csharp2cuda_temp_159 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_159))))
                                break;
#line 729 "SequencePathModule.cs"
                            {
#line 730 "SequencePathModule.cs"
                                float largest = 0.0f;
#line 731 "SequencePathModule.cs"
                                {
#line 731 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 732 "SequencePathModule.cs"
                                        {
#line 733 "SequencePathModule.cs"
                                            float csharp2cuda_temp_161 = (a)[csharp2cuda_i32_add(start, index)];
#line 733 "SequencePathModule.cs"
                                            float magnitude = fabsf(csharp2cuda_temp_161);
#line 734 "SequencePathModule.cs"
#line 734 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_162;
#line 734 "SequencePathModule.cs"
                                            if (!(((magnitude) > (largest))))
                                            {
#line 734 "SequencePathModule.cs"
                                                csharp2cuda_temp_162 = isnan(magnitude);
                                            }
                                            else
                                            {
#line 734 "SequencePathModule.cs"
                                                csharp2cuda_temp_162 = true;
                                            }
                                            if (csharp2cuda_temp_162)
                                            {
#line 735 "SequencePathModule.cs"
#line 735 "SequencePathModule.cs"
                                                float* csharp2cuda_temp_163 = &(largest);
                                                (*(csharp2cuda_temp_163) = magnitude);
                                            }
                                        }
#line 731 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_160 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                                    }
                                }
#line 737 "SequencePathModule.cs"
                                float scale = mathblocks_square_scale(largest, 16);
#line 738 "SequencePathModule.cs"
                                float mean = 0.0f;
#line 739 "SequencePathModule.cs"
                                {
#line 739 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 740 "SequencePathModule.cs"
#line 740 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_165 = &(mean);
#line 740 "SequencePathModule.cs"
                                        float csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
#line 740 "SequencePathModule.cs"
                                        float csharp2cuda_temp_167 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_165) = __fadd_rn(csharp2cuda_temp_166, __fmul_rn(csharp2cuda_temp_167, scale)));
#line 739 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_164 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
                                    }
                                }
#line 741 "SequencePathModule.cs"
#line 741 "SequencePathModule.cs"
                                float* csharp2cuda_temp_168 = &(mean);
#line 741 "SequencePathModule.cs"
                                float csharp2cuda_temp_169 = *(csharp2cuda_temp_168);
                                (*(csharp2cuda_temp_168) = __fdiv_rn(csharp2cuda_temp_169, ((float)(width))));
#line 742 "SequencePathModule.cs"
                                float sum_squares = 0.0f;
#line 743 "SequencePathModule.cs"
                                {
#line 743 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 744 "SequencePathModule.cs"
                                        {
#line 745 "SequencePathModule.cs"
                                            float csharp2cuda_temp_171 = (a)[csharp2cuda_i32_add(start, index)];
#line 745 "SequencePathModule.cs"
                                            float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_171, scale), mean);
#line 746 "SequencePathModule.cs"
#line 746 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_172 = &(sum_squares);
#line 746 "SequencePathModule.cs"
                                            float csharp2cuda_temp_173 = *(csharp2cuda_temp_172);
                                            (*(csharp2cuda_temp_172) = __fadd_rn(csharp2cuda_temp_173, __fmul_rn(difference, difference)));
                                        }
#line 743 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_170 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
                                    }
                                }
#line 748 "SequencePathModule.cs"
                                float csharp2cuda_temp_174 = __fdiv_rn(sum_squares, ((float)(width)));
#line 748 "SequencePathModule.cs"
                                float deviation = __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_174), scale);
#line 749 "SequencePathModule.cs"
#line 749 "SequencePathModule.cs"
                                float* csharp2cuda_temp_175 = &((result)[start]);
#line 749 "SequencePathModule.cs"
                                float csharp2cuda_temp_176;
#line 749 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 749 "SequencePathModule.cs"
                                    csharp2cuda_temp_176 = deviation;
                                }
                                else
                                {
#line 749 "SequencePathModule.cs"
                                    csharp2cuda_temp_176 = __fmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_175) = csharp2cuda_temp_176);
#line 750 "SequencePathModule.cs"
#line 750 "SequencePathModule.cs"
                                float csharp2cuda_temp_177 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_177))))
                                {
#line 751 "SequencePathModule.cs"
#line 751 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_178 = &((output)->valid);
                                    (*(csharp2cuda_temp_178) = 0);
                                }
                            }
#line 728 "SequencePathModule.cs"
                            int* csharp2cuda_temp_158 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                        }
                    }
                }
            }
#line 755 "SequencePathModule.cs"
            break;
#line 756 "SequencePathModule.cs"
        case 11:
#line 757 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 758 "SequencePathModule.cs"
            {
#line 759 "SequencePathModule.cs"
#line 759 "SequencePathModule.cs"
                int csharp2cuda_temp_179 = (first)->count;
#line 759 "SequencePathModule.cs"
                bool csharp2cuda_temp_180 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_179);
                if ((!(csharp2cuda_temp_180)))
                {
#line 760 "SequencePathModule.cs"
                    break;
                }
#line 761 "SequencePathModule.cs"
#line 761 "SequencePathModule.cs"
                int csharp2cuda_temp_181 = (first)->count;
#line 761 "SequencePathModule.cs"
                bool csharp2cuda_temp_182;
#line 761 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_181)))))
                {
#line 761 "SequencePathModule.cs"
                    csharp2cuda_temp_182 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 761 "SequencePathModule.cs"
                    csharp2cuda_temp_182 = true;
                }
                if (csharp2cuda_temp_182)
#line 762 "SequencePathModule.cs"
                {
#line 763 "SequencePathModule.cs"
#line 763 "SequencePathModule.cs"
                    int* csharp2cuda_temp_183 = &((output)->valid);
                    (*(csharp2cuda_temp_183) = 0);
                }
                else
#line 766 "SequencePathModule.cs"
                {
#line 767 "SequencePathModule.cs"
                    {
#line 767 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 767 "SequencePathModule.cs"
                            int csharp2cuda_temp_185 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_185))))
                                break;
#line 768 "SequencePathModule.cs"
#line 768 "SequencePathModule.cs"
                            float* csharp2cuda_temp_186 = &((result)[index]);
#line 768 "SequencePathModule.cs"
                            float csharp2cuda_temp_187 = (a)[index];
                            (*(csharp2cuda_temp_186) = csharp2cuda_temp_187);
#line 767 "SequencePathModule.cs"
                            int* csharp2cuda_temp_184 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_184));
                        }
                    }
#line 769 "SequencePathModule.cs"
                    int length = (first)->count;
#line 770 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(2.0f));
#line 771 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 772 "SequencePathModule.cs"
                        {
#line 773 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 774 "SequencePathModule.cs"
                            {
#line 774 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 775 "SequencePathModule.cs"
                                    {
#line 776 "SequencePathModule.cs"
#line 776 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_189 = &((scratch)[index]);
#line 776 "SequencePathModule.cs"
                                        float csharp2cuda_temp_190 = (result)[csharp2cuda_i32_mul(2, index)];
#line 776 "SequencePathModule.cs"
                                        float csharp2cuda_temp_191 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_189) = __fmul_rn(__fadd_rn(csharp2cuda_temp_190, csharp2cuda_temp_191), scale));
#line 777 "SequencePathModule.cs"
#line 777 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_192 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 777 "SequencePathModule.cs"
                                        float csharp2cuda_temp_193 = (result)[csharp2cuda_i32_mul(2, index)];
#line 777 "SequencePathModule.cs"
                                        float csharp2cuda_temp_194 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_192) = __fmul_rn(__fsub_rn(csharp2cuda_temp_193, csharp2cuda_temp_194), scale));
                                    }
#line 774 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_188 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
                                }
                            }
#line 779 "SequencePathModule.cs"
                            {
#line 779 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 780 "SequencePathModule.cs"
#line 780 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_196 = &((result)[index]);
#line 780 "SequencePathModule.cs"
                                    float csharp2cuda_temp_197 = (scratch)[index];
                                    (*(csharp2cuda_temp_196) = csharp2cuda_temp_197);
#line 779 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_195 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_195));
                                }
                            }
#line 781 "SequencePathModule.cs"
#line 781 "SequencePathModule.cs"
                            int* csharp2cuda_temp_198 = &(length);
                            (*(csharp2cuda_temp_198) = half);
                        }
                    }
#line 783 "SequencePathModule.cs"
                    {
#line 783 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 783 "SequencePathModule.cs"
                            int csharp2cuda_temp_200 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_200))))
                                break;
#line 784 "SequencePathModule.cs"
#line 784 "SequencePathModule.cs"
                            float csharp2cuda_temp_201 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_201))))
                            {
#line 784 "SequencePathModule.cs"
#line 784 "SequencePathModule.cs"
                                int* csharp2cuda_temp_202 = &((output)->valid);
                                (*(csharp2cuda_temp_202) = 0);
                            }
#line 783 "SequencePathModule.cs"
                            int* csharp2cuda_temp_199 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_199));
                        }
                    }
                }
            }
#line 787 "SequencePathModule.cs"
            break;
#line 788 "SequencePathModule.cs"
        case 12:
#line 789 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 790 "SequencePathModule.cs"
            {
#line 791 "SequencePathModule.cs"
#line 791 "SequencePathModule.cs"
                int csharp2cuda_temp_203 = (first)->count;
#line 791 "SequencePathModule.cs"
                bool csharp2cuda_temp_204 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_203);
                if ((!(csharp2cuda_temp_204)))
                {
#line 792 "SequencePathModule.cs"
                    break;
                }
#line 793 "SequencePathModule.cs"
#line 793 "SequencePathModule.cs"
                int csharp2cuda_temp_205 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_205))))
#line 794 "SequencePathModule.cs"
                {
#line 795 "SequencePathModule.cs"
#line 795 "SequencePathModule.cs"
                    int* csharp2cuda_temp_206 = &((output)->valid);
                    (*(csharp2cuda_temp_206) = 0);
                }
                else
#line 798 "SequencePathModule.cs"
                {
#line 799 "SequencePathModule.cs"
                    {
#line 799 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 799 "SequencePathModule.cs"
                            int csharp2cuda_temp_208 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_208))))
                                break;
#line 800 "SequencePathModule.cs"
#line 800 "SequencePathModule.cs"
                            float* csharp2cuda_temp_209 = &((result)[index]);
#line 800 "SequencePathModule.cs"
                            float csharp2cuda_temp_210 = (a)[index];
                            (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
#line 799 "SequencePathModule.cs"
                            int* csharp2cuda_temp_207 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_207));
                        }
                    }
#line 801 "SequencePathModule.cs"
                    {
#line 801 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 801 "SequencePathModule.cs"
                            int csharp2cuda_temp_213 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_213))))
                                break;
#line 802 "SequencePathModule.cs"
                            {
#line 803 "SequencePathModule.cs"
                                {
#line 803 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 803 "SequencePathModule.cs"
                                        int csharp2cuda_temp_216 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_216))))
                                            break;
#line 804 "SequencePathModule.cs"
                                        {
#line 805 "SequencePathModule.cs"
                                            {
#line 805 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 806 "SequencePathModule.cs"
                                                    {
#line 807 "SequencePathModule.cs"
                                                        float left = (result)[csharp2cuda_i32_add(start, offset)];
#line 808 "SequencePathModule.cs"
                                                        float right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 809 "SequencePathModule.cs"
#line 809 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_218 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_218) = __fadd_rn(left, right));
#line 810 "SequencePathModule.cs"
#line 810 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_219 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_219) = __fsub_rn(left, right));
                                                    }
#line 805 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_217 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                                                }
                                            }
                                        }
#line 803 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_214 = &(start);
#line 803 "SequencePathModule.cs"
                                        int csharp2cuda_temp_215 = *(csharp2cuda_temp_214);
                                        (*(csharp2cuda_temp_214) = csharp2cuda_i32_add(csharp2cuda_temp_215, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 801 "SequencePathModule.cs"
                            int* csharp2cuda_temp_211 = &(width);
#line 801 "SequencePathModule.cs"
                            int csharp2cuda_temp_212 = *(csharp2cuda_temp_211);
                            (*(csharp2cuda_temp_211) = csharp2cuda_i32_mul(csharp2cuda_temp_212, 2));
                        }
                    }
#line 814 "SequencePathModule.cs"
                    int csharp2cuda_temp_220 = (first)->count;
#line 814 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(((float)(csharp2cuda_temp_220))));
#line 815 "SequencePathModule.cs"
                    {
#line 815 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 815 "SequencePathModule.cs"
                            int csharp2cuda_temp_222 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_222))))
                                break;
#line 816 "SequencePathModule.cs"
                            {
#line 817 "SequencePathModule.cs"
#line 817 "SequencePathModule.cs"
                                float* csharp2cuda_temp_223 = &((result)[index]);
#line 817 "SequencePathModule.cs"
                                float csharp2cuda_temp_224 = *(csharp2cuda_temp_223);
                                (*(csharp2cuda_temp_223) = __fmul_rn(csharp2cuda_temp_224, scale));
#line 818 "SequencePathModule.cs"
#line 818 "SequencePathModule.cs"
                                float csharp2cuda_temp_225 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_225))))
                                {
#line 818 "SequencePathModule.cs"
#line 818 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_226 = &((output)->valid);
                                    (*(csharp2cuda_temp_226) = 0);
                                }
                            }
#line 815 "SequencePathModule.cs"
                            int* csharp2cuda_temp_221 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_221));
                        }
                    }
                }
            }
#line 822 "SequencePathModule.cs"
            break;
#line 823 "SequencePathModule.cs"
        case 13:
#line 824 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 825 "SequencePathModule.cs"
            {
#line 826 "SequencePathModule.cs"
#line 826 "SequencePathModule.cs"
                int csharp2cuda_temp_227 = (first)->count;
#line 826 "SequencePathModule.cs"
                bool csharp2cuda_temp_228 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_227);
                if ((!(csharp2cuda_temp_228)))
                {
#line 827 "SequencePathModule.cs"
                    break;
                }
#line 828 "SequencePathModule.cs"
                float sum = 0.0f;
#line 829 "SequencePathModule.cs"
                {
#line 829 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 829 "SequencePathModule.cs"
                        int csharp2cuda_temp_230 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_230))))
                            break;
#line 830 "SequencePathModule.cs"
                        {
#line 831 "SequencePathModule.cs"
#line 831 "SequencePathModule.cs"
                            float* csharp2cuda_temp_231 = &(sum);
#line 831 "SequencePathModule.cs"
                            float csharp2cuda_temp_232 = *(csharp2cuda_temp_231);
#line 831 "SequencePathModule.cs"
                            float csharp2cuda_temp_233 = (a)[index];
#line 831 "SequencePathModule.cs"
                            float csharp2cuda_temp_234 = (second)->scalar_value;
                            (*(csharp2cuda_temp_231) = __fadd_rn(csharp2cuda_temp_232, __fsub_rn(csharp2cuda_temp_233, csharp2cuda_temp_234)));
#line 832 "SequencePathModule.cs"
#line 832 "SequencePathModule.cs"
                            float* csharp2cuda_temp_235 = &((result)[index]);
                            (*(csharp2cuda_temp_235) = sum);
#line 833 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 834 "SequencePathModule.cs"
#line 834 "SequencePathModule.cs"
                                int* csharp2cuda_temp_236 = &((output)->valid);
                                (*(csharp2cuda_temp_236) = 0);
                            }
                        }
#line 829 "SequencePathModule.cs"
                        int* csharp2cuda_temp_229 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
                    }
                }
            }
#line 837 "SequencePathModule.cs"
            break;
#line 838 "SequencePathModule.cs"
        case 14:
#line 839 "SequencePathModule.cs"
            {
#line 840 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 841 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 842 "SequencePathModule.cs"
#line 842 "SequencePathModule.cs"
                bool csharp2cuda_temp_237;
#line 842 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 842 "SequencePathModule.cs"
                    csharp2cuda_temp_237 = ((columns_count) <= (0));
                }
                else
                {
#line 842 "SequencePathModule.cs"
                    csharp2cuda_temp_237 = true;
                }
#line 842 "SequencePathModule.cs"
                bool csharp2cuda_temp_238;
#line 842 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_237))
                {
#line 842 "SequencePathModule.cs"
                    csharp2cuda_temp_238 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 842 "SequencePathModule.cs"
                    csharp2cuda_temp_238 = true;
                }
                if (csharp2cuda_temp_238)
#line 843 "SequencePathModule.cs"
                {
#line 844 "SequencePathModule.cs"
                    __syncthreads();
#line 845 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 846 "SequencePathModule.cs"
#line 846 "SequencePathModule.cs"
                        int* csharp2cuda_temp_239 = &((output)->valid);
                        (*(csharp2cuda_temp_239) = 0);
                    }
#line 847 "SequencePathModule.cs"
                    break;
                }
#line 850 "SequencePathModule.cs"
                float* diagonal_even = scratch;
#line 851 "SequencePathModule.cs"
                float* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 852 "SequencePathModule.cs"
                {
#line 852 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 853 "SequencePathModule.cs"
                        {
#line 854 "SequencePathModule.cs"
                            float* csharp2cuda_temp_241;
#line 854 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 854 "SequencePathModule.cs"
                                csharp2cuda_temp_241 = diagonal_even;
                            }
                            else
                            {
#line 854 "SequencePathModule.cs"
                                csharp2cuda_temp_241 = diagonal_odd;
                            }
#line 854 "SequencePathModule.cs"
                            float* older = csharp2cuda_temp_241;
#line 855 "SequencePathModule.cs"
                            float* csharp2cuda_temp_242;
#line 855 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 855 "SequencePathModule.cs"
                                csharp2cuda_temp_242 = diagonal_odd;
                            }
                            else
                            {
#line 855 "SequencePathModule.cs"
                                csharp2cuda_temp_242 = diagonal_even;
                            }
#line 855 "SequencePathModule.cs"
                            float* newer = csharp2cuda_temp_242;
#line 856 "SequencePathModule.cs"
                            int csharp2cuda_temp_243;
#line 856 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 856 "SequencePathModule.cs"
                                csharp2cuda_temp_243 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 856 "SequencePathModule.cs"
                                csharp2cuda_temp_243 = 1;
                            }
#line 856 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_243;
#line 857 "SequencePathModule.cs"
                            int csharp2cuda_temp_244;
#line 857 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 857 "SequencePathModule.cs"
                                csharp2cuda_temp_244 = columns_count;
                            }
                            else
                            {
#line 857 "SequencePathModule.cs"
                                csharp2cuda_temp_244 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 857 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_244;
#line 858 "SequencePathModule.cs"
                            {
#line 858 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 859 "SequencePathModule.cs"
                                    {
#line 860 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 861 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 862 "SequencePathModule.cs"
                                        float value = 0.0f;
#line 863 "SequencePathModule.cs"
                                        if (active)
#line 864 "SequencePathModule.cs"
                                        {
#line 865 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 866 "SequencePathModule.cs"
                                            float csharp2cuda_temp_247;
#line 866 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 866 "SequencePathModule.cs"
                                                csharp2cuda_temp_247 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 866 "SequencePathModule.cs"
                                                csharp2cuda_temp_247 = (newer)[right];
                                            }
#line 866 "SequencePathModule.cs"
                                            float above = csharp2cuda_temp_247;
#line 867 "SequencePathModule.cs"
                                            float csharp2cuda_temp_248;
#line 867 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 867 "SequencePathModule.cs"
                                                csharp2cuda_temp_248 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 867 "SequencePathModule.cs"
                                                csharp2cuda_temp_248 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 867 "SequencePathModule.cs"
                                            float before = csharp2cuda_temp_248;
#line 868 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_249;
#line 868 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 868 "SequencePathModule.cs"
                                                csharp2cuda_temp_249 = ((right) == (1));
                                            }
                                            else
                                            {
#line 868 "SequencePathModule.cs"
                                                csharp2cuda_temp_249 = true;
                                            }
#line 868 "SequencePathModule.cs"
                                            float csharp2cuda_temp_250;
#line 868 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_249)
                                            {
#line 869 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_251;
#line 869 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 869 "SequencePathModule.cs"
                                                    csharp2cuda_temp_251 = ((right) == (1));
                                                }
                                                else
                                                {
#line 869 "SequencePathModule.cs"
                                                    csharp2cuda_temp_251 = false;
                                                }
#line 869 "SequencePathModule.cs"
                                                float csharp2cuda_temp_252;
#line 869 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_251)
                                                {
#line 869 "SequencePathModule.cs"
                                                    csharp2cuda_temp_252 = 0.0f;
                                                }
                                                else
                                                {
#line 869 "SequencePathModule.cs"
                                                    csharp2cuda_temp_252 = mathblocks_positive_infinity();
                                                }
#line 868 "SequencePathModule.cs"
                                                csharp2cuda_temp_250 = csharp2cuda_temp_252;
                                            }
                                            else
                                            {
#line 868 "SequencePathModule.cs"
                                                csharp2cuda_temp_250 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 868 "SequencePathModule.cs"
                                            float corner = csharp2cuda_temp_250;
#line 871 "SequencePathModule.cs"
                                            float csharp2cuda_temp_253;
#line 871 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 871 "SequencePathModule.cs"
                                                csharp2cuda_temp_253 = above;
                                            }
                                            else
                                            {
#line 871 "SequencePathModule.cs"
                                                csharp2cuda_temp_253 = before;
                                            }
#line 871 "SequencePathModule.cs"
                                            float minimum = csharp2cuda_temp_253;
#line 872 "SequencePathModule.cs"
#line 872 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_254 = &(minimum);
#line 872 "SequencePathModule.cs"
                                            float csharp2cuda_temp_255;
#line 872 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 872 "SequencePathModule.cs"
                                                csharp2cuda_temp_255 = minimum;
                                            }
                                            else
                                            {
#line 872 "SequencePathModule.cs"
                                                csharp2cuda_temp_255 = corner;
                                            }
                                            (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
#line 873 "SequencePathModule.cs"
#line 873 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_256 = &(value);
#line 873 "SequencePathModule.cs"
                                            float csharp2cuda_temp_257 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 873 "SequencePathModule.cs"
                                            float csharp2cuda_temp_258 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_256) = __fadd_rn(fabsf(__fsub_rn(csharp2cuda_temp_257, csharp2cuda_temp_258)), minimum));
                                        }
#line 875 "SequencePathModule.cs"
                                        __syncthreads();
#line 876 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 877 "SequencePathModule.cs"
#line 877 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_259 = &((older)[right]);
                                            (*(csharp2cuda_temp_259) = value);
                                        }
#line 878 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 858 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_245 = &(top);
#line 858 "SequencePathModule.cs"
                                    int csharp2cuda_temp_246 = *(csharp2cuda_temp_245);
                                    (*(csharp2cuda_temp_245) = csharp2cuda_i32_sub(csharp2cuda_temp_246, blockDim.x));
                                }
                            }
                        }
#line 852 "SequencePathModule.cs"
                        int* csharp2cuda_temp_240 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_240));
                    }
                }
#line 882 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 883 "SequencePathModule.cs"
                {
#line 884 "SequencePathModule.cs"
                    float* csharp2cuda_temp_260;
#line 884 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 884 "SequencePathModule.cs"
                        csharp2cuda_temp_260 = diagonal_even;
                    }
                    else
                    {
#line 884 "SequencePathModule.cs"
                        csharp2cuda_temp_260 = diagonal_odd;
                    }
#line 884 "SequencePathModule.cs"
                    float* last = csharp2cuda_temp_260;
#line 885 "SequencePathModule.cs"
#line 885 "SequencePathModule.cs"
                    float* csharp2cuda_temp_261 = &((output)->scalar_value);
#line 885 "SequencePathModule.cs"
                    float csharp2cuda_temp_262 = (last)[columns_count];
                    (*(csharp2cuda_temp_261) = csharp2cuda_temp_262);
#line 886 "SequencePathModule.cs"
#line 886 "SequencePathModule.cs"
                    float csharp2cuda_temp_263 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_263))))
                    {
#line 887 "SequencePathModule.cs"
#line 887 "SequencePathModule.cs"
                        int* csharp2cuda_temp_264 = &((output)->valid);
                        (*(csharp2cuda_temp_264) = 0);
                    }
                }
            }
#line 890 "SequencePathModule.cs"
            break;
#line 891 "SequencePathModule.cs"
        case 15:
#line 892 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 893 "SequencePathModule.cs"
            {
#line 894 "SequencePathModule.cs"
#line 894 "SequencePathModule.cs"
                float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 896 "SequencePathModule.cs"
                int csharp2cuda_temp_266 = (first)->count;
#line 897 "SequencePathModule.cs"
                float csharp2cuda_temp_267 = (second)->scalar_value;
#line 898 "SequencePathModule.cs"
                int csharp2cuda_temp_268 = (third)->boolean_value;
#line 894 "SequencePathModule.cs"
                float csharp2cuda_temp_269 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_266, csharp2cuda_temp_267, ((csharp2cuda_temp_268) != (0)));
                (*(csharp2cuda_temp_265) = csharp2cuda_temp_269);
            }
#line 900 "SequencePathModule.cs"
            break;
#line 901 "SequencePathModule.cs"
        case 16:
#line 902 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 903 "SequencePathModule.cs"
            {
#line 904 "SequencePathModule.cs"
                float lower = (second)->scalar_value;
#line 905 "SequencePathModule.cs"
                float upper = (third)->scalar_value;
#line 906 "SequencePathModule.cs"
#line 906 "SequencePathModule.cs"
                int csharp2cuda_temp_270 = (first)->count;
#line 906 "SequencePathModule.cs"
                bool csharp2cuda_temp_271 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_270);
                if ((!(csharp2cuda_temp_271)))
                {
#line 907 "SequencePathModule.cs"
                    break;
                }
#line 908 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 909 "SequencePathModule.cs"
                {
#line 910 "SequencePathModule.cs"
#line 910 "SequencePathModule.cs"
                    int* csharp2cuda_temp_272 = &((output)->valid);
                    (*(csharp2cuda_temp_272) = 0);
                }
                else
#line 913 "SequencePathModule.cs"
                {
#line 914 "SequencePathModule.cs"
                    float state = 0.0f;
#line 915 "SequencePathModule.cs"
                    {
#line 915 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 915 "SequencePathModule.cs"
                            int csharp2cuda_temp_274 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_274))))
                                break;
#line 916 "SequencePathModule.cs"
                            {
#line 917 "SequencePathModule.cs"
#line 917 "SequencePathModule.cs"
                                float csharp2cuda_temp_275 = (a)[index];
                                if (((csharp2cuda_temp_275) >= (upper)))
                                {
#line 918 "SequencePathModule.cs"
#line 918 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_276 = &(state);
                                    (*(csharp2cuda_temp_276) = 1.0f);
                                }
                                else
                                {
#line 919 "SequencePathModule.cs"
#line 919 "SequencePathModule.cs"
                                    float csharp2cuda_temp_277 = (a)[index];
                                    if (((csharp2cuda_temp_277) <= (lower)))
                                    {
#line 920 "SequencePathModule.cs"
#line 920 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_278 = &(state);
                                        (*(csharp2cuda_temp_278) = (-(1.0f)));
                                    }
                                }
#line 921 "SequencePathModule.cs"
#line 921 "SequencePathModule.cs"
                                float* csharp2cuda_temp_279 = &((result)[index]);
                                (*(csharp2cuda_temp_279) = state);
                            }
#line 915 "SequencePathModule.cs"
                            int* csharp2cuda_temp_273 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_273));
                        }
                    }
                }
            }
#line 925 "SequencePathModule.cs"
            break;
#line 926 "SequencePathModule.cs"
        case 17:
#line 927 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 928 "SequencePathModule.cs"
            {
#line 929 "SequencePathModule.cs"
                int csharp2cuda_temp_280 = (first)->count;
#line 929 "SequencePathModule.cs"
                int csharp2cuda_temp_281;
#line 929 "SequencePathModule.cs"
                if (((csharp2cuda_temp_280) == (0)))
                {
#line 929 "SequencePathModule.cs"
                    csharp2cuda_temp_281 = 0;
                }
                else
                {
#line 929 "SequencePathModule.cs"
                    int csharp2cuda_temp_282 = (first)->count;
#line 929 "SequencePathModule.cs"
                    csharp2cuda_temp_281 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_282), 1);
                }
#line 929 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_281;
#line 930 "SequencePathModule.cs"
#line 930 "SequencePathModule.cs"
                bool csharp2cuda_temp_283 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_283)))
                {
#line 931 "SequencePathModule.cs"
                    break;
                }
#line 932 "SequencePathModule.cs"
#line 932 "SequencePathModule.cs"
                int csharp2cuda_temp_284 = (first)->count;
                if (((csharp2cuda_temp_284) <= (0)))
#line 933 "SequencePathModule.cs"
                {
#line 934 "SequencePathModule.cs"
#line 934 "SequencePathModule.cs"
                    int* csharp2cuda_temp_285 = &((output)->valid);
                    (*(csharp2cuda_temp_285) = 0);
                }
                else
#line 937 "SequencePathModule.cs"
                {
#line 938 "SequencePathModule.cs"
#line 938 "SequencePathModule.cs"
                    float* csharp2cuda_temp_286 = &((result)[0]);
#line 938 "SequencePathModule.cs"
                    float csharp2cuda_temp_287 = (a)[0];
                    (*(csharp2cuda_temp_286) = csharp2cuda_temp_287);
#line 939 "SequencePathModule.cs"
#line 939 "SequencePathModule.cs"
                    float* csharp2cuda_temp_288 = &((result)[1]);
#line 939 "SequencePathModule.cs"
                    float csharp2cuda_temp_289 = (a)[0];
                    (*(csharp2cuda_temp_288) = csharp2cuda_temp_289);
#line 940 "SequencePathModule.cs"
                    int row = 0;
#line 941 "SequencePathModule.cs"
                    {
#line 941 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 941 "SequencePathModule.cs"
                            int csharp2cuda_temp_291 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_291))))
                                break;
#line 942 "SequencePathModule.cs"
                            {
#line 943 "SequencePathModule.cs"
#line 943 "SequencePathModule.cs"
                                int* csharp2cuda_temp_292 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_292));
#line 944 "SequencePathModule.cs"
#line 944 "SequencePathModule.cs"
                                float* csharp2cuda_temp_293 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 944 "SequencePathModule.cs"
                                float csharp2cuda_temp_294 = (a)[index];
                                (*(csharp2cuda_temp_293) = csharp2cuda_temp_294);
#line 945 "SequencePathModule.cs"
#line 945 "SequencePathModule.cs"
                                float* csharp2cuda_temp_295 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 945 "SequencePathModule.cs"
                                float csharp2cuda_temp_296 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_295) = csharp2cuda_temp_296);
#line 946 "SequencePathModule.cs"
#line 946 "SequencePathModule.cs"
                                int* csharp2cuda_temp_297 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_297));
#line 947 "SequencePathModule.cs"
#line 947 "SequencePathModule.cs"
                                float* csharp2cuda_temp_298 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 947 "SequencePathModule.cs"
                                float csharp2cuda_temp_299 = (a)[index];
                                (*(csharp2cuda_temp_298) = csharp2cuda_temp_299);
#line 948 "SequencePathModule.cs"
#line 948 "SequencePathModule.cs"
                                float* csharp2cuda_temp_300 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 948 "SequencePathModule.cs"
                                float csharp2cuda_temp_301 = (a)[index];
                                (*(csharp2cuda_temp_300) = csharp2cuda_temp_301);
                            }
#line 941 "SequencePathModule.cs"
                            int* csharp2cuda_temp_290 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_290));
                        }
                    }
                }
            }
#line 952 "SequencePathModule.cs"
            break;
#line 953 "SequencePathModule.cs"
        case 18:
#line 954 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 955 "SequencePathModule.cs"
#line 955 "SequencePathModule.cs"
                float* csharp2cuda_temp_302 = &((output)->scalar_value);
#line 955 "SequencePathModule.cs"
                int csharp2cuda_temp_303 = (first)->count;
#line 955 "SequencePathModule.cs"
                float csharp2cuda_temp_304 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_303);
                (*(csharp2cuda_temp_302) = csharp2cuda_temp_304);
            }
#line 956 "SequencePathModule.cs"
            break;
#line 957 "SequencePathModule.cs"
        case 19:
        case 20:
#line 959 "SequencePathModule.cs"
#line 959 "SequencePathModule.cs"
            bool csharp2cuda_temp_305;
#line 959 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 960 "SequencePathModule.cs"
                int csharp2cuda_temp_306 = (first)->count;
#line 960 "SequencePathModule.cs"
                float* csharp2cuda_temp_307 = &((output)->scalar_value);
#line 960 "SequencePathModule.cs"
                bool csharp2cuda_temp_308 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_306, ((opcode) == (20)), csharp2cuda_temp_307);
#line 959 "SequencePathModule.cs"
                csharp2cuda_temp_305 = (!(csharp2cuda_temp_308));
            }
            else
            {
#line 959 "SequencePathModule.cs"
                csharp2cuda_temp_305 = false;
            }
            if (csharp2cuda_temp_305)
            {
#line 961 "SequencePathModule.cs"
#line 961 "SequencePathModule.cs"
                int* csharp2cuda_temp_309 = &((output)->valid);
                (*(csharp2cuda_temp_309) = 0);
            }
#line 962 "SequencePathModule.cs"
            break;
#line 963 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 966 "SequencePathModule.cs"
#line 966 "SequencePathModule.cs"
            bool csharp2cuda_temp_310;
#line 966 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 969 "SequencePathModule.cs"
                int csharp2cuda_temp_311 = (first)->count;
#line 970 "SequencePathModule.cs"
                float csharp2cuda_temp_312;
#line 970 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 970 "SequencePathModule.cs"
                    csharp2cuda_temp_312 = 2.0f;
                }
                else
                {
#line 970 "SequencePathModule.cs"
                    float csharp2cuda_temp_313;
#line 970 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 970 "SequencePathModule.cs"
                        csharp2cuda_temp_313 = 1.0f;
                    }
                    else
                    {
#line 970 "SequencePathModule.cs"
                        csharp2cuda_temp_313 = (second)->scalar_value;
                    }
#line 970 "SequencePathModule.cs"
                    csharp2cuda_temp_312 = csharp2cuda_temp_313;
                }
#line 972 "SequencePathModule.cs"
                float* csharp2cuda_temp_314 = &((output)->scalar_value);
#line 967 "SequencePathModule.cs"
                bool csharp2cuda_temp_315 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_311, csharp2cuda_temp_312, ((opcode) == (29)), csharp2cuda_temp_314);
#line 966 "SequencePathModule.cs"
                csharp2cuda_temp_310 = (!(csharp2cuda_temp_315));
            }
            else
            {
#line 966 "SequencePathModule.cs"
                csharp2cuda_temp_310 = false;
            }
            if (csharp2cuda_temp_310)
            {
#line 973 "SequencePathModule.cs"
#line 973 "SequencePathModule.cs"
                int* csharp2cuda_temp_316 = &((output)->valid);
                (*(csharp2cuda_temp_316) = 0);
            }
#line 974 "SequencePathModule.cs"
            break;
#line 975 "SequencePathModule.cs"
        case 23:
#line 976 "SequencePathModule.cs"
#line 976 "SequencePathModule.cs"
            bool csharp2cuda_temp_317;
#line 976 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 979 "SequencePathModule.cs"
                int csharp2cuda_temp_318 = (first)->count;
#line 980 "SequencePathModule.cs"
                float csharp2cuda_temp_319 = (second)->scalar_value;
#line 981 "SequencePathModule.cs"
                float* csharp2cuda_temp_320 = &((output)->scalar_value);
#line 977 "SequencePathModule.cs"
                bool csharp2cuda_temp_321 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_318, csharp2cuda_temp_319, csharp2cuda_temp_320);
#line 976 "SequencePathModule.cs"
                csharp2cuda_temp_317 = (!(csharp2cuda_temp_321));
            }
            else
            {
#line 976 "SequencePathModule.cs"
                csharp2cuda_temp_317 = false;
            }
            if (csharp2cuda_temp_317)
            {
#line 982 "SequencePathModule.cs"
#line 982 "SequencePathModule.cs"
                int* csharp2cuda_temp_322 = &((output)->valid);
                (*(csharp2cuda_temp_322) = 0);
            }
#line 983 "SequencePathModule.cs"
            break;
#line 984 "SequencePathModule.cs"
        case 24:
#line 985 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 986 "SequencePathModule.cs"
            {
#line 987 "SequencePathModule.cs"
#line 987 "SequencePathModule.cs"
                int csharp2cuda_temp_323 = (first)->count;
#line 987 "SequencePathModule.cs"
                bool csharp2cuda_temp_324 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_323);
                if ((!(csharp2cuda_temp_324)))
                {
#line 988 "SequencePathModule.cs"
                    break;
                }
#line 989 "SequencePathModule.cs"
#line 989 "SequencePathModule.cs"
                int csharp2cuda_temp_325 = (first)->count;
                if (((csharp2cuda_temp_325) <= (0)))
#line 990 "SequencePathModule.cs"
                {
#line 991 "SequencePathModule.cs"
#line 991 "SequencePathModule.cs"
                    int* csharp2cuda_temp_326 = &((output)->valid);
                    (*(csharp2cuda_temp_326) = 0);
                }
                else
#line 994 "SequencePathModule.cs"
                {
#line 995 "SequencePathModule.cs"
                    float cumulative = 0.0f;
#line 996 "SequencePathModule.cs"
                    float minimum = 0.0f;
#line 997 "SequencePathModule.cs"
                    {
#line 997 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 997 "SequencePathModule.cs"
                            int csharp2cuda_temp_328 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_328))))
                                break;
#line 998 "SequencePathModule.cs"
                            {
#line 999 "SequencePathModule.cs"
#line 999 "SequencePathModule.cs"
                                float* csharp2cuda_temp_329 = &(cumulative);
#line 999 "SequencePathModule.cs"
                                float csharp2cuda_temp_330 = *(csharp2cuda_temp_329);
#line 999 "SequencePathModule.cs"
                                float csharp2cuda_temp_331 = (a)[index];
                                (*(csharp2cuda_temp_329) = __fadd_rn(csharp2cuda_temp_330, csharp2cuda_temp_331));
#line 1000 "SequencePathModule.cs"
#line 1000 "SequencePathModule.cs"
                                float* csharp2cuda_temp_332 = &(minimum);
#line 1000 "SequencePathModule.cs"
                                float csharp2cuda_temp_333;
#line 1000 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1000 "SequencePathModule.cs"
                                    csharp2cuda_temp_333 = minimum;
                                }
                                else
                                {
#line 1000 "SequencePathModule.cs"
                                    csharp2cuda_temp_333 = cumulative;
                                }
                                (*(csharp2cuda_temp_332) = csharp2cuda_temp_333);
#line 1001 "SequencePathModule.cs"
#line 1001 "SequencePathModule.cs"
                                float* csharp2cuda_temp_334 = &((result)[index]);
                                (*(csharp2cuda_temp_334) = __fsub_rn(cumulative, minimum));
#line 1002 "SequencePathModule.cs"
#line 1002 "SequencePathModule.cs"
                                float csharp2cuda_temp_335 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_335))))
                                {
#line 1003 "SequencePathModule.cs"
#line 1003 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_336 = &((output)->valid);
                                    (*(csharp2cuda_temp_336) = 0);
                                }
                            }
#line 997 "SequencePathModule.cs"
                            int* csharp2cuda_temp_327 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_327));
                        }
                    }
                }
            }
#line 1007 "SequencePathModule.cs"
            break;
#line 1008 "SequencePathModule.cs"
        case 25:
#line 1009 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1010 "SequencePathModule.cs"
            {
#line 1011 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_337 = (output)->data_pointer;
#line 1011 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_337));
#line 1012 "SequencePathModule.cs"
#line 1012 "SequencePathModule.cs"
                int csharp2cuda_temp_338 = (first)->count;
                if (((csharp2cuda_temp_338) == (0)))
#line 1013 "SequencePathModule.cs"
                {
#line 1014 "SequencePathModule.cs"
#line 1014 "SequencePathModule.cs"
                    int* csharp2cuda_temp_339 = &((output)->count);
                    (*(csharp2cuda_temp_339) = 0);
#line 1015 "SequencePathModule.cs"
#line 1015 "SequencePathModule.cs"
                    int* csharp2cuda_temp_340 = &((output)->rows);
                    (*(csharp2cuda_temp_340) = 0);
                }
                else
#line 1018 "SequencePathModule.cs"
                {
#line 1019 "SequencePathModule.cs"
                    int start = 0;
#line 1020 "SequencePathModule.cs"
                    int count = 0;
#line 1021 "SequencePathModule.cs"
                    {
#line 1021 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1021 "SequencePathModule.cs"
                            int csharp2cuda_temp_342 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_342))))
                                break;
#line 1022 "SequencePathModule.cs"
                            {
#line 1023 "SequencePathModule.cs"
#line 1023 "SequencePathModule.cs"
                                int csharp2cuda_temp_343 = (first)->count;
#line 1023 "SequencePathModule.cs"
                                bool csharp2cuda_temp_344;
#line 1023 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_343)))
                                {
#line 1023 "SequencePathModule.cs"
                                    float csharp2cuda_temp_345 = (a)[index];
#line 1023 "SequencePathModule.cs"
                                    float csharp2cuda_temp_346 = (a)[start];
#line 1023 "SequencePathModule.cs"
                                    csharp2cuda_temp_344 = ((csharp2cuda_temp_345) == (csharp2cuda_temp_346));
                                }
                                else
                                {
#line 1023 "SequencePathModule.cs"
                                    csharp2cuda_temp_344 = false;
                                }
                                if (csharp2cuda_temp_344)
                                {
#line 1024 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_30;
                                }
#line 1025 "SequencePathModule.cs"
#line 1025 "SequencePathModule.cs"
                                bool csharp2cuda_temp_347 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_347)))
#line 1026 "SequencePathModule.cs"
                                {
#line 1027 "SequencePathModule.cs"
#line 1027 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_348 = &((output)->count);
#line 1027 "SequencePathModule.cs"
                                    int csharp2cuda_temp_349 = (output)->capacity;
#line 1027 "SequencePathModule.cs"
                                    int csharp2cuda_temp_350;
#line 1027 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_349) == (2147483647)))
                                    {
#line 1027 "SequencePathModule.cs"
                                        csharp2cuda_temp_350 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1029 "SequencePathModule.cs"
                                        int csharp2cuda_temp_351 = (output)->capacity;
#line 1027 "SequencePathModule.cs"
                                        csharp2cuda_temp_350 = csharp2cuda_i32_add(csharp2cuda_temp_351, 1);
                                    }
                                    (*(csharp2cuda_temp_348) = csharp2cuda_temp_350);
#line 1030 "SequencePathModule.cs"
#line 1030 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_352 = &((output)->rows);
#line 1030 "SequencePathModule.cs"
                                    int csharp2cuda_temp_353 = (output)->count;
                                    (*(csharp2cuda_temp_352) = csharp2cuda_temp_353);
#line 1031 "SequencePathModule.cs"
#line 1031 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_354 = &((output)->valid);
                                    (*(csharp2cuda_temp_354) = 0);
#line 1032 "SequencePathModule.cs"
                                    break;
                                }
#line 1034 "SequencePathModule.cs"
#line 1034 "SequencePathModule.cs"
                                int* csharp2cuda_temp_355 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_355) = start);
#line 1035 "SequencePathModule.cs"
#line 1035 "SequencePathModule.cs"
                                int* csharp2cuda_temp_356 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_356) = csharp2cuda_i32_sub(index, start));
#line 1036 "SequencePathModule.cs"
#line 1036 "SequencePathModule.cs"
                                float* csharp2cuda_temp_357 = &(((runs)[count]).value);
#line 1036 "SequencePathModule.cs"
                                float csharp2cuda_temp_358 = (a)[start];
                                (*(csharp2cuda_temp_357) = csharp2cuda_temp_358);
#line 1037 "SequencePathModule.cs"
#line 1037 "SequencePathModule.cs"
                                int* csharp2cuda_temp_359 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_359));
#line 1038 "SequencePathModule.cs"
#line 1038 "SequencePathModule.cs"
                                int* csharp2cuda_temp_360 = &(start);
                                (*(csharp2cuda_temp_360) = index);
                            }
                            csharp2cuda_for_continue_30:
#line 1021 "SequencePathModule.cs"
                            int* csharp2cuda_temp_341 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_341));
                        }
                    }
#line 1040 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1041 "SequencePathModule.cs"
                    {
#line 1042 "SequencePathModule.cs"
#line 1042 "SequencePathModule.cs"
                        int* csharp2cuda_temp_361 = &((output)->count);
                        (*(csharp2cuda_temp_361) = count);
#line 1043 "SequencePathModule.cs"
#line 1043 "SequencePathModule.cs"
                        int* csharp2cuda_temp_362 = &((output)->rows);
                        (*(csharp2cuda_temp_362) = count);
                    }
                }
            }
#line 1047 "SequencePathModule.cs"
            break;
#line 1048 "SequencePathModule.cs"
        case 26:
#line 1049 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1050 "SequencePathModule.cs"
            {
#line 1051 "SequencePathModule.cs"
#line 1051 "SequencePathModule.cs"
                int csharp2cuda_temp_363 = (first)->columns;
#line 1051 "SequencePathModule.cs"
                bool csharp2cuda_temp_364 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_363);
                if ((!(csharp2cuda_temp_364)))
                {
#line 1052 "SequencePathModule.cs"
                    break;
                }
#line 1053 "SequencePathModule.cs"
#line 1053 "SequencePathModule.cs"
                int csharp2cuda_temp_365 = (first)->rows;
                if (((csharp2cuda_temp_365) <= (0)))
#line 1054 "SequencePathModule.cs"
                {
#line 1055 "SequencePathModule.cs"
#line 1055 "SequencePathModule.cs"
                    int* csharp2cuda_temp_366 = &((output)->valid);
                    (*(csharp2cuda_temp_366) = 0);
                }
                else
#line 1058 "SequencePathModule.cs"
                {
#line 1059 "SequencePathModule.cs"
                    {
#line 1059 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1059 "SequencePathModule.cs"
                            int csharp2cuda_temp_368 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_368))))
                                break;
#line 1060 "SequencePathModule.cs"
                            {
#line 1061 "SequencePathModule.cs"
#line 1061 "SequencePathModule.cs"
                                float* csharp2cuda_temp_369 = &((result)[column]);
#line 1061 "SequencePathModule.cs"
                                int csharp2cuda_temp_370 = (first)->rows;
#line 1061 "SequencePathModule.cs"
                                int csharp2cuda_temp_371 = (first)->columns;
#line 1061 "SequencePathModule.cs"
                                float csharp2cuda_temp_372 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_370, 1), csharp2cuda_temp_371), column)];
#line 1061 "SequencePathModule.cs"
                                float csharp2cuda_temp_373 = (a)[column];
                                (*(csharp2cuda_temp_369) = __fsub_rn(csharp2cuda_temp_372, csharp2cuda_temp_373));
#line 1062 "SequencePathModule.cs"
#line 1062 "SequencePathModule.cs"
                                float csharp2cuda_temp_374 = (result)[column];
                                if ((!(isfinite(csharp2cuda_temp_374))))
                                {
#line 1062 "SequencePathModule.cs"
#line 1062 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_375 = &((output)->valid);
                                    (*(csharp2cuda_temp_375) = 0);
                                }
                            }
#line 1059 "SequencePathModule.cs"
                            int* csharp2cuda_temp_367 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_367));
                        }
                    }
                }
            }
#line 1066 "SequencePathModule.cs"
            break;
#line 1067 "SequencePathModule.cs"
        case 27:
#line 1068 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1069 "SequencePathModule.cs"
            {
#line 1070 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1072 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1073 "SequencePathModule.cs"
                long long csharp2cuda_temp_376;
#line 1073 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1073 "SequencePathModule.cs"
                    csharp2cuda_temp_376 = csharp2cuda_i64_neg(1LL);
                }
                else
                {
#line 1073 "SequencePathModule.cs"
                    csharp2cuda_temp_376 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1073 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_376;
#line 1074 "SequencePathModule.cs"
                int csharp2cuda_temp_377;
#line 1074 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1074 "SequencePathModule.cs"
                    csharp2cuda_temp_377 = csharp2cuda_i32_neg(1);
                }
                else
                {
#line 1074 "SequencePathModule.cs"
                    csharp2cuda_temp_377 = csharp2cuda_i32_from_bits(cells);
                }
#line 1074 "SequencePathModule.cs"
                int count = csharp2cuda_temp_377;
#line 1075 "SequencePathModule.cs"
#line 1075 "SequencePathModule.cs"
                bool csharp2cuda_temp_378 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_378)))
                {
#line 1076 "SequencePathModule.cs"
                    break;
                }
#line 1077 "SequencePathModule.cs"
#line 1077 "SequencePathModule.cs"
                int csharp2cuda_temp_379 = (first)->rows;
#line 1077 "SequencePathModule.cs"
                bool csharp2cuda_temp_380;
#line 1077 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_379) < (1))))
                {
#line 1077 "SequencePathModule.cs"
                    bool csharp2cuda_temp_381;
#line 1077 "SequencePathModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
                    {
#line 1077 "SequencePathModule.cs"
                        csharp2cuda_temp_381 = ((dimension) > (0));
                    }
                    else
                    {
#line 1077 "SequencePathModule.cs"
                        csharp2cuda_temp_381 = false;
                    }
#line 1077 "SequencePathModule.cs"
                    csharp2cuda_temp_380 = csharp2cuda_temp_381;
                }
                else
                {
#line 1077 "SequencePathModule.cs"
                    csharp2cuda_temp_380 = true;
                }
                if (csharp2cuda_temp_380)
#line 1078 "SequencePathModule.cs"
                {
#line 1079 "SequencePathModule.cs"
#line 1079 "SequencePathModule.cs"
                    int* csharp2cuda_temp_382 = &((output)->valid);
                    (*(csharp2cuda_temp_382) = 0);
                }
                else
#line 1082 "SequencePathModule.cs"
                {
#line 1083 "SequencePathModule.cs"
                    float* level_one = scratch;
#line 1084 "SequencePathModule.cs"
                    float* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1085 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1086 "SequencePathModule.cs"
                    {
#line 1086 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1087 "SequencePathModule.cs"
#line 1087 "SequencePathModule.cs"
                            float* csharp2cuda_temp_384 = &((level_one)[index]);
                            (*(csharp2cuda_temp_384) = 0.0f);
#line 1086 "SequencePathModule.cs"
                            int* csharp2cuda_temp_383 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_383));
                        }
                    }
#line 1088 "SequencePathModule.cs"
                    {
#line 1088 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1089 "SequencePathModule.cs"
#line 1089 "SequencePathModule.cs"
                            float* csharp2cuda_temp_386 = &((level_two)[index]);
                            (*(csharp2cuda_temp_386) = 0.0f);
#line 1088 "SequencePathModule.cs"
                            int* csharp2cuda_temp_385 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_385));
                        }
                    }
#line 1090 "SequencePathModule.cs"
                    {
#line 1090 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1091 "SequencePathModule.cs"
#line 1091 "SequencePathModule.cs"
                            float* csharp2cuda_temp_388 = &((result)[index]);
                            (*(csharp2cuda_temp_388) = 0.0f);
#line 1090 "SequencePathModule.cs"
                            int* csharp2cuda_temp_387 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_387));
                        }
                    }
#line 1092 "SequencePathModule.cs"
                    {
#line 1092 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1092 "SequencePathModule.cs"
                            int csharp2cuda_temp_390 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_390))))
                                break;
#line 1093 "SequencePathModule.cs"
                            {
#line 1094 "SequencePathModule.cs"
                                {
#line 1094 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1095 "SequencePathModule.cs"
#line 1095 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_392 = &((increment)[index]);
#line 1095 "SequencePathModule.cs"
                                        float csharp2cuda_temp_393 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1095 "SequencePathModule.cs"
                                        float csharp2cuda_temp_394 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_392) = __fsub_rn(csharp2cuda_temp_393, csharp2cuda_temp_394));
#line 1094 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_391 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_391));
                                    }
                                }
#line 1096 "SequencePathModule.cs"
                                {
#line 1096 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1097 "SequencePathModule.cs"
                                        {
#line 1098 "SequencePathModule.cs"
                                            {
#line 1098 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1099 "SequencePathModule.cs"
                                                    {
#line 1100 "SequencePathModule.cs"
                                                        {
#line 1100 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1101 "SequencePathModule.cs"
                                                                {
#line 1102 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1103 "SequencePathModule.cs"
#line 1103 "SequencePathModule.cs"
                                                                    float* csharp2cuda_temp_398 = &((result)[target]);
#line 1103 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_399 = *(csharp2cuda_temp_398);
#line 1104 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_400 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1104 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_401 = (increment)[right];
#line 1105 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_402 = (level_one)[left];
#line 1105 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_403 = (increment)[middle];
#line 1105 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_404 = (increment)[right];
#line 1105 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_405 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_402, csharp2cuda_temp_403), csharp2cuda_temp_404), 2.0f);
#line 1106 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_406 = (increment)[left];
#line 1106 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_407 = (increment)[middle];
#line 1106 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_408 = (increment)[right];
#line 1106 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_409 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_406, csharp2cuda_temp_407), csharp2cuda_temp_408), 6.0f);
                                                                    (*(csharp2cuda_temp_398) = __fadd_rn(csharp2cuda_temp_399, __fadd_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_400, csharp2cuda_temp_401), csharp2cuda_temp_405), csharp2cuda_temp_409)));
                                                                }
#line 1100 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_397 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_397));
                                                            }
                                                        }
#line 1108 "SequencePathModule.cs"
#line 1108 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_410 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1108 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_411 = *(csharp2cuda_temp_410);
#line 1109 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_412 = (level_one)[left];
#line 1109 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_413 = (increment)[middle];
#line 1110 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_414 = (increment)[left];
#line 1110 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_415 = (increment)[middle];
#line 1110 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_416 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_414, csharp2cuda_temp_415), 2.0f);
                                                        (*(csharp2cuda_temp_410) = __fadd_rn(csharp2cuda_temp_411, __fadd_rn(__fmul_rn(csharp2cuda_temp_412, csharp2cuda_temp_413), csharp2cuda_temp_416)));
                                                    }
#line 1098 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_396 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_396));
                                                }
                                            }
#line 1112 "SequencePathModule.cs"
#line 1112 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_417 = &((level_one)[left]);
#line 1112 "SequencePathModule.cs"
                                            float csharp2cuda_temp_418 = *(csharp2cuda_temp_417);
#line 1112 "SequencePathModule.cs"
                                            float csharp2cuda_temp_419 = (increment)[left];
                                            (*(csharp2cuda_temp_417) = __fadd_rn(csharp2cuda_temp_418, csharp2cuda_temp_419));
                                        }
#line 1096 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_395 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_395));
                                    }
                                }
                            }
#line 1092 "SequencePathModule.cs"
                            int* csharp2cuda_temp_389 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_389));
                        }
                    }
#line 1115 "SequencePathModule.cs"
                    {
#line 1115 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1116 "SequencePathModule.cs"
#line 1116 "SequencePathModule.cs"
                            float csharp2cuda_temp_421 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_421))))
                            {
#line 1116 "SequencePathModule.cs"
#line 1116 "SequencePathModule.cs"
                                int* csharp2cuda_temp_422 = &((output)->valid);
                                (*(csharp2cuda_temp_422) = 0);
                            }
#line 1115 "SequencePathModule.cs"
                            int* csharp2cuda_temp_420 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_420));
                        }
                    }
                }
            }
#line 1119 "SequencePathModule.cs"
            break;
#line 1120 "SequencePathModule.cs"
        case 28:
#line 1121 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1122 "SequencePathModule.cs"
            {
#line 1123 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1124 "SequencePathModule.cs"
#line 1124 "SequencePathModule.cs"
                bool csharp2cuda_temp_423 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_423)))
                {
#line 1125 "SequencePathModule.cs"
                    break;
                }
#line 1126 "SequencePathModule.cs"
#line 1126 "SequencePathModule.cs"
                bool csharp2cuda_temp_424;
#line 1126 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
#line 1126 "SequencePathModule.cs"
                    csharp2cuda_temp_424 = ((dimension) > (0));
                }
                else
                {
#line 1126 "SequencePathModule.cs"
                    csharp2cuda_temp_424 = false;
                }
                if (csharp2cuda_temp_424)
#line 1127 "SequencePathModule.cs"
                {
#line 1128 "SequencePathModule.cs"
#line 1128 "SequencePathModule.cs"
                    int* csharp2cuda_temp_425 = &((output)->valid);
                    (*(csharp2cuda_temp_425) = 0);
                }
                else
#line 1131 "SequencePathModule.cs"
                {
#line 1132 "SequencePathModule.cs"
                    float* cumulative = scratch;
#line 1133 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1134 "SequencePathModule.cs"
                    {
#line 1134 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1135 "SequencePathModule.cs"
#line 1135 "SequencePathModule.cs"
                            float* csharp2cuda_temp_427 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_427) = 0.0f);
#line 1134 "SequencePathModule.cs"
                            int* csharp2cuda_temp_426 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_426));
                        }
                    }
#line 1136 "SequencePathModule.cs"
                    {
#line 1136 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1137 "SequencePathModule.cs"
#line 1137 "SequencePathModule.cs"
                            float* csharp2cuda_temp_429 = &((result)[index]);
                            (*(csharp2cuda_temp_429) = 0.0f);
#line 1136 "SequencePathModule.cs"
                            int* csharp2cuda_temp_428 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_428));
                        }
                    }
#line 1138 "SequencePathModule.cs"
                    {
#line 1138 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1138 "SequencePathModule.cs"
                            int csharp2cuda_temp_431 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_431))))
                                break;
#line 1139 "SequencePathModule.cs"
                            {
#line 1140 "SequencePathModule.cs"
                                {
#line 1140 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1141 "SequencePathModule.cs"
#line 1141 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_433 = &((increment)[column]);
#line 1141 "SequencePathModule.cs"
                                        float csharp2cuda_temp_434 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1141 "SequencePathModule.cs"
                                        float csharp2cuda_temp_435 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_433) = __fsub_rn(csharp2cuda_temp_434, csharp2cuda_temp_435));
#line 1140 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_432 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
                                    }
                                }
#line 1142 "SequencePathModule.cs"
                                {
#line 1142 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1143 "SequencePathModule.cs"
                                        {
#line 1144 "SequencePathModule.cs"
                                            {
#line 1144 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1145 "SequencePathModule.cs"
                                                    {
#line 1146 "SequencePathModule.cs"
#line 1146 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_438 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1146 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_439 = *(csharp2cuda_temp_438);
#line 1147 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_440 = (cumulative)[left];
#line 1147 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_441 = (increment)[right];
#line 1148 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_442 = (increment)[left];
#line 1148 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_443 = (increment)[right];
                                                        (*(csharp2cuda_temp_438) = __fadd_rn(csharp2cuda_temp_439, __fadd_rn(__fmul_rn(csharp2cuda_temp_440, csharp2cuda_temp_441), __fmul_rn(__fmul_rn(0.5f, csharp2cuda_temp_442), csharp2cuda_temp_443))));
                                                    }
#line 1144 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_437 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_437));
                                                }
                                            }
                                        }
#line 1142 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_436 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_436));
                                    }
                                }
#line 1151 "SequencePathModule.cs"
                                {
#line 1151 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1152 "SequencePathModule.cs"
#line 1152 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_445 = &((cumulative)[column]);
#line 1152 "SequencePathModule.cs"
                                        float csharp2cuda_temp_446 = *(csharp2cuda_temp_445);
#line 1152 "SequencePathModule.cs"
                                        float csharp2cuda_temp_447 = (increment)[column];
                                        (*(csharp2cuda_temp_445) = __fadd_rn(csharp2cuda_temp_446, csharp2cuda_temp_447));
#line 1151 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_444 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_444));
                                    }
                                }
                            }
#line 1138 "SequencePathModule.cs"
                            int* csharp2cuda_temp_430 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_430));
                        }
                    }
#line 1154 "SequencePathModule.cs"
                    {
#line 1154 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1155 "SequencePathModule.cs"
#line 1155 "SequencePathModule.cs"
                            float csharp2cuda_temp_449 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_449))))
                            {
#line 1155 "SequencePathModule.cs"
#line 1155 "SequencePathModule.cs"
                                int* csharp2cuda_temp_450 = &((output)->valid);
                                (*(csharp2cuda_temp_450) = 0);
                            }
#line 1154 "SequencePathModule.cs"
                            int* csharp2cuda_temp_448 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
                        }
                    }
                }
            }
#line 1158 "SequencePathModule.cs"
            break;
#line 1159 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1161 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1162 "SequencePathModule.cs"
            {
#line 1164 "SequencePathModule.cs"
#line 1164 "SequencePathModule.cs"
                int csharp2cuda_temp_451 = (first)->count;
                if (((csharp2cuda_temp_451) <= (0)))
                {
#line 1165 "SequencePathModule.cs"
#line 1165 "SequencePathModule.cs"
                    int* csharp2cuda_temp_452 = &((output)->valid);
                    (*(csharp2cuda_temp_452) = 0);
                }
                else
                {
#line 1167 "SequencePathModule.cs"
#line 1167 "SequencePathModule.cs"
                    float* csharp2cuda_temp_453 = &((output)->scalar_value);
#line 1167 "SequencePathModule.cs"
                    int csharp2cuda_temp_454 = (first)->count;
#line 1167 "SequencePathModule.cs"
                    float csharp2cuda_temp_455 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_454, ((opcode) == (30)));
                    (*(csharp2cuda_temp_453) = csharp2cuda_temp_455);
                }
            }
#line 1169 "SequencePathModule.cs"
            break;
#line 1170 "SequencePathModule.cs"
        case 32:
#line 1171 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1172 "SequencePathModule.cs"
            {
#line 1173 "SequencePathModule.cs"
                int state_count = 0;
#line 1174 "SequencePathModule.cs"
#line 1174 "SequencePathModule.cs"
                float csharp2cuda_temp_456 = (second)->scalar_value;
#line 1174 "SequencePathModule.cs"
                int* csharp2cuda_temp_457 = &(state_count);
#line 1174 "SequencePathModule.cs"
                bool csharp2cuda_temp_458 = mathblocks_sequence_positive_integer(csharp2cuda_temp_456, csharp2cuda_temp_457);
#line 1174 "SequencePathModule.cs"
                bool csharp2cuda_temp_459;
#line 1174 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_458))))
                {
#line 1174 "SequencePathModule.cs"
                    csharp2cuda_temp_459 = ((state_count) > (mathblocks_limit_state_count()));
                }
                else
                {
#line 1174 "SequencePathModule.cs"
                    csharp2cuda_temp_459 = true;
                }
                if (csharp2cuda_temp_459)
#line 1175 "SequencePathModule.cs"
                {
#line 1176 "SequencePathModule.cs"
#line 1176 "SequencePathModule.cs"
                    int* csharp2cuda_temp_460 = &((output)->valid);
                    (*(csharp2cuda_temp_460) = 0);
                }
                else
#line 1179 "SequencePathModule.cs"
                {
#line 1180 "SequencePathModule.cs"
#line 1180 "SequencePathModule.cs"
                    bool csharp2cuda_temp_461 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_461)))
                    {
#line 1181 "SequencePathModule.cs"
                        break;
                    }
#line 1182 "SequencePathModule.cs"
                    {
#line 1182 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1182 "SequencePathModule.cs"
                            bool csharp2cuda_temp_463 = (output)->valid;
#line 1182 "SequencePathModule.cs"
                            bool csharp2cuda_temp_464;
#line 1182 "SequencePathModule.cs"
                            if (csharp2cuda_temp_463)
                            {
#line 1182 "SequencePathModule.cs"
                                int csharp2cuda_temp_465 = (output)->count;
#line 1182 "SequencePathModule.cs"
                                csharp2cuda_temp_464 = ((index) < (csharp2cuda_temp_465));
                            }
                            else
                            {
#line 1182 "SequencePathModule.cs"
                                csharp2cuda_temp_464 = false;
                            }
                            if (!(csharp2cuda_temp_464))
                                break;
#line 1183 "SequencePathModule.cs"
#line 1183 "SequencePathModule.cs"
                            float* csharp2cuda_temp_466 = &((result)[index]);
                            (*(csharp2cuda_temp_466) = 0.0f);
#line 1182 "SequencePathModule.cs"
                            int* csharp2cuda_temp_462 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_462));
                        }
                    }
#line 1184 "SequencePathModule.cs"
                    {
#line 1184 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1184 "SequencePathModule.cs"
                            bool csharp2cuda_temp_468 = (output)->valid;
#line 1184 "SequencePathModule.cs"
                            bool csharp2cuda_temp_469;
#line 1184 "SequencePathModule.cs"
                            if (csharp2cuda_temp_468)
                            {
#line 1184 "SequencePathModule.cs"
                                int csharp2cuda_temp_470 = (first)->count;
#line 1184 "SequencePathModule.cs"
                                csharp2cuda_temp_469 = ((index) < (csharp2cuda_temp_470));
                            }
                            else
                            {
#line 1184 "SequencePathModule.cs"
                                csharp2cuda_temp_469 = false;
                            }
                            if (!(csharp2cuda_temp_469))
                                break;
#line 1185 "SequencePathModule.cs"
                            {
#line 1186 "SequencePathModule.cs"
                                int state = 0;
#line 1187 "SequencePathModule.cs"
#line 1187 "SequencePathModule.cs"
                                float csharp2cuda_temp_471 = (a)[index];
#line 1187 "SequencePathModule.cs"
                                int* csharp2cuda_temp_472 = &(state);
#line 1187 "SequencePathModule.cs"
                                bool csharp2cuda_temp_473 = mathblocks_nonnegative_integer(csharp2cuda_temp_471, csharp2cuda_temp_472);
#line 1187 "SequencePathModule.cs"
                                bool csharp2cuda_temp_474;
#line 1187 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_473))))
                                {
#line 1187 "SequencePathModule.cs"
                                    csharp2cuda_temp_474 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1187 "SequencePathModule.cs"
                                    csharp2cuda_temp_474 = true;
                                }
                                if (csharp2cuda_temp_474)
                                {
#line 1188 "SequencePathModule.cs"
#line 1188 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_475 = &((output)->valid);
                                    (*(csharp2cuda_temp_475) = 0);
                                }
                            }
#line 1184 "SequencePathModule.cs"
                            int* csharp2cuda_temp_467 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_467));
                        }
                    }
#line 1190 "SequencePathModule.cs"
                    {
#line 1190 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1190 "SequencePathModule.cs"
                            bool csharp2cuda_temp_477 = (output)->valid;
#line 1190 "SequencePathModule.cs"
                            bool csharp2cuda_temp_478;
#line 1190 "SequencePathModule.cs"
                            if (csharp2cuda_temp_477)
                            {
#line 1190 "SequencePathModule.cs"
                                int csharp2cuda_temp_479 = (first)->count;
#line 1190 "SequencePathModule.cs"
                                csharp2cuda_temp_478 = ((index) < (csharp2cuda_temp_479));
                            }
                            else
                            {
#line 1190 "SequencePathModule.cs"
                                csharp2cuda_temp_478 = false;
                            }
                            if (!(csharp2cuda_temp_478))
                                break;
#line 1191 "SequencePathModule.cs"
#line 1191 "SequencePathModule.cs"
                            float csharp2cuda_temp_480 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1191 "SequencePathModule.cs"
                            float csharp2cuda_temp_481 = (a)[index];
#line 1191 "SequencePathModule.cs"
                            float* csharp2cuda_temp_482 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_480), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_481))]);
#line 1191 "SequencePathModule.cs"
                            float csharp2cuda_temp_483 = *(csharp2cuda_temp_482);
                            (*(csharp2cuda_temp_482) = __fadd_rn(csharp2cuda_temp_483, 1.0f));
#line 1190 "SequencePathModule.cs"
                            int* csharp2cuda_temp_476 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_476));
                        }
                    }
                }
            }
#line 1194 "SequencePathModule.cs"
            break;
#line 1201 "SequencePathModule.cs"
        case 33:
        case 34:
        case 35:
        case 36:
#line 1205 "SequencePathModule.cs"
            {
#line 1206 "SequencePathModule.cs"
                bool shift_forward = ((opcode) < (35));
#line 1207 "SequencePathModule.cs"
                int csharp2cuda_temp_484 = csharp2cuda_i32_rem(opcode, 2);
#line 1207 "SequencePathModule.cs"
                bool shift_sibling = ((csharp2cuda_temp_484) == (0));
#line 1208 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_485;
#line 1208 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1208 "SequencePathModule.cs"
                    csharp2cuda_temp_485 = (inputs)[3];
                }
                else
                {
#line 1208 "SequencePathModule.cs"
                    csharp2cuda_temp_485 = ((MathBlockSlot*)(nullptr));
                }
#line 1208 "SequencePathModule.cs"
                const MathBlockSlot* shift_offset_input = csharp2cuda_temp_485;
#line 1209 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_486;
#line 1209 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1209 "SequencePathModule.cs"
                    csharp2cuda_temp_486 = (inputs)[4];
                }
                else
                {
#line 1209 "SequencePathModule.cs"
                    csharp2cuda_temp_486 = ((MathBlockSlot*)(nullptr));
                }
#line 1209 "SequencePathModule.cs"
                const MathBlockSlot* shift_fill_input = csharp2cuda_temp_486;
#line 1210 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_487 = (second)->data_pointer;
#line 1210 "SequencePathModule.cs"
                const int* shift_flags = ((int*)(csharp2cuda_temp_487));
#line 1211 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_488 = (third)->data_pointer;
#line 1211 "SequencePathModule.cs"
                const float* shift_counts = ((float*)(csharp2cuda_temp_488));
#line 1212 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_489 = (output)->data_pointer;
#line 1212 "SequencePathModule.cs"
                int* shift_boolean = ((int*)(csharp2cuda_temp_489));
#line 1213 "SequencePathModule.cs"
                int shift_rows = (first)->count;
#line 1214 "SequencePathModule.cs"
#line 1214 "SequencePathModule.cs"
                bool csharp2cuda_temp_490 = mathblocks_sequence_set_vector_shape(output, shift_rows);
                if ((!(csharp2cuda_temp_490)))
                {
#line 1215 "SequencePathModule.cs"
                    break;
                }
#line 1216 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1217 "SequencePathModule.cs"
                {
#line 1218 "SequencePathModule.cs"
                    float csharp2cuda_temp_491;
#line 1218 "SequencePathModule.cs"
                    if (((((void*)(shift_offset_input))) == (((void*)(nullptr)))))
                    {
#line 1218 "SequencePathModule.cs"
                        csharp2cuda_temp_491 = 0.0f;
                    }
                    else
                    {
#line 1218 "SequencePathModule.cs"
                        csharp2cuda_temp_491 = (shift_offset_input)->scalar_value;
                    }
#line 1218 "SequencePathModule.cs"
                    float shift_offset_value = csharp2cuda_temp_491;
#line 1219 "SequencePathModule.cs"
#line 1219 "SequencePathModule.cs"
                    int csharp2cuda_temp_492;
#line 1219 "SequencePathModule.cs"
                    if (shift_sibling)
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_492 = 4;
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_492 = 5;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_493;
#line 1219 "SequencePathModule.cs"
                    if (!(((input_count) != (csharp2cuda_temp_492))))
                    {
#line 1219 "SequencePathModule.cs"
                        bool csharp2cuda_temp_494 = (shift_offset_input)->valid;
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_493 = (!(csharp2cuda_temp_494));
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_493 = true;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_495;
#line 1219 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_493))
                    {
#line 1219 "SequencePathModule.cs"
                        bool csharp2cuda_temp_496;
#line 1219 "SequencePathModule.cs"
                        if ((!(shift_sibling)))
                        {
#line 1219 "SequencePathModule.cs"
                            bool csharp2cuda_temp_497 = (shift_fill_input)->valid;
#line 1219 "SequencePathModule.cs"
                            csharp2cuda_temp_496 = (!(csharp2cuda_temp_497));
                        }
                        else
                        {
#line 1219 "SequencePathModule.cs"
                            csharp2cuda_temp_496 = false;
                        }
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_495 = csharp2cuda_temp_496;
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_495 = true;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_498;
#line 1219 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_495))
                    {
#line 1220 "SequencePathModule.cs"
                        int csharp2cuda_temp_499 = (second)->count;
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_498 = ((csharp2cuda_temp_499) != (shift_rows));
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_498 = true;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_500;
#line 1219 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_498))
                    {
#line 1220 "SequencePathModule.cs"
                        int csharp2cuda_temp_501 = (third)->count;
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_500 = ((csharp2cuda_temp_501) != (shift_rows));
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_500 = true;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_502;
#line 1219 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_500))
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_502 = (!(((shift_offset_value) >= (1.0f))));
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_502 = true;
                    }
#line 1219 "SequencePathModule.cs"
                    bool csharp2cuda_temp_503;
#line 1219 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_502))
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_503 = ((shift_offset_value) != (truncf(shift_offset_value)));
                    }
                    else
                    {
#line 1219 "SequencePathModule.cs"
                        csharp2cuda_temp_503 = true;
                    }
                    if (csharp2cuda_temp_503)
                    {
#line 1222 "SequencePathModule.cs"
#line 1222 "SequencePathModule.cs"
                        int* csharp2cuda_temp_504 = &((output)->valid);
                        (*(csharp2cuda_temp_504) = 0);
                    }
#line 1223 "SequencePathModule.cs"
#line 1223 "SequencePathModule.cs"
                    float* csharp2cuda_temp_505 = &((output)->scalar_value);
#line 1223 "SequencePathModule.cs"
                    float csharp2cuda_temp_506;
#line 1223 "SequencePathModule.cs"
                    if (((shift_offset_value) < (((float)(shift_rows)))))
                    {
#line 1223 "SequencePathModule.cs"
                        csharp2cuda_temp_506 = shift_offset_value;
                    }
                    else
                    {
#line 1223 "SequencePathModule.cs"
                        csharp2cuda_temp_506 = ((float)(shift_rows));
                    }
                    (*(csharp2cuda_temp_505) = csharp2cuda_temp_506);
                }
#line 1225 "SequencePathModule.cs"
                __syncthreads();
#line 1226 "SequencePathModule.cs"
                {
#line 1226 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1226 "SequencePathModule.cs"
                        bool csharp2cuda_temp_509 = (output)->valid;
#line 1226 "SequencePathModule.cs"
                        bool csharp2cuda_temp_510;
#line 1226 "SequencePathModule.cs"
                        if (csharp2cuda_temp_509)
                        {
#line 1226 "SequencePathModule.cs"
                            csharp2cuda_temp_510 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1226 "SequencePathModule.cs"
                            csharp2cuda_temp_510 = false;
                        }
                        if (!(csharp2cuda_temp_510))
                            break;
#line 1227 "SequencePathModule.cs"
                        {
#line 1228 "SequencePathModule.cs"
                            float shift_count_value = (shift_counts)[shift_index];
#line 1229 "SequencePathModule.cs"
#line 1229 "SequencePathModule.cs"
                            bool csharp2cuda_temp_511;
#line 1229 "SequencePathModule.cs"
                            if (!((!(((shift_count_value) >= (0.0f))))))
                            {
#line 1229 "SequencePathModule.cs"
                                csharp2cuda_temp_511 = ((shift_count_value) != (truncf(shift_count_value)));
                            }
                            else
                            {
#line 1229 "SequencePathModule.cs"
                                csharp2cuda_temp_511 = true;
                            }
#line 1229 "SequencePathModule.cs"
                            bool csharp2cuda_temp_512;
#line 1229 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_511))
                            {
#line 1229 "SequencePathModule.cs"
                                csharp2cuda_temp_512 = (!(isfinite(shift_count_value)));
                            }
                            else
                            {
#line 1229 "SequencePathModule.cs"
                                csharp2cuda_temp_512 = true;
                            }
                            if (csharp2cuda_temp_512)
                            {
#line 1230 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 1226 "SequencePathModule.cs"
                        int* csharp2cuda_temp_507 = &(shift_index);
#line 1226 "SequencePathModule.cs"
                        int csharp2cuda_temp_508 = *(csharp2cuda_temp_507);
                        (*(csharp2cuda_temp_507) = csharp2cuda_i32_add(csharp2cuda_temp_508, blockDim.x));
                    }
                }
#line 1232 "SequencePathModule.cs"
                __syncthreads();
#line 1233 "SequencePathModule.cs"
                float csharp2cuda_temp_513 = (output)->scalar_value;
#line 1233 "SequencePathModule.cs"
                int shift_offset = csharp2cuda_f64_to_i32(csharp2cuda_temp_513);
#line 1234 "SequencePathModule.cs"
                float shift_fill = 0.0f;
#line 1235 "SequencePathModule.cs"
#line 1235 "SequencePathModule.cs"
                bool csharp2cuda_temp_514 = (output)->valid;
#line 1235 "SequencePathModule.cs"
                bool csharp2cuda_temp_515;
#line 1235 "SequencePathModule.cs"
                if (csharp2cuda_temp_514)
                {
#line 1235 "SequencePathModule.cs"
                    csharp2cuda_temp_515 = (!(shift_sibling));
                }
                else
                {
#line 1235 "SequencePathModule.cs"
                    csharp2cuda_temp_515 = false;
                }
                if (csharp2cuda_temp_515)
                {
#line 1236 "SequencePathModule.cs"
#line 1236 "SequencePathModule.cs"
                    float* csharp2cuda_temp_516 = &(shift_fill);
#line 1236 "SequencePathModule.cs"
                    float csharp2cuda_temp_517 = (shift_fill_input)->scalar_value;
                    (*(csharp2cuda_temp_516) = csharp2cuda_temp_517);
                }
#line 1237 "SequencePathModule.cs"
                {
#line 1237 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1237 "SequencePathModule.cs"
                        bool csharp2cuda_temp_520 = (output)->valid;
#line 1237 "SequencePathModule.cs"
                        bool csharp2cuda_temp_521;
#line 1237 "SequencePathModule.cs"
                        if (csharp2cuda_temp_520)
                        {
#line 1237 "SequencePathModule.cs"
                            csharp2cuda_temp_521 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1237 "SequencePathModule.cs"
                            csharp2cuda_temp_521 = false;
                        }
                        if (!(csharp2cuda_temp_521))
                            break;
#line 1238 "SequencePathModule.cs"
                        {
#line 1239 "SequencePathModule.cs"
                            bool shift_available = false;
#line 1240 "SequencePathModule.cs"
                            int shift_source = 0;
#line 1241 "SequencePathModule.cs"
                            if (shift_forward)
#line 1242 "SequencePathModule.cs"
                            {
#line 1243 "SequencePathModule.cs"
                                if (((shift_index) < (csharp2cuda_i32_sub(shift_rows, shift_offset))))
#line 1244 "SequencePathModule.cs"
                                {
#line 1245 "SequencePathModule.cs"
#line 1245 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_522 = &(shift_source);
                                    (*(csharp2cuda_temp_522) = csharp2cuda_i32_add(shift_index, shift_offset));
#line 1246 "SequencePathModule.cs"
#line 1246 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_523 = &(shift_available);
#line 1246 "SequencePathModule.cs"
                                    float csharp2cuda_temp_524 = (shift_counts)[shift_source];
#line 1246 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_525;
#line 1246 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_524) >= (((float)(shift_offset)))))
                                    {
#line 1246 "SequencePathModule.cs"
                                        csharp2cuda_temp_525 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1246 "SequencePathModule.cs"
                                        csharp2cuda_temp_525 = false;
                                    }
                                    (*(csharp2cuda_temp_523) = csharp2cuda_temp_525);
                                }
                            }
                            else
                            {
#line 1249 "SequencePathModule.cs"
                                if (((shift_index) >= (shift_offset)))
#line 1250 "SequencePathModule.cs"
                                {
#line 1251 "SequencePathModule.cs"
#line 1251 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_526 = &(shift_source);
                                    (*(csharp2cuda_temp_526) = csharp2cuda_i32_sub(shift_index, shift_offset));
#line 1252 "SequencePathModule.cs"
#line 1252 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_527 = &(shift_available);
#line 1252 "SequencePathModule.cs"
                                    float csharp2cuda_temp_528 = (shift_counts)[shift_index];
#line 1252 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_529;
#line 1252 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_528) >= (((float)(shift_offset)))))
                                    {
#line 1252 "SequencePathModule.cs"
                                        csharp2cuda_temp_529 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1252 "SequencePathModule.cs"
                                        csharp2cuda_temp_529 = false;
                                    }
                                    (*(csharp2cuda_temp_527) = csharp2cuda_temp_529);
                                }
                            }
#line 1254 "SequencePathModule.cs"
                            if (shift_sibling)
                            {
#line 1255 "SequencePathModule.cs"
#line 1255 "SequencePathModule.cs"
                                int* csharp2cuda_temp_530 = &((shift_boolean)[shift_index]);
                                (*(csharp2cuda_temp_530) = shift_available);
                            }
                            else
                            {
#line 1257 "SequencePathModule.cs"
#line 1257 "SequencePathModule.cs"
                                float* csharp2cuda_temp_531 = &((result)[shift_index]);
#line 1257 "SequencePathModule.cs"
                                float csharp2cuda_temp_532;
#line 1257 "SequencePathModule.cs"
                                if (shift_available)
                                {
#line 1257 "SequencePathModule.cs"
                                    csharp2cuda_temp_532 = (a)[shift_source];
                                }
                                else
                                {
#line 1257 "SequencePathModule.cs"
                                    csharp2cuda_temp_532 = shift_fill;
                                }
                                (*(csharp2cuda_temp_531) = csharp2cuda_temp_532);
                            }
                        }
#line 1237 "SequencePathModule.cs"
                        int* csharp2cuda_temp_518 = &(shift_index);
#line 1237 "SequencePathModule.cs"
                        int csharp2cuda_temp_519 = *(csharp2cuda_temp_518);
                        (*(csharp2cuda_temp_518) = csharp2cuda_i32_add(csharp2cuda_temp_519, blockDim.x));
                    }
                }
#line 1259 "SequencePathModule.cs"
                break;
            }
#line 1261 "SequencePathModule.cs"
        case 37:
        case 38:
        case 39:
        case 40:
        case 41:
        case 42:
#line 1267 "SequencePathModule.cs"
            mathblocks_sequence_offsets(opcode, inputs, input_count, output);
#line 1268 "SequencePathModule.cs"
            break;
#line 1276 "SequencePathModule.cs"
        case 43:
        case 44:
#line 1278 "SequencePathModule.cs"
            {
#line 1279 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_533;
#line 1279 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1279 "SequencePathModule.cs"
                    csharp2cuda_temp_533 = (inputs)[3];
                }
                else
                {
#line 1279 "SequencePathModule.cs"
                    csharp2cuda_temp_533 = ((MathBlockSlot*)(nullptr));
                }
#line 1279 "SequencePathModule.cs"
                const MathBlockSlot* start_slot = csharp2cuda_temp_533;
#line 1280 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_534;
#line 1280 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1280 "SequencePathModule.cs"
                    csharp2cuda_temp_534 = (inputs)[4];
                }
                else
                {
#line 1280 "SequencePathModule.cs"
                    csharp2cuda_temp_534 = ((MathBlockSlot*)(nullptr));
                }
#line 1280 "SequencePathModule.cs"
                const MathBlockSlot* end_slot = csharp2cuda_temp_534;
#line 1281 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_535;
#line 1281 "SequencePathModule.cs"
                if (((input_count) > (5)))
                {
#line 1281 "SequencePathModule.cs"
                    csharp2cuda_temp_535 = (inputs)[5];
                }
                else
                {
#line 1281 "SequencePathModule.cs"
                    csharp2cuda_temp_535 = ((MathBlockSlot*)(nullptr));
                }
#line 1281 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_535;
#line 1282 "SequencePathModule.cs"
                int* csharp2cuda_temp_536;
#line 1282 "SequencePathModule.cs"
                if (((((void*)(second))) == (((void*)(nullptr)))))
                {
#line 1282 "SequencePathModule.cs"
                    csharp2cuda_temp_536 = ((int*)(nullptr));
                }
                else
                {
#line 1282 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_537 = (second)->data_pointer;
#line 1282 "SequencePathModule.cs"
                    csharp2cuda_temp_536 = ((int*)(csharp2cuda_temp_537));
                }
#line 1282 "SequencePathModule.cs"
                const int* available = csharp2cuda_temp_536;
#line 1283 "SequencePathModule.cs"
                float* csharp2cuda_temp_538;
#line 1283 "SequencePathModule.cs"
                if (((((void*)(third))) == (((void*)(nullptr)))))
                {
#line 1283 "SequencePathModule.cs"
                    csharp2cuda_temp_538 = ((float*)(nullptr));
                }
                else
                {
#line 1283 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_539 = (third)->data_pointer;
#line 1283 "SequencePathModule.cs"
                    csharp2cuda_temp_538 = ((float*)(csharp2cuda_temp_539));
                }
#line 1283 "SequencePathModule.cs"
                const float* counts = csharp2cuda_temp_538;
#line 1284 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_540 = (output)->data_pointer;
#line 1284 "SequencePathModule.cs"
                int* flags = ((int*)(csharp2cuda_temp_540));
#line 1285 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1286 "SequencePathModule.cs"
                {
#line 1287 "SequencePathModule.cs"
                    int count = (first)->count;
#line 1288 "SequencePathModule.cs"
                    float start = (start_slot)->scalar_value;
#line 1289 "SequencePathModule.cs"
                    float end = (end_slot)->scalar_value;
#line 1290 "SequencePathModule.cs"
                    float fill = 0.0f;
#line 1291 "SequencePathModule.cs"
                    if (((opcode) == (43)))
                    {
#line 1292 "SequencePathModule.cs"
#line 1292 "SequencePathModule.cs"
                        float* csharp2cuda_temp_541 = &(fill);
#line 1292 "SequencePathModule.cs"
                        float csharp2cuda_temp_542 = (fill_slot)->scalar_value;
                        (*(csharp2cuda_temp_541) = csharp2cuda_temp_542);
                    }
#line 1293 "SequencePathModule.cs"
#line 1293 "SequencePathModule.cs"
                    bool csharp2cuda_temp_543 = mathblocks_sequence_set_vector_shape(output, count);
                    if ((!(csharp2cuda_temp_543)))
                    {
#line 1294 "SequencePathModule.cs"
                        break;
                    }
#line 1295 "SequencePathModule.cs"
#line 1295 "SequencePathModule.cs"
                    bool csharp2cuda_temp_544 = (start_slot)->valid;
#line 1295 "SequencePathModule.cs"
                    bool csharp2cuda_temp_545;
#line 1295 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_544))))
                    {
#line 1295 "SequencePathModule.cs"
                        bool csharp2cuda_temp_546 = (end_slot)->valid;
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_545 = (!(csharp2cuda_temp_546));
                    }
                    else
                    {
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_545 = true;
                    }
#line 1295 "SequencePathModule.cs"
                    bool csharp2cuda_temp_547;
#line 1295 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_545))
                    {
#line 1295 "SequencePathModule.cs"
                        bool csharp2cuda_temp_548;
#line 1295 "SequencePathModule.cs"
                        if (((opcode) == (43)))
                        {
#line 1295 "SequencePathModule.cs"
                            bool csharp2cuda_temp_549 = (fill_slot)->valid;
#line 1295 "SequencePathModule.cs"
                            csharp2cuda_temp_548 = (!(csharp2cuda_temp_549));
                        }
                        else
                        {
#line 1295 "SequencePathModule.cs"
                            csharp2cuda_temp_548 = false;
                        }
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_547 = csharp2cuda_temp_548;
                    }
                    else
                    {
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_547 = true;
                    }
#line 1295 "SequencePathModule.cs"
                    bool csharp2cuda_temp_550;
#line 1295 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_547))
                    {
#line 1296 "SequencePathModule.cs"
                        int csharp2cuda_temp_551 = (second)->count;
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_550 = ((csharp2cuda_temp_551) != (count));
                    }
                    else
                    {
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_550 = true;
                    }
#line 1295 "SequencePathModule.cs"
                    bool csharp2cuda_temp_552;
#line 1295 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_550))
                    {
#line 1296 "SequencePathModule.cs"
                        int csharp2cuda_temp_553 = (third)->count;
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_552 = ((csharp2cuda_temp_553) != (count));
                    }
                    else
                    {
#line 1295 "SequencePathModule.cs"
                        csharp2cuda_temp_552 = true;
                    }
                    if (csharp2cuda_temp_552)
#line 1297 "SequencePathModule.cs"
                    {
#line 1298 "SequencePathModule.cs"
#line 1298 "SequencePathModule.cs"
                        int* csharp2cuda_temp_554 = &((output)->valid);
                        (*(csharp2cuda_temp_554) = 0);
                    }
#line 1300 "SequencePathModule.cs"
#line 1300 "SequencePathModule.cs"
                    bool csharp2cuda_temp_555;
#line 1300 "SequencePathModule.cs"
                    if (!((!(isfinite(start)))))
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_555 = (!(isfinite(end)));
                    }
                    else
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_555 = true;
                    }
#line 1300 "SequencePathModule.cs"
                    bool csharp2cuda_temp_556;
#line 1300 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_555))
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_556 = ((start) != (floorf(start)));
                    }
                    else
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_556 = true;
                    }
#line 1300 "SequencePathModule.cs"
                    bool csharp2cuda_temp_557;
#line 1300 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_556))
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_557 = ((end) != (floorf(end)));
                    }
                    else
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_557 = true;
                    }
#line 1300 "SequencePathModule.cs"
                    bool csharp2cuda_temp_558;
#line 1300 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_557))
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_558 = ((start) > (end));
                    }
                    else
                    {
#line 1300 "SequencePathModule.cs"
                        csharp2cuda_temp_558 = true;
                    }
                    if (csharp2cuda_temp_558)
#line 1302 "SequencePathModule.cs"
                    {
#line 1303 "SequencePathModule.cs"
#line 1303 "SequencePathModule.cs"
                        int* csharp2cuda_temp_559 = &((output)->valid);
                        (*(csharp2cuda_temp_559) = 0);
                    }
#line 1305 "SequencePathModule.cs"
                    {
#line 1305 "SequencePathModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 1305 "SequencePathModule.cs"
                            bool csharp2cuda_temp_561 = (output)->valid;
#line 1305 "SequencePathModule.cs"
                            bool csharp2cuda_temp_562;
#line 1305 "SequencePathModule.cs"
                            if (csharp2cuda_temp_561)
                            {
#line 1305 "SequencePathModule.cs"
                                csharp2cuda_temp_562 = ((row) < (count));
                            }
                            else
                            {
#line 1305 "SequencePathModule.cs"
                                csharp2cuda_temp_562 = false;
                            }
                            if (!(csharp2cuda_temp_562))
                                break;
#line 1306 "SequencePathModule.cs"
#line 1306 "SequencePathModule.cs"
                            float csharp2cuda_temp_563 = (counts)[row];
#line 1306 "SequencePathModule.cs"
                            bool csharp2cuda_temp_564;
#line 1306 "SequencePathModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_563)))))
                            {
#line 1306 "SequencePathModule.cs"
                                float csharp2cuda_temp_565 = (counts)[row];
#line 1306 "SequencePathModule.cs"
                                csharp2cuda_temp_564 = ((csharp2cuda_temp_565) < (0.0f));
                            }
                            else
                            {
#line 1306 "SequencePathModule.cs"
                                csharp2cuda_temp_564 = true;
                            }
#line 1306 "SequencePathModule.cs"
                            bool csharp2cuda_temp_566;
#line 1306 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_564))
                            {
#line 1306 "SequencePathModule.cs"
                                float csharp2cuda_temp_567 = (counts)[row];
#line 1306 "SequencePathModule.cs"
                                float csharp2cuda_temp_568 = (counts)[row];
#line 1306 "SequencePathModule.cs"
                                csharp2cuda_temp_566 = ((csharp2cuda_temp_567) != (floorf(csharp2cuda_temp_568)));
                            }
                            else
                            {
#line 1306 "SequencePathModule.cs"
                                csharp2cuda_temp_566 = true;
                            }
                            if (csharp2cuda_temp_566)
                            {
#line 1307 "SequencePathModule.cs"
#line 1307 "SequencePathModule.cs"
                                int* csharp2cuda_temp_569 = &((output)->valid);
                                (*(csharp2cuda_temp_569) = 0);
                            }
#line 1305 "SequencePathModule.cs"
                            int* csharp2cuda_temp_560 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_560));
                        }
                    }
#line 1308 "SequencePathModule.cs"
                    int segment_start = 0;
#line 1309 "SequencePathModule.cs"
                    while (true)
                    {
#line 1309 "SequencePathModule.cs"
                        bool csharp2cuda_temp_570 = (output)->valid;
#line 1309 "SequencePathModule.cs"
                        bool csharp2cuda_temp_571;
#line 1309 "SequencePathModule.cs"
                        if (csharp2cuda_temp_570)
                        {
#line 1309 "SequencePathModule.cs"
                            csharp2cuda_temp_571 = ((segment_start) < (count));
                        }
                        else
                        {
#line 1309 "SequencePathModule.cs"
                            csharp2cuda_temp_571 = false;
                        }
                        if (!(csharp2cuda_temp_571))
                            break;
#line 1310 "SequencePathModule.cs"
                        {
#line 1311 "SequencePathModule.cs"
                            int segment_end = csharp2cuda_i32_add(segment_start, 1);
#line 1312 "SequencePathModule.cs"
                            while (true)
                            {
#line 1312 "SequencePathModule.cs"
                                bool csharp2cuda_temp_572;
#line 1312 "SequencePathModule.cs"
                                if (((segment_end) < (count)))
                                {
#line 1312 "SequencePathModule.cs"
                                    float csharp2cuda_temp_573 = (counts)[segment_end];
#line 1312 "SequencePathModule.cs"
                                    csharp2cuda_temp_572 = ((csharp2cuda_temp_573) != (0.0f));
                                }
                                else
                                {
#line 1312 "SequencePathModule.cs"
                                    csharp2cuda_temp_572 = false;
                                }
                                if (!(csharp2cuda_temp_572))
                                    break;
#line 1313 "SequencePathModule.cs"
#line 1313 "SequencePathModule.cs"
                                int* csharp2cuda_temp_574 = &(segment_end);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_574));
                            }
#line 1314 "SequencePathModule.cs"
                            int low_position = segment_start;
#line 1315 "SequencePathModule.cs"
                            float low_sum = 0.0f;
#line 1316 "SequencePathModule.cs"
                            int low_missing = 0;
#line 1317 "SequencePathModule.cs"
                            int high_position = segment_start;
#line 1318 "SequencePathModule.cs"
                            float high_sum = 0.0f;
#line 1319 "SequencePathModule.cs"
                            int high_missing = 0;
#line 1320 "SequencePathModule.cs"
                            {
#line 1320 "SequencePathModule.cs"
                                int row = segment_start;
                                while (true)
                                {
                                    if (!(((row) < (segment_end))))
                                        break;
#line 1321 "SequencePathModule.cs"
                                    {
#line 1322 "SequencePathModule.cs"
                                        float low = __fadd_rn(((float)(row)), start);
#line 1323 "SequencePathModule.cs"
                                        float high = __fadd_rn(((float)(row)), end);
#line 1324 "SequencePathModule.cs"
                                        bool row_valid = false;
#line 1325 "SequencePathModule.cs"
                                        float difference = 0.0f;
#line 1326 "SequencePathModule.cs"
#line 1326 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_576;
#line 1326 "SequencePathModule.cs"
                                        if (((low) >= (((float)(segment_start)))))
                                        {
#line 1326 "SequencePathModule.cs"
                                            csharp2cuda_temp_576 = ((high) < (((float)(segment_end))));
                                        }
                                        else
                                        {
#line 1326 "SequencePathModule.cs"
                                            csharp2cuda_temp_576 = false;
                                        }
                                        if (csharp2cuda_temp_576)
#line 1327 "SequencePathModule.cs"
                                        {
#line 1328 "SequencePathModule.cs"
                                            int low_target = csharp2cuda_f64_to_i32(low);
#line 1329 "SequencePathModule.cs"
                                            int high_target = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(high), 1);
#line 1330 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((low_position) < (low_target))))
                                                    break;
#line 1331 "SequencePathModule.cs"
                                                {
#line 1332 "SequencePathModule.cs"
#line 1332 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_577 = (available)[low_position];
                                                    if (((csharp2cuda_temp_577) != (0)))
                                                    {
#line 1333 "SequencePathModule.cs"
#line 1333 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_578 = &(low_sum);
#line 1333 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_579 = *(csharp2cuda_temp_578);
#line 1333 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_580 = (a)[low_position];
                                                        (*(csharp2cuda_temp_578) = __fadd_rn(csharp2cuda_temp_579, csharp2cuda_temp_580));
                                                    }
                                                    else
                                                    {
#line 1335 "SequencePathModule.cs"
#line 1335 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_581 = &(low_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_581));
                                                    }
#line 1336 "SequencePathModule.cs"
#line 1336 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_582 = &(low_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_582));
                                                }
                                            }
#line 1338 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((high_position) < (high_target))))
                                                    break;
#line 1339 "SequencePathModule.cs"
                                                {
#line 1340 "SequencePathModule.cs"
#line 1340 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_583 = (available)[high_position];
                                                    if (((csharp2cuda_temp_583) != (0)))
                                                    {
#line 1341 "SequencePathModule.cs"
#line 1341 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_584 = &(high_sum);
#line 1341 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_585 = *(csharp2cuda_temp_584);
#line 1341 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_586 = (a)[high_position];
                                                        (*(csharp2cuda_temp_584) = __fadd_rn(csharp2cuda_temp_585, csharp2cuda_temp_586));
                                                    }
                                                    else
                                                    {
#line 1343 "SequencePathModule.cs"
#line 1343 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_587 = &(high_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_587));
                                                    }
#line 1344 "SequencePathModule.cs"
#line 1344 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_588 = &(high_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_588));
                                                }
                                            }
#line 1346 "SequencePathModule.cs"
#line 1346 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_589 = &(difference);
                                            (*(csharp2cuda_temp_589) = __fsub_rn(high_sum, low_sum));
#line 1347 "SequencePathModule.cs"
#line 1347 "SequencePathModule.cs"
                                            bool* csharp2cuda_temp_590 = &(row_valid);
#line 1347 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_591;
#line 1347 "SequencePathModule.cs"
                                            if (((low_missing) == (high_missing)))
                                            {
#line 1347 "SequencePathModule.cs"
                                                csharp2cuda_temp_591 = isfinite(difference);
                                            }
                                            else
                                            {
#line 1347 "SequencePathModule.cs"
                                                csharp2cuda_temp_591 = false;
                                            }
                                            (*(csharp2cuda_temp_590) = csharp2cuda_temp_591);
                                        }
#line 1349 "SequencePathModule.cs"
                                        if (((opcode) == (44)))
                                        {
#line 1350 "SequencePathModule.cs"
#line 1350 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_592 = &((flags)[row]);
#line 1350 "SequencePathModule.cs"
                                            int csharp2cuda_temp_593;
#line 1350 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1350 "SequencePathModule.cs"
                                                csharp2cuda_temp_593 = 1;
                                            }
                                            else
                                            {
#line 1350 "SequencePathModule.cs"
                                                csharp2cuda_temp_593 = 0;
                                            }
                                            (*(csharp2cuda_temp_592) = csharp2cuda_temp_593);
                                        }
                                        else
                                        {
#line 1352 "SequencePathModule.cs"
#line 1352 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_594 = &((result)[row]);
#line 1352 "SequencePathModule.cs"
                                            float csharp2cuda_temp_595;
#line 1352 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1352 "SequencePathModule.cs"
                                                csharp2cuda_temp_595 = difference;
                                            }
                                            else
                                            {
#line 1352 "SequencePathModule.cs"
                                                csharp2cuda_temp_595 = fill;
                                            }
                                            (*(csharp2cuda_temp_594) = csharp2cuda_temp_595);
                                        }
                                    }
#line 1320 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_575 = &(row);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_575));
                                }
                            }
#line 1354 "SequencePathModule.cs"
#line 1354 "SequencePathModule.cs"
                            int* csharp2cuda_temp_596 = &(segment_start);
                            (*(csharp2cuda_temp_596) = segment_end);
                        }
                    }
                }
#line 1357 "SequencePathModule.cs"
                break;
            }
#line 1360 "SequencePathModule.cs"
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
#line 1370 "SequencePathModule.cs"
            mathblocks_sequence_masked(opcode, inputs, input_count, output);
#line 1371 "SequencePathModule.cs"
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

#line 211 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value)
#line 217 "SequencePathModule.cs"
{
#line 218 "SequencePathModule.cs"
#line 218 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 218 "SequencePathModule.cs"
    if (!(((count) <= (0))))
    {
#line 218 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((threshold) < (0.0f));
    }
    else
    {
#line 218 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 219 "SequencePathModule.cs"
        return false;
    }
#line 220 "SequencePathModule.cs"
    long long recurrent = ((long long)(0));
#line 221 "SequencePathModule.cs"
    long long total = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 222 "SequencePathModule.cs"
    {
#line 222 "SequencePathModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 223 "SequencePathModule.cs"
            {
#line 223 "SequencePathModule.cs"
                int right = 0;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 224 "SequencePathModule.cs"
#line 224 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[left];
#line 224 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[right];
                    if (((fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4))) <= (threshold)))
                    {
#line 225 "SequencePathModule.cs"
#line 225 "SequencePathModule.cs"
                        long long* csharp2cuda_temp_5 = &(recurrent);
                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                    }
#line 223 "SequencePathModule.cs"
                    int* csharp2cuda_temp_2 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                }
            }
#line 222 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 226 "SequencePathModule.cs"
#line 226 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
#line 226 "SequencePathModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(((float)(recurrent)), ((float)(total)));
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 227 "SequencePathModule.cs"
    return true;
}

#line 112 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result)
#line 118 "SequencePathModule.cs"
{
#line 119 "SequencePathModule.cs"
    float sum = 0.0f;
#line 120 "SequencePathModule.cs"
    {
#line 120 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 121 "SequencePathModule.cs"
#line 121 "SequencePathModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 121 "SequencePathModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 121 "SequencePathModule.cs"
            float csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 120 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 122 "SequencePathModule.cs"
#line 122 "SequencePathModule.cs"
    float* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 123 "SequencePathModule.cs"
    {
#line 123 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 124 "SequencePathModule.cs"
            {
#line 125 "SequencePathModule.cs"
#line 125 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 125 "SequencePathModule.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 125 "SequencePathModule.cs"
                float csharp2cuda_temp_8 = (values)[index];
#line 125 "SequencePathModule.cs"
                float csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, __fsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 126 "SequencePathModule.cs"
#line 126 "SequencePathModule.cs"
                float* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 123 "SequencePathModule.cs"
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
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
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

#line 231 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced)
#line 236 "SequencePathModule.cs"
{
#line 237 "SequencePathModule.cs"
    int changes = 0;
#line 238 "SequencePathModule.cs"
    int previous = 0;
#line 239 "SequencePathModule.cs"
    int csharp2cuda_temp_0;
#line 239 "SequencePathModule.cs"
    if (differenced)
    {
#line 239 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 239 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 0;
    }
#line 239 "SequencePathModule.cs"
    int start = csharp2cuda_temp_0;
#line 240 "SequencePathModule.cs"
    {
#line 240 "SequencePathModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 241 "SequencePathModule.cs"
            {
#line 242 "SequencePathModule.cs"
                float csharp2cuda_temp_2;
#line 242 "SequencePathModule.cs"
                if (differenced)
                {
#line 242 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 242 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 242 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = __fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 242 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
#line 242 "SequencePathModule.cs"
                float difference = csharp2cuda_temp_2;
#line 243 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 243 "SequencePathModule.cs"
                if (((difference) > (0.0f)))
                {
#line 243 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = 1;
                }
                else
                {
#line 243 "SequencePathModule.cs"
                    int csharp2cuda_temp_6;
#line 243 "SequencePathModule.cs"
                    if (((difference) < (0.0f)))
                    {
#line 243 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_i32_neg(1);
                    }
                    else
                    {
#line 243 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = 0;
                    }
#line 243 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = csharp2cuda_temp_6;
                }
#line 243 "SequencePathModule.cs"
                int current = csharp2cuda_temp_5;
#line 244 "SequencePathModule.cs"
                if (((current) == (0)))
                {
#line 245 "SequencePathModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 246 "SequencePathModule.cs"
#line 246 "SequencePathModule.cs"
                bool csharp2cuda_temp_7;
#line 246 "SequencePathModule.cs"
                if (((previous) != (0)))
                {
#line 246 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = ((current) != (previous));
                }
                else
                {
#line 246 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = false;
                }
                if (csharp2cuda_temp_7)
                {
#line 247 "SequencePathModule.cs"
#line 247 "SequencePathModule.cs"
                    int* csharp2cuda_temp_8 = &(changes);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
                }
#line 248 "SequencePathModule.cs"
#line 248 "SequencePathModule.cs"
                int* csharp2cuda_temp_9 = &(previous);
                (*(csharp2cuda_temp_9) = current);
            }
            csharp2cuda_for_continue_0:
#line 240 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 250 "SequencePathModule.cs"
    return ((float)(changes));
}

#line 189 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value)
#line 196 "SequencePathModule.cs"
{
#line 197 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 198 "SequencePathModule.cs"
        return false;
    }
#line 199 "SequencePathModule.cs"
    if ((!(((order) > (0.0f)))))
    {
#line 200 "SequencePathModule.cs"
        return false;
    }
#line 201 "SequencePathModule.cs"
    float total = 0.0f;
#line 202 "SequencePathModule.cs"
    {
#line 202 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 203 "SequencePathModule.cs"
            {
#line 204 "SequencePathModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 204 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 204 "SequencePathModule.cs"
                float change = fabsf(__fsub_rn(csharp2cuda_temp_1, csharp2cuda_temp_2));
#line 205 "SequencePathModule.cs"
#line 205 "SequencePathModule.cs"
                float* csharp2cuda_temp_3 = &(total);
#line 205 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 205 "SequencePathModule.cs"
                float csharp2cuda_temp_5;
#line 205 "SequencePathModule.cs"
                if (absolute)
                {
#line 205 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = change;
                }
                else
                {
#line 205 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = mathblocks_power(change, order);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
            }
#line 202 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 207 "SequencePathModule.cs"
#line 207 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
    (*(csharp2cuda_temp_6) = total);
#line 208 "SequencePathModule.cs"
    return isfinite(total);
}