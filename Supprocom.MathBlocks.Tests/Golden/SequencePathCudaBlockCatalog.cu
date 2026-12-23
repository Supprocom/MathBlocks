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

#line 766 "SequencePathModule.cs"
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

#line 853 "SequencePathModule.cs"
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

#line 766 "SequencePathModule.cs"
__device__ void mathblocks_sequence_masked(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 772 "SequencePathModule.cs"
{
#line 773 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 774 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 775 "SequencePathModule.cs"
    {
#line 776 "SequencePathModule.cs"
        int kind = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 45), 2);
#line 777 "SequencePathModule.cs"
        bool sibling = ((csharp2cuda_i32_and(opcode, 1)) == (0));
#line 778 "SequencePathModule.cs"
        int csharp2cuda_temp_0;
#line 778 "SequencePathModule.cs"
        if (((kind) == (3)))
        {
#line 778 "SequencePathModule.cs"
            csharp2cuda_temp_0 = 2;
        }
        else
        {
#line 778 "SequencePathModule.cs"
            bool csharp2cuda_temp_1;
#line 778 "SequencePathModule.cs"
            if (!(((kind) == (0))))
            {
#line 778 "SequencePathModule.cs"
                csharp2cuda_temp_1 = ((kind) == (2));
            }
            else
            {
#line 778 "SequencePathModule.cs"
                csharp2cuda_temp_1 = true;
            }
#line 778 "SequencePathModule.cs"
            int csharp2cuda_temp_2;
#line 778 "SequencePathModule.cs"
            if (csharp2cuda_temp_1)
            {
#line 778 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 1;
            }
            else
            {
#line 778 "SequencePathModule.cs"
                csharp2cuda_temp_2 = 0;
            }
#line 778 "SequencePathModule.cs"
            csharp2cuda_temp_0 = csharp2cuda_temp_2;
        }
#line 778 "SequencePathModule.cs"
        int parameter_count = csharp2cuda_temp_0;
#line 779 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_3 = (inputs)[0];
#line 779 "SequencePathModule.cs"
        const MathBlockSlot* series = csharp2cuda_temp_3;
#line 780 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_4 = (inputs)[1];
#line 780 "SequencePathModule.cs"
        const MathBlockSlot* presence = csharp2cuda_temp_4;
#line 781 "SequencePathModule.cs"
        int count = (series)->count;
#line 782 "SequencePathModule.cs"
#line 782 "SequencePathModule.cs"
        bool csharp2cuda_temp_5 = mathblocks_sequence_set_vector_shape(output, count);
        if ((!(csharp2cuda_temp_5)))
        {
#line 783 "SequencePathModule.cs"
            return;
        }
#line 784 "SequencePathModule.cs"
#line 784 "SequencePathModule.cs"
        int csharp2cuda_temp_6;
#line 784 "SequencePathModule.cs"
        if (sibling)
        {
#line 784 "SequencePathModule.cs"
            csharp2cuda_temp_6 = 4;
        }
        else
        {
#line 784 "SequencePathModule.cs"
            csharp2cuda_temp_6 = 5;
        }
        if (((input_count) != (csharp2cuda_i32_add(csharp2cuda_temp_6, parameter_count))))
        {
#line 785 "SequencePathModule.cs"
#line 785 "SequencePathModule.cs"
            int* csharp2cuda_temp_7 = &((output)->valid);
            (*(csharp2cuda_temp_7) = 0);
        }
#line 786 "SequencePathModule.cs"
        {
#line 786 "SequencePathModule.cs"
            int index = 0;
            while (true)
            {
#line 786 "SequencePathModule.cs"
                bool csharp2cuda_temp_9 = (output)->valid;
#line 786 "SequencePathModule.cs"
                bool csharp2cuda_temp_10;
#line 786 "SequencePathModule.cs"
                if (csharp2cuda_temp_9)
                {
#line 786 "SequencePathModule.cs"
                    csharp2cuda_temp_10 = ((index) < (input_count));
                }
                else
                {
#line 786 "SequencePathModule.cs"
                    csharp2cuda_temp_10 = false;
                }
                if (!(csharp2cuda_temp_10))
                    break;
#line 787 "SequencePathModule.cs"
                {
#line 788 "SequencePathModule.cs"
                    MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 788 "SequencePathModule.cs"
                    const MathBlockSlot* checked_input = csharp2cuda_temp_11;
#line 789 "SequencePathModule.cs"
#line 789 "SequencePathModule.cs"
                    bool csharp2cuda_temp_12 = (checked_input)->valid;
                    if ((!(csharp2cuda_temp_12)))
                    {
#line 790 "SequencePathModule.cs"
#line 790 "SequencePathModule.cs"
                        int* csharp2cuda_temp_13 = &((output)->valid);
                        (*(csharp2cuda_temp_13) = 0);
                    }
                }
#line 786 "SequencePathModule.cs"
                int* csharp2cuda_temp_8 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
            }
        }
#line 792 "SequencePathModule.cs"
#line 792 "SequencePathModule.cs"
        bool csharp2cuda_temp_14 = (output)->valid;
#line 792 "SequencePathModule.cs"
        bool csharp2cuda_temp_15;
#line 792 "SequencePathModule.cs"
        if (csharp2cuda_temp_14)
        {
#line 792 "SequencePathModule.cs"
            int csharp2cuda_temp_16 = (presence)->count;
#line 792 "SequencePathModule.cs"
            csharp2cuda_temp_15 = ((csharp2cuda_temp_16) != (count));
        }
        else
        {
#line 792 "SequencePathModule.cs"
            csharp2cuda_temp_15 = false;
        }
        if (csharp2cuda_temp_15)
        {
#line 793 "SequencePathModule.cs"
#line 793 "SequencePathModule.cs"
            int* csharp2cuda_temp_17 = &((output)->valid);
            (*(csharp2cuda_temp_17) = 0);
        }
#line 794 "SequencePathModule.cs"
        float first = 0.0f;
#line 795 "SequencePathModule.cs"
        float second = 0.0f;
#line 796 "SequencePathModule.cs"
        float width_value = 0.0f;
#line 797 "SequencePathModule.cs"
        float missing_value = 0.0f;
#line 798 "SequencePathModule.cs"
        float fill = 0.0f;
#line 799 "SequencePathModule.cs"
        if ((output)->valid)
#line 800 "SequencePathModule.cs"
        {
#line 801 "SequencePathModule.cs"
            if (((parameter_count) > (0)))
#line 802 "SequencePathModule.cs"
            {
#line 803 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_18 = (inputs)[2];
#line 803 "SequencePathModule.cs"
                const MathBlockSlot* first_slot = csharp2cuda_temp_18;
#line 804 "SequencePathModule.cs"
#line 804 "SequencePathModule.cs"
                float* csharp2cuda_temp_19 = &(first);
#line 804 "SequencePathModule.cs"
                float csharp2cuda_temp_20 = (first_slot)->scalar_value;
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
            }
#line 806 "SequencePathModule.cs"
            if (((parameter_count) > (1)))
#line 807 "SequencePathModule.cs"
            {
#line 808 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_21 = (inputs)[3];
#line 808 "SequencePathModule.cs"
                const MathBlockSlot* second_slot = csharp2cuda_temp_21;
#line 809 "SequencePathModule.cs"
#line 809 "SequencePathModule.cs"
                float* csharp2cuda_temp_22 = &(second);
#line 809 "SequencePathModule.cs"
                float csharp2cuda_temp_23 = (second_slot)->scalar_value;
                (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
            }
#line 811 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_24 = (inputs)[csharp2cuda_i32_add(2, parameter_count)];
#line 811 "SequencePathModule.cs"
            const MathBlockSlot* width_slot = csharp2cuda_temp_24;
#line 812 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_add(3, parameter_count)];
#line 812 "SequencePathModule.cs"
            const MathBlockSlot* missing_slot = csharp2cuda_temp_25;
#line 813 "SequencePathModule.cs"
#line 813 "SequencePathModule.cs"
            float* csharp2cuda_temp_26 = &(width_value);
#line 813 "SequencePathModule.cs"
            float csharp2cuda_temp_27 = (width_slot)->scalar_value;
            (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
#line 814 "SequencePathModule.cs"
#line 814 "SequencePathModule.cs"
            float* csharp2cuda_temp_28 = &(missing_value);
#line 814 "SequencePathModule.cs"
            float csharp2cuda_temp_29 = (missing_slot)->scalar_value;
            (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 815 "SequencePathModule.cs"
            if ((!(sibling)))
#line 816 "SequencePathModule.cs"
            {
#line 817 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_30 = (inputs)[csharp2cuda_i32_add(4, parameter_count)];
#line 817 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_30;
#line 818 "SequencePathModule.cs"
#line 818 "SequencePathModule.cs"
                float* csharp2cuda_temp_31 = &(fill);
#line 818 "SequencePathModule.cs"
                float csharp2cuda_temp_32 = (fill_slot)->scalar_value;
                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
            }
#line 820 "SequencePathModule.cs"
#line 820 "SequencePathModule.cs"
            bool csharp2cuda_temp_33;
#line 820 "SequencePathModule.cs"
            if (((kind) == (0)))
            {
#line 820 "SequencePathModule.cs"
                bool csharp2cuda_temp_34;
#line 820 "SequencePathModule.cs"
                if (((first) > (0.0f)))
                {
#line 820 "SequencePathModule.cs"
                    csharp2cuda_temp_34 = ((first) <= (1.0f));
                }
                else
                {
#line 820 "SequencePathModule.cs"
                    csharp2cuda_temp_34 = false;
                }
#line 820 "SequencePathModule.cs"
                csharp2cuda_temp_33 = (!(csharp2cuda_temp_34));
            }
            else
            {
#line 820 "SequencePathModule.cs"
                csharp2cuda_temp_33 = false;
            }
            if (csharp2cuda_temp_33)
            {
#line 821 "SequencePathModule.cs"
#line 821 "SequencePathModule.cs"
                int* csharp2cuda_temp_35 = &((output)->valid);
                (*(csharp2cuda_temp_35) = 0);
            }
#line 822 "SequencePathModule.cs"
#line 822 "SequencePathModule.cs"
            bool csharp2cuda_temp_36;
#line 822 "SequencePathModule.cs"
            if (((kind) == (3)))
            {
#line 822 "SequencePathModule.cs"
                csharp2cuda_temp_36 = (!(((first) < (second))));
            }
            else
            {
#line 822 "SequencePathModule.cs"
                csharp2cuda_temp_36 = false;
            }
            if (csharp2cuda_temp_36)
            {
#line 823 "SequencePathModule.cs"
#line 823 "SequencePathModule.cs"
                int* csharp2cuda_temp_37 = &((output)->valid);
                (*(csharp2cuda_temp_37) = 0);
            }
#line 824 "SequencePathModule.cs"
#line 824 "SequencePathModule.cs"
            bool csharp2cuda_temp_38;
#line 824 "SequencePathModule.cs"
            if (!((!(((__fsub_rn(width_value, width_value)) == (0.0f))))))
            {
#line 824 "SequencePathModule.cs"
                csharp2cuda_temp_38 = (!(((width_value) >= (1.0f))));
            }
            else
            {
#line 824 "SequencePathModule.cs"
                csharp2cuda_temp_38 = true;
            }
#line 824 "SequencePathModule.cs"
            bool csharp2cuda_temp_39;
#line 824 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_38))
            {
#line 824 "SequencePathModule.cs"
                csharp2cuda_temp_39 = ((width_value) != (truncf(width_value)));
            }
            else
            {
#line 824 "SequencePathModule.cs"
                csharp2cuda_temp_39 = true;
            }
            if (csharp2cuda_temp_39)
            {
#line 825 "SequencePathModule.cs"
#line 825 "SequencePathModule.cs"
                int* csharp2cuda_temp_40 = &((output)->valid);
                (*(csharp2cuda_temp_40) = 0);
            }
#line 826 "SequencePathModule.cs"
#line 826 "SequencePathModule.cs"
            bool csharp2cuda_temp_41;
#line 826 "SequencePathModule.cs"
            if (!((!(((missing_value) >= (0.0f))))))
            {
#line 826 "SequencePathModule.cs"
                csharp2cuda_temp_41 = ((missing_value) != (truncf(missing_value)));
            }
            else
            {
#line 826 "SequencePathModule.cs"
                csharp2cuda_temp_41 = true;
            }
#line 826 "SequencePathModule.cs"
            bool csharp2cuda_temp_42;
#line 826 "SequencePathModule.cs"
            if (!(csharp2cuda_temp_41))
            {
#line 826 "SequencePathModule.cs"
                csharp2cuda_temp_42 = (!(((missing_value) < (width_value))));
            }
            else
            {
#line 826 "SequencePathModule.cs"
                csharp2cuda_temp_42 = true;
            }
            if (csharp2cuda_temp_42)
            {
#line 827 "SequencePathModule.cs"
#line 827 "SequencePathModule.cs"
                int* csharp2cuda_temp_43 = &((output)->valid);
                (*(csharp2cuda_temp_43) = 0);
            }
        }
#line 829 "SequencePathModule.cs"
        if ((output)->valid)
#line 830 "SequencePathModule.cs"
        {
#line 831 "SequencePathModule.cs"
            int csharp2cuda_temp_44;
#line 831 "SequencePathModule.cs"
            if (((width_value) < (__fadd_rn(((float)(count)), 1.0f))))
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_44 = csharp2cuda_f64_to_i32(width_value);
            }
            else
            {
#line 831 "SequencePathModule.cs"
                csharp2cuda_temp_44 = csharp2cuda_i32_add(count, 1);
            }
#line 831 "SequencePathModule.cs"
            int width = csharp2cuda_temp_44;
#line 832 "SequencePathModule.cs"
            int csharp2cuda_temp_45;
#line 832 "SequencePathModule.cs"
            if (((missing_value) < (((float)(count)))))
            {
#line 832 "SequencePathModule.cs"
                csharp2cuda_temp_45 = csharp2cuda_f64_to_i32(missing_value);
            }
            else
            {
#line 832 "SequencePathModule.cs"
                csharp2cuda_temp_45 = count;
            }
#line 832 "SequencePathModule.cs"
            int missing = csharp2cuda_temp_45;
#line 835 "SequencePathModule.cs"
            int csharp2cuda_temp_46;
#line 835 "SequencePathModule.cs"
            if (sibling)
            {
#line 835 "SequencePathModule.cs"
                csharp2cuda_temp_46 = 1;
            }
            else
            {
#line 835 "SequencePathModule.cs"
                csharp2cuda_temp_46 = 0;
            }
#line 836 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_47 = (series)->data_pointer;
#line 837 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_48 = (presence)->data_pointer;
#line 844 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_49 = (output)->scratch_pointer;
#line 845 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_50 = (output)->data_pointer;
#line 846 "SequencePathModule.cs"
            unsigned long long csharp2cuda_temp_51 = (output)->data_pointer;
#line 833 "SequencePathModule.cs"
            int masked_finite = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedWindow_Expanding_e39840e81377067f(kind, csharp2cuda_temp_46, ((float*)(csharp2cuda_temp_47)), ((int*)(csharp2cuda_temp_48)), count, first, second, width, missing, fill, ((float*)(csharp2cuda_temp_49)), ((float*)(csharp2cuda_temp_50)), ((int*)(csharp2cuda_temp_51)));
#line 847 "SequencePathModule.cs"
            if (((masked_finite) == (0)))
            {
#line 848 "SequencePathModule.cs"
#line 848 "SequencePathModule.cs"
                int* csharp2cuda_temp_52 = &((output)->valid);
                (*(csharp2cuda_temp_52) = 0);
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
#line 710 "SequencePathModule.cs"
    int csharp2cuda_temp_23 = (series)->count;
#line 710 "SequencePathModule.cs"
    bool csharp2cuda_temp_24 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_23);
    if ((!(csharp2cuda_temp_24)))
    {
#line 711 "SequencePathModule.cs"
        return;
    }
#line 712 "SequencePathModule.cs"
#line 712 "SequencePathModule.cs"
    bool csharp2cuda_temp_25;
#line 712 "SequencePathModule.cs"
    if (((thread) == (0)))
    {
#line 712 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (flags)->count;
#line 712 "SequencePathModule.cs"
        int csharp2cuda_temp_27 = (series)->count;
#line 712 "SequencePathModule.cs"
        bool csharp2cuda_temp_28;
#line 712 "SequencePathModule.cs"
        if (!(((csharp2cuda_temp_26) != (csharp2cuda_temp_27))))
        {
#line 712 "SequencePathModule.cs"
            int csharp2cuda_temp_29 = (counts_slot)->count;
#line 712 "SequencePathModule.cs"
            int csharp2cuda_temp_30 = (series)->count;
#line 712 "SequencePathModule.cs"
            csharp2cuda_temp_28 = ((csharp2cuda_temp_29) != (csharp2cuda_temp_30));
        }
        else
        {
#line 712 "SequencePathModule.cs"
            csharp2cuda_temp_28 = true;
        }
#line 712 "SequencePathModule.cs"
        bool csharp2cuda_temp_31;
#line 712 "SequencePathModule.cs"
        if (!(csharp2cuda_temp_28))
        {
#line 712 "SequencePathModule.cs"
            csharp2cuda_temp_31 = (!(offsets_valid));
        }
        else
        {
#line 712 "SequencePathModule.cs"
            csharp2cuda_temp_31 = true;
        }
#line 712 "SequencePathModule.cs"
        csharp2cuda_temp_25 = csharp2cuda_temp_31;
    }
    else
    {
#line 712 "SequencePathModule.cs"
        csharp2cuda_temp_25 = false;
    }
    if (csharp2cuda_temp_25)
    {
#line 713 "SequencePathModule.cs"
#line 713 "SequencePathModule.cs"
        int* csharp2cuda_temp_32 = &((output)->valid);
        (*(csharp2cuda_temp_32) = 0);
    }
#line 714 "SequencePathModule.cs"
    __syncthreads();
#line 715 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_33 = (series)->data_pointer;
#line 715 "SequencePathModule.cs"
    const float* values = ((float*)(csharp2cuda_temp_33));
#line 716 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_34 = (flags)->data_pointer;
#line 716 "SequencePathModule.cs"
    const int* values_valid = ((int*)(csharp2cuda_temp_34));
#line 717 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_35 = (counts_slot)->data_pointer;
#line 717 "SequencePathModule.cs"
    const float* counts = ((float*)(csharp2cuda_temp_35));
#line 718 "SequencePathModule.cs"
    {
#line 718 "SequencePathModule.cs"
        int index = thread;
        while (true)
        {
#line 718 "SequencePathModule.cs"
            bool csharp2cuda_temp_38 = (output)->valid;
#line 718 "SequencePathModule.cs"
            bool csharp2cuda_temp_39;
#line 718 "SequencePathModule.cs"
            if (csharp2cuda_temp_38)
            {
#line 718 "SequencePathModule.cs"
                int csharp2cuda_temp_40 = (series)->count;
#line 718 "SequencePathModule.cs"
                csharp2cuda_temp_39 = ((index) < (csharp2cuda_temp_40));
            }
            else
            {
#line 718 "SequencePathModule.cs"
                csharp2cuda_temp_39 = false;
            }
            if (!(csharp2cuda_temp_39))
                break;
#line 719 "SequencePathModule.cs"
            {
#line 720 "SequencePathModule.cs"
#line 720 "SequencePathModule.cs"
                float csharp2cuda_temp_41 = (counts)[index];
#line 720 "SequencePathModule.cs"
                bool csharp2cuda_temp_42;
#line 720 "SequencePathModule.cs"
                if (!((!(((csharp2cuda_temp_41) >= (0.0f))))))
                {
#line 720 "SequencePathModule.cs"
                    float csharp2cuda_temp_43 = (counts)[index];
#line 720 "SequencePathModule.cs"
                    float csharp2cuda_temp_44 = (counts)[index];
#line 720 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (truncf(csharp2cuda_temp_44)));
                }
                else
                {
#line 720 "SequencePathModule.cs"
                    csharp2cuda_temp_42 = true;
                }
                if (csharp2cuda_temp_42)
                {
#line 721 "SequencePathModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 718 "SequencePathModule.cs"
            int* csharp2cuda_temp_36 = &(index);
#line 718 "SequencePathModule.cs"
            int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
            (*(csharp2cuda_temp_36) = csharp2cuda_i32_add(csharp2cuda_temp_37, blockDim.x));
        }
    }
#line 723 "SequencePathModule.cs"
    __syncthreads();
#line 724 "SequencePathModule.cs"
#line 724 "SequencePathModule.cs"
    bool csharp2cuda_temp_45 = (output)->valid;
    if ((!(csharp2cuda_temp_45)))
    {
#line 725 "SequencePathModule.cs"
        return;
    }
#line 727 "SequencePathModule.cs"
    float no_match = 0.0f;
#line 728 "SequencePathModule.cs"
    float fill = 0.0f;
#line 729 "SequencePathModule.cs"
    if ((!(validity)))
#line 730 "SequencePathModule.cs"
    {
#line 731 "SequencePathModule.cs"
        MathBlockSlot* csharp2cuda_temp_46 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 731 "SequencePathModule.cs"
        const MathBlockSlot* fill_slot = csharp2cuda_temp_46;
#line 732 "SequencePathModule.cs"
#line 732 "SequencePathModule.cs"
        float* csharp2cuda_temp_47 = &(fill);
#line 732 "SequencePathModule.cs"
        float csharp2cuda_temp_48 = (fill_slot)->scalar_value;
        (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 733 "SequencePathModule.cs"
        if (((kind) == (0)))
#line 734 "SequencePathModule.cs"
        {
#line 735 "SequencePathModule.cs"
            MathBlockSlot* csharp2cuda_temp_49 = (inputs)[5];
#line 735 "SequencePathModule.cs"
            const MathBlockSlot* no_match_slot = csharp2cuda_temp_49;
#line 736 "SequencePathModule.cs"
#line 736 "SequencePathModule.cs"
            float* csharp2cuda_temp_50 = &(no_match);
#line 736 "SequencePathModule.cs"
            float csharp2cuda_temp_51 = (no_match_slot)->scalar_value;
            (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
        }
    }
#line 739 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_52 = (output)->data_pointer;
#line 739 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_52));
#line 740 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_53 = (output)->data_pointer;
#line 740 "SequencePathModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_53));
#line 741 "SequencePathModule.cs"
    {
#line 741 "SequencePathModule.cs"
        int row = thread;
        while (true)
        {
#line 741 "SequencePathModule.cs"
            int csharp2cuda_temp_56 = (series)->count;
            if (!(((row) < (csharp2cuda_temp_56))))
                break;
#line 742 "SequencePathModule.cs"
            {
#line 743 "SequencePathModule.cs"
                float value = 0.0f;
#line 745 "SequencePathModule.cs"
                int csharp2cuda_temp_57 = (series)->count;
#line 745 "SequencePathModule.cs"
                float* csharp2cuda_temp_58 = &(value);
#line 744 "SequencePathModule.cs"
                bool row_valid = mathblocks_sequence_offset_row(kind, values, values_valid, counts, csharp2cuda_temp_57, row, start, end, no_match, csharp2cuda_temp_58);
#line 746 "SequencePathModule.cs"
                if (validity)
                {
#line 747 "SequencePathModule.cs"
#line 747 "SequencePathModule.cs"
                    int* csharp2cuda_temp_59 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_59) = row_valid);
                }
                else
                {
#line 749 "SequencePathModule.cs"
#line 749 "SequencePathModule.cs"
                    float* csharp2cuda_temp_60 = &((result)[row]);
#line 749 "SequencePathModule.cs"
                    float csharp2cuda_temp_61;
#line 749 "SequencePathModule.cs"
                    if (row_valid)
                    {
#line 749 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = value;
                    }
                    else
                    {
#line 749 "SequencePathModule.cs"
                        csharp2cuda_temp_61 = fill;
                    }
                    (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
                }
            }
#line 741 "SequencePathModule.cs"
            int* csharp2cuda_temp_54 = &(row);
#line 741 "SequencePathModule.cs"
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

#line 853 "SequencePathModule.cs"
__device__ void mathblocks_sequence_path_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 859 "SequencePathModule.cs"
{
#line 860 "SequencePathModule.cs"
    int thread = threadIdx.x;
#line 861 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 861 "SequencePathModule.cs"
    if (((input_count) > (0)))
    {
#line 861 "SequencePathModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 861 "SequencePathModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 861 "SequencePathModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 862 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 862 "SequencePathModule.cs"
    if (((input_count) > (1)))
    {
#line 862 "SequencePathModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 862 "SequencePathModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 862 "SequencePathModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 863 "SequencePathModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 863 "SequencePathModule.cs"
    if (((input_count) > (2)))
    {
#line 863 "SequencePathModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 863 "SequencePathModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 863 "SequencePathModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 864 "SequencePathModule.cs"
    if (((thread) == (0)))
#line 865 "SequencePathModule.cs"
    {
#line 866 "SequencePathModule.cs"
#line 866 "SequencePathModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 867 "SequencePathModule.cs"
#line 867 "SequencePathModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 868 "SequencePathModule.cs"
#line 868 "SequencePathModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 869 "SequencePathModule.cs"
#line 869 "SequencePathModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 870 "SequencePathModule.cs"
#line 870 "SequencePathModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 870 "SequencePathModule.cs"
        bool csharp2cuda_temp_8;
#line 870 "SequencePathModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 870 "SequencePathModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 870 "SequencePathModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 871 "SequencePathModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 872 "SequencePathModule.cs"
#line 872 "SequencePathModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 872 "SequencePathModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 872 "SequencePathModule.cs"
            bool csharp2cuda_temp_11;
#line 872 "SequencePathModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 872 "SequencePathModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 872 "SequencePathModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 873 "SequencePathModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 874 "SequencePathModule.cs"
#line 874 "SequencePathModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 874 "SequencePathModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 874 "SequencePathModule.cs"
            bool csharp2cuda_temp_14;
#line 874 "SequencePathModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 874 "SequencePathModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 874 "SequencePathModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 876 "SequencePathModule.cs"
    __syncthreads();
#line 877 "SequencePathModule.cs"
#line 877 "SequencePathModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 878 "SequencePathModule.cs"
        return;
    }
#line 880 "SequencePathModule.cs"
    float* csharp2cuda_temp_16;
#line 880 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 880 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 880 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 880 "SequencePathModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 880 "SequencePathModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 881 "SequencePathModule.cs"
    float* csharp2cuda_temp_18;
#line 881 "SequencePathModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 881 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 881 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 881 "SequencePathModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 881 "SequencePathModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 882 "SequencePathModule.cs"
    int* csharp2cuda_temp_20;
#line 882 "SequencePathModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 882 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
    }
    else
    {
#line 882 "SequencePathModule.cs"
        unsigned long long csharp2cuda_temp_21 = (first)->data_pointer;
#line 882 "SequencePathModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
    }
#line 882 "SequencePathModule.cs"
    const int* boolean_a = csharp2cuda_temp_20;
#line 883 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 883 "SequencePathModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
#line 884 "SequencePathModule.cs"
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 884 "SequencePathModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 890 "SequencePathModule.cs"
    if (((opcode) == (0)))
#line 891 "SequencePathModule.cs"
    {
#line 892 "SequencePathModule.cs"
        int csharp2cuda_temp_24 = (first)->count;
#line 892 "SequencePathModule.cs"
        int csharp2cuda_temp_25 = (second)->count;
#line 892 "SequencePathModule.cs"
        int convolution_count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_24, csharp2cuda_temp_25), 1);
#line 893 "SequencePathModule.cs"
#line 893 "SequencePathModule.cs"
        int csharp2cuda_temp_26 = (first)->count;
#line 893 "SequencePathModule.cs"
        bool csharp2cuda_temp_27;
#line 893 "SequencePathModule.cs"
        if (((csharp2cuda_temp_26) > (0)))
        {
#line 893 "SequencePathModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 893 "SequencePathModule.cs"
            csharp2cuda_temp_27 = ((csharp2cuda_temp_28) > (0));
        }
        else
        {
#line 893 "SequencePathModule.cs"
            csharp2cuda_temp_27 = false;
        }
#line 893 "SequencePathModule.cs"
        bool csharp2cuda_temp_29;
#line 893 "SequencePathModule.cs"
        if (csharp2cuda_temp_27)
        {
#line 893 "SequencePathModule.cs"
            csharp2cuda_temp_29 = mathblocks_result_fits(output, ((long long)(convolution_count)));
        }
        else
        {
#line 893 "SequencePathModule.cs"
            csharp2cuda_temp_29 = false;
        }
        if (csharp2cuda_temp_29)
#line 894 "SequencePathModule.cs"
        {
#line 895 "SequencePathModule.cs"
            {
#line 895 "SequencePathModule.cs"
                int output_index = thread;
                while (true)
                {
                    if (!(((output_index) < (convolution_count))))
                        break;
#line 896 "SequencePathModule.cs"
                    {
#line 897 "SequencePathModule.cs"
                        int csharp2cuda_temp_32 = (second)->count;
#line 897 "SequencePathModule.cs"
                        int low = csharp2cuda_i32_sub(output_index, csharp2cuda_i32_sub(csharp2cuda_temp_32, 1));
#line 898 "SequencePathModule.cs"
                        int csharp2cuda_temp_33;
#line 898 "SequencePathModule.cs"
                        if (((low) > (0)))
                        {
#line 898 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = low;
                        }
                        else
                        {
#line 898 "SequencePathModule.cs"
                            csharp2cuda_temp_33 = 0;
                        }
#line 898 "SequencePathModule.cs"
                        int left_start = csharp2cuda_temp_33;
#line 899 "SequencePathModule.cs"
                        int csharp2cuda_temp_34 = (first)->count;
#line 899 "SequencePathModule.cs"
                        int csharp2cuda_temp_35;
#line 899 "SequencePathModule.cs"
                        if (((output_index) < (csharp2cuda_i32_sub(csharp2cuda_temp_34, 1))))
                        {
#line 899 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = output_index;
                        }
                        else
                        {
#line 899 "SequencePathModule.cs"
                            int csharp2cuda_temp_36 = (first)->count;
#line 899 "SequencePathModule.cs"
                            csharp2cuda_temp_35 = csharp2cuda_i32_sub(csharp2cuda_temp_36, 1);
                        }
#line 899 "SequencePathModule.cs"
                        int left_end = csharp2cuda_temp_35;
#line 900 "SequencePathModule.cs"
                        float sum = 0.0f;
#line 901 "SequencePathModule.cs"
                        {
#line 901 "SequencePathModule.cs"
                            int left = left_start;
                            while (true)
                            {
                                if (!(((left) <= (left_end))))
                                    break;
#line 902 "SequencePathModule.cs"
#line 902 "SequencePathModule.cs"
                                float* csharp2cuda_temp_38 = &(sum);
#line 902 "SequencePathModule.cs"
                                float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
#line 902 "SequencePathModule.cs"
                                float csharp2cuda_temp_40 = (a)[left];
#line 902 "SequencePathModule.cs"
                                float csharp2cuda_temp_41 = (b)[csharp2cuda_i32_sub(output_index, left)];
                                (*(csharp2cuda_temp_38) = __fadd_rn(csharp2cuda_temp_39, __fmul_rn(csharp2cuda_temp_40, csharp2cuda_temp_41)));
#line 901 "SequencePathModule.cs"
                                int* csharp2cuda_temp_37 = &(left);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
                            }
                        }
#line 903 "SequencePathModule.cs"
#line 903 "SequencePathModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[output_index]);
                        (*(csharp2cuda_temp_42) = sum);
                    }
#line 895 "SequencePathModule.cs"
                    int* csharp2cuda_temp_30 = &(output_index);
#line 895 "SequencePathModule.cs"
                    int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, blockDim.x));
                }
            }
        }
#line 906 "SequencePathModule.cs"
        __syncthreads();
    }
#line 909 "SequencePathModule.cs"
    switch (opcode)
    {
#line 911 "SequencePathModule.cs"
        case 0:
#line 912 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 913 "SequencePathModule.cs"
            {
#line 914 "SequencePathModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
#line 914 "SequencePathModule.cs"
                int csharp2cuda_temp_44 = (second)->count;
#line 914 "SequencePathModule.cs"
                int count = csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_temp_43, csharp2cuda_temp_44), 1);
#line 915 "SequencePathModule.cs"
#line 915 "SequencePathModule.cs"
                bool csharp2cuda_temp_45 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_45)))
                {
#line 916 "SequencePathModule.cs"
                    break;
                }
#line 917 "SequencePathModule.cs"
#line 917 "SequencePathModule.cs"
                int csharp2cuda_temp_46 = (first)->count;
#line 917 "SequencePathModule.cs"
                bool csharp2cuda_temp_47;
#line 917 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_46) <= (0))))
                {
#line 917 "SequencePathModule.cs"
                    int csharp2cuda_temp_48 = (second)->count;
#line 917 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = ((csharp2cuda_temp_48) <= (0));
                }
                else
                {
#line 917 "SequencePathModule.cs"
                    csharp2cuda_temp_47 = true;
                }
                if (csharp2cuda_temp_47)
                {
#line 918 "SequencePathModule.cs"
#line 918 "SequencePathModule.cs"
                    int* csharp2cuda_temp_49 = &((output)->valid);
                    (*(csharp2cuda_temp_49) = 0);
                }
#line 922 "SequencePathModule.cs"
                bool finite = true;
#line 923 "SequencePathModule.cs"
                {
#line 923 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 923 "SequencePathModule.cs"
                        bool csharp2cuda_temp_51 = (output)->valid;
#line 923 "SequencePathModule.cs"
                        bool csharp2cuda_temp_52;
#line 923 "SequencePathModule.cs"
                        if (csharp2cuda_temp_51)
                        {
#line 923 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = ((index) < (count));
                        }
                        else
                        {
#line 923 "SequencePathModule.cs"
                            csharp2cuda_temp_52 = false;
                        }
                        if (!(csharp2cuda_temp_52))
                            break;
#line 924 "SequencePathModule.cs"
#line 924 "SequencePathModule.cs"
                        float csharp2cuda_temp_53 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_53))))
                        {
#line 925 "SequencePathModule.cs"
#line 925 "SequencePathModule.cs"
                            bool* csharp2cuda_temp_54 = &(finite);
                            (*(csharp2cuda_temp_54) = false);
                        }
#line 923 "SequencePathModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 926 "SequencePathModule.cs"
                if (finite)
                {
#line 927 "SequencePathModule.cs"
                    break;
                }
#line 928 "SequencePathModule.cs"
                {
#line 928 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 928 "SequencePathModule.cs"
                        bool csharp2cuda_temp_56 = (output)->valid;
#line 928 "SequencePathModule.cs"
                        bool csharp2cuda_temp_57;
#line 928 "SequencePathModule.cs"
                        if (csharp2cuda_temp_56)
                        {
#line 928 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = ((index) < (count));
                        }
                        else
                        {
#line 928 "SequencePathModule.cs"
                            csharp2cuda_temp_57 = false;
                        }
                        if (!(csharp2cuda_temp_57))
                            break;
#line 929 "SequencePathModule.cs"
#line 929 "SequencePathModule.cs"
                        float* csharp2cuda_temp_58 = &((result)[index]);
                        (*(csharp2cuda_temp_58) = 0.0f);
#line 928 "SequencePathModule.cs"
                        int* csharp2cuda_temp_55 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                    }
                }
#line 930 "SequencePathModule.cs"
                {
#line 930 "SequencePathModule.cs"
                    int left = 0;
                    while (true)
                    {
#line 930 "SequencePathModule.cs"
                        bool csharp2cuda_temp_60 = (output)->valid;
#line 930 "SequencePathModule.cs"
                        bool csharp2cuda_temp_61;
#line 930 "SequencePathModule.cs"
                        if (csharp2cuda_temp_60)
                        {
#line 930 "SequencePathModule.cs"
                            int csharp2cuda_temp_62 = (first)->count;
#line 930 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = ((left) < (csharp2cuda_temp_62));
                        }
                        else
                        {
#line 930 "SequencePathModule.cs"
                            csharp2cuda_temp_61 = false;
                        }
                        if (!(csharp2cuda_temp_61))
                            break;
#line 931 "SequencePathModule.cs"
                        {
#line 932 "SequencePathModule.cs"
                            {
#line 932 "SequencePathModule.cs"
                                int right = 0;
                                while (true)
                                {
#line 932 "SequencePathModule.cs"
                                    int csharp2cuda_temp_64 = (second)->count;
                                    if (!(((right) < (csharp2cuda_temp_64))))
                                        break;
#line 933 "SequencePathModule.cs"
                                    {
#line 934 "SequencePathModule.cs"
#line 934 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_65 = &((result)[csharp2cuda_i32_add(left, right)]);
#line 934 "SequencePathModule.cs"
                                        float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
#line 934 "SequencePathModule.cs"
                                        float csharp2cuda_temp_67 = (a)[left];
#line 934 "SequencePathModule.cs"
                                        float csharp2cuda_temp_68 = (b)[right];
                                        (*(csharp2cuda_temp_65) = __fadd_rn(csharp2cuda_temp_66, __fmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68)));
#line 935 "SequencePathModule.cs"
#line 935 "SequencePathModule.cs"
                                        float csharp2cuda_temp_69 = (result)[csharp2cuda_i32_add(left, right)];
                                        if ((!(isfinite(csharp2cuda_temp_69))))
                                        {
#line 936 "SequencePathModule.cs"
#line 936 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_70 = &((output)->valid);
                                            (*(csharp2cuda_temp_70) = 0);
                                        }
                                    }
#line 932 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_63 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_63));
                                }
                            }
                        }
#line 930 "SequencePathModule.cs"
                        int* csharp2cuda_temp_59 = &(left);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
                    }
                }
            }
