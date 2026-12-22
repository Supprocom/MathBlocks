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

#line 45 "SequencePathModule.cs"
struct MathBlockSequencePathRun
{
    int start;
    int length;
    float value;
};

#line 485 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value);

#line 451 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above);

#line 285 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 214 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum);

#line 308 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 250 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 226 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 200 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions);

#line 102 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 470 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count);

#line 575 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result);

#line 585 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset);

#line 603 "SequencePathModule.cs"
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

#line 676 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 91 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value);

#line 750 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 52 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result);

#line 108 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output);

#line 351 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks);

#line 532 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value);

#line 406 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum);

#line 433 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result);

#line 72 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns);

#line 58 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count);

#line 552 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced);

#line 510 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value);

#line 485 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const float* values,
    int count,
    bool relative,
    float* value)
#line 491 "SequencePathModule.cs"
{
#line 492 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 493 "SequencePathModule.cs"
        return false;
    }
#line 494 "SequencePathModule.cs"
    float maximum = (values)[0];
#line 495 "SequencePathModule.cs"
    float decline = 0.0f;
#line 496 "SequencePathModule.cs"
    {
#line 496 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 497 "SequencePathModule.cs"
            {
#line 499 "SequencePathModule.cs"
#line 499 "SequencePathModule.cs"
                float* csharp2cuda_temp_1 = &(maximum);
#line 499 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_maximum(maximum, csharp2cuda_temp_2));
#line 500 "SequencePathModule.cs"
                float csharp2cuda_temp_3;
#line 500 "SequencePathModule.cs"
                if ((!(relative)))
                {
#line 501 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[index];
#line 500 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fsub_rn(maximum, csharp2cuda_temp_4);
                }
                else
                {
#line 502 "SequencePathModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
#line 500 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __fdiv_rn(__fsub_rn(maximum, csharp2cuda_temp_5), maximum);
                }
#line 500 "SequencePathModule.cs"
                float candidate = csharp2cuda_temp_3;
#line 503 "SequencePathModule.cs"
#line 503 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(decline);
                (*(csharp2cuda_temp_6) = mathblocks_maximum(decline, candidate));
            }
#line 496 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 505 "SequencePathModule.cs"
#line 505 "SequencePathModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = decline);
#line 506 "SequencePathModule.cs"
    return isfinite(decline);
}

#line 451 "SequencePathModule.cs"
__device__ float mathblocks_sequence_first_passage_value(
    const float* values,
    int count,
    float threshold,
    bool at_or_above)
#line 457 "SequencePathModule.cs"
{
#line 458 "SequencePathModule.cs"
    int result_index = -1;
#line 459 "SequencePathModule.cs"
    {
#line 459 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 460 "SequencePathModule.cs"
            {
#line 461 "SequencePathModule.cs"
#line 461 "SequencePathModule.cs"
                bool csharp2cuda_temp_1;
#line 461 "SequencePathModule.cs"
                if (at_or_above)
                {
#line 461 "SequencePathModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 461 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_2) >= (threshold));
                }
                else
                {
#line 461 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 461 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) <= (threshold));
                }
                if (csharp2cuda_temp_1)
#line 462 "SequencePathModule.cs"
                {
#line 463 "SequencePathModule.cs"
#line 463 "SequencePathModule.cs"
                    int* csharp2cuda_temp_4 = &(result_index);
                    (*(csharp2cuda_temp_4) = index);
#line 464 "SequencePathModule.cs"
                    break;
                }
            }
#line 459 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 467 "SequencePathModule.cs"
    return ((float)(result_index));
}

#line 285 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 295 "SequencePathModule.cs"
{
#line 296 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 296 "SequencePathModule.cs"
    int position = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 297 "SequencePathModule.cs"
#line 297 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((heap)[position]);
    (*(csharp2cuda_temp_1) = item);
#line 298 "SequencePathModule.cs"
#line 298 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((positions)[item]);
    (*(csharp2cuda_temp_2) = position);
#line 299 "SequencePathModule.cs"
#line 299 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((kinds)[item]);
    (*(csharp2cuda_temp_3) = kind);
#line 300 "SequencePathModule.cs"
    mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
}

#line 214 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum)
#line 220 "SequencePathModule.cs"
{
#line 221 "SequencePathModule.cs"
#line 221 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 221 "SequencePathModule.cs"
    if (maximum)
    {
#line 222 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = (ranks)[left];
#line 222 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = (ranks)[right];
#line 221 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
    }
    else
    {
#line 223 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (ranks)[left];
#line 223 "SequencePathModule.cs"
        int csharp2cuda_temp_4 = (ranks)[right];
#line 221 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_3) < (csharp2cuda_temp_4));
    }
    return csharp2cuda_temp_0;
}

#line 308 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 317 "SequencePathModule.cs"
{
#line 318 "SequencePathModule.cs"
    int position = (positions)[item];
#line 319 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 319 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_pre_decrement(*(csharp2cuda_temp_0));
#line 319 "SequencePathModule.cs"
    int replacement = (heap)[csharp2cuda_temp_1];
#line 320 "SequencePathModule.cs"
#line 320 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((kinds)[item]);
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_neg(1));
#line 321 "SequencePathModule.cs"
#line 321 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((positions)[item]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_neg(1));
#line 322 "SequencePathModule.cs"
#line 322 "SequencePathModule.cs"
    int csharp2cuda_temp_4 = *(count);
    if (((position) >= (csharp2cuda_temp_4)))
    {
#line 323 "SequencePathModule.cs"
        return;
    }
#line 324 "SequencePathModule.cs"
#line 324 "SequencePathModule.cs"
    int* csharp2cuda_temp_5 = &((heap)[position]);
    (*(csharp2cuda_temp_5) = replacement);
#line 325 "SequencePathModule.cs"
#line 325 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[replacement]);
    (*(csharp2cuda_temp_6) = position);
#line 326 "SequencePathModule.cs"
#line 326 "SequencePathModule.cs"
    bool csharp2cuda_temp_7;
#line 326 "SequencePathModule.cs"
    if (((position) > (0)))
    {
#line 327 "SequencePathModule.cs"
        int csharp2cuda_temp_8 = (heap)[position];
#line 328 "SequencePathModule.cs"
        int csharp2cuda_temp_9 = (heap)[csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1)];
#line 326 "SequencePathModule.cs"
        csharp2cuda_temp_7 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_8, csharp2cuda_temp_9, ranks, maximum);
    }
    else
    {
#line 326 "SequencePathModule.cs"
        csharp2cuda_temp_7 = false;
    }
    if (csharp2cuda_temp_7)
#line 331 "SequencePathModule.cs"
    {
#line 332 "SequencePathModule.cs"
        mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
    }
    else
#line 340 "SequencePathModule.cs"
    {
#line 341 "SequencePathModule.cs"
#line 343 "SequencePathModule.cs"
        int csharp2cuda_temp_10 = *(count);
        mathblocks_sequence_heap_sift_down(heap, csharp2cuda_temp_10, position, positions, ranks, maximum);
    }
}

#line 250 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 258 "SequencePathModule.cs"
{
#line 259 "SequencePathModule.cs"
    while (true)
    {
        if (!(true))
            break;
#line 260 "SequencePathModule.cs"
        {
#line 261 "SequencePathModule.cs"
            int left = csharp2cuda_i32_add(csharp2cuda_i32_mul(position, 2), 1);
#line 262 "SequencePathModule.cs"
            if (((left) >= (count)))
            {
#line 263 "SequencePathModule.cs"
                return;
            }
#line 264 "SequencePathModule.cs"
            int right = csharp2cuda_i32_add(left, 1);
#line 265 "SequencePathModule.cs"
            bool csharp2cuda_temp_0;
#line 265 "SequencePathModule.cs"
            if (((right) < (count)))
            {
#line 266 "SequencePathModule.cs"
                int csharp2cuda_temp_1 = (heap)[right];
#line 267 "SequencePathModule.cs"
                int csharp2cuda_temp_2 = (heap)[left];
#line 265 "SequencePathModule.cs"
                csharp2cuda_temp_0 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_1, csharp2cuda_temp_2, ranks, maximum);
            }
            else
            {
#line 265 "SequencePathModule.cs"
                csharp2cuda_temp_0 = false;
            }
#line 265 "SequencePathModule.cs"
            int csharp2cuda_temp_3;
#line 265 "SequencePathModule.cs"
            if (csharp2cuda_temp_0)
            {
#line 265 "SequencePathModule.cs"
                csharp2cuda_temp_3 = right;
            }
            else
            {
#line 265 "SequencePathModule.cs"
                csharp2cuda_temp_3 = left;
            }
#line 265 "SequencePathModule.cs"
            int selected = csharp2cuda_temp_3;
#line 272 "SequencePathModule.cs"
#line 273 "SequencePathModule.cs"
            int csharp2cuda_temp_4 = (heap)[selected];
#line 274 "SequencePathModule.cs"
            int csharp2cuda_temp_5 = (heap)[position];
#line 272 "SequencePathModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_4, csharp2cuda_temp_5, ranks, maximum);
            if ((!(csharp2cuda_temp_6)))
#line 277 "SequencePathModule.cs"
            {
#line 278 "SequencePathModule.cs"
                return;
            }
#line 280 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
#line 281 "SequencePathModule.cs"
#line 281 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &(position);
            (*(csharp2cuda_temp_7) = selected);
        }
    }
}

#line 226 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 233 "SequencePathModule.cs"
{
#line 234 "SequencePathModule.cs"
    while (true)
    {
        if (!(((position) > (0))))
            break;
#line 235 "SequencePathModule.cs"
        {
#line 236 "SequencePathModule.cs"
            int parent = csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1);
#line 237 "SequencePathModule.cs"
#line 238 "SequencePathModule.cs"
            int csharp2cuda_temp_0 = (heap)[position];
#line 239 "SequencePathModule.cs"
            int csharp2cuda_temp_1 = (heap)[parent];
#line 237 "SequencePathModule.cs"
            bool csharp2cuda_temp_2 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_0, csharp2cuda_temp_1, ranks, maximum);
            if ((!(csharp2cuda_temp_2)))
#line 242 "SequencePathModule.cs"
            {
#line 243 "SequencePathModule.cs"
                break;
            }
#line 245 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
#line 246 "SequencePathModule.cs"
#line 246 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &(position);
            (*(csharp2cuda_temp_3) = parent);
        }
    }
}

#line 200 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions)
#line 206 "SequencePathModule.cs"
{
#line 207 "SequencePathModule.cs"
    int value = (heap)[left];
#line 208 "SequencePathModule.cs"
#line 208 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((heap)[left]);
#line 208 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (heap)[right];
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 209 "SequencePathModule.cs"
#line 209 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((heap)[right]);
    (*(csharp2cuda_temp_2) = value);
#line 210 "SequencePathModule.cs"
#line 210 "SequencePathModule.cs"
    int csharp2cuda_temp_3 = (heap)[left];
#line 210 "SequencePathModule.cs"
    int* csharp2cuda_temp_4 = &((positions)[csharp2cuda_temp_3]);
    (*(csharp2cuda_temp_4) = left);
#line 211 "SequencePathModule.cs"
#line 211 "SequencePathModule.cs"
    int csharp2cuda_temp_5 = (heap)[right];
#line 211 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[csharp2cuda_temp_5]);
    (*(csharp2cuda_temp_6) = right);
}

#line 102 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value)
#line 104 "SequencePathModule.cs"
{
#line 105 "SequencePathModule.cs"
#line 105 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 105 "SequencePathModule.cs"
    if (((value) > (0)))
    {
#line 105 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 105 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 470 "SequencePathModule.cs"
__device__ float mathblocks_sequence_longest_run_value(
    const int* values,
    int count)
#line 474 "SequencePathModule.cs"
{
#line 475 "SequencePathModule.cs"
    int maximum = 0;
#line 476 "SequencePathModule.cs"
    int current = 0;
#line 477 "SequencePathModule.cs"
    {
#line 477 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 478 "SequencePathModule.cs"
            {
#line 479 "SequencePathModule.cs"
#line 479 "SequencePathModule.cs"
                int* csharp2cuda_temp_1 = &(current);
#line 479 "SequencePathModule.cs"
                bool csharp2cuda_temp_2 = (values)[index];
#line 479 "SequencePathModule.cs"
                int csharp2cuda_temp_3;
#line 479 "SequencePathModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 479 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_add(current, 1);
                }
                else
                {
#line 479 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = 0;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 480 "SequencePathModule.cs"
#line 480 "SequencePathModule.cs"
                int* csharp2cuda_temp_4 = &(maximum);
#line 480 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 480 "SequencePathModule.cs"
                if (((maximum) > (current)))
                {
#line 480 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = maximum;
                }
                else
                {
#line 480 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = current;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 477 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 482 "SequencePathModule.cs"
    return ((float)(maximum));
}

#line 575 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset(float value, int* result)
#line 577 "SequencePathModule.cs"
{
#line 578 "SequencePathModule.cs"
#line 578 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 578 "SequencePathModule.cs"
    if (!(((value) != (truncf(value)))))
    {
#line 578 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 578 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 578 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 578 "SequencePathModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 578 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((value) < ((-(2.1474836E+09f))));
    }
    else
    {
#line 578 "SequencePathModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 579 "SequencePathModule.cs"
        return false;
    }
#line 580 "SequencePathModule.cs"
#line 580 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 581 "SequencePathModule.cs"
    return true;
}

#line 585 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_offset_reachable(
    const float* counts,
    int count,
    int row,
    long long offset)
#line 591 "SequencePathModule.cs"
{
#line 592 "SequencePathModule.cs"
    long long target = csharp2cuda_i64_add(((long long)(row)), offset);
#line 593 "SequencePathModule.cs"
#line 593 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 593 "SequencePathModule.cs"
    if (!(((target) < (((long long)(0))))))
    {
#line 593 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((target) >= (((long long)(count))));
    }
    else
    {
#line 593 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 594 "SequencePathModule.cs"
        return false;
    }
#line 595 "SequencePathModule.cs"
    if (((offset) < (((long long)(0)))))
    {
#line 596 "SequencePathModule.cs"
#line 596 "SequencePathModule.cs"
        float csharp2cuda_temp_1 = (counts)[row];
        return ((csharp2cuda_temp_1) >= (((float)(csharp2cuda_i64_neg(offset)))));
    }
#line 597 "SequencePathModule.cs"
#line 597 "SequencePathModule.cs"
    float csharp2cuda_temp_2 = (counts)[csharp2cuda_i32_from_bits(target)];
    return ((csharp2cuda_temp_2) >= (((float)(offset))));
}

#line 603 "SequencePathModule.cs"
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
#line 615 "SequencePathModule.cs"
{
#line 616 "SequencePathModule.cs"
#line 616 "SequencePathModule.cs"
    float* csharp2cuda_temp_0 = result;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 617 "SequencePathModule.cs"
    if (((kind) == (0)))
#line 618 "SequencePathModule.cs"
    {
#line 619 "SequencePathModule.cs"
        {
#line 619 "SequencePathModule.cs"
            long long offset = ((long long)(start));
            while (true)
            {
                if (!(((offset) <= (((long long)(end))))))
                    break;
#line 620 "SequencePathModule.cs"
                {
#line 621 "SequencePathModule.cs"
#line 621 "SequencePathModule.cs"
                    bool csharp2cuda_temp_2 = mathblocks_sequence_offset_reachable(counts, count, row, offset);
                    if ((!(csharp2cuda_temp_2)))
                    {
#line 622 "SequencePathModule.cs"
                        return false;
                    }
#line 623 "SequencePathModule.cs"
                    int target = csharp2cuda_i32_from_bits(csharp2cuda_i64_add(((long long)(row)), offset));
#line 624 "SequencePathModule.cs"
#line 624 "SequencePathModule.cs"
                    bool csharp2cuda_temp_3 = (values_valid)[target];
                    if ((!(csharp2cuda_temp_3)))
                    {
#line 625 "SequencePathModule.cs"
                        return false;
                    }
#line 626 "SequencePathModule.cs"
#line 626 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[target];
                    if (((csharp2cuda_temp_4) != (0.0f)))
#line 627 "SequencePathModule.cs"
                    {
#line 628 "SequencePathModule.cs"
#line 628 "SequencePathModule.cs"
                        float* csharp2cuda_temp_5 = result;
                        (*(csharp2cuda_temp_5) = ((float)(offset)));
#line 629 "SequencePathModule.cs"
                        return true;
                    }
                }
#line 619 "SequencePathModule.cs"
                long long* csharp2cuda_temp_1 = &(offset);
                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 632 "SequencePathModule.cs"
#line 632 "SequencePathModule.cs"
        float* csharp2cuda_temp_6 = result;
        (*(csharp2cuda_temp_6) = no_match);
#line 633 "SequencePathModule.cs"
        return true;
    }
#line 635 "SequencePathModule.cs"
    long long before = 0LL;
#line 636 "SequencePathModule.cs"
    if (((start) < (0)))
    {
#line 637 "SequencePathModule.cs"
#line 637 "SequencePathModule.cs"
        long long* csharp2cuda_temp_7 = &(before);
        (*(csharp2cuda_temp_7) = csharp2cuda_i64_neg(((long long)(start))));
    }
#line 638 "SequencePathModule.cs"
    long long after = 0LL;
#line 639 "SequencePathModule.cs"
    if (((end) > (0)))
    {
#line 640 "SequencePathModule.cs"
#line 640 "SequencePathModule.cs"
        long long* csharp2cuda_temp_8 = &(after);
        (*(csharp2cuda_temp_8) = ((long long)(end)));
    }
#line 641 "SequencePathModule.cs"
#line 641 "SequencePathModule.cs"
    bool csharp2cuda_temp_9;
#line 641 "SequencePathModule.cs"
    if (!(((csharp2cuda_i64_add(((long long)(row)), ((long long)(start)))) < (((long long)(0))))))
    {
#line 641 "SequencePathModule.cs"
        float csharp2cuda_temp_10 = (counts)[row];
#line 641 "SequencePathModule.cs"
        csharp2cuda_temp_9 = ((csharp2cuda_temp_10) < (((float)(before))));
    }
    else
    {
#line 641 "SequencePathModule.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
    {
#line 642 "SequencePathModule.cs"
        return false;
    }
#line 643 "SequencePathModule.cs"
    long long last = csharp2cuda_i64_add(((long long)(row)), after);
#line 644 "SequencePathModule.cs"
#line 644 "SequencePathModule.cs"
    bool csharp2cuda_temp_11;
#line 644 "SequencePathModule.cs"
    if (!(((last) >= (((long long)(count))))))
    {
#line 644 "SequencePathModule.cs"
        float csharp2cuda_temp_12 = (counts)[csharp2cuda_i32_from_bits(last)];
#line 644 "SequencePathModule.cs"
        csharp2cuda_temp_11 = ((csharp2cuda_temp_12) < (((float)(after))));
    }
    else
    {
#line 644 "SequencePathModule.cs"
        csharp2cuda_temp_11 = true;
    }
    if (csharp2cuda_temp_11)
    {
#line 645 "SequencePathModule.cs"
        return false;
    }
#line 646 "SequencePathModule.cs"
    long long first = csharp2cuda_i64_add(((long long)(row)), ((long long)(start)));
#line 647 "SequencePathModule.cs"
    float accumulator = 0.0f;
#line 648 "SequencePathModule.cs"
    {
#line 648 "SequencePathModule.cs"
        long long index = first;
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i64_add(((long long)(row)), ((long long)(end)))))))
                break;
#line 649 "SequencePathModule.cs"
            {
#line 650 "SequencePathModule.cs"
#line 650 "SequencePathModule.cs"
                bool csharp2cuda_temp_14 = (values_valid)[csharp2cuda_i32_from_bits(index)];
                if ((!(csharp2cuda_temp_14)))
                {
#line 651 "SequencePathModule.cs"
                    return false;
                }
#line 652 "SequencePathModule.cs"
                if (((kind) == (1)))
#line 653 "SequencePathModule.cs"
                {
#line 654 "SequencePathModule.cs"
#line 654 "SequencePathModule.cs"
                    float* csharp2cuda_temp_15 = &(accumulator);
#line 654 "SequencePathModule.cs"
                    float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 654 "SequencePathModule.cs"
                    float csharp2cuda_temp_17 = (values)[csharp2cuda_i32_from_bits(index)];
                    (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 655 "SequencePathModule.cs"
                    if ((!(isfinite(accumulator))))
                    {
#line 656 "SequencePathModule.cs"
                        return false;
                    }
                }
                else
                {
#line 658 "SequencePathModule.cs"
                    if (((index) == (first)))
#line 659 "SequencePathModule.cs"
                    {
#line 660 "SequencePathModule.cs"
#line 660 "SequencePathModule.cs"
                        float* csharp2cuda_temp_18 = &(accumulator);
#line 660 "SequencePathModule.cs"
                        float csharp2cuda_temp_19 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                    }
                    else
#line 663 "SequencePathModule.cs"
                    {
#line 664 "SequencePathModule.cs"
#line 664 "SequencePathModule.cs"
                        float* csharp2cuda_temp_20 = &(accumulator);
#line 664 "SequencePathModule.cs"
                        float csharp2cuda_temp_21 = (values)[csharp2cuda_i32_from_bits(index)];
                        (*(csharp2cuda_temp_20) = csharp2cuda_f32_maximum(accumulator, csharp2cuda_temp_21));
                    }
                }
            }
#line 648 "SequencePathModule.cs"
            long long* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 667 "SequencePathModule.cs"
#line 667 "SequencePathModule.cs"
    float* csharp2cuda_temp_22 = result;
    (*(csharp2cuda_temp_22) = accumulator);
#line 668 "SequencePathModule.cs"
    return true;
}

#line 676 "SequencePathModule.cs"
__device__ void mathblocks_sequence_offsets(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 682 "SequencePathModule.cs"
{
#line 683 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 684 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0 = (inputs)[0];
#line 684 "SequencePathModule.cs"
    const MathBlockSlot* series = csharp2cuda_temp_0;
#line 685 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1 = (inputs)[1];
#line 685 "SequencePathModule.cs"
    const MathBlockSlot* flags = csharp2cuda_temp_1;
#line 686 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2 = (inputs)[2];
#line 686 "SequencePathModule.cs"
    const MathBlockSlot* counts_slot = csharp2cuda_temp_2;
#line 687 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_3 = (inputs)[3];
#line 687 "SequencePathModule.cs"
    const MathBlockSlot* start_slot = csharp2cuda_temp_3;
#line 688 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_4 = (inputs)[4];
#line 688 "SequencePathModule.cs"
    const MathBlockSlot* end_slot = csharp2cuda_temp_4;
#line 689 "SequencePathModule.cs"
    int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 37), 2);
#line 690 "SequencePathModule.cs"
    bool validity = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 691 "SequencePathModule.cs"
    int start = 0;
#line 692 "SequencePathModule.cs"
    int end = 0;
#line 693 "SequencePathModule.cs"
    float csharp2cuda_temp_5 = (start_slot)->scalar_value;
#line 693 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &(start);
#line 693 "SequencePathModule.cs"
    bool offsets_valid = mathblocks_sequence_offset(csharp2cuda_temp_5, csharp2cuda_temp_6);
#line 694 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 695 "SequencePathModule.cs"
#line 695 "SequencePathModule.cs"
        bool* csharp2cuda_temp_7 = &(offsets_valid);
#line 695 "SequencePathModule.cs"
        float csharp2cuda_temp_8 = (end_slot)->scalar_value;
#line 695 "SequencePathModule.cs"
        int* csharp2cuda_temp_9 = &(end);
#line 695 "SequencePathModule.cs"
        bool csharp2cuda_temp_10 = mathblocks_sequence_offset(csharp2cuda_temp_8, csharp2cuda_temp_9);
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_10);
    }
#line 696 "SequencePathModule.cs"
    if (offsets_valid)
    {
#line 697 "SequencePathModule.cs"
#line 697 "SequencePathModule.cs"
        bool* csharp2cuda_temp_11 = &(offsets_valid);
        (*(csharp2cuda_temp_11) = ((start) <= (end)));
    }
#line 698 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 699 "SequencePathModule.cs"
    {
#line 700 "SequencePathModule.cs"
#line 700 "SequencePathModule.cs"
        int* csharp2cuda_temp_12 = &((output)->valid);
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_13 = (series)->valid;
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_14;
#line 700 "SequencePathModule.cs"
        if (csharp2cuda_temp_13)
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_14 = (flags)->valid;
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_14 = false;
        }
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 700 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_15 = (counts_slot)->valid;
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_16;
#line 700 "SequencePathModule.cs"
        if (csharp2cuda_temp_15)
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_16 = (start_slot)->valid;
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_16 = false;
        }
#line 700 "SequencePathModule.cs"
        bool csharp2cuda_temp_17;
#line 700 "SequencePathModule.cs"
        if (csharp2cuda_temp_16)
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_17 = (end_slot)->valid;
        }
        else
        {
#line 700 "SequencePathModule.cs"
            csharp2cuda_temp_17 = false;
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_17);
#line 701 "SequencePathModule.cs"
        {
#line 701 "SequencePathModule.cs"
            int index = 5;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 702 "SequencePathModule.cs"
                {
#line 703 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_19 = (inputs)[index];
#line 703 "SequencePathModule.cs"
                    const MathBlockSlot* extra = csharp2cuda_temp_19;
#line 704 "SequencePathModule.cs"
#line 704 "SequencePathModule.cs"
                    int* csharp2cuda_temp_20 = &((output)->valid);
#line 704 "SequencePathModule.cs"
                    bool csharp2cuda_temp_21 = (output)->valid;
#line 704 "SequencePathModule.cs"
                    bool csharp2cuda_temp_22;
#line 704 "SequencePathModule.cs"
                    if (csharp2cuda_temp_21)
                    {
#line 704 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = (extra)->valid;
                    }
                    else
                    {
#line 704 "SequencePathModule.cs"
                        csharp2cuda_temp_22 = false;
                    }
                    (*(csharp2cuda_temp_20) = csharp2cuda_temp_22);
                }
#line 701 "SequencePathModule.cs"
                int* csharp2cuda_temp_18 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
            }
        }
    }
