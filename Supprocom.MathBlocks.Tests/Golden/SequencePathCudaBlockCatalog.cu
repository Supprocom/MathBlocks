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

#line 41 "SequencePathModule.cs"
struct MathBlockSequencePathRun
{
    int start;
    int length;
    double value;
};

#line 473 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const double* values,
    int count,
    bool relative,
    double* value);

#line 439 "SequencePathModule.cs"
__device__ double mathblocks_sequence_first_passage_value(
    const double* values,
    int count,
    double threshold,
    bool at_or_above);

#line 273 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 202 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum);

#line 296 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum);

#line 238 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 214 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum);

#line 188 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions);

#line 99 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value);

#line 458 "SequencePathModule.cs"
__device__ double mathblocks_sequence_longest_run_value(
    const int* values,
    int count);

#line 88 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(double value);

#line 562 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 48 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(double value, int* result);

#line 105 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const double* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output);

#line 339 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks);

#line 520 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const double* values,
    int count,
    double threshold,
    double* value);

#line 394 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const double* values,
    int count,
    int width,
    double* result,
    int* deque,
    bool minimum);

#line 421 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const double* values,
    int count,
    int width,
    double* result);

#line 69 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns);

#line 54 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count);

#line 540 "SequencePathModule.cs"
__device__ double mathblocks_sequence_sign_change_value(
    const double* values,
    int count,
    bool differenced);

#line 498 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const double* values,
    int count,
    double order,
    bool absolute,
    double* value);

#line 473 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_decline_value(
    const double* values,
    int count,
    bool relative,
    double* value)
#line 479 "SequencePathModule.cs"
{
#line 480 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 481 "SequencePathModule.cs"
        return false;
    }
#line 482 "SequencePathModule.cs"
    double maximum = (values)[0];
#line 483 "SequencePathModule.cs"
    double decline = 0.0;
#line 484 "SequencePathModule.cs"
    {
#line 484 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 485 "SequencePathModule.cs"
            {
#line 487 "SequencePathModule.cs"
#line 487 "SequencePathModule.cs"
                double* csharp2cuda_temp_1 = &(maximum);
#line 487 "SequencePathModule.cs"
                double csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_maximum(maximum, csharp2cuda_temp_2));
#line 488 "SequencePathModule.cs"
                double csharp2cuda_temp_3;
#line 488 "SequencePathModule.cs"
                if ((!(relative)))
                {
#line 489 "SequencePathModule.cs"
                    double csharp2cuda_temp_4 = (values)[index];
#line 488 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __dsub_rn(maximum, csharp2cuda_temp_4);
                }
                else
                {
#line 490 "SequencePathModule.cs"
                    double csharp2cuda_temp_5 = (values)[index];
#line 488 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = __ddiv_rn(__dsub_rn(maximum, csharp2cuda_temp_5), maximum);
                }
#line 488 "SequencePathModule.cs"
                double candidate = csharp2cuda_temp_3;
#line 491 "SequencePathModule.cs"
#line 491 "SequencePathModule.cs"
                double* csharp2cuda_temp_6 = &(decline);
                (*(csharp2cuda_temp_6) = mathblocks_maximum(decline, candidate));
            }
#line 484 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 493 "SequencePathModule.cs"
#line 493 "SequencePathModule.cs"
    double* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = decline);
#line 494 "SequencePathModule.cs"
    return isfinite(decline);
}

#line 439 "SequencePathModule.cs"
__device__ double mathblocks_sequence_first_passage_value(
    const double* values,
    int count,
    double threshold,
    bool at_or_above)
#line 445 "SequencePathModule.cs"
{
#line 446 "SequencePathModule.cs"
    int result_index = -1;
#line 447 "SequencePathModule.cs"
    {
#line 447 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 448 "SequencePathModule.cs"
            {
#line 449 "SequencePathModule.cs"
#line 449 "SequencePathModule.cs"
                bool csharp2cuda_temp_1;
#line 449 "SequencePathModule.cs"
                if (at_or_above)
                {
#line 449 "SequencePathModule.cs"
                    double csharp2cuda_temp_2 = (values)[index];
#line 449 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_2) >= (threshold));
                }
                else
                {
#line 449 "SequencePathModule.cs"
                    double csharp2cuda_temp_3 = (values)[index];
#line 449 "SequencePathModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) <= (threshold));
                }
                if (csharp2cuda_temp_1)
#line 450 "SequencePathModule.cs"
                {
#line 451 "SequencePathModule.cs"
#line 451 "SequencePathModule.cs"
                    int* csharp2cuda_temp_4 = &(result_index);
                    (*(csharp2cuda_temp_4) = index);
#line 452 "SequencePathModule.cs"
                    break;
                }
            }
#line 447 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 455 "SequencePathModule.cs"
    return ((double)(result_index));
}

#line 273 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_insert(
    int* heap,
    int* count,
    int item,
    int kind,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 283 "SequencePathModule.cs"
{
#line 284 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 284 "SequencePathModule.cs"
    int position = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 285 "SequencePathModule.cs"
#line 285 "SequencePathModule.cs"
    int* csharp2cuda_temp_1 = &((heap)[position]);
    (*(csharp2cuda_temp_1) = item);
#line 286 "SequencePathModule.cs"
#line 286 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((positions)[item]);
    (*(csharp2cuda_temp_2) = position);
#line 287 "SequencePathModule.cs"
#line 287 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((kinds)[item]);
    (*(csharp2cuda_temp_3) = kind);
#line 288 "SequencePathModule.cs"
    mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
}

#line 202 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_heap_precedes(
    int left,
    int right,
    const int* ranks,
    bool maximum)
#line 208 "SequencePathModule.cs"
{
#line 209 "SequencePathModule.cs"
#line 209 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 209 "SequencePathModule.cs"
    if (maximum)
    {
#line 210 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = (ranks)[left];
#line 210 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = (ranks)[right];
#line 209 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
    }
    else
    {
#line 211 "SequencePathModule.cs"
        int csharp2cuda_temp_3 = (ranks)[left];
#line 211 "SequencePathModule.cs"
        int csharp2cuda_temp_4 = (ranks)[right];
#line 209 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_3) < (csharp2cuda_temp_4));
    }
    return csharp2cuda_temp_0;
}

#line 296 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_remove(
    int* heap,
    int* count,
    int item,
    int* positions,
    int* kinds,
    const int* ranks,
    bool maximum)
#line 305 "SequencePathModule.cs"
{
#line 306 "SequencePathModule.cs"
    int position = (positions)[item];
#line 307 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = count;
#line 307 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = csharp2cuda_i32_pre_decrement(*(csharp2cuda_temp_0));
#line 307 "SequencePathModule.cs"
    int replacement = (heap)[csharp2cuda_temp_1];
#line 308 "SequencePathModule.cs"
#line 308 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((kinds)[item]);
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_neg(1));
#line 309 "SequencePathModule.cs"
#line 309 "SequencePathModule.cs"
    int* csharp2cuda_temp_3 = &((positions)[item]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i32_neg(1));
#line 310 "SequencePathModule.cs"
#line 310 "SequencePathModule.cs"
    int csharp2cuda_temp_4 = *(count);
    if (((position) >= (csharp2cuda_temp_4)))
    {
#line 311 "SequencePathModule.cs"
        return;
    }
#line 312 "SequencePathModule.cs"
#line 312 "SequencePathModule.cs"
    int* csharp2cuda_temp_5 = &((heap)[position]);
    (*(csharp2cuda_temp_5) = replacement);
#line 313 "SequencePathModule.cs"
#line 313 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[replacement]);
    (*(csharp2cuda_temp_6) = position);
#line 314 "SequencePathModule.cs"
#line 314 "SequencePathModule.cs"
    bool csharp2cuda_temp_7;
#line 314 "SequencePathModule.cs"
    if (((position) > (0)))
    {
#line 315 "SequencePathModule.cs"
        int csharp2cuda_temp_8 = (heap)[position];
#line 316 "SequencePathModule.cs"
        int csharp2cuda_temp_9 = (heap)[csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1)];
#line 314 "SequencePathModule.cs"
        csharp2cuda_temp_7 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_8, csharp2cuda_temp_9, ranks, maximum);
    }
    else
    {
#line 314 "SequencePathModule.cs"
        csharp2cuda_temp_7 = false;
    }
    if (csharp2cuda_temp_7)
#line 319 "SequencePathModule.cs"
    {
#line 320 "SequencePathModule.cs"
        mathblocks_sequence_heap_sift_up(heap, position, positions, ranks, maximum);
    }
    else
#line 328 "SequencePathModule.cs"
    {
#line 329 "SequencePathModule.cs"
#line 331 "SequencePathModule.cs"
        int csharp2cuda_temp_10 = *(count);
        mathblocks_sequence_heap_sift_down(heap, csharp2cuda_temp_10, position, positions, ranks, maximum);
    }
}

#line 238 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_down(
    int* heap,
    int count,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 246 "SequencePathModule.cs"
{
#line 247 "SequencePathModule.cs"
    while (true)
    {
        if (!(true))
            break;
#line 248 "SequencePathModule.cs"
        {
#line 249 "SequencePathModule.cs"
            int left = csharp2cuda_i32_add(csharp2cuda_i32_mul(position, 2), 1);
#line 250 "SequencePathModule.cs"
            if (((left) >= (count)))
            {
#line 251 "SequencePathModule.cs"
                return;
            }
#line 252 "SequencePathModule.cs"
            int right = csharp2cuda_i32_add(left, 1);
#line 253 "SequencePathModule.cs"
            bool csharp2cuda_temp_0;
#line 253 "SequencePathModule.cs"
            if (((right) < (count)))
            {
#line 254 "SequencePathModule.cs"
                int csharp2cuda_temp_1 = (heap)[right];
#line 255 "SequencePathModule.cs"
                int csharp2cuda_temp_2 = (heap)[left];
#line 253 "SequencePathModule.cs"
                csharp2cuda_temp_0 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_1, csharp2cuda_temp_2, ranks, maximum);
            }
            else
            {
#line 253 "SequencePathModule.cs"
                csharp2cuda_temp_0 = false;
            }
#line 253 "SequencePathModule.cs"
            int csharp2cuda_temp_3;
#line 253 "SequencePathModule.cs"
            if (csharp2cuda_temp_0)
            {
#line 253 "SequencePathModule.cs"
                csharp2cuda_temp_3 = right;
            }
            else
            {
#line 253 "SequencePathModule.cs"
                csharp2cuda_temp_3 = left;
            }
#line 253 "SequencePathModule.cs"
            int selected = csharp2cuda_temp_3;
#line 260 "SequencePathModule.cs"
#line 261 "SequencePathModule.cs"
            int csharp2cuda_temp_4 = (heap)[selected];
#line 262 "SequencePathModule.cs"
            int csharp2cuda_temp_5 = (heap)[position];
#line 260 "SequencePathModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_4, csharp2cuda_temp_5, ranks, maximum);
            if ((!(csharp2cuda_temp_6)))
#line 265 "SequencePathModule.cs"
            {
#line 266 "SequencePathModule.cs"
                return;
            }
#line 268 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, selected, positions);
#line 269 "SequencePathModule.cs"
#line 269 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &(position);
            (*(csharp2cuda_temp_7) = selected);
        }
    }
}

#line 214 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_sift_up(
    int* heap,
    int position,
    int* positions,
    const int* ranks,
    bool maximum)
#line 221 "SequencePathModule.cs"
{
#line 222 "SequencePathModule.cs"
    while (true)
    {
        if (!(((position) > (0))))
            break;
#line 223 "SequencePathModule.cs"
        {
#line 224 "SequencePathModule.cs"
            int parent = csharp2cuda_i32_shr(csharp2cuda_i32_sub(position, 1), 1);
#line 225 "SequencePathModule.cs"
#line 226 "SequencePathModule.cs"
            int csharp2cuda_temp_0 = (heap)[position];
#line 227 "SequencePathModule.cs"
            int csharp2cuda_temp_1 = (heap)[parent];
#line 225 "SequencePathModule.cs"
            bool csharp2cuda_temp_2 = mathblocks_sequence_heap_precedes(csharp2cuda_temp_0, csharp2cuda_temp_1, ranks, maximum);
            if ((!(csharp2cuda_temp_2)))
#line 230 "SequencePathModule.cs"
            {
#line 231 "SequencePathModule.cs"
                break;
            }
#line 233 "SequencePathModule.cs"
            mathblocks_sequence_heap_swap(heap, position, parent, positions);
#line 234 "SequencePathModule.cs"
#line 234 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &(position);
            (*(csharp2cuda_temp_3) = parent);
        }
    }
}

#line 188 "SequencePathModule.cs"
__device__ void mathblocks_sequence_heap_swap(
    int* heap,
    int left,
    int right,
    int* positions)
#line 194 "SequencePathModule.cs"
{
#line 195 "SequencePathModule.cs"
    int value = (heap)[left];
#line 196 "SequencePathModule.cs"
#line 196 "SequencePathModule.cs"
    int* csharp2cuda_temp_0 = &((heap)[left]);
#line 196 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (heap)[right];
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 197 "SequencePathModule.cs"
#line 197 "SequencePathModule.cs"
    int* csharp2cuda_temp_2 = &((heap)[right]);
    (*(csharp2cuda_temp_2) = value);
#line 198 "SequencePathModule.cs"
#line 198 "SequencePathModule.cs"
    int csharp2cuda_temp_3 = (heap)[left];
#line 198 "SequencePathModule.cs"
    int* csharp2cuda_temp_4 = &((positions)[csharp2cuda_temp_3]);
    (*(csharp2cuda_temp_4) = left);
#line 199 "SequencePathModule.cs"
#line 199 "SequencePathModule.cs"
    int csharp2cuda_temp_5 = (heap)[right];
#line 199 "SequencePathModule.cs"
    int* csharp2cuda_temp_6 = &((positions)[csharp2cuda_temp_5]);
    (*(csharp2cuda_temp_6) = right);
}

#line 99 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_is_power_of_two(int value)
#line 101 "SequencePathModule.cs"
{
#line 102 "SequencePathModule.cs"
#line 102 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 102 "SequencePathModule.cs"
    if (((value) > (0)))
    {
#line 102 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
    }
    else
    {
#line 102 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 458 "SequencePathModule.cs"
__device__ double mathblocks_sequence_longest_run_value(
    const int* values,
    int count)
#line 462 "SequencePathModule.cs"
{
#line 463 "SequencePathModule.cs"
    int maximum = 0;
#line 464 "SequencePathModule.cs"
    int current = 0;
#line 465 "SequencePathModule.cs"
    {
#line 465 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 466 "SequencePathModule.cs"
            {
#line 467 "SequencePathModule.cs"
#line 467 "SequencePathModule.cs"
                int* csharp2cuda_temp_1 = &(current);
#line 467 "SequencePathModule.cs"
                bool csharp2cuda_temp_2 = (values)[index];
#line 467 "SequencePathModule.cs"
                int csharp2cuda_temp_3;
#line 467 "SequencePathModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 467 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = csharp2cuda_i32_add(current, 1);
                }
                else
                {
#line 467 "SequencePathModule.cs"
                    csharp2cuda_temp_3 = 0;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 468 "SequencePathModule.cs"
#line 468 "SequencePathModule.cs"
                int* csharp2cuda_temp_4 = &(maximum);
#line 468 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 468 "SequencePathModule.cs"
                if (((maximum) > (current)))
                {
#line 468 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = maximum;
                }
                else
                {
#line 468 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = current;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 465 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 470 "SequencePathModule.cs"
    return ((double)(maximum));
}

#line 88 "SequencePathModule.cs"
__device__ unsigned long long mathblocks_sequence_order_key(double value)
#line 90 "SequencePathModule.cs"
{
#line 91 "SequencePathModule.cs"
    unsigned long long bits = ((unsigned long long)(__double_as_longlong(value)));
#line 92 "SequencePathModule.cs"
    if (((value) == (0.0)))
    {
#line 93 "SequencePathModule.cs"
#line 93 "SequencePathModule.cs"
        unsigned long long* csharp2cuda_temp_0 = &(bits);
        (*(csharp2cuda_temp_0) = 0ull);
    }
#line 94 "SequencePathModule.cs"
#line 94 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_1;
#line 94 "SequencePathModule.cs"
    if (((((bits) & (9223372036854775808ull))) != (0ull)))
    {
#line 94 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (~(bits));
    }
    else
    {
#line 94 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((bits) ^ (9223372036854775808ull));
    }
    return csharp2cuda_temp_1;
}

#line 562 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 568 "SequencePathModule.cs"
{
#line 569 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 570 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 570 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 570 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 570 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 570 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 571 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 571 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 571 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 571 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 572 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 572 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 572 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 572 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 572 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 573 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 574 "SequencePathModule.cs"
    {
#line 575 "SequencePathModule.cs"
#line 575 "SequencePathModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 576 "SequencePathModule.cs"
#line 576 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 577 "SequencePathModule.cs"
#line 577 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 578 "SequencePathModule.cs"
#line 578 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 579 "SequencePathModule.cs"
#line 579 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 580 "SequencePathModule.cs"
#line 580 "SequencePathModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 580 "SequencePathModule.cs"
        bool csharp2cuda_temp_9;
#line 580 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 580 "SequencePathModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 580 "SequencePathModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 581 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 582 "SequencePathModule.cs"
#line 582 "SequencePathModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 582 "SequencePathModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 582 "SequencePathModule.cs"
            bool csharp2cuda_temp_12;
#line 582 "SequencePathModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 582 "SequencePathModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 582 "SequencePathModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 583 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 584 "SequencePathModule.cs"
#line 584 "SequencePathModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 584 "SequencePathModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 584 "SequencePathModule.cs"
            bool csharp2cuda_temp_15;
#line 584 "SequencePathModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 584 "SequencePathModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 584 "SequencePathModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 586 "SequencePathModule.cs"
    __syncthreads();
#line 587 "SequencePathModule.cs"
#line 587 "SequencePathModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 588 "SequencePathModule.cs"
        return;
    }
#line 590 "SequencePathModule.cs"
    double* csharp2cuda_temp_17;
#line 590 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 590 "SequencePathModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 590 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 590 "SequencePathModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 590 "SequencePathModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 591 "SequencePathModule.cs"
    double* csharp2cuda_temp_19;
#line 591 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 591 "SequencePathModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 591 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 591 "SequencePathModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 591 "SequencePathModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 592 "SequencePathModule.cs"
    int* csharp2cuda_temp_21;
#line 592 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 592 "SequencePathModule.cs"
        csharp2cuda_temp_21 = ((int*)(nullptr));
    }
    else
    {
#line 592 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_22 = (first)->data_pointer;
#line 592 "SequencePathModule.cs"
        csharp2cuda_temp_21 = ((int*)(csharp2cuda_temp_22));
    }
#line 592 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_21;
#line 593 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->data_pointer;
#line 593 "SequencePathModule.cs"
    double* result = ((double*)(csharp2cuda_temp_23));
#line 594 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_24 = (output)->scratch_pointer;
#line 594 "SequencePathModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_24));
#line 600 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 601 "SequencePathModule.cs"
    {
#line 602 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (first)->count;
#line 602 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (second)->count;
#line 602 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26), 1);
#line 603 "SequencePathModule.cs"
#line 603 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (first)->count;
#line 603 "SequencePathModule.cs"
        bool csharp2cuda_temp_28;
#line 603 "SequencePathModule.cs"
        if (((csharp2cuda_temp_27) > (0)))
        {
#line 603 "SequencePathModule.cs"
            int csharp2cuda_temp_29 = (second)->count;
#line 603 "SequencePathModule.cs"
            csharp2cuda_temp_28 = ((csharp2cuda_temp_29) > (0));
        }
        else
        {
#line 603 "SequencePathModule.cs"
            csharp2cuda_temp_28 = false;
        }
#line 603 "SequencePathModule.cs"
        bool csharp2cuda_temp_30;
#line 603 "SequencePathModule.cs"
        if (csharp2cuda_temp_28)
        {
#line 603 "SequencePathModule.cs"
            csharp2cuda_temp_30 = mathblocks_result_fits(output, ((long long)(convolution_count)));
        }
        else
        {
#line 603 "SequencePathModule.cs"
            csharp2cuda_temp_30 = false;
        }
        if (csharp2cuda_temp_30)
#line 604 "SequencePathModule.cs"
        {
#line 605 "SequencePathModule.cs"
            {
#line 605 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 606 "SequencePathModule.cs"
                    {
#line 607 "SequencePathModule.cs"
                        int csharp2cuda_temp_33 = (second)->count;
#line 607 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_33, 1));
#line 608 "SequencePathModule.cs"
                        int csharp2cuda_temp_34;
#line 608 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 608 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = low;
                        }
                        else
                        {
#line 608 "SequencePathModule.cs"
                            csharp2cuda_temp_34 = 0;
                        }
#line 608 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_34;
#line 609 "SequencePathModule.cs"
                        int csharp2cuda_temp_35 = (first)->count;
#line 609 "SequencePathModule.cs"
                        int csharp2cuda_temp_36;
#line 609 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_35, 1))))
                        {
#line 609 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = output_index;
                        }
                        else
                        {
#line 609 "SequencePathModule.cs"
                            int csharp2cuda_temp_37 = (first)->count;
#line 609 "SequencePathModule.cs"
                            csharp2cuda_temp_36 = csharp2cuda_i32_sub(csharp2cuda_temp_37, 1);
                        }
#line 609 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_36;
#line 610 "SequencePathModule.cs"
                        double sum = 0.0;
#line 611 "SequencePathModule.cs"
                        {
#line 611 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 612 "SequencePathModule.cs"
#line 612 "SequencePathModule.cs"
                                double* csharp2cuda_temp_39 = &(sum);
#line 612 "SequencePathModule.cs"
                                double csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 612 "SequencePathModule.cs"
                                double csharp2cuda_temp_41 = (a)[left];
#line 612 "SequencePathModule.cs"
                                double csharp2cuda_temp_42 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_39) = __dadd_rn(csharp2cuda_temp_40, __dmul_rn(csharp2cuda_temp_41, csharp2cuda_temp_42)));
#line 611 "SequencePathModule.cs"
                                int* csharp2cuda_temp_38 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                            }
                        }
#line 613 "SequencePathModule.cs"
#line 613 "SequencePathModule.cs"
                        double* csharp2cuda_temp_43 = &((result)[output_index]);
                        (*(csharp2cuda_temp_43) = sum);
                    }
#line 605 "SequencePathModule.cs"
                    int* csharp2cuda_temp_31 = &(output_index);
#line 605 "SequencePathModule.cs"
                    int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                    (*(csharp2cuda_temp_31) = csharp2cuda_i32_add(csharp2cuda_temp_32, blockDim.x));
                }
            }
        }
#line 616 "SequencePathModule.cs"
        __syncthreads();
    }