#line 940 "SequencePathModule.cs"
            break;
#line 941 "SequencePathModule.cs"
        case 1:
#line 942 "SequencePathModule.cs"
            {
#line 943 "SequencePathModule.cs"
                int lag = 0;
#line 944 "SequencePathModule.cs"
#line 944 "SequencePathModule.cs"
                float csharp2cuda_temp_71 = (second)->scalar_value;
#line 944 "SequencePathModule.cs"
                int* csharp2cuda_temp_72 = &(lag);
#line 944 "SequencePathModule.cs"
                bool csharp2cuda_temp_73 = mathblocks_sequence_positive_integer(csharp2cuda_temp_71, csharp2cuda_temp_72);
#line 944 "SequencePathModule.cs"
                bool csharp2cuda_temp_74;
#line 944 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_73))))
                {
#line 944 "SequencePathModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 944 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = ((lag) >= (csharp2cuda_temp_75));
                }
                else
                {
#line 944 "SequencePathModule.cs"
                    csharp2cuda_temp_74 = true;
                }
                if (csharp2cuda_temp_74)
#line 945 "SequencePathModule.cs"
                {
#line 946 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 946 "SequencePathModule.cs"
#line 946 "SequencePathModule.cs"
                        int* csharp2cuda_temp_76 = &((output)->valid);
                        (*(csharp2cuda_temp_76) = 0);
                    }
#line 947 "SequencePathModule.cs"
                    break;
                }
#line 949 "SequencePathModule.cs"
#line 949 "SequencePathModule.cs"
                int csharp2cuda_temp_77 = (first)->count;
#line 949 "SequencePathModule.cs"
                bool csharp2cuda_temp_78 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_sub(csharp2cuda_temp_77, lag));
                if ((!(csharp2cuda_temp_78)))
                {
#line 950 "SequencePathModule.cs"
                    break;
                }
#line 951 "SequencePathModule.cs"
                if (((thread) == (0)))
                {
#line 951 "SequencePathModule.cs"
#line 951 "SequencePathModule.cs"
                    float* csharp2cuda_temp_79 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_79) = ((float)(lag)));
                }
#line 952 "SequencePathModule.cs"
                __syncthreads();
#line 953 "SequencePathModule.cs"
                {
#line 953 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 953 "SequencePathModule.cs"
                        bool csharp2cuda_temp_82 = (output)->valid;
#line 953 "SequencePathModule.cs"
                        bool csharp2cuda_temp_83;
#line 953 "SequencePathModule.cs"
                        if (csharp2cuda_temp_82)
                        {
#line 953 "SequencePathModule.cs"
                            int csharp2cuda_temp_84 = (output)->count;
#line 953 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = ((index) < (csharp2cuda_temp_84));
                        }
                        else
                        {
#line 953 "SequencePathModule.cs"
                            csharp2cuda_temp_83 = false;
                        }
                        if (!(csharp2cuda_temp_83))
                            break;
#line 954 "SequencePathModule.cs"
                        {
#line 955 "SequencePathModule.cs"
#line 955 "SequencePathModule.cs"
                            float* csharp2cuda_temp_85 = &((result)[index]);
#line 955 "SequencePathModule.cs"
                            float csharp2cuda_temp_86 = (a)[csharp2cuda_i32_add(index, lag)];
#line 955 "SequencePathModule.cs"
                            float csharp2cuda_temp_87 = (a)[index];
                            (*(csharp2cuda_temp_85) = __fsub_rn(csharp2cuda_temp_86, csharp2cuda_temp_87));
#line 956 "SequencePathModule.cs"
#line 956 "SequencePathModule.cs"
                            float csharp2cuda_temp_88 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_88))))
                            {
#line 956 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 953 "SequencePathModule.cs"
                        int* csharp2cuda_temp_80 = &(index);
#line 953 "SequencePathModule.cs"
                        int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                        (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, blockDim.x));
                    }
                }
#line 958 "SequencePathModule.cs"
                break;
            }
#line 960 "SequencePathModule.cs"
        case 2:
#line 961 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 962 "SequencePathModule.cs"
            {
#line 963 "SequencePathModule.cs"
                float alpha = (second)->scalar_value;
#line 964 "SequencePathModule.cs"
#line 964 "SequencePathModule.cs"
                int csharp2cuda_temp_89 = (first)->count;
#line 964 "SequencePathModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_89);
                if ((!(csharp2cuda_temp_90)))
                {
#line 965 "SequencePathModule.cs"
                    break;
                }
#line 966 "SequencePathModule.cs"
#line 966 "SequencePathModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 966 "SequencePathModule.cs"
                bool csharp2cuda_temp_92;
#line 966 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_91) <= (0))))
                {
#line 966 "SequencePathModule.cs"
                    bool csharp2cuda_temp_93;
#line 966 "SequencePathModule.cs"
                    if (((alpha) > (0.0f)))
                    {
#line 966 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = ((alpha) <= (1.0f));
                    }
                    else
                    {
#line 966 "SequencePathModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
#line 966 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = (!(csharp2cuda_temp_93));
                }
                else
                {
#line 966 "SequencePathModule.cs"
                    csharp2cuda_temp_92 = true;
                }
                if (csharp2cuda_temp_92)
                {
#line 967 "SequencePathModule.cs"
#line 967 "SequencePathModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
                    (*(csharp2cuda_temp_94) = 0);
                }
#line 968 "SequencePathModule.cs"
                if ((output)->valid)
#line 969 "SequencePathModule.cs"
                {
#line 970 "SequencePathModule.cs"
#line 970 "SequencePathModule.cs"
                    float* csharp2cuda_temp_95 = &((result)[0]);
#line 970 "SequencePathModule.cs"
                    float csharp2cuda_temp_96 = (a)[0];
                    (*(csharp2cuda_temp_95) = csharp2cuda_temp_96);
#line 971 "SequencePathModule.cs"
                    {
#line 971 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 971 "SequencePathModule.cs"
                            int csharp2cuda_temp_98 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_98))))
                                break;
#line 972 "SequencePathModule.cs"
                            {
#line 973 "SequencePathModule.cs"
#line 973 "SequencePathModule.cs"
                                float* csharp2cuda_temp_99 = &((result)[index]);
#line 973 "SequencePathModule.cs"
                                float csharp2cuda_temp_100 = (a)[index];
#line 973 "SequencePathModule.cs"
                                float csharp2cuda_temp_101 = (result)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_99) = __fadd_rn(__fmul_rn(alpha, csharp2cuda_temp_100), __fmul_rn(__fsub_rn(1.0f, alpha), csharp2cuda_temp_101)));
#line 974 "SequencePathModule.cs"
#line 974 "SequencePathModule.cs"
                                float csharp2cuda_temp_102 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_102))))
                                {
#line 975 "SequencePathModule.cs"
#line 975 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_103 = &((output)->valid);
                                    (*(csharp2cuda_temp_103) = 0);
                                }
                            }
#line 971 "SequencePathModule.cs"
                            int* csharp2cuda_temp_97 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
                        }
                    }
                }
            }
#line 979 "SequencePathModule.cs"
            break;
#line 980 "SequencePathModule.cs"
        case 3:
        case 6:
#line 982 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 983 "SequencePathModule.cs"
            {
#line 984 "SequencePathModule.cs"
                int width = 0;
#line 985 "SequencePathModule.cs"
#line 985 "SequencePathModule.cs"
                float csharp2cuda_temp_104 = (second)->scalar_value;
#line 985 "SequencePathModule.cs"
                int* csharp2cuda_temp_105 = &(width);
#line 985 "SequencePathModule.cs"
                bool csharp2cuda_temp_106 = mathblocks_sequence_positive_integer(csharp2cuda_temp_104, csharp2cuda_temp_105);
#line 985 "SequencePathModule.cs"
                bool csharp2cuda_temp_107;
#line 985 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_106))))
                {
#line 986 "SequencePathModule.cs"
                    int csharp2cuda_temp_108 = (first)->count;
#line 985 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = ((width) > (csharp2cuda_temp_108));
                }
                else
                {
#line 985 "SequencePathModule.cs"
                    csharp2cuda_temp_107 = true;
                }
#line 985 "SequencePathModule.cs"
                bool csharp2cuda_temp_109;
#line 985 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_107))
                {
#line 985 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 985 "SequencePathModule.cs"
                    csharp2cuda_temp_109 = true;
                }
                if (csharp2cuda_temp_109)
#line 987 "SequencePathModule.cs"
                {
#line 988 "SequencePathModule.cs"
#line 988 "SequencePathModule.cs"
                    int* csharp2cuda_temp_110 = &((output)->valid);
                    (*(csharp2cuda_temp_110) = 0);
                }
                else
#line 991 "SequencePathModule.cs"
                {
#line 992 "SequencePathModule.cs"
#line 992 "SequencePathModule.cs"
                    int csharp2cuda_temp_111 = (first)->count;
#line 992 "SequencePathModule.cs"
                    bool csharp2cuda_temp_112 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_111, width), 1));
                    if ((!(csharp2cuda_temp_112)))
                    {
#line 993 "SequencePathModule.cs"
                        break;
                    }
#line 994 "SequencePathModule.cs"
                    int* deque = ((int*)(scratch));
#line 995 "SequencePathModule.cs"
                    int head = 0;
#line 996 "SequencePathModule.cs"
                    int tail = 0;
#line 997 "SequencePathModule.cs"
                    {
#line 997 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 997 "SequencePathModule.cs"
                            int csharp2cuda_temp_114 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_114))))
                                break;
#line 998 "SequencePathModule.cs"
                            {
#line 999 "SequencePathModule.cs"
                                while (true)
                                {
#line 999 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_115;
#line 999 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 999 "SequencePathModule.cs"
                                        int csharp2cuda_temp_116 = (deque)[head];
#line 999 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = ((csharp2cuda_temp_116) <= (csharp2cuda_i32_sub(index, width)));
                                    }
                                    else
                                    {
#line 999 "SequencePathModule.cs"
                                        csharp2cuda_temp_115 = false;
                                    }
                                    if (!(csharp2cuda_temp_115))
                                        break;
#line 1000 "SequencePathModule.cs"
#line 1000 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_117 = &(head);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_117));
                                }
#line 1001 "SequencePathModule.cs"
                                while (true)
                                {
#line 1001 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_118;
#line 1001 "SequencePathModule.cs"
                                    if (((head) < (tail)))
                                    {
#line 1001 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_119;
#line 1001 "SequencePathModule.cs"
                                        if (((opcode) == (6)))
                                        {
#line 1002 "SequencePathModule.cs"
                                            int csharp2cuda_temp_120 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 1002 "SequencePathModule.cs"
                                            float csharp2cuda_temp_121 = (a)[csharp2cuda_temp_120];
#line 1002 "SequencePathModule.cs"
                                            float csharp2cuda_temp_122 = (a)[index];
#line 1001 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_121) >= (csharp2cuda_temp_122));
                                        }
                                        else
                                        {
#line 1003 "SequencePathModule.cs"
                                            int csharp2cuda_temp_123 = (deque)[csharp2cuda_i32_sub(tail, 1)];
#line 1003 "SequencePathModule.cs"
                                            float csharp2cuda_temp_124 = (a)[csharp2cuda_temp_123];
#line 1003 "SequencePathModule.cs"
                                            float csharp2cuda_temp_125 = (a)[index];
#line 1001 "SequencePathModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_124) <= (csharp2cuda_temp_125));
                                        }
#line 1001 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = csharp2cuda_temp_119;
                                    }
                                    else
                                    {
#line 1001 "SequencePathModule.cs"
                                        csharp2cuda_temp_118 = false;
                                    }
                                    if (!(csharp2cuda_temp_118))
                                        break;
#line 1004 "SequencePathModule.cs"
                                    {
#line 1005 "SequencePathModule.cs"
#line 1005 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_126 = &(tail);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_126));
                                    }
                                }