#line 707 "SequencePathModule.cs"
#line 707 "SequencePathModule.cs"
    int csharp2cuda_temp_23 = (series)->count;
#line 707 "SequencePathModule.cs"
    bool csharp2cuda_temp_24 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_23);
    if ((!(csharp2cuda_temp_24)))
    {
#line 708 "SequencePathModule.cs"
        return;
    }
#line 709 "SequencePathModule.cs"
#line 709 "SequencePathModule.cs"
    bool csharp2cuda_temp_25;
#line 709 "SequencePathModule.cs"
    if (((thread) == (0)))
    {
#line 709 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (flags)->count;
#line 709 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (series)->count;
#line 709 "SequencePathModule.cs"
        bool csharp2cuda_temp_28;
#line 709 "SequencePathModule.cs"
        if (!(((csharp2cuda_temp_26) != (csharp2cuda_temp_27))))
        {
#line 709 "SequencePathModule.cs"
            int csharp2cuda_temp_29 = (counts_slot)->count;
#line 709 "SequencePathModule.cs"
            int csharp2cuda_temp_30 = (series)->count;
#line 709 "SequencePathModule.cs"
            csharp2cuda_temp_28 = ((csharp2cuda_temp_29) != (csharp2cuda_temp_30));
        }
        else
        {
#line 709 "SequencePathModule.cs"
            csharp2cuda_temp_28 = true;
        }
#line 709 "SequencePathModule.cs"
        bool csharp2cuda_temp_31;
#line 709 "SequencePathModule.cs"
        if (!(csharp2cuda_temp_28))
        {
#line 709 "SequencePathModule.cs"
            csharp2cuda_temp_31 = (!(offsets_valid));
        }
        else
        {
#line 709 "SequencePathModule.cs"
            csharp2cuda_temp_31 = true;
        }
#line 709 "SequencePathModule.cs"
        csharp2cuda_temp_25 = csharp2cuda_temp_31;
    }
    else
    {
#line 709 "SequencePathModule.cs"
        csharp2cuda_temp_25 = false;
    }
    if (csharp2cuda_temp_25)
    {
#line 710 "SequencePathModule.cs"
#line 710 "SequencePathModule.cs"
        int* csharp2cuda_temp_32 = &((output)->valid);
        (*(csharp2cuda_temp_32) = 0);
    }
#line 711 "SequencePathModule.cs"
    __syncthreads();
#line 712 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_33 = (series)->data_pointer;
#line 712 "SequencePathModule.cs"
    const float* values = ((float*)(csharp2cuda_temp_33));
#line 713 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_34 = (flags)->data_pointer;
#line 713 "SequencePathModule.cs"
    const int* values_valid = ((int*)(csharp2cuda_temp_34));
#line 714 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_35 = (counts_slot)->data_pointer;
#line 714 "SequencePathModule.cs"
    const float* counts = ((float*)(csharp2cuda_temp_35));
#line 715 "SequencePathModule.cs"
    {
#line 715 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
#line 715 "SequencePathModule.cs"
            bool csharp2cuda_temp_38 = (output)->valid;
#line 715 "SequencePathModule.cs"
            bool csharp2cuda_temp_39;
#line 715 "SequencePathModule.cs"
            if (csharp2cuda_temp_38)
            {
#line 715 "SequencePathModule.cs"
                int csharp2cuda_temp_40 = (series)->count;
#line 715 "SequencePathModule.cs"
                csharp2cuda_temp_39 = ((index) < (csharp2cuda_temp_40));
            }
            else
            {
#line 715 "SequencePathModule.cs"
                csharp2cuda_temp_39 = false;
            }
            if (!(csharp2cuda_temp_39))
                break;
#line 716 "SequencePathModule.cs"
            {
#line 717 "SequencePathModule.cs"
#line 717 "SequencePathModule.cs"
                float csharp2cuda_temp_41 = (counts)[index];
#line 717 "SequencePathModule.cs"
                bool csharp2cuda_temp_42;
#line 717 "SequencePathModule.cs"
                if (!((!(((csharp2cuda_temp_41) >= (0.0f))))))
                {
#line 717 "SequencePathModule.cs"
                    float csharp2cuda_temp_43 = (counts)[index];
#line 717 "SequencePathModule.cs"
                    float csharp2cuda_temp_44 = (counts)[index];
#line 717 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (truncf(csharp2cuda_temp_44)));
                }
                else
                {
#line 717 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = true;
                }
                if (csharp2cuda_temp_42)
                {
#line 718 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 715 "SequencePathModule.cs"
            int* csharp2cuda_temp_36 = &(index);
#line 715 "SequencePathModule.cs"
            int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
            (*(csharp2cuda_temp_36) = csharp2cuda_i32_add(csharp2cuda_temp_37, blockDim.x));
        }
    }
#line 720 "SequencePathModule.cs"
    __syncthreads();
#line 721 "SequencePathModule.cs"
#line 721 "SequencePathModule.cs"
    bool csharp2cuda_temp_45 = (output)->valid;
    if ((!(csharp2cuda_temp_45)))
    {
#line 722 "SequencePathModule.cs"
        return;
    }
#line 724 "SequencePathModule.cs"
    float no_match = 0.0f;
#line 725 "SequencePathModule.cs"
    float fill = 0.0f;
#line 726 "SequencePathModule.cs"
    if ((!(validity)))
#line 727 "SequencePathModule.cs"
    {
#line 728 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_46 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 728 "SequencePathModule.cs"
        const MathBlockSlot* fill_slot = csharp2cuda_temp_46;
#line 729 "SequencePathModule.cs"
#line 729 "SequencePathModule.cs"
        float* csharp2cuda_temp_47 = &(fill);
#line 729 "SequencePathModule.cs"
        float csharp2cuda_temp_48 = (fill_slot)->scalar_value;
        (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 730 "SequencePathModule.cs"
        if (((kind) == (0)))
#line 731 "SequencePathModule.cs"
        {
#line 732 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_49 = (inputs)[5];
#line 732 "SequencePathModule.cs"
            const MathBlockSlot* no_match_slot = csharp2cuda_temp_49;
#line 733 "SequencePathModule.cs"
#line 733 "SequencePathModule.cs"
            float* csharp2cuda_temp_50 = &(no_match);
#line 733 "SequencePathModule.cs"
            float csharp2cuda_temp_51 = (no_match_slot)->scalar_value;
            (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
        }
    }
#line 736 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_52 = (output)->data_pointer;
#line 736 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_52));
#line 737 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_53 = (output)->data_pointer;
#line 737 "SequencePathModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_53));
#line 738 "SequencePathModule.cs"
    {
#line 738 "SequencePathModule.cs"
        int row = thread;
        while (true)
        {
#line 738 "SequencePathModule.cs"
            int csharp2cuda_temp_56 = (series)->count;
            if (!(((row) < (csharp2cuda_temp_56))))
                break;
#line 739 "SequencePathModule.cs"
            {
#line 740 "SequencePathModule.cs"
                float value = 0.0f;
#line 742 "SequencePathModule.cs"
                int csharp2cuda_temp_57 = (series)->count;
#line 742 "SequencePathModule.cs"
                float* csharp2cuda_temp_58 = &(value);
#line 741 "SequencePathModule.cs"
                bool row_valid = mathblocks_sequence_offset_row(kind, values, values_valid, counts, csharp2cuda_temp_57, row, start, end, no_match, csharp2cuda_temp_58);
#line 743 "SequencePathModule.cs"
                if (validity)
                {
#line 744 "SequencePathModule.cs"
#line 744 "SequencePathModule.cs"
                    int* csharp2cuda_temp_59 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_59) = row_valid);
                }
                else
                {
#line 746 "SequencePathModule.cs"
#line 746 "SequencePathModule.cs"
                    float* csharp2cuda_temp_60 = &((result)[row]);
#line 746 "SequencePathModule.cs"
                    float csharp2cuda_temp_61;
#line 746 "SequencePathModule.cs"
                    if (row_valid)
                    {
#line 746 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = value;
                    }
                    else
                    {
#line 746 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = fill;
                    }
                    (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
                }
            }
#line 738 "SequencePathModule.cs"
            int* csharp2cuda_temp_54 = &(row);
#line 738 "SequencePathModule.cs"
            int csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
            (*(csharp2cuda_temp_54) = csharp2cuda_i32_add(csharp2cuda_temp_55, blockDim.x));
        }
    }
}

#line 91 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(float value)
#line 93 "SequencePathModule.cs"
{
#line 94 "SequencePathModule.cs"
    unsigned long long bits = ((unsigned long long)(__float_as_int(value)));
#line 95 "SequencePathModule.cs"
    if (((value) == (0.0f)))
    {
#line 96 "SequencePathModule.cs"
#line 96 "SequencePathModule.cs"
        unsigned long long* csharp2cuda_temp_0 = &(bits);
        (*(csharp2cuda_temp_0) = 0ull);
    }
#line 97 "SequencePathModule.cs"
#line 97 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_1;
#line 97 "SequencePathModule.cs"
    if (((((bits) & (9223372036854775808ull))) != (0ull)))
    {
#line 97 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (~(bits));
    }
    else
    {
#line 97 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((bits) ^ (9223372036854775808ull));
    }
    return csharp2cuda_temp_1;
}

#line 750 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 756 "SequencePathModule.cs"
{
#line 757 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 758 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 758 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 758 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 758 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 758 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 759 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 759 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 759 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 759 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 759 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 760 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 760 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 760 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 760 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 760 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 761 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 762 "SequencePathModule.cs"
    {
#line 763 "SequencePathModule.cs"
#line 763 "SequencePathModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 764 "SequencePathModule.cs"
#line 764 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 765 "SequencePathModule.cs"
#line 765 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 766 "SequencePathModule.cs"
#line 766 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 767 "SequencePathModule.cs"
#line 767 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 767 "SequencePathModule.cs"
        bool csharp2cuda_temp_8;
#line 767 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 767 "SequencePathModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 767 "SequencePathModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 768 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 769 "SequencePathModule.cs"
#line 769 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 769 "SequencePathModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 769 "SequencePathModule.cs"
            bool csharp2cuda_temp_11;
#line 769 "SequencePathModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 769 "SequencePathModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 769 "SequencePathModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 770 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 771 "SequencePathModule.cs"
#line 771 "SequencePathModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 771 "SequencePathModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 771 "SequencePathModule.cs"
            bool csharp2cuda_temp_14;
#line 771 "SequencePathModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 771 "SequencePathModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 771 "SequencePathModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 773 "SequencePathModule.cs"
    __syncthreads();
#line 774 "SequencePathModule.cs"
#line 774 "SequencePathModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 775 "SequencePathModule.cs"
        return;
    }
#line 777 "SequencePathModule.cs"
    float* csharp2cuda_temp_16;
#line 777 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 777 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 777 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 777 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 777 "SequencePathModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 778 "SequencePathModule.cs"
    float* csharp2cuda_temp_18;
#line 778 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 778 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 778 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 778 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 778 "SequencePathModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 779 "SequencePathModule.cs"
    int* csharp2cuda_temp_20;
#line 779 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 779 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 779 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_21 = (first)->data_pointer;
#line 779 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 779 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_20;
#line 780 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 780 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 781 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 781 "SequencePathModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 787 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 788 "SequencePathModule.cs"
    {
#line 789 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 789 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (second)->count;
#line 789 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_24, csharp2cuda_temp_25), 1);
#line 790 "SequencePathModule.cs"
#line 790 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (first)->count;
#line 790 "SequencePathModule.cs"
        bool csharp2cuda_temp_27;
#line 790 "SequencePathModule.cs"
        if (((csharp2cuda_temp_26) > (0)))
        {
#line 790 "SequencePathModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 790 "SequencePathModule.cs"
            csharp2cuda_temp_27 = ((csharp2cuda_temp_28) > (0));
        }
        else
        {
#line 790 "SequencePathModule.cs"
            csharp2cuda_temp_27 = false;
        }
#line 790 "SequencePathModule.cs"
        bool csharp2cuda_temp_29;
#line 790 "SequencePathModule.cs"
        if (csharp2cuda_temp_27)
        {
#line 790 "SequencePathModule.cs"
            csharp2cuda_temp_29 = mathblocks_result_fits(output, ((long long)(convolution_count)));
        }
        else
        {
#line 790 "SequencePathModule.cs"
            csharp2cuda_temp_29 = false;
        }
        if (csharp2cuda_temp_29)
#line 791 "SequencePathModule.cs"
        {
#line 792 "SequencePathModule.cs"
            {
#line 792 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 793 "SequencePathModule.cs"
                    {
#line 794 "SequencePathModule.cs"
                        int csharp2cuda_temp_32 = (second)->count;
#line 794 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_32, 1));
#line 795 "SequencePathModule.cs"
                        int csharp2cuda_temp_33;
#line 795 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 795 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = low;
                        }
                        else
                        {
#line 795 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = 0;
                        }
#line 795 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_33;
#line 796 "SequencePathModule.cs"
                        int csharp2cuda_temp_34 = (first)->count;
#line 796 "SequencePathModule.cs"
                        int csharp2cuda_temp_35;
#line 796 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_34, 1))))
                        {
#line 796 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = output_index;
                        }
                        else
                        {
#line 796 "SequencePathModule.cs"
                            int csharp2cuda_temp_36 = (first)->count;
#line 796 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = csharp2cuda_i32_sub(csharp2cuda_temp_36, 1);
                        }
#line 796 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_35;
#line 797 "SequencePathModule.cs"
                        float sum = 0.0f;
#line 798 "SequencePathModule.cs"
                        {
#line 798 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 799 "SequencePathModule.cs"
#line 799 "SequencePathModule.cs"
                                float* csharp2cuda_temp_38 = &(sum);
#line 799 "SequencePathModule.cs"
                                float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
#line 799 "SequencePathModule.cs"
                                float csharp2cuda_temp_40 = (a)[left];
#line 799 "SequencePathModule.cs"
                                float csharp2cuda_temp_41 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_38) = __fadd_rn(csharp2cuda_temp_39, __fmul_rn(csharp2cuda_temp_40, csharp2cuda_temp_41)));
#line 798 "SequencePathModule.cs"
                                int* csharp2cuda_temp_37 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
                            }
                        }
#line 800 "SequencePathModule.cs"
#line 800 "SequencePathModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[output_index]);
                        (*(csharp2cuda_temp_42) = sum);
                    }
#line 792 "SequencePathModule.cs"
                    int* csharp2cuda_temp_30 = &(output_index);
#line 792 "SequencePathModule.cs"
                    int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, blockDim.x));
                }
            }
        }
#line 803 "SequencePathModule.cs"
        __syncthreads();
    }
#line 806 "SequencePathModule.cs"
    switch (opcode)
    {
#line 808 "SequencePathModule.cs"
        case 0:
#line 809 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 810 "SequencePathModule.cs"
            {
#line 811 "SequencePathModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
#line 811 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (second)->count;
#line 811 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_43, csharp2cuda_temp_44), 1);
#line 812 "SequencePathModule.cs"
#line 812 "SequencePathModule.cs"
                bool csharp2cuda_temp_45 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_45)))
                {
#line 813 "SequencePathModule.cs"
                    break;
                }
#line 814 "SequencePathModule.cs"
#line 814 "SequencePathModule.cs"
                int csharp2cuda_temp_46 = (first)->count;
#line 814 "SequencePathModule.cs"
                bool csharp2cuda_temp_47;
#line 814 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_46) <= (0))))
                {
#line 814 "SequencePathModule.cs"
                    int csharp2cuda_temp_48 = (second)->count;
#line 814 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = ((csharp2cuda_temp_48) <= (0));
                }
                else
                {
#line 814 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = true;
                }
                if (csharp2cuda_temp_47)
                {
#line 815 "SequencePathModule.cs"
#line 815 "SequencePathModule.cs"
                    int* csharp2cuda_temp_49 = &((output)->valid);
                    (*(csharp2cuda_temp_49) = 0);
                }
#line 819 "SequencePathModule.cs"
                bool finite = true;
#line 820 "SequencePathModule.cs"
                {
#line 820 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 820 "SequencePathModule.cs"
                        bool csharp2cuda_temp_51 = (output)->valid;
#line 820 "SequencePathModule.cs"
                        bool csharp2cuda_temp_52;
#line 820 "SequencePathModule.cs"
                        if (csharp2cuda_temp_51)
                        {
#line 820 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = ((index) < (count));
                        }
                        else
                        {
#line 820 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = false;
                        }
                        if (!(csharp2cuda_temp_52))
                            break;
#line 821 "SequencePathModule.cs"
#line 821 "SequencePathModule.cs"
                        float csharp2cuda_temp_53 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_53))))
                        {
#line 822 "SequencePathModule.cs"
#line 822 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_54 = &(finite);
                            (*(csharp2cuda_temp_54) = false);
                        }
#line 820 "SequencePathModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 823 "SequencePathModule.cs"
                if (finite)
                {
#line 824 "SequencePathModule.cs"
                    break;
                }
#line 825 "SequencePathModule.cs"
                {
#line 825 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 825 "SequencePathModule.cs"
                        bool csharp2cuda_temp_56 = (output)->valid;
#line 825 "SequencePathModule.cs"
                        bool csharp2cuda_temp_57;
#line 825 "SequencePathModule.cs"
                        if (csharp2cuda_temp_56)
                        {
#line 825 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = ((index) < (count));
                        }
                        else
                        {
#line 825 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = false;
                        }
                        if (!(csharp2cuda_temp_57))
                            break;
#line 826 "SequencePathModule.cs"
#line 826 "SequencePathModule.cs"
                        float* csharp2cuda_temp_58 = &((result)[index]);
                        (*(csharp2cuda_temp_58) = 0.0f);
#line 825 "SequencePathModule.cs"
                        int* csharp2cuda_temp_55 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                    }
                }
#line 827 "SequencePathModule.cs"
                {
#line 827 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 827 "SequencePathModule.cs"
                        bool csharp2cuda_temp_60 = (output)->valid;
#line 827 "SequencePathModule.cs"
                        bool csharp2cuda_temp_61;
#line 827 "SequencePathModule.cs"
                        if (csharp2cuda_temp_60)
                        {
#line 827 "SequencePathModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
#line 827 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = ((left) < (csharp2cuda_temp_62));
                        }
                        else
                        {
#line 827 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = false;
                        }
                        if (!(csharp2cuda_temp_61))
                            break;
#line 828 "SequencePathModule.cs"
                        {
#line 829 "SequencePathModule.cs"
                            {
#line 829 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 829 "SequencePathModule.cs"
                                    int csharp2cuda_temp_64 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_64))))
                                        break;
#line 830 "SequencePathModule.cs"
                                    {
#line 831 "SequencePathModule.cs"
#line 831 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_65 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 831 "SequencePathModule.cs"
                                        float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
#line 831 "SequencePathModule.cs"
                                        float csharp2cuda_temp_67 = (a)[left];
#line 831 "SequencePathModule.cs"
                                        float csharp2cuda_temp_68 = (b)[right];
                                        (*(csharp2cuda_temp_65) = __fadd_rn(csharp2cuda_temp_66, __fmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68)));
#line 832 "SequencePathModule.cs"
#line 832 "SequencePathModule.cs"
                                        float csharp2cuda_temp_69 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_69))))
                                        {
#line 833 "SequencePathModule.cs"
#line 833 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_70 = &((output)->valid);
                                            (*(csharp2cuda_temp_70) = 0);
                                        }
                                    }
#line 829 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_63 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_63));
                                }
                            }
                        }
#line 827 "SequencePathModule.cs"
                        int* csharp2cuda_temp_59 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
            }
#line 837 "SequencePathModule.cs"
            break;
#line 838 "SequencePathModule.cs"
        case 1:
#line 839 "SequencePathModule.cs"
            {
#line 840 "SequencePathModule.cs"
                int lag = 0;
#line 841 "SequencePathModule.cs"
#line 841 "SequencePathModule.cs"
                float csharp2cuda_temp_71 = (second)->scalar_value;
#line 841 "SequencePathModule.cs"
                int* csharp2cuda_temp_72 = &(lag);
#line 841 "SequencePathModule.cs"
                bool csharp2cuda_temp_73 = mathblocks_sequence_positive_integer(csharp2cuda_temp_71, csharp2cuda_temp_72);
#line 841 "SequencePathModule.cs"
                bool csharp2cuda_temp_74;
#line 841 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_73))))
                {
#line 841 "SequencePathModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 841 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = ((lag) >= (csharp2cuda_temp_75));
                }
                else
                {
#line 841 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = true;
                }
                if (csharp2cuda_temp_74)
#line 842 "SequencePathModule.cs"
                {
#line 843 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 843 "SequencePathModule.cs"
#line 843 "SequencePathModule.cs"
                        int* csharp2cuda_temp_76 = &((output)->valid);
                        (*(csharp2cuda_temp_76) = 0);
                    }
#line 844 "SequencePathModule.cs"
                    break;
                }
#line 846 "SequencePathModule.cs"
#line 846 "SequencePathModule.cs"
                int csharp2cuda_temp_77 = (first)->count;
#line 846 "SequencePathModule.cs"
                bool csharp2cuda_temp_78 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_77, lag));
                if ((!(csharp2cuda_temp_78)))
                {
#line 847 "SequencePathModule.cs"
                    break;
                }
#line 848 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 848 "SequencePathModule.cs"
#line 848 "SequencePathModule.cs"
                    float* csharp2cuda_temp_79 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_79) = ((float)(lag)));
                }
#line 849 "SequencePathModule.cs"
                __syncthreads();
#line 850 "SequencePathModule.cs"
                {
#line 850 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 850 "SequencePathModule.cs"
                        bool csharp2cuda_temp_82 = (output)->valid;
#line 850 "SequencePathModule.cs"
                        bool csharp2cuda_temp_83;
#line 850 "SequencePathModule.cs"
                        if (csharp2cuda_temp_82)
                        {
#line 850 "SequencePathModule.cs"
                            int csharp2cuda_temp_84 = (output)->count;
#line 850 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = ((index) < (csharp2cuda_temp_84));
                        }
                        else
                        {
#line 850 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = false;
                        }
                        if (!(csharp2cuda_temp_83))
                            break;
#line 851 "SequencePathModule.cs"
                        {
#line 852 "SequencePathModule.cs"
#line 852 "SequencePathModule.cs"
                            float* csharp2cuda_temp_85 = &((result)[index]);
#line 852 "SequencePathModule.cs"
                            float csharp2cuda_temp_86 = (a)[csharp2cuda_i32_add(index, lag)];
#line 852 "SequencePathModule.cs"
                            float csharp2cuda_temp_87 = (a)[index];
                            (*(csharp2cuda_temp_85) = __fsub_rn(csharp2cuda_temp_86, csharp2cuda_temp_87));
#line 853 "SequencePathModule.cs"
#line 853 "SequencePathModule.cs"
                            float csharp2cuda_temp_88 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_88))))
                            {
#line 853 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 850 "SequencePathModule.cs"
                        int* csharp2cuda_temp_80 = &(index);
#line 850 "SequencePathModule.cs"
                        int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                        (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, blockDim.x));
                    }
                }
#line 855 "SequencePathModule.cs"
                break;
            }
#line 857 "SequencePathModule.cs"
        case 2:
#line 858 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 859 "SequencePathModule.cs"
            {
#line 860 "SequencePathModule.cs"
                float alpha = (second)->scalar_value;
#line 861 "SequencePathModule.cs"
#line 861 "SequencePathModule.cs"
                int csharp2cuda_temp_89 = (first)->count;
#line 861 "SequencePathModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_89);
                if ((!(csharp2cuda_temp_90)))
                {
#line 862 "SequencePathModule.cs"
                    break;
                }
#line 863 "SequencePathModule.cs"
#line 863 "SequencePathModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 863 "SequencePathModule.cs"
                bool csharp2cuda_temp_92;
#line 863 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_91) <= (0))))
                {
#line 863 "SequencePathModule.cs"
                    bool csharp2cuda_temp_93;
#line 863 "SequencePathModule.cs"
                    if (((alpha) > (0.0f)))
                    {
#line 863 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = ((alpha) <= (1.0f));
                    }
                    else
                    {
#line 863 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
#line 863 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = (!(csharp2cuda_temp_93));
                }
                else
                {
#line 863 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
                {
#line 864 "SequencePathModule.cs"
#line 864 "SequencePathModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
                }
#line 865 "SequencePathModule.cs"
                if ((output)->valid)
#line 866 "SequencePathModule.cs"
                {
#line 867 "SequencePathModule.cs"
#line 867 "SequencePathModule.cs"
                    float* csharp2cuda_temp_95 = &((result)[0]);
#line 867 "SequencePathModule.cs"
                    float csharp2cuda_temp_96 = (a)[0];
                    (*(csharp2cuda_temp_95) = csharp2cuda_temp_96);
#line 868 "SequencePathModule.cs"
                    {
#line 868 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 868 "SequencePathModule.cs"
                            int csharp2cuda_temp_98 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_98))))
                                break;
#line 869 "SequencePathModule.cs"
                            {
#line 870 "SequencePathModule.cs"
#line 870 "SequencePathModule.cs"
                                float* csharp2cuda_temp_99 = &((result)[index]);
#line 870 "SequencePathModule.cs"
                                float csharp2cuda_temp_100 = (a)[index];
#line 870 "SequencePathModule.cs"
                                float csharp2cuda_temp_101 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_99) = __fadd_rn(__fmul_rn(alpha, csharp2cuda_temp_100), __fmul_rn(__fsub_rn(1.0f, alpha), csharp2cuda_temp_101)));