#line 619 "SequencePathModule.cs"
    switch (opcode)
    {
#line 621 "SequencePathModule.cs"
        case 0:
#line 622 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 623 "SequencePathModule.cs"
            {
#line 624 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (first)->count;
#line 624 "SequencePathModule.cs"
                int csharp2cuda_temp_45 = (second)->count;
#line 624 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_44, csharp2cuda_temp_45), 1);
#line 625 "SequencePathModule.cs"
#line 625 "SequencePathModule.cs"
                bool csharp2cuda_temp_46 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_46)))
                {
#line 626 "SequencePathModule.cs"
                    break;
                }
#line 627 "SequencePathModule.cs"
#line 627 "SequencePathModule.cs"
                int csharp2cuda_temp_47 = (first)->count;
#line 627 "SequencePathModule.cs"
                bool csharp2cuda_temp_48;
#line 627 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_47) <= (0))))
                {
#line 627 "SequencePathModule.cs"
                    int csharp2cuda_temp_49 = (second)->count;
#line 627 "SequencePathModule.cs"
                    csharp2cuda_temp_48 = ((csharp2cuda_temp_49) <= (0));
                }
                else
                {
#line 627 "SequencePathModule.cs"
                    csharp2cuda_temp_48 = true;
                }
                if (csharp2cuda_temp_48)
                {
#line 628 "SequencePathModule.cs"
#line 628 "SequencePathModule.cs"
                    int* csharp2cuda_temp_50 = &((output)->valid);
                    (*(csharp2cuda_temp_50) = 0);
                }
#line 632 "SequencePathModule.cs"
                bool finite = true;
#line 633 "SequencePathModule.cs"
                {
#line 633 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 633 "SequencePathModule.cs"
                        bool csharp2cuda_temp_52 = (output)->valid;
#line 633 "SequencePathModule.cs"
                        bool csharp2cuda_temp_53;
#line 633 "SequencePathModule.cs"
                        if (csharp2cuda_temp_52)
                        {
#line 633 "SequencePathModule.cs"
                            csharp2cuda_temp_53 = ((index) < (count));
                        }
                        else
                        {
#line 633 "SequencePathModule.cs"
                            csharp2cuda_temp_53 = false;
                        }
                        if (!(csharp2cuda_temp_53))
                            break;
#line 634 "SequencePathModule.cs"
#line 634 "SequencePathModule.cs"
                        double csharp2cuda_temp_54 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_54))))
                        {
#line 635 "SequencePathModule.cs"
#line 635 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_55 = &(finite);
                            (*(csharp2cuda_temp_55) = false);
                        }
#line 633 "SequencePathModule.cs"
                        int* csharp2cuda_temp_51 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_51));
                    }
                }
#line 636 "SequencePathModule.cs"
                if (finite)
                {
#line 637 "SequencePathModule.cs"
                    break;
                }
#line 638 "SequencePathModule.cs"
                {
#line 638 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 638 "SequencePathModule.cs"
                        bool csharp2cuda_temp_57 = (output)->valid;
#line 638 "SequencePathModule.cs"
                        bool csharp2cuda_temp_58;
#line 638 "SequencePathModule.cs"
                        if (csharp2cuda_temp_57)
                        {
#line 638 "SequencePathModule.cs"
                            csharp2cuda_temp_58 = ((index) < (count));
                        }
                        else
                        {
#line 638 "SequencePathModule.cs"
                            csharp2cuda_temp_58 = false;
                        }
                        if (!(csharp2cuda_temp_58))
                            break;
#line 639 "SequencePathModule.cs"
#line 639 "SequencePathModule.cs"
                        double* csharp2cuda_temp_59 = &((result)[index]);
                        (*(csharp2cuda_temp_59) = 0.0);
#line 638 "SequencePathModule.cs"
                        int* csharp2cuda_temp_56 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_56));
                    }
                }
#line 640 "SequencePathModule.cs"
                {
#line 640 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 640 "SequencePathModule.cs"
                        bool csharp2cuda_temp_61 = (output)->valid;
#line 640 "SequencePathModule.cs"
                        bool csharp2cuda_temp_62;
#line 640 "SequencePathModule.cs"
                        if (csharp2cuda_temp_61)
                        {
#line 640 "SequencePathModule.cs"
                            int csharp2cuda_temp_63 = (first)->count;
#line 640 "SequencePathModule.cs"
                            csharp2cuda_temp_62 = ((left) < (csharp2cuda_temp_63));
                        }
                        else
                        {
#line 640 "SequencePathModule.cs"
                            csharp2cuda_temp_62 = false;
                        }
                        if (!(csharp2cuda_temp_62))
                            break;
#line 641 "SequencePathModule.cs"
                        {
#line 642 "SequencePathModule.cs"
                            {
#line 642 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 642 "SequencePathModule.cs"
                                    int csharp2cuda_temp_65 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_65))))
                                        break;
#line 643 "SequencePathModule.cs"
                                    {
#line 644 "SequencePathModule.cs"
#line 644 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_66 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 644 "SequencePathModule.cs"
                                        double csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 644 "SequencePathModule.cs"
                                        double csharp2cuda_temp_68 = (a)[left];
#line 644 "SequencePathModule.cs"
                                        double csharp2cuda_temp_69 = (b)[right];
                                        (*(csharp2cuda_temp_66) = __dadd_rn(csharp2cuda_temp_67, __dmul_rn(csharp2cuda_temp_68, csharp2cuda_temp_69)));
#line 645 "SequencePathModule.cs"
#line 645 "SequencePathModule.cs"
                                        double csharp2cuda_temp_70 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_70))))
                                        {
#line 646 "SequencePathModule.cs"
#line 646 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_71 = &((output)->valid);
                                            (*(csharp2cuda_temp_71) = 0);
                                        }
                                    }
#line 642 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_64 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_64));
                                }
                            }
                        }
#line 640 "SequencePathModule.cs"
                        int* csharp2cuda_temp_60 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_60));
                    }
                }
            }
#line 650 "SequencePathModule.cs"
            break;
#line 651 "SequencePathModule.cs"
        case 1:
#line 652 "SequencePathModule.cs"
            {
#line 653 "SequencePathModule.cs"
                int lag = 0;
#line 654 "SequencePathModule.cs"
#line 654 "SequencePathModule.cs"
                double csharp2cuda_temp_72 = (second)->scalar_value;
#line 654 "SequencePathModule.cs"
                int* csharp2cuda_temp_73 = &(lag);
#line 654 "SequencePathModule.cs"
                bool csharp2cuda_temp_74 = mathblocks_sequence_positive_integer(csharp2cuda_temp_72, csharp2cuda_temp_73);
#line 654 "SequencePathModule.cs"
                bool csharp2cuda_temp_75;
#line 654 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_74))))
                {
#line 654 "SequencePathModule.cs"
                    int csharp2cuda_temp_76 = (first)->count;
#line 654 "SequencePathModule.cs"
                    csharp2cuda_temp_75 = ((lag) >= (csharp2cuda_temp_76));
                }
                else
                {
#line 654 "SequencePathModule.cs"
                    csharp2cuda_temp_75 = true;
                }
                if (csharp2cuda_temp_75)
#line 655 "SequencePathModule.cs"
                {
#line 656 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 656 "SequencePathModule.cs"
#line 656 "SequencePathModule.cs"
                        int* csharp2cuda_temp_77 = &((output)->valid);
                        (*(csharp2cuda_temp_77) = 0);
                    }
#line 657 "SequencePathModule.cs"
                    break;
                }
#line 659 "SequencePathModule.cs"
#line 659 "SequencePathModule.cs"
                int csharp2cuda_temp_78 = (first)->count;
#line 659 "SequencePathModule.cs"
                bool csharp2cuda_temp_79 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_78, lag));
                if ((!(csharp2cuda_temp_79)))
                {
#line 660 "SequencePathModule.cs"
                    break;
                }
#line 661 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 661 "SequencePathModule.cs"
#line 661 "SequencePathModule.cs"
                    double* csharp2cuda_temp_80 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_80) = ((double)(lag)));
                }
#line 662 "SequencePathModule.cs"
                __syncthreads();
#line 663 "SequencePathModule.cs"
                {
#line 663 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 663 "SequencePathModule.cs"
                        bool csharp2cuda_temp_83 = (output)->valid;
#line 663 "SequencePathModule.cs"
                        bool csharp2cuda_temp_84;
#line 663 "SequencePathModule.cs"
                        if (csharp2cuda_temp_83)
                        {
#line 663 "SequencePathModule.cs"
                            int csharp2cuda_temp_85 = (output)->count;
#line 663 "SequencePathModule.cs"
                            csharp2cuda_temp_84 = ((index) < (csharp2cuda_temp_85));
                        }
                        else
                        {
#line 663 "SequencePathModule.cs"
                            csharp2cuda_temp_84 = false;
                        }
                        if (!(csharp2cuda_temp_84))
                            break;
#line 664 "SequencePathModule.cs"
                        {
#line 665 "SequencePathModule.cs"
#line 665 "SequencePathModule.cs"
                            double* csharp2cuda_temp_86 = &((result)[index]);
#line 665 "SequencePathModule.cs"
                            double csharp2cuda_temp_87 = (a)[csharp2cuda_i32_add(index, lag)];
#line 665 "SequencePathModule.cs"
                            double csharp2cuda_temp_88 = (a)[index];
                            (*(csharp2cuda_temp_86) = __dsub_rn(csharp2cuda_temp_87, csharp2cuda_temp_88));
#line 666 "SequencePathModule.cs"
#line 666 "SequencePathModule.cs"
                            double csharp2cuda_temp_89 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_89))))
                            {
#line 666 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 663 "SequencePathModule.cs"
                        int* csharp2cuda_temp_81 = &(index);
#line 663 "SequencePathModule.cs"
                        int csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
                        (*(csharp2cuda_temp_81) = csharp2cuda_i32_add(csharp2cuda_temp_82, blockDim.x));
                    }
                }
#line 668 "SequencePathModule.cs"
                break;
            }
#line 670 "SequencePathModule.cs"
        case 2:
#line 671 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 672 "SequencePathModule.cs"
            {
#line 673 "SequencePathModule.cs"
                double alpha = (second)->scalar_value;
#line 674 "SequencePathModule.cs"
#line 674 "SequencePathModule.cs"
                int csharp2cuda_temp_90 = (first)->count;
#line 674 "SequencePathModule.cs"
                bool csharp2cuda_temp_91 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_90);
                if ((!(csharp2cuda_temp_91)))
                {
#line 675 "SequencePathModule.cs"
                    break;
                }
#line 676 "SequencePathModule.cs"
#line 676 "SequencePathModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 676 "SequencePathModule.cs"
                bool csharp2cuda_temp_93;
#line 676 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_92) <= (0))))
                {
#line 676 "SequencePathModule.cs"
                    bool csharp2cuda_temp_94;
#line 676 "SequencePathModule.cs"
                    if (((alpha) > (0.0)))
                    {
#line 676 "SequencePathModule.cs"
                        csharp2cuda_temp_94 = ((alpha) <= (1.0));
                    }
                    else
                    {
#line 676 "SequencePathModule.cs"
                        csharp2cuda_temp_94 = false;
                    }
#line 676 "SequencePathModule.cs"
                    csharp2cuda_temp_93 = (!(csharp2cuda_temp_94));
                }
                else
                {
#line 676 "SequencePathModule.cs"
                    csharp2cuda_temp_93 = true;
                }
                if (csharp2cuda_temp_93)
                {
#line 677 "SequencePathModule.cs"
#line 677 "SequencePathModule.cs"
                    int* csharp2cuda_temp_95 = &((output)->valid);
                    (*(csharp2cuda_temp_95) = 0);
                }
#line 678 "SequencePathModule.cs"
                if ((output)->valid)
#line 679 "SequencePathModule.cs"
                {
#line 680 "SequencePathModule.cs"
#line 680 "SequencePathModule.cs"
                    double* csharp2cuda_temp_96 = &((result)[0]);
#line 680 "SequencePathModule.cs"
                    double csharp2cuda_temp_97 = (a)[0];
                    (*(csharp2cuda_temp_96) = csharp2cuda_temp_97);
#line 681 "SequencePathModule.cs"
                    {
#line 681 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 681 "SequencePathModule.cs"
                            int csharp2cuda_temp_99 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_99))))
                                break;
#line 682 "SequencePathModule.cs"
                            {
#line 683 "SequencePathModule.cs"
#line 683 "SequencePathModule.cs"
                                double* csharp2cuda_temp_100 = &((result)[index]);
#line 683 "SequencePathModule.cs"
                                double csharp2cuda_temp_101 = (a)[index];
#line 683 "SequencePathModule.cs"
                                double csharp2cuda_temp_102 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_100) = __dadd_rn(__dmul_rn(alpha, csharp2cuda_temp_101), __dmul_rn(__dsub_rn(1.0, alpha), csharp2cuda_temp_102)));
#line 684 "SequencePathModule.cs"
#line 684 "SequencePathModule.cs"
                                double csharp2cuda_temp_103 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_103))))
                                {
#line 685 "SequencePathModule.cs"
#line 685 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_104 = &((output)->valid);
                                    (*(csharp2cuda_temp_104) = 0);
                                }
                            }
#line 681 "SequencePathModule.cs"
                            int* csharp2cuda_temp_98 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_98));
                        }
                    }
                }
            }
#line 689 "SequencePathModule.cs"
            break;
#line 690 "SequencePathModule.cs"
        case 3:
        case 6:
#line 692 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 693 "SequencePathModule.cs"
            {
#line 694 "SequencePathModule.cs"
                int width = 0;
#line 695 "SequencePathModule.cs"
#line 695 "SequencePathModule.cs"
                double csharp2cuda_temp_105 = (second)->scalar_value;
#line 695 "SequencePathModule.cs"
                int* csharp2cuda_temp_106 = &(width);
#line 695 "SequencePathModule.cs"
                bool csharp2cuda_temp_107 = mathblocks_sequence_positive_integer(csharp2cuda_temp_105, csharp2cuda_temp_106);
#line 695 "SequencePathModule.cs"
                bool csharp2cuda_temp_108;
#line 695 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_107))))
                {
#line 696 "SequencePathModule.cs"
                    int csharp2cuda_temp_109 = (first)->count;
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_108 = ((width) > (csharp2cuda_temp_109));
                }
                else
                {
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_108 = true;
                }
#line 695 "SequencePathModule.cs"
                bool csharp2cuda_temp_110;
#line 695 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_108))
                {
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_110 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 695 "SequencePathModule.cs"
                    csharp2cuda_temp_110 = true;
                }
                if (csharp2cuda_temp_110)
#line 697 "SequencePathModule.cs"
                {
#line 698 "SequencePathModule.cs"
#line 698 "SequencePathModule.cs"
                    int* csharp2cuda_temp_111 = &((output)->valid);
                    (*(csharp2cuda_temp_111) = 0);
                }
                else
#line 701 "SequencePathModule.cs"
                {
#line 702 "SequencePathModule.cs"
#line 702 "SequencePathModule.cs"
                    int csharp2cuda_temp_112 = (first)->count;
#line 702 "SequencePathModule.cs"
                    bool csharp2cuda_temp_113 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_112, width), 1));
                    if ((!(csharp2cuda_temp_113)))
                    {
#line 703 "SequencePathModule.cs"
                        break;
                    }
#line 704 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 705 "SequencePathModule.cs"
                    int head = 0;
#line 706 "SequencePathModule.cs"
                    int tail = 0;
#line 707 "SequencePathModule.cs"
                    {
#line 707 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 707 "SequencePathModule.cs"
                            int csharp2cuda_temp_115 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_115))))
                                break;
#line 708 "SequencePathModule.cs"
                            {
#line 709 "SequencePathModule.cs"
                                while (true)
                                {
#line 709 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_116;
#line 709 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 709 "SequencePathModule.cs"
                                        int csharp2cuda_temp_117 = (deque)[head];
#line 709 "SequencePathModule.cs"
                                        csharp2cuda_temp_116 = ((csharp2cuda_temp_117) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 709 "SequencePathModule.cs"
                                        csharp2cuda_temp_116 = false;
                                    }
                                    if (!(csharp2cuda_temp_116))
                                        break;
#line 710 "SequencePathModule.cs"
#line 710 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_118 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
                                }
#line 711 "SequencePathModule.cs"
                                while (true)
                                {
#line 711 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_119;
#line 711 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 711 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_120;
#line 711 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 712 "SequencePathModule.cs"
                                            int csharp2cuda_temp_121 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 712 "SequencePathModule.cs"
                                            double csharp2cuda_temp_122 = (a)[csharp2cuda_temp_121];
#line 712 "SequencePathModule.cs"
                                            double csharp2cuda_temp_123 = (a)[index];
#line 711 "SequencePathModule.cs"
                                            csharp2cuda_temp_120 = ((csharp2cuda_temp_122) >= (csharp2cuda_temp_123));
                                        }
                                        else
                                        {
#line 713 "SequencePathModule.cs"
                                            int csharp2cuda_temp_124 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 713 "SequencePathModule.cs"
                                            double csharp2cuda_temp_125 = (a)[csharp2cuda_temp_124];
#line 713 "SequencePathModule.cs"
                                            double csharp2cuda_temp_126 = (a)[index];
#line 711 "SequencePathModule.cs"
                                            csharp2cuda_temp_120 = ((csharp2cuda_temp_125) <= (csharp2cuda_temp_126));
                                        }
#line 711 "SequencePathModule.cs"
                                        csharp2cuda_temp_119 = csharp2cuda_temp_120;
                                    }
                                    else
                                    {
#line 711 "SequencePathModule.cs"
                                        csharp2cuda_temp_119 = false;
                                    }
                                    if (!(csharp2cuda_temp_119))
                                        break;