#line 1007 "SequencePathModule.cs"
#line 1007 "SequencePathModule.cs"
                                int* csharp2cuda_temp_127 = &(tail);
#line 1007 "SequencePathModule.cs"
                                int csharp2cuda_temp_128 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
#line 1007 "SequencePathModule.cs"
                                int* csharp2cuda_temp_129 = &((deque)[csharp2cuda_temp_128]);
                                (*(csharp2cuda_temp_129) = index);
#line 1008 "SequencePathModule.cs"
                                if (((index) >= (csharp2cuda_i32_sub(width, 1))))
                                {
#line 1009 "SequencePathModule.cs"
#line 1009 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_130 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, width), 1)]);
#line 1009 "SequencePathModule.cs"
                                    int csharp2cuda_temp_131 = (deque)[head];
#line 1009 "SequencePathModule.cs"
                                    float csharp2cuda_temp_132 = (a)[csharp2cuda_temp_131];
                                    (*(csharp2cuda_temp_130) = csharp2cuda_temp_132);
                                }
                            }
#line 997 "SequencePathModule.cs"
                            int* csharp2cuda_temp_113 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                        }
                    }
                }
            }
#line 1013 "SequencePathModule.cs"
            break;
#line 1014 "SequencePathModule.cs"
        case 4:
        case 9:
#line 1016 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1017 "SequencePathModule.cs"
            {
#line 1018 "SequencePathModule.cs"
                int width = 0;
#line 1019 "SequencePathModule.cs"
#line 1019 "SequencePathModule.cs"
                float csharp2cuda_temp_133 = (second)->scalar_value;
#line 1019 "SequencePathModule.cs"
                int* csharp2cuda_temp_134 = &(width);
#line 1019 "SequencePathModule.cs"
                bool csharp2cuda_temp_135 = mathblocks_sequence_positive_integer(csharp2cuda_temp_133, csharp2cuda_temp_134);
#line 1019 "SequencePathModule.cs"
                bool csharp2cuda_temp_136;
#line 1019 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_135))))
                {
#line 1019 "SequencePathModule.cs"
                    int csharp2cuda_temp_137 = (first)->count;
#line 1019 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = ((width) > (csharp2cuda_temp_137));
                }
                else
                {
#line 1019 "SequencePathModule.cs"
                    csharp2cuda_temp_136 = true;
                }
                if (csharp2cuda_temp_136)
#line 1020 "SequencePathModule.cs"
                {
#line 1021 "SequencePathModule.cs"
#line 1021 "SequencePathModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
                }
                else
#line 1024 "SequencePathModule.cs"
                {
#line 1025 "SequencePathModule.cs"
#line 1025 "SequencePathModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 1025 "SequencePathModule.cs"
                    bool csharp2cuda_temp_140 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_139, width), 1));
                    if ((!(csharp2cuda_temp_140)))
                    {
#line 1026 "SequencePathModule.cs"
                        break;
                    }
#line 1027 "SequencePathModule.cs"
#line 1027 "SequencePathModule.cs"
                    int csharp2cuda_temp_141 = (first)->count;
                    mathblocks_sequence_rolling_sum(a, csharp2cuda_temp_141, width, result);
#line 1028 "SequencePathModule.cs"
                    if (((opcode) == (4)))
#line 1029 "SequencePathModule.cs"
                    {
#line 1030 "SequencePathModule.cs"
                        float scale = __fdiv_rn(1.0f, ((float)(width)));
#line 1031 "SequencePathModule.cs"
                        {
#line 1031 "SequencePathModule.cs"
                            int index = 0;
                            while (true)
                            {
#line 1031 "SequencePathModule.cs"
                                int csharp2cuda_temp_143 = (output)->count;
                                if (!(((index) < (csharp2cuda_temp_143))))
                                    break;
#line 1032 "SequencePathModule.cs"
#line 1032 "SequencePathModule.cs"
                                float* csharp2cuda_temp_144 = &((result)[index]);
#line 1032 "SequencePathModule.cs"
                                float csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
                                (*(csharp2cuda_temp_144) = __fmul_rn(csharp2cuda_temp_145, scale));
#line 1031 "SequencePathModule.cs"
                                int* csharp2cuda_temp_142 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                            }
                        }
                    }
#line 1034 "SequencePathModule.cs"
                    {
#line 1034 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1034 "SequencePathModule.cs"
                            int csharp2cuda_temp_147 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_147))))
                                break;
#line 1035 "SequencePathModule.cs"
#line 1035 "SequencePathModule.cs"
                            float csharp2cuda_temp_148 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_148))))
                            {
#line 1035 "SequencePathModule.cs"
#line 1035 "SequencePathModule.cs"
                                int* csharp2cuda_temp_149 = &((output)->valid);
                                (*(csharp2cuda_temp_149) = 0);
                            }
#line 1034 "SequencePathModule.cs"
                            int* csharp2cuda_temp_146 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
                        }
                    }
                }
            }
#line 1038 "SequencePathModule.cs"
            break;
#line 1039 "SequencePathModule.cs"
        case 5:
        case 7:
#line 1041 "SequencePathModule.cs"
            {
#line 1042 "SequencePathModule.cs"
                int width = 0;
#line 1043 "SequencePathModule.cs"
                float csharp2cuda_temp_150;
#line 1043 "SequencePathModule.cs"
                if (((opcode) == (5)))
                {
#line 1043 "SequencePathModule.cs"
                    csharp2cuda_temp_150 = 0.5f;
                }
                else
                {
#line 1043 "SequencePathModule.cs"
                    csharp2cuda_temp_150 = (third)->scalar_value;
                }
#line 1043 "SequencePathModule.cs"
                float probability = csharp2cuda_temp_150;
#line 1044 "SequencePathModule.cs"
#line 1044 "SequencePathModule.cs"
                float csharp2cuda_temp_151 = (second)->scalar_value;
#line 1044 "SequencePathModule.cs"
                int* csharp2cuda_temp_152 = &(width);
#line 1044 "SequencePathModule.cs"
                bool csharp2cuda_temp_153 = mathblocks_sequence_positive_integer(csharp2cuda_temp_151, csharp2cuda_temp_152);
#line 1044 "SequencePathModule.cs"
                bool csharp2cuda_temp_154;
#line 1044 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_153))))
                {
#line 1045 "SequencePathModule.cs"
                    int csharp2cuda_temp_155 = (first)->count;
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_154 = ((width) > (csharp2cuda_temp_155));
                }
                else
                {
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_154 = true;
                }
#line 1044 "SequencePathModule.cs"
                bool csharp2cuda_temp_156;
#line 1044 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_154))
                {
#line 1045 "SequencePathModule.cs"
                    bool csharp2cuda_temp_157;
#line 1045 "SequencePathModule.cs"
                    if (((probability) >= (0.0f)))
                    {
#line 1045 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = ((probability) <= (1.0f));
                    }
                    else
                    {
#line 1045 "SequencePathModule.cs"
                        csharp2cuda_temp_157 = false;
                    }
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = (!(csharp2cuda_temp_157));
                }
                else
                {
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_156 = true;
                }
#line 1044 "SequencePathModule.cs"
                bool csharp2cuda_temp_158;
#line 1044 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_156))
                {
#line 1046 "SequencePathModule.cs"
                    bool csharp2cuda_temp_159;
#line 1046 "SequencePathModule.cs"
                    if (((width) > (1)))
                    {
#line 1046 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1046 "SequencePathModule.cs"
                        csharp2cuda_temp_159 = false;
                    }
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = csharp2cuda_temp_159;
                }
                else
                {
#line 1044 "SequencePathModule.cs"
                    csharp2cuda_temp_158 = true;
                }
                if (csharp2cuda_temp_158)
#line 1047 "SequencePathModule.cs"
                {
#line 1048 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1048 "SequencePathModule.cs"
#line 1048 "SequencePathModule.cs"
                        int* csharp2cuda_temp_160 = &((output)->valid);
                        (*(csharp2cuda_temp_160) = 0);
                    }
#line 1049 "SequencePathModule.cs"
                    break;
                }
#line 1051 "SequencePathModule.cs"
#line 1051 "SequencePathModule.cs"
                int csharp2cuda_temp_161 = (first)->count;
#line 1051 "SequencePathModule.cs"
                bool csharp2cuda_temp_162 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_161, width), 1));
                if ((!(csharp2cuda_temp_162)))
                {
#line 1052 "SequencePathModule.cs"
                    break;
                }
#line 1053 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1054 "SequencePathModule.cs"
                {
#line 1056 "SequencePathModule.cs"
#line 1056 "SequencePathModule.cs"
                    float* csharp2cuda_temp_163 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_163) = probability);
#line 1057 "SequencePathModule.cs"
#line 1057 "SequencePathModule.cs"
                    int* csharp2cuda_temp_164 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_164) = width);
                }
#line 1059 "SequencePathModule.cs"
                __syncthreads();
#line 1060 "SequencePathModule.cs"
                if (((width) == (1)))
#line 1061 "SequencePathModule.cs"
                {
#line 1062 "SequencePathModule.cs"
                    {
#line 1062 "SequencePathModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 1062 "SequencePathModule.cs"
                            int csharp2cuda_temp_167 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_167))))
                                break;
#line 1063 "SequencePathModule.cs"
#line 1063 "SequencePathModule.cs"
                            float* csharp2cuda_temp_168 = &((result)[index]);
#line 1063 "SequencePathModule.cs"
                            float csharp2cuda_temp_169 = (a)[index];
                            (*(csharp2cuda_temp_168) = csharp2cuda_temp_169);
#line 1062 "SequencePathModule.cs"
                            int* csharp2cuda_temp_165 = &(index);
#line 1062 "SequencePathModule.cs"
                            int csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
                            (*(csharp2cuda_temp_165) = csharp2cuda_i32_add(csharp2cuda_temp_166, blockDim.x));
                        }
                    }
#line 1064 "SequencePathModule.cs"
                    __syncthreads();
#line 1065 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1066 "SequencePathModule.cs"
                    {
#line 1067 "SequencePathModule.cs"
#line 1067 "SequencePathModule.cs"
                        float* csharp2cuda_temp_170 = &((output)->scalar_value);
#line 1067 "SequencePathModule.cs"
                        int csharp2cuda_temp_171 = (first)->count;
                        (*(csharp2cuda_temp_170) = ((float)(csharp2cuda_temp_171)));
#line 1068 "SequencePathModule.cs"
#line 1068 "SequencePathModule.cs"
                        int* csharp2cuda_temp_172 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_172) = 0);
                    }
#line 1070 "SequencePathModule.cs"
                    break;
                }
#line 1072 "SequencePathModule.cs"
#line 1072 "SequencePathModule.cs"
                bool csharp2cuda_temp_173;
#line 1072 "SequencePathModule.cs"
                if (!(((probability) == (0.0f))))
                {
#line 1072 "SequencePathModule.cs"
                    csharp2cuda_temp_173 = ((probability) == (1.0f));
                }
                else
                {
#line 1072 "SequencePathModule.cs"
                    csharp2cuda_temp_173 = true;
                }
                if (csharp2cuda_temp_173)
#line 1073 "SequencePathModule.cs"
                {
#line 1074 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1075 "SequencePathModule.cs"
                    {
#line 1076 "SequencePathModule.cs"
#line 1078 "SequencePathModule.cs"
                        int csharp2cuda_temp_174 = (first)->count;
                        mathblocks_sequence_rolling_extreme(a, csharp2cuda_temp_174, width, result, ((int*)(scratch)), ((probability) == (0.0f)));
#line 1083 "SequencePathModule.cs"
#line 1083 "SequencePathModule.cs"
                        float* csharp2cuda_temp_175 = &((output)->scalar_value);
#line 1084 "SequencePathModule.cs"
                        int csharp2cuda_temp_176 = (first)->count;
#line 1084 "SequencePathModule.cs"
                        int csharp2cuda_temp_177 = (output)->count;
                        (*(csharp2cuda_temp_175) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_176)), ((long long)(3))), ((long long)(csharp2cuda_temp_177))))));
#line 1085 "SequencePathModule.cs"
#line 1085 "SequencePathModule.cs"
                        int* csharp2cuda_temp_178 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_178) = 0);
                    }
#line 1087 "SequencePathModule.cs"
                    __syncthreads();
#line 1088 "SequencePathModule.cs"
                    break;
                }
#line 1091 "SequencePathModule.cs"
                unsigned char* order_scratch = ((unsigned char*)(scratch));
#line 1092 "SequencePathModule.cs"
#line 1094 "SequencePathModule.cs"
                int csharp2cuda_temp_179 = (first)->count;
                mathblocks_sequence_prepare_order_ranks(a, csharp2cuda_temp_179, order_scratch, output);
#line 1097 "SequencePathModule.cs"
#line 1097 "SequencePathModule.cs"
                bool csharp2cuda_temp_180 = (output)->valid;
                if ((!(csharp2cuda_temp_180)))
                {
#line 1098 "SequencePathModule.cs"
                    break;
                }
#line 1099 "SequencePathModule.cs"
                unsigned long long* first_keys = ((unsigned long long*)(order_scratch));
#line 1100 "SequencePathModule.cs"
                int csharp2cuda_temp_181 = (first)->count;
#line 1100 "SequencePathModule.cs"
                unsigned long long* second_keys = csharp2cuda_pointer_add(first_keys, csharp2cuda_temp_181);
#line 1101 "SequencePathModule.cs"
                int csharp2cuda_temp_182 = (first)->count;
#line 1101 "SequencePathModule.cs"
                int* first_indexes = ((int*)(csharp2cuda_pointer_add(second_keys, csharp2cuda_temp_182)));
#line 1102 "SequencePathModule.cs"
                int csharp2cuda_temp_183 = (first)->count;
#line 1102 "SequencePathModule.cs"
                int* second_indexes = csharp2cuda_pointer_add(first_indexes, csharp2cuda_temp_183);
#line 1103 "SequencePathModule.cs"
                int csharp2cuda_temp_184 = (first)->count;
#line 1103 "SequencePathModule.cs"
                int* ranks = csharp2cuda_pointer_add(second_indexes, csharp2cuda_temp_184);
#line 1104 "SequencePathModule.cs"
                int csharp2cuda_temp_185 = (first)->count;
#line 1104 "SequencePathModule.cs"
                int* lower_heap = csharp2cuda_pointer_add(ranks, csharp2cuda_temp_185);
#line 1105 "SequencePathModule.cs"
                int* upper_heap = csharp2cuda_pointer_add(lower_heap, width);
#line 1106 "SequencePathModule.cs"
                int* positions = csharp2cuda_pointer_add(upper_heap, width);
#line 1107 "SequencePathModule.cs"
                int csharp2cuda_temp_186 = (first)->count;
#line 1107 "SequencePathModule.cs"
                int* kinds = csharp2cuda_pointer_add(positions, csharp2cuda_temp_186);
#line 1108 "SequencePathModule.cs"
                float quantile_position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 1109 "SequencePathModule.cs"
                int lower_index = csharp2cuda_f64_to_i32(floorf(quantile_position));
#line 1110 "SequencePathModule.cs"
                int upper_index = csharp2cuda_f64_to_i32(ceilf(quantile_position));
#line 1111 "SequencePathModule.cs"
                float weight = __fsub_rn(quantile_position, ((float)(lower_index)));
#line 1113 "SequencePathModule.cs"
#line 1113 "SequencePathModule.cs"
                int csharp2cuda_temp_187 = (output)->count;
                if (((csharp2cuda_temp_187) == (1)))
#line 1114 "SequencePathModule.cs"
                {
#line 1115 "SequencePathModule.cs"
                    if (((thread) == (0)))
#line 1116 "SequencePathModule.cs"
                    {
#line 1117 "SequencePathModule.cs"
                        int csharp2cuda_temp_188 = (first_indexes)[lower_index];
#line 1117 "SequencePathModule.cs"
                        float lower_value = (a)[csharp2cuda_temp_188];
#line 1118 "SequencePathModule.cs"
                        int csharp2cuda_temp_189 = (first_indexes)[upper_index];
#line 1118 "SequencePathModule.cs"
                        float upper_value = (a)[csharp2cuda_temp_189];
#line 1119 "SequencePathModule.cs"
#line 1119 "SequencePathModule.cs"
                        float* csharp2cuda_temp_190 = &((result)[0]);
                        (*(csharp2cuda_temp_190) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1120 "SequencePathModule.cs"
#line 1120 "SequencePathModule.cs"
                        int* csharp2cuda_temp_191 = &((output)->valid);
#line 1120 "SequencePathModule.cs"
                        float csharp2cuda_temp_192 = (result)[0];
                        (*(csharp2cuda_temp_191) = isfinite(csharp2cuda_temp_192));
#line 1121 "SequencePathModule.cs"
#line 1121 "SequencePathModule.cs"
                        float* csharp2cuda_temp_193 = &((output)->scalar_value);
#line 1121 "SequencePathModule.cs"
                        int csharp2cuda_temp_194 = (first)->count;
                        (*(csharp2cuda_temp_193) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_194)), ((long long)(64))), ((long long)(2))))));
#line 1122 "SequencePathModule.cs"
#line 1122 "SequencePathModule.cs"
                        int* csharp2cuda_temp_195 = &((output)->boolean_value);
                        (*(csharp2cuda_temp_195) = 64);
                    }
#line 1124 "SequencePathModule.cs"
                    __syncthreads();
#line 1125 "SequencePathModule.cs"
                    break;
                }
#line 1128 "SequencePathModule.cs"
                {
#line 1128 "SequencePathModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 1128 "SequencePathModule.cs"
                        int csharp2cuda_temp_198 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_198))))
                            break;
#line 1129 "SequencePathModule.cs"
                        {
#line 1130 "SequencePathModule.cs"
#line 1130 "SequencePathModule.cs"
                            int* csharp2cuda_temp_199 = &((positions)[index]);
                            (*(csharp2cuda_temp_199) = csharp2cuda_i32_neg(1));
#line 1131 "SequencePathModule.cs"
#line 1131 "SequencePathModule.cs"
                            int* csharp2cuda_temp_200 = &((kinds)[index]);
                            (*(csharp2cuda_temp_200) = csharp2cuda_i32_neg(1));
                        }
#line 1128 "SequencePathModule.cs"
                        int* csharp2cuda_temp_196 = &(index);
#line 1128 "SequencePathModule.cs"
                        int csharp2cuda_temp_197 = *(csharp2cuda_temp_196);
                        (*(csharp2cuda_temp_196) = csharp2cuda_i32_add(csharp2cuda_temp_197, blockDim.x));
                    }
                }
#line 1133 "SequencePathModule.cs"
                __syncthreads();
#line 1134 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1135 "SequencePathModule.cs"
                {
#line 1136 "SequencePathModule.cs"
                    int lower_count = 0;
#line 1137 "SequencePathModule.cs"
                    int upper_count = 0;
#line 1138 "SequencePathModule.cs"
                    int target_lower_count = csharp2cuda_i32_add(lower_index, 1);
#line 1139 "SequencePathModule.cs"
                    {
#line 1139 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (width))))
                                break;
#line 1140 "SequencePathModule.cs"
                            {
#line 1141 "SequencePathModule.cs"
#line 1141 "SequencePathModule.cs"
                                bool csharp2cuda_temp_202;
#line 1141 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
                                {
#line 1141 "SequencePathModule.cs"
                                    csharp2cuda_temp_202 = ((upper_count) == (0));
                                }
                                else
                                {
#line 1141 "SequencePathModule.cs"
                                    csharp2cuda_temp_202 = false;
                                }
                                if (csharp2cuda_temp_202)
#line 1142 "SequencePathModule.cs"
                                {
#line 1143 "SequencePathModule.cs"
#line 1145 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_203 = &(lower_count);
                                    mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_203, index, 0, positions, kinds, ranks, true);
                                }
                                else
                                {
#line 1153 "SequencePathModule.cs"
                                    if (((lower_count) == (0)))
#line 1154 "SequencePathModule.cs"
                                    {
#line 1155 "SequencePathModule.cs"
#line 1157 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_204 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_204, index, 1, positions, kinds, ranks, false);
                                    }
                                    else
                                    {
#line 1165 "SequencePathModule.cs"
#line 1165 "SequencePathModule.cs"
                                        int csharp2cuda_temp_205 = (ranks)[index];
#line 1165 "SequencePathModule.cs"
                                        int csharp2cuda_temp_206 = (lower_heap)[0];
#line 1165 "SequencePathModule.cs"
                                        int csharp2cuda_temp_207 = (ranks)[csharp2cuda_temp_206];
                                        if (((csharp2cuda_temp_205) <= (csharp2cuda_temp_207)))
#line 1166 "SequencePathModule.cs"
                                        {
#line 1167 "SequencePathModule.cs"
#line 1169 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_208 = &(lower_count);
                                            mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_208, index, 0, positions, kinds, ranks, true);
                                        }
                                        else
#line 1178 "SequencePathModule.cs"
                                        {
#line 1179 "SequencePathModule.cs"
#line 1181 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_209 = &(upper_count);
                                            mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_209, index, 1, positions, kinds, ranks, false);
                                        }
                                    }
                                }
#line 1189 "SequencePathModule.cs"
                                int csharp2cuda_temp_210;
#line 1189 "SequencePathModule.cs"
                                if (((target_lower_count) < (csharp2cuda_i32_add(index, 1))))
                                {
#line 1189 "SequencePathModule.cs"
                                    csharp2cuda_temp_210 = target_lower_count;
                                }
                                else
                                {
#line 1189 "SequencePathModule.cs"
                                    csharp2cuda_temp_210 = csharp2cuda_i32_add(index, 1);
                                }
#line 1189 "SequencePathModule.cs"
                                int active_target = csharp2cuda_temp_210;
#line 1192 "SequencePathModule.cs"
#line 1194 "SequencePathModule.cs"
                                int* csharp2cuda_temp_211 = &(lower_count);
#line 1196 "SequencePathModule.cs"
                                int* csharp2cuda_temp_212 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_211, upper_heap, csharp2cuda_temp_212, active_target, positions, kinds, ranks);
                            }
#line 1139 "SequencePathModule.cs"
                            int* csharp2cuda_temp_201 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_201));
                        }
                    }
#line 1202 "SequencePathModule.cs"
                    {
#line 1202 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1202 "SequencePathModule.cs"
                            int csharp2cuda_temp_214 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_214))))
                                break;
#line 1203 "SequencePathModule.cs"
                            {
#line 1204 "SequencePathModule.cs"
                                int csharp2cuda_temp_215 = (lower_heap)[0];
#line 1204 "SequencePathModule.cs"
                                float lower_value = (a)[csharp2cuda_temp_215];
#line 1205 "SequencePathModule.cs"
                                float csharp2cuda_temp_216;
#line 1205 "SequencePathModule.cs"
                                if (((lower_index) == (upper_index)))
                                {
#line 1205 "SequencePathModule.cs"
                                    csharp2cuda_temp_216 = lower_value;
                                }
                                else
                                {
#line 1207 "SequencePathModule.cs"
                                    int csharp2cuda_temp_217 = (upper_heap)[0];
#line 1205 "SequencePathModule.cs"
                                    csharp2cuda_temp_216 = (a)[csharp2cuda_temp_217];
                                }
#line 1205 "SequencePathModule.cs"
                                float upper_value = csharp2cuda_temp_216;
#line 1208 "SequencePathModule.cs"
#line 1208 "SequencePathModule.cs"
                                float* csharp2cuda_temp_218 = &((result)[start]);
                                (*(csharp2cuda_temp_218) = __fadd_rn(__fmul_rn(lower_value, __fsub_rn(1.0f, weight)), __fmul_rn(upper_value, weight)));
#line 1209 "SequencePathModule.cs"
#line 1209 "SequencePathModule.cs"
                                float csharp2cuda_temp_219 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_219))))
