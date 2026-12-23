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

#line 278 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 173 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 636 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 181 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 325 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 423 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 160 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count);

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count);

#line 59 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 241 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 305 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 592 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 607 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 191 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 127 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 268 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result);

#line 250 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index);

#line 111 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale);

#line 137 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale);

#line 66 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale);

#line 533 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 216 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 346 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 226 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 97 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample);

#line 83 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample);

#line 562 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 278 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 284 "StatisticsModule.cs"
{
#line 285 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 286 "StatisticsModule.cs"
    {
#line 286 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 287 "StatisticsModule.cs"
            {
#line 288 "StatisticsModule.cs"
#line 288 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 289 "StatisticsModule.cs"
                {
#line 289 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 290 "StatisticsModule.cs"
                        {
#line 291 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 291 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 291 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 292 "StatisticsModule.cs"
#line 292 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 293 "StatisticsModule.cs"
#line 293 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 293 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 294 "StatisticsModule.cs"
#line 294 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 294 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 289 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 296 "StatisticsModule.cs"
#line 296 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 296 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 286 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 298 "StatisticsModule.cs"
#line 298 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 298 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 299 "StatisticsModule.cs"
    {
#line 299 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 300 "StatisticsModule.cs"
            {
#line 300 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 301 "StatisticsModule.cs"
#line 301 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 301 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 302 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 302 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 300 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 299 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 173 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 175 "StatisticsModule.cs"
{
#line 176 "StatisticsModule.cs"
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 177 "StatisticsModule.cs"
    return __fdiv_rn(covariance, denominator);
}

#line 636 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 642 "StatisticsModule.cs"
{
#line 643 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 644 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 644 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 644 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 644 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 644 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 645 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 645 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 645 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 645 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 645 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 646 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 647 "StatisticsModule.cs"
    {
#line 648 "StatisticsModule.cs"
#line 648 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 649 "StatisticsModule.cs"
#line 649 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 650 "StatisticsModule.cs"
#line 650 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 651 "StatisticsModule.cs"
#line 651 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 652 "StatisticsModule.cs"
#line 652 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 652 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 652 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 652 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 652 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 653 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 654 "StatisticsModule.cs"
#line 654 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 654 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 654 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 654 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 654 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 654 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 656 "StatisticsModule.cs"
    __syncthreads();
#line 657 "StatisticsModule.cs"
#line 657 "StatisticsModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 658 "StatisticsModule.cs"
        return;
    }
#line 660 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 660 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 660 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 660 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 660 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 660 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 661 "StatisticsModule.cs"
    float* csharp2cuda_temp_14;
#line 661 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 661 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 661 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 661 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 661 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 662 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 662 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 663 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 663 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 667 "StatisticsModule.cs"
#line 667 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 667 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 667 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
    }
    else
    {
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
    }
#line 667 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 667 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
    {
#line 667 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 667 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
    }
    else
    {
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
    }
#line 667 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 667 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
    {
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 667 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
    }
    if (csharp2cuda_temp_23)
#line 668 "StatisticsModule.cs"
    {
#line 669 "StatisticsModule.cs"
        {
#line 669 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 669 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_26))))
                    break;
#line 670 "StatisticsModule.cs"
                {
#line 671 "StatisticsModule.cs"
#line 671 "StatisticsModule.cs"
                    float* csharp2cuda_temp_27 = &((scratch)[index]);
#line 671 "StatisticsModule.cs"
                    int csharp2cuda_temp_28 = (first)->count;
#line 671 "StatisticsModule.cs"
                    float csharp2cuda_temp_29 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_28, index);
                    (*(csharp2cuda_temp_27) = csharp2cuda_temp_29);
#line 672 "StatisticsModule.cs"
#line 672 "StatisticsModule.cs"
                    int csharp2cuda_temp_30 = (first)->count;
#line 672 "StatisticsModule.cs"
                    float* csharp2cuda_temp_31 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_30, index)]);
#line 672 "StatisticsModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
#line 672 "StatisticsModule.cs"
                    float csharp2cuda_temp_33 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_32, index);
                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_33);
                }
#line 669 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(index);
#line 669 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
            }
        }
#line 674 "StatisticsModule.cs"
        __syncthreads();
    }
#line 682 "StatisticsModule.cs"
    bool csharp2cuda_temp_34;
#line 682 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 682 "StatisticsModule.cs"
        int csharp2cuda_temp_35 = (first)->count;
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_34 = ((csharp2cuda_temp_35) > (0));
    }
    else
    {
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_34 = false;
    }
#line 682 "StatisticsModule.cs"
    bool csharp2cuda_temp_36;
#line 682 "StatisticsModule.cs"
    if (csharp2cuda_temp_34)
    {
#line 682 "StatisticsModule.cs"
        int csharp2cuda_temp_37 = (first)->count;
#line 682 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (second)->count;
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_36 = ((csharp2cuda_temp_37) == (csharp2cuda_temp_38));
    }
    else
    {
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_36 = false;
    }
#line 682 "StatisticsModule.cs"
    bool csharp2cuda_temp_39;
#line 682 "StatisticsModule.cs"
    if (csharp2cuda_temp_36)
    {
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_39 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 682 "StatisticsModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 682 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_39;
#line 683 "StatisticsModule.cs"
    if (distance_parallel)
#line 684 "StatisticsModule.cs"
    {
#line 685 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 686 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 687 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 688 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 689 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 690 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 691 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 693 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
#line 694 "StatisticsModule.cs"
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
#line 695 "StatisticsModule.cs"
        {
#line 695 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 696 "StatisticsModule.cs"
                {
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
                    float* csharp2cuda_temp_42 = &((row_means)[row]);
                    (*(csharp2cuda_temp_42) = 0.0f);
#line 698 "StatisticsModule.cs"
                    {
#line 698 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 699 "StatisticsModule.cs"
                            {
#line 700 "StatisticsModule.cs"
                                float csharp2cuda_temp_44 = (a)[row];
#line 700 "StatisticsModule.cs"
                                float csharp2cuda_temp_45 = (a)[column];
#line 700 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_44, left_scale), __fmul_rn(csharp2cuda_temp_45, left_scale)));
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
                                float* csharp2cuda_temp_46 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_46) = distance);
#line 702 "StatisticsModule.cs"
#line 702 "StatisticsModule.cs"
                                float* csharp2cuda_temp_47 = &((row_means)[row]);
#line 702 "StatisticsModule.cs"
                                float csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
                                (*(csharp2cuda_temp_47) = __fadd_rn(csharp2cuda_temp_48, distance));
#line 703 "StatisticsModule.cs"
#line 703 "StatisticsModule.cs"
                                float* csharp2cuda_temp_49 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 703 "StatisticsModule.cs"
                                float csharp2cuda_temp_50 = (b)[row];
#line 703 "StatisticsModule.cs"
                                float csharp2cuda_temp_51 = (b)[column];
                                (*(csharp2cuda_temp_49) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_50, right_scale), __fmul_rn(csharp2cuda_temp_51, right_scale))));
                            }
#line 698 "StatisticsModule.cs"
                            int* csharp2cuda_temp_43 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_43));
                        }
                    }
#line 705 "StatisticsModule.cs"
#line 705 "StatisticsModule.cs"
                    float* csharp2cuda_temp_52 = &((row_means)[row]);
#line 705 "StatisticsModule.cs"
                    float csharp2cuda_temp_53 = *(csharp2cuda_temp_52);
                    (*(csharp2cuda_temp_52) = __fdiv_rn(csharp2cuda_temp_53, ((float)(distance_count))));
                }
#line 695 "StatisticsModule.cs"
                int* csharp2cuda_temp_40 = &(row);
#line 695 "StatisticsModule.cs"
                int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
            }
        }
#line 707 "StatisticsModule.cs"
        __syncthreads();
#line 708 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 709 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 710 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 711 "StatisticsModule.cs"
        {
#line 712 "StatisticsModule.cs"
            {
#line 712 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 713 "StatisticsModule.cs"
#line 713 "StatisticsModule.cs"
                    float* csharp2cuda_temp_55 = &(left_total);
#line 713 "StatisticsModule.cs"
                    float csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
#line 713 "StatisticsModule.cs"
                    float csharp2cuda_temp_57 = (left_distances)[index];
                    (*(csharp2cuda_temp_55) = __fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57));
#line 712 "StatisticsModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
                }
            }
#line 714 "StatisticsModule.cs"
#line 714 "StatisticsModule.cs"
            float* csharp2cuda_temp_58 = &(left_total);