#line 714 "SequencePathModule.cs"
                                    {
#line 715 "SequencePathModule.cs"
#line 715 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_127 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_127));
                                    }
                                }
#line 717 "SequencePathModule.cs"
#line 717 "SequencePathModule.cs"
                                int* csharp2cuda_temp_128 = &(tail);
#line 717 "SequencePathModule.cs"
                                int csharp2cuda_temp_129 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_128));
#line 717 "SequencePathModule.cs"
                                int* csharp2cuda_temp_130 = &((deque)[csharp2cuda_temp_129]);
                                (*(csharp2cuda_temp_130) = index);
#line 718 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 719 "SequencePathModule.cs"
#line 719 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_131 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 719 "SequencePathModule.cs"
                                    int csharp2cuda_temp_132 = (deque)[head];
#line 719 "SequencePathModule.cs"
                                    double csharp2cuda_temp_133 = (a)[csharp2cuda_temp_132];
                                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_133);
                                }
                            }
#line 707 "SequencePathModule.cs"
                            int* csharp2cuda_temp_114 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
                        }
                    }
                }
            }
#line 723 "SequencePathModule.cs"
            break;
#line 724 "SequencePathModule.cs"
        case 4:
        case 9:
#line 726 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 727 "SequencePathModule.cs"
            {
#line 728 "SequencePathModule.cs"
                int width = 0;
#line 729 "SequencePathModule.cs"
#line 729 "SequencePathModule.cs"
                double csharp2cuda_temp_134 = (second)->scalar_value;
#line 729 "SequencePathModule.cs"
                int* csharp2cuda_temp_135 = &(width);
#line 729 "SequencePathModule.cs"
                bool csharp2cuda_temp_136 = mathblocks_sequence_positive_integer(csharp2cuda_temp_134, csharp2cuda_temp_135);
#line 729 "SequencePathModule.cs"
                bool csharp2cuda_temp_137;
#line 729 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_136))))
                {
#line 729 "SequencePathModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
#line 729 "SequencePathModule.cs"
                    csharp2cuda_temp_137 = ((width) > (csharp2cuda_temp_138));
                }
                else
                {
#line 729 "SequencePathModule.cs"
                    csharp2cuda_temp_137 = true;
                }
                if (csharp2cuda_temp_137)
#line 730 "SequencePathModule.cs"
                {
#line 731 "SequencePathModule.cs"
#line 731 "SequencePathModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
                }
                else
#line 734 "SequencePathModule.cs"
                {
#line 735 "SequencePathModule.cs"
#line 735 "SequencePathModule.cs"
                    int csharp2cuda_temp_140 = (first)->count;
#line 735 "SequencePathModule.cs"
                    bool csharp2cuda_temp_141 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_140, width), 1));
                    if ((!(csharp2cuda_temp_141)))
                    {
#line 736 "SequencePathModule.cs"
                        break;
                    }
#line 737 "SequencePathModule.cs"
#line 737 "SequencePathModule.cs"
                    int csharp2cuda_temp_142 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_142, width, result);
#line 738 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 739 "SequencePathModule.cs"
                    {
#line 740 "SequencePathModule.cs"
                        double scale = __ddiv_rn(1.0, ((double)(width)));
#line 741 "SequencePathModule.cs"
                        {
#line 741 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 741 "SequencePathModule.cs"
                                int csharp2cuda_temp_144 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_144))))
                                    break;
#line 742 "SequencePathModule.cs"
#line 742 "SequencePathModule.cs"
                                double* csharp2cuda_temp_145 = &((result)[index]);
#line 742 "SequencePathModule.cs"
                                double csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
                                (*(csharp2cuda_temp_145) = __dmul_rn(csharp2cuda_temp_146, scale));
#line 741 "SequencePathModule.cs"
                                int* csharp2cuda_temp_143 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                            }
                        }
                    }
#line 744 "SequencePathModule.cs"
                    {
#line 744 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 744 "SequencePathModule.cs"
                            int csharp2cuda_temp_148 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_148))))
                                break;
#line 745 "SequencePathModule.cs"
#line 745 "SequencePathModule.cs"
                            double csharp2cuda_temp_149 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_149))))
                            {
#line 745 "SequencePathModule.cs"
#line 745 "SequencePathModule.cs"
                                int* csharp2cuda_temp_150 = &((output)->valid);
                                (*(csharp2cuda_temp_150) = 0);
                            }
#line 744 "SequencePathModule.cs"
                            int* csharp2cuda_temp_147 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_147));
                        }
                    }
                }
            }
#line 748 "SequencePathModule.cs"
            break;
#line 749 "SequencePathModule.cs"
        case 5:
        case 7:
#line 751 "SequencePathModule.cs"
            {
#line 752 "SequencePathModule.cs"
                int width = 0;
#line 753 "SequencePathModule.cs"
                double csharp2cuda_temp_151;
#line 753 "SequencePathModule.cs"
                if (((opcode) == (5)))
                {
#line 753 "SequencePathModule.cs"
                    csharp2cuda_temp_151 = 0.5;
                }
                else
                {
#line 753 "SequencePathModule.cs"
                    csharp2cuda_temp_151 = (third)->scalar_value;
                }
#line 753 "SequencePathModule.cs"
                double probability = csharp2cuda_temp_151;
#line 754 "SequencePathModule.cs"
#line 754 "SequencePathModule.cs"
                double csharp2cuda_temp_152 = (second)->scalar_value;
#line 754 "SequencePathModule.cs"
                int* csharp2cuda_temp_153 = &(width);
#line 754 "SequencePathModule.cs"
                bool csharp2cuda_temp_154 = mathblocks_sequence_positive_integer(csharp2cuda_temp_152, csharp2cuda_temp_153);
#line 754 "SequencePathModule.cs"
                bool csharp2cuda_temp_155;
#line 754 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_154))))
                {
#line 755 "SequencePathModule.cs"
                    int csharp2cuda_temp_156 = (first)->count;
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_155 = ((width) > (csharp2cuda_temp_156));
                }
                else
                {
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_155 = true;
                }
#line 754 "SequencePathModule.cs"
                bool csharp2cuda_temp_157;
#line 754 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_155))
                {
#line 755 "SequencePathModule.cs"
                    bool csharp2cuda_temp_158;
#line 755 "SequencePathModule.cs"
                    if (((probability) >= (0.0)))
                    {
#line 755 "SequencePathModule.cs"
                        csharp2cuda_temp_158 = ((probability) <= (1.0));
                    }
                    else
                    {
#line 755 "SequencePathModule.cs"
                        csharp2cuda_temp_158 = false;
                    }
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_157 = (!(csharp2cuda_temp_158));
                }
                else
                {
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_157 = true;
                }
#line 754 "SequencePathModule.cs"
                bool csharp2cuda_temp_159;
#line 754 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_157))
                {
#line 756 "SequencePathModule.cs"
                    bool csharp2cuda_temp_160;
#line 756 "SequencePathModule.cs"
                    if (((width) > (1)))
                    {
#line 756 "SequencePathModule.cs"
                        csharp2cuda_temp_160 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 756 "SequencePathModule.cs"
                        csharp2cuda_temp_160 = false;
                    }
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_159 = csharp2cuda_temp_160;
                }
                else
                {
#line 754 "SequencePathModule.cs"
                    csharp2cuda_temp_159 = true;
                }
                if (csharp2cuda_temp_159)
#line 757 "SequencePathModule.cs"
                {
#line 758 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 758 "SequencePathModule.cs"
#line 758 "SequencePathModule.cs"
                        int* csharp2cuda_temp_161 = &((output)->valid);
                        (*(csharp2cuda_temp_161) = 0);
                    }
#line 759 "SequencePathModule.cs"
                    break;
                }
#line 761 "SequencePathModule.cs"
#line 761 "SequencePathModule.cs"
                int csharp2cuda_temp_162 = (first)->count;
#line 761 "SequencePathModule.cs"
                bool csharp2cuda_temp_163 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_162, width), 1));
                if ((!(csharp2cuda_temp_163)))
                {
#line 762 "SequencePathModule.cs"
                    break;
                }
#line 763 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 764 "SequencePathModule.cs"
                {
#line 766 "SequencePathModule.cs"
#line 766 "SequencePathModule.cs"
                    double* csharp2cuda_temp_164 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_164) = probability);
#line 767 "SequencePathModule.cs"
#line 767 "SequencePathModule.cs"
                    int* csharp2cuda_temp_165 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_165) = width);
                }
#line 769 "SequencePathModule.cs"
                __syncthreads();
#line 770 "SequencePathModule.cs"
                if (((width) == (1)))
#line 771 "SequencePathModule.cs"
                {
#line 772 "SequencePathModule.cs"
                    {
#line 772 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 772 "SequencePathModule.cs"
                            int csharp2cuda_temp_168 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_168))))
                                break;
#line 773 "SequencePathModule.cs"
#line 773 "SequencePathModule.cs"
                            double* csharp2cuda_temp_169 = &((result)[index]);
#line 773 "SequencePathModule.cs"
                            double csharp2cuda_temp_170 = (a)[index];
                            (*(csharp2cuda_temp_169) = csharp2cuda_temp_170);
#line 772 "SequencePathModule.cs"
                            int* csharp2cuda_temp_166 = &(index);
#line 772 "SequencePathModule.cs"
                            int csharp2cuda_temp_167 = *(csharp2cuda_temp_166);
                            (*(csharp2cuda_temp_166) = csharp2cuda_i32_add(csharp2cuda_temp_167, blockDim.x));
                        }
                    }
#line 774 "SequencePathModule.cs"
                    __syncthreads();
#line 775 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 776 "SequencePathModule.cs"
                    {
#line 777 "SequencePathModule.cs"
#line 777 "SequencePathModule.cs"
                        double* csharp2cuda_temp_171 = &((output)->scalar_value);
#line 777 "SequencePathModule.cs"
                        int csharp2cuda_temp_172 = (first)->count;
                        (*(csharp2cuda_temp_171) = ((double)(csharp2cuda_temp_172)));
#line 778 "SequencePathModule.cs"
#line 778 "SequencePathModule.cs"
                        int* csharp2cuda_temp_173 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_173) = 0);
                    }
#line 780 "SequencePathModule.cs"
                    break;
                }
#line 782 "SequencePathModule.cs"
#line 782 "SequencePathModule.cs"
                bool csharp2cuda_temp_174;
#line 782 "SequencePathModule.cs"
                if (!(((probability) == (0.0))))
                {
#line 782 "SequencePathModule.cs"
                    csharp2cuda_temp_174 = ((probability) == (1.0));
                }
                else
                {
#line 782 "SequencePathModule.cs"
                    csharp2cuda_temp_174 = true;
                }
                if (csharp2cuda_temp_174)
#line 783 "SequencePathModule.cs"
                {
#line 784 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 785 "SequencePathModule.cs"
                    {
#line 786 "SequencePathModule.cs"
#line 788 "SequencePathModule.cs"
                        int csharp2cuda_temp_175 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_175, width, result, ((int*)(scratch)), ((probability) == (0.0)));
#line 793 "SequencePathModule.cs"
#line 793 "SequencePathModule.cs"
                        double* csharp2cuda_temp_176 = &((output)->scalar_value);
#line 794 "SequencePathModule.cs"
                        int csharp2cuda_temp_177 = (first)->count;
#line 794 "SequencePathModule.cs"
                        int csharp2cuda_temp_178 = (output)->count;
                        (*(csharp2cuda_temp_176) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_177)), ((long long)(3))), ((long long)(csharp2cuda_temp_178))))));
#line 795 "SequencePathModule.cs"
#line 795 "SequencePathModule.cs"
                        int* csharp2cuda_temp_179 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_179) = 0);
                    }
#line 797 "SequencePathModule.cs"
                    __syncthreads();
#line 798 "SequencePathModule.cs"
                    break;
                }
#line 801 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 802 "SequencePathModule.cs"
#line 804 "SequencePathModule.cs"
                int csharp2cuda_temp_180 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_180, order_scratch, output);
#line 807 "SequencePathModule.cs"
#line 807 "SequencePathModule.cs"
                bool csharp2cuda_temp_181 = (output)->valid;
                if ((!(csharp2cuda_temp_181)))
                {
#line 808 "SequencePathModule.cs"
                    break;
                }
#line 809 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 810 "SequencePathModule.cs"
                int csharp2cuda_temp_182 = (first)->count;
#line 810 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_182);
#line 811 "SequencePathModule.cs"
                int csharp2cuda_temp_183 = (first)->count;
#line 811 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_183)));
#line 812 "SequencePathModule.cs"
                int csharp2cuda_temp_184 = (first)->count;
#line 812 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_184);
#line 813 "SequencePathModule.cs"
                int csharp2cuda_temp_185 = (first)->count;
#line 813 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_185);
#line 814 "SequencePathModule.cs"
                int csharp2cuda_temp_186 = (first)->count;
#line 814 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_186);
#line 815 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 816 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 817 "SequencePathModule.cs"
                int csharp2cuda_temp_187 = (first)->count;
#line 817 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_187);
#line 818 "SequencePathModule.cs"
                double quantile_position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(width, 1))));
#line 819 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floor(quantile_position));
#line 820 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceil(quantile_position));
#line 821 "SequencePathModule.cs"
                double weight = __dsub_rn(quantile_position, ((double)(lower_index)));
#line 823 "SequencePathModule.cs"
#line 823 "SequencePathModule.cs"
                int csharp2cuda_temp_188 = (output)->count;
                if (((csharp2cuda_temp_188) == (1)))
#line 824 "SequencePathModule.cs"
                {
#line 825 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 826 "SequencePathModule.cs"
                    {
#line 827 "SequencePathModule.cs"
                        int csharp2cuda_temp_189 = (first_indexes)[lower_index];
#line 827 "SequencePathModule.cs"
                        double lower_value = (a)[csharp2cuda_temp_189];
#line 828 "SequencePathModule.cs"
                        int csharp2cuda_temp_190 = (first_indexes)[upper_index];
#line 828 "SequencePathModule.cs"
                        double upper_value = (a)[csharp2cuda_temp_190];
#line 829 "SequencePathModule.cs"
#line 829 "SequencePathModule.cs"
                        double* csharp2cuda_temp_191 = &((result)[0]);
                        (*(csharp2cuda_temp_191) = __dadd_rn(__dmul_rn(lower_value, __dsub_rn(1.0, weight)), __dmul_rn(upper_value, weight)));
#line 830 "SequencePathModule.cs"
#line 830 "SequencePathModule.cs"
                        int* csharp2cuda_temp_192 = &((output)->valid);
#line 830 "SequencePathModule.cs"
                        double csharp2cuda_temp_193 = (result)[0];
                        (*(csharp2cuda_temp_192) = isfinite(csharp2cuda_temp_193));
#line 831 "SequencePathModule.cs"
#line 831 "SequencePathModule.cs"
                        double* csharp2cuda_temp_194 = &((output)->scalar_value);
#line 831 "SequencePathModule.cs"
                        int csharp2cuda_temp_195 = (first)->count;
                        (*(csharp2cuda_temp_194) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_195)), ((long long)(64))), ((long long)(2))))));
#line 832 "SequencePathModule.cs"
#line 832 "SequencePathModule.cs"
                        int* csharp2cuda_temp_196 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_196) = 64);
                    }
#line 834 "SequencePathModule.cs"
                    __syncthreads();
#line 835 "SequencePathModule.cs"
                    break;
                }
#line 838 "SequencePathModule.cs"
                {
#line 838 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 838 "SequencePathModule.cs"
                        int csharp2cuda_temp_199 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_199))))
                            break;
#line 839 "SequencePathModule.cs"
                        {
#line 840 "SequencePathModule.cs"
#line 840 "SequencePathModule.cs"
                            int* csharp2cuda_temp_200 = &((positions)[index]);
                            (*(csharp2cuda_temp_200) = csharp2cuda_i32_neg(1));
#line 841 "SequencePathModule.cs"
#line 841 "SequencePathModule.cs"
                            int* csharp2cuda_temp_201 = &((kinds)[index]);
                            (*(csharp2cuda_temp_201) = csharp2cuda_i32_neg(1));
                        }
#line 838 "SequencePathModule.cs"
                        int* csharp2cuda_temp_197 = &(index);
#line 838 "SequencePathModule.cs"
                        int csharp2cuda_temp_198 = *(csharp2cuda_temp_197);
                        (*(csharp2cuda_temp_197) = csharp2cuda_i32_add(csharp2cuda_temp_198, blockDim.x));
                    }
                }
#line 843 "SequencePathModule.cs"
                __syncthreads();
#line 844 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 845 "SequencePathModule.cs"
                {
#line 846 "SequencePathModule.cs"
                    int lower_count = 0;
#line 847 "SequencePathModule.cs"
                    int upper_count = 0;
#line 848 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 849 "SequencePathModule.cs"
                    {
#line 849 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 850 "SequencePathModule.cs"
                            {
#line 851 "SequencePathModule.cs"
#line 851 "SequencePathModule.cs"
                                bool csharp2cuda_temp_203;
#line 851 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 851 "SequencePathModule.cs"
                                    csharp2cuda_temp_203 = ((upper_count) == (0));
                                }
                                else
                                {
#line 851 "SequencePathModule.cs"
                                    csharp2cuda_temp_203 = false;
                                }
                                if (csharp2cuda_temp_203)
#line 852 "SequencePathModule.cs"
                                {
#line 853 "SequencePathModule.cs"
#line 855 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_204 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_204, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 863 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 864 "SequencePathModule.cs"
                                    {
#line 865 "SequencePathModule.cs"
#line 867 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_205 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_205, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 875 "SequencePathModule.cs"
#line 875 "SequencePathModule.cs"
                                        int csharp2cuda_temp_206 = (ranks)[index];
#line 875 "SequencePathModule.cs"
                                        int csharp2cuda_temp_207 = (lower_heap)[0];
#line 875 "SequencePathModule.cs"
                                        int csharp2cuda_temp_208 = (ranks)[csharp2cuda_temp_207];
                                        if (((csharp2cuda_temp_206) <= (csharp2cuda_temp_208)))
#line 876 "SequencePathModule.cs"
                                        {
#line 877 "SequencePathModule.cs"
#line 879 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_209 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_209, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 888 "SequencePathModule.cs"
                                        {
#line 889 "SequencePathModule.cs"
#line 891 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_210 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_210, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 899 "SequencePathModule.cs"
                                int csharp2cuda_temp_211;
#line 899 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 899 "SequencePathModule.cs"
                                    csharp2cuda_temp_211 = target_lower_count;
                                }
                                else
                                {
#line 899 "SequencePathModule.cs"
                                    csharp2cuda_temp_211 = csharp2cuda_i32_add(index, 1);
                                }
#line 899 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_211;
#line 902 "SequencePathModule.cs"
#line 904 "SequencePathModule.cs"
                                int* csharp2cuda_temp_212 = &(lower_count);
#line 906 "SequencePathModule.cs"
                                int* csharp2cuda_temp_213 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_212, upper_heap, csharp2cuda_temp_213, active_target, positions, kinds, ranks);
                            }
#line 849 "SequencePathModule.cs"
                            int* csharp2cuda_temp_202 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_202));
                        }
                    }
#line 912 "SequencePathModule.cs"
                    {
#line 912 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 912 "SequencePathModule.cs"
                            int csharp2cuda_temp_215 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_215))))
                                break;