#line 1210 "SequencePathModule.cs"
                                {
#line 1211 "SequencePathModule.cs"
#line 1211 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_220 = &((output)->valid);
                                    (*(csharp2cuda_temp_220) = 0);
#line 1212 "SequencePathModule.cs"
                                    break;
                                }
#line 1214 "SequencePathModule.cs"
#line 1214 "SequencePathModule.cs"
                                int csharp2cuda_temp_221 = (output)->count;
                                if (((csharp2cuda_i32_add(start, 1)) == (csharp2cuda_temp_221)))
                                {
#line 1215 "SequencePathModule.cs"
                                    break;
                                }
#line 1216 "SequencePathModule.cs"
                                int outgoing = start;
#line 1217 "SequencePathModule.cs"
                                int incoming = csharp2cuda_i32_add(start, width);
#line 1218 "SequencePathModule.cs"
#line 1218 "SequencePathModule.cs"
                                int csharp2cuda_temp_222 = (kinds)[outgoing];
                                if (((csharp2cuda_temp_222) == (0)))
#line 1219 "SequencePathModule.cs"
                                {
#line 1220 "SequencePathModule.cs"
#line 1222 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_223 = &(lower_count);
                                    mathblocks_sequence_heap_remove(lower_heap, csharp2cuda_temp_223, outgoing, positions, kinds, ranks, true);
                                }
                                else
#line 1230 "SequencePathModule.cs"
                                {
#line 1231 "SequencePathModule.cs"
#line 1233 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_224 = &(upper_count);
                                    mathblocks_sequence_heap_remove(upper_heap, csharp2cuda_temp_224, outgoing, positions, kinds, ranks, false);
                                }
#line 1240 "SequencePathModule.cs"
                                if (((lower_count) == (0)))
#line 1241 "SequencePathModule.cs"
                                {
#line 1242 "SequencePathModule.cs"
#line 1244 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_225 = &(upper_count);
                                    mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_225, incoming, 1, positions, kinds, ranks, false);
                                }
                                else
                                {
#line 1252 "SequencePathModule.cs"
#line 1252 "SequencePathModule.cs"
                                    int csharp2cuda_temp_226 = (ranks)[incoming];
#line 1252 "SequencePathModule.cs"
                                    int csharp2cuda_temp_227 = (lower_heap)[0];
#line 1252 "SequencePathModule.cs"
                                    int csharp2cuda_temp_228 = (ranks)[csharp2cuda_temp_227];
                                    if (((csharp2cuda_temp_226) <= (csharp2cuda_temp_228)))
#line 1253 "SequencePathModule.cs"
                                    {
#line 1254 "SequencePathModule.cs"
#line 1256 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_229 = &(lower_count);
                                        mathblocks_sequence_heap_insert(lower_heap, csharp2cuda_temp_229, incoming, 0, positions, kinds, ranks, true);
                                    }
                                    else
#line 1265 "SequencePathModule.cs"
                                    {
#line 1266 "SequencePathModule.cs"
#line 1268 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_230 = &(upper_count);
                                        mathblocks_sequence_heap_insert(upper_heap, csharp2cuda_temp_230, incoming, 1, positions, kinds, ranks, false);
                                    }
                                }
#line 1276 "SequencePathModule.cs"
#line 1278 "SequencePathModule.cs"
                                int* csharp2cuda_temp_231 = &(lower_count);
#line 1280 "SequencePathModule.cs"
                                int* csharp2cuda_temp_232 = &(upper_count);
                                mathblocks_sequence_rebalance_heaps(lower_heap, csharp2cuda_temp_231, upper_heap, csharp2cuda_temp_232, target_lower_count, positions, kinds, ranks);
                            }
#line 1202 "SequencePathModule.cs"
                            int* csharp2cuda_temp_213 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_213));
                        }
                    }
#line 1286 "SequencePathModule.cs"
                    int heap_height = 1;
#line 1287 "SequencePathModule.cs"
                    {
#line 1287 "SequencePathModule.cs"
                        int value = width;
                        while (true)
                        {
                            if (!(((value) > (1))))
                                break;
#line 1288 "SequencePathModule.cs"
#line 1288 "SequencePathModule.cs"
                            int* csharp2cuda_temp_234 = &(heap_height);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_234));
#line 1287 "SequencePathModule.cs"
                            int* csharp2cuda_temp_233 = &(value);
                            (*(csharp2cuda_temp_233) = csharp2cuda_i32_shr(csharp2cuda_i32_add(value, 1), 1));
                        }
                    }
#line 1290 "SequencePathModule.cs"
                    int csharp2cuda_temp_235 = (first)->count;
#line 1289 "SequencePathModule.cs"
                    long long heap_bound = csharp2cuda_i64_mul(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(2LL, ((long long)(csharp2cuda_i32_sub(csharp2cuda_temp_235, width))))), ((long long)(heap_height)));
#line 1291 "SequencePathModule.cs"
                    int csharp2cuda_temp_236 = (output)->count;
#line 1291 "SequencePathModule.cs"
                    long long selection_bound = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_236)), ((long long)(2)));
#line 1292 "SequencePathModule.cs"
#line 1292 "SequencePathModule.cs"
                    float* csharp2cuda_temp_237 = &((output)->scalar_value);
#line 1293 "SequencePathModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
                    (*(csharp2cuda_temp_237) = ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_238)), ((long long)(64))), heap_bound), selection_bound))));
#line 1294 "SequencePathModule.cs"
#line 1294 "SequencePathModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_239) = 64);
                }
#line 1296 "SequencePathModule.cs"
                __syncthreads();
#line 1297 "SequencePathModule.cs"
                break;
            }
#line 1299 "SequencePathModule.cs"
        case 8:
        case 10:
#line 1301 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1302 "SequencePathModule.cs"
            {
#line 1303 "SequencePathModule.cs"
                int width = 0;
#line 1304 "SequencePathModule.cs"
#line 1304 "SequencePathModule.cs"
                float csharp2cuda_temp_240 = (second)->scalar_value;
#line 1304 "SequencePathModule.cs"
                int* csharp2cuda_temp_241 = &(width);
#line 1304 "SequencePathModule.cs"
                bool csharp2cuda_temp_242 = mathblocks_sequence_positive_integer(csharp2cuda_temp_240, csharp2cuda_temp_241);
#line 1304 "SequencePathModule.cs"
                bool csharp2cuda_temp_243;
#line 1304 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_242))))
                {
#line 1304 "SequencePathModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 1304 "SequencePathModule.cs"
                    csharp2cuda_temp_243 = ((width) > (csharp2cuda_temp_244));
                }
                else
                {
#line 1304 "SequencePathModule.cs"
                    csharp2cuda_temp_243 = true;
                }
                if (csharp2cuda_temp_243)
#line 1305 "SequencePathModule.cs"
                {
#line 1306 "SequencePathModule.cs"
#line 1306 "SequencePathModule.cs"
                    int* csharp2cuda_temp_245 = &((output)->valid);
                    (*(csharp2cuda_temp_245) = 0);
                }
                else
#line 1309 "SequencePathModule.cs"
                {
#line 1310 "SequencePathModule.cs"
#line 1310 "SequencePathModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1310 "SequencePathModule.cs"
                    bool csharp2cuda_temp_247 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_246, width), 1));
                    if ((!(csharp2cuda_temp_247)))
                    {
#line 1311 "SequencePathModule.cs"
                        break;
                    }
#line 1312 "SequencePathModule.cs"
                    {
#line 1312 "SequencePathModule.cs"
                        int start = 0;
                        while (true)
                        {
#line 1312 "SequencePathModule.cs"
                            int csharp2cuda_temp_249 = (output)->count;
                            if (!(((start) < (csharp2cuda_temp_249))))
                                break;
#line 1313 "SequencePathModule.cs"
                            {
#line 1314 "SequencePathModule.cs"
                                float largest = 0.0f;
#line 1315 "SequencePathModule.cs"
                                {
#line 1315 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1316 "SequencePathModule.cs"
                                        {
#line 1317 "SequencePathModule.cs"
                                            float csharp2cuda_temp_251 = (a)[csharp2cuda_i32_add(start, index)];
#line 1317 "SequencePathModule.cs"
                                            float magnitude = fabsf(csharp2cuda_temp_251);
#line 1318 "SequencePathModule.cs"
#line 1318 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_252;
#line 1318 "SequencePathModule.cs"
                                            if (!(((magnitude) > (largest))))
                                            {
#line 1318 "SequencePathModule.cs"
                                                csharp2cuda_temp_252 = isnan(magnitude);
                                            }
                                            else
                                            {
#line 1318 "SequencePathModule.cs"
                                                csharp2cuda_temp_252 = true;
                                            }
                                            if (csharp2cuda_temp_252)
                                            {
#line 1319 "SequencePathModule.cs"
#line 1319 "SequencePathModule.cs"
                                                float* csharp2cuda_temp_253 = &(largest);
                                                (*(csharp2cuda_temp_253) = magnitude);
                                            }
                                        }
#line 1315 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_250 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_250));
                                    }
                                }
#line 1321 "SequencePathModule.cs"
                                float scale = mathblocks_square_scale(largest, 16);
#line 1322 "SequencePathModule.cs"
                                float mean = 0.0f;
#line 1323 "SequencePathModule.cs"
                                {
#line 1323 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1324 "SequencePathModule.cs"
#line 1324 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_255 = &(mean);
#line 1324 "SequencePathModule.cs"
                                        float csharp2cuda_temp_256 = *(csharp2cuda_temp_255);
#line 1324 "SequencePathModule.cs"
                                        float csharp2cuda_temp_257 = (a)[csharp2cuda_i32_add(start, index)];
                                        (*(csharp2cuda_temp_255) = __fadd_rn(csharp2cuda_temp_256, __fmul_rn(csharp2cuda_temp_257, scale)));
#line 1323 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_254 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_254));
                                    }
                                }
#line 1325 "SequencePathModule.cs"
#line 1325 "SequencePathModule.cs"
                                float* csharp2cuda_temp_258 = &(mean);
#line 1325 "SequencePathModule.cs"
                                float csharp2cuda_temp_259 = *(csharp2cuda_temp_258);
                                (*(csharp2cuda_temp_258) = __fdiv_rn(csharp2cuda_temp_259, ((float)(width))));
#line 1326 "SequencePathModule.cs"
                                float sum_squares = 0.0f;
#line 1327 "SequencePathModule.cs"
                                {
#line 1327 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (width))))
                                            break;
#line 1328 "SequencePathModule.cs"
                                        {
#line 1329 "SequencePathModule.cs"
                                            float csharp2cuda_temp_261 = (a)[csharp2cuda_i32_add(start, index)];
#line 1329 "SequencePathModule.cs"
                                            float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_261, scale), mean);
#line 1330 "SequencePathModule.cs"
#line 1330 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_262 = &(sum_squares);
#line 1330 "SequencePathModule.cs"
                                            float csharp2cuda_temp_263 = *(csharp2cuda_temp_262);
                                            (*(csharp2cuda_temp_262) = __fadd_rn(csharp2cuda_temp_263, __fmul_rn(difference, difference)));
                                        }
#line 1327 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_260 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_260));
                                    }
                                }
#line 1332 "SequencePathModule.cs"
                                float csharp2cuda_temp_264 = __fdiv_rn(sum_squares, ((float)(width)));
#line 1332 "SequencePathModule.cs"
                                float deviation = __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_264), scale);
#line 1333 "SequencePathModule.cs"
#line 1333 "SequencePathModule.cs"
                                float* csharp2cuda_temp_265 = &((result)[start]);
#line 1333 "SequencePathModule.cs"
                                float csharp2cuda_temp_266;
#line 1333 "SequencePathModule.cs"
                                if (((opcode) == (8)))
                                {
#line 1333 "SequencePathModule.cs"
                                    csharp2cuda_temp_266 = deviation;
                                }
                                else
                                {
#line 1333 "SequencePathModule.cs"
                                    csharp2cuda_temp_266 = __fmul_rn(deviation, deviation);
                                }
                                (*(csharp2cuda_temp_265) = csharp2cuda_temp_266);
#line 1334 "SequencePathModule.cs"
#line 1334 "SequencePathModule.cs"
                                float csharp2cuda_temp_267 = (result)[start];
                                if ((!(isfinite(csharp2cuda_temp_267))))
                                {
#line 1335 "SequencePathModule.cs"
#line 1335 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_268 = &((output)->valid);
                                    (*(csharp2cuda_temp_268) = 0);
                                }
                            }
#line 1312 "SequencePathModule.cs"
                            int* csharp2cuda_temp_248 = &(start);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
                        }
                    }
                }
            }
#line 1339 "SequencePathModule.cs"
            break;
#line 1340 "SequencePathModule.cs"
        case 11:
#line 1341 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1342 "SequencePathModule.cs"
            {
#line 1343 "SequencePathModule.cs"
#line 1343 "SequencePathModule.cs"
                int csharp2cuda_temp_269 = (first)->count;
#line 1343 "SequencePathModule.cs"
                bool csharp2cuda_temp_270 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_269);
                if ((!(csharp2cuda_temp_270)))
                {
#line 1344 "SequencePathModule.cs"
                    break;
                }
#line 1345 "SequencePathModule.cs"
#line 1345 "SequencePathModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
#line 1345 "SequencePathModule.cs"
                bool csharp2cuda_temp_272;
#line 1345 "SequencePathModule.cs"
                if (!((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_271)))))
                {
#line 1345 "SequencePathModule.cs"
                    csharp2cuda_temp_272 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1345 "SequencePathModule.cs"
                    csharp2cuda_temp_272 = true;
                }
                if (csharp2cuda_temp_272)
#line 1346 "SequencePathModule.cs"
                {
#line 1347 "SequencePathModule.cs"
#line 1347 "SequencePathModule.cs"
                    int* csharp2cuda_temp_273 = &((output)->valid);
                    (*(csharp2cuda_temp_273) = 0);
                }
                else
#line 1350 "SequencePathModule.cs"
                {
#line 1351 "SequencePathModule.cs"
                    {
#line 1351 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1351 "SequencePathModule.cs"
                            int csharp2cuda_temp_275 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_275))))
                                break;
#line 1352 "SequencePathModule.cs"
#line 1352 "SequencePathModule.cs"
                            float* csharp2cuda_temp_276 = &((result)[index]);
#line 1352 "SequencePathModule.cs"
                            float csharp2cuda_temp_277 = (a)[index];
                            (*(csharp2cuda_temp_276) = csharp2cuda_temp_277);
#line 1351 "SequencePathModule.cs"
                            int* csharp2cuda_temp_274 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_274));
                        }
                    }
#line 1353 "SequencePathModule.cs"
                    int length = (first)->count;
#line 1354 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(2.0f));
#line 1355 "SequencePathModule.cs"
                    while (true)
                    {
                        if (!(((length) > (1))))
                            break;
#line 1356 "SequencePathModule.cs"
                        {
#line 1357 "SequencePathModule.cs"
                            int half = csharp2cuda_i32_div(length, 2);
#line 1358 "SequencePathModule.cs"
                            {
#line 1358 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (half))))
                                        break;
#line 1359 "SequencePathModule.cs"
                                    {
#line 1360 "SequencePathModule.cs"
#line 1360 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_279 = &((scratch)[index]);
#line 1360 "SequencePathModule.cs"
                                        float csharp2cuda_temp_280 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1360 "SequencePathModule.cs"
                                        float csharp2cuda_temp_281 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_279) = __fmul_rn(__fadd_rn(csharp2cuda_temp_280, csharp2cuda_temp_281), scale));
#line 1361 "SequencePathModule.cs"
#line 1361 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_282 = &((scratch)[csharp2cuda_i32_add(half, index)]);
#line 1361 "SequencePathModule.cs"
                                        float csharp2cuda_temp_283 = (result)[csharp2cuda_i32_mul(2, index)];
#line 1361 "SequencePathModule.cs"
                                        float csharp2cuda_temp_284 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, index), 1)];
                                        (*(csharp2cuda_temp_282) = __fmul_rn(__fsub_rn(csharp2cuda_temp_283, csharp2cuda_temp_284), scale));
                                    }
#line 1358 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_278 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_278));
                                }
                            }
#line 1363 "SequencePathModule.cs"
                            {
#line 1363 "SequencePathModule.cs"
                                int index = 0;
                                while (true)
                                {
                                    if (!(((index) < (length))))
                                        break;
#line 1364 "SequencePathModule.cs"
#line 1364 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_286 = &((result)[index]);
#line 1364 "SequencePathModule.cs"
                                    float csharp2cuda_temp_287 = (scratch)[index];
                                    (*(csharp2cuda_temp_286) = csharp2cuda_temp_287);
#line 1363 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_285 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_285));
                                }
                            }
#line 1365 "SequencePathModule.cs"
#line 1365 "SequencePathModule.cs"
                            int* csharp2cuda_temp_288 = &(length);
                            (*(csharp2cuda_temp_288) = half);
                        }
                    }
#line 1367 "SequencePathModule.cs"
                    {
#line 1367 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1367 "SequencePathModule.cs"
                            int csharp2cuda_temp_290 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_290))))
                                break;
#line 1368 "SequencePathModule.cs"
#line 1368 "SequencePathModule.cs"
                            float csharp2cuda_temp_291 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_291))))
                            {
#line 1368 "SequencePathModule.cs"
#line 1368 "SequencePathModule.cs"
                                int* csharp2cuda_temp_292 = &((output)->valid);
                                (*(csharp2cuda_temp_292) = 0);
                            }
#line 1367 "SequencePathModule.cs"
                            int* csharp2cuda_temp_289 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_289));
                        }
                    }
                }
            }
#line 1371 "SequencePathModule.cs"
            break;
#line 1372 "SequencePathModule.cs"
        case 12:
#line 1373 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1374 "SequencePathModule.cs"
            {
#line 1375 "SequencePathModule.cs"
#line 1375 "SequencePathModule.cs"
                int csharp2cuda_temp_293 = (first)->count;
#line 1375 "SequencePathModule.cs"
                bool csharp2cuda_temp_294 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_293);
                if ((!(csharp2cuda_temp_294)))
                {
#line 1376 "SequencePathModule.cs"
                    break;
                }
#line 1377 "SequencePathModule.cs"
#line 1377 "SequencePathModule.cs"
                int csharp2cuda_temp_295 = (first)->count;
                if ((!(mathblocks_sequence_is_power_of_two(csharp2cuda_temp_295))))
#line 1378 "SequencePathModule.cs"
                {
#line 1379 "SequencePathModule.cs"
#line 1379 "SequencePathModule.cs"
                    int* csharp2cuda_temp_296 = &((output)->valid);
                    (*(csharp2cuda_temp_296) = 0);
                }
                else
#line 1382 "SequencePathModule.cs"
                {
#line 1383 "SequencePathModule.cs"
                    {
#line 1383 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1383 "SequencePathModule.cs"
                            int csharp2cuda_temp_298 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_298))))
                                break;
#line 1384 "SequencePathModule.cs"
#line 1384 "SequencePathModule.cs"
                            float* csharp2cuda_temp_299 = &((result)[index]);
#line 1384 "SequencePathModule.cs"
                            float csharp2cuda_temp_300 = (a)[index];
                            (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
#line 1383 "SequencePathModule.cs"
                            int* csharp2cuda_temp_297 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_297));
                        }
                    }
#line 1385 "SequencePathModule.cs"
                    {
#line 1385 "SequencePathModule.cs"
                        int width = 1;
                        while (true)
                        {
#line 1385 "SequencePathModule.cs"
                            int csharp2cuda_temp_303 = (first)->count;
                            if (!(((width) < (csharp2cuda_temp_303))))
                                break;
#line 1386 "SequencePathModule.cs"
                            {
#line 1387 "SequencePathModule.cs"
                                {
#line 1387 "SequencePathModule.cs"
                                    int start = 0;
                                    while (true)
                                    {
#line 1387 "SequencePathModule.cs"
                                        int csharp2cuda_temp_306 = (first)->count;
                                        if (!(((start) < (csharp2cuda_temp_306))))
                                            break;
#line 1388 "SequencePathModule.cs"
                                        {
#line 1389 "SequencePathModule.cs"
                                            {
#line 1389 "SequencePathModule.cs"
                                                int offset = 0;
                                                while (true)
                                                {
                                                    if (!(((offset) < (width))))
                                                        break;
#line 1390 "SequencePathModule.cs"
                                                    {
#line 1391 "SequencePathModule.cs"
                                                        float left = (result)[csharp2cuda_i32_add(start, offset)];
#line 1392 "SequencePathModule.cs"
                                                        float right = (result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)];
#line 1393 "SequencePathModule.cs"
#line 1393 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_308 = &((result)[csharp2cuda_i32_add(start, offset)]);
                                                        (*(csharp2cuda_temp_308) = __fadd_rn(left, right));
#line 1394 "SequencePathModule.cs"
#line 1394 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_309 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_add(start, width), offset)]);
                                                        (*(csharp2cuda_temp_309) = __fsub_rn(left, right));
                                                    }
#line 1389 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_307 = &(offset);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                                                }
                                            }
                                        }
#line 1387 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_304 = &(start);
#line 1387 "SequencePathModule.cs"
                                        int csharp2cuda_temp_305 = *(csharp2cuda_temp_304);
                                        (*(csharp2cuda_temp_304) = csharp2cuda_i32_add(csharp2cuda_temp_305, csharp2cuda_i32_mul(2, width)));
                                    }
                                }
                            }
#line 1385 "SequencePathModule.cs"
                            int* csharp2cuda_temp_301 = &(width);
#line 1385 "SequencePathModule.cs"
                            int csharp2cuda_temp_302 = *(csharp2cuda_temp_301);
                            (*(csharp2cuda_temp_301) = csharp2cuda_i32_mul(csharp2cuda_temp_302, 2));
                        }
                    }
#line 1398 "SequencePathModule.cs"
                    int csharp2cuda_temp_310 = (first)->count;
#line 1398 "SequencePathModule.cs"
                    float scale = __fdiv_rn(1.0f, mathblocks_square_root(((float)(csharp2cuda_temp_310))));
#line 1399 "SequencePathModule.cs"
                    {
#line 1399 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1399 "SequencePathModule.cs"
                            int csharp2cuda_temp_312 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_312))))
                                break;
#line 1400 "SequencePathModule.cs"
                            {
#line 1401 "SequencePathModule.cs"
#line 1401 "SequencePathModule.cs"
                                float* csharp2cuda_temp_313 = &((result)[index]);
#line 1401 "SequencePathModule.cs"
                                float csharp2cuda_temp_314 = *(csharp2cuda_temp_313);
                                (*(csharp2cuda_temp_313) = __fmul_rn(csharp2cuda_temp_314, scale));
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                                float csharp2cuda_temp_315 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_315))))
                                {
#line 1402 "SequencePathModule.cs"
#line 1402 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_316 = &((output)->valid);
                                    (*(csharp2cuda_temp_316) = 0);
                                }
                            }
#line 1399 "SequencePathModule.cs"
                            int* csharp2cuda_temp_311 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_311));
                        }
                    }
                }
            }
#line 1406 "SequencePathModule.cs"
            break;
#line 1407 "SequencePathModule.cs"
        case 13:
#line 1408 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1409 "SequencePathModule.cs"
            {
#line 1410 "SequencePathModule.cs"
#line 1410 "SequencePathModule.cs"
                int csharp2cuda_temp_317 = (first)->count;
#line 1410 "SequencePathModule.cs"
                bool csharp2cuda_temp_318 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_317);
                if ((!(csharp2cuda_temp_318)))
                {
#line 1411 "SequencePathModule.cs"
                    break;
                }
#line 1412 "SequencePathModule.cs"
                float sum = 0.0f;
#line 1413 "SequencePathModule.cs"
                {
#line 1413 "SequencePathModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1413 "SequencePathModule.cs"
                        int csharp2cuda_temp_320 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_320))))
                            break;