#line 871 "SequencePathModule.cs"
#line 871 "SequencePathModule.cs"
                                float csharp2cuda_temp_102 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_102))))
                                {
#line 872 "SequencePathModule.cs"
#line 872 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_103 = &((output)->valid);
                                    (*(csharp2cuda_temp_103) = 0);
                                }
                            }
#line 868 "SequencePathModule.cs"
                            int* csharp2cuda_temp_97 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
                        }
                    }
                }
            }
#line 876 "SequencePathModule.cs"
            break;
#line 877 "SequencePathModule.cs"
        case 3:
        case 6:
#line 879 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 880 "SequencePathModule.cs"
            {
#line 881 "SequencePathModule.cs"
                int width = 0;
#line 882 "SequencePathModule.cs"
#line 882 "SequencePathModule.cs"
                float csharp2cuda_temp_104 = (second)->scalar_value;
#line 882 "SequencePathModule.cs"
                int* csharp2cuda_temp_105 = &(width);
#line 882 "SequencePathModule.cs"
                bool csharp2cuda_temp_106 = mathblocks_sequence_positive_integer(csharp2cuda_temp_104, csharp2cuda_temp_105);
#line 882 "SequencePathModule.cs"
                bool csharp2cuda_temp_107;
#line 882 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_106))))
                {
#line 883 "SequencePathModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 882 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = ((width) > (csharp2cuda_temp_108));
                }
                else
                {
#line 882 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = true;
                }
#line 882 "SequencePathModule.cs"
                bool csharp2cuda_temp_109;
#line 882 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_107))
                {
#line 882 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 882 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = true;
                }
                if (csharp2cuda_temp_109)
#line 884 "SequencePathModule.cs"
                {
#line 885 "SequencePathModule.cs"
#line 885 "SequencePathModule.cs"
                    int* csharp2cuda_temp_110 = &((output)->valid);
                    (*(csharp2cuda_temp_110) = 0);
                }
                else
#line 888 "SequencePathModule.cs"
                {
#line 889 "SequencePathModule.cs"
#line 889 "SequencePathModule.cs"
                    int csharp2cuda_temp_111 = (first)->count;
#line 889 "SequencePathModule.cs"
                    bool csharp2cuda_temp_112 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_111, width), 1));
                    if ((!(csharp2cuda_temp_112)))
                    {
#line 890 "SequencePathModule.cs"
                        break;
                    }
#line 891 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 892 "SequencePathModule.cs"
                    int head = 0;
#line 893 "SequencePathModule.cs"
                    int tail = 0;
#line 894 "SequencePathModule.cs"
                    {
#line 894 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 894 "SequencePathModule.cs"
                            int csharp2cuda_temp_114 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_114))))
                                break;
#line 895 "SequencePathModule.cs"
                            {
#line 896 "SequencePathModule.cs"
                                while (true)
                                {
#line 896 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_115;
#line 896 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 896 "SequencePathModule.cs"
                                        int csharp2cuda_temp_116 = (deque)[head];
#line 896 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = ((csharp2cuda_temp_116) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 896 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = false;
                                    }
                                    if (!(csharp2cuda_temp_115))
                                        break;
#line 897 "SequencePathModule.cs"
#line 897 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_117 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_117));
                                }
#line 898 "SequencePathModule.cs"
                                while (true)
                                {
#line 898 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_118;
#line 898 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 898 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_119;
#line 898 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 899 "SequencePathModule.cs"
                                            int csharp2cuda_temp_120 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 899 "SequencePathModule.cs"
                                            float csharp2cuda_temp_121 = (a)[csharp2cuda_temp_120];
#line 899 "SequencePathModule.cs"
                                            float csharp2cuda_temp_122 = (a)[index];
#line 898 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_121) >= (csharp2cuda_temp_122));
                                        }
                                        else
                                        {
#line 900 "SequencePathModule.cs"
                                            int csharp2cuda_temp_123 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 900 "SequencePathModule.cs"
                                            float csharp2cuda_temp_124 = (a)[csharp2cuda_temp_123];
#line 900 "SequencePathModule.cs"
                                            float csharp2cuda_temp_125 = (a)[index];
#line 898 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_124) <= (csharp2cuda_temp_125));
                                        }
#line 898 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = csharp2cuda_temp_119;
                                    }
                                    else
                                    {
#line 898 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = false;
                                    }
                                    if (!(csharp2cuda_temp_118))
                                        break;
#line 901 "SequencePathModule.cs"
                                    {
#line 902 "SequencePathModule.cs"
#line 902 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_126 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_126));
                                    }
                                }
#line 904 "SequencePathModule.cs"
#line 904 "SequencePathModule.cs"
                                int* csharp2cuda_temp_127 = &(tail);
#line 904 "SequencePathModule.cs"
                                int csharp2cuda_temp_128 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
#line 904 "SequencePathModule.cs"
                                int* csharp2cuda_temp_129 = &((deque)[csharp2cuda_temp_128]);
                                (*(csharp2cuda_temp_129) = index);
#line 905 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 906 "SequencePathModule.cs"
#line 906 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_130 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 906 "SequencePathModule.cs"
                                    int csharp2cuda_temp_131 = (deque)[head];
#line 906 "SequencePathModule.cs"
                                    float csharp2cuda_temp_132 = (a)[csharp2cuda_temp_131];
                                    (*(csharp2cuda_temp_130) = csharp2cuda_temp_132);
                                }
                            }
#line 894 "SequencePathModule.cs"
                            int* csharp2cuda_temp_113 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                        }
                    }
                }
            }
#line 910 "SequencePathModule.cs"
            break;
#line 911 "SequencePathModule.cs"
        case 4:
        case 9:
#line 913 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 914 "SequencePathModule.cs"
            {
#line 915 "SequencePathModule.cs"
                int width = 0;
#line 916 "SequencePathModule.cs"
#line 916 "SequencePathModule.cs"
                float csharp2cuda_temp_133 = (second)->scalar_value;
#line 916 "SequencePathModule.cs"
                int* csharp2cuda_temp_134 = &(width);
#line 916 "SequencePathModule.cs"
                bool csharp2cuda_temp_135 = mathblocks_sequence_positive_integer(csharp2cuda_temp_133, csharp2cuda_temp_134);
#line 916 "SequencePathModule.cs"
                bool csharp2cuda_temp_136;
#line 916 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_135))))
                {
#line 916 "SequencePathModule.cs"
                    int csharp2cuda_temp_137 = (first)->count;
#line 916 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = ((width) > (csharp2cuda_temp_137));
                }
                else
                {
#line 916 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = true;
                }
                if (csharp2cuda_temp_136)
#line 917 "SequencePathModule.cs"
                {
#line 918 "SequencePathModule.cs"
#line 918 "SequencePathModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
                }
                else
#line 921 "SequencePathModule.cs"
                {
#line 922 "SequencePathModule.cs"
#line 922 "SequencePathModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 922 "SequencePathModule.cs"
                    bool csharp2cuda_temp_140 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_139, width), 1));
                    if ((!(csharp2cuda_temp_140)))
                    {
#line 923 "SequencePathModule.cs"
                        break;
                    }
#line 924 "SequencePathModule.cs"
#line 924 "SequencePathModule.cs"
                    int csharp2cuda_temp_141 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_141, width, result);
#line 925 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 926 "SequencePathModule.cs"
                    {
#line 927 "SequencePathModule.cs"
                        float scale = __fdiv_rn(1.0f, ((float)(width)));
#line 928 "SequencePathModule.cs"
                        {
#line 928 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 928 "SequencePathModule.cs"
                                int csharp2cuda_temp_143 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_143))))
                                    break;
#line 929 "SequencePathModule.cs"
#line 929 "SequencePathModule.cs"
                                float* csharp2cuda_temp_144 = &((result)[index]);
#line 929 "SequencePathModule.cs"
                                float csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
                                (*(csharp2cuda_temp_144) = __fmul_rn(csharp2cuda_temp_145, scale));
#line 928 "SequencePathModule.cs"
                                int* csharp2cuda_temp_142 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                            }
                        }
                    }
#line 931 "SequencePathModule.cs"
                    {
#line 931 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 931 "SequencePathModule.cs"
                            int csharp2cuda_temp_147 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_147))))
                                break;
#line 932 "SequencePathModule.cs"
#line 932 "SequencePathModule.cs"
                            float csharp2cuda_temp_148 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_148))))
                            {
#line 932 "SequencePathModule.cs"
#line 932 "SequencePathModule.cs"
                                int* csharp2cuda_temp_149 = &((output)->valid);
                                (*(csharp2cuda_temp_149) = 0);
                            }
#line 931 "SequencePathModule.cs"
                            int* csharp2cuda_temp_146 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
                        }
                    }
                }
            }
#line 935 "SequencePathModule.cs"
            break;
#line 936 "SequencePathModule.cs"
        case 5:
        case 7:
#line 938 "SequencePathModule.cs"
            {
#line 939 "SequencePathModule.cs"
                int width = 0;
#line 940 "SequencePathModule.cs"
                float csharp2cuda_temp_150;
#line 940 "SequencePathModule.cs"
                if (((opcode) == (5)))
                {
#line 940 "SequencePathModule.cs"
                    csharp2cuda_temp_150 = 0.5f;
                }
                else
                {
#line 940 "SequencePathModule.cs"
                    csharp2cuda_temp_150 = (third)->scalar_value;
                }
#line 940 "SequencePathModule.cs"
                float probability = csharp2cuda_temp_150;
#line 941 "SequencePathModule.cs"
#line 941 "SequencePathModule.cs"
                float csharp2cuda_temp_151 = (second)->scalar_value;
#line 941 "SequencePathModule.cs"
                int* csharp2cuda_temp_152 = &(width);
#line 941 "SequencePathModule.cs"
                bool csharp2cuda_temp_153 = mathblocks_sequence_positive_integer(csharp2cuda_temp_151, csharp2cuda_temp_152);
#line 941 "SequencePathModule.cs"
                bool csharp2cuda_temp_154;
#line 941 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_153))))
                {
#line 942 "SequencePathModule.cs"
                    int csharp2cuda_temp_155 = (first)->count;
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_154 = ((width) > (csharp2cuda_temp_155));
                }
                else
                {
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_154 = true;
                }
#line 941 "SequencePathModule.cs"
                bool csharp2cuda_temp_156;
#line 941 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_154))
                {
#line 942 "SequencePathModule.cs"
                    bool csharp2cuda_temp_157;
#line 942 "SequencePathModule.cs"
                    if (((probability) >= (0.0f)))
                    {
#line 942 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = ((probability) <= (1.0f));
                    }
                    else
                    {
#line 942 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = false;
                    }
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = (!(csharp2cuda_temp_157));
                }
                else
                {
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = true;
                }
#line 941 "SequencePathModule.cs"
                bool csharp2cuda_temp_158;
#line 941 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_156))
                {
#line 943 "SequencePathModule.cs"
                    bool csharp2cuda_temp_159;
#line 943 "SequencePathModule.cs"
                    if (((width) > (1)))
                    {
#line 943 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 943 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = false;
                    }
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = csharp2cuda_temp_159;
                }
                else
                {
#line 941 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = true;
                }
                if (csharp2cuda_temp_158)
#line 944 "SequencePathModule.cs"
                {
#line 945 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 945 "SequencePathModule.cs"
#line 945 "SequencePathModule.cs"
                        int* csharp2cuda_temp_160 = &((output)->valid);
                        (*(csharp2cuda_temp_160) = 0);
                    }
#line 946 "SequencePathModule.cs"
                    break;
                }
#line 948 "SequencePathModule.cs"
#line 948 "SequencePathModule.cs"
                int csharp2cuda_temp_161 = (first)->count;
#line 948 "SequencePathModule.cs"
                bool csharp2cuda_temp_162 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_161, width), 1));
                if ((!(csharp2cuda_temp_162)))
                {
#line 949 "SequencePathModule.cs"
                    break;
                }
#line 950 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 951 "SequencePathModule.cs"
                {
#line 953 "SequencePathModule.cs"
#line 953 "SequencePathModule.cs"
                    float* csharp2cuda_temp_163 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_163) = probability);
#line 954 "SequencePathModule.cs"
#line 954 "SequencePathModule.cs"
                    int* csharp2cuda_temp_164 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_164) = width);
                }
#line 956 "SequencePathModule.cs"
                __syncthreads();
#line 957 "SequencePathModule.cs"
                if (((width) == (1)))
#line 958 "SequencePathModule.cs"
                {
#line 959 "SequencePathModule.cs"
                    {
#line 959 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 959 "SequencePathModule.cs"
                            int csharp2cuda_temp_167 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_167))))
                                break;
#line 960 "SequencePathModule.cs"
#line 960 "SequencePathModule.cs"
                            float* csharp2cuda_temp_168 = &((result)[index]);
#line 960 "SequencePathModule.cs"
                            float csharp2cuda_temp_169 = (a)[index];
                            (*(csharp2cuda_temp_168) = csharp2cuda_temp_169);
#line 959 "SequencePathModule.cs"
                            int* csharp2cuda_temp_165 = &(index);
#line 959 "SequencePathModule.cs"
                            int csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
                            (*(csharp2cuda_temp_165) = csharp2cuda_i32_add(csharp2cuda_temp_166, blockDim.x));
                        }
                    }
#line 961 "SequencePathModule.cs"
                    __syncthreads();
#line 962 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 963 "SequencePathModule.cs"
                    {
#line 964 "SequencePathModule.cs"
#line 964 "SequencePathModule.cs"
                        float* csharp2cuda_temp_170 = &((output)->scalar_value);
#line 964 "SequencePathModule.cs"
                        int csharp2cuda_temp_171 = (first)->count;
                        (*(csharp2cuda_temp_170) = ((float)(csharp2cuda_temp_171)));
#line 965 "SequencePathModule.cs"
#line 965 "SequencePathModule.cs"
                        int* csharp2cuda_temp_172 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_172) = 0);
                    }
#line 967 "SequencePathModule.cs"
                    break;
                }
#line 969 "SequencePathModule.cs"
#line 969 "SequencePathModule.cs"
                bool csharp2cuda_temp_173;
#line 969 "SequencePathModule.cs"
                if (!(((probability) == (0.0f))))
                {
#line 969 "SequencePathModule.cs"
                    csharp2cuda_temp_173 = ((probability) == (1.0f));
                }
                else
                {
#line 969 "SequencePathModule.cs"
                    csharp2cuda_temp_173 = true;
                }
                if (csharp2cuda_temp_173)
#line 970 "SequencePathModule.cs"
                {
#line 971 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 972 "SequencePathModule.cs"
                    {
#line 973 "SequencePathModule.cs"
#line 975 "SequencePathModule.cs"
                        int csharp2cuda_temp_174 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_174, width, result, ((int*)(scratch)), ((probability) == (0.0f)));
#line 980 "SequencePathModule.cs"
#line 980 "SequencePathModule.cs"
                        float* csharp2cuda_temp_175 = &((output)->scalar_value);
#line 981 "SequencePathModule.cs"
                        int csharp2cuda_temp_176 = (first)->count;
#line 981 "SequencePathModule.cs"
                        int csharp2cuda_temp_177 = (output)->count;
                        (*(csharp2cuda_temp_175) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_176)), ((long long)(3))), ((long long)(csharp2cuda_temp_177))))));
#line 982 "SequencePathModule.cs"
#line 982 "SequencePathModule.cs"
                        int* csharp2cuda_temp_178 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_178) = 0);
                    }
#line 984 "SequencePathModule.cs"
                    __syncthreads();
#line 985 "SequencePathModule.cs"
                    break;
                }
#line 988 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 989 "SequencePathModule.cs"
#line 991 "SequencePathModule.cs"
                int csharp2cuda_temp_179 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_179, order_scratch, output);
#line 994 "SequencePathModule.cs"
#line 994 "SequencePathModule.cs"
                bool csharp2cuda_temp_180 = (output)->valid;
                if ((!(csharp2cuda_temp_180)))
                {
#line 995 "SequencePathModule.cs"
                    break;
                }
#line 996 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 997 "SequencePathModule.cs"
                int csharp2cuda_temp_181 = (first)->count;
#line 997 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_181);
#line 998 "SequencePathModule.cs"
                int csharp2cuda_temp_182 = (first)->count;
#line 998 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_182)));
#line 999 "SequencePathModule.cs"
                int csharp2cuda_temp_183 = (first)->count;
#line 999 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_183);
#line 1000 "SequencePathModule.cs"
                int csharp2cuda_temp_184 = (first)->count;
#line 1000 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_184);
#line 1001 "SequencePathModule.cs"
                int csharp2cuda_temp_185 = (first)->count;
#line 1001 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_185);
#line 1002 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 1003 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 1004 "SequencePathModule.cs"
                int csharp2cuda_temp_186 = (first)->count;
#line 1004 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_186);
#line 1005 "SequencePathModule.cs"
                float quantile_position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 1006 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floorf(quantile_position));
#line 1007 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceilf(quantile_position));
#line 1008 "SequencePathModule.cs"
                float weight = __fsub_rn(quantile_position, ((float)(lower_index)));
#line 1010 "SequencePathModule.cs"
#line 1010 "SequencePathModule.cs"
                int csharp2cuda_temp_187 = (output)->count;
                if (((csharp2cuda_temp_187) == (1)))
#line 1011 "SequencePathModule.cs"
                {
#line 1012 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1013 "SequencePathModule.cs"
                    {
#line 1014 "SequencePathModule.cs"
                        int csharp2cuda_temp_188 = (first_indexes)[lower_index];
#line 1014 "SequencePathModule.cs"
                        float lower_value = (a)[csharp2cuda_temp_188];
#line 1015 "SequencePathModule.cs"
                        int csharp2cuda_temp_189 = (first_indexes)[upper_index];
#line 1015 "SequencePathModule.cs"
                        float upper_value = (a)[csharp2cuda_temp_189];
#line 1016 "SequencePathModule.cs"
#line 1016 "SequencePathModule.cs"
                        float* csharp2cuda_temp_190 = &((result)[0]);
                        (*(csharp2cuda_temp_190) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1017 "SequencePathModule.cs"
#line 1017 "SequencePathModule.cs"
                        int* csharp2cuda_temp_191 = &((output)->valid);
#line 1017 "SequencePathModule.cs"
                        float csharp2cuda_temp_192 = (result)[0];
                        (*(csharp2cuda_temp_191) = isfinite(csharp2cuda_temp_192));
#line 1018 "SequencePathModule.cs"
#line 1018 "SequencePathModule.cs"
                        float* csharp2cuda_temp_193 = &((output)->scalar_value);
#line 1018 "SequencePathModule.cs"
                        int csharp2cuda_temp_194 = (first)->count;
                        (*(csharp2cuda_temp_193) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_194)), ((long long)(64))), ((long long)(2))))));
#line 1019 "SequencePathModule.cs"
#line 1019 "SequencePathModule.cs"
                        int* csharp2cuda_temp_195 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_195) = 64);
                    }
#line 1021 "SequencePathModule.cs"
                    __syncthreads();
#line 1022 "SequencePathModule.cs"
                    break;
                }
#line 1025 "SequencePathModule.cs"
                {
#line 1025 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 1025 "SequencePathModule.cs"
                        int csharp2cuda_temp_198 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_198))))
                            break;
#line 1026 "SequencePathModule.cs"
                        {
#line 1027 "SequencePathModule.cs"
#line 1027 "SequencePathModule.cs"
                            int* csharp2cuda_temp_199 = &((positions)[index]);
                            (*(csharp2cuda_temp_199) = csharp2cuda_i32_neg(1));
#line 1028 "SequencePathModule.cs"
#line 1028 "SequencePathModule.cs"
                            int* csharp2cuda_temp_200 = &((kinds)[index]);
                            (*(csharp2cuda_temp_200) = csharp2cuda_i32_neg(1));
                        }
#line 1025 "SequencePathModule.cs"
                        int* csharp2cuda_temp_196 = &(index);
#line 1025 "SequencePathModule.cs"
                        int csharp2cuda_temp_197 = *(csharp2cuda_temp_196);
                        (*(csharp2cuda_temp_196) = csharp2cuda_i32_add(csharp2cuda_temp_197, blockDim.x));
                    }
                }
#line 1030 "SequencePathModule.cs"
                __syncthreads();
#line 1031 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1032 "SequencePathModule.cs"
                {
#line 1033 "SequencePathModule.cs"
                    int lower_count = 0;
#line 1034 "SequencePathModule.cs"
                    int upper_count = 0;
#line 1035 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 1036 "SequencePathModule.cs"
                    {
#line 1036 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 1037 "SequencePathModule.cs"
                            {
#line 1038 "SequencePathModule.cs"
#line 1038 "SequencePathModule.cs"
                                bool csharp2cuda_temp_202;
#line 1038 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 1038 "SequencePathModule.cs"
                                    csharp2cuda_temp_202 = ((upper_count) == (0));
                                }
                                else
                                {
#line 1038 "SequencePathModule.cs"
                                    csharp2cuda_temp_202 = false;
                                }
                                if (csharp2cuda_temp_202)
#line 1039 "SequencePathModule.cs"
                                {
#line 1040 "SequencePathModule.cs"
#line 1042 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_203 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_203, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 1050 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 1051 "SequencePathModule.cs"
                                    {
#line 1052 "SequencePathModule.cs"
#line 1054 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_204 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_204, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 1062 "SequencePathModule.cs"
#line 1062 "SequencePathModule.cs"
                                        int csharp2cuda_temp_205 = (ranks)[index];
#line 1062 "SequencePathModule.cs"
                                        int csharp2cuda_temp_206 = (lower_heap)[0];
#line 1062 "SequencePathModule.cs"
                                        int csharp2cuda_temp_207 = (ranks)[csharp2cuda_temp_206];
                                        if (((csharp2cuda_temp_205) <= (csharp2cuda_temp_207)))
#line 1063 "SequencePathModule.cs"
                                        {
#line 1064 "SequencePathModule.cs"
#line 1066 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_208 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_208, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 1075 "SequencePathModule.cs"
                                        {
#line 1076 "SequencePathModule.cs"
#line 1078 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_209 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_209, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 1086 "SequencePathModule.cs"
                                int csharp2cuda_temp_210;
#line 1086 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 1086 "SequencePathModule.cs"
                                    csharp2cuda_temp_210 = target_lower_count;
                                }
                                else
                                {
#line 1086 "SequencePathModule.cs"
                                    csharp2cuda_temp_210 = csharp2cuda_i32_add(index, 1);
                                }
#line 1086 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_210;
#line 1089 "SequencePathModule.cs"
#line 1091 "SequencePathModule.cs"
                                int* csharp2cuda_temp_211 = &(lower_count);
#line 1093 "SequencePathModule.cs"
                                int* csharp2cuda_temp_212 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_211, upper_heap, csharp2cuda_temp_212, active_target, positions, kinds, ranks);
                            }
#line 1036 "SequencePathModule.cs"
                            int* csharp2cuda_temp_201 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_201));
                        }
                    }
#line 1099 "SequencePathModule.cs"
                    {
#line 1099 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1099 "SequencePathModule.cs"
                            int csharp2cuda_temp_214 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_214))))
                                break;
#line 1100 "SequencePathModule.cs"
                            {
#line 1101 "SequencePathModule.cs"
                                int csharp2cuda_temp_215 = (lower_heap)[0];
#line 1101 "SequencePathModule.cs"
                                float lower_value = (a)[csharp2cuda_temp_215];
#line 1102 "SequencePathModule.cs"
                                float csharp2cuda_temp_216;
#line 1102 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 1102 "SequencePathModule.cs"
                                    csharp2cuda_temp_216 = lower_value;
                                }
                                else
                                {
#line 1104 "SequencePathModule.cs"
                                    int csharp2cuda_temp_217 = (upper_heap)[0];
#line 1102 "SequencePathModule.cs"
                                    csharp2cuda_temp_216 = (a)[csharp2cuda_temp_217];
                                }
#line 1102 "SequencePathModule.cs"
                                float upper_value = csharp2cuda_temp_216;
#line 1105 "SequencePathModule.cs"
#line 1105 "SequencePathModule.cs"
                                float* csharp2cuda_temp_218 = &((result)[start]);
                                (*(csharp2cuda_temp_218) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1106 "SequencePathModule.cs"
#line 1106 "SequencePathModule.cs"
                                float csharp2cuda_temp_219 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_219))))