#line 714 "StatisticsModule.cs"
            float csharp2cuda_temp_59 = *(csharp2cuda_temp_58);
            (*(csharp2cuda_temp_58) = __fdiv_rn(csharp2cuda_temp_59, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 715 "StatisticsModule.cs"
#line 715 "StatisticsModule.cs"
            float* csharp2cuda_temp_60 = &((output)->scalar_value);
            (*(csharp2cuda_temp_60) = left_total);
        }
#line 717 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 718 "StatisticsModule.cs"
        {
#line 719 "StatisticsModule.cs"
            {
#line 719 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 720 "StatisticsModule.cs"
#line 720 "StatisticsModule.cs"
                    float* csharp2cuda_temp_62 = &(right_total);
#line 720 "StatisticsModule.cs"
                    float csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
#line 720 "StatisticsModule.cs"
                    float csharp2cuda_temp_64 = (right_distances)[index];
                    (*(csharp2cuda_temp_62) = __fadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
#line 719 "StatisticsModule.cs"
                    int* csharp2cuda_temp_61 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
                }
            }
#line 721 "StatisticsModule.cs"
#line 721 "StatisticsModule.cs"
            float* csharp2cuda_temp_65 = &(right_total);
#line 721 "StatisticsModule.cs"
            float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
            (*(csharp2cuda_temp_65) = __fdiv_rn(csharp2cuda_temp_66, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 723 "StatisticsModule.cs"
        __syncthreads();
#line 724 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 725 "StatisticsModule.cs"
        {
#line 725 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 726 "StatisticsModule.cs"
                {
#line 726 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 727 "StatisticsModule.cs"
#line 727 "StatisticsModule.cs"
                        float* csharp2cuda_temp_70 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 727 "StatisticsModule.cs"
                        float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 728 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = (row_means)[row];
#line 728 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[column];
                        (*(csharp2cuda_temp_70) = __fsub_rn(csharp2cuda_temp_71, __fsub_rn(__fadd_rn(csharp2cuda_temp_72, csharp2cuda_temp_73), left_mean)));
#line 726 "StatisticsModule.cs"
                        int* csharp2cuda_temp_69 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_69));
                    }
                }
#line 725 "StatisticsModule.cs"
                int* csharp2cuda_temp_67 = &(row);
#line 725 "StatisticsModule.cs"
                int csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
                (*(csharp2cuda_temp_67) = csharp2cuda_i32_add(csharp2cuda_temp_68, blockDim.x));
            }
        }
#line 729 "StatisticsModule.cs"
        __syncthreads();
#line 730 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 731 "StatisticsModule.cs"
#line 731 "StatisticsModule.cs"
            float* csharp2cuda_temp_74 = &((output)->scalar_value);
            (*(csharp2cuda_temp_74) = right_total);
        }
#line 732 "StatisticsModule.cs"
        {
#line 732 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 733 "StatisticsModule.cs"
                {
#line 734 "StatisticsModule.cs"
#line 734 "StatisticsModule.cs"
                    float* csharp2cuda_temp_77 = &((row_means)[row]);
                    (*(csharp2cuda_temp_77) = 0.0f);
#line 735 "StatisticsModule.cs"
                    {
#line 735 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 736 "StatisticsModule.cs"
#line 736 "StatisticsModule.cs"
                            float* csharp2cuda_temp_79 = &((row_means)[row]);
#line 736 "StatisticsModule.cs"
                            float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 736 "StatisticsModule.cs"
                            float csharp2cuda_temp_81 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, csharp2cuda_temp_81));
#line 735 "StatisticsModule.cs"
                            int* csharp2cuda_temp_78 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                        }
                    }
#line 737 "StatisticsModule.cs"
#line 737 "StatisticsModule.cs"
                    float* csharp2cuda_temp_82 = &((row_means)[row]);
#line 737 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = __fdiv_rn(csharp2cuda_temp_83, ((float)(distance_count))));
                }
#line 732 "StatisticsModule.cs"
                int* csharp2cuda_temp_75 = &(row);
#line 732 "StatisticsModule.cs"
                int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
                (*(csharp2cuda_temp_75) = csharp2cuda_i32_add(csharp2cuda_temp_76, blockDim.x));
            }
        }
#line 739 "StatisticsModule.cs"
        __syncthreads();
#line 740 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 741 "StatisticsModule.cs"
        {
#line 741 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 742 "StatisticsModule.cs"
                {
#line 742 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 743 "StatisticsModule.cs"
#line 743 "StatisticsModule.cs"
                        float* csharp2cuda_temp_87 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 743 "StatisticsModule.cs"
                        float csharp2cuda_temp_88 = *(csharp2cuda_temp_87);
#line 744 "StatisticsModule.cs"
                        float csharp2cuda_temp_89 = (row_means)[row];
#line 744 "StatisticsModule.cs"
                        float csharp2cuda_temp_90 = (row_means)[column];
                        (*(csharp2cuda_temp_87) = __fsub_rn(csharp2cuda_temp_88, __fsub_rn(__fadd_rn(csharp2cuda_temp_89, csharp2cuda_temp_90), right_mean)));
#line 742 "StatisticsModule.cs"
                        int* csharp2cuda_temp_86 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_86));
                    }
                }
#line 741 "StatisticsModule.cs"
                int* csharp2cuda_temp_84 = &(row);
#line 741 "StatisticsModule.cs"
                int csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                (*(csharp2cuda_temp_84) = csharp2cuda_i32_add(csharp2cuda_temp_85, blockDim.x));
            }
        }
#line 745 "StatisticsModule.cs"
        __syncthreads();
#line 746 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 747 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 748 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 749 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 750 "StatisticsModule.cs"
            {
#line 750 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 751 "StatisticsModule.cs"
#line 751 "StatisticsModule.cs"
                    float* csharp2cuda_temp_92 = &(covariance_moment);
#line 751 "StatisticsModule.cs"
                    float csharp2cuda_temp_93 = *(csharp2cuda_temp_92);
#line 751 "StatisticsModule.cs"
                    float csharp2cuda_temp_94 = (left_distances)[index];
#line 751 "StatisticsModule.cs"
                    float csharp2cuda_temp_95 = (right_distances)[index];
                    (*(csharp2cuda_temp_92) = __fadd_rn(csharp2cuda_temp_93, __fmul_rn(csharp2cuda_temp_94, csharp2cuda_temp_95)));
#line 750 "StatisticsModule.cs"
                    int* csharp2cuda_temp_91 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                }
            }
        }
#line 752 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 753 "StatisticsModule.cs"
            {
#line 753 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 754 "StatisticsModule.cs"
#line 754 "StatisticsModule.cs"
                    float* csharp2cuda_temp_97 = &(left_moment);
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_99 = (left_distances)[index];
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_100 = (left_distances)[index];
                    (*(csharp2cuda_temp_97) = __fadd_rn(csharp2cuda_temp_98, __fmul_rn(csharp2cuda_temp_99, csharp2cuda_temp_100)));
#line 753 "StatisticsModule.cs"
                    int* csharp2cuda_temp_96 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_96));
                }
            }
        }
#line 755 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 756 "StatisticsModule.cs"
            {
#line 756 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 757 "StatisticsModule.cs"
#line 757 "StatisticsModule.cs"
                    float* csharp2cuda_temp_102 = &(right_moment);
#line 757 "StatisticsModule.cs"
                    float csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
#line 757 "StatisticsModule.cs"
                    float csharp2cuda_temp_104 = (right_distances)[index];
#line 757 "StatisticsModule.cs"
                    float csharp2cuda_temp_105 = (right_distances)[index];
                    (*(csharp2cuda_temp_102) = __fadd_rn(csharp2cuda_temp_103, __fmul_rn(csharp2cuda_temp_104, csharp2cuda_temp_105)));
#line 756 "StatisticsModule.cs"
                    int* csharp2cuda_temp_101 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_101));
                }
            }
        }
#line 758 "StatisticsModule.cs"
        __syncthreads();
#line 759 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 760 "StatisticsModule.cs"
#line 760 "StatisticsModule.cs"
            float* csharp2cuda_temp_106 = &((scratch)[0]);
            (*(csharp2cuda_temp_106) = covariance_moment);
        }
#line 761 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 762 "StatisticsModule.cs"
#line 762 "StatisticsModule.cs"
            float* csharp2cuda_temp_107 = &((scratch)[1]);
            (*(csharp2cuda_temp_107) = left_moment);
        }
#line 763 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 764 "StatisticsModule.cs"
#line 764 "StatisticsModule.cs"
            float* csharp2cuda_temp_108 = &((scratch)[2]);
            (*(csharp2cuda_temp_108) = right_moment);
        }
#line 765 "StatisticsModule.cs"
        __syncthreads();
    }
#line 768 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 769 "StatisticsModule.cs"
    {
#line 770 "StatisticsModule.cs"
        switch (opcode)
        {
#line 772 "StatisticsModule.cs"
            case 0:
#line 773 "StatisticsModule.cs"
                {
#line 774 "StatisticsModule.cs"
                    int lag = 0;
#line 775 "StatisticsModule.cs"
#line 775 "StatisticsModule.cs"
                    float csharp2cuda_temp_109 = (second)->scalar_value;
#line 775 "StatisticsModule.cs"
                    int* csharp2cuda_temp_110 = &(lag);
#line 775 "StatisticsModule.cs"
                    bool csharp2cuda_temp_111 = mathblocks_sequence_positive_integer(csharp2cuda_temp_109, csharp2cuda_temp_110);
#line 775 "StatisticsModule.cs"
                    bool csharp2cuda_temp_112;
#line 775 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_111))))
                    {
#line 775 "StatisticsModule.cs"
                        int csharp2cuda_temp_113 = (first)->count;
#line 775 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = ((lag) >= (csharp2cuda_temp_113));
                    }
                    else
                    {
#line 775 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = true;
                    }
                    if (csharp2cuda_temp_112)
#line 776 "StatisticsModule.cs"
                    {
#line 777 "StatisticsModule.cs"
#line 777 "StatisticsModule.cs"
                        int* csharp2cuda_temp_114 = &((output)->valid);
                        (*(csharp2cuda_temp_114) = 0);
#line 778 "StatisticsModule.cs"
                        break;
                    }
#line 780 "StatisticsModule.cs"
                    int csharp2cuda_temp_115 = (first)->count;
#line 780 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_115, lag);
#line 781 "StatisticsModule.cs"
#line 781 "StatisticsModule.cs"
                    float* csharp2cuda_temp_116 = &((output)->scalar_value);
#line 781 "StatisticsModule.cs"
                    float csharp2cuda_temp_117 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_116) = csharp2cuda_temp_117);
#line 782 "StatisticsModule.cs"
                    break;
                }
#line 784 "StatisticsModule.cs"
            case 1:
            case 18:
#line 786 "StatisticsModule.cs"
#line 788 "StatisticsModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
#line 789 "StatisticsModule.cs"
                float csharp2cuda_temp_119 = (second)->scalar_value;
#line 791 "StatisticsModule.cs"
                float* csharp2cuda_temp_120 = &((output)->scalar_value);
#line 786 "StatisticsModule.cs"
                bool csharp2cuda_temp_121 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_118, csharp2cuda_temp_119, ((opcode) == (1)), csharp2cuda_temp_120);
                if ((!(csharp2cuda_temp_121)))
                {
#line 792 "StatisticsModule.cs"
#line 792 "StatisticsModule.cs"
                    int* csharp2cuda_temp_122 = &((output)->valid);
                    (*(csharp2cuda_temp_122) = 0);
                }
#line 793 "StatisticsModule.cs"
                break;
#line 794 "StatisticsModule.cs"
            case 2:
#line 795 "StatisticsModule.cs"
                {
#line 796 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 797 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 799 "StatisticsModule.cs"
#line 799 "StatisticsModule.cs"
                    bool csharp2cuda_temp_123;
#line 799 "StatisticsModule.cs"
                    if (((columns) > (0)))
                    {
#line 799 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = ((rows) <= (0));
                    }
                    else
                    {
#line 799 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = false;
                    }
                    if (csharp2cuda_temp_123)
#line 800 "StatisticsModule.cs"
                    {
#line 801 "StatisticsModule.cs"
#line 801 "StatisticsModule.cs"
                        int* csharp2cuda_temp_124 = &((output)->valid);
                        (*(csharp2cuda_temp_124) = 0);
#line 802 "StatisticsModule.cs"
                        break;
                    }
#line 804 "StatisticsModule.cs"
#line 804 "StatisticsModule.cs"
                    bool csharp2cuda_temp_125 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_125)))
                    {
#line 805 "StatisticsModule.cs"
                        break;
                    }
#line 806 "StatisticsModule.cs"
#line 806 "StatisticsModule.cs"
                    bool csharp2cuda_temp_126;
#line 806 "StatisticsModule.cs"
                    if (((columns) > (0)))
                    {
#line 806 "StatisticsModule.cs"
                        csharp2cuda_temp_126 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 806 "StatisticsModule.cs"
                        csharp2cuda_temp_126 = false;
                    }
                    if (csharp2cuda_temp_126)
#line 807 "StatisticsModule.cs"
                    {
#line 808 "StatisticsModule.cs"
#line 808 "StatisticsModule.cs"
                        int* csharp2cuda_temp_127 = &((output)->valid);
                        (*(csharp2cuda_temp_127) = 0);
#line 809 "StatisticsModule.cs"
                        break;
                    }
#line 811 "StatisticsModule.cs"
                    {
#line 811 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 812 "StatisticsModule.cs"
                            {
#line 813 "StatisticsModule.cs"
#line 813 "StatisticsModule.cs"
                                float* csharp2cuda_temp_129 = &((scratch)[column]);
                                (*(csharp2cuda_temp_129) = 0.0f);
#line 814 "StatisticsModule.cs"
                                {
#line 814 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 815 "StatisticsModule.cs"
#line 815 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_131 = &((scratch)[column]);
#line 815 "StatisticsModule.cs"
                                        float csharp2cuda_temp_132 = *(csharp2cuda_temp_131);
#line 815 "StatisticsModule.cs"
                                        float csharp2cuda_temp_133 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 815 "StatisticsModule.cs"
                                        float csharp2cuda_temp_134 = __fdiv_rn(csharp2cuda_temp_133, ((float)(rows)));
                                        (*(csharp2cuda_temp_131) = __fadd_rn(csharp2cuda_temp_132, csharp2cuda_temp_134));
#line 814 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_130 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_130));
                                    }
                                }
                            }
#line 811 "StatisticsModule.cs"
                            int* csharp2cuda_temp_128 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_128));
                        }
                    }
#line 817 "StatisticsModule.cs"
                    {
#line 817 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 818 "StatisticsModule.cs"
                            {
#line 819 "StatisticsModule.cs"
                                {
#line 819 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 820 "StatisticsModule.cs"
                                        {
#line 821 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 822 "StatisticsModule.cs"
                                            {
#line 822 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 823 "StatisticsModule.cs"
                                                    {
#line 824 "StatisticsModule.cs"
#line 824 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_138 = &(sum);
#line 824 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
#line 824 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_140 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 824 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_141 = (scratch)[left];
#line 825 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_142 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 825 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_143 = (scratch)[right];
                                                        (*(csharp2cuda_temp_138) = __fadd_rn(csharp2cuda_temp_139, __fmul_rn(__fsub_rn(csharp2cuda_temp_140, csharp2cuda_temp_141), __fsub_rn(csharp2cuda_temp_142, csharp2cuda_temp_143))));
                                                    }
#line 822 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_137 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_137));
                                                }
                                            }
#line 827 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 828 "StatisticsModule.cs"
#line 828 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_144 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_144) = covariance);
#line 829 "StatisticsModule.cs"
#line 829 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_145 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_145) = covariance);
#line 830 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 830 "StatisticsModule.cs"
#line 830 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_146 = &((output)->valid);
                                                (*(csharp2cuda_temp_146) = 0);
                                            }
                                        }
#line 819 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_136 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                    }
                                }
                            }
#line 817 "StatisticsModule.cs"
                            int* csharp2cuda_temp_135 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
                        }
                    }
#line 833 "StatisticsModule.cs"
                    break;
                }
#line 835 "StatisticsModule.cs"
            case 3:
#line 836 "StatisticsModule.cs"
                {
#line 837 "StatisticsModule.cs"
                    int count = (first)->count;
#line 838 "StatisticsModule.cs"
#line 838 "StatisticsModule.cs"
                    bool csharp2cuda_temp_147;
#line 838 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 838 "StatisticsModule.cs"
                        int csharp2cuda_temp_148 = (second)->count;
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = ((count) != (csharp2cuda_temp_148));
                    }
                    else
                    {
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = true;
                    }
#line 838 "StatisticsModule.cs"
                    bool csharp2cuda_temp_149;
#line 838 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_147))
                    {
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_149 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_149 = true;
                    }
                    if (csharp2cuda_temp_149)
#line 839 "StatisticsModule.cs"
                    {
#line 840 "StatisticsModule.cs"
#line 840 "StatisticsModule.cs"
                        int* csharp2cuda_temp_150 = &((output)->valid);
                        (*(csharp2cuda_temp_150) = 0);
#line 841 "StatisticsModule.cs"
                        break;
                    }
#line 843 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 844 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 845 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 846 "StatisticsModule.cs"
#line 846 "StatisticsModule.cs"
                    float* csharp2cuda_temp_151 = &(covariance_square);
#line 846 "StatisticsModule.cs"
                    float csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                    (*(csharp2cuda_temp_151) = __fdiv_rn(csharp2cuda_temp_152, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 847 "StatisticsModule.cs"
#line 847 "StatisticsModule.cs"
                    float* csharp2cuda_temp_153 = &(left_variance_square);
#line 847 "StatisticsModule.cs"
                    float csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
                    (*(csharp2cuda_temp_153) = __fdiv_rn(csharp2cuda_temp_154, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 848 "StatisticsModule.cs"
#line 848 "StatisticsModule.cs"
                    float* csharp2cuda_temp_155 = &(right_variance_square);
#line 848 "StatisticsModule.cs"
                    float csharp2cuda_temp_156 = *(csharp2cuda_temp_155);
                    (*(csharp2cuda_temp_155) = __fdiv_rn(csharp2cuda_temp_156, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 849 "StatisticsModule.cs"
#line 849 "StatisticsModule.cs"
                    float* csharp2cuda_temp_157 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_157) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 851 "StatisticsModule.cs"
                    break;
                }
#line 853 "StatisticsModule.cs"
            case 4:
#line 854 "StatisticsModule.cs"
                {
#line 855 "StatisticsModule.cs"
                    {
#line 855 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 855 "StatisticsModule.cs"
                            int csharp2cuda_temp_159 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_159))))
                                break;
#line 856 "StatisticsModule.cs"
                            {
#line 857 "StatisticsModule.cs"
#line 857 "StatisticsModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 857 "StatisticsModule.cs"
                                float csharp2cuda_temp_161 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_160) <= (csharp2cuda_temp_161)))
#line 858 "StatisticsModule.cs"
                                {
#line 859 "StatisticsModule.cs"
#line 859 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_162 = &((output)->valid);
                                    (*(csharp2cuda_temp_162) = 0);
#line 860 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 855 "StatisticsModule.cs"
                            int* csharp2cuda_temp_158 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                        }
                    }
#line 863 "StatisticsModule.cs"
#line 863 "StatisticsModule.cs"
                    bool csharp2cuda_temp_163 = (output)->valid;
                    if ((!(csharp2cuda_temp_163)))
                    {
#line 864 "StatisticsModule.cs"
                        break;
                    }
#line 865 "StatisticsModule.cs"
#line 865 "StatisticsModule.cs"
                    int csharp2cuda_temp_164 = (second)->count;
#line 865 "StatisticsModule.cs"
                    bool csharp2cuda_temp_165 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_164, 1));
                    if ((!(csharp2cuda_temp_165)))
                    {
#line 866 "StatisticsModule.cs"
                        break;
                    }