#line 1414 "SequencePathModule.cs"
                        {
#line 1415 "SequencePathModule.cs"
#line 1415 "SequencePathModule.cs"
                            float* csharp2cuda_temp_321 = &(sum);
#line 1415 "SequencePathModule.cs"
                            float csharp2cuda_temp_322 = *(csharp2cuda_temp_321);
#line 1415 "SequencePathModule.cs"
                            float csharp2cuda_temp_323 = (a)[index];
#line 1415 "SequencePathModule.cs"
                            float csharp2cuda_temp_324 = (second)->scalar_value;
                            (*(csharp2cuda_temp_321) = __fadd_rn(csharp2cuda_temp_322, __fsub_rn(csharp2cuda_temp_323, csharp2cuda_temp_324)));
#line 1416 "SequencePathModule.cs"
#line 1416 "SequencePathModule.cs"
                            float* csharp2cuda_temp_325 = &((result)[index]);
                            (*(csharp2cuda_temp_325) = sum);
#line 1417 "SequencePathModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 1418 "SequencePathModule.cs"
#line 1418 "SequencePathModule.cs"
                                int* csharp2cuda_temp_326 = &((output)->valid);
                                (*(csharp2cuda_temp_326) = 0);
                            }
                        }
#line 1413 "SequencePathModule.cs"
                        int* csharp2cuda_temp_319 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_319));
                    }
                }
            }
#line 1421 "SequencePathModule.cs"
            break;
#line 1422 "SequencePathModule.cs"
        case 14:
#line 1423 "SequencePathModule.cs"
            {
#line 1424 "SequencePathModule.cs"
                int rows_count = (first)->count;
#line 1425 "SequencePathModule.cs"
                int columns_count = (second)->count;
#line 1426 "SequencePathModule.cs"
#line 1426 "SequencePathModule.cs"
                bool csharp2cuda_temp_327;
#line 1426 "SequencePathModule.cs"
                if (!(((rows_count) <= (0))))
                {
#line 1426 "SequencePathModule.cs"
                    csharp2cuda_temp_327 = ((columns_count) <= (0));
                }
                else
                {
#line 1426 "SequencePathModule.cs"
                    csharp2cuda_temp_327 = true;
                }
#line 1426 "SequencePathModule.cs"
                bool csharp2cuda_temp_328;
#line 1426 "SequencePathModule.cs"
                if (!(csharp2cuda_temp_327))
                {
#line 1426 "SequencePathModule.cs"
                    csharp2cuda_temp_328 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 1426 "SequencePathModule.cs"
                    csharp2cuda_temp_328 = true;
                }
                if (csharp2cuda_temp_328)
#line 1427 "SequencePathModule.cs"
                {
#line 1428 "SequencePathModule.cs"
                    __syncthreads();
#line 1429 "SequencePathModule.cs"
                    if (((thread) == (0)))
                    {
#line 1430 "SequencePathModule.cs"
#line 1430 "SequencePathModule.cs"
                        int* csharp2cuda_temp_329 = &((output)->valid);
                        (*(csharp2cuda_temp_329) = 0);
                    }
#line 1431 "SequencePathModule.cs"
                    break;
                }
#line 1434 "SequencePathModule.cs"
                float* diagonal_even = scratch;
#line 1435 "SequencePathModule.cs"
                float* diagonal_odd = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_add(columns_count, 1));
#line 1436 "SequencePathModule.cs"
                {
#line 1436 "SequencePathModule.cs"
                    int diagonal = 2;
                    while (true)
                    {
                        if (!(((diagonal) <= (csharp2cuda_i32_add(rows_count, columns_count)))))
                            break;
#line 1437 "SequencePathModule.cs"
                        {
#line 1438 "SequencePathModule.cs"
                            float* csharp2cuda_temp_331;
#line 1438 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1438 "SequencePathModule.cs"
                                csharp2cuda_temp_331 = diagonal_even;
                            }
                            else
                            {
#line 1438 "SequencePathModule.cs"
                                csharp2cuda_temp_331 = diagonal_odd;
                            }
#line 1438 "SequencePathModule.cs"
                            float* older = csharp2cuda_temp_331;
#line 1439 "SequencePathModule.cs"
                            float* csharp2cuda_temp_332;
#line 1439 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_and(diagonal, 1)) == (0)))
                            {
#line 1439 "SequencePathModule.cs"
                                csharp2cuda_temp_332 = diagonal_odd;
                            }
                            else
                            {
#line 1439 "SequencePathModule.cs"
                                csharp2cuda_temp_332 = diagonal_even;
                            }
#line 1439 "SequencePathModule.cs"
                            float* newer = csharp2cuda_temp_332;
#line 1440 "SequencePathModule.cs"
                            int csharp2cuda_temp_333;
#line 1440 "SequencePathModule.cs"
                            if (((csharp2cuda_i32_sub(diagonal, rows_count)) > (1)))
                            {
#line 1440 "SequencePathModule.cs"
                                csharp2cuda_temp_333 = csharp2cuda_i32_sub(diagonal, rows_count);
                            }
                            else
                            {
#line 1440 "SequencePathModule.cs"
                                csharp2cuda_temp_333 = 1;
                            }
#line 1440 "SequencePathModule.cs"
                            int low = csharp2cuda_temp_333;
#line 1441 "SequencePathModule.cs"
                            int csharp2cuda_temp_334;
#line 1441 "SequencePathModule.cs"
                            if (((columns_count) < (csharp2cuda_i32_sub(diagonal, 1))))
                            {
#line 1441 "SequencePathModule.cs"
                                csharp2cuda_temp_334 = columns_count;
                            }
                            else
                            {
#line 1441 "SequencePathModule.cs"
                                csharp2cuda_temp_334 = csharp2cuda_i32_sub(diagonal, 1);
                            }
#line 1441 "SequencePathModule.cs"
                            int high = csharp2cuda_temp_334;
#line 1442 "SequencePathModule.cs"
                            {
#line 1442 "SequencePathModule.cs"
                                int top = high;
                                while (true)
                                {
                                    if (!(((top) >= (low))))
                                        break;
#line 1443 "SequencePathModule.cs"
                                    {
#line 1444 "SequencePathModule.cs"
                                        int right = csharp2cuda_i32_sub(top, thread);
#line 1445 "SequencePathModule.cs"
                                        bool active = ((right) >= (low));
#line 1446 "SequencePathModule.cs"
                                        float value = 0.0f;
#line 1447 "SequencePathModule.cs"
                                        if (active)
#line 1448 "SequencePathModule.cs"
                                        {
#line 1449 "SequencePathModule.cs"
                                            int left = csharp2cuda_i32_sub(diagonal, right);
#line 1450 "SequencePathModule.cs"
                                            float csharp2cuda_temp_337;
#line 1450 "SequencePathModule.cs"
                                            if (((left) == (1)))
                                            {
#line 1450 "SequencePathModule.cs"
                                                csharp2cuda_temp_337 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1450 "SequencePathModule.cs"
                                                csharp2cuda_temp_337 = (newer)[right];
                                            }
#line 1450 "SequencePathModule.cs"
                                            float above = csharp2cuda_temp_337;
#line 1451 "SequencePathModule.cs"
                                            float csharp2cuda_temp_338;
#line 1451 "SequencePathModule.cs"
                                            if (((right) == (1)))
                                            {
#line 1451 "SequencePathModule.cs"
                                                csharp2cuda_temp_338 = mathblocks_positive_infinity();
                                            }
                                            else
                                            {
#line 1451 "SequencePathModule.cs"
                                                csharp2cuda_temp_338 = (newer)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1451 "SequencePathModule.cs"
                                            float before = csharp2cuda_temp_338;
#line 1452 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_339;
#line 1452 "SequencePathModule.cs"
                                            if (!(((left) == (1))))
                                            {
#line 1452 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = ((right) == (1));
                                            }
                                            else
                                            {
#line 1452 "SequencePathModule.cs"
                                                csharp2cuda_temp_339 = true;
                                            }
#line 1452 "SequencePathModule.cs"
                                            float csharp2cuda_temp_340;
#line 1452 "SequencePathModule.cs"
                                            if (csharp2cuda_temp_339)
                                            {
#line 1453 "SequencePathModule.cs"
                                                bool csharp2cuda_temp_341;
#line 1453 "SequencePathModule.cs"
                                                if (((left) == (1)))
                                                {
#line 1453 "SequencePathModule.cs"
                                                    csharp2cuda_temp_341 = ((right) == (1));
                                                }
                                                else
                                                {
#line 1453 "SequencePathModule.cs"
                                                    csharp2cuda_temp_341 = false;
                                                }
#line 1453 "SequencePathModule.cs"
                                                float csharp2cuda_temp_342;
#line 1453 "SequencePathModule.cs"
                                                if (csharp2cuda_temp_341)
                                                {
#line 1453 "SequencePathModule.cs"
                                                    csharp2cuda_temp_342 = 0.0f;
                                                }
                                                else
                                                {
#line 1453 "SequencePathModule.cs"
                                                    csharp2cuda_temp_342 = mathblocks_positive_infinity();
                                                }
#line 1452 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = csharp2cuda_temp_342;
                                            }
                                            else
                                            {
#line 1452 "SequencePathModule.cs"
                                                csharp2cuda_temp_340 = (older)[csharp2cuda_i32_sub(right, 1)];
                                            }
#line 1452 "SequencePathModule.cs"
                                            float corner = csharp2cuda_temp_340;
#line 1455 "SequencePathModule.cs"
                                            float csharp2cuda_temp_343;
#line 1455 "SequencePathModule.cs"
                                            if (((above) < (before)))
                                            {
#line 1455 "SequencePathModule.cs"
                                                csharp2cuda_temp_343 = above;
                                            }
                                            else
                                            {
#line 1455 "SequencePathModule.cs"
                                                csharp2cuda_temp_343 = before;
                                            }
#line 1455 "SequencePathModule.cs"
                                            float minimum = csharp2cuda_temp_343;
#line 1456 "SequencePathModule.cs"
#line 1456 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_344 = &(minimum);
#line 1456 "SequencePathModule.cs"
                                            float csharp2cuda_temp_345;
#line 1456 "SequencePathModule.cs"
                                            if (((minimum) < (corner)))
                                            {
#line 1456 "SequencePathModule.cs"
                                                csharp2cuda_temp_345 = minimum;
                                            }
                                            else
                                            {
#line 1456 "SequencePathModule.cs"
                                                csharp2cuda_temp_345 = corner;
                                            }
                                            (*(csharp2cuda_temp_344) = csharp2cuda_temp_345);
#line 1457 "SequencePathModule.cs"
#line 1457 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_346 = &(value);
#line 1457 "SequencePathModule.cs"
                                            float csharp2cuda_temp_347 = (a)[csharp2cuda_i32_sub(left, 1)];
#line 1457 "SequencePathModule.cs"
                                            float csharp2cuda_temp_348 = (b)[csharp2cuda_i32_sub(right, 1)];
                                            (*(csharp2cuda_temp_346) = __fadd_rn(fabsf(__fsub_rn(csharp2cuda_temp_347, csharp2cuda_temp_348)), minimum));
                                        }
#line 1459 "SequencePathModule.cs"
                                        __syncthreads();
#line 1460 "SequencePathModule.cs"
                                        if (active)
                                        {
#line 1461 "SequencePathModule.cs"
#line 1461 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_349 = &((older)[right]);
                                            (*(csharp2cuda_temp_349) = value);
                                        }
#line 1462 "SequencePathModule.cs"
                                        __syncthreads();
                                    }
#line 1442 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_335 = &(top);
#line 1442 "SequencePathModule.cs"
                                    int csharp2cuda_temp_336 = *(csharp2cuda_temp_335);
                                    (*(csharp2cuda_temp_335) = csharp2cuda_i32_sub(csharp2cuda_temp_336, blockDim.x));
                                }
                            }
                        }
#line 1436 "SequencePathModule.cs"
                        int* csharp2cuda_temp_330 = &(diagonal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                    }
                }
#line 1466 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1467 "SequencePathModule.cs"
                {
#line 1468 "SequencePathModule.cs"
                    float* csharp2cuda_temp_350;
#line 1468 "SequencePathModule.cs"
                    if (((csharp2cuda_i32_and(csharp2cuda_i32_add(rows_count, columns_count), 1)) == (0)))
                    {
#line 1468 "SequencePathModule.cs"
                        csharp2cuda_temp_350 = diagonal_even;
                    }
                    else
                    {
#line 1468 "SequencePathModule.cs"
                        csharp2cuda_temp_350 = diagonal_odd;
                    }
#line 1468 "SequencePathModule.cs"
                    float* last = csharp2cuda_temp_350;
#line 1469 "SequencePathModule.cs"
#line 1469 "SequencePathModule.cs"
                    float* csharp2cuda_temp_351 = &((output)->scalar_value);
#line 1469 "SequencePathModule.cs"
                    float csharp2cuda_temp_352 = (last)[columns_count];
                    (*(csharp2cuda_temp_351) = csharp2cuda_temp_352);
#line 1470 "SequencePathModule.cs"
#line 1470 "SequencePathModule.cs"
                    float csharp2cuda_temp_353 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_353))))
                    {
#line 1471 "SequencePathModule.cs"
#line 1471 "SequencePathModule.cs"
                        int* csharp2cuda_temp_354 = &((output)->valid);
                        (*(csharp2cuda_temp_354) = 0);
                    }
                }
            }
#line 1474 "SequencePathModule.cs"
            break;
#line 1475 "SequencePathModule.cs"
        case 15:
#line 1476 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1477 "SequencePathModule.cs"
            {
#line 1478 "SequencePathModule.cs"
#line 1478 "SequencePathModule.cs"
                float* csharp2cuda_temp_355 = &((output)->scalar_value);
#line 1480 "SequencePathModule.cs"
                int csharp2cuda_temp_356 = (first)->count;
#line 1481 "SequencePathModule.cs"
                float csharp2cuda_temp_357 = (second)->scalar_value;
#line 1482 "SequencePathModule.cs"
                int csharp2cuda_temp_358 = (third)->boolean_value;
#line 1478 "SequencePathModule.cs"
                float csharp2cuda_temp_359 = mathblocks_sequence_first_passage_value(a, csharp2cuda_temp_356, csharp2cuda_temp_357, ((csharp2cuda_temp_358) != (0)));
                (*(csharp2cuda_temp_355) = csharp2cuda_temp_359);
            }
#line 1484 "SequencePathModule.cs"
            break;
#line 1485 "SequencePathModule.cs"
        case 16:
#line 1486 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1487 "SequencePathModule.cs"
            {
#line 1488 "SequencePathModule.cs"
                float lower = (second)->scalar_value;
#line 1489 "SequencePathModule.cs"
                float upper = (third)->scalar_value;
#line 1490 "SequencePathModule.cs"
#line 1490 "SequencePathModule.cs"
                int csharp2cuda_temp_360 = (first)->count;
#line 1490 "SequencePathModule.cs"
                bool csharp2cuda_temp_361 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_360);
                if ((!(csharp2cuda_temp_361)))
                {
#line 1491 "SequencePathModule.cs"
                    break;
                }
#line 1492 "SequencePathModule.cs"
                if ((!(((lower) < (upper)))))
#line 1493 "SequencePathModule.cs"
                {
#line 1494 "SequencePathModule.cs"
#line 1494 "SequencePathModule.cs"
                    int* csharp2cuda_temp_362 = &((output)->valid);
                    (*(csharp2cuda_temp_362) = 0);
                }
                else
#line 1497 "SequencePathModule.cs"
                {
#line 1498 "SequencePathModule.cs"
                    float state = 0.0f;
#line 1499 "SequencePathModule.cs"
                    {
#line 1499 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1499 "SequencePathModule.cs"
                            int csharp2cuda_temp_364 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_364))))
                                break;
#line 1500 "SequencePathModule.cs"
                            {
#line 1501 "SequencePathModule.cs"
#line 1501 "SequencePathModule.cs"
                                float csharp2cuda_temp_365 = (a)[index];
                                if (((csharp2cuda_temp_365) >= (upper)))
                                {
#line 1502 "SequencePathModule.cs"
#line 1502 "SequencePathModule.cs"
                                    float* csharp2cuda_temp_366 = &(state);
                                    (*(csharp2cuda_temp_366) = 1.0f);
                                }
                                else
                                {
#line 1503 "SequencePathModule.cs"
#line 1503 "SequencePathModule.cs"
                                    float csharp2cuda_temp_367 = (a)[index];
                                    if (((csharp2cuda_temp_367) <= (lower)))
                                    {
#line 1504 "SequencePathModule.cs"
#line 1504 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_368 = &(state);
                                        (*(csharp2cuda_temp_368) = (-(1.0f)));
                                    }
                                }
#line 1505 "SequencePathModule.cs"
#line 1505 "SequencePathModule.cs"
                                float* csharp2cuda_temp_369 = &((result)[index]);
                                (*(csharp2cuda_temp_369) = state);
                            }
#line 1499 "SequencePathModule.cs"
                            int* csharp2cuda_temp_363 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
                        }
                    }
                }
            }
#line 1509 "SequencePathModule.cs"
            break;
#line 1510 "SequencePathModule.cs"
        case 17:
#line 1511 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1512 "SequencePathModule.cs"
            {
#line 1513 "SequencePathModule.cs"
                int csharp2cuda_temp_370 = (first)->count;
#line 1513 "SequencePathModule.cs"
                int csharp2cuda_temp_371;
#line 1513 "SequencePathModule.cs"
                if (((csharp2cuda_temp_370) == (0)))
                {
#line 1513 "SequencePathModule.cs"
                    csharp2cuda_temp_371 = 0;
                }
                else
                {
#line 1513 "SequencePathModule.cs"
                    int csharp2cuda_temp_372 = (first)->count;
#line 1513 "SequencePathModule.cs"
                    csharp2cuda_temp_371 = csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_372), 1);
                }
#line 1513 "SequencePathModule.cs"
                int rows = csharp2cuda_temp_371;
#line 1514 "SequencePathModule.cs"
#line 1514 "SequencePathModule.cs"
                bool csharp2cuda_temp_373 = mathblocks_sequence_set_matrix_shape(output, rows, 2);
                if ((!(csharp2cuda_temp_373)))
                {
#line 1515 "SequencePathModule.cs"
                    break;
                }
#line 1516 "SequencePathModule.cs"
#line 1516 "SequencePathModule.cs"
                int csharp2cuda_temp_374 = (first)->count;
                if (((csharp2cuda_temp_374) <= (0)))
#line 1517 "SequencePathModule.cs"
                {
#line 1518 "SequencePathModule.cs"
#line 1518 "SequencePathModule.cs"
                    int* csharp2cuda_temp_375 = &((output)->valid);
                    (*(csharp2cuda_temp_375) = 0);
                }
                else
#line 1521 "SequencePathModule.cs"
                {
#line 1522 "SequencePathModule.cs"
#line 1522 "SequencePathModule.cs"
                    float* csharp2cuda_temp_376 = &((result)[0]);
#line 1522 "SequencePathModule.cs"
                    float csharp2cuda_temp_377 = (a)[0];
                    (*(csharp2cuda_temp_376) = csharp2cuda_temp_377);
#line 1523 "SequencePathModule.cs"
#line 1523 "SequencePathModule.cs"
                    float* csharp2cuda_temp_378 = &((result)[1]);
#line 1523 "SequencePathModule.cs"
                    float csharp2cuda_temp_379 = (a)[0];
                    (*(csharp2cuda_temp_378) = csharp2cuda_temp_379);
#line 1524 "SequencePathModule.cs"
                    int row = 0;
#line 1525 "SequencePathModule.cs"
                    {
#line 1525 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1525 "SequencePathModule.cs"
                            int csharp2cuda_temp_381 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_381))))
                                break;
#line 1526 "SequencePathModule.cs"
                            {
#line 1527 "SequencePathModule.cs"
#line 1527 "SequencePathModule.cs"
                                int* csharp2cuda_temp_382 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_382));
#line 1528 "SequencePathModule.cs"
#line 1528 "SequencePathModule.cs"
                                float* csharp2cuda_temp_383 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1528 "SequencePathModule.cs"
                                float csharp2cuda_temp_384 = (a)[index];
                                (*(csharp2cuda_temp_383) = csharp2cuda_temp_384);
#line 1529 "SequencePathModule.cs"
#line 1529 "SequencePathModule.cs"
                                float* csharp2cuda_temp_385 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1529 "SequencePathModule.cs"
                                float csharp2cuda_temp_386 = (a)[csharp2cuda_i32_sub(index, 1)];
                                (*(csharp2cuda_temp_385) = csharp2cuda_temp_386);
#line 1530 "SequencePathModule.cs"
#line 1530 "SequencePathModule.cs"
                                int* csharp2cuda_temp_387 = &(row);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_387));
#line 1531 "SequencePathModule.cs"
#line 1531 "SequencePathModule.cs"
                                float* csharp2cuda_temp_388 = &((result)[csharp2cuda_i32_mul(row, 2)]);
#line 1531 "SequencePathModule.cs"
                                float csharp2cuda_temp_389 = (a)[index];
                                (*(csharp2cuda_temp_388) = csharp2cuda_temp_389);
#line 1532 "SequencePathModule.cs"
#line 1532 "SequencePathModule.cs"
                                float* csharp2cuda_temp_390 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, 2), 1)]);
#line 1532 "SequencePathModule.cs"
                                float csharp2cuda_temp_391 = (a)[index];
                                (*(csharp2cuda_temp_390) = csharp2cuda_temp_391);
                            }
#line 1525 "SequencePathModule.cs"
                            int* csharp2cuda_temp_380 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_380));
                        }
                    }
                }
            }
#line 1536 "SequencePathModule.cs"
            break;
#line 1537 "SequencePathModule.cs"
        case 18:
#line 1538 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1539 "SequencePathModule.cs"
#line 1539 "SequencePathModule.cs"
                float* csharp2cuda_temp_392 = &((output)->scalar_value);
#line 1539 "SequencePathModule.cs"
                int csharp2cuda_temp_393 = (first)->count;
#line 1539 "SequencePathModule.cs"
                float csharp2cuda_temp_394 = mathblocks_sequence_longest_run_value(boolean_a, csharp2cuda_temp_393);
                (*(csharp2cuda_temp_392) = csharp2cuda_temp_394);
            }
#line 1540 "SequencePathModule.cs"
            break;
#line 1541 "SequencePathModule.cs"
        case 19:
        case 20:
#line 1543 "SequencePathModule.cs"
#line 1543 "SequencePathModule.cs"
            bool csharp2cuda_temp_395;
#line 1543 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1544 "SequencePathModule.cs"
                int csharp2cuda_temp_396 = (first)->count;
#line 1544 "SequencePathModule.cs"
                float* csharp2cuda_temp_397 = &((output)->scalar_value);
#line 1544 "SequencePathModule.cs"
                bool csharp2cuda_temp_398 = mathblocks_sequence_decline_value(a, csharp2cuda_temp_396, ((opcode) == (20)), csharp2cuda_temp_397);
#line 1543 "SequencePathModule.cs"
                csharp2cuda_temp_395 = (!(csharp2cuda_temp_398));
            }
            else
            {
#line 1543 "SequencePathModule.cs"
                csharp2cuda_temp_395 = false;
            }
            if (csharp2cuda_temp_395)
            {
#line 1545 "SequencePathModule.cs"
#line 1545 "SequencePathModule.cs"
                int* csharp2cuda_temp_399 = &((output)->valid);
                (*(csharp2cuda_temp_399) = 0);
            }
#line 1546 "SequencePathModule.cs"
            break;
#line 1547 "SequencePathModule.cs"
        case 21:
        case 22:
        case 29:
#line 1550 "SequencePathModule.cs"
#line 1550 "SequencePathModule.cs"
            bool csharp2cuda_temp_400;
#line 1550 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1553 "SequencePathModule.cs"
                int csharp2cuda_temp_401 = (first)->count;
#line 1554 "SequencePathModule.cs"
                float csharp2cuda_temp_402;
#line 1554 "SequencePathModule.cs"
                if (((opcode) == (22)))
                {
#line 1554 "SequencePathModule.cs"
                    csharp2cuda_temp_402 = 2.0f;
                }
                else
                {
#line 1554 "SequencePathModule.cs"
                    float csharp2cuda_temp_403;
#line 1554 "SequencePathModule.cs"
                    if (((((void*)(second))) == (((void*)(nullptr)))))
                    {
#line 1554 "SequencePathModule.cs"
                        csharp2cuda_temp_403 = 1.0f;
                    }
                    else
                    {
#line 1554 "SequencePathModule.cs"
                        csharp2cuda_temp_403 = (second)->scalar_value;
                    }
#line 1554 "SequencePathModule.cs"
                    csharp2cuda_temp_402 = csharp2cuda_temp_403;
                }
#line 1556 "SequencePathModule.cs"
                float* csharp2cuda_temp_404 = &((output)->scalar_value);