#line 913 "SequencePathModule.cs"
                            {
#line 914 "SequencePathModule.cs"
                                int csharp2cuda_temp_216 = (lower_heap)[0];
#line 914 "SequencePathModule.cs"
                                double lower_value = (a)[csharp2cuda_temp_216];
#line 915 "SequencePathModule.cs"
                                double csharp2cuda_temp_217;
#line 915 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 915 "SequencePathModule.cs"
                                    csharp2cuda_temp_217 = lower_value;
                                }
                                else
                                {
#line 917 "SequencePathModule.cs"
                                    int csharp2cuda_temp_218 = (upper_heap)[0];
#line 915 "SequencePathModule.cs"
                                    csharp2cuda_temp_217 = (a)[csharp2cuda_temp_218];
                                }
#line 915 "SequencePathModule.cs"
                                double upper_value = csharp2cuda_temp_217;
#line 918 "SequencePathModule.cs"
#line 918 "SequencePathModule.cs"
                                double* csharp2cuda_temp_219 = &((result)[start]);
                                (*(csharp2cuda_temp_219) = __dadd_rn(__dmul_rn(lower_value, __dsub_rn(1.0, weight)), __dmul_rn(upper_value, weight)));
#line 919 "SequencePathModule.cs"
#line 919 "SequencePathModule.cs"
                                double csharp2cuda_temp_220 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_220))))
#line 920 "SequencePathModule.cs"
                                {
#line 921 "SequencePathModule.cs"
#line 921 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_221 = &((output)->valid);
                                    (*(csharp2cuda_temp_221) = 0);
#line 922 "SequencePathModule.cs"
                                    break;
                                }
#line 924 "SequencePathModule.cs"
#line 924 "SequencePathModule.cs"
                                int csharp2cuda_temp_222 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_222)))
                                {
#line 925 "SequencePathModule.cs"
                                    break;
                                }
#line 926 "SequencePathModule.cs"
                                int outgoing = start;
#line 927 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 928 "SequencePathModule.cs"
#line 928 "SequencePathModule.cs"
                                int csharp2cuda_temp_223 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_223) == (0)))
#line 929 "SequencePathModule.cs"
                                {
#line 930 "SequencePathModule.cs"
#line 932 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_224 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_224, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 940 "SequencePathModule.cs"
                                {
#line 941 "SequencePathModule.cs"
#line 943 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_225 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_225, outgoing, positions, kinds, ranks, false);
                                }
#line 950 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 951 "SequencePathModule.cs"
                                {
#line 952 "SequencePathModule.cs"
#line 954 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_226 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_226, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 962 "SequencePathModule.cs"
#line 962 "SequencePathModule.cs"
                                    int csharp2cuda_temp_227 = (ranks)[incoming];
#line 962 "SequencePathModule.cs"
                                    int csharp2cuda_temp_228 = (lower_heap)[0];
#line 962 "SequencePathModule.cs"
                                    int csharp2cuda_temp_229 = (ranks)[csharp2cuda_temp_228];
                                    if (((csharp2cuda_temp_227) <= (csharp2cuda_temp_229)))
#line 963 "SequencePathModule.cs"
                                    {
#line 964 "SequencePathModule.cs"
#line 966 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_230 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_230, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 975 "SequencePathModule.cs"
                                    {
#line 976 "SequencePathModule.cs"
#line 978 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_231 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_231, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 986 "SequencePathModule.cs"
#line 988 "SequencePathModule.cs"
                                int* csharp2cuda_temp_232 = &(lower_count);
#line 990 "SequencePathModule.cs"
                                int* csharp2cuda_temp_233 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_232, upper_heap, csharp2cuda_temp_233, target_lower_count, positions, kinds, ranks);
                            }
#line 912 "SequencePathModule.cs"
                            int* csharp2cuda_temp_214 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_214));
                        }
                    }
#line 996 "SequencePathModule.cs"
                    int heap_height = 1;
#line 997 "SequencePathModule.cs"
                    {
#line 997 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 998 "SequencePathModule.cs"
#line 998 "SequencePathModule.cs"
                            int* csharp2cuda_temp_235 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_235));
#line 997 "SequencePathModule.cs"
                            int* csharp2cuda_temp_234 = &(value);
                            (*(csharp2cuda_temp_234) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 1000 "SequencePathModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 999 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_236, width))))), ((long long)(heap_height)));
#line 1001 "SequencePathModule.cs"
                    int csharp2cuda_temp_237 = (output)->count;
#line 1001 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_237)), ((long long)(2)));
#line 1002 "SequencePathModule.cs"
#line 1002 "SequencePathModule.cs"
                    double* csharp2cuda_temp_238 = &((output)->scalar_value);
#line 1003 "SequencePathModule.cs"
                    int csharp2cuda_temp_239 = (first)->count;
                    (*(csharp2cuda_temp_238) = ((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_239)), ((long long)(64))), heap_bound), selection_bound))));
#line 1004 "SequencePathModule.cs"
#line 1004 "SequencePathModule.cs"
                    int* csharp2cuda_temp_240 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_240) = 64);
                }
#line 1006 "SequencePathModule.cs"
                __syncthreads();
#line 1007 "SequencePathModule.cs"
                break;
            }
#line 1009 "SequencePathModule.cs"
        case 8:
        case 10:
#line 1011 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1012 "SequencePathModule.cs"
            {
#line 1013 "SequencePathModule.cs"
                int width = 0;
#line 1014 "SequencePathModule.cs"
#line 1014 "SequencePathModule.cs"
                double csharp2cuda_temp_241 = (second)->scalar_value;
#line 1014 "SequencePathModule.cs"
                int* csharp2cuda_temp_242 = &(width);
#line 1014 "SequencePathModule.cs"
                bool csharp2cuda_temp_243 = mathblocks_sequence_positive_integer(csharp2cuda_temp_241, csharp2cuda_temp_242);
#line 1014 "SequencePathModule.cs"
                bool csharp2cuda_temp_244;
#line 1014 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_243))))
                {
#line 1014 "SequencePathModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
#line 1014 "SequencePathModule.cs"
                    csharp2cuda_temp_244 = ((width) > (csharp2cuda_temp_245));
                }
                else
                {
#line 1014 "SequencePathModule.cs"
                    csharp2cuda_temp_244 = true;
                }
                if (csharp2cuda_temp_244)
#line 1015 "SequencePathModule.cs"
                {
#line 1016 "SequencePathModule.cs"
#line 1016 "SequencePathModule.cs"
                    int* csharp2cuda_temp_246 = &((output)->valid);
                    (*(csharp2cuda_temp_246) = 0);
                }
                else
#line 1019 "SequencePathModule.cs"
                {
#line 1020 "SequencePathModule.cs"
#line 1020 "SequencePathModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
#line 1020 "SequencePathModule.cs"
                    bool csharp2cuda_temp_248 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_247, width), 1));
                    if ((!(csharp2cuda_temp_248)))
                    {
#line 1021 "SequencePathModule.cs"
                        break;
                    }
#line 1022 "SequencePathModule.cs"
                    {
#line 1022 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1022 "SequencePathModule.cs"
                            int csharp2cuda_temp_250 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_250))))
                                break;
#line 1023 "SequencePathModule.cs"
                            {
#line 1024 "SequencePathModule.cs"
                                double mean = 0.0;
#line 1025 "SequencePathModule.cs"
                                {
#line 1025 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1026 "SequencePathModule.cs"
#line 1026 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_252 = &(mean);
#line 1026 "SequencePathModule.cs"
                                        double csharp2cuda_temp_253 = *(csharp2cuda_temp_252);
#line 1026 "SequencePathModule.cs"
                                        double csharp2cuda_temp_254 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_252) = __dadd_rn(csharp2cuda_temp_253, csharp2cuda_temp_254));
#line 1025 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_251 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_251));
                                    }
                                }
#line 1027 "SequencePathModule.cs"
#line 1027 "SequencePathModule.cs"
                                double* csharp2cuda_temp_255 = &(mean);
#line 1027 "SequencePathModule.cs"
                                double csharp2cuda_temp_256 = *(csharp2cuda_temp_255);
                                (*(csharp2cuda_temp_255) = __ddiv_rn(csharp2cuda_temp_256, ((double)(width))));
#line 1028 "SequencePathModule.cs"
                                double sum_squares = 0.0;
#line 1029 "SequencePathModule.cs"
                                {
#line 1029 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1030 "SequencePathModule.cs"
                                        {
#line 1031 "SequencePathModule.cs"
                                            double csharp2cuda_temp_258 = (a)[csharp2cuda_i32_add(start, index)];
#line 1031 "SequencePathModule.cs"
                                            double difference = __dsub_rn(csharp2cuda_temp_258, mean);
#line 1032 "SequencePathModule.cs"
#line 1032 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_259 = &(sum_squares);
#line 1032 "SequencePathModule.cs"
                                            double csharp2cuda_temp_260 = *(csharp2cuda_temp_259);
                                            (*(csharp2cuda_temp_259) = __dadd_rn(csharp2cuda_temp_260, __dmul_rn(difference, difference)));
                                        }
#line 1029 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_257 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_257));
                                    }
                                }
#line 1034 "SequencePathModule.cs"
                                double csharp2cuda_temp_261 = __ddiv_rn(sum_squares, ((double)(width)));
#line 1034 "SequencePathModule.cs"
                                double deviation = mathblocks_square_root(csharp2cuda_temp_261);
#line 1035 "SequencePathModule.cs"
#line 1035 "SequencePathModule.cs"
                                double* csharp2cuda_temp_262 = &((result)[start]);
#line 1035 "SequencePathModule.cs"
                                double csharp2cuda_temp_263;
#line 1035 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 1035 "SequencePathModule.cs"
                                    csharp2cuda_temp_263 = deviation;
                                }
                                else
                                {
#line 1035 "SequencePathModule.cs"
                                    csharp2cuda_temp_263 = __dmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_262) = csharp2cuda_temp_263);
#line 1036 "SequencePathModule.cs"
#line 1036 "SequencePathModule.cs"
                                double csharp2cuda_temp_264 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_264))))
                                {
#line 1037 "SequencePathModule.cs"
#line 1037 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_265 = &((output)->valid);
                                    (*(csharp2cuda_temp_265) = 0);
                                }
                            }
#line 1022 "SequencePathModule.cs"
                            int* csharp2cuda_temp_249 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_249));
                        }
                    }
                }
            }
#line 1041 "SequencePathModule.cs"
            break;
#line 1042 "SequencePathModule.cs"
        case 11:
#line 1043 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1044 "SequencePathModule.cs"
            {
#line 1045 "SequencePathModule.cs"
#line 1045 "SequencePathModule.cs"
                int csharp2cuda_temp_266 = (first)->count;
#line 1045 "SequencePathModule.cs"
                bool csharp2cuda_temp_267 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_266);
                if ((!(csharp2cuda_temp_267)))
                {
#line 1046 "SequencePathModule.cs"
                    break;
                }
#line 1047 "SequencePathModule.cs"
#line 1047 "SequencePathModule.cs"
                int csharp2cuda_temp_268 = (first)->count;
#line 1047 "SequencePathModule.cs"
                bool csharp2cuda_temp_269;
#line 1047 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_268)))))
                {
#line 1047 "SequencePathModule.cs"
                    csharp2cuda_temp_269 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1047 "SequencePathModule.cs"
                    csharp2cuda_temp_269 = true;
                }
                if (csharp2cuda_temp_269)
#line 1048 "SequencePathModule.cs"
                {
#line 1049 "SequencePathModule.cs"
#line 1049 "SequencePathModule.cs"
                    int* csharp2cuda_temp_270 = &((output)->valid);
                    (*(csharp2cuda_temp_270) = 0);
                }
                else
#line 1052 "SequencePathModule.cs"
                {
#line 1053 "SequencePathModule.cs"
                    {
#line 1053 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1053 "SequencePathModule.cs"
                            int csharp2cuda_temp_272 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_272))))
                                break;
#line 1054 "SequencePathModule.cs"
#line 1054 "SequencePathModule.cs"
                            double* csharp2cuda_temp_273 = &((result)[index]);
#line 1054 "SequencePathModule.cs"
                            double csharp2cuda_temp_274 = (a)[index];
                            (*(csharp2cuda_temp_273) = csharp2cuda_temp_274);
#line 1053 "SequencePathModule.cs"
                            int* csharp2cuda_temp_271 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_271));
                        }
                    }
#line 1055 "SequencePathModule.cs"
                    int length = (first)->count;
#line 1056 "SequencePathModule.cs"
                    double scale = __ddiv_rn(1.0, mathblocks_square_root(2.0));
#line 1057 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 1058 "SequencePathModule.cs"
                        {
#line 1059 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 1060 "SequencePathModule.cs"
                            {
#line 1060 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 1061 "SequencePathModule.cs"
                                    {
#line 1062 "SequencePathModule.cs"
#line 1062 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_276 = &((scratch)[index]);
#line 1062 "SequencePathModule.cs"
                                        double csharp2cuda_temp_277 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1062 "SequencePathModule.cs"
                                        double csharp2cuda_temp_278 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_276) = __dmul_rn(__dadd_rn(csharp2cuda_temp_277, csharp2cuda_temp_278), scale));
#line 1063 "SequencePathModule.cs"
#line 1063 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_279 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 1063 "SequencePathModule.cs"
                                        double csharp2cuda_temp_280 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1063 "SequencePathModule.cs"
                                        double csharp2cuda_temp_281 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_279) = __dmul_rn(__dsub_rn(csharp2cuda_temp_280, csharp2cuda_temp_281), scale));
                                    }
#line 1060 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_275 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_275));
                                }
                            }
#line 1065 "SequencePathModule.cs"
                            {
#line 1065 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 1066 "SequencePathModule.cs"
#line 1066 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_283 = &((result)[index]);
#line 1066 "SequencePathModule.cs"
                                    double csharp2cuda_temp_284 = (scratch)[index];
                                    (*(csharp2cuda_temp_283) = csharp2cuda_temp_284);
#line 1065 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_282 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_282));
                                }
                            }
#line 1067 "SequencePathModule.cs"
#line 1067 "SequencePathModule.cs"
                            int* csharp2cuda_temp_285 = &(length);
                            (*(csharp2cuda_temp_285) = half);
                        }
                    }
#line 1069 "SequencePathModule.cs"
                    {
#line 1069 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1069 "SequencePathModule.cs"
                            int csharp2cuda_temp_287 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_287))))
                                break;
#line 1070 "SequencePathModule.cs"
#line 1070 "SequencePathModule.cs"
                            double csharp2cuda_temp_288 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_288))))
                            {
#line 1070 "SequencePathModule.cs"
#line 1070 "SequencePathModule.cs"
                                int* csharp2cuda_temp_289 = &((output)->valid);
                                (*(csharp2cuda_temp_289) = 0);
                            }
#line 1069 "SequencePathModule.cs"
                            int* csharp2cuda_temp_286 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_286));
                        }
                    }
                }
            }
#line 1073 "SequencePathModule.cs"
            break;
#line 1074 "SequencePathModule.cs"
        case 12:
#line 1075 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1076 "SequencePathModule.cs"
            {
#line 1077 "SequencePathModule.cs"
#line 1077 "SequencePathModule.cs"
                int csharp2cuda_temp_290 = (first)->count;
#line 1077 "SequencePathModule.cs"
                bool csharp2cuda_temp_291 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_290);
                if ((!(csharp2cuda_temp_291)))
                {
#line 1078 "SequencePathModule.cs"
                    break;
                }
#line 1079 "SequencePathModule.cs"
#line 1079 "SequencePathModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_292))))
#line 1080 "SequencePathModule.cs"
                {
#line 1081 "SequencePathModule.cs"
#line 1081 "SequencePathModule.cs"
                    int* csharp2cuda_temp_293 = &((output)->valid);
                    (*(csharp2cuda_temp_293) = 0);
                }
                else
#line 1084 "SequencePathModule.cs"
                {
#line 1085 "SequencePathModule.cs"
                    {
#line 1085 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1085 "SequencePathModule.cs"
                            int csharp2cuda_temp_295 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_295))))
                                break;
#line 1086 "SequencePathModule.cs"
#line 1086 "SequencePathModule.cs"
                            double* csharp2cuda_temp_296 = &((result)[index]);
#line 1086 "SequencePathModule.cs"
                            double csharp2cuda_temp_297 = (a)[index];
                            (*(csharp2cuda_temp_296) = csharp2cuda_temp_297);
#line 1085 "SequencePathModule.cs"
                            int* csharp2cuda_temp_294 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_294));
                        }
                    }
#line 1087 "SequencePathModule.cs"
                    {
#line 1087 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 1087 "SequencePathModule.cs"
                            int csharp2cuda_temp_300 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_300))))
                                break;
#line 1088 "SequencePathModule.cs"
                            {
#line 1089 "SequencePathModule.cs"
                                {
#line 1089 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 1089 "SequencePathModule.cs"
                                        int csharp2cuda_temp_303 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_303))))
                                            break;
#line 1090 "SequencePathModule.cs"
                                        {
#line 1091 "SequencePathModule.cs"
                                            {
#line 1091 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 1092 "SequencePathModule.cs"
                                                    {
#line 1093 "SequencePathModule.cs"
                                                        double left = (result)[csharp2cuda_i32_add(start, offset)];
#line 1094 "SequencePathModule.cs"
                                                        double right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 1095 "SequencePathModule.cs"
#line 1095 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_305 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_305) = __dadd_rn(left, right));
#line 1096 "SequencePathModule.cs"
#line 1096 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_306 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_306) = __dsub_rn(left, right));
                                                    }
#line 1091 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_304 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_304));
                                                }
                                            }
                                        }
#line 1089 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_301 = &(start);
#line 1089 "SequencePathModule.cs"
                                        int csharp2cuda_temp_302 = *(csharp2cuda_temp_301);
                                        (*(csharp2cuda_temp_301) = csharp2cuda_i32_add(csharp2cuda_temp_302, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 1087 "SequencePathModule.cs"
                            int* csharp2cuda_temp_298 = &(width);
#line 1087 "SequencePathModule.cs"
                            int csharp2cuda_temp_299 = *(csharp2cuda_temp_298);
                            (*(csharp2cuda_temp_298) = csharp2cuda_i32_mul(csharp2cuda_temp_299, 2));
                        }
                    }
#line 1100 "SequencePathModule.cs"
                    int csharp2cuda_temp_307 = (first)->count;
#line 1100 "SequencePathModule.cs"
                    double scale = __ddiv_rn(1.0, mathblocks_square_root(((double)(csharp2cuda_temp_307))));
#line 1101 "SequencePathModule.cs"
                    {
#line 1101 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1101 "SequencePathModule.cs"
                            int csharp2cuda_temp_309 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_309))))
                                break;
#line 1102 "SequencePathModule.cs"
                            {
#line 1103 "SequencePathModule.cs"
#line 1103 "SequencePathModule.cs"
                                double* csharp2cuda_temp_310 = &((result)[index]);
#line 1103 "SequencePathModule.cs"
                                double csharp2cuda_temp_311 = *(csharp2cuda_temp_310);
                                (*(csharp2cuda_temp_310) = __dmul_rn(csharp2cuda_temp_311, scale));
#line 1104 "SequencePathModule.cs"
#line 1104 "SequencePathModule.cs"
                                double csharp2cuda_temp_312 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_312))))
                                {
#line 1104 "SequencePathModule.cs"
#line 1104 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_313 = &((output)->valid);
                                    (*(csharp2cuda_temp_313) = 0);
                                }
                            }
#line 1101 "SequencePathModule.cs"
                            int* csharp2cuda_temp_308 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_308));
                        }
                    }
                }
            }
#line 1108 "SequencePathModule.cs"
            break;
#line 1109 "SequencePathModule.cs"
        case 13:
#line 1110 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1111 "SequencePathModule.cs"
            {
#line 1112 "SequencePathModule.cs"
#line 1112 "SequencePathModule.cs"
                int csharp2cuda_temp_314 = (first)->count;
#line 1112 "SequencePathModule.cs"
                bool csharp2cuda_temp_315 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_314);
                if ((!(csharp2cuda_temp_315)))
                {
#line 1113 "SequencePathModule.cs"
                    break;
                }