#line 867 "StatisticsModule.cs"
                    {
#line 867 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 867 "StatisticsModule.cs"
                            bool csharp2cuda_temp_167 = (output)->valid;
#line 867 "StatisticsModule.cs"
                            bool csharp2cuda_temp_168;
#line 867 "StatisticsModule.cs"
                            if (csharp2cuda_temp_167)
                            {
#line 867 "StatisticsModule.cs"
                                int csharp2cuda_temp_169 = (output)->count;
#line 867 "StatisticsModule.cs"
                                csharp2cuda_temp_168 = ((index) < (csharp2cuda_temp_169));
                            }
                            else
                            {
#line 867 "StatisticsModule.cs"
                                csharp2cuda_temp_168 = false;
                            }
                            if (!(csharp2cuda_temp_168))
                                break;
#line 868 "StatisticsModule.cs"
#line 868 "StatisticsModule.cs"
                            float* csharp2cuda_temp_170 = &((result)[index]);
                            (*(csharp2cuda_temp_170) = 0.0f);
#line 867 "StatisticsModule.cs"
                            int* csharp2cuda_temp_166 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_166));
                        }
                    }
#line 869 "StatisticsModule.cs"
                    {
#line 869 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 869 "StatisticsModule.cs"
                            bool csharp2cuda_temp_172 = (output)->valid;
#line 869 "StatisticsModule.cs"
                            bool csharp2cuda_temp_173;
#line 869 "StatisticsModule.cs"
                            if (csharp2cuda_temp_172)
                            {
#line 869 "StatisticsModule.cs"
                                int csharp2cuda_temp_174 = (first)->count;
#line 869 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = ((value_index) < (csharp2cuda_temp_174));
                            }
                            else
                            {
#line 869 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = false;
                            }
                            if (!(csharp2cuda_temp_173))
                                break;
#line 870 "StatisticsModule.cs"
                            {
#line 871 "StatisticsModule.cs"
                                int lower = 0;
#line 872 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 873 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 874 "StatisticsModule.cs"
                                    {
#line 875 "StatisticsModule.cs"
                                        int csharp2cuda_temp_175 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 875 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_175);
#line 876 "StatisticsModule.cs"
#line 876 "StatisticsModule.cs"
                                        float csharp2cuda_temp_176 = (a)[value_index];
#line 876 "StatisticsModule.cs"
                                        float csharp2cuda_temp_177 = (b)[middle];
                                        if (((csharp2cuda_temp_176) <= (csharp2cuda_temp_177)))
                                        {
#line 877 "StatisticsModule.cs"
#line 877 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_178 = &(upper);
                                            (*(csharp2cuda_temp_178) = middle);
                                        }
                                        else
                                        {
#line 879 "StatisticsModule.cs"
#line 879 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_179 = &(lower);
                                            (*(csharp2cuda_temp_179) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 881 "StatisticsModule.cs"
#line 881 "StatisticsModule.cs"
                                float* csharp2cuda_temp_180 = &((result)[lower]);
#line 881 "StatisticsModule.cs"
                                float csharp2cuda_temp_181 = *(csharp2cuda_temp_180);
                                (*(csharp2cuda_temp_180) = __fadd_rn(csharp2cuda_temp_181, 1.0f));
                            }
#line 869 "StatisticsModule.cs"
                            int* csharp2cuda_temp_171 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_171));
                        }
                    }
#line 883 "StatisticsModule.cs"
                    break;
                }
#line 885 "StatisticsModule.cs"
            case 5:
#line 886 "StatisticsModule.cs"
                {
#line 887 "StatisticsModule.cs"
#line 887 "StatisticsModule.cs"
                    int csharp2cuda_temp_182 = (first)->count;
#line 887 "StatisticsModule.cs"
                    bool csharp2cuda_temp_183;
#line 887 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_182) <= (0))))
                    {
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = true;
                    }
                    if (csharp2cuda_temp_183)
#line 888 "StatisticsModule.cs"
                    {
#line 889 "StatisticsModule.cs"
#line 889 "StatisticsModule.cs"
                        int* csharp2cuda_temp_184 = &((output)->valid);
                        (*(csharp2cuda_temp_184) = 0);
#line 890 "StatisticsModule.cs"
                        break;
                    }
#line 892 "StatisticsModule.cs"
#line 892 "StatisticsModule.cs"
                    int csharp2cuda_temp_185 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_185, scratch, false);
#line 893 "StatisticsModule.cs"
#line 893 "StatisticsModule.cs"
                    float* csharp2cuda_temp_186 = &((output)->scalar_value);
#line 894 "StatisticsModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 894 "StatisticsModule.cs"
                    float csharp2cuda_temp_188 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_187, 0.75f);
#line 895 "StatisticsModule.cs"
                    int csharp2cuda_temp_189 = (first)->count;
#line 895 "StatisticsModule.cs"
                    float csharp2cuda_temp_190 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_189, 0.25f);
                    (*(csharp2cuda_temp_186) = __fsub_rn(csharp2cuda_temp_188, csharp2cuda_temp_190));
#line 896 "StatisticsModule.cs"
                    break;
                }
#line 898 "StatisticsModule.cs"
            case 6:
#line 899 "StatisticsModule.cs"
                {
#line 900 "StatisticsModule.cs"
#line 900 "StatisticsModule.cs"
                    int csharp2cuda_temp_191 = (first)->count;
#line 900 "StatisticsModule.cs"
                    int csharp2cuda_temp_192 = (second)->count;
#line 900 "StatisticsModule.cs"
                    bool csharp2cuda_temp_193;
#line 900 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_191) != (csharp2cuda_temp_192))))
                    {
#line 900 "StatisticsModule.cs"
                        int csharp2cuda_temp_194 = (first)->count;
#line 900 "StatisticsModule.cs"
                        bool csharp2cuda_temp_195;
#line 900 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_194) > (24)))
                        {
#line 900 "StatisticsModule.cs"
                            csharp2cuda_temp_195 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 900 "StatisticsModule.cs"
                            csharp2cuda_temp_195 = false;
                        }
#line 900 "StatisticsModule.cs"
                        csharp2cuda_temp_193 = csharp2cuda_temp_195;
                    }
                    else
                    {
#line 900 "StatisticsModule.cs"
                        csharp2cuda_temp_193 = true;
                    }
                    if (csharp2cuda_temp_193)
#line 901 "StatisticsModule.cs"
                    {
#line 902 "StatisticsModule.cs"
#line 902 "StatisticsModule.cs"
                        int* csharp2cuda_temp_196 = &((output)->valid);
                        (*(csharp2cuda_temp_196) = 0);
#line 903 "StatisticsModule.cs"
                        break;
                    }
#line 905 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 906 "StatisticsModule.cs"
                    {
#line 906 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 906 "StatisticsModule.cs"
                            int csharp2cuda_temp_198 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_198))))
                                break;
#line 907 "StatisticsModule.cs"
#line 907 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_199 = &(finite_operands);
#line 907 "StatisticsModule.cs"
                            bool csharp2cuda_temp_200;
#line 907 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 907 "StatisticsModule.cs"
                                float csharp2cuda_temp_201 = (a)[index];
#line 907 "StatisticsModule.cs"
                                csharp2cuda_temp_200 = isfinite(csharp2cuda_temp_201);
                            }
                            else
                            {
#line 907 "StatisticsModule.cs"
                                csharp2cuda_temp_200 = false;
                            }
#line 907 "StatisticsModule.cs"
                            bool csharp2cuda_temp_202;
#line 907 "StatisticsModule.cs"
                            if (csharp2cuda_temp_200)
                            {
#line 907 "StatisticsModule.cs"
                                float csharp2cuda_temp_203 = (b)[index];
#line 907 "StatisticsModule.cs"
                                csharp2cuda_temp_202 = isfinite(csharp2cuda_temp_203);
                            }
                            else
                            {
#line 907 "StatisticsModule.cs"
                                csharp2cuda_temp_202 = false;
                            }
                            (*(csharp2cuda_temp_199) = csharp2cuda_temp_202);
#line 906 "StatisticsModule.cs"
                            int* csharp2cuda_temp_197 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_197));
                        }
                    }
#line 908 "StatisticsModule.cs"
#line 908 "StatisticsModule.cs"
                    bool csharp2cuda_temp_204;
#line 908 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 909 "StatisticsModule.cs"
                        int csharp2cuda_temp_205 = (first)->count;
#line 909 "StatisticsModule.cs"
                        float* csharp2cuda_temp_206 = &((output)->scalar_value);
#line 909 "StatisticsModule.cs"
                        bool csharp2cuda_temp_207 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_205, scratch, 1, csharp2cuda_temp_206);
#line 908 "StatisticsModule.cs"
                        csharp2cuda_temp_204 = (!(csharp2cuda_temp_207));
                    }
                    else
                    {
#line 908 "StatisticsModule.cs"
                        csharp2cuda_temp_204 = true;
                    }
                    if (csharp2cuda_temp_204)
                    {
#line 910 "StatisticsModule.cs"
#line 910 "StatisticsModule.cs"
                        int* csharp2cuda_temp_208 = &((output)->valid);
                        (*(csharp2cuda_temp_208) = 0);
                    }
#line 911 "StatisticsModule.cs"
                    break;
                }
