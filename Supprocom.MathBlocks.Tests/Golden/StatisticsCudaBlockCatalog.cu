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

#line 201 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 95 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 388 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 107 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 248 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* value);

#line 50 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 164 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 228 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 344 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 359 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 120 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 71 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 56 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_variance(
    const float* values,
    int count);

#line 86 "StatisticsModule.cs"
__device__ float mathblocks_statistics_quotient_by_variance(float covariance, float variance);

#line 191 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result);

#line 173 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index);

#line 286 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 139 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 313 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value);

#line 201 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 207 "StatisticsModule.cs"
{
#line 208 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 209 "StatisticsModule.cs"
    {
#line 209 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 210 "StatisticsModule.cs"
            {
#line 211 "StatisticsModule.cs"
#line 211 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 212 "StatisticsModule.cs"
                {
#line 212 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 213 "StatisticsModule.cs"
                        {
#line 214 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 214 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 214 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 215 "StatisticsModule.cs"
#line 215 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 216 "StatisticsModule.cs"
#line 216 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 216 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 217 "StatisticsModule.cs"
#line 217 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 217 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 212 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 219 "StatisticsModule.cs"
#line 219 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 219 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 209 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 221 "StatisticsModule.cs"
#line 221 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 221 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 222 "StatisticsModule.cs"
    {
#line 222 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 223 "StatisticsModule.cs"
            {
#line 223 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 224 "StatisticsModule.cs"
#line 224 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 224 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 225 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 225 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 223 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 222 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 95 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 97 "StatisticsModule.cs"
{
#line 98 "StatisticsModule.cs"
#line 98 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 98 "StatisticsModule.cs"
    if (!((!(isfinite(left_variance)))))
    {
#line 98 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(isfinite(right_variance)));
    }
    else
    {
#line 98 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 99 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 100 "StatisticsModule.cs"
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 101 "StatisticsModule.cs"
    if ((!(isfinite(denominator))))
    {
#line 102 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 103 "StatisticsModule.cs"
    return __fdiv_rn(covariance, denominator);
}

#line 388 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 394 "StatisticsModule.cs"
{
#line 395 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 396 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 396 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 396 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 397 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 397 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 397 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 397 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 397 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 398 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 399 "StatisticsModule.cs"
    {
#line 400 "StatisticsModule.cs"
#line 400 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 401 "StatisticsModule.cs"
#line 401 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 402 "StatisticsModule.cs"
#line 402 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 403 "StatisticsModule.cs"
#line 403 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 404 "StatisticsModule.cs"
#line 404 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 404 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 404 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 404 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 404 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 405 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 406 "StatisticsModule.cs"
#line 406 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 406 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 406 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 406 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 406 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 406 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 408 "StatisticsModule.cs"
    __syncthreads();
#line 409 "StatisticsModule.cs"
#line 409 "StatisticsModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 410 "StatisticsModule.cs"
        return;
    }
#line 412 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 412 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 412 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 412 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 412 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 412 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 413 "StatisticsModule.cs"
    float* csharp2cuda_temp_14;
#line 413 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 413 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 413 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 413 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 413 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 414 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 414 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 415 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 415 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 419 "StatisticsModule.cs"
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 419 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
    }
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 419 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
    {
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
    }
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 419 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
    }
    if (csharp2cuda_temp_23)
#line 420 "StatisticsModule.cs"
    {
#line 421 "StatisticsModule.cs"
        {
#line 421 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 421 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_26))))
                    break;
#line 422 "StatisticsModule.cs"
                {
#line 423 "StatisticsModule.cs"
#line 423 "StatisticsModule.cs"
                    float* csharp2cuda_temp_27 = &((scratch)[index]);
#line 423 "StatisticsModule.cs"
                    int csharp2cuda_temp_28 = (first)->count;
#line 423 "StatisticsModule.cs"
                    float csharp2cuda_temp_29 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_28, index);
                    (*(csharp2cuda_temp_27) = csharp2cuda_temp_29);
#line 424 "StatisticsModule.cs"
#line 424 "StatisticsModule.cs"
                    int csharp2cuda_temp_30 = (first)->count;
#line 424 "StatisticsModule.cs"
                    float* csharp2cuda_temp_31 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_30, index)]);
#line 424 "StatisticsModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
#line 424 "StatisticsModule.cs"
                    float csharp2cuda_temp_33 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_32, index);
                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_33);
                }
#line 421 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(index);
#line 421 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
            }
        }
#line 426 "StatisticsModule.cs"
        __syncthreads();
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_34;
#line 434 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_35 = (first)->count;
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_34 = ((csharp2cuda_temp_35) > (0));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_34 = false;
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_36;
#line 434 "StatisticsModule.cs"
    if (csharp2cuda_temp_34)
    {
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_37 = (first)->count;
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (second)->count;
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_36 = ((csharp2cuda_temp_37) == (csharp2cuda_temp_38));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_36 = false;
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_39;
#line 434 "StatisticsModule.cs"
    if (csharp2cuda_temp_36)
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_39 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 434 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_39;
#line 435 "StatisticsModule.cs"
    if (distance_parallel)
#line 436 "StatisticsModule.cs"
    {
#line 437 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 438 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 439 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 440 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 441 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 442 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 443 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 444 "StatisticsModule.cs"
        {
#line 444 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 445 "StatisticsModule.cs"
                {
#line 446 "StatisticsModule.cs"
#line 446 "StatisticsModule.cs"
                    float* csharp2cuda_temp_42 = &((row_means)[row]);
                    (*(csharp2cuda_temp_42) = 0.0f);
#line 447 "StatisticsModule.cs"
                    {
#line 447 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 448 "StatisticsModule.cs"
                            {
#line 449 "StatisticsModule.cs"
                                float csharp2cuda_temp_44 = (a)[row];
#line 449 "StatisticsModule.cs"
                                float csharp2cuda_temp_45 = (a)[column];
#line 449 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(csharp2cuda_temp_44, csharp2cuda_temp_45));
#line 450 "StatisticsModule.cs"
#line 450 "StatisticsModule.cs"
                                float* csharp2cuda_temp_46 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_46) = distance);
#line 451 "StatisticsModule.cs"
#line 451 "StatisticsModule.cs"
                                float* csharp2cuda_temp_47 = &((row_means)[row]);
#line 451 "StatisticsModule.cs"
                                float csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
                                (*(csharp2cuda_temp_47) = __fadd_rn(csharp2cuda_temp_48, distance));
#line 452 "StatisticsModule.cs"
#line 452 "StatisticsModule.cs"
                                float* csharp2cuda_temp_49 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 452 "StatisticsModule.cs"
                                float csharp2cuda_temp_50 = (b)[row];
#line 452 "StatisticsModule.cs"
                                float csharp2cuda_temp_51 = (b)[column];
                                (*(csharp2cuda_temp_49) = fabsf(__fsub_rn(csharp2cuda_temp_50, csharp2cuda_temp_51)));
                            }
#line 447 "StatisticsModule.cs"
                            int* csharp2cuda_temp_43 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_43));
                        }
                    }
#line 454 "StatisticsModule.cs"
#line 454 "StatisticsModule.cs"
                    float* csharp2cuda_temp_52 = &((row_means)[row]);
#line 454 "StatisticsModule.cs"
                    float csharp2cuda_temp_53 = *(csharp2cuda_temp_52);
                    (*(csharp2cuda_temp_52) = __fdiv_rn(csharp2cuda_temp_53, ((float)(distance_count))));
                }
#line 444 "StatisticsModule.cs"
                int* csharp2cuda_temp_40 = &(row);
#line 444 "StatisticsModule.cs"
                int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
            }
        }
#line 456 "StatisticsModule.cs"
        __syncthreads();
#line 457 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 458 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 459 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 460 "StatisticsModule.cs"
        {
#line 461 "StatisticsModule.cs"
            {
#line 461 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 462 "StatisticsModule.cs"
#line 462 "StatisticsModule.cs"
                    float* csharp2cuda_temp_55 = &(left_total);
#line 462 "StatisticsModule.cs"
                    float csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
#line 462 "StatisticsModule.cs"
                    float csharp2cuda_temp_57 = (left_distances)[index];
                    (*(csharp2cuda_temp_55) = __fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57));
#line 461 "StatisticsModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
                }
            }