#line 1107 "SequencePathModule.cs"
                                {
#line 1108 "SequencePathModule.cs"
#line 1108 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_220 = &((output)->valid);
                                    (*(csharp2cuda_temp_220) = 0);
#line 1109 "SequencePathModule.cs"
                                    break;
                                }
#line 1111 "SequencePathModule.cs"
#line 1111 "SequencePathModule.cs"
                                int csharp2cuda_temp_221 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_221)))
                                {
#line 1112 "SequencePathModule.cs"
                                    break;
                                }
#line 1113 "SequencePathModule.cs"
                                int outgoing = start;
#line 1114 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 1115 "SequencePathModule.cs"
#line 1115 "SequencePathModule.cs"
                                int csharp2cuda_temp_222 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_222) == (0)))
#line 1116 "SequencePathModule.cs"
                                {
#line 1117 "SequencePathModule.cs"
#line 1119 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_223 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_223, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 1127 "SequencePathModule.cs"
                                {
#line 1128 "SequencePathModule.cs"
#line 1130 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_224 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_224, outgoing, positions, kinds, ranks, false);
                                }
#line 1137 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 1138 "SequencePathModule.cs"
                                {
#line 1139 "SequencePathModule.cs"
#line 1141 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_225 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_225, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 1149 "SequencePathModule.cs"
#line 1149 "SequencePathModule.cs"
                                    int csharp2cuda_temp_226 = (ranks)[incoming];
#line 1149 "SequencePathModule.cs"
                                    int csharp2cuda_temp_227 = (lower_heap)[0];
#line 1149 "SequencePathModule.cs"
                                    int csharp2cuda_temp_228 = (ranks)[csharp2cuda_temp_227];
                                    if (((csharp2cuda_temp_226) <= (csharp2cuda_temp_228)))
#line 1150 "SequencePathModule.cs"
                                    {
#line 1151 "SequencePathModule.cs"
#line 1153 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_229 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_229, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 1162 "SequencePathModule.cs"
                                    {
#line 1163 "SequencePathModule.cs"
#line 1165 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_230 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_230, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 1173 "SequencePathModule.cs"
#line 1175 "SequencePathModule.cs"
                                int* csharp2cuda_temp_231 = &(lower_count);
#line 1177 "SequencePathModule.cs"
                                int* csharp2cuda_temp_232 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_231, upper_heap, csharp2cuda_temp_232, target_lower_count, positions, kinds, ranks);
                            }
#line 1099 "SequencePathModule.cs"
                            int* csharp2cuda_temp_213 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_213));
                        }
                    }
#line 1183 "SequencePathModule.cs"
                    int heap_height = 1;
#line 1184 "SequencePathModule.cs"
                    {
#line 1184 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 1185 "SequencePathModule.cs"
#line 1185 "SequencePathModule.cs"
                            int* csharp2cuda_temp_234 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_234));
#line 1184 "SequencePathModule.cs"
                            int* csharp2cuda_temp_233 = &(value);
                            (*(csharp2cuda_temp_233) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 1187 "SequencePathModule.cs"
                    int csharp2cuda_temp_235 = (first)->count;
#line 1186 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_235, width))))), ((long long)(heap_height)));
#line 1188 "SequencePathModule.cs"
                    int csharp2cuda_temp_236 = (output)->count;
#line 1188 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_236)), ((long long)(2)));
#line 1189 "SequencePathModule.cs"
#line 1189 "SequencePathModule.cs"
                    float* csharp2cuda_temp_237 = &((output)->scalar_value);
#line 1190 "SequencePathModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
                    (*(csharp2cuda_temp_237) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_238)), ((long long)(64))), heap_bound), selection_bound))));
#line 1191 "SequencePathModule.cs"
#line 1191 "SequencePathModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_239) = 64);
                }
#line 1193 "SequencePathModule.cs"
                __syncthreads();
#line 1194 "SequencePathModule.cs"
                break;
            }
#line 1196 "SequencePathModule.cs"
        case 8:
        case 10:
#line 1198 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1199 "SequencePathModule.cs"
            {
#line 1200 "SequencePathModule.cs"
                int width = 0;
#line 1201 "SequencePathModule.cs"
#line 1201 "SequencePathModule.cs"
                float csharp2cuda_temp_240 = (second)->scalar_value;
#line 1201 "SequencePathModule.cs"
                int* csharp2cuda_temp_241 = &(width);
#line 1201 "SequencePathModule.cs"
                bool csharp2cuda_temp_242 = mathblocks_sequence_positive_integer(csharp2cuda_temp_240, csharp2cuda_temp_241);
#line 1201 "SequencePathModule.cs"
                bool csharp2cuda_temp_243;
#line 1201 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_242))))
                {
#line 1201 "SequencePathModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 1201 "SequencePathModule.cs"
                    csharp2cuda_temp_243 = ((width) > (csharp2cuda_temp_244));
                }
                else
                {
#line 1201 "SequencePathModule.cs"
                    csharp2cuda_temp_243 = true;
                }
                if (csharp2cuda_temp_243)
#line 1202 "SequencePathModule.cs"
                {
#line 1203 "SequencePathModule.cs"
#line 1203 "SequencePathModule.cs"
                    int* csharp2cuda_temp_245 = &((output)->valid);
                    (*(csharp2cuda_temp_245) = 0);
                }
                else
#line 1206 "SequencePathModule.cs"
                {
#line 1207 "SequencePathModule.cs"
#line 1207 "SequencePathModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1207 "SequencePathModule.cs"
                    bool csharp2cuda_temp_247 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_246, width), 1));
                    if ((!(csharp2cuda_temp_247)))
                    {
#line 1208 "SequencePathModule.cs"
                        break;
                    }
#line 1209 "SequencePathModule.cs"
                    {
#line 1209 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1209 "SequencePathModule.cs"
                            int csharp2cuda_temp_249 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_249))))
                                break;
#line 1210 "SequencePathModule.cs"
                            {
#line 1211 "SequencePathModule.cs"
                                float mean = 0.0f;
#line 1212 "SequencePathModule.cs"
                                {
#line 1212 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1213 "SequencePathModule.cs"
#line 1213 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_251 = &(mean);
#line 1213 "SequencePathModule.cs"
                                        float csharp2cuda_temp_252 = *(csharp2cuda_temp_251);
#line 1213 "SequencePathModule.cs"
                                        float csharp2cuda_temp_253 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_251) = __fadd_rn(csharp2cuda_temp_252, csharp2cuda_temp_253));
#line 1212 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_250 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_250));
                                    }
                                }
#line 1214 "SequencePathModule.cs"
#line 1214 "SequencePathModule.cs"
                                float* csharp2cuda_temp_254 = &(mean);
#line 1214 "SequencePathModule.cs"
                                float csharp2cuda_temp_255 = *(csharp2cuda_temp_254);
                                (*(csharp2cuda_temp_254) = __fdiv_rn(csharp2cuda_temp_255, ((float)(width))));
#line 1215 "SequencePathModule.cs"
                                float sum_squares = 0.0f;
#line 1216 "SequencePathModule.cs"
                                {
#line 1216 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1217 "SequencePathModule.cs"
                                        {
#line 1218 "SequencePathModule.cs"
                                            float csharp2cuda_temp_257 = (a)[csharp2cuda_i32_add(start, index)];
#line 1218 "SequencePathModule.cs"
                                            float difference = __fsub_rn(csharp2cuda_temp_257, mean);
#line 1219 "SequencePathModule.cs"
#line 1219 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_258 = &(sum_squares);
#line 1219 "SequencePathModule.cs"
                                            float csharp2cuda_temp_259 = *(csharp2cuda_temp_258);
                                            (*(csharp2cuda_temp_258) = __fadd_rn(csharp2cuda_temp_259, __fmul_rn(difference, difference)));
                                        }
#line 1216 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_256 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_256));
                                    }
                                }
#line 1221 "SequencePathModule.cs"
                                float csharp2cuda_temp_260 = __fdiv_rn(sum_squares, ((float)(width)));
#line 1221 "SequencePathModule.cs"
                                float deviation = mathblocks_square_root(csharp2cuda_temp_260);
#line 1222 "SequencePathModule.cs"
#line 1222 "SequencePathModule.cs"
                                float* csharp2cuda_temp_261 = &((result)[start]);
#line 1222 "SequencePathModule.cs"
                                float csharp2cuda_temp_262;
#line 1222 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 1222 "SequencePathModule.cs"
                                    csharp2cuda_temp_262 = deviation;
                                }
                                else
                                {
#line 1222 "SequencePathModule.cs"
                                    csharp2cuda_temp_262 = __fmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_261) = csharp2cuda_temp_262);
#line 1223 "SequencePathModule.cs"
#line 1223 "SequencePathModule.cs"
                                float csharp2cuda_temp_263 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_263))))
                                {
#line 1224 "SequencePathModule.cs"
#line 1224 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_264 = &((output)->valid);
                                    (*(csharp2cuda_temp_264) = 0);
                                }
                            }
#line 1209 "SequencePathModule.cs"
                            int* csharp2cuda_temp_248 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
                        }
                    }
                }
            }
#line 1228 "SequencePathModule.cs"
            break;
#line 1229 "SequencePathModule.cs"
        case 11:
#line 1230 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1231 "SequencePathModule.cs"
            {
#line 1232 "SequencePathModule.cs"
#line 1232 "SequencePathModule.cs"
                int csharp2cuda_temp_265 = (first)->count;
#line 1232 "SequencePathModule.cs"
                bool csharp2cuda_temp_266 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_265);
                if ((!(csharp2cuda_temp_266)))
                {
#line 1233 "SequencePathModule.cs"
                    break;
                }
#line 1234 "SequencePathModule.cs"
#line 1234 "SequencePathModule.cs"
                int csharp2cuda_temp_267 = (first)->count;
#line 1234 "SequencePathModule.cs"
                bool csharp2cuda_temp_268;
#line 1234 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_267)))))
                {
#line 1234 "SequencePathModule.cs"
                    csharp2cuda_temp_268 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1234 "SequencePathModule.cs"
                    csharp2cuda_temp_268 = true;
                }
                if (csharp2cuda_temp_268)
#line 1235 "SequencePathModule.cs"
                {
#line 1236 "SequencePathModule.cs"
#line 1236 "SequencePathModule.cs"
                    int* csharp2cuda_temp_269 = &((output)->valid);
                    (*(csharp2cuda_temp_269) = 0);
                }
                else
#line 1239 "SequencePathModule.cs"
                {
#line 1240 "SequencePathModule.cs"
                    {
#line 1240 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1240 "SequencePathModule.cs"
                            int csharp2cuda_temp_271 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_271))))
                                break;
#line 1241 "SequencePathModule.cs"
#line 1241 "SequencePathModule.cs"
                            float* csharp2cuda_temp_272 = &((result)[index]);
#line 1241 "SequencePathModule.cs"
                            float csharp2cuda_temp_273 = (a)[index];
                            (*(csharp2cuda_temp_272) = csharp2cuda_temp_273);
#line 1240 "SequencePathModule.cs"
                            int* csharp2cuda_temp_270 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
                        }
                    }
#line 1242 "SequencePathModule.cs"
                    int length = (first)->count;
#line 1243 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(2.0f));
#line 1244 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 1245 "SequencePathModule.cs"
                        {
#line 1246 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 1247 "SequencePathModule.cs"
                            {
#line 1247 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 1248 "SequencePathModule.cs"
                                    {
#line 1249 "SequencePathModule.cs"
#line 1249 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_275 = &((scratch)[index]);
#line 1249 "SequencePathModule.cs"
                                        float csharp2cuda_temp_276 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1249 "SequencePathModule.cs"
                                        float csharp2cuda_temp_277 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_275) = __fmul_rn(__fadd_rn(csharp2cuda_temp_276, csharp2cuda_temp_277), scale));
#line 1250 "SequencePathModule.cs"
#line 1250 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_278 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 1250 "SequencePathModule.cs"
                                        float csharp2cuda_temp_279 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1250 "SequencePathModule.cs"
                                        float csharp2cuda_temp_280 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_278) = __fmul_rn(__fsub_rn(csharp2cuda_temp_279, csharp2cuda_temp_280), scale));
                                    }
#line 1247 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_274 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_274));
                                }
                            }
#line 1252 "SequencePathModule.cs"
                            {
#line 1252 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 1253 "SequencePathModule.cs"
#line 1253 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_282 = &((result)[index]);
#line 1253 "SequencePathModule.cs"
                                    float csharp2cuda_temp_283 = (scratch)[index];
                                    (*(csharp2cuda_temp_282) = csharp2cuda_temp_283);
#line 1252 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_281 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_281));
                                }
                            }
#line 1254 "SequencePathModule.cs"
#line 1254 "SequencePathModule.cs"
                            int* csharp2cuda_temp_284 = &(length);
                            (*(csharp2cuda_temp_284) = half);
                        }
                    }
#line 1256 "SequencePathModule.cs"
                    {
#line 1256 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1256 "SequencePathModule.cs"
                            int csharp2cuda_temp_286 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_286))))
                                break;
#line 1257 "SequencePathModule.cs"
#line 1257 "SequencePathModule.cs"
                            float csharp2cuda_temp_287 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_287))))
                            {
#line 1257 "SequencePathModule.cs"
#line 1257 "SequencePathModule.cs"
                                int* csharp2cuda_temp_288 = &((output)->valid);
                                (*(csharp2cuda_temp_288) = 0);
                            }
#line 1256 "SequencePathModule.cs"
                            int* csharp2cuda_temp_285 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_285));
                        }
                    }
                }
            }
#line 1260 "SequencePathModule.cs"
            break;
#line 1261 "SequencePathModule.cs"
        case 12:
#line 1262 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1263 "SequencePathModule.cs"
            {
#line 1264 "SequencePathModule.cs"
#line 1264 "SequencePathModule.cs"
                int csharp2cuda_temp_289 = (first)->count;
#line 1264 "SequencePathModule.cs"
                bool csharp2cuda_temp_290 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_289);
                if ((!(csharp2cuda_temp_290)))
                {
#line 1265 "SequencePathModule.cs"
                    break;
                }
#line 1266 "SequencePathModule.cs"
#line 1266 "SequencePathModule.cs"
                int csharp2cuda_temp_291 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_291))))
#line 1267 "SequencePathModule.cs"
                {
#line 1268 "SequencePathModule.cs"
#line 1268 "SequencePathModule.cs"
                    int* csharp2cuda_temp_292 = &((output)->valid);
                    (*(csharp2cuda_temp_292) = 0);
                }
                else
#line 1271 "SequencePathModule.cs"
                {
#line 1272 "SequencePathModule.cs"
                    {
#line 1272 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1272 "SequencePathModule.cs"
                            int csharp2cuda_temp_294 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_294))))
                                break;
#line 1273 "SequencePathModule.cs"
#line 1273 "SequencePathModule.cs"
                            float* csharp2cuda_temp_295 = &((result)[index]);
#line 1273 "SequencePathModule.cs"
                            float csharp2cuda_temp_296 = (a)[index];
                            (*(csharp2cuda_temp_295) = csharp2cuda_temp_296);
#line 1272 "SequencePathModule.cs"
                            int* csharp2cuda_temp_293 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_293));
                        }
                    }
#line 1274 "SequencePathModule.cs"
                    {
#line 1274 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 1274 "SequencePathModule.cs"
                            int csharp2cuda_temp_299 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_299))))
                                break;
#line 1275 "SequencePathModule.cs"
                            {
#line 1276 "SequencePathModule.cs"
                                {
#line 1276 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 1276 "SequencePathModule.cs"
                                        int csharp2cuda_temp_302 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_302))))
                                            break;
#line 1277 "SequencePathModule.cs"
                                        {
#line 1278 "SequencePathModule.cs"
                                            {
#line 1278 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 1279 "SequencePathModule.cs"
                                                    {
#line 1280 "SequencePathModule.cs"
                                                        float left = (result)[csharp2cuda_i32_add(start, offset)];
#line 1281 "SequencePathModule.cs"
                                                        float right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 1282 "SequencePathModule.cs"
#line 1282 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_304 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_304) = __fadd_rn(left, right));
#line 1283 "SequencePathModule.cs"
#line 1283 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_305 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_305) = __fsub_rn(left, right));
                                                    }
#line 1278 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_303 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
                                                }
                                            }
                                        }
#line 1276 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_300 = &(start);
#line 1276 "SequencePathModule.cs"
                                        int csharp2cuda_temp_301 = *(csharp2cuda_temp_300);
                                        (*(csharp2cuda_temp_300) = csharp2cuda_i32_add(csharp2cuda_temp_301, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 1274 "SequencePathModule.cs"
                            int* csharp2cuda_temp_297 = &(width);
#line 1274 "SequencePathModule.cs"
                            int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
                            (*(csharp2cuda_temp_297) = csharp2cuda_i32_mul(csharp2cuda_temp_298, 2));
                        }
                    }
#line 1287 "SequencePathModule.cs"
                    int csharp2cuda_temp_306 = (first)->count;
#line 1287 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(((float)(csharp2cuda_temp_306))));
#line 1288 "SequencePathModule.cs"
                    {
#line 1288 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1288 "SequencePathModule.cs"
                            int csharp2cuda_temp_308 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_308))))
                                break;
#line 1289 "SequencePathModule.cs"
                            {
#line 1290 "SequencePathModule.cs"
#line 1290 "SequencePathModule.cs"
                                float* csharp2cuda_temp_309 = &((result)[index]);
#line 1290 "SequencePathModule.cs"
                                float csharp2cuda_temp_310 = *(csharp2cuda_temp_309);
                                (*(csharp2cuda_temp_309) = __fmul_rn(csharp2cuda_temp_310, scale));
#line 1291 "SequencePathModule.cs"
#line 1291 "SequencePathModule.cs"
                                float csharp2cuda_temp_311 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_311))))
                                {
#line 1291 "SequencePathModule.cs"
#line 1291 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_312 = &((output)->valid);
                                    (*(csharp2cuda_temp_312) = 0);
                                }
                            }
#line 1288 "SequencePathModule.cs"
                            int* csharp2cuda_temp_307 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                        }
                    }
                }
            }
#line 1295 "SequencePathModule.cs"
            break;
#line 1296 "SequencePathModule.cs"
        case 13:
#line 1297 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1298 "SequencePathModule.cs"
            {
#line 1299 "SequencePathModule.cs"
#line 1299 "SequencePathModule.cs"
                int csharp2cuda_temp_313 = (first)->count;
#line 1299 "SequencePathModule.cs"
                bool csharp2cuda_temp_314 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_313);
                if ((!(csharp2cuda_temp_314)))
                {
#line 1300 "SequencePathModule.cs"
                    break;
                }
#line 1301 "SequencePathModule.cs"
                float sum = 0.0f;
#line 1302 "SequencePathModule.cs"
                {
#line 1302 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1302 "SequencePathModule.cs"
                        int csharp2cuda_temp_316 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_316))))
                            break;
#line 1303 "SequencePathModule.cs"
                        {
#line 1304 "SequencePathModule.cs"
#line 1304 "SequencePathModule.cs"
                            float* csharp2cuda_temp_317 = &(sum);
#line 1304 "SequencePathModule.cs"
                            float csharp2cuda_temp_318 = *(csharp2cuda_temp_317);
#line 1304 "SequencePathModule.cs"
                            float csharp2cuda_temp_319 = (a)[index];
#line 1304 "SequencePathModule.cs"
                            float csharp2cuda_temp_320 = (second)->scalar_value;
                            (*(csharp2cuda_temp_317) = __fadd_rn(csharp2cuda_temp_318, __fsub_rn(csharp2cuda_temp_319, csharp2cuda_temp_320)));
#line 1305 "SequencePathModule.cs"
#line 1305 "SequencePathModule.cs"
                            float* csharp2cuda_temp_321 = &((result)[index]);
                            (*(csharp2cuda_temp_321) = sum);
#line 1306 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 1307 "SequencePathModule.cs"
#line 1307 "SequencePathModule.cs"
                                int* csharp2cuda_temp_322 = &((output)->valid);
                                (*(csharp2cuda_temp_322) = 0);
                            }
                        }
#line 1302 "SequencePathModule.cs"
                        int* csharp2cuda_temp_315 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_315));
                    }
                }
            }
#line 1310 "SequencePathModule.cs"
            break;
#line 1311 "SequencePathModule.cs"
        case 14:
#line 1312 "SequencePathModule.cs"
            {
#line 1313 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 1314 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 1315 "SequencePathModule.cs"
#line 1315 "SequencePathModule.cs"
                bool csharp2cuda_temp_323;
#line 1315 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 1315 "SequencePathModule.cs"
                    csharp2cuda_temp_323 = ((columns_count) <= (0));
                }
                else
                {
#line 1315 "SequencePathModule.cs"
                    csharp2cuda_temp_323 = true;
                }
#line 1315 "SequencePathModule.cs"
                bool csharp2cuda_temp_324;
#line 1315 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_323))
                {
#line 1315 "SequencePathModule.cs"
                    csharp2cuda_temp_324 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1315 "SequencePathModule.cs"
                    csharp2cuda_temp_324 = true;
                }
                if (csharp2cuda_temp_324)
#line 1316 "SequencePathModule.cs"
                {
#line 1317 "SequencePathModule.cs"
                    __syncthreads();
#line 1318 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1319 "SequencePathModule.cs"
#line 1319 "SequencePathModule.cs"
                        int* csharp2cuda_temp_325 = &((output)->valid);
                        (*(csharp2cuda_temp_325) = 0);
                    }
#line 1320 "SequencePathModule.cs"
                    break;
                }
#line 1323 "SequencePathModule.cs"
                float* diagonal_even = scratch;
#line 1324 "SequencePathModule.cs"
                float* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 1325 "SequencePathModule.cs"
                {
#line 1325 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 1326 "SequencePathModule.cs"
                        {
#line 1327 "SequencePathModule.cs"
                            float* csharp2cuda_temp_327;
#line 1327 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1327 "SequencePathModule.cs"
                                csharp2cuda_temp_327 = diagonal_even;
                            }
                            else
                            {
#line 1327 "SequencePathModule.cs"
                                csharp2cuda_temp_327 = diagonal_odd;
                            }
#line 1327 "SequencePathModule.cs"
                            float* older = csharp2cuda_temp_327;
#line 1328 "SequencePathModule.cs"
                            float* csharp2cuda_temp_328;
#line 1328 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1328 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = diagonal_odd;
                            }
                            else
                            {
#line 1328 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = diagonal_even;
                            }
#line 1328 "SequencePathModule.cs"
                            float* newer = csharp2cuda_temp_328;
#line 1329 "SequencePathModule.cs"
                            int csharp2cuda_temp_329;
#line 1329 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 1329 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 1329 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = 1;
                            }
#line 1329 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_329;
#line 1330 "SequencePathModule.cs"
                            int csharp2cuda_temp_330;
#line 1330 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 1330 "SequencePathModule.cs"
                                csharp2cuda_temp_330 = columns_count;
                            }
                            else
                            {
#line 1330 "SequencePathModule.cs"
                                csharp2cuda_temp_330 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 1330 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_330;
#line 1331 "SequencePathModule.cs"
                            {
#line 1331 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 1332 "SequencePathModule.cs"
                                    {
#line 1333 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 1334 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 1335 "SequencePathModule.cs"
                                        float value = 0.0f;
#line 1336 "SequencePathModule.cs"
                                        if (active)
#line 1337 "SequencePathModule.cs"
                                        {
#line 1338 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 1339 "SequencePathModule.cs"
                                            float csharp2cuda_temp_333;
#line 1339 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 1339 "SequencePathModule.cs"
                                                csharp2cuda_temp_333 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1339 "SequencePathModule.cs"
                                                csharp2cuda_temp_333 = (newer)[right];
                                            }
#line 1339 "SequencePathModule.cs"
                                            float above = csharp2cuda_temp_333;
#line 1340 "SequencePathModule.cs"
                                            float csharp2cuda_temp_334;
#line 1340 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 1340 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1340 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1340 "SequencePathModule.cs"
                                            float before = csharp2cuda_temp_334;
#line 1341 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_335;
#line 1341 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 1341 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = ((right) == (1));
                                            }
                                            else
                                            {
#line 1341 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = true;
                                            }
#line 1341 "SequencePathModule.cs"
                                            float csharp2cuda_temp_336;
#line 1341 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_335)
                                            {
#line 1342 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_337;
#line 1342 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 1342 "SequencePathModule.cs"
                                                    csharp2cuda_temp_337 = ((right) == (1));
                                                }
                                                else
                                                {
#line 1342 "SequencePathModule.cs"
                                                    csharp2cuda_temp_337 = false;
                                                }
#line 1342 "SequencePathModule.cs"
                                                float csharp2cuda_temp_338;
#line 1342 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_337)
                                                {
#line 1342 "SequencePathModule.cs"
                                                    csharp2cuda_temp_338 = 0.0f;
                                                }
                                                else
                                                {
#line 1342 "SequencePathModule.cs"
                                                    csharp2cuda_temp_338 = mathblocks_positive_infinity();
                                                }
#line 1341 "SequencePathModule.cs"
                                                csharp2cuda_temp_336 = csharp2cuda_temp_338;
                                            }
                                            else
                                            {
#line 1341 "SequencePathModule.cs"
                                                csharp2cuda_temp_336 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1341 "SequencePathModule.cs"
                                            float corner = csharp2cuda_temp_336;
#line 1344 "SequencePathModule.cs"
                                            float csharp2cuda_temp_339;
#line 1344 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 1344 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = above;
                                            }
                                            else
                                            {
#line 1344 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = before;
                                            }
#line 1344 "SequencePathModule.cs"
                                            float minimum = csharp2cuda_temp_339;
#line 1345 "SequencePathModule.cs"
#line 1345 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_340 = &(minimum);
#line 1345 "SequencePathModule.cs"
                                            float csharp2cuda_temp_341;
#line 1345 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 1345 "SequencePathModule.cs"
                                                csharp2cuda_temp_341 = minimum;
                                            }
                                            else
                                            {
#line 1345 "SequencePathModule.cs"
                                                csharp2cuda_temp_341 = corner;
                                            }
                                            (*(csharp2cuda_temp_340) = csharp2cuda_temp_341);