#line 1114 "SequencePathModule.cs"
                double sum = 0.0;
#line 1115 "SequencePathModule.cs"
                {
#line 1115 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1115 "SequencePathModule.cs"
                        int csharp2cuda_temp_317 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_317))))
                            break;
#line 1116 "SequencePathModule.cs"
                        {
#line 1117 "SequencePathModule.cs"
#line 1117 "SequencePathModule.cs"
                            double* csharp2cuda_temp_318 = &(sum);
#line 1117 "SequencePathModule.cs"
                            double csharp2cuda_temp_319 = *(csharp2cuda_temp_318);
#line 1117 "SequencePathModule.cs"
                            double csharp2cuda_temp_320 = (a)[index];
#line 1117 "SequencePathModule.cs"
                            double csharp2cuda_temp_321 = (second)->scalar_value;
                            (*(csharp2cuda_temp_318) = __dadd_rn(csharp2cuda_temp_319, __dsub_rn(csharp2cuda_temp_320, csharp2cuda_temp_321)));
#line 1118 "SequencePathModule.cs"
#line 1118 "SequencePathModule.cs"
                            double* csharp2cuda_temp_322 = &((result)[index]);
                            (*(csharp2cuda_temp_322) = sum);
#line 1119 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 1120 "SequencePathModule.cs"
#line 1120 "SequencePathModule.cs"
                                int* csharp2cuda_temp_323 = &((output)->valid);
                                (*(csharp2cuda_temp_323) = 0);
                            }
                        }
#line 1115 "SequencePathModule.cs"
                        int* csharp2cuda_temp_316 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_316));
                    }
                }
            }
#line 1123 "SequencePathModule.cs"
            break;
#line 1124 "SequencePathModule.cs"
        case 14:
#line 1125 "SequencePathModule.cs"
            {
#line 1126 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 1127 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 1128 "SequencePathModule.cs"
#line 1128 "SequencePathModule.cs"
                bool csharp2cuda_temp_324;
#line 1128 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 1128 "SequencePathModule.cs"
                    csharp2cuda_temp_324 = ((columns_count) <= (0));
                }
                else
                {
#line 1128 "SequencePathModule.cs"
                    csharp2cuda_temp_324 = true;
                }
#line 1128 "SequencePathModule.cs"
                bool csharp2cuda_temp_325;
#line 1128 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_324))
                {
#line 1128 "SequencePathModule.cs"
                    csharp2cuda_temp_325 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1128 "SequencePathModule.cs"
                    csharp2cuda_temp_325 = true;
                }
                if (csharp2cuda_temp_325)
#line 1129 "SequencePathModule.cs"
                {
#line 1130 "SequencePathModule.cs"
                    __syncthreads();
#line 1131 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1132 "SequencePathModule.cs"
#line 1132 "SequencePathModule.cs"
                        int* csharp2cuda_temp_326 = &((output)->valid);
                        (*(csharp2cuda_temp_326) = 0);
                    }
#line 1133 "SequencePathModule.cs"
                    break;
                }
#line 1136 "SequencePathModule.cs"
                double* diagonal_even = scratch;
#line 1137 "SequencePathModule.cs"
                double* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 1138 "SequencePathModule.cs"
                {
#line 1138 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 1139 "SequencePathModule.cs"
                        {
#line 1140 "SequencePathModule.cs"
                            double* csharp2cuda_temp_328;
#line 1140 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1140 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = diagonal_even;
                            }
                            else
                            {
#line 1140 "SequencePathModule.cs"
                                csharp2cuda_temp_328 = diagonal_odd;
                            }
#line 1140 "SequencePathModule.cs"
                            double* older = csharp2cuda_temp_328;
#line 1141 "SequencePathModule.cs"
                            double* csharp2cuda_temp_329;
#line 1141 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1141 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = diagonal_odd;
                            }
                            else
                            {
#line 1141 "SequencePathModule.cs"
                                csharp2cuda_temp_329 = diagonal_even;
                            }
#line 1141 "SequencePathModule.cs"
                            double* newer = csharp2cuda_temp_329;
#line 1142 "SequencePathModule.cs"
                            int csharp2cuda_temp_330;
#line 1142 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 1142 "SequencePathModule.cs"
                                csharp2cuda_temp_330 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 1142 "SequencePathModule.cs"
                                csharp2cuda_temp_330 = 1;
                            }
#line 1142 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_330;
#line 1143 "SequencePathModule.cs"
                            int csharp2cuda_temp_331;
#line 1143 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 1143 "SequencePathModule.cs"
                                csharp2cuda_temp_331 = columns_count;
                            }
                            else
                            {
#line 1143 "SequencePathModule.cs"
                                csharp2cuda_temp_331 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 1143 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_331;
#line 1144 "SequencePathModule.cs"
                            {
#line 1144 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 1145 "SequencePathModule.cs"
                                    {
#line 1146 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 1147 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 1148 "SequencePathModule.cs"
                                        double value = 0.0;
#line 1149 "SequencePathModule.cs"
                                        if (active)
#line 1150 "SequencePathModule.cs"
                                        {
#line 1151 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 1152 "SequencePathModule.cs"
                                            double csharp2cuda_temp_334;
#line 1152 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 1152 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1152 "SequencePathModule.cs"
                                                csharp2cuda_temp_334 = (newer)[right];
                                            }
#line 1152 "SequencePathModule.cs"
                                            double above = csharp2cuda_temp_334;
#line 1153 "SequencePathModule.cs"
                                            double csharp2cuda_temp_335;
#line 1153 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 1153 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1153 "SequencePathModule.cs"
                                                csharp2cuda_temp_335 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1153 "SequencePathModule.cs"
                                            double before = csharp2cuda_temp_335;
#line 1154 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_336;
#line 1154 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 1154 "SequencePathModule.cs"
                                                csharp2cuda_temp_336 = ((right) == (1));
                                            }
                                            else
                                            {
#line 1154 "SequencePathModule.cs"
                                                csharp2cuda_temp_336 = true;
                                            }
#line 1154 "SequencePathModule.cs"
                                            double csharp2cuda_temp_337;
#line 1154 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_336)
                                            {
#line 1155 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_338;
#line 1155 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 1155 "SequencePathModule.cs"
                                                    csharp2cuda_temp_338 = ((right) == (1));
                                                }
                                                else
                                                {
#line 1155 "SequencePathModule.cs"
                                                    csharp2cuda_temp_338 = false;
                                                }
#line 1155 "SequencePathModule.cs"
                                                double csharp2cuda_temp_339;
#line 1155 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_338)
                                                {
#line 1155 "SequencePathModule.cs"
                                                    csharp2cuda_temp_339 = 0.0;
                                                }
                                                else
                                                {
#line 1155 "SequencePathModule.cs"
                                                    csharp2cuda_temp_339 = mathblocks_positive_infinity();
                                                }
#line 1154 "SequencePathModule.cs"
                                                csharp2cuda_temp_337 = csharp2cuda_temp_339;
                                            }
                                            else
                                            {
#line 1154 "SequencePathModule.cs"
                                                csharp2cuda_temp_337 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1154 "SequencePathModule.cs"
                                            double corner = csharp2cuda_temp_337;
#line 1157 "SequencePathModule.cs"
                                            double csharp2cuda_temp_340;
#line 1157 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 1157 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = above;
                                            }
                                            else
                                            {
#line 1157 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = before;
                                            }
#line 1157 "SequencePathModule.cs"
                                            double minimum = csharp2cuda_temp_340;
#line 1158 "SequencePathModule.cs"
#line 1158 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_341 = &(minimum);
#line 1158 "SequencePathModule.cs"
                                            double csharp2cuda_temp_342;
#line 1158 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 1158 "SequencePathModule.cs"
                                                csharp2cuda_temp_342 = minimum;
                                            }
                                            else
                                            {
#line 1158 "SequencePathModule.cs"
                                                csharp2cuda_temp_342 = corner;
                                            }
                                            (*(csharp2cuda_temp_341) = csharp2cuda_temp_342);
#line 1159 "SequencePathModule.cs"
#line 1159 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_343 = &(value);
#line 1159 "SequencePathModule.cs"
                                            double csharp2cuda_temp_344 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 1159 "SequencePathModule.cs"
                                            double csharp2cuda_temp_345 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_343) = __dadd_rn(fabs(__dsub_rn(csharp2cuda_temp_344, csharp2cuda_temp_345)), minimum));
                                        }
#line 1161 "SequencePathModule.cs"
                                        __syncthreads();
#line 1162 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 1163 "SequencePathModule.cs"
#line 1163 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_346 = &((older)[right]);
                                            (*(csharp2cuda_temp_346) = value);
                                        }
#line 1164 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 1144 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_332 = &(top);
#line 1144 "SequencePathModule.cs"
                                    int csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
                                    (*(csharp2cuda_temp_332) = csharp2cuda_i32_sub(csharp2cuda_temp_333, blockDim.x));
                                }
                            }
                        }
#line 1138 "SequencePathModule.cs"
                        int* csharp2cuda_temp_327 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_327));
                    }
                }
#line 1168 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1169 "SequencePathModule.cs"
                {
#line 1170 "SequencePathModule.cs"
                    double* csharp2cuda_temp_347;
#line 1170 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 1170 "SequencePathModule.cs"
                        csharp2cuda_temp_347 = diagonal_even;
                    }
                    else
                    {
#line 1170 "SequencePathModule.cs"
                        csharp2cuda_temp_347 = diagonal_odd;
                    }
#line 1170 "SequencePathModule.cs"
                    double* last = csharp2cuda_temp_347;
#line 1171 "SequencePathModule.cs"
#line 1171 "SequencePathModule.cs"
                    double* csharp2cuda_temp_348 = &((output)->scalar_value);
#line 1171 "SequencePathModule.cs"
                    double csharp2cuda_temp_349 = (last)[columns_count];
                    (*(csharp2cuda_temp_348) = csharp2cuda_temp_349);
#line 1172 "SequencePathModule.cs"
#line 1172 "SequencePathModule.cs"
                    double csharp2cuda_temp_350 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_350))))
                    {
#line 1173 "SequencePathModule.cs"
#line 1173 "SequencePathModule.cs"
                        int* csharp2cuda_temp_351 = &((output)->valid);
                        (*(csharp2cuda_temp_351) = 0);
                    }
                }
            }
#line 1176 "SequencePathModule.cs"
            break;
#line 1177 "SequencePathModule.cs"
        case 15:
#line 1178 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1179 "SequencePathModule.cs"
            {
#line 1180 "SequencePathModule.cs"
#line 1180 "SequencePathModule.cs"
                double* csharp2cuda_temp_352 = &((output)->scalar_value);
#line 1182 "SequencePathModule.cs"
                int csharp2cuda_temp_353 = (first)->count;
#line 1183 "SequencePathModule.cs"
                double csharp2cuda_temp_354 = (second)->scalar_value;
#line 1184 "SequencePathModule.cs"
                int csharp2cuda_temp_355 = (third)->boolean_value;
#line 1180 "SequencePathModule.cs"
                double csharp2cuda_temp_356 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_353, csharp2cuda_temp_354, ((csharp2cuda_temp_355) != (0)));
                (*(csharp2cuda_temp_352) = csharp2cuda_temp_356);
            }
#line 1186 "SequencePathModule.cs"
            break;
#line 1187 "SequencePathModule.cs"
        case 16:
#line 1188 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1189 "SequencePathModule.cs"
            {
#line 1190 "SequencePathModule.cs"
                double lower = (second)->scalar_value;
#line 1191 "SequencePathModule.cs"
                double upper = (third)->scalar_value;
#line 1192 "SequencePathModule.cs"
#line 1192 "SequencePathModule.cs"
                int csharp2cuda_temp_357 = (first)->count;
#line 1192 "SequencePathModule.cs"
                bool csharp2cuda_temp_358 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_357);
                if ((!(csharp2cuda_temp_358)))
                {
#line 1193 "SequencePathModule.cs"
                    break;
                }
#line 1194 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1195 "SequencePathModule.cs"
                {
#line 1196 "SequencePathModule.cs"
#line 1196 "SequencePathModule.cs"
                    int* csharp2cuda_temp_359 = &((output)->valid);
                    (*(csharp2cuda_temp_359) = 0);
                }
                else
#line 1199 "SequencePathModule.cs"
                {
#line 1200 "SequencePathModule.cs"
                    double state = 0.0;
#line 1201 "SequencePathModule.cs"
                    {
#line 1201 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1201 "SequencePathModule.cs"
                            int csharp2cuda_temp_361 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_361))))
                                break;
#line 1202 "SequencePathModule.cs"
                            {
#line 1203 "SequencePathModule.cs"
#line 1203 "SequencePathModule.cs"
                                double csharp2cuda_temp_362 = (a)[index];
                                if (((csharp2cuda_temp_362) >= (upper)))
                                {
#line 1204 "SequencePathModule.cs"
#line 1204 "SequencePathModule.cs"
                                    double* csharp2cuda_temp_363 = &(state);
                                    (*(csharp2cuda_temp_363) = 1.0);
                                }
                                else
                                {
#line 1205 "SequencePathModule.cs"
#line 1205 "SequencePathModule.cs"
                                    double csharp2cuda_temp_364 = (a)[index];
                                    if (((csharp2cuda_temp_364) <= (lower)))
                                    {
#line 1206 "SequencePathModule.cs"
#line 1206 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_365 = &(state);
                                        (*(csharp2cuda_temp_365) = (-(1.0)));
                                    }
                                }
#line 1207 "SequencePathModule.cs"
#line 1207 "SequencePathModule.cs"
                                double* csharp2cuda_temp_366 = &((result)[index]);
                                (*(csharp2cuda_temp_366) = state);
                            }
#line 1201 "SequencePathModule.cs"
                            int* csharp2cuda_temp_360 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_360));
                        }
                    }
                }
            }
#line 1211 "SequencePathModule.cs"
            break;
#line 1212 "SequencePathModule.cs"
        case 17:
#line 1213 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1214 "SequencePathModule.cs"
            {
#line 1215 "SequencePathModule.cs"
                int csharp2cuda_temp_367 = (first)->count;
#line 1215 "SequencePathModule.cs"
                int csharp2cuda_temp_368;
#line 1215 "SequencePathModule.cs"
                if (((csharp2cuda_temp_367) == (0)))
                {
#line 1215 "SequencePathModule.cs"
                    csharp2cuda_temp_368 = 0;
                }
                else
                {
#line 1215 "SequencePathModule.cs"
                    int csharp2cuda_temp_369 = (first)->count;
#line 1215 "SequencePathModule.cs"
                    csharp2cuda_temp_368 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_369), 1);
                }
#line 1215 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_368;
#line 1216 "SequencePathModule.cs"
#line 1216 "SequencePathModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_370)))
                {
#line 1217 "SequencePathModule.cs"
                    break;
                }
#line 1218 "SequencePathModule.cs"
#line 1218 "SequencePathModule.cs"
                int csharp2cuda_temp_371 = (first)->count;
                if (((csharp2cuda_temp_371) <= (0)))
#line 1219 "SequencePathModule.cs"
                {
#line 1220 "SequencePathModule.cs"
#line 1220 "SequencePathModule.cs"
                    int* csharp2cuda_temp_372 = &((output)->valid);
                    (*(csharp2cuda_temp_372) = 0);
                }
                else
#line 1223 "SequencePathModule.cs"
                {
#line 1224 "SequencePathModule.cs"
#line 1224 "SequencePathModule.cs"
                    double* csharp2cuda_temp_373 = &((result)[0]);
#line 1224 "SequencePathModule.cs"
                    double csharp2cuda_temp_374 = (a)[0];
                    (*(csharp2cuda_temp_373) = csharp2cuda_temp_374);
#line 1225 "SequencePathModule.cs"
#line 1225 "SequencePathModule.cs"
                    double* csharp2cuda_temp_375 = &((result)[1]);
#line 1225 "SequencePathModule.cs"
                    double csharp2cuda_temp_376 = (a)[0];
                    (*(csharp2cuda_temp_375) = csharp2cuda_temp_376);
#line 1226 "SequencePathModule.cs"
                    int row = 0;
#line 1227 "SequencePathModule.cs"
                    {
#line 1227 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1227 "SequencePathModule.cs"
                            int csharp2cuda_temp_378 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_378))))
                                break;
#line 1228 "SequencePathModule.cs"
                            {
#line 1229 "SequencePathModule.cs"
#line 1229 "SequencePathModule.cs"
                                int* csharp2cuda_temp_379 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_379));
#line 1230 "SequencePathModule.cs"
#line 1230 "SequencePathModule.cs"
                                double* csharp2cuda_temp_380 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1230 "SequencePathModule.cs"
                                double csharp2cuda_temp_381 = (a)[index];
                                (*(csharp2cuda_temp_380) = csharp2cuda_temp_381);
#line 1231 "SequencePathModule.cs"
#line 1231 "SequencePathModule.cs"
                                double* csharp2cuda_temp_382 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1231 "SequencePathModule.cs"
                                double csharp2cuda_temp_383 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_382) = csharp2cuda_temp_383);
#line 1232 "SequencePathModule.cs"
#line 1232 "SequencePathModule.cs"
                                int* csharp2cuda_temp_384 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_384));
#line 1233 "SequencePathModule.cs"
#line 1233 "SequencePathModule.cs"
                                double* csharp2cuda_temp_385 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1233 "SequencePathModule.cs"
                                double csharp2cuda_temp_386 = (a)[index];
                                (*(csharp2cuda_temp_385) = csharp2cuda_temp_386);
#line 1234 "SequencePathModule.cs"
#line 1234 "SequencePathModule.cs"
                                double* csharp2cuda_temp_387 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1234 "SequencePathModule.cs"
                                double csharp2cuda_temp_388 = (a)[index];
                                (*(csharp2cuda_temp_387) = csharp2cuda_temp_388);
                            }
#line 1227 "SequencePathModule.cs"
                            int* csharp2cuda_temp_377 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_377));
                        }
                    }
                }
            }
#line 1238 "SequencePathModule.cs"
            break;
#line 1239 "SequencePathModule.cs"
        case 18:
#line 1240 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1241 "SequencePathModule.cs"
#line 1241 "SequencePathModule.cs"
                double* csharp2cuda_temp_389 = &((output)->scalar_value);
#line 1241 "SequencePathModule.cs"
                int csharp2cuda_temp_390 = (first)->count;
#line 1241 "SequencePathModule.cs"
                double csharp2cuda_temp_391 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_390);
                (*(csharp2cuda_temp_389) = csharp2cuda_temp_391);
            }
#line 1242 "SequencePathModule.cs"
            break;
#line 1243 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1245 "SequencePathModule.cs"
#line 1245 "SequencePathModule.cs"
            bool csharp2cuda_temp_392;
#line 1245 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1246 "SequencePathModule.cs"
                int csharp2cuda_temp_393 = (first)->count;
#line 1246 "SequencePathModule.cs"
                double* csharp2cuda_temp_394 = &((output)->scalar_value);
#line 1246 "SequencePathModule.cs"
                bool csharp2cuda_temp_395 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_393, ((opcode) == (20)), csharp2cuda_temp_394);
#line 1245 "SequencePathModule.cs"
                csharp2cuda_temp_392 = (!(csharp2cuda_temp_395));
            }
            else
            {
#line 1245 "SequencePathModule.cs"
                csharp2cuda_temp_392 = false;
            }
            if (csharp2cuda_temp_392)
            {
#line 1247 "SequencePathModule.cs"
#line 1247 "SequencePathModule.cs"
                int* csharp2cuda_temp_396 = &((output)->valid);
                (*(csharp2cuda_temp_396) = 0);
            }
#line 1248 "SequencePathModule.cs"
            break;
#line 1249 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1252 "SequencePathModule.cs"
#line 1252 "SequencePathModule.cs"
            bool csharp2cuda_temp_397;
#line 1252 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1255 "SequencePathModule.cs"
                int csharp2cuda_temp_398 = (first)->count;