#line 463 "StatisticsModule.cs"
#line 463 "StatisticsModule.cs"
            float* csharp2cuda_temp_58 = &(left_total);
#line 463 "StatisticsModule.cs"
            float csharp2cuda_temp_59 = *(csharp2cuda_temp_58);
            (*(csharp2cuda_temp_58) = __fdiv_rn(csharp2cuda_temp_59, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 464 "StatisticsModule.cs"
#line 464 "StatisticsModule.cs"
            float* csharp2cuda_temp_60 = &((output)->scalar_value);
            (*(csharp2cuda_temp_60) = left_total);
        }
#line 466 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 467 "StatisticsModule.cs"
        {
#line 468 "StatisticsModule.cs"
            {
#line 468 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 469 "StatisticsModule.cs"
#line 469 "StatisticsModule.cs"
                    float* csharp2cuda_temp_62 = &(right_total);
#line 469 "StatisticsModule.cs"
                    float csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
#line 469 "StatisticsModule.cs"
                    float csharp2cuda_temp_64 = (right_distances)[index];
                    (*(csharp2cuda_temp_62) = __fadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
#line 468 "StatisticsModule.cs"
                    int* csharp2cuda_temp_61 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
                }
            }
#line 470 "StatisticsModule.cs"
#line 470 "StatisticsModule.cs"
            float* csharp2cuda_temp_65 = &(right_total);
#line 470 "StatisticsModule.cs"
            float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
            (*(csharp2cuda_temp_65) = __fdiv_rn(csharp2cuda_temp_66, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 472 "StatisticsModule.cs"
        __syncthreads();
#line 473 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 474 "StatisticsModule.cs"
        {
#line 474 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 475 "StatisticsModule.cs"
                {
#line 475 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 476 "StatisticsModule.cs"
#line 476 "StatisticsModule.cs"
                        float* csharp2cuda_temp_70 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 476 "StatisticsModule.cs"
                        float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 477 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = (row_means)[row];
#line 477 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[column];
                        (*(csharp2cuda_temp_70) = __fsub_rn(csharp2cuda_temp_71, __fsub_rn(__fadd_rn(csharp2cuda_temp_72, csharp2cuda_temp_73), left_mean)));
#line 475 "StatisticsModule.cs"
                        int* csharp2cuda_temp_69 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_69));
                    }
                }
#line 474 "StatisticsModule.cs"
                int* csharp2cuda_temp_67 = &(row);
#line 474 "StatisticsModule.cs"
                int csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
                (*(csharp2cuda_temp_67) = csharp2cuda_i32_add(csharp2cuda_temp_68, blockDim.x));
            }
        }
#line 478 "StatisticsModule.cs"
        __syncthreads();
#line 479 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 480 "StatisticsModule.cs"
#line 480 "StatisticsModule.cs"
            float* csharp2cuda_temp_74 = &((output)->scalar_value);
            (*(csharp2cuda_temp_74) = right_total);
        }
#line 481 "StatisticsModule.cs"
        {
#line 481 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 482 "StatisticsModule.cs"
                {
#line 483 "StatisticsModule.cs"
#line 483 "StatisticsModule.cs"
                    float* csharp2cuda_temp_77 = &((row_means)[row]);
                    (*(csharp2cuda_temp_77) = 0.0f);
#line 484 "StatisticsModule.cs"
                    {
#line 484 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 485 "StatisticsModule.cs"
#line 485 "StatisticsModule.cs"
                            float* csharp2cuda_temp_79 = &((row_means)[row]);
#line 485 "StatisticsModule.cs"
                            float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 485 "StatisticsModule.cs"
                            float csharp2cuda_temp_81 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, csharp2cuda_temp_81));
#line 484 "StatisticsModule.cs"
                            int* csharp2cuda_temp_78 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                        }
                    }
#line 486 "StatisticsModule.cs"
#line 486 "StatisticsModule.cs"
                    float* csharp2cuda_temp_82 = &((row_means)[row]);
#line 486 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = __fdiv_rn(csharp2cuda_temp_83, ((float)(distance_count))));
                }
#line 481 "StatisticsModule.cs"
                int* csharp2cuda_temp_75 = &(row);
#line 481 "StatisticsModule.cs"
                int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
                (*(csharp2cuda_temp_75) = csharp2cuda_i32_add(csharp2cuda_temp_76, blockDim.x));
            }
        }
#line 488 "StatisticsModule.cs"
        __syncthreads();
#line 489 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 490 "StatisticsModule.cs"
        {
#line 490 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 491 "StatisticsModule.cs"
                {
#line 491 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 492 "StatisticsModule.cs"
#line 492 "StatisticsModule.cs"
                        float* csharp2cuda_temp_87 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 492 "StatisticsModule.cs"
                        float csharp2cuda_temp_88 = *(csharp2cuda_temp_87);
#line 493 "StatisticsModule.cs"
                        float csharp2cuda_temp_89 = (row_means)[row];
#line 493 "StatisticsModule.cs"
                        float csharp2cuda_temp_90 = (row_means)[column];
                        (*(csharp2cuda_temp_87) = __fsub_rn(csharp2cuda_temp_88, __fsub_rn(__fadd_rn(csharp2cuda_temp_89, csharp2cuda_temp_90), right_mean)));
#line 491 "StatisticsModule.cs"
                        int* csharp2cuda_temp_86 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_86));
                    }
                }
#line 490 "StatisticsModule.cs"
                int* csharp2cuda_temp_84 = &(row);
#line 490 "StatisticsModule.cs"
                int csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                (*(csharp2cuda_temp_84) = csharp2cuda_i32_add(csharp2cuda_temp_85, blockDim.x));
            }
        }
#line 494 "StatisticsModule.cs"
        __syncthreads();
#line 495 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 496 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 497 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 498 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 499 "StatisticsModule.cs"
            {
#line 499 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 500 "StatisticsModule.cs"
#line 500 "StatisticsModule.cs"
                    float* csharp2cuda_temp_92 = &(covariance_moment);
#line 500 "StatisticsModule.cs"
                    float csharp2cuda_temp_93 = *(csharp2cuda_temp_92);
#line 500 "StatisticsModule.cs"
                    float csharp2cuda_temp_94 = (left_distances)[index];
#line 500 "StatisticsModule.cs"
                    float csharp2cuda_temp_95 = (right_distances)[index];
                    (*(csharp2cuda_temp_92) = __fadd_rn(csharp2cuda_temp_93, __fmul_rn(csharp2cuda_temp_94, csharp2cuda_temp_95)));
#line 499 "StatisticsModule.cs"
                    int* csharp2cuda_temp_91 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                }
            }
        }
#line 501 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 502 "StatisticsModule.cs"
            {
#line 502 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 503 "StatisticsModule.cs"
#line 503 "StatisticsModule.cs"
                    float* csharp2cuda_temp_97 = &(left_moment);
#line 503 "StatisticsModule.cs"
                    float csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
#line 503 "StatisticsModule.cs"
                    float csharp2cuda_temp_99 = (left_distances)[index];
#line 503 "StatisticsModule.cs"
                    float csharp2cuda_temp_100 = (left_distances)[index];
                    (*(csharp2cuda_temp_97) = __fadd_rn(csharp2cuda_temp_98, __fmul_rn(csharp2cuda_temp_99, csharp2cuda_temp_100)));
#line 502 "StatisticsModule.cs"
                    int* csharp2cuda_temp_96 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_96));
                }
            }
        }
#line 504 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 505 "StatisticsModule.cs"
            {
#line 505 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 506 "StatisticsModule.cs"
#line 506 "StatisticsModule.cs"
                    float* csharp2cuda_temp_102 = &(right_moment);
#line 506 "StatisticsModule.cs"
                    float csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
#line 506 "StatisticsModule.cs"
                    float csharp2cuda_temp_104 = (right_distances)[index];
#line 506 "StatisticsModule.cs"
                    float csharp2cuda_temp_105 = (right_distances)[index];
                    (*(csharp2cuda_temp_102) = __fadd_rn(csharp2cuda_temp_103, __fmul_rn(csharp2cuda_temp_104, csharp2cuda_temp_105)));
#line 505 "StatisticsModule.cs"
                    int* csharp2cuda_temp_101 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_101));
                }
            }
        }