#line 1551 "SequencePathModule.cs"
                bool csharp2cuda_temp_405 = mathblocks_sequence_variation_value(a, csharp2cuda_temp_401, csharp2cuda_temp_402, ((opcode) == (29)), csharp2cuda_temp_404);
#line 1550 "SequencePathModule.cs"
                csharp2cuda_temp_400 = (!(csharp2cuda_temp_405));
            }
            else
            {
#line 1550 "SequencePathModule.cs"
                csharp2cuda_temp_400 = false;
            }
            if (csharp2cuda_temp_400)
            {
#line 1557 "SequencePathModule.cs"
#line 1557 "SequencePathModule.cs"
                int* csharp2cuda_temp_406 = &((output)->valid);
                (*(csharp2cuda_temp_406) = 0);
            }
#line 1558 "SequencePathModule.cs"
            break;
#line 1559 "SequencePathModule.cs"
        case 23:
#line 1560 "SequencePathModule.cs"
#line 1560 "SequencePathModule.cs"
            bool csharp2cuda_temp_407;
#line 1560 "SequencePathModule.cs"
            if (((thread) == (0)))
            {
#line 1563 "SequencePathModule.cs"
                int csharp2cuda_temp_408 = (first)->count;
#line 1564 "SequencePathModule.cs"
                float csharp2cuda_temp_409 = (second)->scalar_value;
#line 1565 "SequencePathModule.cs"
                float* csharp2cuda_temp_410 = &((output)->scalar_value);
#line 1561 "SequencePathModule.cs"
                bool csharp2cuda_temp_411 = mathblocks_sequence_recurrence_value(a, csharp2cuda_temp_408, csharp2cuda_temp_409, csharp2cuda_temp_410);
#line 1560 "SequencePathModule.cs"
                csharp2cuda_temp_407 = (!(csharp2cuda_temp_411));
            }
            else
            {
#line 1560 "SequencePathModule.cs"
                csharp2cuda_temp_407 = false;
            }
            if (csharp2cuda_temp_407)
            {
#line 1566 "SequencePathModule.cs"
#line 1566 "SequencePathModule.cs"
                int* csharp2cuda_temp_412 = &((output)->valid);
                (*(csharp2cuda_temp_412) = 0);
            }
#line 1567 "SequencePathModule.cs"
            break;
#line 1568 "SequencePathModule.cs"
        case 24:
#line 1569 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1570 "SequencePathModule.cs"
            {
#line 1571 "SequencePathModule.cs"
#line 1571 "SequencePathModule.cs"
                int csharp2cuda_temp_413 = (first)->count;
#line 1571 "SequencePathModule.cs"
                bool csharp2cuda_temp_414 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_413);
                if ((!(csharp2cuda_temp_414)))
                {
#line 1572 "SequencePathModule.cs"
                    break;
                }
#line 1573 "SequencePathModule.cs"
#line 1573 "SequencePathModule.cs"
                int csharp2cuda_temp_415 = (first)->count;
                if (((csharp2cuda_temp_415) <= (0)))
#line 1574 "SequencePathModule.cs"
                {
#line 1575 "SequencePathModule.cs"
#line 1575 "SequencePathModule.cs"
                    int* csharp2cuda_temp_416 = &((output)->valid);
                    (*(csharp2cuda_temp_416) = 0);
                }
                else
#line 1578 "SequencePathModule.cs"
                {
#line 1579 "SequencePathModule.cs"
                    float cumulative = 0.0f;
#line 1580 "SequencePathModule.cs"
                    float minimum = 0.0f;
#line 1581 "SequencePathModule.cs"
                    {
#line 1581 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1581 "SequencePathModule.cs"
                            int csharp2cuda_temp_418 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_418))))
                                break;
#line 1582 "SequencePathModule.cs"
                            {
#line 1583 "SequencePathModule.cs"
#line 1583 "SequencePathModule.cs"
                                float* csharp2cuda_temp_419 = &(cumulative);
#line 1583 "SequencePathModule.cs"
                                float csharp2cuda_temp_420 = *(csharp2cuda_temp_419);
#line 1583 "SequencePathModule.cs"
                                float csharp2cuda_temp_421 = (a)[index];
                                (*(csharp2cuda_temp_419) = __fadd_rn(csharp2cuda_temp_420, csharp2cuda_temp_421));
#line 1584 "SequencePathModule.cs"
#line 1584 "SequencePathModule.cs"
                                float* csharp2cuda_temp_422 = &(minimum);
#line 1584 "SequencePathModule.cs"
                                float csharp2cuda_temp_423;
#line 1584 "SequencePathModule.cs"
                                if (((minimum) < (cumulative)))
                                {
#line 1584 "SequencePathModule.cs"
                                    csharp2cuda_temp_423 = minimum;
                                }
                                else
                                {
#line 1584 "SequencePathModule.cs"
                                    csharp2cuda_temp_423 = cumulative;
                                }
                                (*(csharp2cuda_temp_422) = csharp2cuda_temp_423);
#line 1585 "SequencePathModule.cs"
#line 1585 "SequencePathModule.cs"
                                float* csharp2cuda_temp_424 = &((result)[index]);
                                (*(csharp2cuda_temp_424) = __fsub_rn(cumulative, minimum));
#line 1586 "SequencePathModule.cs"
#line 1586 "SequencePathModule.cs"
                                float csharp2cuda_temp_425 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_425))))
                                {
#line 1587 "SequencePathModule.cs"
#line 1587 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_426 = &((output)->valid);
                                    (*(csharp2cuda_temp_426) = 0);
                                }
                            }
#line 1581 "SequencePathModule.cs"
                            int* csharp2cuda_temp_417 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_417));
                        }
                    }
                }
            }
#line 1591 "SequencePathModule.cs"
            break;
#line 1592 "SequencePathModule.cs"
        case 25:
#line 1593 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1594 "SequencePathModule.cs"
            {
#line 1595 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_427 = (output)->data_pointer;
#line 1595 "SequencePathModule.cs"
                MathBlockSequencePathRun* runs = ((MathBlockSequencePathRun*)(csharp2cuda_temp_427));
#line 1596 "SequencePathModule.cs"
#line 1596 "SequencePathModule.cs"
                int csharp2cuda_temp_428 = (first)->count;
                if (((csharp2cuda_temp_428) == (0)))
#line 1597 "SequencePathModule.cs"
                {
#line 1598 "SequencePathModule.cs"
#line 1598 "SequencePathModule.cs"
                    int* csharp2cuda_temp_429 = &((output)->count);
                    (*(csharp2cuda_temp_429) = 0);
#line 1599 "SequencePathModule.cs"
#line 1599 "SequencePathModule.cs"
                    int* csharp2cuda_temp_430 = &((output)->rows);
                    (*(csharp2cuda_temp_430) = 0);
                }
                else
#line 1602 "SequencePathModule.cs"
                {
#line 1603 "SequencePathModule.cs"
                    int start = 0;
#line 1604 "SequencePathModule.cs"
                    int count = 0;
#line 1605 "SequencePathModule.cs"
                    {
#line 1605 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1605 "SequencePathModule.cs"
                            int csharp2cuda_temp_432 = (first)->count;
                            if (!(((index) <= (csharp2cuda_temp_432))))
                                break;
#line 1606 "SequencePathModule.cs"
                            {
#line 1607 "SequencePathModule.cs"
#line 1607 "SequencePathModule.cs"
                                int csharp2cuda_temp_433 = (first)->count;
#line 1607 "SequencePathModule.cs"
                                bool csharp2cuda_temp_434;
#line 1607 "SequencePathModule.cs"
                                if (((index) < (csharp2cuda_temp_433)))
                                {
#line 1607 "SequencePathModule.cs"
                                    float csharp2cuda_temp_435 = (a)[index];
#line 1607 "SequencePathModule.cs"
                                    float csharp2cuda_temp_436 = (a)[start];
#line 1607 "SequencePathModule.cs"
                                    csharp2cuda_temp_434 = ((csharp2cuda_temp_435) == (csharp2cuda_temp_436));
                                }
                                else
                                {
#line 1607 "SequencePathModule.cs"
                                    csharp2cuda_temp_434 = false;
                                }
                                if (csharp2cuda_temp_434)
                                {
#line 1608 "SequencePathModule.cs"
                                    goto csharp2cuda_for_continue_35;
                                }
#line 1609 "SequencePathModule.cs"
#line 1609 "SequencePathModule.cs"
                                bool csharp2cuda_temp_437 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1))));
                                if ((!(csharp2cuda_temp_437)))
#line 1610 "SequencePathModule.cs"
                                {
#line 1611 "SequencePathModule.cs"
#line 1611 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_438 = &((output)->count);
#line 1611 "SequencePathModule.cs"
                                    int csharp2cuda_temp_439 = (output)->capacity;
#line 1611 "SequencePathModule.cs"
                                    int csharp2cuda_temp_440;
#line 1611 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_439) == (2147483647)))
                                    {
#line 1611 "SequencePathModule.cs"
                                        csharp2cuda_temp_440 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 1613 "SequencePathModule.cs"
                                        int csharp2cuda_temp_441 = (output)->capacity;
#line 1611 "SequencePathModule.cs"
                                        csharp2cuda_temp_440 = csharp2cuda_i32_add(csharp2cuda_temp_441, 1);
                                    }
                                    (*(csharp2cuda_temp_438) = csharp2cuda_temp_440);
#line 1614 "SequencePathModule.cs"
#line 1614 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_442 = &((output)->rows);
#line 1614 "SequencePathModule.cs"
                                    int csharp2cuda_temp_443 = (output)->count;
                                    (*(csharp2cuda_temp_442) = csharp2cuda_temp_443);
#line 1615 "SequencePathModule.cs"
#line 1615 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_444 = &((output)->valid);
                                    (*(csharp2cuda_temp_444) = 0);
#line 1616 "SequencePathModule.cs"
                                    break;
                                }
#line 1618 "SequencePathModule.cs"
#line 1618 "SequencePathModule.cs"
                                int* csharp2cuda_temp_445 = &(((runs)[count]).start);
                                (*(csharp2cuda_temp_445) = start);
#line 1619 "SequencePathModule.cs"
#line 1619 "SequencePathModule.cs"
                                int* csharp2cuda_temp_446 = &(((runs)[count]).length);
                                (*(csharp2cuda_temp_446) = csharp2cuda_i32_sub(index, start));
#line 1620 "SequencePathModule.cs"
#line 1620 "SequencePathModule.cs"
                                float* csharp2cuda_temp_447 = &(((runs)[count]).value);
#line 1620 "SequencePathModule.cs"
                                float csharp2cuda_temp_448 = (a)[start];
                                (*(csharp2cuda_temp_447) = csharp2cuda_temp_448);
#line 1621 "SequencePathModule.cs"
#line 1621 "SequencePathModule.cs"
                                int* csharp2cuda_temp_449 = &(count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_449));
#line 1622 "SequencePathModule.cs"
#line 1622 "SequencePathModule.cs"
                                int* csharp2cuda_temp_450 = &(start);
                                (*(csharp2cuda_temp_450) = index);
                            }
                            csharp2cuda_for_continue_35:
#line 1605 "SequencePathModule.cs"
                            int* csharp2cuda_temp_431 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_431));
                        }
                    }
#line 1624 "SequencePathModule.cs"
                    if ((output)->valid)
#line 1625 "SequencePathModule.cs"
                    {
#line 1626 "SequencePathModule.cs"
#line 1626 "SequencePathModule.cs"
                        int* csharp2cuda_temp_451 = &((output)->count);
                        (*(csharp2cuda_temp_451) = count);
#line 1627 "SequencePathModule.cs"
#line 1627 "SequencePathModule.cs"
                        int* csharp2cuda_temp_452 = &((output)->rows);
                        (*(csharp2cuda_temp_452) = count);
                    }
                }
            }
#line 1631 "SequencePathModule.cs"
            break;
#line 1632 "SequencePathModule.cs"
        case 26:
#line 1633 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1634 "SequencePathModule.cs"
            {
#line 1635 "SequencePathModule.cs"
#line 1635 "SequencePathModule.cs"
                int csharp2cuda_temp_453 = (first)->columns;
#line 1635 "SequencePathModule.cs"
                bool csharp2cuda_temp_454 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_453);
                if ((!(csharp2cuda_temp_454)))
                {
#line 1636 "SequencePathModule.cs"
                    break;
                }
#line 1637 "SequencePathModule.cs"
#line 1637 "SequencePathModule.cs"
                int csharp2cuda_temp_455 = (first)->rows;
                if (((csharp2cuda_temp_455) <= (0)))
#line 1638 "SequencePathModule.cs"
                {
#line 1639 "SequencePathModule.cs"
#line 1639 "SequencePathModule.cs"
                    int* csharp2cuda_temp_456 = &((output)->valid);
                    (*(csharp2cuda_temp_456) = 0);
                }
                else
#line 1642 "SequencePathModule.cs"
                {
#line 1643 "SequencePathModule.cs"
                    {
#line 1643 "SequencePathModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 1643 "SequencePathModule.cs"
                            int csharp2cuda_temp_458 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_458))))
                                break;
#line 1644 "SequencePathModule.cs"
                            {
#line 1645 "SequencePathModule.cs"
#line 1645 "SequencePathModule.cs"
                                float* csharp2cuda_temp_459 = &((result)[column]);
#line 1645 "SequencePathModule.cs"
                                int csharp2cuda_temp_460 = (first)->rows;
#line 1645 "SequencePathModule.cs"
                                int csharp2cuda_temp_461 = (first)->columns;
#line 1645 "SequencePathModule.cs"
                                float csharp2cuda_temp_462 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_460, 1), csharp2cuda_temp_461), column)];
#line 1645 "SequencePathModule.cs"
                                float csharp2cuda_temp_463 = (a)[column];
                                (*(csharp2cuda_temp_459) = __fsub_rn(csharp2cuda_temp_462, csharp2cuda_temp_463));
#line 1646 "SequencePathModule.cs"
#line 1646 "SequencePathModule.cs"
                                float csharp2cuda_temp_464 = (result)[column];
                                if ((!(isfinite(csharp2cuda_temp_464))))
                                {
#line 1646 "SequencePathModule.cs"
#line 1646 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_465 = &((output)->valid);
                                    (*(csharp2cuda_temp_465) = 0);
                                }
                            }
#line 1643 "SequencePathModule.cs"
                            int* csharp2cuda_temp_457 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_457));
                        }
                    }
                }
            }
#line 1650 "SequencePathModule.cs"
            break;
#line 1651 "SequencePathModule.cs"
        case 27:
#line 1652 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1653 "SequencePathModule.cs"
            {
#line 1654 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1656 "SequencePathModule.cs"
                long long square = csharp2cuda_i64_mul(((long long)(dimension)), ((long long)(dimension)));
#line 1657 "SequencePathModule.cs"
                long long csharp2cuda_temp_466;
#line 1657 "SequencePathModule.cs"
                if (((square) > (2147483647LL)))
                {
#line 1657 "SequencePathModule.cs"
                    csharp2cuda_temp_466 = csharp2cuda_i64_neg(1LL);
                }
                else
                {
#line 1657 "SequencePathModule.cs"
                    csharp2cuda_temp_466 = csharp2cuda_i64_mul(square, ((long long)(dimension)));
                }
#line 1657 "SequencePathModule.cs"
                long long cells = csharp2cuda_temp_466;
#line 1658 "SequencePathModule.cs"
                int csharp2cuda_temp_467;
#line 1658 "SequencePathModule.cs"
                if (((cells) > (2147483647LL)))
                {
#line 1658 "SequencePathModule.cs"
                    csharp2cuda_temp_467 = csharp2cuda_i32_neg(1);
                }
                else
                {
#line 1658 "SequencePathModule.cs"
                    csharp2cuda_temp_467 = csharp2cuda_i32_from_bits(cells);
                }
#line 1658 "SequencePathModule.cs"
                int count = csharp2cuda_temp_467;
#line 1659 "SequencePathModule.cs"
#line 1659 "SequencePathModule.cs"
                bool csharp2cuda_temp_468 = mathblocks_sequence_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_468)))
                {
#line 1660 "SequencePathModule.cs"
                    break;
                }
#line 1661 "SequencePathModule.cs"
#line 1661 "SequencePathModule.cs"
                int csharp2cuda_temp_469 = (first)->rows;
#line 1661 "SequencePathModule.cs"
                bool csharp2cuda_temp_470;
#line 1661 "SequencePathModule.cs"
                if (!(((csharp2cuda_temp_469) < (1))))
                {
#line 1661 "SequencePathModule.cs"
                    bool csharp2cuda_temp_471;
#line 1661 "SequencePathModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
                    {
#line 1661 "SequencePathModule.cs"
                        csharp2cuda_temp_471 = ((dimension) > (0));
                    }
                    else
                    {
#line 1661 "SequencePathModule.cs"
                        csharp2cuda_temp_471 = false;
                    }
#line 1661 "SequencePathModule.cs"
                    csharp2cuda_temp_470 = csharp2cuda_temp_471;
                }
                else
                {
#line 1661 "SequencePathModule.cs"
                    csharp2cuda_temp_470 = true;
                }
                if (csharp2cuda_temp_470)
#line 1662 "SequencePathModule.cs"
                {
#line 1663 "SequencePathModule.cs"
#line 1663 "SequencePathModule.cs"
                    int* csharp2cuda_temp_472 = &((output)->valid);
                    (*(csharp2cuda_temp_472) = 0);
                }
                else
#line 1666 "SequencePathModule.cs"
                {
#line 1667 "SequencePathModule.cs"
                    float* level_one = scratch;
#line 1668 "SequencePathModule.cs"
                    float* level_two = csharp2cuda_pointer_add(scratch, dimension);
#line 1669 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(level_two, csharp2cuda_i32_mul(dimension, dimension));
#line 1670 "SequencePathModule.cs"
                    {
#line 1670 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1671 "SequencePathModule.cs"
#line 1671 "SequencePathModule.cs"
                            float* csharp2cuda_temp_474 = &((level_one)[index]);
                            (*(csharp2cuda_temp_474) = 0.0f);
#line 1670 "SequencePathModule.cs"
                            int* csharp2cuda_temp_473 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_473));
                        }
                    }
#line 1672 "SequencePathModule.cs"
                    {
#line 1672 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1673 "SequencePathModule.cs"
#line 1673 "SequencePathModule.cs"
                            float* csharp2cuda_temp_476 = &((level_two)[index]);
                            (*(csharp2cuda_temp_476) = 0.0f);
#line 1672 "SequencePathModule.cs"
                            int* csharp2cuda_temp_475 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
                        }
                    }
#line 1674 "SequencePathModule.cs"
                    {
#line 1674 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1675 "SequencePathModule.cs"
#line 1675 "SequencePathModule.cs"
                            float* csharp2cuda_temp_478 = &((result)[index]);
                            (*(csharp2cuda_temp_478) = 0.0f);
#line 1674 "SequencePathModule.cs"
                            int* csharp2cuda_temp_477 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_477));
                        }
                    }
#line 1676 "SequencePathModule.cs"
                    {
#line 1676 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1676 "SequencePathModule.cs"
                            int csharp2cuda_temp_480 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_480))))
                                break;
#line 1677 "SequencePathModule.cs"
                            {
#line 1678 "SequencePathModule.cs"
                                {
#line 1678 "SequencePathModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (dimension))))
                                            break;
#line 1679 "SequencePathModule.cs"
#line 1679 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_482 = &((increment)[index]);
#line 1679 "SequencePathModule.cs"
                                        float csharp2cuda_temp_483 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), index)];
#line 1679 "SequencePathModule.cs"
                                        float csharp2cuda_temp_484 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), index)];
                                        (*(csharp2cuda_temp_482) = __fsub_rn(csharp2cuda_temp_483, csharp2cuda_temp_484));
#line 1678 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_481 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_481));
                                    }
                                }
#line 1680 "SequencePathModule.cs"
                                {
#line 1680 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1681 "SequencePathModule.cs"
                                        {
#line 1682 "SequencePathModule.cs"
                                            {
#line 1682 "SequencePathModule.cs"
                                                int middle = 0;
                                                while (true)
                                                {
                                                    if (!(((middle) < (dimension))))
                                                        break;
#line 1683 "SequencePathModule.cs"
                                                    {
#line 1684 "SequencePathModule.cs"
                                                        {
#line 1684 "SequencePathModule.cs"
                                                            int right = 0;
                                                            while (true)
                                                            {
                                                                if (!(((right) < (dimension))))
                                                                    break;
#line 1685 "SequencePathModule.cs"
                                                                {
#line 1686 "SequencePathModule.cs"
                                                                    int target = csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle), dimension), right);
#line 1687 "SequencePathModule.cs"
#line 1687 "SequencePathModule.cs"
                                                                    float* csharp2cuda_temp_488 = &((result)[target]);
#line 1687 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_489 = *(csharp2cuda_temp_488);
#line 1688 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_490 = (level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)];
#line 1688 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_491 = (increment)[right];
#line 1689 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_492 = (level_one)[left];
#line 1689 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_493 = (increment)[middle];
#line 1689 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_494 = (increment)[right];
#line 1689 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_495 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_492, csharp2cuda_temp_493), csharp2cuda_temp_494), 2.0f);
#line 1690 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_496 = (increment)[left];
#line 1690 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_497 = (increment)[middle];
#line 1690 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_498 = (increment)[right];
#line 1690 "SequencePathModule.cs"
                                                                    float csharp2cuda_temp_499 = __fdiv_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_496, csharp2cuda_temp_497), csharp2cuda_temp_498), 6.0f);
                                                                    (*(csharp2cuda_temp_488) = __fadd_rn(csharp2cuda_temp_489, __fadd_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_490, csharp2cuda_temp_491), csharp2cuda_temp_495), csharp2cuda_temp_499)));
                                                                }
#line 1684 "SequencePathModule.cs"
                                                                int* csharp2cuda_temp_487 = &(right);
                                                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_487));
                                                            }
                                                        }
#line 1692 "SequencePathModule.cs"
#line 1692 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_500 = &((level_two)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), middle)]);
#line 1692 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_501 = *(csharp2cuda_temp_500);
#line 1693 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_502 = (level_one)[left];
#line 1693 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_503 = (increment)[middle];
#line 1694 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_504 = (increment)[left];
#line 1694 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_505 = (increment)[middle];
#line 1694 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_506 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_504, csharp2cuda_temp_505), 2.0f);
                                                        (*(csharp2cuda_temp_500) = __fadd_rn(csharp2cuda_temp_501, __fadd_rn(__fmul_rn(csharp2cuda_temp_502, csharp2cuda_temp_503), csharp2cuda_temp_506)));
                                                    }
#line 1682 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_486 = &(middle);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_486));
                                                }
                                            }
#line 1696 "SequencePathModule.cs"
#line 1696 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_507 = &((level_one)[left]);
#line 1696 "SequencePathModule.cs"
                                            float csharp2cuda_temp_508 = *(csharp2cuda_temp_507);
#line 1696 "SequencePathModule.cs"
                                            float csharp2cuda_temp_509 = (increment)[left];
                                            (*(csharp2cuda_temp_507) = __fadd_rn(csharp2cuda_temp_508, csharp2cuda_temp_509));
                                        }
#line 1680 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_485 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_485));
                                    }
                                }
                            }
#line 1676 "SequencePathModule.cs"
                            int* csharp2cuda_temp_479 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_479));
                        }
                    }
#line 1699 "SequencePathModule.cs"
                    {
#line 1699 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 1700 "SequencePathModule.cs"
#line 1700 "SequencePathModule.cs"
                            float csharp2cuda_temp_511 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_511))))
                            {
#line 1700 "SequencePathModule.cs"
#line 1700 "SequencePathModule.cs"
                                int* csharp2cuda_temp_512 = &((output)->valid);
                                (*(csharp2cuda_temp_512) = 0);
                            }
#line 1699 "SequencePathModule.cs"
                            int* csharp2cuda_temp_510 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_510));
                        }
                    }
                }
            }
#line 1703 "SequencePathModule.cs"
            break;
#line 1704 "SequencePathModule.cs"
        case 28:
#line 1705 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1706 "SequencePathModule.cs"
            {
#line 1707 "SequencePathModule.cs"
                int dimension = (first)->columns;
#line 1708 "SequencePathModule.cs"
#line 1708 "SequencePathModule.cs"
                bool csharp2cuda_temp_513 = mathblocks_sequence_set_matrix_shape(output, dimension, dimension);
                if ((!(csharp2cuda_temp_513)))
                {
#line 1709 "SequencePathModule.cs"
                    break;
                }
#line 1710 "SequencePathModule.cs"
#line 1710 "SequencePathModule.cs"
                bool csharp2cuda_temp_514;
#line 1710 "SequencePathModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
#line 1710 "SequencePathModule.cs"
                    csharp2cuda_temp_514 = ((dimension) > (0));
                }
                else
                {
#line 1710 "SequencePathModule.cs"
                    csharp2cuda_temp_514 = false;
                }
                if (csharp2cuda_temp_514)
#line 1711 "SequencePathModule.cs"
                {
#line 1712 "SequencePathModule.cs"
#line 1712 "SequencePathModule.cs"
                    int* csharp2cuda_temp_515 = &((output)->valid);
                    (*(csharp2cuda_temp_515) = 0);
                }
                else
#line 1715 "SequencePathModule.cs"
                {
#line 1716 "SequencePathModule.cs"
                    float* cumulative = scratch;
#line 1717 "SequencePathModule.cs"
                    float* increment = csharp2cuda_pointer_add(scratch, dimension);
#line 1718 "SequencePathModule.cs"
                    {
#line 1718 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (dimension))))
                                break;
#line 1719 "SequencePathModule.cs"
#line 1719 "SequencePathModule.cs"
                            float* csharp2cuda_temp_517 = &((cumulative)[index]);
                            (*(csharp2cuda_temp_517) = 0.0f);
#line 1718 "SequencePathModule.cs"
                            int* csharp2cuda_temp_516 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_516));
                        }
                    }
#line 1720 "SequencePathModule.cs"
                    {
#line 1720 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1721 "SequencePathModule.cs"
#line 1721 "SequencePathModule.cs"
                            float* csharp2cuda_temp_519 = &((result)[index]);
                            (*(csharp2cuda_temp_519) = 0.0f);
#line 1720 "SequencePathModule.cs"
                            int* csharp2cuda_temp_518 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_518));
                        }
                    }
#line 1722 "SequencePathModule.cs"
                    {
#line 1722 "SequencePathModule.cs"
                        int row = 1;
                        while (true)
                        {
#line 1722 "SequencePathModule.cs"
                            int csharp2cuda_temp_521 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_521))))
                                break;
#line 1723 "SequencePathModule.cs"
                            {
#line 1724 "SequencePathModule.cs"
                                {
#line 1724 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1725 "SequencePathModule.cs"
#line 1725 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_523 = &((increment)[column]);
#line 1725 "SequencePathModule.cs"
                                        float csharp2cuda_temp_524 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, dimension), column)];
#line 1725 "SequencePathModule.cs"
                                        float csharp2cuda_temp_525 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, 1), dimension), column)];
                                        (*(csharp2cuda_temp_523) = __fsub_rn(csharp2cuda_temp_524, csharp2cuda_temp_525));
#line 1724 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_522 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_522));
                                    }
                                }
#line 1726 "SequencePathModule.cs"
                                {
#line 1726 "SequencePathModule.cs"
                                    int left = 0;
                                    while (true)
                                    {
                                        if (!(((left) < (dimension))))
                                            break;
#line 1727 "SequencePathModule.cs"
                                        {
#line 1728 "SequencePathModule.cs"
                                            {
#line 1728 "SequencePathModule.cs"
                                                int right = 0;
                                                while (true)
                                                {
                                                    if (!(((right) < (dimension))))
                                                        break;
#line 1729 "SequencePathModule.cs"
                                                    {
#line 1730 "SequencePathModule.cs"
#line 1730 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_528 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, dimension), right)]);
#line 1730 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_529 = *(csharp2cuda_temp_528);
#line 1731 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_530 = (cumulative)[left];
#line 1731 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_531 = (increment)[right];
#line 1732 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_532 = (increment)[left];
#line 1732 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_533 = (increment)[right];
                                                        (*(csharp2cuda_temp_528) = __fadd_rn(csharp2cuda_temp_529, __fadd_rn(__fmul_rn(csharp2cuda_temp_530, csharp2cuda_temp_531), __fmul_rn(__fmul_rn(0.5f, csharp2cuda_temp_532), csharp2cuda_temp_533))));
                                                    }
#line 1728 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_527 = &(right);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_527));
                                                }
                                            }
                                        }
#line 1726 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_526 = &(left);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_526));
                                    }
                                }
#line 1735 "SequencePathModule.cs"
                                {
#line 1735 "SequencePathModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (dimension))))
                                            break;
#line 1736 "SequencePathModule.cs"
#line 1736 "SequencePathModule.cs"
                                        float* csharp2cuda_temp_535 = &((cumulative)[column]);
#line 1736 "SequencePathModule.cs"
                                        float csharp2cuda_temp_536 = *(csharp2cuda_temp_535);
#line 1736 "SequencePathModule.cs"
                                        float csharp2cuda_temp_537 = (increment)[column];
                                        (*(csharp2cuda_temp_535) = __fadd_rn(csharp2cuda_temp_536, csharp2cuda_temp_537));
#line 1735 "SequencePathModule.cs"
                                        int* csharp2cuda_temp_534 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_534));
                                    }
                                }
                            }
#line 1722 "SequencePathModule.cs"
                            int* csharp2cuda_temp_520 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_520));
                        }
                    }
#line 1738 "SequencePathModule.cs"
                    {
#line 1738 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_mul(dimension, dimension)))))
                                break;
#line 1739 "SequencePathModule.cs"
#line 1739 "SequencePathModule.cs"
                            float csharp2cuda_temp_539 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_539))))
                            {
#line 1739 "SequencePathModule.cs"
#line 1739 "SequencePathModule.cs"
                                int* csharp2cuda_temp_540 = &((output)->valid);
                                (*(csharp2cuda_temp_540) = 0);
                            }
#line 1738 "SequencePathModule.cs"
                            int* csharp2cuda_temp_538 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_538));
                        }
                    }
                }
            }
#line 1742 "SequencePathModule.cs"
            break;
#line 1743 "SequencePathModule.cs"
        case 30:
        case 31:
#line 1745 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1746 "SequencePathModule.cs"
            {
#line 1748 "SequencePathModule.cs"
#line 1748 "SequencePathModule.cs"
                int csharp2cuda_temp_541 = (first)->count;
                if (((csharp2cuda_temp_541) <= (0)))
                {
#line 1749 "SequencePathModule.cs"
#line 1749 "SequencePathModule.cs"
                    int* csharp2cuda_temp_542 = &((output)->valid);
                    (*(csharp2cuda_temp_542) = 0);
                }
                else
                {
#line 1751 "SequencePathModule.cs"
#line 1751 "SequencePathModule.cs"
                    float* csharp2cuda_temp_543 = &((output)->scalar_value);
#line 1751 "SequencePathModule.cs"
                    int csharp2cuda_temp_544 = (first)->count;
#line 1751 "SequencePathModule.cs"
                    float csharp2cuda_temp_545 = mathblocks_sequence_sign_change_value(a, csharp2cuda_temp_544, ((opcode) == (30)));
                    (*(csharp2cuda_temp_543) = csharp2cuda_temp_545);
                }
            }
#line 1753 "SequencePathModule.cs"
            break;
#line 1754 "SequencePathModule.cs"
        case 32:
#line 1755 "SequencePathModule.cs"
            if (((thread) == (0)))
#line 1756 "SequencePathModule.cs"
            {
#line 1757 "SequencePathModule.cs"
                int state_count = 0;
#line 1758 "SequencePathModule.cs"
#line 1758 "SequencePathModule.cs"
                float csharp2cuda_temp_546 = (second)->scalar_value;
#line 1758 "SequencePathModule.cs"
                int* csharp2cuda_temp_547 = &(state_count);
#line 1758 "SequencePathModule.cs"
                bool csharp2cuda_temp_548 = mathblocks_sequence_positive_integer(csharp2cuda_temp_546, csharp2cuda_temp_547);
#line 1758 "SequencePathModule.cs"
                bool csharp2cuda_temp_549;
#line 1758 "SequencePathModule.cs"
                if (!((!(csharp2cuda_temp_548))))
                {
#line 1758 "SequencePathModule.cs"
                    csharp2cuda_temp_549 = ((state_count) > (mathblocks_limit_state_count()));
                }
                else
                {
#line 1758 "SequencePathModule.cs"
                    csharp2cuda_temp_549 = true;
                }
                if (csharp2cuda_temp_549)
#line 1759 "SequencePathModule.cs"
                {
#line 1760 "SequencePathModule.cs"
#line 1760 "SequencePathModule.cs"
                    int* csharp2cuda_temp_550 = &((output)->valid);
                    (*(csharp2cuda_temp_550) = 0);
                }
                else
#line 1763 "SequencePathModule.cs"
                {
#line 1764 "SequencePathModule.cs"
#line 1764 "SequencePathModule.cs"
                    bool csharp2cuda_temp_551 = mathblocks_sequence_set_matrix_shape(output, state_count, state_count);
                    if ((!(csharp2cuda_temp_551)))
                    {
#line 1765 "SequencePathModule.cs"
                        break;
                    }
#line 1766 "SequencePathModule.cs"
                    {
#line 1766 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1766 "SequencePathModule.cs"
                            bool csharp2cuda_temp_553 = (output)->valid;
#line 1766 "SequencePathModule.cs"
                            bool csharp2cuda_temp_554;
#line 1766 "SequencePathModule.cs"
                            if (csharp2cuda_temp_553)
                            {
#line 1766 "SequencePathModule.cs"
                                int csharp2cuda_temp_555 = (output)->count;
#line 1766 "SequencePathModule.cs"
                                csharp2cuda_temp_554 = ((index) < (csharp2cuda_temp_555));
                            }
                            else
                            {
#line 1766 "SequencePathModule.cs"
                                csharp2cuda_temp_554 = false;
                            }
                            if (!(csharp2cuda_temp_554))
                                break;
#line 1767 "SequencePathModule.cs"
#line 1767 "SequencePathModule.cs"
                            float* csharp2cuda_temp_556 = &((result)[index]);
                            (*(csharp2cuda_temp_556) = 0.0f);
#line 1766 "SequencePathModule.cs"
                            int* csharp2cuda_temp_552 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_552));
                        }
                    }
#line 1768 "SequencePathModule.cs"
                    {
#line 1768 "SequencePathModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1768 "SequencePathModule.cs"
                            bool csharp2cuda_temp_558 = (output)->valid;
#line 1768 "SequencePathModule.cs"
                            bool csharp2cuda_temp_559;
#line 1768 "SequencePathModule.cs"
                            if (csharp2cuda_temp_558)
                            {
#line 1768 "SequencePathModule.cs"
                                int csharp2cuda_temp_560 = (first)->count;
#line 1768 "SequencePathModule.cs"
                                csharp2cuda_temp_559 = ((index) < (csharp2cuda_temp_560));
                            }
                            else
                            {
#line 1768 "SequencePathModule.cs"
                                csharp2cuda_temp_559 = false;
                            }
                            if (!(csharp2cuda_temp_559))
                                break;
#line 1769 "SequencePathModule.cs"
                            {
#line 1770 "SequencePathModule.cs"
                                int state = 0;
#line 1771 "SequencePathModule.cs"
#line 1771 "SequencePathModule.cs"
                                float csharp2cuda_temp_561 = (a)[index];
#line 1771 "SequencePathModule.cs"
                                int* csharp2cuda_temp_562 = &(state);
#line 1771 "SequencePathModule.cs"
                                bool csharp2cuda_temp_563 = mathblocks_nonnegative_integer(csharp2cuda_temp_561, csharp2cuda_temp_562);
#line 1771 "SequencePathModule.cs"
                                bool csharp2cuda_temp_564;
#line 1771 "SequencePathModule.cs"
                                if (!((!(csharp2cuda_temp_563))))
                                {
#line 1771 "SequencePathModule.cs"
                                    csharp2cuda_temp_564 = ((state) >= (state_count));
                                }
                                else
                                {
#line 1771 "SequencePathModule.cs"
                                    csharp2cuda_temp_564 = true;
                                }
                                if (csharp2cuda_temp_564)
                                {
#line 1772 "SequencePathModule.cs"
#line 1772 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_565 = &((output)->valid);
                                    (*(csharp2cuda_temp_565) = 0);
                                }
                            }
#line 1768 "SequencePathModule.cs"
                            int* csharp2cuda_temp_557 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_557));
                        }
                    }
#line 1774 "SequencePathModule.cs"
                    {
#line 1774 "SequencePathModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 1774 "SequencePathModule.cs"
                            bool csharp2cuda_temp_567 = (output)->valid;
#line 1774 "SequencePathModule.cs"
                            bool csharp2cuda_temp_568;
#line 1774 "SequencePathModule.cs"
                            if (csharp2cuda_temp_567)
                            {
#line 1774 "SequencePathModule.cs"
                                int csharp2cuda_temp_569 = (first)->count;
#line 1774 "SequencePathModule.cs"
                                csharp2cuda_temp_568 = ((index) < (csharp2cuda_temp_569));
                            }
                            else
                            {
#line 1774 "SequencePathModule.cs"
                                csharp2cuda_temp_568 = false;
                            }
                            if (!(csharp2cuda_temp_568))
                                break;
#line 1775 "SequencePathModule.cs"
#line 1775 "SequencePathModule.cs"
                            float csharp2cuda_temp_570 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 1775 "SequencePathModule.cs"
                            float csharp2cuda_temp_571 = (a)[index];
#line 1775 "SequencePathModule.cs"
                            float* csharp2cuda_temp_572 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_f64_to_i32(csharp2cuda_temp_570), state_count), csharp2cuda_f64_to_i32(csharp2cuda_temp_571))]);
#line 1775 "SequencePathModule.cs"
                            float csharp2cuda_temp_573 = *(csharp2cuda_temp_572);
                            (*(csharp2cuda_temp_572) = __fadd_rn(csharp2cuda_temp_573, 1.0f));
#line 1774 "SequencePathModule.cs"
                            int* csharp2cuda_temp_566 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_566));
                        }
                    }
                }
            }
#line 1778 "SequencePathModule.cs"
            break;
#line 1785 "SequencePathModule.cs"
        case 33:
        case 34:
        case 35:
        case 36:
#line 1789 "SequencePathModule.cs"
            {
#line 1790 "SequencePathModule.cs"
                bool shift_forward = ((opcode) < (35));
#line 1791 "SequencePathModule.cs"
                int csharp2cuda_temp_574 = csharp2cuda_i32_rem(opcode, 2);
#line 1791 "SequencePathModule.cs"
                bool shift_sibling = ((csharp2cuda_temp_574) == (0));
#line 1792 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_575;
#line 1792 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1792 "SequencePathModule.cs"
                    csharp2cuda_temp_575 = (inputs)[3];
                }
                else
                {
#line 1792 "SequencePathModule.cs"
                    csharp2cuda_temp_575 = ((MathBlockSlot*)(nullptr));
                }
#line 1792 "SequencePathModule.cs"
                const MathBlockSlot* shift_offset_input = csharp2cuda_temp_575;
#line 1793 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_576;
#line 1793 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1793 "SequencePathModule.cs"
                    csharp2cuda_temp_576 = (inputs)[4];
                }
                else
                {
#line 1793 "SequencePathModule.cs"
                    csharp2cuda_temp_576 = ((MathBlockSlot*)(nullptr));
                }
#line 1793 "SequencePathModule.cs"
                const MathBlockSlot* shift_fill_input = csharp2cuda_temp_576;
#line 1794 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_577 = (second)->data_pointer;
#line 1794 "SequencePathModule.cs"
                const int* shift_flags = ((int*)(csharp2cuda_temp_577));
#line 1795 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_578 = (third)->data_pointer;
#line 1795 "SequencePathModule.cs"
                const float* shift_counts = ((float*)(csharp2cuda_temp_578));
#line 1796 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_579 = (output)->data_pointer;
#line 1796 "SequencePathModule.cs"
                int* shift_boolean = ((int*)(csharp2cuda_temp_579));
#line 1797 "SequencePathModule.cs"
                int shift_rows = (first)->count;
#line 1798 "SequencePathModule.cs"
#line 1798 "SequencePathModule.cs"
                bool csharp2cuda_temp_580 = mathblocks_sequence_set_vector_shape(output, shift_rows);
                if ((!(csharp2cuda_temp_580)))
                {
#line 1799 "SequencePathModule.cs"
                    break;
                }