#line 1256 "SequencePathModule.cs"
                double csharp2cuda_temp_399;
#line 1256 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 1256 "SequencePathModule.cs"
                    csharp2cuda_temp_399 = 2.0;
                }
                else
                {
#line 1256 "SequencePathModule.cs"
                    double csharp2cuda_temp_400;
#line 1256 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 1256 "SequencePathModule.cs"
                        csharp2cuda_temp_400 = 1.0;
                    }
                    else
                    {
#line 1256 "SequencePathModule.cs"
                        csharp2cuda_temp_400 = (second)->scalar_value;
                    }
#line 1256 "SequencePathModule.cs"
                    csharp2cuda_temp_399 = csharp2cuda_temp_400;
                }
#line 1258 "SequencePathModule.cs"
                double* csharp2cuda_temp_401 = &((output)->scalar_value);
#line 1253 "SequencePathModule.cs"
                bool csharp2cuda_temp_402 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_398, csharp2cuda_temp_399, ((opcode) == (29)), csharp2cuda_temp_401);
#line 1252 "SequencePathModule.cs"
                csharp2cuda_temp_397 = (!(csharp2cuda_temp_402));
            }
            else
            {
#line 1252 "SequencePathModule.cs"
                csharp2cuda_temp_397 = false;
            }
            if (csharp2cuda_temp_397)
            {
#line 1259 "SequencePathModule.cs"
#line 1259 "SequencePathModule.cs"
                int* csharp2cuda_temp_403 = &((output)->valid);
                (*(csharp2cuda_temp_403) = 0);
            }
#line 1260 "SequencePathModule.cs"
            break;
#line 1261 "SequencePathModule.cs"
        case 23:
#line 1262 "SequencePathModule.cs"
#line 1262 "SequencePathModule.cs"
            bool csharp2cuda_temp_404;
#line 1262 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1265 "SequencePathModule.cs"
                int csharp2cuda_temp_405 = (first)->count;
#line 1266 "SequencePathModule.cs"
                double csharp2cuda_temp_406 = (second)->scalar_value;
#line 1267 "SequencePathModule.cs"
                double* csharp2cuda_temp_407 = &((output)->scalar_value);
#line 1263 "SequencePathModule.cs"
                bool csharp2cuda_temp_408 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_405, csharp2cuda_temp_406, csharp2cuda_temp_407);
#line 1262 "SequencePathModule.cs"
                csharp2cuda_temp_404 = (!(csharp2cuda_temp_408));
            }
            else
            {
#line 1262 "SequencePathModule.cs"
                csharp2cuda_temp_404 = false;
            }
            if (csharp2cuda_temp_404)
            {
#line 1268 "SequencePathModule.cs"
#line 1268 "SequencePathModule.cs"
                int* csharp2cuda_temp_409 = &((output)->valid);
                (*(csharp2cuda_temp_409) = 0);
            }
#line 1269 "SequencePathModule.cs"
            break;
#line 1270 "SequencePathModule.cs"
        case 24:
#line 1271 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1272 "SequencePathModule.cs"
            {
#line 1273 "SequencePathModule.cs"
#line 1273 "SequencePathModule.cs"
                int csharp2cuda_temp_410 = (first)->count;
#line 1273 "SequencePathModule.cs"
                bool csharp2cuda_temp_411 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_410);
                if ((!(csharp2cuda_temp_411)))
                {
#line 1274 "SequencePathModule.cs"
                    break;
                }
#line 1275 "SequencePathModule.cs"
#line 1275 "SequencePathModule.cs"
                int csharp2cuda_temp_412 = (first)->count;
                if (((csharp2cuda_temp_412) <= (0)))
#line 1276 "SequencePathModule.cs"
                {
#line 1277 "SequencePathModule.cs"
#line 1277 "SequencePathModule.cs"
                    int* csharp2cuda_temp_413 = &((output)->valid);
                    (*(csharp2cuda_temp_413) = 0);
                }
                else
#line 1280 "SequencePathModule.cs"
                {
#line 1281 "SequencePathModule.cs"
                    double cumulative = 0.0;
#line 1282 "SequencePathModule.cs"
                    double minimum = 0.0;
#line 1283 "SequencePathModule.cs"
                    {
#line 1283 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1283 "SequencePathModule.cs"
                            int csharp2cuda_temp_415 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_415))))
                                break;
#line 1284 "SequencePathModule.cs"
                            {
#line 1285 "SequencePathModule.cs"
#line 1285 "SequencePathModule.cs"
                                double* csharp2cuda_temp_416 = &(cumulative);
#line 1285 "SequencePathModule.cs"
                                double csharp2cuda_temp_417 = *(csharp2cuda_temp_416);
#line 1285 "SequencePathModule.cs"
                                double csharp2cuda_temp_418 = (a)[index];
                                (*(csharp2cuda_temp_416) = __dadd_rn(csharp2cuda_temp_417, csharp2cuda_temp_418));
#line 1286 "SequencePathModule.cs"
#line 1286 "SequencePathModule.cs"
                                double* csharp2cuda_temp_419 = &(minimum);
#line 1286 "SequencePathModule.cs"
                                double csharp2cuda_temp_420;
#line 1286 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1286 "SequencePathModule.cs"
                                    csharp2cuda_temp_420 = minimum;
                                }
                                else
                                {
#line 1286 "SequencePathModule.cs"
                                    csharp2cuda_temp_420 = cumulative;
                                }
                                (*(csharp2cuda_temp_419) = csharp2cuda_temp_420);
#line 1287 "SequencePathModule.cs"
#line 1287 "SequencePathModule.cs"
                                double* csharp2cuda_temp_421 = &((result)[index]);
                                (*(csharp2cuda_temp_421) = __dsub_rn(cumulative, minimum));
#line 1288 "SequencePathModule.cs"
#line 1288 "SequencePathModule.cs"
                                double csharp2cuda_temp_422 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_422))))
                                {
#line 1289 "SequencePathModule.cs"
#line 1289 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_423 = &((output)->valid);
                                    (*(csharp2cuda_temp_423) = 0);
                                }
                            }
#line 1283 "SequencePathModule.cs"
                            int* csharp2cuda_temp_414 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_414));
                        }
                    }
                }
            }
#line 1293 "SequencePathModule.cs"
            break;
#line 1294 "SequencePathModule.cs"
        case 25:
#line 1295 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1296 "SequencePathModule.cs"
            {
#line 1297 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_424 = (output)->data_pointer;
#line 1297 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_424));
#line 1298 "SequencePathModule.cs"
#line 1298 "SequencePathModule.cs"
                int csharp2cuda_temp_425 = (first)->count;
                if (((csharp2cuda_temp_425) == (0)))
#line 1299 "SequencePathModule.cs"
                {
#line 1300 "SequencePathModule.cs"
#line 1300 "SequencePathModule.cs"
                    int* csharp2cuda_temp_426 = &((output)->count);
                    (*(csharp2cuda_temp_426) = 0);
#line 1301 "SequencePathModule.cs"
#line 1301 "SequencePathModule.cs"
                    int* csharp2cuda_temp_427 = &((output)->rows);
                    (*(csharp2cuda_temp_427) = 0);
                }
                else
#line 1304 "SequencePathModule.cs"
                {
#line 1305 "SequencePathModule.cs"
                    int start = 0;
#line 1306 "SequencePathModule.cs"
                    int count = 0;
#line 1307 "SequencePathModule.cs"
                    {
#line 1307 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1307 "SequencePathModule.cs"
                            int csharp2cuda_temp_429 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_429))))
                                break;
#line 1308 "SequencePathModule.cs"
                            {
#line 1309 "SequencePathModule.cs"
#line 1309 "SequencePathModule.cs"
                                int csharp2cuda_temp_430 = (first)->count;
#line 1309 "SequencePathModule.cs"
                                bool csharp2cuda_temp_431;
#line 1309 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_430)))
                                {
#line 1309 "SequencePathModule.cs"
                                    double csharp2cuda_temp_432 = (a)[index];
#line 1309 "SequencePathModule.cs"
                                    double csharp2cuda_temp_433 = (a)[start];
#line 1309 "SequencePathModule.cs"
                                    csharp2cuda_temp_431 = ((csharp2cuda_temp_432) == (csharp2cuda_temp_433));
                                }
                                else
                                {
#line 1309 "SequencePathModule.cs"
                                    csharp2cuda_temp_431 = false;
                                }
                                if (csharp2cuda_temp_431)
                                {
#line 1310 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_34;
                                }
#line 1311 "SequencePathModule.cs"
#line 1311 "SequencePathModule.cs"
                                bool csharp2cuda_temp_434 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_434)))
#line 1312 "SequencePathModule.cs"
                                {
#line 1313 "SequencePathModule.cs"
#line 1313 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_435 = &((output)->count);
#line 1313 "SequencePathModule.cs"
                                    int csharp2cuda_temp_436 = (output)->capacity;
#line 1313 "SequencePathModule.cs"
                                    int csharp2cuda_temp_437;
#line 1313 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_436) == (2147483647)))
                                    {
#line 1313 "SequencePathModule.cs"
                                        csharp2cuda_temp_437 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1315 "SequencePathModule.cs"
                                        int csharp2cuda_temp_438 = (output)->capacity;
#line 1313 "SequencePathModule.cs"
                                        csharp2cuda_temp_437 = csharp2cuda_i32_add(csharp2cuda_temp_438, 1);
                                    }
                                    (*(csharp2cuda_temp_435) = csharp2cuda_temp_437);
#line 1316 "SequencePathModule.cs"
#line 1316 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_439 = &((output)->rows);
#line 1316 "SequencePathModule.cs"
                                    int csharp2cuda_temp_440 = (output)->count;
                                    (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
#line 1317 "SequencePathModule.cs"
#line 1317 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_441 = &((output)->valid);
                                    (*(csharp2cuda_temp_441) = 0);
#line 1318 "SequencePathModule.cs"
                                    break;
                                }
#line 1320 "SequencePathModule.cs"
#line 1320 "SequencePathModule.cs"
                                int* csharp2cuda_temp_442 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_442) = start);
#line 1321 "SequencePathModule.cs"
#line 1321 "SequencePathModule.cs"
                                int* csharp2cuda_temp_443 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_443) = csharp2cuda_i32_sub(index, start));
#line 1322 "SequencePathModule.cs"
#line 1322 "SequencePathModule.cs"
                                double* csharp2cuda_temp_444 = &(((runs)[count]).value);
#line 1322 "SequencePathModule.cs"
                                double csharp2cuda_temp_445 = (a)[start];
                                (*(csharp2cuda_temp_444) = csharp2cuda_temp_445);
#line 1323 "SequencePathModule.cs"
#line 1323 "SequencePathModule.cs"
                                int* csharp2cuda_temp_446 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_446));
#line 1324 "SequencePathModule.cs"
#line 1324 "SequencePathModule.cs"
                                int* csharp2cuda_temp_447 = &(start);
                                (*(csharp2cuda_temp_447) = index);
                            }
                            csharp2cuda_for_continue_34:
#line 1307 "SequencePathModule.cs"
                            int* csharp2cuda_temp_428 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_428));
                        }
                    }
#line 1326 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1327 "SequencePathModule.cs"
                    {
#line 1328 "SequencePathModule.cs"
#line 1328 "SequencePathModule.cs"
                        int* csharp2cuda_temp_448 = &((output)->count);
                        (*(csharp2cuda_temp_448) = count);
#line 1329 "SequencePathModule.cs"
#line 1329 "SequencePathModule.cs"
                        int* csharp2cuda_temp_449 = &((output)->rows);
                        (*(csharp2cuda_temp_449) = count);
                    }
                }
            }
#line 1333 "SequencePathModule.cs"
            break;
#line 1334 "SequencePathModule.cs"
        case 26:
#line 1335 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1336 "SequencePathModule.cs"
            {
#line 1337 "SequencePathModule.cs"
#line 1337 "SequencePathModule.cs"
                int csharp2cuda_temp_450 = (first)->columns;
#line 1337 "SequencePathModule.cs"
                bool csharp2cuda_temp_451 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_450);
                if ((!(csharp2cuda_temp_451)))
                {
#line 1338 "SequencePathModule.cs"
                    break;
                }
#line 1339 "SequencePathModule.cs"
#line 1339 "SequencePathModule.cs"
                int csharp2cuda_temp_452 = (first)->rows;
                if (((csharp2cuda_temp_452) <= (0)))
#line 1340 "SequencePathModule.cs"
                {
#line 1341 "SequencePathModule.cs"
#line 1341 "SequencePathModule.cs"
                    int* csharp2cuda_temp_453 = &((output)->valid);
                    (*(csharp2cuda_temp_453) = 0);
                }
                else
#line 1344 "SequencePathModule.cs"
                {
#line 1345 "SequencePathModule.cs"
                    {
#line 1345 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1345 "SequencePathModule.cs"
                            int csharp2cuda_temp_455 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_455))))
                                break;
#line 1346 "SequencePathModule.cs"
                            {
#line 1347 "SequencePathModule.cs"
#line 1347 "SequencePathModule.cs"
                                double* csharp2cuda_temp_456 = &((result)[column]);
#line 1347 "SequencePathModule.cs"
                                int csharp2cuda_temp_457 = (first)->rows;
#line 1347 "SequencePathModule.cs"
                                int csharp2cuda_temp_458 = (first)->columns;
#line 1347 "SequencePathModule.cs"
                                double csharp2cuda_temp_459 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_457, 1), csharp2cuda_temp_458), column)];
#line 1347 "SequencePathModule.cs"
                                double csharp2cuda_temp_460 = (a)[column];
                                (*(csharp2cuda_temp_456) = __dsub_rn(csharp2cuda_temp_459, csharp2cuda_temp_460));
#line 1348 "SequencePathModule.cs"
#line 1348 "SequencePathModule.cs"
                                double csharp2cuda_temp_461 = (result)[column];
                                if ((!(isfinite(csharp2cuda_temp_461))))
                                {
#line 1348 "SequencePathModule.cs"
#line 1348 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_462 = &((output)->valid);
                                    (*(csharp2cuda_temp_462) = 0);
                                }
                            }
#line 1345 "SequencePathModule.cs"
                            int* csharp2cuda_temp_454 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_454));
                        }
                    }
                }
            }
#line 1352 "SequencePathModule.cs"
            break;
#line 1353 "SequencePathModule.cs"
        case 27:
#line 1354 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1355 "SequencePathModule.cs"
            {
#line 1356 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1358 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1359 "SequencePathModule.cs"
                long long csharp2cuda_temp_463;
#line 1359 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1359 "SequencePathModule.cs"
                    csharp2cuda_temp_463 = csharp2cuda_i64_neg(1LL);
                }
                else
                {
#line 1359 "SequencePathModule.cs"
                    csharp2cuda_temp_463 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1359 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_463;
#line 1360 "SequencePathModule.cs"
                int csharp2cuda_temp_464;
#line 1360 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1360 "SequencePathModule.cs"
                    csharp2cuda_temp_464 = csharp2cuda_i32_neg(1);
                }
                else
                {
#line 1360 "SequencePathModule.cs"
                    csharp2cuda_temp_464 = csharp2cuda_i32_from_bits(cells);
                }
#line 1360 "SequencePathModule.cs"
                int count = csharp2cuda_temp_464;
#line 1361 "SequencePathModule.cs"
#line 1361 "SequencePathModule.cs"
                bool csharp2cuda_temp_465 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_465)))
                {
#line 1362 "SequencePathModule.cs"
                    break;
                }
#line 1363 "SequencePathModule.cs"
#line 1363 "SequencePathModule.cs"
                int csharp2cuda_temp_466 = (first)->rows;
#line 1363 "SequencePathModule.cs"
                bool csharp2cuda_temp_467;
#line 1363 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_466) < (1))))
                {
#line 1363 "SequencePathModule.cs"
                    csharp2cuda_temp_467 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1363 "SequencePathModule.cs"
                    csharp2cuda_temp_467 = true;
                }
                if (csharp2cuda_temp_467)
#line 1364 "SequencePathModule.cs"
                {
#line 1365 "SequencePathModule.cs"
#line 1365 "SequencePathModule.cs"
                    int* csharp2cuda_temp_468 = &((output)->valid);
                    (*(csharp2cuda_temp_468) = 0);
                }
                else
#line 1368 "SequencePathModule.cs"
                {
#line 1369 "SequencePathModule.cs"
                    double* level_one = scratch;
#line 1370 "SequencePathModule.cs"
                    double* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1371 "SequencePathModule.cs"
                    double* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1372 "SequencePathModule.cs"
                    {
#line 1372 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1373 "SequencePathModule.cs"
#line 1373 "SequencePathModule.cs"
                            double* csharp2cuda_temp_470 = &((level_one)[index]);
                            (*(csharp2cuda_temp_470) = 0.0);
#line 1372 "SequencePathModule.cs"
                            int* csharp2cuda_temp_469 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_469));
                        }
                    }
#line 1374 "SequencePathModule.cs"
                    {
#line 1374 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1375 "SequencePathModule.cs"
#line 1375 "SequencePathModule.cs"
                            double* csharp2cuda_temp_472 = &((level_two)[index]);
                            (*(csharp2cuda_temp_472) = 0.0);
#line 1374 "SequencePathModule.cs"
                            int* csharp2cuda_temp_471 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_471));
                        }
                    }
#line 1376 "SequencePathModule.cs"
                    {
#line 1376 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1377 "SequencePathModule.cs"
#line 1377 "SequencePathModule.cs"
                            double* csharp2cuda_temp_474 = &((result)[index]);
                            (*(csharp2cuda_temp_474) = 0.0);
#line 1376 "SequencePathModule.cs"
                            int* csharp2cuda_temp_473 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_473));
                        }
                    }
#line 1378 "SequencePathModule.cs"
                    {
#line 1378 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1378 "SequencePathModule.cs"
                            int csharp2cuda_temp_476 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_476))))
                                break;
#line 1379 "SequencePathModule.cs"
                            {
#line 1380 "SequencePathModule.cs"
                                {
#line 1380 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1381 "SequencePathModule.cs"
#line 1381 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_478 = &((increment)[index]);
#line 1381 "SequencePathModule.cs"
                                        double csharp2cuda_temp_479 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1381 "SequencePathModule.cs"
                                        double csharp2cuda_temp_480 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_478) = __dsub_rn(csharp2cuda_temp_479, csharp2cuda_temp_480));
#line 1380 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_477 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
                                    }
                                }
#line 1382 "SequencePathModule.cs"
                                {
#line 1382 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1383 "SequencePathModule.cs"
                                        {
#line 1384 "SequencePathModule.cs"
                                            {
#line 1384 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1385 "SequencePathModule.cs"
                                                    {
#line 1386 "SequencePathModule.cs"
                                                        {
#line 1386 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1387 "SequencePathModule.cs"
                                                                {
#line 1388 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1389 "SequencePathModule.cs"
#line 1389 "SequencePathModule.cs"
                                                                    double* csharp2cuda_temp_484 = &((result)[target]);
#line 1389 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_485 = *(csharp2cuda_temp_484);
#line 1390 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_486 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1390 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_487 = (increment)[right];
#line 1391 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_488 = (level_one)[left];
#line 1391 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_489 = (increment)[middle];
#line 1391 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_490 = (increment)[right];
#line 1391 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_491 = __ddiv_rn(__dmul_rn(__dmul_rn(csharp2cuda_temp_488, csharp2cuda_temp_489), csharp2cuda_temp_490), 2.0);
#line 1392 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_492 = (increment)[left];
#line 1392 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_493 = (increment)[middle];
#line 1392 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_494 = (increment)[right];
#line 1392 "SequencePathModule.cs"
                                                                    double csharp2cuda_temp_495 = __ddiv_rn(__dmul_rn(__dmul_rn(csharp2cuda_temp_492, csharp2cuda_temp_493), csharp2cuda_temp_494), 6.0);
                                                                    (*(csharp2cuda_temp_484) = __dadd_rn(csharp2cuda_temp_485, __dadd_rn(__dadd_rn(__dmul_rn(csharp2cuda_temp_486, csharp2cuda_temp_487), csharp2cuda_temp_491), csharp2cuda_temp_495)));
                                                                }
#line 1386 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_483 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_483));
                                                            }
                                                        }
#line 1394 "SequencePathModule.cs"
#line 1394 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_496 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1394 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_497 = *(csharp2cuda_temp_496);
#line 1395 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_498 = (level_one)[left];
#line 1395 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_499 = (increment)[middle];
#line 1396 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_500 = (increment)[left];
#line 1396 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_501 = (increment)[middle];
#line 1396 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_502 = __ddiv_rn(__dmul_rn(csharp2cuda_temp_500, csharp2cuda_temp_501), 2.0);
                                                        (*(csharp2cuda_temp_496) = __dadd_rn(csharp2cuda_temp_497, __dadd_rn(__dmul_rn(csharp2cuda_temp_498, csharp2cuda_temp_499), csharp2cuda_temp_502)));
                                                    }
#line 1384 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_482 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_482));
                                                }
                                            }