#line 507 "StatisticsModule.cs"
        __syncthreads();
#line 508 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 509 "StatisticsModule.cs"
#line 509 "StatisticsModule.cs"
            float* csharp2cuda_temp_106 = &((scratch)[0]);
            (*(csharp2cuda_temp_106) = covariance_moment);
        }
#line 510 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
            float* csharp2cuda_temp_107 = &((scratch)[1]);
            (*(csharp2cuda_temp_107) = left_moment);
        }
#line 512 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 513 "StatisticsModule.cs"
#line 513 "StatisticsModule.cs"
            float* csharp2cuda_temp_108 = &((scratch)[2]);
            (*(csharp2cuda_temp_108) = right_moment);
        }
#line 514 "StatisticsModule.cs"
        __syncthreads();
    }
#line 517 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 518 "StatisticsModule.cs"
    {
#line 519 "StatisticsModule.cs"
        switch (opcode)
        {
#line 521 "StatisticsModule.cs"
            case 0:
#line 522 "StatisticsModule.cs"
                {
#line 523 "StatisticsModule.cs"
                    int lag = 0;
#line 524 "StatisticsModule.cs"
#line 524 "StatisticsModule.cs"
                    float csharp2cuda_temp_109 = (second)->scalar_value;
#line 524 "StatisticsModule.cs"
                    int* csharp2cuda_temp_110 = &(lag);
#line 524 "StatisticsModule.cs"
                    bool csharp2cuda_temp_111 = mathblocks_sequence_positive_integer(csharp2cuda_temp_109, csharp2cuda_temp_110);
#line 524 "StatisticsModule.cs"
                    bool csharp2cuda_temp_112;
#line 524 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_111))))
                    {
#line 524 "StatisticsModule.cs"
                        int csharp2cuda_temp_113 = (first)->count;
#line 524 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = ((lag) >= (csharp2cuda_temp_113));
                    }
                    else
                    {
#line 524 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = true;
                    }
                    if (csharp2cuda_temp_112)
#line 525 "StatisticsModule.cs"
                    {
#line 526 "StatisticsModule.cs"
#line 526 "StatisticsModule.cs"
                        int* csharp2cuda_temp_114 = &((output)->valid);
                        (*(csharp2cuda_temp_114) = 0);
#line 527 "StatisticsModule.cs"
                        break;
                    }
#line 529 "StatisticsModule.cs"
                    int csharp2cuda_temp_115 = (first)->count;
#line 529 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_115, lag);
#line 530 "StatisticsModule.cs"
#line 530 "StatisticsModule.cs"
                    float* csharp2cuda_temp_116 = &((output)->scalar_value);
#line 530 "StatisticsModule.cs"
                    float csharp2cuda_temp_117 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_116) = csharp2cuda_temp_117);
#line 531 "StatisticsModule.cs"
                    break;
                }
#line 533 "StatisticsModule.cs"
            case 1:
            case 18:
#line 535 "StatisticsModule.cs"
#line 537 "StatisticsModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
#line 538 "StatisticsModule.cs"
                float csharp2cuda_temp_119 = (second)->scalar_value;
#line 540 "StatisticsModule.cs"
                float* csharp2cuda_temp_120 = &((output)->scalar_value);
#line 535 "StatisticsModule.cs"
                bool csharp2cuda_temp_121 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_118, csharp2cuda_temp_119, ((opcode) == (1)), csharp2cuda_temp_120);
                if ((!(csharp2cuda_temp_121)))
                {
#line 541 "StatisticsModule.cs"
#line 541 "StatisticsModule.cs"
                    int* csharp2cuda_temp_122 = &((output)->valid);
                    (*(csharp2cuda_temp_122) = 0);
                }
#line 542 "StatisticsModule.cs"
                break;
#line 543 "StatisticsModule.cs"
            case 2:
#line 544 "StatisticsModule.cs"
                {
#line 545 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 546 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 547 "StatisticsModule.cs"
#line 547 "StatisticsModule.cs"
                    bool csharp2cuda_temp_123 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_123)))
                    {
#line 548 "StatisticsModule.cs"
                        break;
                    }
#line 549 "StatisticsModule.cs"
#line 549 "StatisticsModule.cs"
                    bool csharp2cuda_temp_124;
#line 549 "StatisticsModule.cs"
                    if (!(((rows) <= (0))))
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = ((columns) <= (0));
                    }
                    else
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = true;
                    }
#line 549 "StatisticsModule.cs"
                    bool csharp2cuda_temp_125;
#line 549 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_124))
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = true;
                    }
                    if (csharp2cuda_temp_125)
#line 550 "StatisticsModule.cs"
                    {
#line 551 "StatisticsModule.cs"
#line 551 "StatisticsModule.cs"
                        int* csharp2cuda_temp_126 = &((output)->valid);
                        (*(csharp2cuda_temp_126) = 0);
#line 552 "StatisticsModule.cs"
                        break;
                    }
#line 554 "StatisticsModule.cs"
                    {
#line 554 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 555 "StatisticsModule.cs"
                            {
#line 556 "StatisticsModule.cs"
#line 556 "StatisticsModule.cs"
                                float* csharp2cuda_temp_128 = &((scratch)[column]);
                                (*(csharp2cuda_temp_128) = 0.0f);
#line 557 "StatisticsModule.cs"
                                {
#line 557 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 558 "StatisticsModule.cs"
#line 558 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_130 = &((scratch)[column]);
#line 558 "StatisticsModule.cs"
                                        float csharp2cuda_temp_131 = *(csharp2cuda_temp_130);
#line 558 "StatisticsModule.cs"
                                        float csharp2cuda_temp_132 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 558 "StatisticsModule.cs"
                                        float csharp2cuda_temp_133 = __fdiv_rn(csharp2cuda_temp_132, ((float)(rows)));
                                        (*(csharp2cuda_temp_130) = __fadd_rn(csharp2cuda_temp_131, csharp2cuda_temp_133));
#line 557 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_129 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
                                    }
                                }
                            }
#line 554 "StatisticsModule.cs"
                            int* csharp2cuda_temp_127 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
                        }
                    }
#line 560 "StatisticsModule.cs"
                    {
#line 560 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 561 "StatisticsModule.cs"
                            {
#line 562 "StatisticsModule.cs"
                                {
#line 562 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 563 "StatisticsModule.cs"
                                        {
#line 564 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 565 "StatisticsModule.cs"
                                            {
#line 565 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 566 "StatisticsModule.cs"
                                                    {
#line 567 "StatisticsModule.cs"
#line 567 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_137 = &(sum);
#line 567 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
#line 567 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_139 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 567 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_140 = (scratch)[left];
#line 568 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_141 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 568 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_142 = (scratch)[right];
                                                        (*(csharp2cuda_temp_137) = __fadd_rn(csharp2cuda_temp_138, __fmul_rn(__fsub_rn(csharp2cuda_temp_139, csharp2cuda_temp_140), __fsub_rn(csharp2cuda_temp_141, csharp2cuda_temp_142))));
                                                    }
#line 565 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_136 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                                }
                                            }
#line 570 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 571 "StatisticsModule.cs"
#line 571 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_143 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_143) = covariance);
#line 572 "StatisticsModule.cs"
#line 572 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_144 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_144) = covariance);
#line 573 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 573 "StatisticsModule.cs"
#line 573 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_145 = &((output)->valid);
                                                (*(csharp2cuda_temp_145) = 0);
                                            }
                                        }
#line 562 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_135 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
                                    }
                                }
                            }
#line 560 "StatisticsModule.cs"
                            int* csharp2cuda_temp_134 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 576 "StatisticsModule.cs"
                    break;
                }
#line 578 "StatisticsModule.cs"
            case 3:
#line 579 "StatisticsModule.cs"
                {
#line 580 "StatisticsModule.cs"
                    int count = (first)->count;
#line 581 "StatisticsModule.cs"
#line 581 "StatisticsModule.cs"
                    bool csharp2cuda_temp_146;
#line 581 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 581 "StatisticsModule.cs"
                        int csharp2cuda_temp_147 = (second)->count;
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = ((count) != (csharp2cuda_temp_147));
                    }
                    else
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = true;
                    }
#line 581 "StatisticsModule.cs"
                    bool csharp2cuda_temp_148;