#line 913 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 919 "StatisticsModule.cs"
                {
#line 920 "StatisticsModule.cs"
#line 920 "StatisticsModule.cs"
                    int csharp2cuda_temp_209 = (first)->count;
#line 920 "StatisticsModule.cs"
                    bool csharp2cuda_temp_210;
#line 920 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_209) <= (0))))
                    {
#line 920 "StatisticsModule.cs"
                        int csharp2cuda_temp_211 = (first)->count;
#line 920 "StatisticsModule.cs"
                        int csharp2cuda_temp_212 = (second)->count;
#line 920 "StatisticsModule.cs"
                        csharp2cuda_temp_210 = ((csharp2cuda_temp_211) != (csharp2cuda_temp_212));
                    }
                    else
                    {
#line 920 "StatisticsModule.cs"
                        csharp2cuda_temp_210 = true;
                    }
                    if (csharp2cuda_temp_210)
#line 921 "StatisticsModule.cs"
                    {
#line 922 "StatisticsModule.cs"
#line 922 "StatisticsModule.cs"
                        int* csharp2cuda_temp_213 = &((output)->valid);
                        (*(csharp2cuda_temp_213) = 0);
#line 923 "StatisticsModule.cs"
                        break;
                    }
#line 925 "StatisticsModule.cs"
#line 925 "StatisticsModule.cs"
                    bool csharp2cuda_temp_214;
#line 925 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_214 = ((opcode) == (20));
                    }
                    else
                    {
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_214 = true;
                    }
                    if (csharp2cuda_temp_214)
#line 926 "StatisticsModule.cs"
                    {
#line 927 "StatisticsModule.cs"
                        int csharp2cuda_temp_215 = (first)->count;
#line 927 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_215);
#line 928 "StatisticsModule.cs"
#line 928 "StatisticsModule.cs"
                        float* csharp2cuda_temp_216 = &((output)->scalar_value);
#line 928 "StatisticsModule.cs"
                        float csharp2cuda_temp_217;
#line 928 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 928 "StatisticsModule.cs"
                            csharp2cuda_temp_217 = covariance;
                        }
                        else
                        {
#line 930 "StatisticsModule.cs"
                            int csharp2cuda_temp_218 = (first)->count;
#line 930 "StatisticsModule.cs"
                            int csharp2cuda_temp_219 = (first)->count;
#line 928 "StatisticsModule.cs"
                            csharp2cuda_temp_217 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_218))), __fsub_rn(((float)(csharp2cuda_temp_219)), 1.0f));
                        }
                        (*(csharp2cuda_temp_216) = csharp2cuda_temp_217);
                    }
                    else
                    {
#line 932 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 933 "StatisticsModule.cs"
                        {
#line 934 "StatisticsModule.cs"
#line 934 "StatisticsModule.cs"
                            float* csharp2cuda_temp_220 = &((output)->scalar_value);
#line 934 "StatisticsModule.cs"
                            int csharp2cuda_temp_221 = (first)->count;
#line 934 "StatisticsModule.cs"
                            float csharp2cuda_temp_222 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_221);
                            (*(csharp2cuda_temp_220) = csharp2cuda_temp_222);
                        }
                        else
                        {
#line 936 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 937 "StatisticsModule.cs"
                            {
#line 938 "StatisticsModule.cs"
#line 938 "StatisticsModule.cs"
                                float* csharp2cuda_temp_223 = &((output)->scalar_value);
#line 938 "StatisticsModule.cs"
                                int csharp2cuda_temp_224 = (first)->count;
#line 938 "StatisticsModule.cs"
                                float csharp2cuda_temp_225 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_224);
                                (*(csharp2cuda_temp_223) = csharp2cuda_temp_225);
                            }
                            else
#line 941 "StatisticsModule.cs"
                            {
#line 942 "StatisticsModule.cs"
                                int csharp2cuda_temp_226 = (first)->count;
#line 942 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_226);
#line 943 "StatisticsModule.cs"
#line 943 "StatisticsModule.cs"
                                float* csharp2cuda_temp_227 = &((output)->scalar_value);
#line 943 "StatisticsModule.cs"
                                float csharp2cuda_temp_228;
#line 943 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 943 "StatisticsModule.cs"
                                    csharp2cuda_temp_228 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 943 "StatisticsModule.cs"
                                    csharp2cuda_temp_228 = correlation;
                                }
                                (*(csharp2cuda_temp_227) = csharp2cuda_temp_228);
                            }
                        }
                    }
#line 945 "StatisticsModule.cs"
                    break;
                }
#line 947 "StatisticsModule.cs"
            case 10:
#line 948 "StatisticsModule.cs"
                {
#line 949 "StatisticsModule.cs"
#line 949 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
#line 949 "StatisticsModule.cs"
                    bool csharp2cuda_temp_230;
#line 949 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_229) <= (0))))
                    {
#line 949 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 949 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = true;
                    }
                    if (csharp2cuda_temp_230)
#line 950 "StatisticsModule.cs"
                    {
#line 951 "StatisticsModule.cs"
#line 951 "StatisticsModule.cs"
                        int* csharp2cuda_temp_231 = &((output)->valid);
                        (*(csharp2cuda_temp_231) = 0);
#line 952 "StatisticsModule.cs"
                        break;
                    }
#line 954 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 955 "StatisticsModule.cs"
                    int csharp2cuda_temp_232 = (first)->count;
#line 955 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_232);
#line 956 "StatisticsModule.cs"
#line 956 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_233, sorted, false);
#line 957 "StatisticsModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
#line 957 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_234, 0.5f);
#line 958 "StatisticsModule.cs"
                    {
#line 958 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 958 "StatisticsModule.cs"
                            int csharp2cuda_temp_236 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_236))))
                                break;
#line 959 "StatisticsModule.cs"
#line 959 "StatisticsModule.cs"
                            float* csharp2cuda_temp_237 = &((deviations)[index]);
#line 959 "StatisticsModule.cs"
                            float csharp2cuda_temp_238 = (a)[index];
                            (*(csharp2cuda_temp_237) = fabsf(__fsub_rn(csharp2cuda_temp_238, median)));
#line 958 "StatisticsModule.cs"
                            int* csharp2cuda_temp_235 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_235));
                        }
                    }
#line 960 "StatisticsModule.cs"
#line 960 "StatisticsModule.cs"
                    int csharp2cuda_temp_239 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_239, sorted, false);
#line 961 "StatisticsModule.cs"
#line 961 "StatisticsModule.cs"
                    float* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 961 "StatisticsModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
#line 961 "StatisticsModule.cs"
                    float csharp2cuda_temp_242 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_241, 0.5f);
                    (*(csharp2cuda_temp_240) = csharp2cuda_temp_242);
#line 962 "StatisticsModule.cs"
                    break;
                }
#line 964 "StatisticsModule.cs"
            case 13:
            case 14:
#line 966 "StatisticsModule.cs"
#line 968 "StatisticsModule.cs"
                int csharp2cuda_temp_243 = (first)->count;
#line 970 "StatisticsModule.cs"
                float* csharp2cuda_temp_244 = &((output)->scalar_value);
#line 966 "StatisticsModule.cs"
                bool csharp2cuda_temp_245 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_243, ((opcode) == (13)), csharp2cuda_temp_244);
                if ((!(csharp2cuda_temp_245)))
                {
#line 971 "StatisticsModule.cs"
#line 971 "StatisticsModule.cs"
                    int* csharp2cuda_temp_246 = &((output)->valid);
                    (*(csharp2cuda_temp_246) = 0);
                }
#line 972 "StatisticsModule.cs"
                break;
#line 973 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 977 "StatisticsModule.cs"
                {
#line 978 "StatisticsModule.cs"
#line 978 "StatisticsModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
                    if (((csharp2cuda_temp_247) <= (0)))
#line 979 "StatisticsModule.cs"
                    {
#line 980 "StatisticsModule.cs"
#line 980 "StatisticsModule.cs"
                        int* csharp2cuda_temp_248 = &((output)->valid);
                        (*(csharp2cuda_temp_248) = 0);
#line 981 "StatisticsModule.cs"
                        break;
                    }
#line 983 "StatisticsModule.cs"
#line 983 "StatisticsModule.cs"
                    bool csharp2cuda_temp_249;
#line 983 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 983 "StatisticsModule.cs"
                        csharp2cuda_temp_249 = ((opcode) == (21));
                    }
                    else
                    {
#line 983 "StatisticsModule.cs"
                        csharp2cuda_temp_249 = true;
                    }
                    if (csharp2cuda_temp_249)
#line 984 "StatisticsModule.cs"
                    {
#line 985 "StatisticsModule.cs"
#line 985 "StatisticsModule.cs"
                        float* csharp2cuda_temp_250 = &((output)->scalar_value);
#line 985 "StatisticsModule.cs"
                        int csharp2cuda_temp_251 = (first)->count;
#line 985 "StatisticsModule.cs"
                        float csharp2cuda_temp_252 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_251, ((opcode) == (21)));
                        (*(csharp2cuda_temp_250) = csharp2cuda_temp_252);
#line 986 "StatisticsModule.cs"
                        break;
                    }
#line 988 "StatisticsModule.cs"
#line 988 "StatisticsModule.cs"
                    float* csharp2cuda_temp_253 = &((output)->scalar_value);
#line 988 "StatisticsModule.cs"
                    int csharp2cuda_temp_254 = (first)->count;
#line 988 "StatisticsModule.cs"
                    float csharp2cuda_temp_255 = mathblocks_statistics_variance(a, csharp2cuda_temp_254, ((opcode) == (22)));
                    (*(csharp2cuda_temp_253) = csharp2cuda_temp_255);
#line 989 "StatisticsModule.cs"
                    break;
                }
#line 991 "StatisticsModule.cs"
            case 17:
#line 992 "StatisticsModule.cs"
                {
#line 993 "StatisticsModule.cs"
#line 993 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 993 "StatisticsModule.cs"
                    bool csharp2cuda_temp_257;
#line 993 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_256) <= (0))))
                    {
#line 993 "StatisticsModule.cs"
                        csharp2cuda_temp_257 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 993 "StatisticsModule.cs"
                        csharp2cuda_temp_257 = true;
                    }
                    if (csharp2cuda_temp_257)
#line 994 "StatisticsModule.cs"
                    {
#line 995 "StatisticsModule.cs"
#line 995 "StatisticsModule.cs"
                        int* csharp2cuda_temp_258 = &((output)->valid);
                        (*(csharp2cuda_temp_258) = 0);
#line 996 "StatisticsModule.cs"
                        break;
                    }
#line 998 "StatisticsModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
#line 998 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_259, scratch);
#line 999 "StatisticsModule.cs"
#line 999 "StatisticsModule.cs"
                    float* csharp2cuda_temp_260 = &((output)->scalar_value);
#line 999 "StatisticsModule.cs"
                    float csharp2cuda_temp_261 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_260) = csharp2cuda_temp_261);
#line 1000 "StatisticsModule.cs"
                    break;
                }
#line 1002 "StatisticsModule.cs"
            case 19:
#line 1003 "StatisticsModule.cs"
#line 1003 "StatisticsModule.cs"
                float* csharp2cuda_temp_262 = &((output)->scalar_value);
#line 1003 "StatisticsModule.cs"
                int csharp2cuda_temp_263 = (first)->count;
                (*(csharp2cuda_temp_262) = mathblocks_root_mean_square(a, csharp2cuda_temp_263));
#line 1004 "StatisticsModule.cs"
                break;
#line 1005 "StatisticsModule.cs"
            case 23:
#line 1006 "StatisticsModule.cs"
                {
#line 1007 "StatisticsModule.cs"
#line 1007 "StatisticsModule.cs"
                    int csharp2cuda_temp_264 = (first)->count;
#line 1007 "StatisticsModule.cs"
                    bool csharp2cuda_temp_265;
#line 1007 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_264) <= (0))))
                    {
#line 1007 "StatisticsModule.cs"
                        int csharp2cuda_temp_266 = (first)->count;
#line 1007 "StatisticsModule.cs"
                        int csharp2cuda_temp_267 = (second)->count;
#line 1007 "StatisticsModule.cs"
                        csharp2cuda_temp_265 = ((csharp2cuda_temp_266) != (csharp2cuda_temp_267));
                    }
                    else
                    {
#line 1007 "StatisticsModule.cs"
                        csharp2cuda_temp_265 = true;
                    }
#line 1007 "StatisticsModule.cs"
                    bool csharp2cuda_temp_268;
#line 1007 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_265))
                    {
#line 1007 "StatisticsModule.cs"
                        csharp2cuda_temp_268 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1007 "StatisticsModule.cs"
                        csharp2cuda_temp_268 = true;
                    }
                    if (csharp2cuda_temp_268)
#line 1008 "StatisticsModule.cs"
                    {
#line 1009 "StatisticsModule.cs"
#line 1009 "StatisticsModule.cs"
                        int* csharp2cuda_temp_269 = &((output)->valid);
                        (*(csharp2cuda_temp_269) = 0);
#line 1010 "StatisticsModule.cs"
                        break;
                    }
#line 1013 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 1014 "StatisticsModule.cs"
                    int csharp2cuda_temp_270 = (first)->count;
#line 1014 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_270);
#line 1015 "StatisticsModule.cs"
#line 1015 "StatisticsModule.cs"
                    float* csharp2cuda_temp_271 = &((output)->scalar_value);
#line 1018 "StatisticsModule.cs"
                    int csharp2cuda_temp_272 = (first)->count;
#line 1015 "StatisticsModule.cs"
                    float csharp2cuda_temp_273 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_272);
                    (*(csharp2cuda_temp_271) = csharp2cuda_temp_273);
#line 1019 "StatisticsModule.cs"
                    break;
                }
#line 1021 "StatisticsModule.cs"
            case 24:
#line 1022 "StatisticsModule.cs"
                {
#line 1023 "StatisticsModule.cs"
#line 1023 "StatisticsModule.cs"
                    int csharp2cuda_temp_274 = (first)->count;
#line 1023 "StatisticsModule.cs"
                    int csharp2cuda_temp_275 = (second)->count;
#line 1023 "StatisticsModule.cs"
                    bool csharp2cuda_temp_276;
#line 1023 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_274) != (csharp2cuda_temp_275))))
                    {
#line 1023 "StatisticsModule.cs"
                        csharp2cuda_temp_276 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1023 "StatisticsModule.cs"
                        csharp2cuda_temp_276 = true;
                    }
                    if (csharp2cuda_temp_276)
#line 1024 "StatisticsModule.cs"
                    {
#line 1025 "StatisticsModule.cs"
#line 1025 "StatisticsModule.cs"
                        int* csharp2cuda_temp_277 = &((output)->valid);
                        (*(csharp2cuda_temp_277) = 0);
#line 1026 "StatisticsModule.cs"
                        break;
                    }
#line 1028 "StatisticsModule.cs"
                    int csharp2cuda_temp_278 = (first)->count;
#line 1028 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_278, scratch);
#line 1029 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 1030 "StatisticsModule.cs"
#line 1030 "StatisticsModule.cs"
                        int* csharp2cuda_temp_279 = &((output)->valid);
                        (*(csharp2cuda_temp_279) = 0);
                    }
                    else
                    {
#line 1032 "StatisticsModule.cs"
#line 1032 "StatisticsModule.cs"
                        float* csharp2cuda_temp_280 = &((output)->scalar_value);
#line 1032 "StatisticsModule.cs"
                        float csharp2cuda_temp_281 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_280) = csharp2cuda_temp_281);
                    }
#line 1033 "StatisticsModule.cs"
                    break;
                }
#line 1035 "StatisticsModule.cs"
            case 25:
            case 26:
#line 1037 "StatisticsModule.cs"
#line 1037 "StatisticsModule.cs"
                int csharp2cuda_temp_282 = (first)->count;
#line 1037 "StatisticsModule.cs"
                int csharp2cuda_temp_283 = (second)->count;
#line 1037 "StatisticsModule.cs"
                bool csharp2cuda_temp_284;
#line 1037 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_282) != (csharp2cuda_temp_283))))
                {
#line 1041 "StatisticsModule.cs"
                    int csharp2cuda_temp_285 = (first)->count;
#line 1042 "StatisticsModule.cs"
                    int csharp2cuda_temp_286 = (second)->count;
#line 1044 "StatisticsModule.cs"
                    float* csharp2cuda_temp_287 = &((output)->scalar_value);
#line 1038 "StatisticsModule.cs"
                    bool csharp2cuda_temp_288 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_285, csharp2cuda_temp_286, ((opcode) == (26)), csharp2cuda_temp_287);
#line 1037 "StatisticsModule.cs"
                    csharp2cuda_temp_284 = (!(csharp2cuda_temp_288));
                }
                else
                {
#line 1037 "StatisticsModule.cs"
                    csharp2cuda_temp_284 = true;
                }
                if (csharp2cuda_temp_284)
                {
#line 1045 "StatisticsModule.cs"
#line 1045 "StatisticsModule.cs"
                    int* csharp2cuda_temp_289 = &((output)->valid);
                    (*(csharp2cuda_temp_289) = 0);
                }
#line 1046 "StatisticsModule.cs"
                break;
        }
#line 1048 "StatisticsModule.cs"
#line 1048 "StatisticsModule.cs"
        bool csharp2cuda_temp_290 = (output)->valid;
#line 1048 "StatisticsModule.cs"
        bool csharp2cuda_temp_291;
#line 1048 "StatisticsModule.cs"
        if (csharp2cuda_temp_290)
        {
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_291 = ((opcode) != (2));
        }
        else
        {
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_291 = false;
        }
#line 1048 "StatisticsModule.cs"
        bool csharp2cuda_temp_292;
#line 1048 "StatisticsModule.cs"
        if (csharp2cuda_temp_291)
        {
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_292 = ((opcode) != (4));
        }
        else
        {
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_292 = false;
        }
#line 1048 "StatisticsModule.cs"
        bool csharp2cuda_temp_293;
#line 1048 "StatisticsModule.cs"
        if (csharp2cuda_temp_292)
        {
#line 1048 "StatisticsModule.cs"
            float csharp2cuda_temp_294 = (output)->scalar_value;
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_293 = (!(isfinite(csharp2cuda_temp_294)));
        }
        else
        {
#line 1048 "StatisticsModule.cs"
            csharp2cuda_temp_293 = false;
        }
        if (csharp2cuda_temp_293)
        {
#line 1049 "StatisticsModule.cs"
#line 1049 "StatisticsModule.cs"
            int* csharp2cuda_temp_295 = &((output)->valid);
            (*(csharp2cuda_temp_295) = 0);
        }
    }
}

#line 181 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 186 "StatisticsModule.cs"
{
#line 187 "StatisticsModule.cs"
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
#line 188 "StatisticsModule.cs"
#line 188 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = __fdiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_0);
}