#line 1346 "SequencePathModule.cs"
#line 1346 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_342 = &(value);
#line 1346 "SequencePathModule.cs"
                                            float csharp2cuda_temp_343 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 1346 "SequencePathModule.cs"
                                            float csharp2cuda_temp_344 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_342) = __fadd_rn(fabsf(__fsub_rn(csharp2cuda_temp_343, csharp2cuda_temp_344)), minimum));
                                        }
#line 1348 "SequencePathModule.cs"
                                        __syncthreads();
#line 1349 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 1350 "SequencePathModule.cs"
#line 1350 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_345 = &((older)[right]);
                                            (*(csharp2cuda_temp_345) = value);
                                        }
#line 1351 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 1331 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_331 = &(top);
#line 1331 "SequencePathModule.cs"
                                    int csharp2cuda_temp_332 = *(csharp2cuda_temp_331);
                                    (*(csharp2cuda_temp_331) = csharp2cuda_i32_sub(csharp2cuda_temp_332, blockDim.x));
                                }
                            }
                        }
#line 1325 "SequencePathModule.cs"
                        int* csharp2cuda_temp_326 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_326));
                    }
                }
#line 1355 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1356 "SequencePathModule.cs"
                {
#line 1357 "SequencePathModule.cs"
                    float* csharp2cuda_temp_346;
#line 1357 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 1357 "SequencePathModule.cs"
                        csharp2cuda_temp_346 = diagonal_even;
                    }
                    else
                    {
#line 1357 "SequencePathModule.cs"
                        csharp2cuda_temp_346 = diagonal_odd;
                    }
#line 1357 "SequencePathModule.cs"
                    float* last = csharp2cuda_temp_346;
#line 1358 "SequencePathModule.cs"
#line 1358 "SequencePathModule.cs"
                    float* csharp2cuda_temp_347 = &((output)->scalar_value);
#line 1358 "SequencePathModule.cs"
                    float csharp2cuda_temp_348 = (last)[columns_count];
                    (*(csharp2cuda_temp_347) = csharp2cuda_temp_348);
#line 1359 "SequencePathModule.cs"
#line 1359 "SequencePathModule.cs"
                    float csharp2cuda_temp_349 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_349))))
                    {
#line 1360 "SequencePathModule.cs"
#line 1360 "SequencePathModule.cs"
                        int* csharp2cuda_temp_350 = &((output)->valid);
                        (*(csharp2cuda_temp_350) = 0);
                    }
                }
            }
#line 1363 "SequencePathModule.cs"
            break;
#line 1364 "SequencePathModule.cs"
        case 15:
#line 1365 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1366 "SequencePathModule.cs"
            {
#line 1367 "SequencePathModule.cs"
#line 1367 "SequencePathModule.cs"
                float* csharp2cuda_temp_351 = &((output)->scalar_value);
#line 1369 "SequencePathModule.cs"
                int csharp2cuda_temp_352 = (first)->count;
#line 1370 "SequencePathModule.cs"
                float csharp2cuda_temp_353 = (second)->scalar_value;
#line 1371 "SequencePathModule.cs"
                int csharp2cuda_temp_354 = (third)->boolean_value;
#line 1367 "SequencePathModule.cs"
                float csharp2cuda_temp_355 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_352, csharp2cuda_temp_353, ((csharp2cuda_temp_354) != (0)));
                (*(csharp2cuda_temp_351) = csharp2cuda_temp_355);
            }
#line 1373 "SequencePathModule.cs"
            break;
#line 1374 "SequencePathModule.cs"
        case 16:
#line 1375 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1376 "SequencePathModule.cs"
            {
#line 1377 "SequencePathModule.cs"
                float lower = (second)->scalar_value;
#line 1378 "SequencePathModule.cs"
                float upper = (third)->scalar_value;
#line 1379 "SequencePathModule.cs"
#line 1379 "SequencePathModule.cs"
                int csharp2cuda_temp_356 = (first)->count;
#line 1379 "SequencePathModule.cs"
                bool csharp2cuda_temp_357 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_356);
                if ((!(csharp2cuda_temp_357)))
                {
#line 1380 "SequencePathModule.cs"
                    break;
                }
#line 1381 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1382 "SequencePathModule.cs"
                {
#line 1383 "SequencePathModule.cs"
#line 1383 "SequencePathModule.cs"
                    int* csharp2cuda_temp_358 = &((output)->valid);
                    (*(csharp2cuda_temp_358) = 0);
                }
                else
#line 1386 "SequencePathModule.cs"
                {
#line 1387 "SequencePathModule.cs"
                    float state = 0.0f;
#line 1388 "SequencePathModule.cs"
                    {
#line 1388 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1388 "SequencePathModule.cs"
                            int csharp2cuda_temp_360 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_360))))
                                break;
#line 1389 "SequencePathModule.cs"
                            {
#line 1390 "SequencePathModule.cs"
#line 1390 "SequencePathModule.cs"
                                float csharp2cuda_temp_361 = (a)[index];
                                if (((csharp2cuda_temp_361) >= (upper)))
                                {
#line 1391 "SequencePathModule.cs"
#line 1391 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_362 = &(state);
                                    (*(csharp2cuda_temp_362) = 1.0f);
                                }
                                else
                                {
#line 1392 "SequencePathModule.cs"
#line 1392 "SequencePathModule.cs"
                                    float csharp2cuda_temp_363 = (a)[index];
                                    if (((csharp2cuda_temp_363) <= (lower)))
                                    {
#line 1393 "SequencePathModule.cs"
#line 1393 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_364 = &(state);
                                        (*(csharp2cuda_temp_364) = (-(1.0f)));
                                    }
                                }
#line 1394 "SequencePathModule.cs"
#line 1394 "SequencePathModule.cs"
                                float* csharp2cuda_temp_365 = &((result)[index]);
                                (*(csharp2cuda_temp_365) = state);
                            }
#line 1388 "SequencePathModule.cs"
                            int* csharp2cuda_temp_359 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_359));
                        }
                    }
                }
            }
#line 1398 "SequencePathModule.cs"
            break;
#line 1399 "SequencePathModule.cs"
        case 17:
#line 1400 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1401 "SequencePathModule.cs"
            {
#line 1402 "SequencePathModule.cs"
                int csharp2cuda_temp_366 = (first)->count;
#line 1402 "SequencePathModule.cs"
                int csharp2cuda_temp_367;
#line 1402 "SequencePathModule.cs"
                if (((csharp2cuda_temp_366) == (0)))
                {
#line 1402 "SequencePathModule.cs"
                    csharp2cuda_temp_367 = 0;
                }
                else
                {
#line 1402 "SequencePathModule.cs"
                    int csharp2cuda_temp_368 = (first)->count;
#line 1402 "SequencePathModule.cs"
                    csharp2cuda_temp_367 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_368), 1);
                }
#line 1402 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_367;
#line 1403 "SequencePathModule.cs"
#line 1403 "SequencePathModule.cs"
                bool csharp2cuda_temp_369 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_369)))
                {
#line 1404 "SequencePathModule.cs"
                    break;
                }
#line 1405 "SequencePathModule.cs"
#line 1405 "SequencePathModule.cs"
                int csharp2cuda_temp_370 = (first)->count;
                if (((csharp2cuda_temp_370) <= (0)))
#line 1406 "SequencePathModule.cs"
                {
#line 1407 "SequencePathModule.cs"
#line 1407 "SequencePathModule.cs"
                    int* csharp2cuda_temp_371 = &((output)->valid);
                    (*(csharp2cuda_temp_371) = 0);
                }
                else
#line 1410 "SequencePathModule.cs"
                {
#line 1411 "SequencePathModule.cs"
#line 1411 "SequencePathModule.cs"
                    float* csharp2cuda_temp_372 = &((result)[0]);
#line 1411 "SequencePathModule.cs"
                    float csharp2cuda_temp_373 = (a)[0];
                    (*(csharp2cuda_temp_372) = csharp2cuda_temp_373);
#line 1412 "SequencePathModule.cs"
#line 1412 "SequencePathModule.cs"
                    float* csharp2cuda_temp_374 = &((result)[1]);
#line 1412 "SequencePathModule.cs"
                    float csharp2cuda_temp_375 = (a)[0];
                    (*(csharp2cuda_temp_374) = csharp2cuda_temp_375);
#line 1413 "SequencePathModule.cs"
                    int row = 0;
#line 1414 "SequencePathModule.cs"
                    {
#line 1414 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1414 "SequencePathModule.cs"
                            int csharp2cuda_temp_377 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_377))))
                                break;
#line 1415 "SequencePathModule.cs"
                            {
#line 1416 "SequencePathModule.cs"
#line 1416 "SequencePathModule.cs"
                                int* csharp2cuda_temp_378 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_378));
#line 1417 "SequencePathModule.cs"
#line 1417 "SequencePathModule.cs"
                                float* csharp2cuda_temp_379 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1417 "SequencePathModule.cs"
                                float csharp2cuda_temp_380 = (a)[index];
                                (*(csharp2cuda_temp_379) = csharp2cuda_temp_380);
#line 1418 "SequencePathModule.cs"
#line 1418 "SequencePathModule.cs"
                                float* csharp2cuda_temp_381 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1418 "SequencePathModule.cs"
                                float csharp2cuda_temp_382 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_381) = csharp2cuda_temp_382);
#line 1419 "SequencePathModule.cs"
#line 1419 "SequencePathModule.cs"
                                int* csharp2cuda_temp_383 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_383));
#line 1420 "SequencePathModule.cs"
#line 1420 "SequencePathModule.cs"
                                float* csharp2cuda_temp_384 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1420 "SequencePathModule.cs"
                                float csharp2cuda_temp_385 = (a)[index];
                                (*(csharp2cuda_temp_384) = csharp2cuda_temp_385);
#line 1421 "SequencePathModule.cs"
#line 1421 "SequencePathModule.cs"
                                float* csharp2cuda_temp_386 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1421 "SequencePathModule.cs"
                                float csharp2cuda_temp_387 = (a)[index];
                                (*(csharp2cuda_temp_386) = csharp2cuda_temp_387);
                            }
#line 1414 "SequencePathModule.cs"
                            int* csharp2cuda_temp_376 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_376));
                        }
                    }
                }
            }
#line 1425 "SequencePathModule.cs"
            break;
#line 1426 "SequencePathModule.cs"
        case 18:
#line 1427 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1428 "SequencePathModule.cs"
#line 1428 "SequencePathModule.cs"
                float* csharp2cuda_temp_388 = &((output)->scalar_value);
#line 1428 "SequencePathModule.cs"
                int csharp2cuda_temp_389 = (first)->count;
#line 1428 "SequencePathModule.cs"
                float csharp2cuda_temp_390 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_389);
                (*(csharp2cuda_temp_388) = csharp2cuda_temp_390);
            }
#line 1429 "SequencePathModule.cs"
            break;
#line 1430 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1432 "SequencePathModule.cs"
#line 1432 "SequencePathModule.cs"
            bool csharp2cuda_temp_391;
#line 1432 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1433 "SequencePathModule.cs"
                int csharp2cuda_temp_392 = (first)->count;
#line 1433 "SequencePathModule.cs"
                float* csharp2cuda_temp_393 = &((output)->scalar_value);
#line 1433 "SequencePathModule.cs"
                bool csharp2cuda_temp_394 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_392, ((opcode) == (20)), csharp2cuda_temp_393);
#line 1432 "SequencePathModule.cs"
                csharp2cuda_temp_391 = (!(csharp2cuda_temp_394));
            }
            else
            {
#line 1432 "SequencePathModule.cs"
                csharp2cuda_temp_391 = false;
            }
            if (csharp2cuda_temp_391)
            {
#line 1434 "SequencePathModule.cs"
#line 1434 "SequencePathModule.cs"
                int* csharp2cuda_temp_395 = &((output)->valid);
                (*(csharp2cuda_temp_395) = 0);
            }
#line 1435 "SequencePathModule.cs"
            break;
#line 1436 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1439 "SequencePathModule.cs"
#line 1439 "SequencePathModule.cs"
            bool csharp2cuda_temp_396;
#line 1439 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1442 "SequencePathModule.cs"
                int csharp2cuda_temp_397 = (first)->count;
#line 1443 "SequencePathModule.cs"
                float csharp2cuda_temp_398;
#line 1443 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 1443 "SequencePathModule.cs"
                    csharp2cuda_temp_398 = 2.0f;
                }
                else
                {
#line 1443 "SequencePathModule.cs"
                    float csharp2cuda_temp_399;
#line 1443 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 1443 "SequencePathModule.cs"
                        csharp2cuda_temp_399 = 1.0f;
                    }
                    else
                    {
#line 1443 "SequencePathModule.cs"
                        csharp2cuda_temp_399 = (second)->scalar_value;
                    }
#line 1443 "SequencePathModule.cs"
                    csharp2cuda_temp_398 = csharp2cuda_temp_399;
                }
#line 1445 "SequencePathModule.cs"
                float* csharp2cuda_temp_400 = &((output)->scalar_value);
#line 1440 "SequencePathModule.cs"
                bool csharp2cuda_temp_401 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_397, csharp2cuda_temp_398, ((opcode) == (29)), csharp2cuda_temp_400);
#line 1439 "SequencePathModule.cs"
                csharp2cuda_temp_396 = (!(csharp2cuda_temp_401));
            }
            else
            {
#line 1439 "SequencePathModule.cs"
                csharp2cuda_temp_396 = false;
            }
            if (csharp2cuda_temp_396)
            {
#line 1446 "SequencePathModule.cs"
#line 1446 "SequencePathModule.cs"
                int* csharp2cuda_temp_402 = &((output)->valid);
                (*(csharp2cuda_temp_402) = 0);
            }
#line 1447 "SequencePathModule.cs"
            break;
#line 1448 "SequencePathModule.cs"
        case 23:
#line 1449 "SequencePathModule.cs"
#line 1449 "SequencePathModule.cs"
            bool csharp2cuda_temp_403;
#line 1449 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1452 "SequencePathModule.cs"
                int csharp2cuda_temp_404 = (first)->count;
#line 1453 "SequencePathModule.cs"
                float csharp2cuda_temp_405 = (second)->scalar_value;
#line 1454 "SequencePathModule.cs"
                float* csharp2cuda_temp_406 = &((output)->scalar_value);
#line 1450 "SequencePathModule.cs"
                bool csharp2cuda_temp_407 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_404, csharp2cuda_temp_405, csharp2cuda_temp_406);
#line 1449 "SequencePathModule.cs"
                csharp2cuda_temp_403 = (!(csharp2cuda_temp_407));
            }
            else
            {
#line 1449 "SequencePathModule.cs"
                csharp2cuda_temp_403 = false;
            }
            if (csharp2cuda_temp_403)
            {
#line 1455 "SequencePathModule.cs"
#line 1455 "SequencePathModule.cs"
                int* csharp2cuda_temp_408 = &((output)->valid);
                (*(csharp2cuda_temp_408) = 0);
            }
#line 1456 "SequencePathModule.cs"
            break;
#line 1457 "SequencePathModule.cs"
        case 24:
#line 1458 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1459 "SequencePathModule.cs"
            {
#line 1460 "SequencePathModule.cs"
#line 1460 "SequencePathModule.cs"
                int csharp2cuda_temp_409 = (first)->count;
#line 1460 "SequencePathModule.cs"
                bool csharp2cuda_temp_410 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_409);
                if ((!(csharp2cuda_temp_410)))
                {
#line 1461 "SequencePathModule.cs"
                    break;
                }
#line 1462 "SequencePathModule.cs"
#line 1462 "SequencePathModule.cs"
                int csharp2cuda_temp_411 = (first)->count;
                if (((csharp2cuda_temp_411) <= (0)))
#line 1463 "SequencePathModule.cs"
                {
#line 1464 "SequencePathModule.cs"
#line 1464 "SequencePathModule.cs"
                    int* csharp2cuda_temp_412 = &((output)->valid);
                    (*(csharp2cuda_temp_412) = 0);
                }
                else
#line 1467 "SequencePathModule.cs"
                {
#line 1468 "SequencePathModule.cs"
                    float cumulative = 0.0f;
#line 1469 "SequencePathModule.cs"
                    float minimum = 0.0f;
#line 1470 "SequencePathModule.cs"
                    {
#line 1470 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1470 "SequencePathModule.cs"
                            int csharp2cuda_temp_414 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_414))))
                                break;
#line 1471 "SequencePathModule.cs"
                            {
#line 1472 "SequencePathModule.cs"
#line 1472 "SequencePathModule.cs"
                                float* csharp2cuda_temp_415 = &(cumulative);
#line 1472 "SequencePathModule.cs"
                                float csharp2cuda_temp_416 = *(csharp2cuda_temp_415);
#line 1472 "SequencePathModule.cs"
                                float csharp2cuda_temp_417 = (a)[index];
                                (*(csharp2cuda_temp_415) = __fadd_rn(csharp2cuda_temp_416, csharp2cuda_temp_417));
#line 1473 "SequencePathModule.cs"
#line 1473 "SequencePathModule.cs"
                                float* csharp2cuda_temp_418 = &(minimum);
#line 1473 "SequencePathModule.cs"
                                float csharp2cuda_temp_419;
#line 1473 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1473 "SequencePathModule.cs"
                                    csharp2cuda_temp_419 = minimum;
                                }
                                else
                                {
#line 1473 "SequencePathModule.cs"
                                    csharp2cuda_temp_419 = cumulative;
                                }
                                (*(csharp2cuda_temp_418) = csharp2cuda_temp_419);
#line 1474 "SequencePathModule.cs"
#line 1474 "SequencePathModule.cs"
                                float* csharp2cuda_temp_420 = &((result)[index]);
                                (*(csharp2cuda_temp_420) = __fsub_rn(cumulative, minimum));
#line 1475 "SequencePathModule.cs"
#line 1475 "SequencePathModule.cs"
                                float csharp2cuda_temp_421 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_421))))
                                {
#line 1476 "SequencePathModule.cs"
#line 1476 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_422 = &((output)->valid);
                                    (*(csharp2cuda_temp_422) = 0);
                                }
                            }
#line 1470 "SequencePathModule.cs"
                            int* csharp2cuda_temp_413 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_413));
                        }
                    }
                }
            }
#line 1480 "SequencePathModule.cs"
            break;
#line 1481 "SequencePathModule.cs"
        case 25:
#line 1482 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1483 "SequencePathModule.cs"
            {
#line 1484 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_423 = (output)->data_pointer;
#line 1484 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_423));
#line 1485 "SequencePathModule.cs"
#line 1485 "SequencePathModule.cs"
                int csharp2cuda_temp_424 = (first)->count;
                if (((csharp2cuda_temp_424) == (0)))
#line 1486 "SequencePathModule.cs"
                {
#line 1487 "SequencePathModule.cs"
#line 1487 "SequencePathModule.cs"
                    int* csharp2cuda_temp_425 = &((output)->count);
                    (*(csharp2cuda_temp_425) = 0);
#line 1488 "SequencePathModule.cs"
#line 1488 "SequencePathModule.cs"
                    int* csharp2cuda_temp_426 = &((output)->rows);
                    (*(csharp2cuda_temp_426) = 0);
                }
                else
#line 1491 "SequencePathModule.cs"
                {
#line 1492 "SequencePathModule.cs"
                    int start = 0;
#line 1493 "SequencePathModule.cs"
                    int count = 0;
#line 1494 "SequencePathModule.cs"
                    {
#line 1494 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1494 "SequencePathModule.cs"
                            int csharp2cuda_temp_428 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_428))))
                                break;
#line 1495 "SequencePathModule.cs"
                            {
#line 1496 "SequencePathModule.cs"
#line 1496 "SequencePathModule.cs"
                                int csharp2cuda_temp_429 = (first)->count;
#line 1496 "SequencePathModule.cs"
                                bool csharp2cuda_temp_430;
#line 1496 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_429)))
                                {
#line 1496 "SequencePathModule.cs"
                                    float csharp2cuda_temp_431 = (a)[index];
#line 1496 "SequencePathModule.cs"
                                    float csharp2cuda_temp_432 = (a)[start];
#line 1496 "SequencePathModule.cs"
                                    csharp2cuda_temp_430 = ((csharp2cuda_temp_431) == (csharp2cuda_temp_432));
                                }
                                else
                                {
#line 1496 "SequencePathModule.cs"
                                    csharp2cuda_temp_430 = false;
                                }
                                if (csharp2cuda_temp_430)
                                {
#line 1497 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_34;
                                }
#line 1498 "SequencePathModule.cs"
#line 1498 "SequencePathModule.cs"
                                bool csharp2cuda_temp_433 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_433)))
#line 1499 "SequencePathModule.cs"
                                {
#line 1500 "SequencePathModule.cs"
#line 1500 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_434 = &((output)->count);
#line 1500 "SequencePathModule.cs"
                                    int csharp2cuda_temp_435 = (output)->capacity;
#line 1500 "SequencePathModule.cs"
                                    int csharp2cuda_temp_436;
#line 1500 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_435) == (2147483647)))
                                    {
#line 1500 "SequencePathModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1502 "SequencePathModule.cs"
                                        int csharp2cuda_temp_437 = (output)->capacity;
#line 1500 "SequencePathModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_add(csharp2cuda_temp_437, 1);
                                    }
                                    (*(csharp2cuda_temp_434) = csharp2cuda_temp_436);
#line 1503 "SequencePathModule.cs"
#line 1503 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_438 = &((output)->rows);
#line 1503 "SequencePathModule.cs"
                                    int csharp2cuda_temp_439 = (output)->count;
                                    (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
#line 1504 "SequencePathModule.cs"
#line 1504 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_440 = &((output)->valid);
                                    (*(csharp2cuda_temp_440) = 0);
#line 1505 "SequencePathModule.cs"
                                    break;
                                }
#line 1507 "SequencePathModule.cs"
#line 1507 "SequencePathModule.cs"
                                int* csharp2cuda_temp_441 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_441) = start);
#line 1508 "SequencePathModule.cs"
#line 1508 "SequencePathModule.cs"
                                int* csharp2cuda_temp_442 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_442) = csharp2cuda_i32_sub(index, start));
#line 1509 "SequencePathModule.cs"
#line 1509 "SequencePathModule.cs"
                                float* csharp2cuda_temp_443 = &(((runs)[count]).value);
#line 1509 "SequencePathModule.cs"
                                float csharp2cuda_temp_444 = (a)[start];
                                (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
#line 1510 "SequencePathModule.cs"
#line 1510 "SequencePathModule.cs"
                                int* csharp2cuda_temp_445 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_445));
#line 1511 "SequencePathModule.cs"
#line 1511 "SequencePathModule.cs"
                                int* csharp2cuda_temp_446 = &(start);
                                (*(csharp2cuda_temp_446) = index);
                            }
                            csharp2cuda_for_continue_34:
#line 1494 "SequencePathModule.cs"
                            int* csharp2cuda_temp_427 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_427));
                        }
                    }
#line 1513 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1514 "SequencePathModule.cs"
                    {
#line 1515 "SequencePathModule.cs"
#line 1515 "SequencePathModule.cs"
                        int* csharp2cuda_temp_447 = &((output)->count);
                        (*(csharp2cuda_temp_447) = count);
#line 1516 "SequencePathModule.cs"
#line 1516 "SequencePathModule.cs"
                        int* csharp2cuda_temp_448 = &((output)->rows);
                        (*(csharp2cuda_temp_448) = count);
                    }
                }
            }
#line 1520 "SequencePathModule.cs"
            break;
#line 1521 "SequencePathModule.cs"
        case 26:
#line 1522 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1523 "SequencePathModule.cs"
            {
#line 1524 "SequencePathModule.cs"
#line 1524 "SequencePathModule.cs"
                int csharp2cuda_temp_449 = (first)->columns;
#line 1524 "SequencePathModule.cs"
                bool csharp2cuda_temp_450 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_449);
                if ((!(csharp2cuda_temp_450)))
                {
#line 1525 "SequencePathModule.cs"
                    break;
                }
#line 1526 "SequencePathModule.cs"
#line 1526 "SequencePathModule.cs"
                int csharp2cuda_temp_451 = (first)->rows;
                if (((csharp2cuda_temp_451) <= (0)))
#line 1527 "SequencePathModule.cs"
                {
#line 1528 "SequencePathModule.cs"
#line 1528 "SequencePathModule.cs"
                    int* csharp2cuda_temp_452 = &((output)->valid);
                    (*(csharp2cuda_temp_452) = 0);
                }
                else
#line 1531 "SequencePathModule.cs"
                {
#line 1532 "SequencePathModule.cs"
                    {
#line 1532 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1532 "SequencePathModule.cs"
                            int csharp2cuda_temp_454 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_454))))
                                break;