#line 581 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_146))
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = true;
                    }
                    if (csharp2cuda_temp_148)
#line 582 "StatisticsModule.cs"
                    {
#line 583 "StatisticsModule.cs"
#line 583 "StatisticsModule.cs"
                        int* csharp2cuda_temp_149 = &((output)->valid);
                        (*(csharp2cuda_temp_149) = 0);
#line 584 "StatisticsModule.cs"
                        break;
                    }
#line 586 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 587 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 588 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 589 "StatisticsModule.cs"
#line 589 "StatisticsModule.cs"
                    float* csharp2cuda_temp_150 = &(covariance_square);
#line 589 "StatisticsModule.cs"
                    float csharp2cuda_temp_151 = *(csharp2cuda_temp_150);
                    (*(csharp2cuda_temp_150) = __fdiv_rn(csharp2cuda_temp_151, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 590 "StatisticsModule.cs"
#line 590 "StatisticsModule.cs"
                    float* csharp2cuda_temp_152 = &(left_variance_square);
#line 590 "StatisticsModule.cs"
                    float csharp2cuda_temp_153 = *(csharp2cuda_temp_152);
                    (*(csharp2cuda_temp_152) = __fdiv_rn(csharp2cuda_temp_153, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 591 "StatisticsModule.cs"
#line 591 "StatisticsModule.cs"
                    float* csharp2cuda_temp_154 = &(right_variance_square);
#line 591 "StatisticsModule.cs"
                    float csharp2cuda_temp_155 = *(csharp2cuda_temp_154);
                    (*(csharp2cuda_temp_154) = __fdiv_rn(csharp2cuda_temp_155, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 592 "StatisticsModule.cs"
#line 592 "StatisticsModule.cs"
                    float* csharp2cuda_temp_156 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_156) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 594 "StatisticsModule.cs"
                    break;
                }
#line 596 "StatisticsModule.cs"
            case 4:
#line 597 "StatisticsModule.cs"
                {
#line 598 "StatisticsModule.cs"
#line 598 "StatisticsModule.cs"
                    int csharp2cuda_temp_157 = (second)->count;
#line 598 "StatisticsModule.cs"
                    bool csharp2cuda_temp_158 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_157, 1));
                    if ((!(csharp2cuda_temp_158)))
                    {
#line 599 "StatisticsModule.cs"
                        break;
                    }
#line 600 "StatisticsModule.cs"
                    {
#line 600 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 600 "StatisticsModule.cs"
                            int csharp2cuda_temp_160 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_160))))
                                break;
#line 601 "StatisticsModule.cs"
                            {
#line 602 "StatisticsModule.cs"
#line 602 "StatisticsModule.cs"
                                float csharp2cuda_temp_161 = (b)[index];
#line 602 "StatisticsModule.cs"
                                float csharp2cuda_temp_162 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_161) <= (csharp2cuda_temp_162)))
#line 603 "StatisticsModule.cs"
                                {
#line 604 "StatisticsModule.cs"
#line 604 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_163 = &((output)->valid);
                                    (*(csharp2cuda_temp_163) = 0);
#line 605 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 600 "StatisticsModule.cs"
                            int* csharp2cuda_temp_159 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                        }
                    }
#line 608 "StatisticsModule.cs"
                    {
#line 608 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 608 "StatisticsModule.cs"
                            bool csharp2cuda_temp_165 = (output)->valid;
#line 608 "StatisticsModule.cs"
                            bool csharp2cuda_temp_166;
#line 608 "StatisticsModule.cs"
                            if (csharp2cuda_temp_165)
                            {
#line 608 "StatisticsModule.cs"
                                int csharp2cuda_temp_167 = (output)->count;
#line 608 "StatisticsModule.cs"
                                csharp2cuda_temp_166 = ((index) < (csharp2cuda_temp_167));
                            }
                            else
                            {
#line 608 "StatisticsModule.cs"
                                csharp2cuda_temp_166 = false;
                            }
                            if (!(csharp2cuda_temp_166))
                                break;
#line 609 "StatisticsModule.cs"
#line 609 "StatisticsModule.cs"
                            float* csharp2cuda_temp_168 = &((result)[index]);
                            (*(csharp2cuda_temp_168) = 0.0f);
#line 608 "StatisticsModule.cs"
                            int* csharp2cuda_temp_164 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
                        }
                    }
#line 610 "StatisticsModule.cs"
                    {
#line 610 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 610 "StatisticsModule.cs"
                            bool csharp2cuda_temp_170 = (output)->valid;
#line 610 "StatisticsModule.cs"
                            bool csharp2cuda_temp_171;
#line 610 "StatisticsModule.cs"
                            if (csharp2cuda_temp_170)
                            {
#line 610 "StatisticsModule.cs"
                                int csharp2cuda_temp_172 = (first)->count;
#line 610 "StatisticsModule.cs"
                                csharp2cuda_temp_171 = ((value_index) < (csharp2cuda_temp_172));
                            }
                            else
                            {
#line 610 "StatisticsModule.cs"
                                csharp2cuda_temp_171 = false;
                            }
                            if (!(csharp2cuda_temp_171))
                                break;
#line 611 "StatisticsModule.cs"
                            {
#line 612 "StatisticsModule.cs"
                                int lower = 0;
#line 613 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 614 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 615 "StatisticsModule.cs"
                                    {
#line 616 "StatisticsModule.cs"
                                        int csharp2cuda_temp_173 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 616 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_173);
#line 617 "StatisticsModule.cs"
#line 617 "StatisticsModule.cs"
                                        float csharp2cuda_temp_174 = (a)[value_index];
#line 617 "StatisticsModule.cs"
                                        float csharp2cuda_temp_175 = (b)[middle];
                                        if (((csharp2cuda_temp_174) <= (csharp2cuda_temp_175)))
                                        {
#line 618 "StatisticsModule.cs"
#line 618 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_176 = &(upper);
                                            (*(csharp2cuda_temp_176) = middle);
                                        }
                                        else
                                        {
#line 620 "StatisticsModule.cs"
#line 620 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_177 = &(lower);
                                            (*(csharp2cuda_temp_177) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 622 "StatisticsModule.cs"
#line 622 "StatisticsModule.cs"
                                float* csharp2cuda_temp_178 = &((result)[lower]);
#line 622 "StatisticsModule.cs"
                                float csharp2cuda_temp_179 = *(csharp2cuda_temp_178);
                                (*(csharp2cuda_temp_178) = __fadd_rn(csharp2cuda_temp_179, 1.0f));
                            }
#line 610 "StatisticsModule.cs"
                            int* csharp2cuda_temp_169 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                        }
                    }
#line 624 "StatisticsModule.cs"
                    break;
                }
#line 626 "StatisticsModule.cs"
            case 5:
#line 627 "StatisticsModule.cs"
                {
#line 628 "StatisticsModule.cs"
#line 628 "StatisticsModule.cs"
                    int csharp2cuda_temp_180 = (first)->count;
#line 628 "StatisticsModule.cs"
                    bool csharp2cuda_temp_181;
#line 628 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_180) <= (0))))
                    {
#line 628 "StatisticsModule.cs"
                        csharp2cuda_temp_181 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 628 "StatisticsModule.cs"
                        csharp2cuda_temp_181 = true;
                    }
                    if (csharp2cuda_temp_181)
#line 629 "StatisticsModule.cs"
                    {
#line 630 "StatisticsModule.cs"
#line 630 "StatisticsModule.cs"
                        int* csharp2cuda_temp_182 = &((output)->valid);
                        (*(csharp2cuda_temp_182) = 0);
#line 631 "StatisticsModule.cs"
                        break;
                    }
#line 633 "StatisticsModule.cs"
#line 633 "StatisticsModule.cs"
                    int csharp2cuda_temp_183 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_183, scratch, false);
#line 634 "StatisticsModule.cs"
#line 634 "StatisticsModule.cs"
                    float* csharp2cuda_temp_184 = &((output)->scalar_value);
#line 635 "StatisticsModule.cs"
                    int csharp2cuda_temp_185 = (first)->count;
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_186 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_185, 0.75f);
#line 636 "StatisticsModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 636 "StatisticsModule.cs"
                    float csharp2cuda_temp_188 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_187, 0.25f);
                    (*(csharp2cuda_temp_184) = __fsub_rn(csharp2cuda_temp_186, csharp2cuda_temp_188));