#line 1398 "SequencePathModule.cs"
#line 1398 "SequencePathModule.cs"
                                            double* csharp2cuda_temp_503 = &((level_one)[left]);
#line 1398 "SequencePathModule.cs"
                                            double csharp2cuda_temp_504 = *(csharp2cuda_temp_503);
#line 1398 "SequencePathModule.cs"
                                            double csharp2cuda_temp_505 = (increment)[left];
                                            (*(csharp2cuda_temp_503) = __dadd_rn(csharp2cuda_temp_504, csharp2cuda_temp_505));
                                        }
#line 1382 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_481 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_481));
                                    }
                                }
                            }
#line 1378 "SequencePathModule.cs"
                            int* csharp2cuda_temp_475 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
                        }
                    }
#line 1401 "SequencePathModule.cs"
                    {
#line 1401 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                            double csharp2cuda_temp_507 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_507))))
                            {
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                                int* csharp2cuda_temp_508 = &((output)->valid);
                                (*(csharp2cuda_temp_508) = 0);
                            }
#line 1401 "SequencePathModule.cs"
                            int* csharp2cuda_temp_506 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_506));
                        }
                    }
                }
            }
#line 1405 "SequencePathModule.cs"
            break;
#line 1406 "SequencePathModule.cs"
        case 28:
#line 1407 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1408 "SequencePathModule.cs"
            {
#line 1409 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1410 "SequencePathModule.cs"
#line 1410 "SequencePathModule.cs"
                bool csharp2cuda_temp_509 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_509)))
                {
#line 1411 "SequencePathModule.cs"
                    break;
                }
#line 1412 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1413 "SequencePathModule.cs"
                {
#line 1414 "SequencePathModule.cs"
#line 1414 "SequencePathModule.cs"
                    int* csharp2cuda_temp_510 = &((output)->valid);
                    (*(csharp2cuda_temp_510) = 0);
                }
                else
#line 1417 "SequencePathModule.cs"
                {
#line 1418 "SequencePathModule.cs"
                    double* cumulative = scratch;
#line 1419 "SequencePathModule.cs"
                    double* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1420 "SequencePathModule.cs"
                    {
#line 1420 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1421 "SequencePathModule.cs"
#line 1421 "SequencePathModule.cs"
                            double* csharp2cuda_temp_512 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_512) = 0.0);
#line 1420 "SequencePathModule.cs"
                            int* csharp2cuda_temp_511 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_511));
                        }
                    }
#line 1422 "SequencePathModule.cs"
                    {
#line 1422 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1423 "SequencePathModule.cs"
#line 1423 "SequencePathModule.cs"
                            double* csharp2cuda_temp_514 = &((result)[index]);
                            (*(csharp2cuda_temp_514) = 0.0);
#line 1422 "SequencePathModule.cs"
                            int* csharp2cuda_temp_513 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_513));
                        }
                    }
#line 1424 "SequencePathModule.cs"
                    {
#line 1424 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1424 "SequencePathModule.cs"
                            int csharp2cuda_temp_516 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_516))))
                                break;
#line 1425 "SequencePathModule.cs"
                            {
#line 1426 "SequencePathModule.cs"
                                {
#line 1426 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1427 "SequencePathModule.cs"
#line 1427 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_518 = &((increment)[column]);
#line 1427 "SequencePathModule.cs"
                                        double csharp2cuda_temp_519 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1427 "SequencePathModule.cs"
                                        double csharp2cuda_temp_520 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_518) = __dsub_rn(csharp2cuda_temp_519, csharp2cuda_temp_520));
#line 1426 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_517 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_517));
                                    }
                                }
#line 1428 "SequencePathModule.cs"
                                {
#line 1428 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1429 "SequencePathModule.cs"
                                        {
#line 1430 "SequencePathModule.cs"
                                            {
#line 1430 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1431 "SequencePathModule.cs"
                                                    {
#line 1432 "SequencePathModule.cs"
#line 1432 "SequencePathModule.cs"
                                                        double* csharp2cuda_temp_523 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1432 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_524 = *(csharp2cuda_temp_523);
#line 1433 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_525 = (cumulative)[left];
#line 1433 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_526 = (increment)[right];
#line 1434 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_527 = (increment)[left];
#line 1434 "SequencePathModule.cs"
                                                        double csharp2cuda_temp_528 = (increment)[right];
                                                        (*(csharp2cuda_temp_523) = __dadd_rn(csharp2cuda_temp_524, __dadd_rn(__dmul_rn(csharp2cuda_temp_525, csharp2cuda_temp_526), __dmul_rn(__dmul_rn(0.5, csharp2cuda_temp_527), csharp2cuda_temp_528))));
                                                    }
#line 1430 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_522 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_522));
                                                }
                                            }
                                        }
#line 1428 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_521 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_521));
                                    }
                                }
#line 1437 "SequencePathModule.cs"
                                {
#line 1437 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1438 "SequencePathModule.cs"
#line 1438 "SequencePathModule.cs"
                                        double* csharp2cuda_temp_530 = &((cumulative)[column]);
#line 1438 "SequencePathModule.cs"
                                        double csharp2cuda_temp_531 = *(csharp2cuda_temp_530);
#line 1438 "SequencePathModule.cs"
                                        double csharp2cuda_temp_532 = (increment)[column];
                                        (*(csharp2cuda_temp_530) = __dadd_rn(csharp2cuda_temp_531, csharp2cuda_temp_532));
#line 1437 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_529 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_529));
                                    }
                                }
                            }
#line 1424 "SequencePathModule.cs"
                            int* csharp2cuda_temp_515 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_515));
                        }
                    }
#line 1440 "SequencePathModule.cs"
                    {
#line 1440 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1441 "SequencePathModule.cs"
#line 1441 "SequencePathModule.cs"
                            double csharp2cuda_temp_534 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_534))))
                            {
#line 1441 "SequencePathModule.cs"
#line 1441 "SequencePathModule.cs"
                                int* csharp2cuda_temp_535 = &((output)->valid);
                                (*(csharp2cuda_temp_535) = 0);
                            }
#line 1440 "SequencePathModule.cs"
                            int* csharp2cuda_temp_533 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_533));
                        }
                    }
                }
            }
#line 1444 "SequencePathModule.cs"
            break;
#line 1445 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1447 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1448 "SequencePathModule.cs"
#line 1448 "SequencePathModule.cs"
                double* csharp2cuda_temp_536 = &((output)->scalar_value);
#line 1448 "SequencePathModule.cs"
                int csharp2cuda_temp_537 = (first)->count;
#line 1448 "SequencePathModule.cs"
                double csharp2cuda_temp_538 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_537, ((opcode) == (30)));
                (*(csharp2cuda_temp_536) = csharp2cuda_temp_538);
            }
#line 1449 "SequencePathModule.cs"
            break;
#line 1450 "SequencePathModule.cs"
        case 32:
#line 1451 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1452 "SequencePathModule.cs"
            {
#line 1453 "SequencePathModule.cs"
                int state_count = 0;
#line 1454 "SequencePathModule.cs"
#line 1454 "SequencePathModule.cs"
                double csharp2cuda_temp_539 = (second)->scalar_value;
#line 1454 "SequencePathModule.cs"
                int* csharp2cuda_temp_540 = &(state_count);
#line 1454 "SequencePathModule.cs"
                bool csharp2cuda_temp_541 = mathblocks_sequence_positive_integer(csharp2cuda_temp_539, csharp2cuda_temp_540);
#line 1454 "SequencePathModule.cs"
                bool csharp2cuda_temp_542;
#line 1454 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_541))))
                {
#line 1454 "SequencePathModule.cs"
                    csharp2cuda_temp_542 = ((state_count) > (4096));
                }
                else
                {
#line 1454 "SequencePathModule.cs"
                    csharp2cuda_temp_542 = true;
                }
                if (csharp2cuda_temp_542)
#line 1455 "SequencePathModule.cs"
                {
#line 1456 "SequencePathModule.cs"
#line 1456 "SequencePathModule.cs"
                    int* csharp2cuda_temp_543 = &((output)->valid);
                    (*(csharp2cuda_temp_543) = 0);
                }
                else
#line 1459 "SequencePathModule.cs"
                {
#line 1460 "SequencePathModule.cs"
#line 1460 "SequencePathModule.cs"
                    bool csharp2cuda_temp_544 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_544)))
                    {
#line 1461 "SequencePathModule.cs"
                        break;
                    }
#line 1462 "SequencePathModule.cs"
                    {
#line 1462 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1462 "SequencePathModule.cs"
                            bool csharp2cuda_temp_546 = (output)->valid;
#line 1462 "SequencePathModule.cs"
                            bool csharp2cuda_temp_547;
#line 1462 "SequencePathModule.cs"
                            if (csharp2cuda_temp_546)
                            {
#line 1462 "SequencePathModule.cs"
                                int csharp2cuda_temp_548 = (output)->count;
#line 1462 "SequencePathModule.cs"
                                csharp2cuda_temp_547 = ((index) < (csharp2cuda_temp_548));
                            }
                            else
                            {
#line 1462 "SequencePathModule.cs"
                                csharp2cuda_temp_547 = false;
                            }
                            if (!(csharp2cuda_temp_547))
                                break;
#line 1463 "SequencePathModule.cs"
#line 1463 "SequencePathModule.cs"
                            double* csharp2cuda_temp_549 = &((result)[index]);
                            (*(csharp2cuda_temp_549) = 0.0);
#line 1462 "SequencePathModule.cs"
                            int* csharp2cuda_temp_545 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_545));
                        }
                    }
#line 1464 "SequencePathModule.cs"
                    {
#line 1464 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1464 "SequencePathModule.cs"
                            bool csharp2cuda_temp_551 = (output)->valid;
#line 1464 "SequencePathModule.cs"
                            bool csharp2cuda_temp_552;
#line 1464 "SequencePathModule.cs"
                            if (csharp2cuda_temp_551)
                            {
#line 1464 "SequencePathModule.cs"
                                int csharp2cuda_temp_553 = (first)->count;
#line 1464 "SequencePathModule.cs"
                                csharp2cuda_temp_552 = ((index) < (csharp2cuda_temp_553));
                            }
                            else
                            {
#line 1464 "SequencePathModule.cs"
                                csharp2cuda_temp_552 = false;
                            }
                            if (!(csharp2cuda_temp_552))
                                break;
#line 1465 "SequencePathModule.cs"
                            {
#line 1466 "SequencePathModule.cs"
                                int state = 0;
#line 1467 "SequencePathModule.cs"
#line 1467 "SequencePathModule.cs"
                                double csharp2cuda_temp_554 = (a)[index];
#line 1467 "SequencePathModule.cs"
                                int* csharp2cuda_temp_555 = &(state);
#line 1467 "SequencePathModule.cs"
                                bool csharp2cuda_temp_556 = mathblocks_nonnegative_integer(csharp2cuda_temp_554, csharp2cuda_temp_555);
#line 1467 "SequencePathModule.cs"
                                bool csharp2cuda_temp_557;
#line 1467 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_556))))
                                {
#line 1467 "SequencePathModule.cs"
                                    csharp2cuda_temp_557 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1467 "SequencePathModule.cs"
                                    csharp2cuda_temp_557 = true;
                                }
                                if (csharp2cuda_temp_557)
                                {
#line 1468 "SequencePathModule.cs"
#line 1468 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_558 = &((output)->valid);
                                    (*(csharp2cuda_temp_558) = 0);
                                }
                            }
#line 1464 "SequencePathModule.cs"
                            int* csharp2cuda_temp_550 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_550));
                        }
                    }
#line 1470 "SequencePathModule.cs"
                    {
#line 1470 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1470 "SequencePathModule.cs"
                            bool csharp2cuda_temp_560 = (output)->valid;
#line 1470 "SequencePathModule.cs"
                            bool csharp2cuda_temp_561;
#line 1470 "SequencePathModule.cs"
                            if (csharp2cuda_temp_560)
                            {
#line 1470 "SequencePathModule.cs"
                                int csharp2cuda_temp_562 = (first)->count;
#line 1470 "SequencePathModule.cs"
                                csharp2cuda_temp_561 = ((index) < (csharp2cuda_temp_562));
                            }
                            else
                            {
#line 1470 "SequencePathModule.cs"
                                csharp2cuda_temp_561 = false;
                            }
                            if (!(csharp2cuda_temp_561))
                                break;
#line 1471 "SequencePathModule.cs"
#line 1471 "SequencePathModule.cs"
                            double csharp2cuda_temp_563 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1471 "SequencePathModule.cs"
                            double csharp2cuda_temp_564 = (a)[index];
#line 1471 "SequencePathModule.cs"
                            double* csharp2cuda_temp_565 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_563), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_564))]);
#line 1471 "SequencePathModule.cs"
                            double csharp2cuda_temp_566 = *(csharp2cuda_temp_565);
                            (*(csharp2cuda_temp_565) = __dadd_rn(csharp2cuda_temp_566, 1.0));
#line 1470 "SequencePathModule.cs"
                            int* csharp2cuda_temp_559 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_559));
                        }
                    }
                }
            }
#line 1474 "SequencePathModule.cs"
            break;
    }
}

#line 48 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_positive_integer(double value, int* result)
#line 50 "SequencePathModule.cs"
{
#line 51 "SequencePathModule.cs"
#line 51 "SequencePathModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_nonnegative_integer(value, result);
#line 51 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 51 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 51 "SequencePathModule.cs"
        int csharp2cuda_temp_2 = *(result);
#line 51 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (0));
    }
    else
    {
#line 51 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
    return csharp2cuda_temp_1;
}

#line 105 "SequencePathModule.cs"
__device__ void mathblocks_sequence_prepare_order_ranks(
    const double* values,
    int count,
    unsigned char* scratch,
    MathBlockSlot* output)
#line 111 "SequencePathModule.cs"
{
#line 112 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 113 "SequencePathModule.cs"
    unsigned long long* first_keys = ((unsigned long long*)(scratch));
#line 114 "SequencePathModule.cs"
    unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, count);
#line 115 "SequencePathModule.cs"
    int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, count)));
#line 116 "SequencePathModule.cs"
    int* second_indexes = csharp2cuda_pointer_add(first_indexes, count);
#line 117 "SequencePathModule.cs"
    int* ranks = csharp2cuda_pointer_add(second_indexes, count);
#line 118 "SequencePathModule.cs"
    int* lower_heap = csharp2cuda_pointer_add(ranks, count);
#line 119 "SequencePathModule.cs"
    int csharp2cuda_temp_0 = (output)->boolean_value;
#line 119 "SequencePathModule.cs"
    int* upper_heap = csharp2cuda_pointer_add(lower_heap, csharp2cuda_temp_0);
#line 120 "SequencePathModule.cs"
    int csharp2cuda_temp_1 = (output)->boolean_value;
#line 120 "SequencePathModule.cs"
    int* positions = csharp2cuda_pointer_add(upper_heap, csharp2cuda_temp_1);
#line 121 "SequencePathModule.cs"
    int* kinds = csharp2cuda_pointer_add(positions, count);
#line 122 "SequencePathModule.cs"
    int* zero_counts = csharp2cuda_pointer_add(kinds, count);
#line 123 "SequencePathModule.cs"
    int* zero_prefix = csharp2cuda_pointer_add(zero_counts, 128);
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
                double csharp2cuda_temp_4 = (values)[index];
                if ((!(isfinite(csharp2cuda_temp_4))))
                {
#line 128 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
#line 129 "SequencePathModule.cs"
#line 129 "SequencePathModule.cs"
                unsigned long long* csharp2cuda_temp_5 = &((first_keys)[index]);
#line 129 "SequencePathModule.cs"
                double csharp2cuda_temp_6 = (values)[index];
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
                long long csharp2cuda_temp_10 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(thread))), ((long long)(blockDim.x)));
#line 142 "SequencePathModule.cs"
                int begin = csharp2cuda_i32_from_bits(csharp2cuda_temp_10);
#line 143 "SequencePathModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_add(thread, 1)))), ((long long)(blockDim.x)));
#line 143 "SequencePathModule.cs"
                int end = csharp2cuda_i32_from_bits(csharp2cuda_temp_11);
#line 144 "SequencePathModule.cs"
                int zeros = 0;
#line 145 "SequencePathModule.cs"
                {
#line 145 "SequencePathModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (end))))
                            break;
#line 146 "SequencePathModule.cs"
#line 146 "SequencePathModule.cs"
                        unsigned long long csharp2cuda_temp_13 = (source_keys)[index];
                        if (((((csharp2cuda_u64_shr(csharp2cuda_temp_13, bit)) & (1ull))) == (0ull)))
                        {
#line 147 "SequencePathModule.cs"
#line 147 "SequencePathModule.cs"
                            int* csharp2cuda_temp_14 = &(zeros);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                        }
#line 145 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
                    }
                }
#line 148 "SequencePathModule.cs"
#line 148 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((zero_counts)[thread]);
                (*(csharp2cuda_temp_15) = zeros);
#line 149 "SequencePathModule.cs"
                __syncthreads();
#line 150 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 151 "SequencePathModule.cs"
                {
#line 152 "SequencePathModule.cs"
                    int prefix = 0;
#line 153 "SequencePathModule.cs"
                    {
#line 153 "SequencePathModule.cs"
                        int lane = 0;
                        while (true)
                        {
                            if (!(((lane) < (blockDim.x))))
                                break;
#line 154 "SequencePathModule.cs"
                            {
#line 155 "SequencePathModule.cs"
#line 155 "SequencePathModule.cs"
                                int* csharp2cuda_temp_17 = &((zero_prefix)[lane]);
                                (*(csharp2cuda_temp_17) = prefix);
#line 156 "SequencePathModule.cs"
#line 156 "SequencePathModule.cs"
                                int* csharp2cuda_temp_18 = &(prefix);
#line 156 "SequencePathModule.cs"
                                int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
#line 156 "SequencePathModule.cs"
                                int csharp2cuda_temp_20 = (zero_counts)[lane];
                                (*(csharp2cuda_temp_18) = csharp2cuda_i32_add(csharp2cuda_temp_19, csharp2cuda_temp_20));
                            }
#line 153 "SequencePathModule.cs"
                            int* csharp2cuda_temp_16 = &(lane);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                        }
                    }
#line 158 "SequencePathModule.cs"
#line 158 "SequencePathModule.cs"
                    int* csharp2cuda_temp_21 = &((output)->columns);
                    (*(csharp2cuda_temp_21) = prefix);
                }
#line 160 "SequencePathModule.cs"
                __syncthreads();
#line 161 "SequencePathModule.cs"
                int zero_destination = (zero_prefix)[thread];
#line 162 "SequencePathModule.cs"
                int csharp2cuda_temp_22 = (output)->columns;
#line 162 "SequencePathModule.cs"
                int one_destination = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_22, begin), zero_destination);