#line 1533 "SequencePathModule.cs"
                            {
#line 1534 "SequencePathModule.cs"
#line 1534 "SequencePathModule.cs"
                                float* csharp2cuda_temp_455 = &((result)[column]);
#line 1534 "SequencePathModule.cs"
                                int csharp2cuda_temp_456 = (first)->rows;
#line 1534 "SequencePathModule.cs"
                                int csharp2cuda_temp_457 = (first)->columns;
#line 1534 "SequencePathModule.cs"
                                float csharp2cuda_temp_458 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_456, 1), csharp2cuda_temp_457), column)];
#line 1534 "SequencePathModule.cs"
                                float csharp2cuda_temp_459 = (a)[column];
                                (*(csharp2cuda_temp_455) = __fsub_rn(csharp2cuda_temp_458, csharp2cuda_temp_459));
#line 1535 "SequencePathModule.cs"
#line 1535 "SequencePathModule.cs"
                                float csharp2cuda_temp_460 = (result)[column];
                                if ((!(isfinite(csharp2cuda_temp_460))))
                                {
#line 1535 "SequencePathModule.cs"
#line 1535 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_461 = &((output)->valid);
                                    (*(csharp2cuda_temp_461) = 0);
                                }
                            }
#line 1532 "SequencePathModule.cs"
                            int* csharp2cuda_temp_453 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_453));
                        }
                    }
                }
            }
#line 1539 "SequencePathModule.cs"
            break;
#line 1540 "SequencePathModule.cs"
        case 27:
#line 1541 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1542 "SequencePathModule.cs"
            {
#line 1543 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1545 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1546 "SequencePathModule.cs"
                long long csharp2cuda_temp_462;
#line 1546 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1546 "SequencePathModule.cs"
                    csharp2cuda_temp_462 = csharp2cuda_i64_neg(1LL);
                }
                else
                {
#line 1546 "SequencePathModule.cs"
                    csharp2cuda_temp_462 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1546 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_462;
#line 1547 "SequencePathModule.cs"
                int csharp2cuda_temp_463;
#line 1547 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1547 "SequencePathModule.cs"
                    csharp2cuda_temp_463 = csharp2cuda_i32_neg(1);
                }
                else
                {
#line 1547 "SequencePathModule.cs"
                    csharp2cuda_temp_463 = csharp2cuda_i32_from_bits(cells);
                }
#line 1547 "SequencePathModule.cs"
                int count = csharp2cuda_temp_463;
#line 1548 "SequencePathModule.cs"
#line 1548 "SequencePathModule.cs"
                bool csharp2cuda_temp_464 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_464)))
                {
#line 1549 "SequencePathModule.cs"
                    break;
                }
#line 1550 "SequencePathModule.cs"
#line 1550 "SequencePathModule.cs"
                int csharp2cuda_temp_465 = (first)->rows;
#line 1550 "SequencePathModule.cs"
                bool csharp2cuda_temp_466;
#line 1550 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_465) < (1))))
                {
#line 1550 "SequencePathModule.cs"
                    csharp2cuda_temp_466 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1550 "SequencePathModule.cs"
                    csharp2cuda_temp_466 = true;
                }
                if (csharp2cuda_temp_466)
#line 1551 "SequencePathModule.cs"
                {
#line 1552 "SequencePathModule.cs"
#line 1552 "SequencePathModule.cs"
                    int* csharp2cuda_temp_467 = &((output)->valid);
                    (*(csharp2cuda_temp_467) = 0);
                }
                else
#line 1555 "SequencePathModule.cs"
                {
#line 1556 "SequencePathModule.cs"
                    float* level_one = scratch;
#line 1557 "SequencePathModule.cs"
                    float* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1558 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1559 "SequencePathModule.cs"
                    {
#line 1559 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1560 "SequencePathModule.cs"
#line 1560 "SequencePathModule.cs"
                            float* csharp2cuda_temp_469 = &((level_one)[index]);
                            (*(csharp2cuda_temp_469) = 0.0f);
#line 1559 "SequencePathModule.cs"
                            int* csharp2cuda_temp_468 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_468));
                        }
                    }
#line 1561 "SequencePathModule.cs"
                    {
#line 1561 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1562 "SequencePathModule.cs"
#line 1562 "SequencePathModule.cs"
                            float* csharp2cuda_temp_471 = &((level_two)[index]);
                            (*(csharp2cuda_temp_471) = 0.0f);
#line 1561 "SequencePathModule.cs"
                            int* csharp2cuda_temp_470 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_470));
                        }
                    }
#line 1563 "SequencePathModule.cs"
                    {
#line 1563 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1564 "SequencePathModule.cs"
#line 1564 "SequencePathModule.cs"
                            float* csharp2cuda_temp_473 = &((result)[index]);
                            (*(csharp2cuda_temp_473) = 0.0f);
#line 1563 "SequencePathModule.cs"
                            int* csharp2cuda_temp_472 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_472));
                        }
                    }
#line 1565 "SequencePathModule.cs"
                    {
#line 1565 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1565 "SequencePathModule.cs"
                            int csharp2cuda_temp_475 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_475))))
                                break;
#line 1566 "SequencePathModule.cs"
                            {
#line 1567 "SequencePathModule.cs"
                                {
#line 1567 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1568 "SequencePathModule.cs"
#line 1568 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_477 = &((increment)[index]);
#line 1568 "SequencePathModule.cs"
                                        float csharp2cuda_temp_478 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1568 "SequencePathModule.cs"
                                        float csharp2cuda_temp_479 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_477) = __fsub_rn(csharp2cuda_temp_478, csharp2cuda_temp_479));
#line 1567 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_476 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_476));
                                    }
                                }
#line 1569 "SequencePathModule.cs"
                                {
#line 1569 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1570 "SequencePathModule.cs"
                                        {
#line 1571 "SequencePathModule.cs"
                                            {
#line 1571 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1572 "SequencePathModule.cs"
                                                    {
#line 1573 "SequencePathModule.cs"
                                                        {
#line 1573 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1574 "SequencePathModule.cs"
                                                                {
#line 1575 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1576 "SequencePathModule.cs"
#line 1576 "SequencePathModule.cs"
                                                                    float* csharp2cuda_temp_483 = &((result)[target]);
#line 1576 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_484 = *(csharp2cuda_temp_483);
#line 1577 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_485 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1577 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_486 = (increment)[right];
#line 1578 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_487 = (level_one)[left];
#line 1578 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_488 = (increment)[middle];
#line 1578 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_489 = (increment)[right];
#line 1578 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_490 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_487, csharp2cuda_temp_488), csharp2cuda_temp_489), 2.0f);
#line 1579 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_491 = (increment)[left];
#line 1579 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_492 = (increment)[middle];
#line 1579 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_493 = (increment)[right];
#line 1579 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_494 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_491, csharp2cuda_temp_492), csharp2cuda_temp_493), 6.0f);
                                                                    (*(csharp2cuda_temp_483) = __fadd_rn(csharp2cuda_temp_484, __fadd_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_485, csharp2cuda_temp_486), csharp2cuda_temp_490), csharp2cuda_temp_494)));
                                                                }
#line 1573 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_482 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_482));
                                                            }
                                                        }
#line 1581 "SequencePathModule.cs"
#line 1581 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_495 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1581 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_496 = *(csharp2cuda_temp_495);
#line 1582 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_497 = (level_one)[left];
#line 1582 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_498 = (increment)[middle];
#line 1583 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_499 = (increment)[left];
#line 1583 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_500 = (increment)[middle];
#line 1583 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_501 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_499, csharp2cuda_temp_500), 2.0f);
                                                        (*(csharp2cuda_temp_495) = __fadd_rn(csharp2cuda_temp_496, __fadd_rn(__fmul_rn(csharp2cuda_temp_497, csharp2cuda_temp_498), csharp2cuda_temp_501)));
                                                    }
#line 1571 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_481 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_481));
                                                }
                                            }
#line 1585 "SequencePathModule.cs"
#line 1585 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_502 = &((level_one)[left]);
#line 1585 "SequencePathModule.cs"
                                            float csharp2cuda_temp_503 = *(csharp2cuda_temp_502);
#line 1585 "SequencePathModule.cs"
                                            float csharp2cuda_temp_504 = (increment)[left];
                                            (*(csharp2cuda_temp_502) = __fadd_rn(csharp2cuda_temp_503, csharp2cuda_temp_504));
                                        }
#line 1569 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_480 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_480));
                                    }
                                }
                            }
#line 1565 "SequencePathModule.cs"
                            int* csharp2cuda_temp_474 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_474));
                        }
                    }
#line 1588 "SequencePathModule.cs"
                    {
#line 1588 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1589 "SequencePathModule.cs"
#line 1589 "SequencePathModule.cs"
                            float csharp2cuda_temp_506 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_506))))
                            {
#line 1589 "SequencePathModule.cs"
#line 1589 "SequencePathModule.cs"
                                int* csharp2cuda_temp_507 = &((output)->valid);
                                (*(csharp2cuda_temp_507) = 0);
                            }
#line 1588 "SequencePathModule.cs"
                            int* csharp2cuda_temp_505 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_505));
                        }
                    }
                }
            }
#line 1592 "SequencePathModule.cs"
            break;
#line 1593 "SequencePathModule.cs"
        case 28:
#line 1594 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1595 "SequencePathModule.cs"
            {
#line 1596 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1597 "SequencePathModule.cs"
#line 1597 "SequencePathModule.cs"
                bool csharp2cuda_temp_508 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_508)))
                {
#line 1598 "SequencePathModule.cs"
                    break;
                }
#line 1599 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1600 "SequencePathModule.cs"
                {
#line 1601 "SequencePathModule.cs"
#line 1601 "SequencePathModule.cs"
                    int* csharp2cuda_temp_509 = &((output)->valid);
                    (*(csharp2cuda_temp_509) = 0);
                }
                else
#line 1604 "SequencePathModule.cs"
                {
#line 1605 "SequencePathModule.cs"
                    float* cumulative = scratch;
#line 1606 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1607 "SequencePathModule.cs"
                    {
#line 1607 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1608 "SequencePathModule.cs"
#line 1608 "SequencePathModule.cs"
                            float* csharp2cuda_temp_511 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_511) = 0.0f);
#line 1607 "SequencePathModule.cs"
                            int* csharp2cuda_temp_510 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_510));
                        }
                    }
#line 1609 "SequencePathModule.cs"
                    {
#line 1609 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1610 "SequencePathModule.cs"
#line 1610 "SequencePathModule.cs"
                            float* csharp2cuda_temp_513 = &((result)[index]);
                            (*(csharp2cuda_temp_513) = 0.0f);
#line 1609 "SequencePathModule.cs"
                            int* csharp2cuda_temp_512 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_512));
                        }
                    }
#line 1611 "SequencePathModule.cs"
                    {
#line 1611 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1611 "SequencePathModule.cs"
                            int csharp2cuda_temp_515 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_515))))
                                break;
#line 1612 "SequencePathModule.cs"
                            {
#line 1613 "SequencePathModule.cs"
                                {
#line 1613 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1614 "SequencePathModule.cs"
#line 1614 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_517 = &((increment)[column]);
#line 1614 "SequencePathModule.cs"
                                        float csharp2cuda_temp_518 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1614 "SequencePathModule.cs"
                                        float csharp2cuda_temp_519 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_517) = __fsub_rn(csharp2cuda_temp_518, csharp2cuda_temp_519));
#line 1613 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_516 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_516));
                                    }
                                }
#line 1615 "SequencePathModule.cs"
                                {
#line 1615 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1616 "SequencePathModule.cs"
                                        {
#line 1617 "SequencePathModule.cs"
                                            {
#line 1617 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1618 "SequencePathModule.cs"
                                                    {
#line 1619 "SequencePathModule.cs"
#line 1619 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_522 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1619 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_523 = *(csharp2cuda_temp_522);
#line 1620 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_524 = (cumulative)[left];
#line 1620 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_525 = (increment)[right];
#line 1621 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_526 = (increment)[left];
#line 1621 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_527 = (increment)[right];
                                                        (*(csharp2cuda_temp_522) = __fadd_rn(csharp2cuda_temp_523, __fadd_rn(__fmul_rn(csharp2cuda_temp_524, csharp2cuda_temp_525), __fmul_rn(__fmul_rn(0.5f, csharp2cuda_temp_526), csharp2cuda_temp_527))));
                                                    }
#line 1617 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_521 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_521));
                                                }
                                            }
                                        }
#line 1615 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_520 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_520));
                                    }
                                }
#line 1624 "SequencePathModule.cs"
                                {
#line 1624 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1625 "SequencePathModule.cs"
#line 1625 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_529 = &((cumulative)[column]);
#line 1625 "SequencePathModule.cs"
                                        float csharp2cuda_temp_530 = *(csharp2cuda_temp_529);
#line 1625 "SequencePathModule.cs"
                                        float csharp2cuda_temp_531 = (increment)[column];
                                        (*(csharp2cuda_temp_529) = __fadd_rn(csharp2cuda_temp_530, csharp2cuda_temp_531));
#line 1624 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_528 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_528));
                                    }
                                }
                            }
#line 1611 "SequencePathModule.cs"
                            int* csharp2cuda_temp_514 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_514));
                        }
                    }
#line 1627 "SequencePathModule.cs"
                    {
#line 1627 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1628 "SequencePathModule.cs"
#line 1628 "SequencePathModule.cs"
                            float csharp2cuda_temp_533 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_533))))
                            {
#line 1628 "SequencePathModule.cs"
#line 1628 "SequencePathModule.cs"
                                int* csharp2cuda_temp_534 = &((output)->valid);
                                (*(csharp2cuda_temp_534) = 0);
                            }
#line 1627 "SequencePathModule.cs"
                            int* csharp2cuda_temp_532 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_532));
                        }
                    }
                }
            }
#line 1631 "SequencePathModule.cs"
            break;
#line 1632 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1634 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1635 "SequencePathModule.cs"
#line 1635 "SequencePathModule.cs"
                float* csharp2cuda_temp_535 = &((output)->scalar_value);
#line 1635 "SequencePathModule.cs"
                int csharp2cuda_temp_536 = (first)->count;
#line 1635 "SequencePathModule.cs"
                float csharp2cuda_temp_537 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_536, ((opcode) == (30)));
                (*(csharp2cuda_temp_535) = csharp2cuda_temp_537);
            }
#line 1636 "SequencePathModule.cs"
            break;
#line 1637 "SequencePathModule.cs"
        case 32:
#line 1638 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1639 "SequencePathModule.cs"
            {
#line 1640 "SequencePathModule.cs"
                int state_count = 0;
#line 1641 "SequencePathModule.cs"
#line 1641 "SequencePathModule.cs"
                float csharp2cuda_temp_538 = (second)->scalar_value;
#line 1641 "SequencePathModule.cs"
                int* csharp2cuda_temp_539 = &(state_count);
#line 1641 "SequencePathModule.cs"
                bool csharp2cuda_temp_540 = mathblocks_sequence_positive_integer(csharp2cuda_temp_538, csharp2cuda_temp_539);
#line 1641 "SequencePathModule.cs"
                bool csharp2cuda_temp_541;
#line 1641 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_540))))
                {
#line 1641 "SequencePathModule.cs"
                    csharp2cuda_temp_541 = ((state_count) > (mathblocks_limit_state_count()));
                }
                else
                {
#line 1641 "SequencePathModule.cs"
                    csharp2cuda_temp_541 = true;
                }
                if (csharp2cuda_temp_541)
#line 1642 "SequencePathModule.cs"
                {
#line 1643 "SequencePathModule.cs"
#line 1643 "SequencePathModule.cs"
                    int* csharp2cuda_temp_542 = &((output)->valid);
                    (*(csharp2cuda_temp_542) = 0);
                }
                else
#line 1646 "SequencePathModule.cs"
                {
#line 1647 "SequencePathModule.cs"
#line 1647 "SequencePathModule.cs"
                    bool csharp2cuda_temp_543 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_543)))
                    {
#line 1648 "SequencePathModule.cs"
                        break;
                    }
#line 1649 "SequencePathModule.cs"
                    {
#line 1649 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1649 "SequencePathModule.cs"
                            bool csharp2cuda_temp_545 = (output)->valid;
#line 1649 "SequencePathModule.cs"
                            bool csharp2cuda_temp_546;
#line 1649 "SequencePathModule.cs"
                            if (csharp2cuda_temp_545)
                            {
#line 1649 "SequencePathModule.cs"
                                int csharp2cuda_temp_547 = (output)->count;
#line 1649 "SequencePathModule.cs"
                                csharp2cuda_temp_546 = ((index) < (csharp2cuda_temp_547));
                            }
                            else
                            {
#line 1649 "SequencePathModule.cs"
                                csharp2cuda_temp_546 = false;
                            }
                            if (!(csharp2cuda_temp_546))
                                break;
#line 1650 "SequencePathModule.cs"
#line 1650 "SequencePathModule.cs"
                            float* csharp2cuda_temp_548 = &((result)[index]);
                            (*(csharp2cuda_temp_548) = 0.0f);
#line 1649 "SequencePathModule.cs"
                            int* csharp2cuda_temp_544 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_544));
                        }
                    }
#line 1651 "SequencePathModule.cs"
                    {
#line 1651 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1651 "SequencePathModule.cs"
                            bool csharp2cuda_temp_550 = (output)->valid;
#line 1651 "SequencePathModule.cs"
                            bool csharp2cuda_temp_551;
#line 1651 "SequencePathModule.cs"
                            if (csharp2cuda_temp_550)
                            {
#line 1651 "SequencePathModule.cs"
                                int csharp2cuda_temp_552 = (first)->count;
#line 1651 "SequencePathModule.cs"
                                csharp2cuda_temp_551 = ((index) < (csharp2cuda_temp_552));
                            }
                            else
                            {
#line 1651 "SequencePathModule.cs"
                                csharp2cuda_temp_551 = false;
                            }
                            if (!(csharp2cuda_temp_551))
                                break;
#line 1652 "SequencePathModule.cs"
                            {
#line 1653 "SequencePathModule.cs"
                                int state = 0;
#line 1654 "SequencePathModule.cs"
#line 1654 "SequencePathModule.cs"
                                float csharp2cuda_temp_553 = (a)[index];
#line 1654 "SequencePathModule.cs"
                                int* csharp2cuda_temp_554 = &(state);
#line 1654 "SequencePathModule.cs"
                                bool csharp2cuda_temp_555 = mathblocks_nonnegative_integer(csharp2cuda_temp_553, csharp2cuda_temp_554);
#line 1654 "SequencePathModule.cs"
                                bool csharp2cuda_temp_556;
#line 1654 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_555))))
                                {
#line 1654 "SequencePathModule.cs"
                                    csharp2cuda_temp_556 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1654 "SequencePathModule.cs"
                                    csharp2cuda_temp_556 = true;
                                }
                                if (csharp2cuda_temp_556)
                                {
#line 1655 "SequencePathModule.cs"
#line 1655 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_557 = &((output)->valid);
                                    (*(csharp2cuda_temp_557) = 0);
                                }
                            }
#line 1651 "SequencePathModule.cs"
                            int* csharp2cuda_temp_549 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_549));
                        }
                    }
#line 1657 "SequencePathModule.cs"
                    {
#line 1657 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1657 "SequencePathModule.cs"
                            bool csharp2cuda_temp_559 = (output)->valid;
#line 1657 "SequencePathModule.cs"
                            bool csharp2cuda_temp_560;
#line 1657 "SequencePathModule.cs"
                            if (csharp2cuda_temp_559)
                            {
#line 1657 "SequencePathModule.cs"
                                int csharp2cuda_temp_561 = (first)->count;
#line 1657 "SequencePathModule.cs"
                                csharp2cuda_temp_560 = ((index) < (csharp2cuda_temp_561));
                            }
                            else
                            {
#line 1657 "SequencePathModule.cs"
                                csharp2cuda_temp_560 = false;
                            }
                            if (!(csharp2cuda_temp_560))
                                break;
#line 1658 "SequencePathModule.cs"
#line 1658 "SequencePathModule.cs"
                            float csharp2cuda_temp_562 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1658 "SequencePathModule.cs"
                            float csharp2cuda_temp_563 = (a)[index];
#line 1658 "SequencePathModule.cs"
                            float* csharp2cuda_temp_564 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_562), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_563))]);
#line 1658 "SequencePathModule.cs"
                            float csharp2cuda_temp_565 = *(csharp2cuda_temp_564);
                            (*(csharp2cuda_temp_564) = __fadd_rn(csharp2cuda_temp_565, 1.0f));
#line 1657 "SequencePathModule.cs"
                            int* csharp2cuda_temp_558 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_558));
                        }
                    }
                }
            }
#line 1661 "SequencePathModule.cs"
            break;
#line 1668 "SequencePathModule.cs"
        case 33:
        case 34:
        case 35:
        case 36:
#line 1672 "SequencePathModule.cs"
            {
#line 1673 "SequencePathModule.cs"
                bool shift_forward = ((opcode) < (35));
#line 1674 "SequencePathModule.cs"
                int csharp2cuda_temp_566 = csharp2cuda_i32_rem(opcode, 2);
#line 1674 "SequencePathModule.cs"
                bool shift_sibling = ((csharp2cuda_temp_566) == (0));
#line 1675 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_567;
#line 1675 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1675 "SequencePathModule.cs"
                    csharp2cuda_temp_567 = (inputs)[3];
                }
                else
                {
#line 1675 "SequencePathModule.cs"
                    csharp2cuda_temp_567 = ((MathBlockSlot*)(nullptr));
                }
#line 1675 "SequencePathModule.cs"
                const MathBlockSlot* shift_offset_input = csharp2cuda_temp_567;
#line 1676 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_568;
#line 1676 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1676 "SequencePathModule.cs"
                    csharp2cuda_temp_568 = (inputs)[4];
                }
                else
                {
#line 1676 "SequencePathModule.cs"
                    csharp2cuda_temp_568 = ((MathBlockSlot*)(nullptr));
                }
#line 1676 "SequencePathModule.cs"
                const MathBlockSlot* shift_fill_input = csharp2cuda_temp_568;
#line 1677 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_569 = (second)->data_pointer;
#line 1677 "SequencePathModule.cs"
                const int* shift_flags = ((int*)(csharp2cuda_temp_569));
#line 1678 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_570 = (third)->data_pointer;
#line 1678 "SequencePathModule.cs"
                const float* shift_counts = ((float*)(csharp2cuda_temp_570));
#line 1679 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_571 = (output)->data_pointer;
#line 1679 "SequencePathModule.cs"
                int* shift_boolean = ((int*)(csharp2cuda_temp_571));
#line 1680 "SequencePathModule.cs"
                int shift_rows = (first)->count;
#line 1681 "SequencePathModule.cs"
#line 1681 "SequencePathModule.cs"
                bool csharp2cuda_temp_572 = mathblocks_sequence_set_vector_shape(output, shift_rows);
                if ((!(csharp2cuda_temp_572)))
                {
#line 1682 "SequencePathModule.cs"
                    break;
                }