#line 637 "StatisticsModule.cs"
                    break;
                }
#line 639 "StatisticsModule.cs"
            case 6:
#line 640 "StatisticsModule.cs"
#line 640 "StatisticsModule.cs"
                int csharp2cuda_temp_189 = (first)->count;
#line 640 "StatisticsModule.cs"
                int csharp2cuda_temp_190 = (second)->count;
#line 640 "StatisticsModule.cs"
                bool csharp2cuda_temp_191;
#line 640 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_189) != (csharp2cuda_temp_190))))
                {
#line 641 "StatisticsModule.cs"
                    int csharp2cuda_temp_192 = (first)->count;
#line 641 "StatisticsModule.cs"
                    float* csharp2cuda_temp_193 = &((output)->scalar_value);
#line 641 "StatisticsModule.cs"
                    bool csharp2cuda_temp_194 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_192, csharp2cuda_temp_193);
#line 640 "StatisticsModule.cs"
                    csharp2cuda_temp_191 = (!(csharp2cuda_temp_194));
                }
                else
                {
#line 640 "StatisticsModule.cs"
                    csharp2cuda_temp_191 = true;
                }
                if (csharp2cuda_temp_191)
                {
#line 642 "StatisticsModule.cs"
#line 642 "StatisticsModule.cs"
                    int* csharp2cuda_temp_195 = &((output)->valid);
                    (*(csharp2cuda_temp_195) = 0);
                }
#line 643 "StatisticsModule.cs"
                break;
#line 644 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 650 "StatisticsModule.cs"
                {
#line 651 "StatisticsModule.cs"
#line 651 "StatisticsModule.cs"
                    int csharp2cuda_temp_196 = (first)->count;
#line 651 "StatisticsModule.cs"
                    bool csharp2cuda_temp_197;
#line 651 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_196) <= (0))))
                    {
#line 651 "StatisticsModule.cs"
                        int csharp2cuda_temp_198 = (first)->count;
#line 651 "StatisticsModule.cs"
                        int csharp2cuda_temp_199 = (second)->count;
#line 651 "StatisticsModule.cs"
                        csharp2cuda_temp_197 = ((csharp2cuda_temp_198) != (csharp2cuda_temp_199));
                    }
                    else
                    {
#line 651 "StatisticsModule.cs"
                        csharp2cuda_temp_197 = true;
                    }
                    if (csharp2cuda_temp_197)
#line 652 "StatisticsModule.cs"
                    {
#line 653 "StatisticsModule.cs"
#line 653 "StatisticsModule.cs"
                        int* csharp2cuda_temp_200 = &((output)->valid);
                        (*(csharp2cuda_temp_200) = 0);
#line 654 "StatisticsModule.cs"
                        break;
                    }
#line 656 "StatisticsModule.cs"
                    int csharp2cuda_temp_201 = (first)->count;
#line 656 "StatisticsModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_201);
#line 657 "StatisticsModule.cs"
#line 657 "StatisticsModule.cs"
                    bool csharp2cuda_temp_202;
#line 657 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 657 "StatisticsModule.cs"
                        csharp2cuda_temp_202 = ((opcode) == (20));
                    }
                    else
                    {
#line 657 "StatisticsModule.cs"
                        csharp2cuda_temp_202 = true;
                    }
                    if (csharp2cuda_temp_202)
#line 658 "StatisticsModule.cs"
                    {
#line 659 "StatisticsModule.cs"
#line 659 "StatisticsModule.cs"
                        float* csharp2cuda_temp_203 = &((output)->scalar_value);
#line 659 "StatisticsModule.cs"
                        float csharp2cuda_temp_204;
#line 659 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 659 "StatisticsModule.cs"
                            csharp2cuda_temp_204 = covariance;
                        }
                        else
                        {
#line 661 "StatisticsModule.cs"
                            int csharp2cuda_temp_205 = (first)->count;
#line 661 "StatisticsModule.cs"
                            int csharp2cuda_temp_206 = (first)->count;
#line 659 "StatisticsModule.cs"
                            csharp2cuda_temp_204 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_205))), __fsub_rn(((float)(csharp2cuda_temp_206)), 1.0f));
                        }
                        (*(csharp2cuda_temp_203) = csharp2cuda_temp_204);
                    }
                    else
                    {
#line 663 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 664 "StatisticsModule.cs"
                        {
#line 665 "StatisticsModule.cs"
#line 665 "StatisticsModule.cs"
                            float* csharp2cuda_temp_207 = &((output)->scalar_value);
#line 666 "StatisticsModule.cs"
                            int csharp2cuda_temp_208 = (first)->count;
#line 666 "StatisticsModule.cs"
                            float csharp2cuda_temp_209 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_208);
                            (*(csharp2cuda_temp_207) = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_209));
                        }
                        else
                        {
#line 668 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 669 "StatisticsModule.cs"
                            {
#line 671 "StatisticsModule.cs"
                                int csharp2cuda_temp_210 = (first)->count;
#line 671 "StatisticsModule.cs"
                                float csharp2cuda_temp_211 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_210);
#line 670 "StatisticsModule.cs"
                                float slope = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_211);
#line 672 "StatisticsModule.cs"
#line 672 "StatisticsModule.cs"
                                float* csharp2cuda_temp_212 = &((output)->scalar_value);
#line 672 "StatisticsModule.cs"
                                int csharp2cuda_temp_213 = (first)->count;
#line 672 "StatisticsModule.cs"
                                float csharp2cuda_temp_214 = mathblocks_statistics_mean(b, csharp2cuda_temp_213);
#line 673 "StatisticsModule.cs"
                                int csharp2cuda_temp_215 = (first)->count;
#line 673 "StatisticsModule.cs"
                                float csharp2cuda_temp_216 = mathblocks_statistics_mean(a, csharp2cuda_temp_215);
                                (*(csharp2cuda_temp_212) = __fsub_rn(csharp2cuda_temp_214, __fmul_rn(slope, csharp2cuda_temp_216)));
                            }
                            else
#line 676 "StatisticsModule.cs"
                            {
#line 679 "StatisticsModule.cs"
                                int csharp2cuda_temp_217 = (first)->count;
#line 679 "StatisticsModule.cs"
                                float csharp2cuda_temp_218 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_217);
#line 680 "StatisticsModule.cs"
                                int csharp2cuda_temp_219 = (first)->count;
#line 680 "StatisticsModule.cs"
                                float csharp2cuda_temp_220 = mathblocks_statistics_population_variance(b, csharp2cuda_temp_219);
#line 677 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_correlation_value(covariance, csharp2cuda_temp_218, csharp2cuda_temp_220);
#line 681 "StatisticsModule.cs"
#line 681 "StatisticsModule.cs"
                                float* csharp2cuda_temp_221 = &((output)->scalar_value);
#line 681 "StatisticsModule.cs"
                                float csharp2cuda_temp_222;
#line 681 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 681 "StatisticsModule.cs"
                                    csharp2cuda_temp_222 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 681 "StatisticsModule.cs"
                                    csharp2cuda_temp_222 = correlation;
                                }
                                (*(csharp2cuda_temp_221) = csharp2cuda_temp_222);
                            }
                        }
                    }
#line 683 "StatisticsModule.cs"
                    break;
                }
#line 685 "StatisticsModule.cs"
            case 10:
#line 686 "StatisticsModule.cs"
                {
#line 687 "StatisticsModule.cs"
#line 687 "StatisticsModule.cs"
                    int csharp2cuda_temp_223 = (first)->count;
#line 687 "StatisticsModule.cs"
                    bool csharp2cuda_temp_224;
#line 687 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_223) <= (0))))
                    {
#line 687 "StatisticsModule.cs"
                        csharp2cuda_temp_224 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 687 "StatisticsModule.cs"
                        csharp2cuda_temp_224 = true;
                    }
                    if (csharp2cuda_temp_224)
#line 688 "StatisticsModule.cs"
                    {
#line 689 "StatisticsModule.cs"
#line 689 "StatisticsModule.cs"
                        int* csharp2cuda_temp_225 = &((output)->valid);
                        (*(csharp2cuda_temp_225) = 0);
#line 690 "StatisticsModule.cs"
                        break;
                    }
#line 692 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 693 "StatisticsModule.cs"
                    int csharp2cuda_temp_226 = (first)->count;
#line 693 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_226);
#line 694 "StatisticsModule.cs"
#line 694 "StatisticsModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_227, sorted, false);
#line 695 "StatisticsModule.cs"
                    int csharp2cuda_temp_228 = (first)->count;
#line 695 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_228, 0.5f);
#line 696 "StatisticsModule.cs"
                    {
#line 696 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 696 "StatisticsModule.cs"
                            int csharp2cuda_temp_230 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_230))))
                                break;
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
                            float* csharp2cuda_temp_231 = &((deviations)[index]);