#line 163 "SequencePathModule.cs"
                {
#line 163 "SequencePathModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (end))))
                            break;
#line 164 "SequencePathModule.cs"
                        {
#line 165 "SequencePathModule.cs"
                            unsigned long long key = (source_keys)[index];
#line 166 "SequencePathModule.cs"
                            int csharp2cuda_temp_24;
#line 166 "SequencePathModule.cs"
                            if (((((csharp2cuda_u64_shr(key, bit)) & (1ull))) == (0ull)))
                            {
#line 167 "SequencePathModule.cs"
                                int* csharp2cuda_temp_25 = &(zero_destination);
#line 166 "SequencePathModule.cs"
                                csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
                            }
                            else
                            {
#line 168 "SequencePathModule.cs"
                                int* csharp2cuda_temp_26 = &(one_destination);
#line 166 "SequencePathModule.cs"
                                csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
                            }
#line 166 "SequencePathModule.cs"
                            int destination = csharp2cuda_temp_24;
#line 169 "SequencePathModule.cs"
#line 169 "SequencePathModule.cs"
                            unsigned long long* csharp2cuda_temp_27 = &((destination_keys)[destination]);
                            (*(csharp2cuda_temp_27) = key);
#line 170 "SequencePathModule.cs"
#line 170 "SequencePathModule.cs"
                            int* csharp2cuda_temp_28 = &((destination_indexes)[destination]);
#line 170 "SequencePathModule.cs"
                            int csharp2cuda_temp_29 = (source_indexes)[index];
                            (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
                        }
#line 163 "SequencePathModule.cs"
                        int* csharp2cuda_temp_23 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
                    }
                }
#line 172 "SequencePathModule.cs"
                __syncthreads();
#line 173 "SequencePathModule.cs"
                unsigned long long* key_swap = source_keys;
#line 174 "SequencePathModule.cs"
#line 174 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_30 = &(source_keys);
                (*(csharp2cuda_temp_30) = destination_keys);
#line 175 "SequencePathModule.cs"
#line 175 "SequencePathModule.cs"
                unsigned long long** csharp2cuda_temp_31 = &(destination_keys);
                (*(csharp2cuda_temp_31) = key_swap);
#line 176 "SequencePathModule.cs"
                int* index_swap = source_indexes;
#line 177 "SequencePathModule.cs"
#line 177 "SequencePathModule.cs"
                int** csharp2cuda_temp_32 = &(source_indexes);
                (*(csharp2cuda_temp_32) = destination_indexes);
#line 178 "SequencePathModule.cs"
#line 178 "SequencePathModule.cs"
                int** csharp2cuda_temp_33 = &(destination_indexes);
                (*(csharp2cuda_temp_33) = index_swap);
            }
#line 140 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &(bit);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 180 "SequencePathModule.cs"
    {
#line 180 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 181 "SequencePathModule.cs"
#line 181 "SequencePathModule.cs"
            int csharp2cuda_temp_36 = (source_indexes)[index];
#line 181 "SequencePathModule.cs"
            int* csharp2cuda_temp_37 = &((ranks)[csharp2cuda_temp_36]);
            (*(csharp2cuda_temp_37) = index);
#line 180 "SequencePathModule.cs"
            int* csharp2cuda_temp_34 = &(index);
#line 180 "SequencePathModule.cs"
            int csharp2cuda_temp_35 = *(csharp2cuda_temp_34);
            (*(csharp2cuda_temp_34) = csharp2cuda_i32_add(csharp2cuda_temp_35, blockDim.x));
        }
    }
#line 182 "SequencePathModule.cs"
    __syncthreads();
#line 183 "SequencePathModule.cs"
    if (((thread) == (0)))
    {
#line 184 "SequencePathModule.cs"
#line 184 "SequencePathModule.cs"
        int* csharp2cuda_temp_38 = &((output)->columns);
        (*(csharp2cuda_temp_38) = 0);
    }
#line 185 "SequencePathModule.cs"
    __syncthreads();
}

#line 339 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rebalance_heaps(
    int* lower_heap,
    int* lower_count,
    int* upper_heap,
    int* upper_count,
    int target_lower_count,
    int* positions,
    int* kinds,
    const int* ranks)
#line 349 "SequencePathModule.cs"
{
#line 350 "SequencePathModule.cs"
    while (true)
    {
#line 350 "SequencePathModule.cs"
        int csharp2cuda_temp_0 = *(lower_count);
        if (!(((csharp2cuda_temp_0) > (target_lower_count))))
            break;
#line 351 "SequencePathModule.cs"
        {
#line 352 "SequencePathModule.cs"
            int item = (lower_heap)[0];
#line 353 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(lower_heap, lower_count, item, positions, kinds, ranks, true);
#line 361 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(upper_heap, upper_count, item, 1, positions, kinds, ranks, false);
        }
    }
#line 371 "SequencePathModule.cs"
    while (true)
    {
#line 371 "SequencePathModule.cs"
        int csharp2cuda_temp_1 = *(lower_count);
        if (!(((csharp2cuda_temp_1) < (target_lower_count))))
            break;
#line 372 "SequencePathModule.cs"
        {
#line 373 "SequencePathModule.cs"
            int item = (upper_heap)[0];
#line 374 "SequencePathModule.cs"
            mathblocks_sequence_heap_remove(upper_heap, upper_count, item, positions, kinds, ranks, false);
#line 382 "SequencePathModule.cs"
            mathblocks_sequence_heap_insert(lower_heap, lower_count, item, 0, positions, kinds, ranks, true);
        }
    }
}

#line 520 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_recurrence_value(
    const double* values,
    int count,
    double threshold,
    double* value)
#line 526 "SequencePathModule.cs"
{
#line 527 "SequencePathModule.cs"
#line 527 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 527 "SequencePathModule.cs"
    if (!(((count) <= (0))))
    {
#line 527 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((threshold) < (0.0));
    }
    else
    {
#line 527 "SequencePathModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 528 "SequencePathModule.cs"
        return false;
    }
#line 529 "SequencePathModule.cs"
    long long recurrent = ((long long)(0));
#line 530 "SequencePathModule.cs"
    long long total = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
#line 531 "SequencePathModule.cs"
    {
#line 531 "SequencePathModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 532 "SequencePathModule.cs"
            {
#line 532 "SequencePathModule.cs"
                int right = 0;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 533 "SequencePathModule.cs"
#line 533 "SequencePathModule.cs"
                    double csharp2cuda_temp_3 = (values)[left];
#line 533 "SequencePathModule.cs"
                    double csharp2cuda_temp_4 = (values)[right];
                    if (((fabs(__dsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4))) <= (threshold)))
                    {
#line 534 "SequencePathModule.cs"
#line 534 "SequencePathModule.cs"
                        long long* csharp2cuda_temp_5 = &(recurrent);
                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                    }
#line 532 "SequencePathModule.cs"
                    int* csharp2cuda_temp_2 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                }
            }
#line 531 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 535 "SequencePathModule.cs"
#line 535 "SequencePathModule.cs"
    double* csharp2cuda_temp_6 = value;
#line 535 "SequencePathModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(((double)(recurrent)), ((double)(total)));
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 536 "SequencePathModule.cs"
    return true;
}

#line 394 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_extreme(
    const double* values,
    int count,
    int width,
    double* result,
    int* deque,
    bool minimum)
#line 402 "SequencePathModule.cs"
{
#line 403 "SequencePathModule.cs"
    int head = 0;
#line 404 "SequencePathModule.cs"
    int tail = 0;
#line 405 "SequencePathModule.cs"
    {
#line 405 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 406 "SequencePathModule.cs"
            {
#line 407 "SequencePathModule.cs"
                while (true)
                {
#line 407 "SequencePathModule.cs"
                    bool csharp2cuda_temp_1;
#line 407 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 407 "SequencePathModule.cs"
                        int csharp2cuda_temp_2 = (deque)[head];
#line 407 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) <= (csharp2cuda_i32_sub(index, width)));
                    }
                    else
                    {
#line 407 "SequencePathModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 408 "SequencePathModule.cs"
#line 408 "SequencePathModule.cs"
                    int* csharp2cuda_temp_3 = &(head);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
#line 409 "SequencePathModule.cs"
                while (true)
                {
#line 409 "SequencePathModule.cs"
                    bool csharp2cuda_temp_4;
#line 409 "SequencePathModule.cs"
                    if (((head) < (tail)))
                    {
#line 409 "SequencePathModule.cs"
                        bool csharp2cuda_temp_5;
#line 409 "SequencePathModule.cs"
                        if (minimum)
                        {
#line 410 "SequencePathModule.cs"
                            int csharp2cuda_temp_6 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 410 "SequencePathModule.cs"
                            double csharp2cuda_temp_7 = (values)[csharp2cuda_temp_6];
#line 410 "SequencePathModule.cs"
                            double csharp2cuda_temp_8 = (values)[index];
#line 409 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_7) > (csharp2cuda_temp_8));
                        }
                        else
                        {
#line 411 "SequencePathModule.cs"
                            int csharp2cuda_temp_9 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 411 "SequencePathModule.cs"
                            double csharp2cuda_temp_10 = (values)[csharp2cuda_temp_9];
#line 411 "SequencePathModule.cs"
                            double csharp2cuda_temp_11 = (values)[index];
#line 409 "SequencePathModule.cs"
                            csharp2cuda_temp_5 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                        }
#line 409 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = csharp2cuda_temp_5;
                    }
                    else
                    {
#line 409 "SequencePathModule.cs"
                        csharp2cuda_temp_4 = false;
                    }
                    if (!(csharp2cuda_temp_4))
                        break;
#line 412 "SequencePathModule.cs"
                    {
#line 413 "SequencePathModule.cs"
#line 413 "SequencePathModule.cs"
                        int* csharp2cuda_temp_12 = &(tail);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                    }
                }
#line 415 "SequencePathModule.cs"
#line 415 "SequencePathModule.cs"
                int* csharp2cuda_temp_13 = &(tail);
#line 415 "SequencePathModule.cs"
                int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 415 "SequencePathModule.cs"
                int* csharp2cuda_temp_15 = &((deque)[csharp2cuda_temp_14]);
                (*(csharp2cuda_temp_15) = index);
#line 416 "SequencePathModule.cs"
                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 417 "SequencePathModule.cs"
#line 417 "SequencePathModule.cs"
                    double* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 417 "SequencePathModule.cs"
                    int csharp2cuda_temp_17 = (deque)[head];
#line 417 "SequencePathModule.cs"
                    double csharp2cuda_temp_18 = (values)[csharp2cuda_temp_17];
                    (*(csharp2cuda_temp_16) = csharp2cuda_temp_18);
                }
            }
#line 405 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 421 "SequencePathModule.cs"
__device__ void mathblocks_sequence_rolling_sum(
    const double* values,
    int count,
    int width,
    double* result)
#line 427 "SequencePathModule.cs"
{
#line 428 "SequencePathModule.cs"
    double sum = 0.0;
#line 429 "SequencePathModule.cs"
    {
#line 429 "SequencePathModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 430 "SequencePathModule.cs"
#line 430 "SequencePathModule.cs"
            double* csharp2cuda_temp_1 = &(sum);
#line 430 "SequencePathModule.cs"
            double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 430 "SequencePathModule.cs"
            double csharp2cuda_temp_3 = (values)[index];
            (*(csharp2cuda_temp_1) = __dadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 429 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 431 "SequencePathModule.cs"
#line 431 "SequencePathModule.cs"
    double* csharp2cuda_temp_4 = &((result)[0]);
    (*(csharp2cuda_temp_4) = sum);
#line 432 "SequencePathModule.cs"
    {
#line 432 "SequencePathModule.cs"
        int index = width;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 433 "SequencePathModule.cs"
            {
#line 434 "SequencePathModule.cs"
#line 434 "SequencePathModule.cs"
                double* csharp2cuda_temp_6 = &(sum);
#line 434 "SequencePathModule.cs"
                double csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 434 "SequencePathModule.cs"
                double csharp2cuda_temp_8 = (values)[index];
#line 434 "SequencePathModule.cs"
                double csharp2cuda_temp_9 = (values)[csharp2cuda_i32_sub(index, width)];
                (*(csharp2cuda_temp_6) = __dadd_rn(csharp2cuda_temp_7, __dsub_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 435 "SequencePathModule.cs"
#line 435 "SequencePathModule.cs"
                double* csharp2cuda_temp_10 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
                (*(csharp2cuda_temp_10) = sum);
            }
#line 432 "SequencePathModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
}

#line 69 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_matrix_shape(
    MathBlockSlot* output,
    int rows,
    int columns)
#line 74 "SequencePathModule.cs"
{
#line 75 "SequencePathModule.cs"
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
#line 76 "SequencePathModule.cs"
    bool csharp2cuda_temp_0;
#line 76 "SequencePathModule.cs"
    if (((rows) >= (0)))
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((columns) >= (0));
    }
    else
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 76 "SequencePathModule.cs"
    bool csharp2cuda_temp_1;
#line 76 "SequencePathModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
    }
    else
    {
#line 76 "SequencePathModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 76 "SequencePathModule.cs"
    bool fits = csharp2cuda_temp_1;
#line 77 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 78 "SequencePathModule.cs"
    {
#line 79 "SequencePathModule.cs"
#line 79 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->rows);
        (*(csharp2cuda_temp_2) = rows);
#line 80 "SequencePathModule.cs"
#line 80 "SequencePathModule.cs"
        int* csharp2cuda_temp_3 = &((output)->columns);
        (*(csharp2cuda_temp_3) = columns);
#line 81 "SequencePathModule.cs"
#line 81 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->count);
#line 81 "SequencePathModule.cs"
        int csharp2cuda_temp_5;
#line 81 "SequencePathModule.cs"
        if (((count) > (2147483647LL)))
        {
#line 81 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
        }
        else
        {
#line 81 "SequencePathModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
        }
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 82 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 83 "SequencePathModule.cs"
#line 83 "SequencePathModule.cs"
            int* csharp2cuda_temp_6 = &((output)->valid);
            (*(csharp2cuda_temp_6) = 0);
        }
    }
#line 85 "SequencePathModule.cs"
    return fits;
}

#line 54 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_set_vector_shape(MathBlockSlot* output, int count)
#line 56 "SequencePathModule.cs"
{
#line 57 "SequencePathModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 58 "SequencePathModule.cs"
    if (((threadIdx.x) == (0)))
#line 59 "SequencePathModule.cs"
    {
#line 60 "SequencePathModule.cs"
#line 60 "SequencePathModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 61 "SequencePathModule.cs"
#line 61 "SequencePathModule.cs"
        int* csharp2cuda_temp_1 = &((output)->columns);
        (*(csharp2cuda_temp_1) = 0);
#line 62 "SequencePathModule.cs"
#line 62 "SequencePathModule.cs"
        int* csharp2cuda_temp_2 = &((output)->count);
        (*(csharp2cuda_temp_2) = count);
#line 63 "SequencePathModule.cs"
        if ((!(fits)))
        {
#line 64 "SequencePathModule.cs"
#line 64 "SequencePathModule.cs"
            int* csharp2cuda_temp_3 = &((output)->valid);
            (*(csharp2cuda_temp_3) = 0);
        }
    }
#line 66 "SequencePathModule.cs"
    return fits;
}

#line 540 "SequencePathModule.cs"
__device__ double mathblocks_sequence_sign_change_value(
    const double* values,
    int count,
    bool differenced)
#line 545 "SequencePathModule.cs"
{
#line 546 "SequencePathModule.cs"
    int changes = 0;
#line 547 "SequencePathModule.cs"
    int previous = 0;
#line 548 "SequencePathModule.cs"
    int csharp2cuda_temp_0;
#line 548 "SequencePathModule.cs"
    if (differenced)
    {
#line 548 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 548 "SequencePathModule.cs"
        csharp2cuda_temp_0 = 0;
    }
#line 548 "SequencePathModule.cs"
    int start = csharp2cuda_temp_0;
#line 549 "SequencePathModule.cs"
    {
#line 549 "SequencePathModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 550 "SequencePathModule.cs"
            {
#line 551 "SequencePathModule.cs"
                double csharp2cuda_temp_2;
#line 551 "SequencePathModule.cs"
                if (differenced)
                {
#line 551 "SequencePathModule.cs"
                    double csharp2cuda_temp_3 = (values)[index];
#line 551 "SequencePathModule.cs"
                    double csharp2cuda_temp_4 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 551 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = __dsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 551 "SequencePathModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
#line 551 "SequencePathModule.cs"
                double difference = csharp2cuda_temp_2;
#line 552 "SequencePathModule.cs"
                int csharp2cuda_temp_5;
#line 552 "SequencePathModule.cs"
                if (((difference) > (0.0)))
                {
#line 552 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = 1;
                }
                else
                {
#line 552 "SequencePathModule.cs"
                    int csharp2cuda_temp_6;
#line 552 "SequencePathModule.cs"
                    if (((difference) < (0.0)))
                    {
#line 552 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = csharp2cuda_i32_neg(1);
                    }
                    else
                    {
#line 552 "SequencePathModule.cs"
                        csharp2cuda_temp_6 = 0;
                    }
#line 552 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = csharp2cuda_temp_6;
                }
#line 552 "SequencePathModule.cs"
                int current = csharp2cuda_temp_5;
#line 553 "SequencePathModule.cs"
                if (((current) == (0)))
                {
#line 554 "SequencePathModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 555 "SequencePathModule.cs"
#line 555 "SequencePathModule.cs"
                bool csharp2cuda_temp_7;
#line 555 "SequencePathModule.cs"
                if (((previous) != (0)))
                {
#line 555 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = ((current) != (previous));
                }
                else
                {
#line 555 "SequencePathModule.cs"
                    csharp2cuda_temp_7 = false;
                }
                if (csharp2cuda_temp_7)
                {
#line 556 "SequencePathModule.cs"
#line 556 "SequencePathModule.cs"
                    int* csharp2cuda_temp_8 = &(changes);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
                }
#line 557 "SequencePathModule.cs"
#line 557 "SequencePathModule.cs"
                int* csharp2cuda_temp_9 = &(previous);
                (*(csharp2cuda_temp_9) = current);
            }
            csharp2cuda_for_continue_0:
#line 549 "SequencePathModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 559 "SequencePathModule.cs"
    return ((double)(changes));
}

#line 498 "SequencePathModule.cs"
__device__ bool mathblocks_sequence_variation_value(
    const double* values,
    int count,
    double order,
    bool absolute,
    double* value)
#line 505 "SequencePathModule.cs"
{
#line 506 "SequencePathModule.cs"
    if (((count) <= (0)))
    {
#line 507 "SequencePathModule.cs"
        return false;
    }
#line 508 "SequencePathModule.cs"
    if ((!(((order) > (0.0)))))
    {
#line 509 "SequencePathModule.cs"
        return false;
    }
#line 510 "SequencePathModule.cs"
    double total = 0.0;
#line 511 "SequencePathModule.cs"
    {
#line 511 "SequencePathModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 512 "SequencePathModule.cs"
            {
#line 513 "SequencePathModule.cs"
                double csharp2cuda_temp_1 = (values)[index];
#line 513 "SequencePathModule.cs"
                double csharp2cuda_temp_2 = (values)[csharp2cuda_i32_sub(index, 1)];
#line 513 "SequencePathModule.cs"
                double change = fabs(__dsub_rn(csharp2cuda_temp_1, csharp2cuda_temp_2));
#line 514 "SequencePathModule.cs"
#line 514 "SequencePathModule.cs"
                double* csharp2cuda_temp_3 = &(total);
#line 514 "SequencePathModule.cs"
                double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 514 "SequencePathModule.cs"
                double csharp2cuda_temp_5;
#line 514 "SequencePathModule.cs"
                if (absolute)
                {
#line 514 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = change;
                }
                else
                {
#line 514 "SequencePathModule.cs"
                    csharp2cuda_temp_5 = mathblocks_power(change, order);
                }
                (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
            }
#line 511 "SequencePathModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 516 "SequencePathModule.cs"
#line 516 "SequencePathModule.cs"
    double* csharp2cuda_temp_6 = value;
    (*(csharp2cuda_temp_6) = total);
#line 517 "SequencePathModule.cs"
    return isfinite(total);
}