#line 1683 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1684 "SequencePathModule.cs"
                {
#line 1685 "SequencePathModule.cs"
                    float csharp2cuda_temp_573;
#line 1685 "SequencePathModule.cs"
                    if (((((void*)(shift_offset_input))) == (((void*)(nullptr)))))
                    {
#line 1685 "SequencePathModule.cs"
                        csharp2cuda_temp_573 = 0.0f;
                    }
                    else
                    {
#line 1685 "SequencePathModule.cs"
                        csharp2cuda_temp_573 = (shift_offset_input)->scalar_value;
                    }
#line 1685 "SequencePathModule.cs"
                    float shift_offset_value = csharp2cuda_temp_573;
#line 1686 "SequencePathModule.cs"
#line 1686 "SequencePathModule.cs"
                    int csharp2cuda_temp_574;
#line 1686 "SequencePathModule.cs"
                    if (shift_sibling)
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_574 = 4;
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_574 = 5;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_575;
#line 1686 "SequencePathModule.cs"
                    if (!(((input_count) != (csharp2cuda_temp_574))))
                    {
#line 1686 "SequencePathModule.cs"
                        bool csharp2cuda_temp_576 = (shift_offset_input)->valid;
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_575 = (!(csharp2cuda_temp_576));
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_575 = true;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_577;
#line 1686 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_575))
                    {
#line 1686 "SequencePathModule.cs"
                        bool csharp2cuda_temp_578;
#line 1686 "SequencePathModule.cs"
                        if ((!(shift_sibling)))
                        {
#line 1686 "SequencePathModule.cs"
                            bool csharp2cuda_temp_579 = (shift_fill_input)->valid;
#line 1686 "SequencePathModule.cs"
                            csharp2cuda_temp_578 = (!(csharp2cuda_temp_579));
                        }
                        else
                        {
#line 1686 "SequencePathModule.cs"
                            csharp2cuda_temp_578 = false;
                        }
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_577 = csharp2cuda_temp_578;
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_577 = true;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_580;
#line 1686 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_577))
                    {
#line 1687 "SequencePathModule.cs"
                        int csharp2cuda_temp_581 = (second)->count;
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_580 = ((csharp2cuda_temp_581) != (shift_rows));
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_580 = true;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_582;
#line 1686 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_580))
                    {
#line 1687 "SequencePathModule.cs"
                        int csharp2cuda_temp_583 = (third)->count;
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_582 = ((csharp2cuda_temp_583) != (shift_rows));
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_582 = true;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_584;
#line 1686 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_582))
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_584 = (!(((shift_offset_value) >= (1.0f))));
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_584 = true;
                    }
#line 1686 "SequencePathModule.cs"
                    bool csharp2cuda_temp_585;
#line 1686 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_584))
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_585 = ((shift_offset_value) != (truncf(shift_offset_value)));
                    }
                    else
                    {
#line 1686 "SequencePathModule.cs"
                        csharp2cuda_temp_585 = true;
                    }
                    if (csharp2cuda_temp_585)
                    {
#line 1689 "SequencePathModule.cs"
#line 1689 "SequencePathModule.cs"
                        int* csharp2cuda_temp_586 = &((output)->valid);
                        (*(csharp2cuda_temp_586) = 0);
                    }
#line 1690 "SequencePathModule.cs"
#line 1690 "SequencePathModule.cs"
                    float* csharp2cuda_temp_587 = &((output)->scalar_value);
#line 1690 "SequencePathModule.cs"
                    float csharp2cuda_temp_588;
#line 1690 "SequencePathModule.cs"
                    if (((shift_offset_value) < (((float)(shift_rows)))))
                    {
#line 1690 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = shift_offset_value;
                    }
                    else
                    {
#line 1690 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = ((float)(shift_rows));
                    }
                    (*(csharp2cuda_temp_587) = csharp2cuda_temp_588);
                }
#line 1692 "SequencePathModule.cs"
                __syncthreads();
#line 1693 "SequencePathModule.cs"
                {
#line 1693 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1693 "SequencePathModule.cs"
                        bool csharp2cuda_temp_591 = (output)->valid;
#line 1693 "SequencePathModule.cs"
                        bool csharp2cuda_temp_592;
#line 1693 "SequencePathModule.cs"
                        if (csharp2cuda_temp_591)
                        {
#line 1693 "SequencePathModule.cs"
                            csharp2cuda_temp_592 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1693 "SequencePathModule.cs"
                            csharp2cuda_temp_592 = false;
                        }
                        if (!(csharp2cuda_temp_592))
                            break;
#line 1694 "SequencePathModule.cs"
                        {
#line 1695 "SequencePathModule.cs"
                            float shift_count_value = (shift_counts)[shift_index];
#line 1696 "SequencePathModule.cs"
#line 1696 "SequencePathModule.cs"
                            bool csharp2cuda_temp_593;
#line 1696 "SequencePathModule.cs"
                            if (!((!(((shift_count_value) >= (0.0f))))))
                            {
#line 1696 "SequencePathModule.cs"
                                csharp2cuda_temp_593 = ((shift_count_value) != (truncf(shift_count_value)));
                            }
                            else
                            {
#line 1696 "SequencePathModule.cs"
                                csharp2cuda_temp_593 = true;
                            }
#line 1696 "SequencePathModule.cs"
                            bool csharp2cuda_temp_594;
#line 1696 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_593))
                            {
#line 1696 "SequencePathModule.cs"
                                csharp2cuda_temp_594 = (!(isfinite(shift_count_value)));
                            }
                            else
                            {
#line 1696 "SequencePathModule.cs"
                                csharp2cuda_temp_594 = true;
                            }
                            if (csharp2cuda_temp_594)
                            {
#line 1697 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 1693 "SequencePathModule.cs"
                        int* csharp2cuda_temp_589 = &(shift_index);
#line 1693 "SequencePathModule.cs"
                        int csharp2cuda_temp_590 = *(csharp2cuda_temp_589);
                        (*(csharp2cuda_temp_589) = csharp2cuda_i32_add(csharp2cuda_temp_590, blockDim.x));
                    }
                }
#line 1699 "SequencePathModule.cs"
                __syncthreads();
#line 1700 "SequencePathModule.cs"
                float csharp2cuda_temp_595 = (output)->scalar_value;
#line 1700 "SequencePathModule.cs"
                int shift_offset = csharp2cuda_f64_to_i32(csharp2cuda_temp_595);
#line 1701 "SequencePathModule.cs"
                float shift_fill = 0.0f;
#line 1702 "SequencePathModule.cs"
#line 1702 "SequencePathModule.cs"
                bool csharp2cuda_temp_596 = (output)->valid;
#line 1702 "SequencePathModule.cs"
                bool csharp2cuda_temp_597;
#line 1702 "SequencePathModule.cs"
                if (csharp2cuda_temp_596)
                {
#line 1702 "SequencePathModule.cs"
                    csharp2cuda_temp_597 = (!(shift_sibling));
                }
                else
                {
#line 1702 "SequencePathModule.cs"
                    csharp2cuda_temp_597 = false;
                }
                if (csharp2cuda_temp_597)
                {
#line 1703 "SequencePathModule.cs"
#line 1703 "SequencePathModule.cs"
                    float* csharp2cuda_temp_598 = &(shift_fill);
#line 1703 "SequencePathModule.cs"
                    float csharp2cuda_temp_599 = (shift_fill_input)->scalar_value;
                    (*(csharp2cuda_temp_598) = csharp2cuda_temp_599);
                }
#line 1704 "SequencePathModule.cs"
                {
#line 1704 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1704 "SequencePathModule.cs"
                        bool csharp2cuda_temp_602 = (output)->valid;
#line 1704 "SequencePathModule.cs"
                        bool csharp2cuda_temp_603;
#line 1704 "SequencePathModule.cs"
                        if (csharp2cuda_temp_602)
                        {
#line 1704 "SequencePathModule.cs"
                            csharp2cuda_temp_603 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1704 "SequencePathModule.cs"
                            csharp2cuda_temp_603 = false;
                        }
                        if (!(csharp2cuda_temp_603))
                            break;
#line 1705 "SequencePathModule.cs"
                        {
#line 1706 "SequencePathModule.cs"
                            bool shift_available = false;
#line 1707 "SequencePathModule.cs"
                            int shift_source = 0;
#line 1708 "SequencePathModule.cs"
                            if (shift_forward)
#line 1709 "SequencePathModule.cs"
                            {
#line 1710 "SequencePathModule.cs"
                                if (((shift_index) < (csharp2cuda_i32_sub(shift_rows, shift_offset))))
#line 1711 "SequencePathModule.cs"
                                {
#line 1712 "SequencePathModule.cs"
#line 1712 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_604 = &(shift_source);
                                    (*(csharp2cuda_temp_604) = csharp2cuda_i32_add(shift_index, shift_offset));
#line 1713 "SequencePathModule.cs"
#line 1713 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_605 = &(shift_available);
#line 1713 "SequencePathModule.cs"
                                    float csharp2cuda_temp_606 = (shift_counts)[shift_source];
#line 1713 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_607;
#line 1713 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_606) >= (((float)(shift_offset)))))
                                    {
#line 1713 "SequencePathModule.cs"
                                        csharp2cuda_temp_607 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1713 "SequencePathModule.cs"
                                        csharp2cuda_temp_607 = false;
                                    }
                                    (*(csharp2cuda_temp_605) = csharp2cuda_temp_607);
                                }
                            }
                            else
                            {
#line 1716 "SequencePathModule.cs"
                                if (((shift_index) >= (shift_offset)))
#line 1717 "SequencePathModule.cs"
                                {
#line 1718 "SequencePathModule.cs"
#line 1718 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_608 = &(shift_source);
                                    (*(csharp2cuda_temp_608) = csharp2cuda_i32_sub(shift_index, shift_offset));
#line 1719 "SequencePathModule.cs"
#line 1719 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_609 = &(shift_available);
#line 1719 "SequencePathModule.cs"
                                    float csharp2cuda_temp_610 = (shift_counts)[shift_index];
#line 1719 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_611;
#line 1719 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_610) >= (((float)(shift_offset)))))
                                    {
#line 1719 "SequencePathModule.cs"
                                        csharp2cuda_temp_611 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1719 "SequencePathModule.cs"
                                        csharp2cuda_temp_611 = false;
                                    }
                                    (*(csharp2cuda_temp_609) = csharp2cuda_temp_611);
                                }
                            }
#line 1721 "SequencePathModule.cs"
                            if (shift_sibling)
                            {
#line 1722 "SequencePathModule.cs"
#line 1722 "SequencePathModule.cs"
                                int* csharp2cuda_temp_612 = &((shift_boolean)[shift_index]);
                                (*(csharp2cuda_temp_612) = shift_available);
                            }
                            else
                            {
#line 1724 "SequencePathModule.cs"
#line 1724 "SequencePathModule.cs"
                                float* csharp2cuda_temp_613 = &((result)[shift_index]);
#line 1724 "SequencePathModule.cs"
                                float csharp2cuda_temp_614;
#line 1724 "SequencePathModule.cs"
                                if (shift_available)
                                {
#line 1724 "SequencePathModule.cs"
                                    csharp2cuda_temp_614 = (a)[shift_source];
                                }
                                else
                                {
#line 1724 "SequencePathModule.cs"
                                    csharp2cuda_temp_614 = shift_fill;
                                }
                                (*(csharp2cuda_temp_613) = csharp2cuda_temp_614);
                            }
                        }
#line 1704 "SequencePathModule.cs"
                        int* csharp2cuda_temp_600 = &(shift_index);
#line 1704 "SequencePathModule.cs"
                        int csharp2cuda_temp_601 = *(csharp2cuda_temp_600);
                        (*(csharp2cuda_temp_600) = csharp2cuda_i32_add(csharp2cuda_temp_601, blockDim.x));
                    }
                }
#line 1726 "SequencePathModule.cs"
                break;
            }
#line 1728 "SequencePathModule.cs"
        case 37:
        case 38:
        case 39:
        case 40:
        case 41:
        case 42:
#line 1734 "SequencePathModule.cs"
            mathblocks_sequence_offsets(opcode, inputs, input_count, output);
#line 1735 "SequencePathModule.cs"
            break;
#line 1743 "SequencePathModule.cs"
        case 43:
        case 44:
#line 1745 "SequencePathModule.cs"
            {
#line 1746 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_615;
#line 1746 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1746 "SequencePathModule.cs"
                    csharp2cuda_temp_615 = (inputs)[3];
                }
                else
                {
#line 1746 "SequencePathModule.cs"
                    csharp2cuda_temp_615 = ((MathBlockSlot*)(nullptr));
                }
#line 1746 "SequencePathModule.cs"
                const MathBlockSlot* start_slot = csharp2cuda_temp_615;
#line 1747 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_616;
#line 1747 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1747 "SequencePathModule.cs"
                    csharp2cuda_temp_616 = (inputs)[4];
                }
                else
                {
#line 1747 "SequencePathModule.cs"
                    csharp2cuda_temp_616 = ((MathBlockSlot*)(nullptr));
                }
#line 1747 "SequencePathModule.cs"
                const MathBlockSlot* end_slot = csharp2cuda_temp_616;
#line 1748 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_617;
#line 1748 "SequencePathModule.cs"
                if (((input_count) > (5)))
                {
#line 1748 "SequencePathModule.cs"
                    csharp2cuda_temp_617 = (inputs)[5];
                }
                else
                {
#line 1748 "SequencePathModule.cs"
                    csharp2cuda_temp_617 = ((MathBlockSlot*)(nullptr));
                }
#line 1748 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_617;
#line 1749 "SequencePathModule.cs"
                int* csharp2cuda_temp_618;
#line 1749 "SequencePathModule.cs"
                if (((((void*)(second))) == (((void*)(nullptr)))))
                {
#line 1749 "SequencePathModule.cs"
                    csharp2cuda_temp_618 = ((int*)(nullptr));
                }
                else
                {
#line 1749 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_619 = (second)->data_pointer;
#line 1749 "SequencePathModule.cs"
                    csharp2cuda_temp_618 = ((int*)(csharp2cuda_temp_619));
                }
#line 1749 "SequencePathModule.cs"
                const int* available = csharp2cuda_temp_618;
#line 1750 "SequencePathModule.cs"
                float* csharp2cuda_temp_620;
#line 1750 "SequencePathModule.cs"
                if (((((void*)(third))) == (((void*)(nullptr)))))
                {
#line 1750 "SequencePathModule.cs"
                    csharp2cuda_temp_620 = ((float*)(nullptr));
                }
                else
                {
#line 1750 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_621 = (third)->data_pointer;
#line 1750 "SequencePathModule.cs"
                    csharp2cuda_temp_620 = ((float*)(csharp2cuda_temp_621));
                }
#line 1750 "SequencePathModule.cs"
                const float* counts = csharp2cuda_temp_620;
#line 1751 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_622 = (output)->data_pointer;
#line 1751 "SequencePathModule.cs"
                int* flags = ((int*)(csharp2cuda_temp_622));
#line 1752 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1753 "SequencePathModule.cs"
                {
#line 1754 "SequencePathModule.cs"
                    int count = (first)->count;
#line 1755 "SequencePathModule.cs"
                    float start = (start_slot)->scalar_value;
#line 1756 "SequencePathModule.cs"
                    float end = (end_slot)->scalar_value;
#line 1757 "SequencePathModule.cs"
                    float fill = 0.0f;
#line 1758 "SequencePathModule.cs"
                    if (((opcode) == (43)))
                    {
#line 1759 "SequencePathModule.cs"
#line 1759 "SequencePathModule.cs"
                        float* csharp2cuda_temp_623 = &(fill);
#line 1759 "SequencePathModule.cs"
                        float csharp2cuda_temp_624 = (fill_slot)->scalar_value;
                        (*(csharp2cuda_temp_623) = csharp2cuda_temp_624);
                    }
#line 1760 "SequencePathModule.cs"
#line 1760 "SequencePathModule.cs"
                    bool csharp2cuda_temp_625 = mathblocks_sequence_set_vector_shape(output, count);
                    if ((!(csharp2cuda_temp_625)))
                    {
#line 1761 "SequencePathModule.cs"
                        break;
                    }
#line 1762 "SequencePathModule.cs"
#line 1762 "SequencePathModule.cs"
                    bool csharp2cuda_temp_626 = (start_slot)->valid;
#line 1762 "SequencePathModule.cs"
                    bool csharp2cuda_temp_627;
#line 1762 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_626))))
                    {
#line 1762 "SequencePathModule.cs"
                        bool csharp2cuda_temp_628 = (end_slot)->valid;
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_627 = (!(csharp2cuda_temp_628));
                    }
                    else
                    {
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_627 = true;
                    }
#line 1762 "SequencePathModule.cs"
                    bool csharp2cuda_temp_629;
#line 1762 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_627))
                    {
#line 1762 "SequencePathModule.cs"
                        bool csharp2cuda_temp_630;
#line 1762 "SequencePathModule.cs"
                        if (((opcode) == (43)))
                        {
#line 1762 "SequencePathModule.cs"
                            bool csharp2cuda_temp_631 = (fill_slot)->valid;
#line 1762 "SequencePathModule.cs"
                            csharp2cuda_temp_630 = (!(csharp2cuda_temp_631));
                        }
                        else
                        {
#line 1762 "SequencePathModule.cs"
                            csharp2cuda_temp_630 = false;
                        }
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_629 = csharp2cuda_temp_630;
                    }
                    else
                    {
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_629 = true;
                    }
#line 1762 "SequencePathModule.cs"
                    bool csharp2cuda_temp_632;
#line 1762 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_629))
                    {
#line 1763 "SequencePathModule.cs"
                        int csharp2cuda_temp_633 = (second)->count;
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_632 = ((csharp2cuda_temp_633) != (count));
                    }
                    else
                    {
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_632 = true;
                    }
#line 1762 "SequencePathModule.cs"
                    bool csharp2cuda_temp_634;
#line 1762 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_632))
                    {
#line 1763 "SequencePathModule.cs"
                        int csharp2cuda_temp_635 = (third)->count;
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_634 = ((csharp2cuda_temp_635) != (count));
                    }
                    else
                    {
#line 1762 "SequencePathModule.cs"
                        csharp2cuda_temp_634 = true;
                    }
                    if (csharp2cuda_temp_634)
#line 1764 "SequencePathModule.cs"
                    {
#line 1765 "SequencePathModule.cs"
#line 1765 "SequencePathModule.cs"
                        int* csharp2cuda_temp_636 = &((output)->valid);
                        (*(csharp2cuda_temp_636) = 0);
                    }
#line 1767 "SequencePathModule.cs"
#line 1767 "SequencePathModule.cs"
                    bool csharp2cuda_temp_637;
#line 1767 "SequencePathModule.cs"
                    if (!((!(isfinite(start)))))
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = (!(isfinite(end)));
                    }
                    else
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = true;
                    }
#line 1767 "SequencePathModule.cs"
                    bool csharp2cuda_temp_638;
#line 1767 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_637))
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_638 = ((start) != (floorf(start)));
                    }
                    else
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_638 = true;
                    }
#line 1767 "SequencePathModule.cs"
                    bool csharp2cuda_temp_639;
#line 1767 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_638))
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_639 = ((end) != (floorf(end)));
                    }
                    else
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_639 = true;
                    }
#line 1767 "SequencePathModule.cs"
                    bool csharp2cuda_temp_640;
#line 1767 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_639))
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_640 = ((start) > (end));
                    }
                    else
                    {
#line 1767 "SequencePathModule.cs"
                        csharp2cuda_temp_640 = true;
                    }
                    if (csharp2cuda_temp_640)
#line 1769 "SequencePathModule.cs"
                    {
#line 1770 "SequencePathModule.cs"
#line 1770 "SequencePathModule.cs"
                        int* csharp2cuda_temp_641 = &((output)->valid);
                        (*(csharp2cuda_temp_641) = 0);
                    }
#line 1772 "SequencePathModule.cs"
                    {
#line 1772 "SequencePathModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 1772 "SequencePathModule.cs"
                            bool csharp2cuda_temp_643 = (output)->valid;
#line 1772 "SequencePathModule.cs"
                            bool csharp2cuda_temp_644;
#line 1772 "SequencePathModule.cs"
                            if (csharp2cuda_temp_643)
                            {
#line 1772 "SequencePathModule.cs"
                                csharp2cuda_temp_644 = ((row) < (count));
                            }
                            else
                            {
#line 1772 "SequencePathModule.cs"
                                csharp2cuda_temp_644 = false;
                            }
                            if (!(csharp2cuda_temp_644))
                                break;
#line 1773 "SequencePathModule.cs"
#line 1773 "SequencePathModule.cs"
                            float csharp2cuda_temp_645 = (counts)[row];
#line 1773 "SequencePathModule.cs"
                            bool csharp2cuda_temp_646;
#line 1773 "SequencePathModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_645)))))
                            {
#line 1773 "SequencePathModule.cs"
                                float csharp2cuda_temp_647 = (counts)[row];
#line 1773 "SequencePathModule.cs"
                                csharp2cuda_temp_646 = ((csharp2cuda_temp_647) < (0.0f));
                            }
                            else
                            {
#line 1773 "SequencePathModule.cs"
                                csharp2cuda_temp_646 = true;
                            }
#line 1773 "SequencePathModule.cs"
                            bool csharp2cuda_temp_648;
#line 1773 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_646))
                            {
#line 1773 "SequencePathModule.cs"
                                float csharp2cuda_temp_649 = (counts)[row];
#line 1773 "SequencePathModule.cs"
                                float csharp2cuda_temp_650 = (counts)[row];
#line 1773 "SequencePathModule.cs"
                                csharp2cuda_temp_648 = ((csharp2cuda_temp_649) != (floorf(csharp2cuda_temp_650)));
                            }
                            else
                            {
#line 1773 "SequencePathModule.cs"
                                csharp2cuda_temp_648 = true;
                            }
                            if (csharp2cuda_temp_648)
                            {
#line 1774 "SequencePathModule.cs"
#line 1774 "SequencePathModule.cs"
                                int* csharp2cuda_temp_651 = &((output)->valid);
                                (*(csharp2cuda_temp_651) = 0);
                            }
#line 1772 "SequencePathModule.cs"
                            int* csharp2cuda_temp_642 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_642));
                        }
                    }
#line 1775 "SequencePathModule.cs"
                    int segment_start = 0;
#line 1776 "SequencePathModule.cs"
                    while (true)
                    {
#line 1776 "SequencePathModule.cs"
                        bool csharp2cuda_temp_652 = (output)->valid;
#line 1776 "SequencePathModule.cs"
                        bool csharp2cuda_temp_653;
#line 1776 "SequencePathModule.cs"
                        if (csharp2cuda_temp_652)
                        {
#line 1776 "SequencePathModule.cs"
                            csharp2cuda_temp_653 = ((segment_start) < (count));
                        }
                        else
                        {
#line 1776 "SequencePathModule.cs"
                            csharp2cuda_temp_653 = false;
                        }
                        if (!(csharp2cuda_temp_653))
                            break;
#line 1777 "SequencePathModule.cs"
                        {
#line 1778 "SequencePathModule.cs"
                            int segment_end = csharp2cuda_i32_add(segment_start, 1);
#line 1779 "SequencePathModule.cs"
                            while (true)
                            {
#line 1779 "SequencePathModule.cs"
                                bool csharp2cuda_temp_654;
#line 1779 "SequencePathModule.cs"
                                if (((segment_end) < (count)))
                                {
#line 1779 "SequencePathModule.cs"
                                    float csharp2cuda_temp_655 = (counts)[segment_end];
#line 1779 "SequencePathModule.cs"
                                    csharp2cuda_temp_654 = ((csharp2cuda_temp_655) != (0.0f));
                                }
                                else
                                {
#line 1779 "SequencePathModule.cs"
                                    csharp2cuda_temp_654 = false;
                                }
                                if (!(csharp2cuda_temp_654))
                                    break;
#line 1780 "SequencePathModule.cs"
#line 1780 "SequencePathModule.cs"
                                int* csharp2cuda_temp_656 = &(segment_end);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_656));
                            }
#line 1781 "SequencePathModule.cs"
                            int low_position = segment_start;
#line 1782 "SequencePathModule.cs"
                            float low_sum = 0.0f;
#line 1783 "SequencePathModule.cs"
                            int low_missing = 0;
#line 1784 "SequencePathModule.cs"
                            int high_position = segment_start;
#line 1785 "SequencePathModule.cs"
                            float high_sum = 0.0f;
#line 1786 "SequencePathModule.cs"
                            int high_missing = 0;
#line 1787 "SequencePathModule.cs"
                            {
#line 1787 "SequencePathModule.cs"
                                int row = segment_start;
                                while (true)
                                {
                                    if (!(((row) < (segment_end))))
                                        break;
#line 1788 "SequencePathModule.cs"
                                    {
#line 1789 "SequencePathModule.cs"
                                        float low = __fadd_rn(((float)(row)), start);
#line 1790 "SequencePathModule.cs"
                                        float high = __fadd_rn(((float)(row)), end);
#line 1791 "SequencePathModule.cs"
                                        bool row_valid = false;
#line 1792 "SequencePathModule.cs"
                                        float difference = 0.0f;
#line 1793 "SequencePathModule.cs"
#line 1793 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_658;
#line 1793 "SequencePathModule.cs"
                                        if (((low) >= (((float)(segment_start)))))
                                        {
#line 1793 "SequencePathModule.cs"
                                            csharp2cuda_temp_658 = ((high) < (((float)(segment_end))));
                                        }
                                        else
                                        {
#line 1793 "SequencePathModule.cs"
                                            csharp2cuda_temp_658 = false;
                                        }
                                        if (csharp2cuda_temp_658)
#line 1794 "SequencePathModule.cs"
                                        {
#line 1795 "SequencePathModule.cs"
                                            int low_target = csharp2cuda_f64_to_i32(low);
#line 1796 "SequencePathModule.cs"
                                            int high_target = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(high), 1);
#line 1797 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((low_position) < (low_target))))
                                                    break;
#line 1798 "SequencePathModule.cs"
                                                {
#line 1799 "SequencePathModule.cs"
#line 1799 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_659 = (available)[low_position];
                                                    if (((csharp2cuda_temp_659) != (0)))
                                                    {
#line 1800 "SequencePathModule.cs"
#line 1800 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_660 = &(low_sum);
#line 1800 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_661 = *(csharp2cuda_temp_660);
#line 1800 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_662 = (a)[low_position];
                                                        (*(csharp2cuda_temp_660) = __fadd_rn(csharp2cuda_temp_661, csharp2cuda_temp_662));
                                                    }
                                                    else
                                                    {
#line 1802 "SequencePathModule.cs"
#line 1802 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_663 = &(low_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_663));
                                                    }
#line 1803 "SequencePathModule.cs"
#line 1803 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_664 = &(low_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_664));
                                                }
                                            }
#line 1805 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((high_position) < (high_target))))
                                                    break;
#line 1806 "SequencePathModule.cs"
                                                {
#line 1807 "SequencePathModule.cs"
#line 1807 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_665 = (available)[high_position];
                                                    if (((csharp2cuda_temp_665) != (0)))
                                                    {
#line 1808 "SequencePathModule.cs"
#line 1808 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_666 = &(high_sum);
#line 1808 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_667 = *(csharp2cuda_temp_666);
#line 1808 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_668 = (a)[high_position];
                                                        (*(csharp2cuda_temp_666) = __fadd_rn(csharp2cuda_temp_667, csharp2cuda_temp_668));
                                                    }
                                                    else
                                                    {
#line 1810 "SequencePathModule.cs"
#line 1810 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_669 = &(high_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_669));
                                                    }
#line 1811 "SequencePathModule.cs"
#line 1811 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_670 = &(high_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_670));
                                                }
                                            }
#line 1813 "SequencePathModule.cs"
#line 1813 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_671 = &(difference);
                                            (*(csharp2cuda_temp_671) = __fsub_rn(high_sum, low_sum));
#line 1814 "SequencePathModule.cs"
#line 1814 "SequencePathModule.cs"
                                            bool* csharp2cuda_temp_672 = &(row_valid);
#line 1814 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_673;
#line 1814 "SequencePathModule.cs"
                                            if (((low_missing) == (high_missing)))
                                            {
#line 1814 "SequencePathModule.cs"
                                                csharp2cuda_temp_673 = isfinite(difference);
                                            }
                                            else
                                            {
#line 1814 "SequencePathModule.cs"
                                                csharp2cuda_temp_673 = false;
                                            }
                                            (*(csharp2cuda_temp_672) = csharp2cuda_temp_673);
                                        }