#line 697 "StatisticsModule.cs"
                            float csharp2cuda_temp_232 = (a)[index];
                            (*(csharp2cuda_temp_231) = fabsf(__fsub_rn(csharp2cuda_temp_232, median)));
#line 696 "StatisticsModule.cs"
                            int* csharp2cuda_temp_229 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
                        }
                    }
#line 698 "StatisticsModule.cs"
#line 698 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_233, sorted, false);
#line 699 "StatisticsModule.cs"
#line 699 "StatisticsModule.cs"
                    float* csharp2cuda_temp_234 = &((output)->scalar_value);
#line 699 "StatisticsModule.cs"
                    int csharp2cuda_temp_235 = (first)->count;
#line 699 "StatisticsModule.cs"
                    float csharp2cuda_temp_236 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_235, 0.5f);
                    (*(csharp2cuda_temp_234) = csharp2cuda_temp_236);
#line 700 "StatisticsModule.cs"
                    break;
                }
#line 702 "StatisticsModule.cs"
            case 13:
            case 14:
#line 704 "StatisticsModule.cs"
#line 706 "StatisticsModule.cs"
                int csharp2cuda_temp_237 = (first)->count;
#line 708 "StatisticsModule.cs"
                float* csharp2cuda_temp_238 = &((output)->scalar_value);
#line 704 "StatisticsModule.cs"
                bool csharp2cuda_temp_239 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_237, ((opcode) == (13)), csharp2cuda_temp_238);
                if ((!(csharp2cuda_temp_239)))
                {
#line 709 "StatisticsModule.cs"
#line 709 "StatisticsModule.cs"
                    int* csharp2cuda_temp_240 = &((output)->valid);
                    (*(csharp2cuda_temp_240) = 0);
                }
#line 710 "StatisticsModule.cs"
                break;
#line 711 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 715 "StatisticsModule.cs"
                {
#line 716 "StatisticsModule.cs"
#line 716 "StatisticsModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
                    if (((csharp2cuda_temp_241) <= (0)))
#line 717 "StatisticsModule.cs"
                    {
#line 718 "StatisticsModule.cs"
#line 718 "StatisticsModule.cs"
                        int* csharp2cuda_temp_242 = &((output)->valid);
                        (*(csharp2cuda_temp_242) = 0);
#line 719 "StatisticsModule.cs"
                        break;
                    }
#line 721 "StatisticsModule.cs"
                    int csharp2cuda_temp_243 = (first)->count;
#line 721 "StatisticsModule.cs"
                    float variance = mathblocks_statistics_population_variance(a, csharp2cuda_temp_243);
#line 722 "StatisticsModule.cs"
#line 722 "StatisticsModule.cs"
                    bool csharp2cuda_temp_244;
#line 722 "StatisticsModule.cs"
                    if (!(((opcode) == (21))))
                    {
#line 722 "StatisticsModule.cs"
                        csharp2cuda_temp_244 = ((opcode) == (22));
                    }
                    else
                    {
#line 722 "StatisticsModule.cs"
                        csharp2cuda_temp_244 = true;
                    }
                    if (csharp2cuda_temp_244)
                    {
#line 723 "StatisticsModule.cs"
#line 723 "StatisticsModule.cs"
                        float* csharp2cuda_temp_245 = &(variance);
#line 723 "StatisticsModule.cs"
                        int csharp2cuda_temp_246 = (first)->count;
#line 723 "StatisticsModule.cs"
                        int csharp2cuda_temp_247 = (first)->count;
#line 723 "StatisticsModule.cs"
                        float csharp2cuda_temp_248 = __fdiv_rn(__fmul_rn(variance, ((float)(csharp2cuda_temp_246))), __fsub_rn(((float)(csharp2cuda_temp_247)), 1.0f));
                        (*(csharp2cuda_temp_245) = csharp2cuda_temp_248);
                    }
#line 724 "StatisticsModule.cs"
#line 724 "StatisticsModule.cs"
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 724 "StatisticsModule.cs"
                    bool csharp2cuda_temp_250;
#line 724 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_250 = ((opcode) == (21));
                    }
                    else
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_250 = true;
                    }
#line 724 "StatisticsModule.cs"
                    float csharp2cuda_temp_251;
#line 724 "StatisticsModule.cs"
                    if (csharp2cuda_temp_250)
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = mathblocks_square_root(variance);
                    }
                    else
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = variance;
                    }
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_251);
#line 727 "StatisticsModule.cs"
                    break;
                }
#line 729 "StatisticsModule.cs"
            case 17:
#line 730 "StatisticsModule.cs"
                {
#line 731 "StatisticsModule.cs"
#line 731 "StatisticsModule.cs"
                    int csharp2cuda_temp_252 = (first)->count;
#line 731 "StatisticsModule.cs"
                    bool csharp2cuda_temp_253;
#line 731 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_252) <= (0))))
                    {
#line 731 "StatisticsModule.cs"
                        csharp2cuda_temp_253 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 731 "StatisticsModule.cs"
                        csharp2cuda_temp_253 = true;
                    }
                    if (csharp2cuda_temp_253)
#line 732 "StatisticsModule.cs"
                    {
#line 733 "StatisticsModule.cs"
#line 733 "StatisticsModule.cs"
                        int* csharp2cuda_temp_254 = &((output)->valid);
                        (*(csharp2cuda_temp_254) = 0);
#line 734 "StatisticsModule.cs"
                        break;
                    }
#line 736 "StatisticsModule.cs"
                    int csharp2cuda_temp_255 = (first)->count;
#line 736 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_255, scratch);
#line 737 "StatisticsModule.cs"
#line 737 "StatisticsModule.cs"
                    float* csharp2cuda_temp_256 = &((output)->scalar_value);
#line 737 "StatisticsModule.cs"
                    float csharp2cuda_temp_257 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_256) = csharp2cuda_temp_257);
#line 738 "StatisticsModule.cs"
                    break;
                }
#line 740 "StatisticsModule.cs"
            case 19:
#line 741 "StatisticsModule.cs"
#line 741 "StatisticsModule.cs"
                float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 742 "StatisticsModule.cs"
                int csharp2cuda_temp_259 = (first)->count;
#line 742 "StatisticsModule.cs"
                int csharp2cuda_temp_260 = (first)->count;
#line 742 "StatisticsModule.cs"
                float csharp2cuda_temp_261 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_259), ((float)(csharp2cuda_temp_260)));
                (*(csharp2cuda_temp_258) = mathblocks_square_root(csharp2cuda_temp_261));
#line 743 "StatisticsModule.cs"
                break;
#line 744 "StatisticsModule.cs"
            case 23:
#line 745 "StatisticsModule.cs"
                {
#line 746 "StatisticsModule.cs"
#line 746 "StatisticsModule.cs"
                    int csharp2cuda_temp_262 = (first)->count;
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_263;
#line 746 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_262) <= (0))))
                    {
#line 746 "StatisticsModule.cs"
                        int csharp2cuda_temp_264 = (first)->count;
#line 746 "StatisticsModule.cs"
                        int csharp2cuda_temp_265 = (second)->count;
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = ((csharp2cuda_temp_264) != (csharp2cuda_temp_265));
                    }
                    else
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = true;
                    }
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_266;
#line 746 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_263))
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_266 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_266 = true;
                    }
                    if (csharp2cuda_temp_266)
#line 747 "StatisticsModule.cs"
                    {
#line 748 "StatisticsModule.cs"
#line 748 "StatisticsModule.cs"
                        int* csharp2cuda_temp_267 = &((output)->valid);
                        (*(csharp2cuda_temp_267) = 0);
#line 749 "StatisticsModule.cs"
                        break;
                    }