#line 325 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 327 "StatisticsModule.cs"
{
#line 328 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 329 "StatisticsModule.cs"
    int run_start = 0;
#line 330 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 331 "StatisticsModule.cs"
    {
#line 331 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 332 "StatisticsModule.cs"
            {
#line 333 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 334 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 335 "StatisticsModule.cs"
                {
#line 336 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 337 "StatisticsModule.cs"
#line 337 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 337 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 337 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 338 "StatisticsModule.cs"
#line 338 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 339 "StatisticsModule.cs"
#line 339 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 331 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 342 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 343 "StatisticsModule.cs"
#line 343 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 423 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 431 "StatisticsModule.cs"
{
#line 432 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 433 "StatisticsModule.cs"
    {
#line 434 "StatisticsModule.cs"
#line 434 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 435 "StatisticsModule.cs"
        return false;
    }
#line 437 "StatisticsModule.cs"
    if (((count) <= (24)))
#line 438 "StatisticsModule.cs"
    {
#line 439 "StatisticsModule.cs"
        long long concordant_small = ((long long)(0));
#line 440 "StatisticsModule.cs"
        long long discordant_small = ((long long)(0));
#line 441 "StatisticsModule.cs"
        long long left_ties_small = ((long long)(0));
#line 442 "StatisticsModule.cs"
        long long right_ties_small = ((long long)(0));
#line 443 "StatisticsModule.cs"
        {
#line 443 "StatisticsModule.cs"
            int first = 0;
            while (true)
            {
                if (!(((first) < (csharp2cuda_i32_sub(count, 1)))))
                    break;
#line 444 "StatisticsModule.cs"
                {
#line 445 "StatisticsModule.cs"
                    float x_first = (left_values)[first];
#line 446 "StatisticsModule.cs"
                    float y_first = (right_values)[first];
#line 447 "StatisticsModule.cs"
                    {
#line 447 "StatisticsModule.cs"
                        int second = csharp2cuda_i32_add(first, 1);
                        while (true)
                        {
                            if (!(((second) < (count))))
                                break;
#line 448 "StatisticsModule.cs"
                            {
#line 449 "StatisticsModule.cs"
                                float x_second = (left_values)[second];
#line 450 "StatisticsModule.cs"
                                float y_second = (right_values)[second];
#line 451 "StatisticsModule.cs"
                                if (((x_first) == (x_second)))
#line 452 "StatisticsModule.cs"
                                {
#line 453 "StatisticsModule.cs"
                                    if (((y_first) != (y_second)))
                                    {
#line 454 "StatisticsModule.cs"
#line 454 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_3 = &(left_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_3));
                                    }
                                }
                                else
                                {
#line 456 "StatisticsModule.cs"
                                    if (((y_first) == (y_second)))
#line 457 "StatisticsModule.cs"
                                    {
#line 458 "StatisticsModule.cs"
#line 458 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_4 = &(right_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_4));
                                    }
                                    else
                                    {
#line 460 "StatisticsModule.cs"
                                        if (((((x_first) < (x_second))) == (((y_first) < (y_second)))))
#line 461 "StatisticsModule.cs"
                                        {
#line 462 "StatisticsModule.cs"
#line 462 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_5 = &(concordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                                        }
                                        else
#line 465 "StatisticsModule.cs"
                                        {
#line 466 "StatisticsModule.cs"
#line 466 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_6 = &(discordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_6));
                                        }
                                    }
                                }
                            }
#line 447 "StatisticsModule.cs"
                            int* csharp2cuda_temp_2 = &(second);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                        }
                    }
                }
#line 443 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(first);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 470 "StatisticsModule.cs"
#line 470 "StatisticsModule.cs"
        float* csharp2cuda_temp_7 = value;
#line 470 "StatisticsModule.cs"
        float csharp2cuda_temp_8 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant_small, discordant_small))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), left_ties_small))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), right_ties_small))))));
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 474 "StatisticsModule.cs"
#line 474 "StatisticsModule.cs"
        float csharp2cuda_temp_9 = *(value);
        return isfinite(csharp2cuda_temp_9);
    }
#line 476 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 477 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 478 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 479 "StatisticsModule.cs"
    float* csharp2cuda_temp_10;
#line 479 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 479 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(second_half));
    }
    else
    {
#line 479 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(first_half));
    }
#line 479 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_10;
#line 480 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 482 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 483 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 484 "StatisticsModule.cs"
    int x_run_start = 0;
#line 485 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 486 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 487 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 488 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 489 "StatisticsModule.cs"
#line 489 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = &((y_values)[0]);
    (*(csharp2cuda_temp_11) = y_joint_value);
#line 490 "StatisticsModule.cs"
    {
#line 490 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 491 "StatisticsModule.cs"
            {
#line 492 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 493 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 494 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 495 "StatisticsModule.cs"
#line 495 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_13) = current_y);
#line 496 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 497 "StatisticsModule.cs"
                {
#line 498 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 499 "StatisticsModule.cs"
#line 499 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_14 = &(left_group_pairs);
#line 499 "StatisticsModule.cs"
                    long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 499 "StatisticsModule.cs"
                    long long csharp2cuda_temp_16 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
#line 500 "StatisticsModule.cs"
#line 500 "StatisticsModule.cs"
                    int* csharp2cuda_temp_17 = &(x_run_start);
                    (*(csharp2cuda_temp_17) = index);
#line 501 "StatisticsModule.cs"
#line 501 "StatisticsModule.cs"
                    float* csharp2cuda_temp_18 = &(x_run_value);
                    (*(csharp2cuda_temp_18) = current_x);
#line 502 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 503 "StatisticsModule.cs"
#line 503 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_19 = &(joint_ties);
#line 503 "StatisticsModule.cs"
                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 503 "StatisticsModule.cs"
                    long long csharp2cuda_temp_21 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 504 "StatisticsModule.cs"
#line 504 "StatisticsModule.cs"
                    int* csharp2cuda_temp_22 = &(joint_run_start);
                    (*(csharp2cuda_temp_22) = index);
#line 505 "StatisticsModule.cs"
#line 505 "StatisticsModule.cs"
                    float* csharp2cuda_temp_23 = &(y_joint_value);
                    (*(csharp2cuda_temp_23) = current_y);
                }
                else
                {
#line 507 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 508 "StatisticsModule.cs"
                    {
#line 509 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 510 "StatisticsModule.cs"
#line 510 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_24 = &(joint_ties);
#line 510 "StatisticsModule.cs"
                        long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 510 "StatisticsModule.cs"
                        long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
                        int* csharp2cuda_temp_27 = &(joint_run_start);
                        (*(csharp2cuda_temp_27) = index);
#line 512 "StatisticsModule.cs"
#line 512 "StatisticsModule.cs"
                        float* csharp2cuda_temp_28 = &(y_joint_value);
                        (*(csharp2cuda_temp_28) = current_y);
                    }
                }
            }
#line 490 "StatisticsModule.cs"
            int* csharp2cuda_temp_12 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 515 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 516 "StatisticsModule.cs"
#line 516 "StatisticsModule.cs"
    long long* csharp2cuda_temp_29 = &(left_group_pairs);
#line 516 "StatisticsModule.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 516 "StatisticsModule.cs"
    long long csharp2cuda_temp_31 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, csharp2cuda_temp_31));
#line 517 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 518 "StatisticsModule.cs"
#line 518 "StatisticsModule.cs"
    long long* csharp2cuda_temp_32 = &(joint_ties);
#line 518 "StatisticsModule.cs"
    long long csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 518 "StatisticsModule.cs"
    long long csharp2cuda_temp_34 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_32) = csharp2cuda_i64_add(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 519 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 521 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 522 "StatisticsModule.cs"
    long long* csharp2cuda_temp_35 = &(discordant);
#line 522 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_35);
#line 523 "StatisticsModule.cs"
    long long csharp2cuda_temp_36 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 523 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_36, joint_ties);
#line 524 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 525 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 526 "StatisticsModule.cs"
#line 526 "StatisticsModule.cs"
    float* csharp2cuda_temp_37 = value;
#line 526 "StatisticsModule.cs"
    float csharp2cuda_temp_38 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
#line 530 "StatisticsModule.cs"
#line 530 "StatisticsModule.cs"
    float csharp2cuda_temp_39 = *(value);
    return isfinite(csharp2cuda_temp_39);
}

#line 160 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count)
#line 165 "StatisticsModule.cs"
{
#line 166 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 167 "StatisticsModule.cs"
    float slope = mathblocks_statistics_scaled_slope(x, y, count, x_scale);
#line 168 "StatisticsModule.cs"
    float x_mean = __fdiv_rn(mathblocks_scaled_sum(x, count, x_scale), ((float)(count)));
#line 169 "StatisticsModule.cs"
#line 169 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_mean(y, count);
    return __fsub_rn(csharp2cuda_temp_0, __fmul_rn(slope, x_mean));
}

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 154 "StatisticsModule.cs"
{
#line 155 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 156 "StatisticsModule.cs"
#line 156 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_slope(x, y, count, x_scale);
    return __fmul_rn(csharp2cuda_temp_0, x_scale);
}

#line 59 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 61 "StatisticsModule.cs"
{
#line 62 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
}