#line 1800 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1801 "SequencePathModule.cs"
                {
#line 1802 "SequencePathModule.cs"
                    float csharp2cuda_temp_581;
#line 1802 "SequencePathModule.cs"
                    if (((((void*)(shift_offset_input))) == (((void*)(nullptr)))))
                    {
#line 1802 "SequencePathModule.cs"
                        csharp2cuda_temp_581 = 0.0f;
                    }
                    else
                    {
#line 1802 "SequencePathModule.cs"
                        csharp2cuda_temp_581 = (shift_offset_input)->scalar_value;
                    }
#line 1802 "SequencePathModule.cs"
                    float shift_offset_value = csharp2cuda_temp_581;
#line 1803 "SequencePathModule.cs"
#line 1803 "SequencePathModule.cs"
                    int csharp2cuda_temp_582;
#line 1803 "SequencePathModule.cs"
                    if (shift_sibling)
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_582 = 4;
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_582 = 5;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_583;
#line 1803 "SequencePathModule.cs"
                    if (!(((input_count) != (csharp2cuda_temp_582))))
                    {
#line 1803 "SequencePathModule.cs"
                        bool csharp2cuda_temp_584 = (shift_offset_input)->valid;
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_583 = (!(csharp2cuda_temp_584));
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_583 = true;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_585;
#line 1803 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_583))
                    {
#line 1803 "SequencePathModule.cs"
                        bool csharp2cuda_temp_586;
#line 1803 "SequencePathModule.cs"
                        if ((!(shift_sibling)))
                        {
#line 1803 "SequencePathModule.cs"
                            bool csharp2cuda_temp_587 = (shift_fill_input)->valid;
#line 1803 "SequencePathModule.cs"
                            csharp2cuda_temp_586 = (!(csharp2cuda_temp_587));
                        }
                        else
                        {
#line 1803 "SequencePathModule.cs"
                            csharp2cuda_temp_586 = false;
                        }
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_585 = csharp2cuda_temp_586;
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_585 = true;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_588;
#line 1803 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_585))
                    {
#line 1804 "SequencePathModule.cs"
                        int csharp2cuda_temp_589 = (second)->count;
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = ((csharp2cuda_temp_589) != (shift_rows));
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_588 = true;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_590;
#line 1803 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_588))
                    {
#line 1804 "SequencePathModule.cs"
                        int csharp2cuda_temp_591 = (third)->count;
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_590 = ((csharp2cuda_temp_591) != (shift_rows));
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_590 = true;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_592;
#line 1803 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_590))
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_592 = (!(((shift_offset_value) >= (1.0f))));
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_592 = true;
                    }
#line 1803 "SequencePathModule.cs"
                    bool csharp2cuda_temp_593;
#line 1803 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_592))
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_593 = ((shift_offset_value) != (truncf(shift_offset_value)));
                    }
                    else
                    {
#line 1803 "SequencePathModule.cs"
                        csharp2cuda_temp_593 = true;
                    }
                    if (csharp2cuda_temp_593)
                    {
#line 1806 "SequencePathModule.cs"
#line 1806 "SequencePathModule.cs"
                        int* csharp2cuda_temp_594 = &((output)->valid);
                        (*(csharp2cuda_temp_594) = 0);
                    }
#line 1807 "SequencePathModule.cs"
#line 1807 "SequencePathModule.cs"
                    float* csharp2cuda_temp_595 = &((output)->scalar_value);
#line 1807 "SequencePathModule.cs"
                    float csharp2cuda_temp_596;
#line 1807 "SequencePathModule.cs"
                    if (((shift_offset_value) < (((float)(shift_rows)))))
                    {
#line 1807 "SequencePathModule.cs"
                        csharp2cuda_temp_596 = shift_offset_value;
                    }
                    else
                    {
#line 1807 "SequencePathModule.cs"
                        csharp2cuda_temp_596 = ((float)(shift_rows));
                    }
                    (*(csharp2cuda_temp_595) = csharp2cuda_temp_596);
                }
#line 1809 "SequencePathModule.cs"
                __syncthreads();
#line 1810 "SequencePathModule.cs"
                {
#line 1810 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1810 "SequencePathModule.cs"
                        bool csharp2cuda_temp_599 = (output)->valid;
#line 1810 "SequencePathModule.cs"
                        bool csharp2cuda_temp_600;
#line 1810 "SequencePathModule.cs"
                        if (csharp2cuda_temp_599)
                        {
#line 1810 "SequencePathModule.cs"
                            csharp2cuda_temp_600 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1810 "SequencePathModule.cs"
                            csharp2cuda_temp_600 = false;
                        }
                        if (!(csharp2cuda_temp_600))
                            break;
#line 1811 "SequencePathModule.cs"
                        {
#line 1812 "SequencePathModule.cs"
                            float shift_count_value = (shift_counts)[shift_index];
#line 1813 "SequencePathModule.cs"
#line 1813 "SequencePathModule.cs"
                            bool csharp2cuda_temp_601;
#line 1813 "SequencePathModule.cs"
                            if (!((!(((shift_count_value) >= (0.0f))))))
                            {
#line 1813 "SequencePathModule.cs"
                                csharp2cuda_temp_601 = ((shift_count_value) != (truncf(shift_count_value)));
                            }
                            else
                            {
#line 1813 "SequencePathModule.cs"
                                csharp2cuda_temp_601 = true;
                            }
#line 1813 "SequencePathModule.cs"
                            bool csharp2cuda_temp_602;
#line 1813 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_601))
                            {
#line 1813 "SequencePathModule.cs"
                                csharp2cuda_temp_602 = (!(isfinite(shift_count_value)));
                            }
                            else
                            {
#line 1813 "SequencePathModule.cs"
                                csharp2cuda_temp_602 = true;
                            }
                            if (csharp2cuda_temp_602)
                            {
#line 1814 "SequencePathModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 1810 "SequencePathModule.cs"
                        int* csharp2cuda_temp_597 = &(shift_index);
#line 1810 "SequencePathModule.cs"
                        int csharp2cuda_temp_598 = *(csharp2cuda_temp_597);
                        (*(csharp2cuda_temp_597) = csharp2cuda_i32_add(csharp2cuda_temp_598, blockDim.x));
                    }
                }
#line 1816 "SequencePathModule.cs"
                __syncthreads();
#line 1817 "SequencePathModule.cs"
                float csharp2cuda_temp_603 = (output)->scalar_value;
#line 1817 "SequencePathModule.cs"
                int shift_offset = csharp2cuda_f64_to_i32(csharp2cuda_temp_603);
#line 1818 "SequencePathModule.cs"
                float shift_fill = 0.0f;
#line 1819 "SequencePathModule.cs"
#line 1819 "SequencePathModule.cs"
                bool csharp2cuda_temp_604 = (output)->valid;
#line 1819 "SequencePathModule.cs"
                bool csharp2cuda_temp_605;
#line 1819 "SequencePathModule.cs"
                if (csharp2cuda_temp_604)
                {
#line 1819 "SequencePathModule.cs"
                    csharp2cuda_temp_605 = (!(shift_sibling));
                }
                else
                {
#line 1819 "SequencePathModule.cs"
                    csharp2cuda_temp_605 = false;
                }
                if (csharp2cuda_temp_605)
                {
#line 1820 "SequencePathModule.cs"
#line 1820 "SequencePathModule.cs"
                    float* csharp2cuda_temp_606 = &(shift_fill);
#line 1820 "SequencePathModule.cs"
                    float csharp2cuda_temp_607 = (shift_fill_input)->scalar_value;
                    (*(csharp2cuda_temp_606) = csharp2cuda_temp_607);
                }
#line 1821 "SequencePathModule.cs"
                {
#line 1821 "SequencePathModule.cs"
                    int shift_index = thread;
                    while (true)
                    {
#line 1821 "SequencePathModule.cs"
                        bool csharp2cuda_temp_610 = (output)->valid;
#line 1821 "SequencePathModule.cs"
                        bool csharp2cuda_temp_611;
#line 1821 "SequencePathModule.cs"
                        if (csharp2cuda_temp_610)
                        {
#line 1821 "SequencePathModule.cs"
                            csharp2cuda_temp_611 = ((shift_index) < (shift_rows));
                        }
                        else
                        {
#line 1821 "SequencePathModule.cs"
                            csharp2cuda_temp_611 = false;
                        }
                        if (!(csharp2cuda_temp_611))
                            break;
#line 1822 "SequencePathModule.cs"
                        {
#line 1823 "SequencePathModule.cs"
                            bool shift_available = false;
#line 1824 "SequencePathModule.cs"
                            int shift_source = 0;
#line 1825 "SequencePathModule.cs"
                            if (shift_forward)
#line 1826 "SequencePathModule.cs"
                            {
#line 1827 "SequencePathModule.cs"
                                if (((shift_index) < (csharp2cuda_i32_sub(shift_rows, shift_offset))))
#line 1828 "SequencePathModule.cs"
                                {
#line 1829 "SequencePathModule.cs"
#line 1829 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_612 = &(shift_source);
                                    (*(csharp2cuda_temp_612) = csharp2cuda_i32_add(shift_index, shift_offset));
#line 1830 "SequencePathModule.cs"
#line 1830 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_613 = &(shift_available);
#line 1830 "SequencePathModule.cs"
                                    float csharp2cuda_temp_614 = (shift_counts)[shift_source];
#line 1830 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_615;
#line 1830 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_614) >= (((float)(shift_offset)))))
                                    {
#line 1830 "SequencePathModule.cs"
                                        csharp2cuda_temp_615 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1830 "SequencePathModule.cs"
                                        csharp2cuda_temp_615 = false;
                                    }
                                    (*(csharp2cuda_temp_613) = csharp2cuda_temp_615);
                                }
                            }
                            else
                            {
#line 1833 "SequencePathModule.cs"
                                if (((shift_index) >= (shift_offset)))
#line 1834 "SequencePathModule.cs"
                                {
#line 1835 "SequencePathModule.cs"
#line 1835 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_616 = &(shift_source);
                                    (*(csharp2cuda_temp_616) = csharp2cuda_i32_sub(shift_index, shift_offset));
#line 1836 "SequencePathModule.cs"
#line 1836 "SequencePathModule.cs"
                                    bool* csharp2cuda_temp_617 = &(shift_available);
#line 1836 "SequencePathModule.cs"
                                    float csharp2cuda_temp_618 = (shift_counts)[shift_index];
#line 1836 "SequencePathModule.cs"
                                    bool csharp2cuda_temp_619;
#line 1836 "SequencePathModule.cs"
                                    if (((csharp2cuda_temp_618) >= (((float)(shift_offset)))))
                                    {
#line 1836 "SequencePathModule.cs"
                                        csharp2cuda_temp_619 = (shift_flags)[shift_source];
                                    }
                                    else
                                    {
#line 1836 "SequencePathModule.cs"
                                        csharp2cuda_temp_619 = false;
                                    }
                                    (*(csharp2cuda_temp_617) = csharp2cuda_temp_619);
                                }
                            }
#line 1838 "SequencePathModule.cs"
                            if (shift_sibling)
                            {
#line 1839 "SequencePathModule.cs"
#line 1839 "SequencePathModule.cs"
                                int* csharp2cuda_temp_620 = &((shift_boolean)[shift_index]);
                                (*(csharp2cuda_temp_620) = shift_available);
                            }
                            else
                            {
#line 1841 "SequencePathModule.cs"
#line 1841 "SequencePathModule.cs"
                                float* csharp2cuda_temp_621 = &((result)[shift_index]);
#line 1841 "SequencePathModule.cs"
                                float csharp2cuda_temp_622;
#line 1841 "SequencePathModule.cs"
                                if (shift_available)
                                {
#line 1841 "SequencePathModule.cs"
                                    csharp2cuda_temp_622 = (a)[shift_source];
                                }
                                else
                                {
#line 1841 "SequencePathModule.cs"
                                    csharp2cuda_temp_622 = shift_fill;
                                }
                                (*(csharp2cuda_temp_621) = csharp2cuda_temp_622);
                            }
                        }
#line 1821 "SequencePathModule.cs"
                        int* csharp2cuda_temp_608 = &(shift_index);
#line 1821 "SequencePathModule.cs"
                        int csharp2cuda_temp_609 = *(csharp2cuda_temp_608);
                        (*(csharp2cuda_temp_608) = csharp2cuda_i32_add(csharp2cuda_temp_609, blockDim.x));
                    }
                }
#line 1843 "SequencePathModule.cs"
                break;
            }
#line 1845 "SequencePathModule.cs"
        case 37:
        case 38:
        case 39:
        case 40:
        case 41:
        case 42:
#line 1851 "SequencePathModule.cs"
            mathblocks_sequence_offsets(opcode, inputs, input_count, output);
#line 1852 "SequencePathModule.cs"
            break;
#line 1860 "SequencePathModule.cs"
        case 43:
        case 44:
#line 1862 "SequencePathModule.cs"
            {
#line 1863 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_623;
#line 1863 "SequencePathModule.cs"
                if (((input_count) > (3)))
                {
#line 1863 "SequencePathModule.cs"
                    csharp2cuda_temp_623 = (inputs)[3];
                }
                else
                {
#line 1863 "SequencePathModule.cs"
                    csharp2cuda_temp_623 = ((MathBlockSlot*)(nullptr));
                }
#line 1863 "SequencePathModule.cs"
                const MathBlockSlot* start_slot = csharp2cuda_temp_623;
#line 1864 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_624;
#line 1864 "SequencePathModule.cs"
                if (((input_count) > (4)))
                {
#line 1864 "SequencePathModule.cs"
                    csharp2cuda_temp_624 = (inputs)[4];
                }
                else
                {
#line 1864 "SequencePathModule.cs"
                    csharp2cuda_temp_624 = ((MathBlockSlot*)(nullptr));
                }
#line 1864 "SequencePathModule.cs"
                const MathBlockSlot* end_slot = csharp2cuda_temp_624;
#line 1865 "SequencePathModule.cs"
                MathBlockSlot* csharp2cuda_temp_625;
#line 1865 "SequencePathModule.cs"
                if (((input_count) > (5)))
                {
#line 1865 "SequencePathModule.cs"
                    csharp2cuda_temp_625 = (inputs)[5];
                }
                else
                {
#line 1865 "SequencePathModule.cs"
                    csharp2cuda_temp_625 = ((MathBlockSlot*)(nullptr));
                }
#line 1865 "SequencePathModule.cs"
                const MathBlockSlot* fill_slot = csharp2cuda_temp_625;
#line 1866 "SequencePathModule.cs"
                int* csharp2cuda_temp_626;
#line 1866 "SequencePathModule.cs"
                if (((((void*)(second))) == (((void*)(nullptr)))))
                {
#line 1866 "SequencePathModule.cs"
                    csharp2cuda_temp_626 = ((int*)(nullptr));
                }
                else
                {
#line 1866 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_627 = (second)->data_pointer;
#line 1866 "SequencePathModule.cs"
                    csharp2cuda_temp_626 = ((int*)(csharp2cuda_temp_627));
                }
#line 1866 "SequencePathModule.cs"
                const int* available = csharp2cuda_temp_626;
#line 1867 "SequencePathModule.cs"
                float* csharp2cuda_temp_628;
#line 1867 "SequencePathModule.cs"
                if (((((void*)(third))) == (((void*)(nullptr)))))
                {
#line 1867 "SequencePathModule.cs"
                    csharp2cuda_temp_628 = ((float*)(nullptr));
                }
                else
                {
#line 1867 "SequencePathModule.cs"
                    unsigned long long csharp2cuda_temp_629 = (third)->data_pointer;
#line 1867 "SequencePathModule.cs"
                    csharp2cuda_temp_628 = ((float*)(csharp2cuda_temp_629));
                }
#line 1867 "SequencePathModule.cs"
                const float* counts = csharp2cuda_temp_628;
#line 1868 "SequencePathModule.cs"
                unsigned long long csharp2cuda_temp_630 = (output)->data_pointer;
#line 1868 "SequencePathModule.cs"
                int* flags = ((int*)(csharp2cuda_temp_630));
#line 1869 "SequencePathModule.cs"
                if (((thread) == (0)))
#line 1870 "SequencePathModule.cs"
                {
#line 1871 "SequencePathModule.cs"
                    int count = (first)->count;
#line 1872 "SequencePathModule.cs"
                    float start = (start_slot)->scalar_value;
#line 1873 "SequencePathModule.cs"
                    float end = (end_slot)->scalar_value;
#line 1874 "SequencePathModule.cs"
                    float fill = 0.0f;
#line 1875 "SequencePathModule.cs"
                    if (((opcode) == (43)))
                    {
#line 1876 "SequencePathModule.cs"
#line 1876 "SequencePathModule.cs"
                        float* csharp2cuda_temp_631 = &(fill);
#line 1876 "SequencePathModule.cs"
                        float csharp2cuda_temp_632 = (fill_slot)->scalar_value;
                        (*(csharp2cuda_temp_631) = csharp2cuda_temp_632);
                    }
#line 1877 "SequencePathModule.cs"
#line 1877 "SequencePathModule.cs"
                    bool csharp2cuda_temp_633 = mathblocks_sequence_set_vector_shape(output, count);
                    if ((!(csharp2cuda_temp_633)))
                    {
#line 1878 "SequencePathModule.cs"
                        break;
                    }
#line 1879 "SequencePathModule.cs"
#line 1879 "SequencePathModule.cs"
                    bool csharp2cuda_temp_634 = (start_slot)->valid;
#line 1879 "SequencePathModule.cs"
                    bool csharp2cuda_temp_635;
#line 1879 "SequencePathModule.cs"
                    if (!((!(csharp2cuda_temp_634))))
                    {
#line 1879 "SequencePathModule.cs"
                        bool csharp2cuda_temp_636 = (end_slot)->valid;
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_635 = (!(csharp2cuda_temp_636));
                    }
                    else
                    {
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_635 = true;
                    }
#line 1879 "SequencePathModule.cs"
                    bool csharp2cuda_temp_637;
#line 1879 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_635))
                    {
#line 1879 "SequencePathModule.cs"
                        bool csharp2cuda_temp_638;
#line 1879 "SequencePathModule.cs"
                        if (((opcode) == (43)))
                        {
#line 1879 "SequencePathModule.cs"
                            bool csharp2cuda_temp_639 = (fill_slot)->valid;
#line 1879 "SequencePathModule.cs"
                            csharp2cuda_temp_638 = (!(csharp2cuda_temp_639));
                        }
                        else
                        {
#line 1879 "SequencePathModule.cs"
                            csharp2cuda_temp_638 = false;
                        }
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = csharp2cuda_temp_638;
                    }
                    else
                    {
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_637 = true;
                    }
#line 1879 "SequencePathModule.cs"
                    bool csharp2cuda_temp_640;
#line 1879 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_637))
                    {
#line 1880 "SequencePathModule.cs"
                        int csharp2cuda_temp_641 = (second)->count;
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_640 = ((csharp2cuda_temp_641) != (count));
                    }
                    else
                    {
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_640 = true;
                    }
#line 1879 "SequencePathModule.cs"
                    bool csharp2cuda_temp_642;
#line 1879 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_640))
                    {
#line 1880 "SequencePathModule.cs"
                        int csharp2cuda_temp_643 = (third)->count;
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_642 = ((csharp2cuda_temp_643) != (count));
                    }
                    else
                    {
#line 1879 "SequencePathModule.cs"
                        csharp2cuda_temp_642 = true;
                    }
                    if (csharp2cuda_temp_642)
#line 1881 "SequencePathModule.cs"
                    {
#line 1882 "SequencePathModule.cs"
#line 1882 "SequencePathModule.cs"
                        int* csharp2cuda_temp_644 = &((output)->valid);
                        (*(csharp2cuda_temp_644) = 0);
                    }
#line 1884 "SequencePathModule.cs"
#line 1884 "SequencePathModule.cs"
                    bool csharp2cuda_temp_645;
#line 1884 "SequencePathModule.cs"
                    if (!((!(isfinite(start)))))
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_645 = (!(isfinite(end)));
                    }
                    else
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_645 = true;
                    }
#line 1884 "SequencePathModule.cs"
                    bool csharp2cuda_temp_646;
#line 1884 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_645))
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_646 = ((start) != (floorf(start)));
                    }
                    else
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_646 = true;
                    }
#line 1884 "SequencePathModule.cs"
                    bool csharp2cuda_temp_647;
#line 1884 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_646))
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_647 = ((end) != (floorf(end)));
                    }
                    else
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_647 = true;
                    }
#line 1884 "SequencePathModule.cs"
                    bool csharp2cuda_temp_648;
#line 1884 "SequencePathModule.cs"
                    if (!(csharp2cuda_temp_647))
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_648 = ((start) > (end));
                    }
                    else
                    {
#line 1884 "SequencePathModule.cs"
                        csharp2cuda_temp_648 = true;
                    }
                    if (csharp2cuda_temp_648)
#line 1886 "SequencePathModule.cs"
                    {
#line 1887 "SequencePathModule.cs"
#line 1887 "SequencePathModule.cs"
                        int* csharp2cuda_temp_649 = &((output)->valid);
                        (*(csharp2cuda_temp_649) = 0);
                    }
#line 1889 "SequencePathModule.cs"
                    {
#line 1889 "SequencePathModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 1889 "SequencePathModule.cs"
                            bool csharp2cuda_temp_651 = (output)->valid;
#line 1889 "SequencePathModule.cs"
                            bool csharp2cuda_temp_652;
#line 1889 "SequencePathModule.cs"
                            if (csharp2cuda_temp_651)
                            {
#line 1889 "SequencePathModule.cs"
                                csharp2cuda_temp_652 = ((row) < (count));
                            }
                            else
                            {
#line 1889 "SequencePathModule.cs"
                                csharp2cuda_temp_652 = false;
                            }
                            if (!(csharp2cuda_temp_652))
                                break;
#line 1890 "SequencePathModule.cs"
#line 1890 "SequencePathModule.cs"
                            float csharp2cuda_temp_653 = (counts)[row];
#line 1890 "SequencePathModule.cs"
                            bool csharp2cuda_temp_654;
#line 1890 "SequencePathModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_653)))))
                            {
#line 1890 "SequencePathModule.cs"
                                float csharp2cuda_temp_655 = (counts)[row];
#line 1890 "SequencePathModule.cs"
                                csharp2cuda_temp_654 = ((csharp2cuda_temp_655) < (0.0f));
                            }
                            else
                            {
#line 1890 "SequencePathModule.cs"
                                csharp2cuda_temp_654 = true;
                            }
#line 1890 "SequencePathModule.cs"
                            bool csharp2cuda_temp_656;
#line 1890 "SequencePathModule.cs"
                            if (!(csharp2cuda_temp_654))
                            {
#line 1890 "SequencePathModule.cs"
                                float csharp2cuda_temp_657 = (counts)[row];
#line 1890 "SequencePathModule.cs"
                                float csharp2cuda_temp_658 = (counts)[row];
#line 1890 "SequencePathModule.cs"
                                csharp2cuda_temp_656 = ((csharp2cuda_temp_657) != (floorf(csharp2cuda_temp_658)));
                            }
                            else
                            {
#line 1890 "SequencePathModule.cs"
                                csharp2cuda_temp_656 = true;
                            }
                            if (csharp2cuda_temp_656)
                            {
#line 1891 "SequencePathModule.cs"
#line 1891 "SequencePathModule.cs"
                                int* csharp2cuda_temp_659 = &((output)->valid);
                                (*(csharp2cuda_temp_659) = 0);
                            }
#line 1889 "SequencePathModule.cs"
                            int* csharp2cuda_temp_650 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_650));
                        }
                    }
#line 1892 "SequencePathModule.cs"
                    int segment_start = 0;
#line 1893 "SequencePathModule.cs"
                    while (true)
                    {
#line 1893 "SequencePathModule.cs"
                        bool csharp2cuda_temp_660 = (output)->valid;
#line 1893 "SequencePathModule.cs"
                        bool csharp2cuda_temp_661;
#line 1893 "SequencePathModule.cs"
                        if (csharp2cuda_temp_660)
                        {
#line 1893 "SequencePathModule.cs"
                            csharp2cuda_temp_661 = ((segment_start) < (count));
                        }
                        else
                        {
#line 1893 "SequencePathModule.cs"
                            csharp2cuda_temp_661 = false;
                        }
                        if (!(csharp2cuda_temp_661))
                            break;
#line 1894 "SequencePathModule.cs"
                        {
#line 1895 "SequencePathModule.cs"
                            int segment_end = csharp2cuda_i32_add(segment_start, 1);
#line 1896 "SequencePathModule.cs"
                            while (true)
                            {
#line 1896 "SequencePathModule.cs"
                                bool csharp2cuda_temp_662;
#line 1896 "SequencePathModule.cs"
                                if (((segment_end) < (count)))
                                {
#line 1896 "SequencePathModule.cs"
                                    float csharp2cuda_temp_663 = (counts)[segment_end];
#line 1896 "SequencePathModule.cs"
                                    csharp2cuda_temp_662 = ((csharp2cuda_temp_663) != (0.0f));
                                }
                                else
                                {
#line 1896 "SequencePathModule.cs"
                                    csharp2cuda_temp_662 = false;
                                }
                                if (!(csharp2cuda_temp_662))
                                    break;
#line 1897 "SequencePathModule.cs"
#line 1897 "SequencePathModule.cs"
                                int* csharp2cuda_temp_664 = &(segment_end);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_664));
                            }
#line 1898 "SequencePathModule.cs"
                            int low_position = segment_start;
#line 1899 "SequencePathModule.cs"
                            float low_sum = 0.0f;
#line 1900 "SequencePathModule.cs"
                            int low_missing = 0;
#line 1901 "SequencePathModule.cs"
                            int high_position = segment_start;
#line 1902 "SequencePathModule.cs"
                            float high_sum = 0.0f;
#line 1903 "SequencePathModule.cs"
                            int high_missing = 0;
#line 1904 "SequencePathModule.cs"
                            {
#line 1904 "SequencePathModule.cs"
                                int row = segment_start;
                                while (true)
                                {
                                    if (!(((row) < (segment_end))))
                                        break;
#line 1905 "SequencePathModule.cs"
                                    {
#line 1906 "SequencePathModule.cs"
                                        float low = __fadd_rn(((float)(row)), start);
#line 1907 "SequencePathModule.cs"
                                        float high = __fadd_rn(((float)(row)), end);
#line 1908 "SequencePathModule.cs"
                                        bool row_valid = false;
#line 1909 "SequencePathModule.cs"
                                        float difference = 0.0f;
#line 1910 "SequencePathModule.cs"
#line 1910 "SequencePathModule.cs"
                                        bool csharp2cuda_temp_666;
#line 1910 "SequencePathModule.cs"
                                        if (((low) >= (((float)(segment_start)))))
                                        {
#line 1910 "SequencePathModule.cs"
                                            csharp2cuda_temp_666 = ((high) < (((float)(segment_end))));
                                        }
                                        else
                                        {
#line 1910 "SequencePathModule.cs"
                                            csharp2cuda_temp_666 = false;
                                        }
                                        if (csharp2cuda_temp_666)
#line 1911 "SequencePathModule.cs"
                                        {
#line 1912 "SequencePathModule.cs"
                                            int low_target = csharp2cuda_f64_to_i32(low);
#line 1913 "SequencePathModule.cs"
                                            int high_target = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(high), 1);
#line 1914 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((low_position) < (low_target))))
                                                    break;
#line 1915 "SequencePathModule.cs"
                                                {
#line 1916 "SequencePathModule.cs"
#line 1916 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_667 = (available)[low_position];
                                                    if (((csharp2cuda_temp_667) != (0)))
                                                    {
#line 1917 "SequencePathModule.cs"
#line 1917 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_668 = &(low_sum);
#line 1917 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_669 = *(csharp2cuda_temp_668);
#line 1917 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_670 = (a)[low_position];
                                                        (*(csharp2cuda_temp_668) = __fadd_rn(csharp2cuda_temp_669, csharp2cuda_temp_670));
                                                    }
                                                    else
                                                    {
#line 1919 "SequencePathModule.cs"
#line 1919 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_671 = &(low_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_671));
                                                    }
#line 1920 "SequencePathModule.cs"
#line 1920 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_672 = &(low_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_672));
                                                }
                                            }
#line 1922 "SequencePathModule.cs"
                                            while (true)
                                            {
                                                if (!(((high_position) < (high_target))))
                                                    break;
#line 1923 "SequencePathModule.cs"
                                                {
#line 1924 "SequencePathModule.cs"
#line 1924 "SequencePathModule.cs"
                                                    int csharp2cuda_temp_673 = (available)[high_position];
                                                    if (((csharp2cuda_temp_673) != (0)))
                                                    {
#line 1925 "SequencePathModule.cs"
#line 1925 "SequencePathModule.cs"
                                                        float* csharp2cuda_temp_674 = &(high_sum);
#line 1925 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_675 = *(csharp2cuda_temp_674);
#line 1925 "SequencePathModule.cs"
                                                        float csharp2cuda_temp_676 = (a)[high_position];
                                                        (*(csharp2cuda_temp_674) = __fadd_rn(csharp2cuda_temp_675, csharp2cuda_temp_676));
                                                    }
                                                    else
                                                    {
#line 1927 "SequencePathModule.cs"
#line 1927 "SequencePathModule.cs"
                                                        int* csharp2cuda_temp_677 = &(high_missing);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_677));
                                                    }
#line 1928 "SequencePathModule.cs"
#line 1928 "SequencePathModule.cs"
                                                    int* csharp2cuda_temp_678 = &(high_position);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_678));
                                                }
                                            }
#line 1930 "SequencePathModule.cs"
#line 1930 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_679 = &(difference);
                                            (*(csharp2cuda_temp_679) = __fsub_rn(high_sum, low_sum));
#line 1931 "SequencePathModule.cs"
#line 1931 "SequencePathModule.cs"
                                            bool* csharp2cuda_temp_680 = &(row_valid);
#line 1931 "SequencePathModule.cs"
                                            bool csharp2cuda_temp_681;
#line 1931 "SequencePathModule.cs"
                                            if (((low_missing) == (high_missing)))
                                            {
#line 1931 "SequencePathModule.cs"
                                                csharp2cuda_temp_681 = isfinite(difference);
                                            }
                                            else
                                            {
#line 1931 "SequencePathModule.cs"
                                                csharp2cuda_temp_681 = false;
                                            }
                                            (*(csharp2cuda_temp_680) = csharp2cuda_temp_681);
                                        }
#line 1933 "SequencePathModule.cs"
                                        if (((opcode) == (44)))
                                        {
#line 1934 "SequencePathModule.cs"
#line 1934 "SequencePathModule.cs"
                                            int* csharp2cuda_temp_682 = &((flags)[row]);
#line 1934 "SequencePathModule.cs"
                                            int csharp2cuda_temp_683;
#line 1934 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1934 "SequencePathModule.cs"
                                                csharp2cuda_temp_683 = 1;
                                            }
                                            else
                                            {
#line 1934 "SequencePathModule.cs"
                                                csharp2cuda_temp_683 = 0;
                                            }
                                            (*(csharp2cuda_temp_682) = csharp2cuda_temp_683);
                                        }
                                        else
                                        {
#line 1936 "SequencePathModule.cs"
#line 1936 "SequencePathModule.cs"
                                            float* csharp2cuda_temp_684 = &((result)[row]);
#line 1936 "SequencePathModule.cs"
                                            float csharp2cuda_temp_685;
#line 1936 "SequencePathModule.cs"
                                            if (row_valid)
                                            {
#line 1936 "SequencePathModule.cs"
                                                csharp2cuda_temp_685 = difference;
                                            }
                                            else
                                            {
#line 1936 "SequencePathModule.cs"
                                                csharp2cuda_temp_685 = fill;
                                            }
                                            (*(csharp2cuda_temp_684) = csharp2cuda_temp_685);
                                        }
                                    }
#line 1904 "SequencePathModule.cs"
                                    int* csharp2cuda_temp_665 = &(row);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_665));
                                }
                            }
#line 1938 "SequencePathModule.cs"
#line 1938 "SequencePathModule.cs"
                            int* csharp2cuda_temp_686 = &(segment_start);
                            (*(csharp2cuda_temp_686) = segment_end);
                        }
                    }
                }
#line 1941 "SequencePathModule.cs"
                break;
            }
#line 1944 "SequencePathModule.cs"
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
#line 1954 "SequencePathModule.cs"
            mathblocks_sequence_masked(opcode, inputs, input_count, output);
#line 1955 "SequencePathModule.cs"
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