#line 752 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 753 "StatisticsModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 753 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_268);
#line 754 "StatisticsModule.cs"
#line 754 "StatisticsModule.cs"
                    float* csharp2cuda_temp_269 = &((output)->scalar_value);
#line 757 "StatisticsModule.cs"
                    int csharp2cuda_temp_270 = (first)->count;
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_271 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_270);
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_271);
#line 758 "StatisticsModule.cs"
                    break;
                }
#line 760 "StatisticsModule.cs"
            case 24:
#line 761 "StatisticsModule.cs"
                {
#line 762 "StatisticsModule.cs"
#line 762 "StatisticsModule.cs"
                    int csharp2cuda_temp_272 = (first)->count;
#line 762 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (second)->count;
#line 762 "StatisticsModule.cs"
                    bool csharp2cuda_temp_274;
#line 762 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_272) != (csharp2cuda_temp_273))))
                    {
#line 762 "StatisticsModule.cs"
                        csharp2cuda_temp_274 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 762 "StatisticsModule.cs"
                        csharp2cuda_temp_274 = true;
                    }
                    if (csharp2cuda_temp_274)
#line 763 "StatisticsModule.cs"
                    {
#line 764 "StatisticsModule.cs"
#line 764 "StatisticsModule.cs"
                        int* csharp2cuda_temp_275 = &((output)->valid);
                        (*(csharp2cuda_temp_275) = 0);
#line 765 "StatisticsModule.cs"
                        break;
                    }
#line 767 "StatisticsModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 767 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_276, scratch);
#line 768 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 769 "StatisticsModule.cs"
#line 769 "StatisticsModule.cs"
                        int* csharp2cuda_temp_277 = &((output)->valid);
                        (*(csharp2cuda_temp_277) = 0);
                    }
                    else
                    {
#line 771 "StatisticsModule.cs"
#line 771 "StatisticsModule.cs"
                        float* csharp2cuda_temp_278 = &((output)->scalar_value);
#line 771 "StatisticsModule.cs"
                        float csharp2cuda_temp_279 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
                    }
#line 772 "StatisticsModule.cs"
                    break;
                }
#line 774 "StatisticsModule.cs"
            case 25:
            case 26:
#line 776 "StatisticsModule.cs"
#line 776 "StatisticsModule.cs"
                int csharp2cuda_temp_280 = (first)->count;
#line 776 "StatisticsModule.cs"
                int csharp2cuda_temp_281 = (second)->count;
#line 776 "StatisticsModule.cs"
                bool csharp2cuda_temp_282;
#line 776 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_280) != (csharp2cuda_temp_281))))
                {
#line 780 "StatisticsModule.cs"
                    int csharp2cuda_temp_283 = (first)->count;
#line 782 "StatisticsModule.cs"
                    float* csharp2cuda_temp_284 = &((output)->scalar_value);
#line 777 "StatisticsModule.cs"
                    bool csharp2cuda_temp_285 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_283, ((opcode) == (26)), csharp2cuda_temp_284);
#line 776 "StatisticsModule.cs"
                    csharp2cuda_temp_282 = (!(csharp2cuda_temp_285));
                }
                else
                {
#line 776 "StatisticsModule.cs"
                    csharp2cuda_temp_282 = true;
                }
                if (csharp2cuda_temp_282)
                {
#line 783 "StatisticsModule.cs"
#line 783 "StatisticsModule.cs"
                    int* csharp2cuda_temp_286 = &((output)->valid);
                    (*(csharp2cuda_temp_286) = 0);
                }
#line 784 "StatisticsModule.cs"
                break;
        }
#line 786 "StatisticsModule.cs"
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_287 = (output)->valid;
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_288;
#line 786 "StatisticsModule.cs"
        if (csharp2cuda_temp_287)
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_288 = ((opcode) != (2));
        }
        else
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_288 = false;
        }
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_289;
#line 786 "StatisticsModule.cs"
        if (csharp2cuda_temp_288)
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_289 = ((opcode) != (4));
        }
        else
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_289 = false;
        }
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_290;
#line 786 "StatisticsModule.cs"
        if (csharp2cuda_temp_289)
        {
#line 786 "StatisticsModule.cs"
            float csharp2cuda_temp_291 = (output)->scalar_value;
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_290 = (!(isfinite(csharp2cuda_temp_291)));
        }
        else
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_290 = false;
        }
        if (csharp2cuda_temp_290)
        {
#line 787 "StatisticsModule.cs"
#line 787 "StatisticsModule.cs"
            int* csharp2cuda_temp_292 = &((output)->valid);
            (*(csharp2cuda_temp_292) = 0);
        }
    }
}

#line 107 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 112 "StatisticsModule.cs"
{
#line 113 "StatisticsModule.cs"
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
#line 114 "StatisticsModule.cs"
#line 114 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 114 "StatisticsModule.cs"
    if (!((!(isfinite(covariance_square)))))
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(isfinite(left_variance_square)));
    }
    else
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 114 "StatisticsModule.cs"
    bool csharp2cuda_temp_1;
#line 114 "StatisticsModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (!(isfinite(right_variance_square)));
    }
    else
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 114 "StatisticsModule.cs"
    bool csharp2cuda_temp_2;
#line 114 "StatisticsModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_2 = (!(isfinite(denominator)));
    }
    else
    {
#line 114 "StatisticsModule.cs"
        csharp2cuda_temp_2 = true;
    }
    if (csharp2cuda_temp_2)
    {
#line 116 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 117 "StatisticsModule.cs"
#line 117 "StatisticsModule.cs"
    float csharp2cuda_temp_3 = __fdiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_3);
}