#line 1816 "SequencePathModule.cs"
                                        if (((opcode) == (44)))
                                        {
#line 1817 "SequencePathModule.cs"
#line 1817 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_674 = &((flags)[row]);
#line 1817 "SequencePathModule.cs"
                                            int csharp2cuda_temp_675;
#line 1817 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1817 "SequencePathModule.cs"
                                                csharp2cuda_temp_675 = 1;
                                            }
                                            else
                                            {
#line 1817 "SequencePathModule.cs"
                                                csharp2cuda_temp_675 = 0;
                                            }
                                            (*(csharp2cuda_temp_674) = csharp2cuda_temp_675);
                                        }
                                        else
                                        {
#line 1819 "SequencePathModule.cs"
#line 1819 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_676 = &((result)[row]);
#line 1819 "SequencePathModule.cs"
                                            float csharp2cuda_temp_677;
#line 1819 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1819 "SequencePathModule.cs"
                                                csharp2cuda_temp_677 = difference;
                                            }
                                            else
                                            {
#line 1819 "SequencePathModule.cs"
                                                csharp2cuda_temp_677 = fill;
                                            }
                                            (*(csharp2cuda_temp_676) = csharp2cuda_temp_677);
                                        }
                                    }
#line 1787 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_657 = &(row);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_657));
                                }
                            }
#line 1821 "SequencePathModule.cs"
#line 1821 "SequencePathModule.cs"
                            int* csharp2cuda_temp_678 = &(segment_start);
                            (*(csharp2cuda_temp_678) = segment_end);
                        }
                    }
                }
#line 1824 "SequencePathModule.cs"
                break;
            }
    }
}

#line 52 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(float value, int* result)
#line 54 "SequencePathModule.cs"
{
#line 55 "SequencePathModule.cs"
#line 55 "SequencePathModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_nonnegative_integer(value, result);
#line 55 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 55 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 55 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = *(result);
#line 55 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (0));
    }
    else
    {
#line 55 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 108 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const float* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output)
#line 114 "SequencePathModule.cs"
{
#line 115 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 116 "SequencePathModule.cs"
    unsigned long long* first_keys = ((unsigned long long*)(scratch));
#line 117 "SequencePathModule.cs"
    unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, count);
#line 118 "SequencePathModule.cs"
    int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, count)));
#line 119 "SequencePathModule.cs"
    int* second_indexes = csharp2cuda_pointer_add(first_indexes, count);
#line 120 "SequencePathModule.cs"
    int* ranks = csharp2cuda_pointer_add(second_indexes, count);
#line 121 "SequencePathModule.cs"
    int* lower_heap = csharp2cuda_pointer_add(ranks, count);
#line 122 "SequencePathModule.cs"
    int csharp2cuda_temp_0 = (output)->boolean_value;
#line 122 "SequencePathModule.cs"
    int* upper_heap = csharp2cuda_pointer_add(lower_heap, csharp2cuda_temp_0);
#line 123 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (output)->boolean_value;
#line 123 "SequencePathModule.cs"
    int* positions = csharp2cuda_pointer_add(upper_heap, csharp2cuda_temp_1);
#line 124 "SequencePathModule.cs"
    int* kinds = csharp2cuda_pointer_add(positions, count);
#line 128 "SequencePathModule.cs"
    const int virtual_lanes = 128;
#line 129 "SequencePathModule.cs"
    int* zero_counts = csharp2cuda_pointer_add(kinds, count);
#line 130 "SequencePathModule.cs"
    int* zero_prefix = csharp2cuda_pointer_add(zero_counts, virtual_lanes);
#line 132 "SequencePathModule.cs"
    {
#line 132 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 133 "SequencePathModule.cs"
            {
#line 134 "SequencePathModule.cs"
#line 134 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
                if ((!(isfinite(csharp2cuda_temp_4))))
                {
#line 135 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
#line 136 "SequencePathModule.cs"
#line 136 "SequencePathModule.cs"
                unsigned long long* csharp2cuda_temp_5 = &((first_keys)[index]);
#line 136 "SequencePathModule.cs"
                float csharp2cuda_temp_6 = (values)[index];
                (*(csharp2cuda_temp_5) = mathblocks_sequence_order_key(csharp2cuda_temp_6));
#line 137 "SequencePathModule.cs"
#line 137 "SequencePathModule.cs"
                int* csharp2cuda_temp_7 = &((first_indexes)[index]);
                (*(csharp2cuda_temp_7) = index);
            }
#line 132 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 132 "SequencePathModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, blockDim.x));
        }
    }
#line 139 "SequencePathModule.cs"
    __syncthreads();
#line 140 "SequencePathModule.cs"
#line 140 "SequencePathModule.cs"
    bool csharp2cuda_temp_8 = (output)->valid;
    if ((!(csharp2cuda_temp_8)))
    {
#line 141 "SequencePathModule.cs"
        return;
    }
#line 143 "SequencePathModule.cs"
    unsigned long long* source_keys = first_keys;
#line 144 "SequencePathModule.cs"
    unsigned long long* destination_keys = second_keys;
#line 145 "SequencePathModule.cs"
    int* source_indexes = first_indexes;
#line 146 "SequencePathModule.cs"
    int* destination_indexes = second_indexes;
#line 147 "SequencePathModule.cs"
    {
#line 147 "SequencePathModule.cs"
        int bit = 0;
        while (true)
        {
            if (!(((bit) < (64))))
                break;
#line 148 "SequencePathModule.cs"
            {
#line 149 "SequencePathModule.cs"
                {
#line 149 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 150 "SequencePathModule.cs"
                        {
#line 151 "SequencePathModule.cs"
                            long long csharp2cuda_temp_12 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 151 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_12);
#line 152 "SequencePathModule.cs"
                            long long csharp2cuda_temp_13 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 152 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_13);
#line 153 "SequencePathModule.cs"
                            int zeros = 0;
#line 154 "SequencePathModule.cs"
                            {
#line 154 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 155 "SequencePathModule.cs"
#line 155 "SequencePathModule.cs"
                                    unsigned long long csharp2cuda_temp_15 = (source_keys)[index];
                                    if (((((csharp2cuda_u64_shr(csharp2cuda_temp_15, bit)) & (1ull))) == (0ull)))
                                    {
#line 156 "SequencePathModule.cs"
#line 156 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_16 = &(zeros);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                                    }
#line 154 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_14 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                                }
                            }
#line 157 "SequencePathModule.cs"
#line 157 "SequencePathModule.cs"
                            int* csharp2cuda_temp_17 = &((zero_counts)[lane]);
                            (*(csharp2cuda_temp_17) = zeros);
                        }
#line 149 "SequencePathModule.cs"
                        int* csharp2cuda_temp_10 = &(lane);
#line 149 "SequencePathModule.cs"
                        int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                        (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, blockDim.x));
                    }
                }
#line 159 "SequencePathModule.cs"
                __syncthreads();
#line 160 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 161 "SequencePathModule.cs"
                {
#line 162 "SequencePathModule.cs"
                    int prefix = 0;
#line 163 "SequencePathModule.cs"
                    {
#line 163 "SequencePathModule.cs"
                        int lane = 0;
                        while (true)
                        {
                            if (!(((lane) < (virtual_lanes))))
                                break;
#line 164 "SequencePathModule.cs"
                            {
#line 165 "SequencePathModule.cs"
#line 165 "SequencePathModule.cs"
                                int* csharp2cuda_temp_19 = &((zero_prefix)[lane]);
                                (*(csharp2cuda_temp_19) = prefix);
#line 166 "SequencePathModule.cs"
#line 166 "SequencePathModule.cs"
                                int* csharp2cuda_temp_20 = &(prefix);
#line 166 "SequencePathModule.cs"
                                int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 166 "SequencePathModule.cs"
                                int csharp2cuda_temp_22 = (zero_counts)[lane];
                                (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, csharp2cuda_temp_22));
                            }
#line 163 "SequencePathModule.cs"
                            int* csharp2cuda_temp_18 = &(lane);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                        }
                    }
#line 168 "SequencePathModule.cs"
#line 168 "SequencePathModule.cs"
                    int* csharp2cuda_temp_23 = &((output)->columns);
                    (*(csharp2cuda_temp_23) = prefix);
                }
#line 170 "SequencePathModule.cs"
                __syncthreads();
#line 171 "SequencePathModule.cs"
                {
#line 171 "SequencePathModule.cs"
                    int lane = thread;
                    while (true)
                    {
                        if (!(((lane) < (virtual_lanes))))
                            break;
#line 172 "SequencePathModule.cs"
                        {
#line 173 "SequencePathModule.cs"
                            long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(lane))), ((long long)(virtual_lanes)));
#line 173 "SequencePathModule.cs"
                            int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_26);
#line 174 "SequencePathModule.cs"
                            long long csharp2cuda_temp_27 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(lane, 1)))), ((long long)(virtual_lanes)));
#line 174 "SequencePathModule.cs"
                            int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_27);
#line 175 "SequencePathModule.cs"
                            int zero_destination = (zero_prefix)[lane];
#line 176 "SequencePathModule.cs"
                            int csharp2cuda_temp_28 = (output)->columns;
#line 176 "SequencePathModule.cs"
                            int one_destination = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_28, begin), zero_destination);
#line 177 "SequencePathModule.cs"
                            {
#line 177 "SequencePathModule.cs"
                                int index = begin;
                                while (true)
                                {
                                    if (!(((index) < (end))))
                                        break;
#line 178 "SequencePathModule.cs"
                                    {
#line 179 "SequencePathModule.cs"
                                        unsigned long long key = (source_keys)[index];
#line 180 "SequencePathModule.cs"
                                        int csharp2cuda_temp_30;
#line 180 "SequencePathModule.cs"
                                        if (((((csharp2cuda_u64_shr(key, bit)) & (1ull))) == (0ull)))
                                        {
#line 181 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_31 = &(zero_destination);
#line 180 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_31));
                                        }
                                        else
                                        {
#line 182 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_32 = &(one_destination);
#line 180 "SequencePathModule.cs"
                                            csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
                                        }
#line 180 "SequencePathModule.cs"
                                        int destination = csharp2cuda_temp_30;
#line 183 "SequencePathModule.cs"
#line 183 "SequencePathModule.cs"
                                        unsigned long long* csharp2cuda_temp_33 = &((destination_keys)[destination]);
                                        (*(csharp2cuda_temp_33) = key);
#line 184 "SequencePathModule.cs"
#line 184 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_34 = &((destination_indexes)[destination]);
#line 184 "SequencePathModule.cs"
                                        int csharp2cuda_temp_35 = (source_indexes)[index];
                                        (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
                                    }
#line 177 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_29 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
                                }
                            }
                        }
#line 171 "SequencePathModule.cs"
                        int* csharp2cuda_temp_24 = &(lane);
#line 171 "SequencePathModule.cs"
                        int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                        (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
                    }
                }
#line 187 "SequencePathModule.cs"
                __syncthreads();
#line 188 "SequencePathModule.cs"
                unsigned long long* key_swap = source_keys;
#line 189 "SequencePathModule.cs"
#line 189 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_36 = &(source_keys);
                (*(csharp2cuda_temp_36) = destination_keys);
#line 190 "SequencePathModule.cs"
#line 190 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(destination_keys);
                (*(csharp2cuda_temp_37) = key_swap);
#line 191 "SequencePathModule.cs"
                int* index_swap = source_indexes;
#line 192 "SequencePathModule.cs"
#line 192 "SequencePathModule.cs"
                int** csharp2cuda_temp_38 = &(source_indexes);
                (*(csharp2cuda_temp_38) = destination_indexes);
#line 193 "SequencePathModule.cs"
#line 193 "SequencePathModule.cs"
                int** csharp2cuda_temp_39 = &(destination_indexes);
                (*(csharp2cuda_temp_39) = index_swap);
            }
#line 147 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &(bit);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 195 "SequencePathModule.cs"
    {
#line 195 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 196 "SequencePathModule.cs"
#line 196 "SequencePathModule.cs"
            int csharp2cuda_temp_42 = (source_indexes)[index];
#line 196 "SequencePathModule.cs"
            int* csharp2cuda_temp_43 = &((ranks)[csharp2cuda_temp_42]);
            (*(csharp2cuda_temp_43) = index);
#line 195 "SequencePathModule.cs"
            int* csharp2cuda_temp_40 = &(index);
#line 195 "SequencePathModule.cs"
            int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
            (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
        }
    }
#line 197 "SequencePathModule.cs"
    __syncthreads();
}

#line 351 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks)
#line 361 "SequencePathModule.cs"
{
#line 362 "SequencePathModule.cs"
    while (true)
    {
#line 362 "SequencePathModule.cs"
        int csharp2cuda_temp_0 = *(lower_count);
        if (!(((csharp2cuda_temp_0) > (target_lower_count))))
            break;
#line 363 "SequencePathModule.cs"
        {
#line 364 "SequencePathModule.cs"
            int item = (lower_heap)[0];
#line 365 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(lower_heap, lower_count, item, positions, kinds, ranks, true);
#line 373 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(upper_heap, upper_count, item, 1, positions, kinds, ranks, false);
        }
    }
#line 383 "SequencePathModule.cs"
    while (true)
    {
#line 383 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = *(lower_count);
        if (!(((csharp2cuda_temp_1) < (target_lower_count))))
            break;
#line 384 "SequencePathModule.cs"
        {
#line 385 "SequencePathModule.cs"
            int item = (upper_heap)[0];
#line 386 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(upper_heap, upper_count, item, positions, kinds, ranks, false);
#line 394 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(lower_heap, lower_count, item, 0, positions, kinds, ranks, true);
        }
    }
}

#line 532 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const float* values,
    int count,
    float threshold,
    float* value)
#line 538 "SequencePathModule.cs"
{
#line 539 "SequencePathModule.cs"
#line 539 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 539 "SequencePathModule.cs"
    if (!(((count) <= (0))))
    {
#line 539 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((threshold) < (0.0f));
    }
    else
    {
#line 539 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 540 "SequencePathModule.cs"
        return false;
    }
#line 541 "SequencePathModule.cs"
    long long recurrent = ((long long)(0));
#line 542 "SequencePathModule.cs"
    long long total = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 543 "SequencePathModule.cs"
    {
#line 543 "SequencePathModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 544 "SequencePathModule.cs"
            {
#line 544 "SequencePathModule.cs"
                int right = 0;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 545 "SequencePathModule.cs"
#line 545 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[left];
#line 545 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[right];
                    if (((fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4))) <= (threshold)))
                    {
#line 546 "SequencePathModule.cs"
#line 546 "SequencePathModule.cs"
                        long long* csharp2cuda_temp_5 = &(recurrent);
                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                    }
#line 544 "SequencePathModule.cs"
                    int* csharp2cuda_temp_2 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                }
            }
#line 543 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 547 "SequencePathModule.cs"
#line 547 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
#line 547 "SequencePathModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(((float)(recurrent)), ((float)(total)));
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 548 "SequencePathModule.cs"
    return true;
}

#line 406 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const float* values,
    int count,
    int width,
    float* result,
    int* deque,
    bool minimum)
#line 414 "SequencePathModule.cs"
{
#line 415 "SequencePathModule.cs"
    int head = 0;
#line 416 "SequencePathModule.cs"
    int tail = 0;
#line 417 "SequencePathModule.cs"
    {
#line 417 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 418 "SequencePathModule.cs"
            {
#line 419 "SequencePathModule.cs"
                while (true)
                {
#line 419 "SequencePathModule.cs"
                    bool csharp2cuda_temp_1;
#line 419 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 419 "SequencePathModule.cs"
                        int csharp2cuda_temp_2 = (deque)[head];
#line 419 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) <= (csharp2cuda_i32_sub(index, width)));
                    }
                    else
                    {
#line 419 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 420 "SequencePathModule.cs"
#line 420 "SequencePathModule.cs"
                    int* csharp2cuda_temp_3 = &(head);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
#line 421 "SequencePathModule.cs"
                while (true)
                {
#line 421 "SequencePathModule.cs"
                    bool csharp2cuda_temp_4;
#line 421 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 421 "SequencePathModule.cs"
                        bool csharp2cuda_temp_5;
#line 421 "SequencePathModule.cs"
                        if (minimum)
                        {
#line 422 "SequencePathModule.cs"
                            int csharp2cuda_temp_6 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 422 "SequencePathModule.cs"
                            float csharp2cuda_temp_7 = (values)[csharp2cuda_temp_6];
#line 422 "SequencePathModule.cs"
                            float csharp2cuda_temp_8 = (values)[index];
#line 421 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_7) > (csharp2cuda_temp_8));
                        }
                        else
                        {
#line 423 "SequencePathModule.cs"
                            int csharp2cuda_temp_9 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 423 "SequencePathModule.cs"
                            float csharp2cuda_temp_10 = (values)[csharp2cuda_temp_9];
#line 423 "SequencePathModule.cs"
                            float csharp2cuda_temp_11 = (values)[index];
#line 421 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                        }
#line 421 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = csharp2cuda_temp_5;
                    }
                    else
                    {
#line 421 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = false;
                    }
                    if (!(csharp2cuda_temp_4))
                        break;
#line 424 "SequencePathModule.cs"
                    {
#line 425 "SequencePathModule.cs"
#line 425 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(tail);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                    }
                }
#line 427 "SequencePathModule.cs"
#line 427 "SequencePathModule.cs"
                int* csharp2cuda_temp_13 = &(tail);
#line 427 "SequencePathModule.cs"
                int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 427 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((deque)[csharp2cuda_temp_14]);
                (*(csharp2cuda_temp_15) = index);
#line 428 "SequencePathModule.cs"
                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 429 "SequencePathModule.cs"
#line 429 "SequencePathModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 429 "SequencePathModule.cs"
                    int csharp2cuda_temp_17 = (deque)[head];
#line 429 "SequencePathModule.cs"
                    float csharp2cuda_temp_18 = (values)[csharp2cuda_temp_17];
                    (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
                }
            }
#line 417 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 433 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const float* values,
    int count,
    int width,
    float* result)
#line 439 "SequencePathModule.cs"
{
#line 440 "SequencePathModule.cs"
    float sum = 0.0f;
#line 441 "SequencePathModule.cs"
    {
#line 441 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 442 "SequencePathModule.cs"
#line 442 "SequencePathModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 442 "SequencePathModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 442 "SequencePathModule.cs"
            float csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 441 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 443 "SequencePathModule.cs"
#line 443 "SequencePathModule.cs"
    float* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 444 "SequencePathModule.cs"
    {
#line 444 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 445 "SequencePathModule.cs"
            {
#line 446 "SequencePathModule.cs"
#line 446 "SequencePathModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 446 "SequencePathModule.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 446 "SequencePathModule.cs"
                float csharp2cuda_temp_8 = (values)[index];
#line 446 "SequencePathModule.cs"
                float csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, __fsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 447 "SequencePathModule.cs"
#line 447 "SequencePathModule.cs"
                float* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 444 "SequencePathModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
}

#line 72 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns)
#line 77 "SequencePathModule.cs"
{
#line 78 "SequencePathModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 79 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 79 "SequencePathModule.cs"
    if (((rows) >= (0)))
    {
#line 79 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((columns) >= (0));
    }
    else
    {
#line 79 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 79 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 79 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 79 "SequencePathModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 79 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 79 "SequencePathModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 80 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 81 "SequencePathModule.cs"
    {
#line 82 "SequencePathModule.cs"
#line 82 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 83 "SequencePathModule.cs"
#line 83 "SequencePathModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 84 "SequencePathModule.cs"
#line 84 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 84 "SequencePathModule.cs"
        int csharp2cuda_temp_5;
#line 84 "SequencePathModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 84 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 84 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 85 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 86 "SequencePathModule.cs"
#line 86 "SequencePathModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 88 "SequencePathModule.cs"
    return fits;
}

#line 58 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
#line 60 "SequencePathModule.cs"
{
#line 61 "SequencePathModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 62 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 63 "SequencePathModule.cs"
    {
#line 64 "SequencePathModule.cs"
#line 64 "SequencePathModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 65 "SequencePathModule.cs"
#line 65 "SequencePathModule.cs"
        int* csharp2cuda_temp_1 = &((output)->count);
        (*(csharp2cuda_temp_1) = count);
#line 66 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 67 "SequencePathModule.cs"
#line 67 "SequencePathModule.cs"
            int* csharp2cuda_temp_2 = &((output)->valid);
            (*(csharp2cuda_temp_2) = 0);
        }
    }
#line 69 "SequencePathModule.cs"
    return fits;
}

#line 552 "SequencePathModule.cs"
__device__ float mathblocks_sequence_sign_change_value(
    const float* values,
    int count,
    bool differenced)
#line 557 "SequencePathModule.cs"
{
#line 558 "SequencePathModule.cs"
    int changes = 0;
#line 559 "SequencePathModule.cs"
    int previous = 0;
#line 560 "SequencePathModule.cs"
    int csharp2cuda_temp_0;
#line 560 "SequencePathModule.cs"
    if (differenced)
    {
#line 560 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 560 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 0;
    }
#line 560 "SequencePathModule.cs"
    int start = csharp2cuda_temp_0;
#line 561 "SequencePathModule.cs"
    {
#line 561 "SequencePathModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 562 "SequencePathModule.cs"
            {
#line 563 "SequencePathModule.cs"
                float csharp2cuda_temp_2;
#line 563 "SequencePathModule.cs"
                if (differenced)
                {
#line 563 "SequencePathModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 563 "SequencePathModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 563 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = __fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 563 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
#line 563 "SequencePathModule.cs"
                float difference = csharp2cuda_temp_2;
#line 564 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 564 "SequencePathModule.cs"
                if (((difference) > (0.0f)))
                {
#line 564 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = 1;
                }
                else
                {
#line 564 "SequencePathModule.cs"
                    int csharp2cuda_temp_6;
#line 564 "SequencePathModule.cs"
                    if (((difference) < (0.0f)))
                    {
#line 564 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_i32_neg(1);
                    }
                    else
                    {
#line 564 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = 0;
                    }
#line 564 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = csharp2cuda_temp_6;
                }
#line 564 "SequencePathModule.cs"
                int current = csharp2cuda_temp_5;
#line 565 "SequencePathModule.cs"
                if (((current) == (0)))
                {
#line 566 "SequencePathModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 567 "SequencePathModule.cs"
#line 567 "SequencePathModule.cs"
                bool csharp2cuda_temp_7;
#line 567 "SequencePathModule.cs"
                if (((previous) != (0)))
                {
#line 567 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = ((current) != (previous));
                }
                else
                {
#line 567 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = false;
                }
                if (csharp2cuda_temp_7)
                {
#line 568 "SequencePathModule.cs"
#line 568 "SequencePathModule.cs"
                    int* csharp2cuda_temp_8 = &(changes);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
                }
#line 569 "SequencePathModule.cs"
#line 569 "SequencePathModule.cs"
                int* csharp2cuda_temp_9 = &(previous);
                (*(csharp2cuda_temp_9) = current);
            }
            csharp2cuda_for_continue_0:
#line 561 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 571 "SequencePathModule.cs"
    return ((float)(changes));
}

#line 510 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const float* values,
    int count,
    float order,
    bool absolute,
    float* value)
#line 517 "SequencePathModule.cs"
{
#line 518 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 519 "SequencePathModule.cs"
        return false;
    }
#line 520 "SequencePathModule.cs"
    if ((!(((order) > (0.0f)))))
    {
#line 521 "SequencePathModule.cs"
        return false;
    }
#line 522 "SequencePathModule.cs"
    float total = 0.0f;
#line 523 "SequencePathModule.cs"
    {
#line 523 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 524 "SequencePathModule.cs"
            {
#line 525 "SequencePathModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 525 "SequencePathModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 525 "SequencePathModule.cs"
                float change = fabsf(__fsub_rn(csharp2cuda_temp_1, csharp2cuda_temp_2));
#line 526 "SequencePathModule.cs"
#line 526 "SequencePathModule.cs"
                float* csharp2cuda_temp_3 = &(total);
#line 526 "SequencePathModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 526 "SequencePathModule.cs"
                float csharp2cuda_temp_5;
#line 526 "SequencePathModule.cs"
                if (absolute)
                {
#line 526 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = change;
                }
                else
                {
#line 526 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = mathblocks_power(change, order);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
            }
#line 523 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 528 "SequencePathModule.cs"
#line 528 "SequencePathModule.cs"
    float* csharp2cuda_temp_6 = value;
    (*(csharp2cuda_temp_6) = total);
#line 529 "SequencePathModule.cs"
    return isfinite(total);
}