#line 241 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 243 "StatisticsModule.cs"
{
#line 244 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 245 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 305 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 312 "StatisticsModule.cs"
{
#line 313 "StatisticsModule.cs"
    int order = 0;
#line 314 "StatisticsModule.cs"
#line 314 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 314 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 315 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 315 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 314 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 314 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 316 "StatisticsModule.cs"
        return false;
    }
#line 317 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 317 "StatisticsModule.cs"
    if (central)
    {
#line 317 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 317 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 317 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 318 "StatisticsModule.cs"
    float sum = 0.0f;
#line 319 "StatisticsModule.cs"
    {
#line 319 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 320 "StatisticsModule.cs"
#line 320 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 320 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 320 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 319 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 321 "StatisticsModule.cs"
#line 321 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 321 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 322 "StatisticsModule.cs"
#line 322 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 592 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 597 "StatisticsModule.cs"
{
#line 598 "StatisticsModule.cs"
    int average_count = 0;
#line 599 "StatisticsModule.cs"
    {
#line 599 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 600 "StatisticsModule.cs"
            {
#line 600 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 601 "StatisticsModule.cs"
#line 601 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 601 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 601 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 601 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 601 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 601 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 600 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 599 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 602 "StatisticsModule.cs"
    return average_count;
}

#line 607 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 613 "StatisticsModule.cs"
{
#line 614 "StatisticsModule.cs"
    int slope_count = 0;
#line 615 "StatisticsModule.cs"
    {
#line 615 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 616 "StatisticsModule.cs"
            {
#line 617 "StatisticsModule.cs"
                {
#line 617 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 618 "StatisticsModule.cs"
                        {
#line 619 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 619 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 619 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 621 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 622 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 623 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 624 "StatisticsModule.cs"
                            {
#line 625 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 625 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 625 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 626 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 627 "StatisticsModule.cs"
#line 627 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 627 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 627 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 627 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 628 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 629 "StatisticsModule.cs"
#line 629 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 629 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 629 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 617 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 615 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 633 "StatisticsModule.cs"
    return slope_count;
}

#line 191 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 196 "StatisticsModule.cs"
{
#line 198 "StatisticsModule.cs"
    float left_scale = mathblocks_square_values_scale(left, count, 16);
#line 199 "StatisticsModule.cs"
    float right_scale = mathblocks_square_values_scale(right, count, 16);
#line 200 "StatisticsModule.cs"
#line 201 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale);
#line 202 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(left, count, left_scale);
#line 203 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = mathblocks_statistics_scaled_variance(right, count, right_scale);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 127 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 132 "StatisticsModule.cs"
{
#line 133 "StatisticsModule.cs"
    return mathblocks_statistics_scaled_covariance(left, right, count, 1.0f, 1.0f);
}

#line 268 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result)
#line 273 "StatisticsModule.cs"
{
#line 274 "StatisticsModule.cs"
    {
#line 274 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 275 "StatisticsModule.cs"
#line 275 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 275 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = mathblocks_statistics_rank_at(values, count, index);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 274 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 250 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index)
#line 255 "StatisticsModule.cs"
{
#line 256 "StatisticsModule.cs"
    int lower = 0;
#line 257 "StatisticsModule.cs"
    int equal = 0;
#line 258 "StatisticsModule.cs"
    {
#line 258 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 259 "StatisticsModule.cs"
            {
#line 260 "StatisticsModule.cs"
#line 260 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[candidate];
#line 260 "StatisticsModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 261 "StatisticsModule.cs"
#line 261 "StatisticsModule.cs"
                    int* csharp2cuda_temp_3 = &(lower);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 262 "StatisticsModule.cs"
#line 262 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[candidate];
#line 262 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 263 "StatisticsModule.cs"
#line 263 "StatisticsModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 258 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 265 "StatisticsModule.cs"
#line 265 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_7);
}

#line 111 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale)
#line 118 "StatisticsModule.cs"
{
#line 119 "StatisticsModule.cs"
    float left_mean = __fdiv_rn(mathblocks_scaled_sum(left, count, left_scale), ((float)(count)));
#line 120 "StatisticsModule.cs"
    float right_mean = __fdiv_rn(mathblocks_scaled_sum(right, count, right_scale), ((float)(count)));
#line 121 "StatisticsModule.cs"
    float sum = 0.0f;
#line 122 "StatisticsModule.cs"
    {
#line 122 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 123 "StatisticsModule.cs"
#line 123 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 123 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 123 "StatisticsModule.cs"
            float csharp2cuda_temp_3 = (left)[index];
#line 123 "StatisticsModule.cs"
            float csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, __fmul_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_3, left_scale), left_mean), __fsub_rn(__fmul_rn(csharp2cuda_temp_4, right_scale), right_mean))));
#line 122 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 124 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 137 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale)
#line 143 "StatisticsModule.cs"
{
#line 144 "StatisticsModule.cs"
#line 144 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(x, y, count, x_scale, 1.0f);
#line 145 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(x, count, x_scale);
    return __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
}

#line 66 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale)
#line 71 "StatisticsModule.cs"
{
#line 72 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 73 "StatisticsModule.cs"
    float sum = 0.0f;
#line 74 "StatisticsModule.cs"
    {
#line 74 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 75 "StatisticsModule.cs"
            {
#line 76 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 76 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 77 "StatisticsModule.cs"
#line 77 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(sum);
#line 77 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 74 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 79 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 533 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 539 "StatisticsModule.cs"
{
#line 540 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 541 "StatisticsModule.cs"
        return false;
    }
#line 543 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 544 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 545 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 546 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 547 "StatisticsModule.cs"
    {
#line 547 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 548 "StatisticsModule.cs"
            {
#line 549 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 549 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 550 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 551 "StatisticsModule.cs"
#line 551 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 551 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 552 "StatisticsModule.cs"
#line 552 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 552 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 552 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 552 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 552 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 552 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 547 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 554 "StatisticsModule.cs"
#line 554 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 554 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 555 "StatisticsModule.cs"
#line 555 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 555 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 556 "StatisticsModule.cs"
#line 556 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 556 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 556 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 557 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 556 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 556 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 559 "StatisticsModule.cs"
#line 559 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 216 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 222 "StatisticsModule.cs"
{
#line 223 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 346 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 353 "StatisticsModule.cs"
{
#line 354 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 355 "StatisticsModule.cs"
    const int run_width = 8;
#line 356 "StatisticsModule.cs"
    {
#line 356 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 357 "StatisticsModule.cs"
            {
#line 358 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 358 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 358 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 358 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 358 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 359 "StatisticsModule.cs"
                {
#line 359 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 360 "StatisticsModule.cs"
                        {
#line 361 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 362 "StatisticsModule.cs"
                            int position = index;
#line 363 "StatisticsModule.cs"
                            while (true)
                            {
#line 363 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 363 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 363 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 363 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 363 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 364 "StatisticsModule.cs"
                                {
#line 365 "StatisticsModule.cs"
#line 365 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 365 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 366 "StatisticsModule.cs"
#line 366 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 368 "StatisticsModule.cs"
#line 368 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 369 "StatisticsModule.cs"
#line 369 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 369 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 359 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 356 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 356 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 372 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 373 "StatisticsModule.cs"
    {
#line 374 "StatisticsModule.cs"
#line 374 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 375 "StatisticsModule.cs"
        return values;
    }
#line 377 "StatisticsModule.cs"
    float* source = values;
#line 378 "StatisticsModule.cs"
    float* target = buffer;
#line 379 "StatisticsModule.cs"
    {
#line 379 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 380 "StatisticsModule.cs"
            {
#line 381 "StatisticsModule.cs"
                int start = 0;
#line 382 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 383 "StatisticsModule.cs"
                    {
#line 384 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 385 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 385 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 385 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 385 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 385 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 386 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 386 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 386 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 386 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 386 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 387 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 387 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 387 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 387 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 387 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 388 "StatisticsModule.cs"
                        int left = start;
#line 389 "StatisticsModule.cs"
                        int right = middle;
#line 390 "StatisticsModule.cs"
                        int position = start;
#line 391 "StatisticsModule.cs"
                        while (true)
                        {
#line 391 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 391 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 391 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 391 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 392 "StatisticsModule.cs"
                            {
#line 393 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 394 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 395 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 396 "StatisticsModule.cs"
                                {
#line 397 "StatisticsModule.cs"
#line 397 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 397 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 398 "StatisticsModule.cs"
#line 398 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 398 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 398 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 399 "StatisticsModule.cs"
#line 399 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 402 "StatisticsModule.cs"
                                {
#line 403 "StatisticsModule.cs"
#line 403 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 403 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 403 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 404 "StatisticsModule.cs"
#line 404 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 407 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 408 "StatisticsModule.cs"
#line 408 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 408 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 408 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 408 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 408 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 408 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 409 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 410 "StatisticsModule.cs"
#line 410 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 410 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 410 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 410 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 410 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 410 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 411 "StatisticsModule.cs"
#line 411 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 413 "StatisticsModule.cs"
                float* sorted = target;
#line 414 "StatisticsModule.cs"
#line 414 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 415 "StatisticsModule.cs"
#line 415 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 416 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 417 "StatisticsModule.cs"
                    break;
                }
            }
#line 379 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 379 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 419 "StatisticsModule.cs"
#line 419 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 420 "StatisticsModule.cs"
    return source;
}

#line 226 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 231 "StatisticsModule.cs"
{
#line 232 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 233 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 234 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 235 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 236 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 237 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 238 "StatisticsModule.cs"
#line 238 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 238 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 97 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample)
#line 102 "StatisticsModule.cs"
{
#line 103 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 104 "StatisticsModule.cs"
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
#line 105 "StatisticsModule.cs"
    if (sample)
    {
#line 106 "StatisticsModule.cs"
#line 106 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = &(variance);
#line 106 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    }
#line 107 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_square_root(variance), scale);
}

#line 83 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample)
#line 88 "StatisticsModule.cs"
{
#line 89 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 90 "StatisticsModule.cs"
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
#line 91 "StatisticsModule.cs"
    if (sample)
    {
#line 92 "StatisticsModule.cs"
#line 92 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = &(variance);
#line 92 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    }
#line 93 "StatisticsModule.cs"
#line 93 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(variance, scale);
    return __fdiv_rn(csharp2cuda_temp_2, scale);
}

#line 562 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 570 "StatisticsModule.cs"
{
#line 571 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, weight_count);
#line 572 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 573 "StatisticsModule.cs"
    if ((!(variance)))
#line 574 "StatisticsModule.cs"
    {
#line 575 "StatisticsModule.cs"
#line 575 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 578 "StatisticsModule.cs"
    {
#line 579 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 580 "StatisticsModule.cs"
        {
#line 580 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 581 "StatisticsModule.cs"
                {
#line 582 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 582 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 583 "StatisticsModule.cs"
#line 583 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 583 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 583 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 580 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 585 "StatisticsModule.cs"
#line 585 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 585 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 587 "StatisticsModule.cs"
#line 587 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}