#line 248 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* value)
#line 254 "StatisticsModule.cs"
{
#line 255 "StatisticsModule.cs"
    long long concordant = ((long long)(0));
#line 256 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 257 "StatisticsModule.cs"
    long long left_ties = ((long long)(0));
#line 258 "StatisticsModule.cs"
    long long right_ties = ((long long)(0));
#line 259 "StatisticsModule.cs"
    {
#line 259 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 260 "StatisticsModule.cs"
            {
#line 261 "StatisticsModule.cs"
                {
#line 261 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 262 "StatisticsModule.cs"
                        {
#line 263 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (left_values)[left];
#line 263 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (left_values)[right];
#line 263 "StatisticsModule.cs"
                            float left_difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 264 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (right_values)[left];
#line 264 "StatisticsModule.cs"
                            float csharp2cuda_temp_5 = (right_values)[right];
#line 264 "StatisticsModule.cs"
                            float right_difference = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 265 "StatisticsModule.cs"
                            int csharp2cuda_temp_6;
#line 265 "StatisticsModule.cs"
                            if (((left_difference) > (0.0f)))
                            {
#line 265 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = 1;
                            }
                            else
                            {
#line 265 "StatisticsModule.cs"
                                int csharp2cuda_temp_7;
#line 265 "StatisticsModule.cs"
                                if (((left_difference) < (0.0f)))
                                {
#line 265 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 265 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = 0;
                                }
#line 265 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_temp_7;
                            }
#line 265 "StatisticsModule.cs"
                            int left_sign = csharp2cuda_temp_6;
#line 266 "StatisticsModule.cs"
                            int csharp2cuda_temp_8;
#line 266 "StatisticsModule.cs"
                            if (((right_difference) > (0.0f)))
                            {
#line 266 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = 1;
                            }
                            else
                            {
#line 266 "StatisticsModule.cs"
                                int csharp2cuda_temp_9;
#line 266 "StatisticsModule.cs"
                                if (((right_difference) < (0.0f)))
                                {
#line 266 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 266 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = 0;
                                }
#line 266 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = csharp2cuda_temp_9;
                            }
#line 266 "StatisticsModule.cs"
                            int right_sign = csharp2cuda_temp_8;
#line 267 "StatisticsModule.cs"
#line 267 "StatisticsModule.cs"
                            bool csharp2cuda_temp_10;
#line 267 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 267 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = ((right_sign) == (0));
                            }
                            else
                            {
#line 267 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = false;
                            }
                            if (csharp2cuda_temp_10)
                            {
#line 268 "StatisticsModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 269 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 270 "StatisticsModule.cs"
#line 270 "StatisticsModule.cs"
                                long long* csharp2cuda_temp_11 = &(left_ties);
                                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
                            }
                            else
                            {
#line 271 "StatisticsModule.cs"
                                if (((right_sign) == (0)))
                                {
#line 272 "StatisticsModule.cs"
#line 272 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_12 = &(right_ties);
                                    csharp2cuda_i64_post_increment(*(csharp2cuda_temp_12));
                                }
                                else
                                {
#line 273 "StatisticsModule.cs"
                                    if (((left_sign) == (right_sign)))
                                    {
#line 274 "StatisticsModule.cs"
#line 274 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_13 = &(concordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
                                    }
                                    else
                                    {
#line 276 "StatisticsModule.cs"
#line 276 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_14 = &(discordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_14));
                                    }
                                }
                            }
                        }
                        csharp2cuda_for_continue_0:
#line 261 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 259 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 279 "StatisticsModule.cs"
#line 279 "StatisticsModule.cs"
    float* csharp2cuda_temp_15 = value;
#line 279 "StatisticsModule.cs"
    float csharp2cuda_temp_16 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 283 "StatisticsModule.cs"
#line 283 "StatisticsModule.cs"
    float csharp2cuda_temp_17 = *(value);
    return isfinite(csharp2cuda_temp_17);
}

#line 50 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 52 "StatisticsModule.cs"
{
#line 53 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
}

#line 164 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 166 "StatisticsModule.cs"
{
#line 167 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 168 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 228 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 235 "StatisticsModule.cs"
{
#line 236 "StatisticsModule.cs"
    int order = 0;
#line 237 "StatisticsModule.cs"
#line 237 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 237 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 238 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 238 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 237 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 237 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 239 "StatisticsModule.cs"
        return false;
    }
#line 240 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 240 "StatisticsModule.cs"
    if (central)
    {
#line 240 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 240 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 240 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 241 "StatisticsModule.cs"
    float sum = 0.0f;
#line 242 "StatisticsModule.cs"
    {
#line 242 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 243 "StatisticsModule.cs"
#line 243 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 243 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 243 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 242 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 244 "StatisticsModule.cs"
#line 244 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 244 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 245 "StatisticsModule.cs"
#line 245 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 344 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 349 "StatisticsModule.cs"
{
#line 350 "StatisticsModule.cs"
    int average_count = 0;
#line 351 "StatisticsModule.cs"
    {
#line 351 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 352 "StatisticsModule.cs"
            {
#line 352 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 353 "StatisticsModule.cs"
#line 353 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 353 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 353 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 353 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 353 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 353 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 352 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 351 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 354 "StatisticsModule.cs"
    return average_count;
}

#line 359 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 365 "StatisticsModule.cs"
{
#line 366 "StatisticsModule.cs"
    int slope_count = 0;
#line 367 "StatisticsModule.cs"
    {
#line 367 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 368 "StatisticsModule.cs"
            {
#line 369 "StatisticsModule.cs"
                {
#line 369 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 370 "StatisticsModule.cs"
                        {
#line 371 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 371 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 371 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 373 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 374 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 375 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 376 "StatisticsModule.cs"
                            {
#line 377 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 377 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 377 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 378 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 379 "StatisticsModule.cs"
#line 379 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 379 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 379 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 379 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 380 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 381 "StatisticsModule.cs"
#line 381 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 381 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 381 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 369 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 367 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 385 "StatisticsModule.cs"
    return slope_count;
}

#line 120 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 125 "StatisticsModule.cs"
{
#line 126 "StatisticsModule.cs"
#line 127 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_population_covariance(left, right, count);
#line 128 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_population_variance(left, count);
#line 129 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = mathblocks_statistics_population_variance(right, count);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 71 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 76 "StatisticsModule.cs"
{
#line 77 "StatisticsModule.cs"
    float left_mean = mathblocks_statistics_mean(left, count);
#line 78 "StatisticsModule.cs"
    float right_mean = mathblocks_statistics_mean(right, count);
#line 79 "StatisticsModule.cs"
    float sum = 0.0f;
#line 80 "StatisticsModule.cs"
    {
#line 80 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 81 "StatisticsModule.cs"
#line 81 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 81 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 81 "StatisticsModule.cs"
            float csharp2cuda_temp_3 = (left)[index];
#line 81 "StatisticsModule.cs"
            float csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, __fmul_rn(__fsub_rn(csharp2cuda_temp_3, left_mean), __fsub_rn(csharp2cuda_temp_4, right_mean))));
#line 80 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 82 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 56 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_variance(
    const float* values,
    int count)
#line 60 "StatisticsModule.cs"
{
#line 61 "StatisticsModule.cs"
    float mean = mathblocks_statistics_mean(values, count);
#line 62 "StatisticsModule.cs"
    float sum = 0.0f;
#line 63 "StatisticsModule.cs"
    {
#line 63 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 64 "StatisticsModule.cs"
            {
#line 65 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 65 "StatisticsModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 66 "StatisticsModule.cs"
#line 66 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(sum);
#line 66 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 63 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 68 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 86 "StatisticsModule.cs"
__device__ float mathblocks_statistics_quotient_by_variance(float covariance, float variance)
#line 88 "StatisticsModule.cs"
{
#line 89 "StatisticsModule.cs"
    if ((!(isfinite(variance))))
    {
#line 90 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 91 "StatisticsModule.cs"
    return __fdiv_rn(covariance, variance);
}

#line 191 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result)
#line 196 "StatisticsModule.cs"
{
#line 197 "StatisticsModule.cs"
    {
#line 197 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 198 "StatisticsModule.cs"
#line 198 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 198 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = mathblocks_statistics_rank_at(values, count, index);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 197 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 173 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index)
#line 178 "StatisticsModule.cs"
{
#line 179 "StatisticsModule.cs"
    int lower = 0;
#line 180 "StatisticsModule.cs"
    int equal = 0;
#line 181 "StatisticsModule.cs"
    {
#line 181 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 182 "StatisticsModule.cs"
            {
#line 183 "StatisticsModule.cs"
#line 183 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[candidate];
#line 183 "StatisticsModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 184 "StatisticsModule.cs"
#line 184 "StatisticsModule.cs"
                    int* csharp2cuda_temp_3 = &(lower);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 185 "StatisticsModule.cs"
#line 185 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[candidate];
#line 185 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 186 "StatisticsModule.cs"
#line 186 "StatisticsModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 181 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 188 "StatisticsModule.cs"
#line 188 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_7);
}

#line 286 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 292 "StatisticsModule.cs"
{
#line 293 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 294 "StatisticsModule.cs"
        return false;
    }
#line 295 "StatisticsModule.cs"
    float mean = mathblocks_statistics_mean(values, count);
#line 296 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 297 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 298 "StatisticsModule.cs"
    {
#line 298 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 299 "StatisticsModule.cs"
            {
#line 300 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 300 "StatisticsModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 301 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 302 "StatisticsModule.cs"
#line 302 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 302 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 303 "StatisticsModule.cs"
#line 303 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 303 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 303 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 303 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 303 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 303 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 298 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 305 "StatisticsModule.cs"
#line 305 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 305 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 306 "StatisticsModule.cs"
#line 306 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 306 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 307 "StatisticsModule.cs"
#line 307 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 307 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 307 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 308 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 307 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 307 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 310 "StatisticsModule.cs"
#line 310 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 139 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 145 "StatisticsModule.cs"
{
#line 146 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 154 "StatisticsModule.cs"
{
#line 155 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 156 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 157 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 158 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 159 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 160 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 161 "StatisticsModule.cs"
#line 161 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 161 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 313 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value)
#line 320 "StatisticsModule.cs"
{
#line 321 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 322 "StatisticsModule.cs"
        return false;
    }
#line 323 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, count);
#line 324 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 325 "StatisticsModule.cs"
    if ((!(variance)))
#line 326 "StatisticsModule.cs"
    {
#line 327 "StatisticsModule.cs"
#line 327 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 330 "StatisticsModule.cs"
    {
#line 331 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 332 "StatisticsModule.cs"
        {
#line 332 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 333 "StatisticsModule.cs"
                {
#line 334 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 334 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 335 "StatisticsModule.cs"
#line 335 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 335 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 335 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 332 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 337 "StatisticsModule.cs"
#line 337 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 337 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 339 "StatisticsModule.cs"
#line 339 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}