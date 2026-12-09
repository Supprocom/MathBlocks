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

#line 203 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 94 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 560 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 106 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 250 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 348 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 49 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 166 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 230 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 516 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 531 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 119 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 70 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 55 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_variance(
    const float* values,
    int count);

#line 85 "StatisticsModule.cs"
__device__ float mathblocks_statistics_quotient_by_variance(float covariance, float variance);

#line 193 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result);

#line 175 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index);

#line 458 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 141 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 271 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 151 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 485 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value);

#line 203 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 209 "StatisticsModule.cs"
{
#line 210 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 211 "StatisticsModule.cs"
    {
#line 211 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 212 "StatisticsModule.cs"
            {
#line 213 "StatisticsModule.cs"
#line 213 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 214 "StatisticsModule.cs"
                {
#line 214 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 215 "StatisticsModule.cs"
                        {
#line 216 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 216 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 216 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 217 "StatisticsModule.cs"
#line 217 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 218 "StatisticsModule.cs"
#line 218 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 218 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 219 "StatisticsModule.cs"
#line 219 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 219 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 214 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 221 "StatisticsModule.cs"
#line 221 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 221 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 211 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 223 "StatisticsModule.cs"
#line 223 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 223 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 224 "StatisticsModule.cs"
    {
#line 224 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 225 "StatisticsModule.cs"
            {
#line 225 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 226 "StatisticsModule.cs"
#line 226 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 226 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 227 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 227 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 225 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 224 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 94 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 96 "StatisticsModule.cs"
{
#line 97 "StatisticsModule.cs"
#line 97 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 97 "StatisticsModule.cs"
    if (!((!(isfinite(left_variance)))))
    {
#line 97 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(isfinite(right_variance)));
    }
    else
    {
#line 97 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 98 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 99 "StatisticsModule.cs"
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 100 "StatisticsModule.cs"
    if ((!(isfinite(denominator))))
    {
#line 101 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 102 "StatisticsModule.cs"
    return __fdiv_rn(covariance, denominator);
}

#line 560 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 566 "StatisticsModule.cs"
{
#line 567 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 568 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 568 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 568 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 568 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 568 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 569 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 569 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 569 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 569 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 569 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 570 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 571 "StatisticsModule.cs"
    {
#line 572 "StatisticsModule.cs"
#line 572 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 573 "StatisticsModule.cs"
#line 573 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 574 "StatisticsModule.cs"
#line 574 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 575 "StatisticsModule.cs"
#line 575 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 576 "StatisticsModule.cs"
#line 576 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 577 "StatisticsModule.cs"
#line 577 "StatisticsModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 577 "StatisticsModule.cs"
        bool csharp2cuda_temp_8;
#line 577 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 577 "StatisticsModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 577 "StatisticsModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 578 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 579 "StatisticsModule.cs"
#line 579 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 579 "StatisticsModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 579 "StatisticsModule.cs"
            bool csharp2cuda_temp_11;
#line 579 "StatisticsModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 579 "StatisticsModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 579 "StatisticsModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 581 "StatisticsModule.cs"
    __syncthreads();
#line 582 "StatisticsModule.cs"
#line 582 "StatisticsModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 583 "StatisticsModule.cs"
        return;
    }
#line 585 "StatisticsModule.cs"
    float* csharp2cuda_temp_13;
#line 585 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 585 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((float*)(nullptr));
    }
    else
    {
#line 585 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 585 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((float*)(csharp2cuda_temp_14));
    }
#line 585 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_13;
#line 586 "StatisticsModule.cs"
    float* csharp2cuda_temp_15;
#line 586 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 586 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((float*)(nullptr));
    }
    else
    {
#line 586 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 586 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((float*)(csharp2cuda_temp_16));
    }
#line 586 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_15;
#line 587 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 587 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_17));
#line 588 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 588 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_18));
#line 592 "StatisticsModule.cs"
#line 592 "StatisticsModule.cs"
    bool csharp2cuda_temp_19;
#line 592 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 592 "StatisticsModule.cs"
        int csharp2cuda_temp_20 = (first)->count;
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_19 = ((csharp2cuda_temp_20) > (0));
    }
    else
    {
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_19 = false;
    }
#line 592 "StatisticsModule.cs"
    bool csharp2cuda_temp_21;
#line 592 "StatisticsModule.cs"
    if (csharp2cuda_temp_19)
    {
#line 592 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (first)->count;
#line 592 "StatisticsModule.cs"
        int csharp2cuda_temp_23 = (second)->count;
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_21 = ((csharp2cuda_temp_22) == (csharp2cuda_temp_23));
    }
    else
    {
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_21 = false;
    }
#line 592 "StatisticsModule.cs"
    bool csharp2cuda_temp_24;
#line 592 "StatisticsModule.cs"
    if (csharp2cuda_temp_21)
    {
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_24 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 592 "StatisticsModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
#line 593 "StatisticsModule.cs"
    {
#line 594 "StatisticsModule.cs"
        {
#line 594 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 594 "StatisticsModule.cs"
                int csharp2cuda_temp_27 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_27))))
                    break;
#line 595 "StatisticsModule.cs"
                {
#line 596 "StatisticsModule.cs"
#line 596 "StatisticsModule.cs"
                    float* csharp2cuda_temp_28 = &((scratch)[index]);
#line 596 "StatisticsModule.cs"
                    int csharp2cuda_temp_29 = (first)->count;
#line 596 "StatisticsModule.cs"
                    float csharp2cuda_temp_30 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_29, index);
                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_30);
#line 597 "StatisticsModule.cs"
#line 597 "StatisticsModule.cs"
                    int csharp2cuda_temp_31 = (first)->count;
#line 597 "StatisticsModule.cs"
                    float* csharp2cuda_temp_32 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_31, index)]);
#line 597 "StatisticsModule.cs"
                    int csharp2cuda_temp_33 = (first)->count;
#line 597 "StatisticsModule.cs"
                    float csharp2cuda_temp_34 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_33, index);
                    (*(csharp2cuda_temp_32) = csharp2cuda_temp_34);
                }
#line 594 "StatisticsModule.cs"
                int* csharp2cuda_temp_25 = &(index);
#line 594 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = *(csharp2cuda_temp_25);
                (*(csharp2cuda_temp_25) = csharp2cuda_i32_add(csharp2cuda_temp_26, blockDim.x));
            }
        }
#line 599 "StatisticsModule.cs"
        __syncthreads();
    }
#line 607 "StatisticsModule.cs"
    bool csharp2cuda_temp_35;
#line 607 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 607 "StatisticsModule.cs"
        int csharp2cuda_temp_36 = (first)->count;
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_35 = ((csharp2cuda_temp_36) > (0));
    }
    else
    {
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_35 = false;
    }
#line 607 "StatisticsModule.cs"
    bool csharp2cuda_temp_37;
#line 607 "StatisticsModule.cs"
    if (csharp2cuda_temp_35)
    {
#line 607 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (first)->count;
#line 607 "StatisticsModule.cs"
        int csharp2cuda_temp_39 = (second)->count;
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_37 = ((csharp2cuda_temp_38) == (csharp2cuda_temp_39));
    }
    else
    {
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_37 = false;
    }
#line 607 "StatisticsModule.cs"
    bool csharp2cuda_temp_40;
#line 607 "StatisticsModule.cs"
    if (csharp2cuda_temp_37)
    {
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_40 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 607 "StatisticsModule.cs"
        csharp2cuda_temp_40 = false;
    }
#line 607 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_40;
#line 608 "StatisticsModule.cs"
    if (distance_parallel)
#line 609 "StatisticsModule.cs"
    {
#line 610 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 611 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 612 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 613 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 614 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 615 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 616 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 617 "StatisticsModule.cs"
        {
#line 617 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 618 "StatisticsModule.cs"
                {
#line 619 "StatisticsModule.cs"
#line 619 "StatisticsModule.cs"
                    float* csharp2cuda_temp_43 = &((row_means)[row]);
                    (*(csharp2cuda_temp_43) = 0.0f);
#line 620 "StatisticsModule.cs"
                    {
#line 620 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 621 "StatisticsModule.cs"
                            {
#line 622 "StatisticsModule.cs"
                                float csharp2cuda_temp_45 = (a)[row];
#line 622 "StatisticsModule.cs"
                                float csharp2cuda_temp_46 = (a)[column];
#line 622 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(csharp2cuda_temp_45, csharp2cuda_temp_46));
#line 623 "StatisticsModule.cs"
#line 623 "StatisticsModule.cs"
                                float* csharp2cuda_temp_47 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_47) = distance);
#line 624 "StatisticsModule.cs"
#line 624 "StatisticsModule.cs"
                                float* csharp2cuda_temp_48 = &((row_means)[row]);
#line 624 "StatisticsModule.cs"
                                float csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
                                (*(csharp2cuda_temp_48) = __fadd_rn(csharp2cuda_temp_49, distance));
#line 625 "StatisticsModule.cs"
#line 625 "StatisticsModule.cs"
                                float* csharp2cuda_temp_50 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 625 "StatisticsModule.cs"
                                float csharp2cuda_temp_51 = (b)[row];
#line 625 "StatisticsModule.cs"
                                float csharp2cuda_temp_52 = (b)[column];
                                (*(csharp2cuda_temp_50) = fabsf(__fsub_rn(csharp2cuda_temp_51, csharp2cuda_temp_52)));
                            }
#line 620 "StatisticsModule.cs"
                            int* csharp2cuda_temp_44 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_44));
                        }
                    }
#line 627 "StatisticsModule.cs"
#line 627 "StatisticsModule.cs"
                    float* csharp2cuda_temp_53 = &((row_means)[row]);
#line 627 "StatisticsModule.cs"
                    float csharp2cuda_temp_54 = *(csharp2cuda_temp_53);
                    (*(csharp2cuda_temp_53) = __fdiv_rn(csharp2cuda_temp_54, ((float)(distance_count))));
                }
#line 617 "StatisticsModule.cs"
                int* csharp2cuda_temp_41 = &(row);
#line 617 "StatisticsModule.cs"
                int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, blockDim.x));
            }
        }
#line 629 "StatisticsModule.cs"
        __syncthreads();
#line 630 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 631 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 632 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 633 "StatisticsModule.cs"
        {
#line 634 "StatisticsModule.cs"
            {
#line 634 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 635 "StatisticsModule.cs"
#line 635 "StatisticsModule.cs"
                    float* csharp2cuda_temp_56 = &(left_total);
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_58 = (left_distances)[index];
                    (*(csharp2cuda_temp_56) = __fadd_rn(csharp2cuda_temp_57, csharp2cuda_temp_58));
#line 634 "StatisticsModule.cs"
                    int* csharp2cuda_temp_55 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                }
            }
#line 636 "StatisticsModule.cs"
#line 636 "StatisticsModule.cs"
            float* csharp2cuda_temp_59 = &(left_total);
#line 636 "StatisticsModule.cs"
            float csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
            (*(csharp2cuda_temp_59) = __fdiv_rn(csharp2cuda_temp_60, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 637 "StatisticsModule.cs"
#line 637 "StatisticsModule.cs"
            float* csharp2cuda_temp_61 = &((output)->scalar_value);
            (*(csharp2cuda_temp_61) = left_total);
        }
#line 639 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 640 "StatisticsModule.cs"
        {
#line 641 "StatisticsModule.cs"
            {
#line 641 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 642 "StatisticsModule.cs"
#line 642 "StatisticsModule.cs"
                    float* csharp2cuda_temp_63 = &(right_total);
#line 642 "StatisticsModule.cs"
                    float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 642 "StatisticsModule.cs"
                    float csharp2cuda_temp_65 = (right_distances)[index];
                    (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 641 "StatisticsModule.cs"
                    int* csharp2cuda_temp_62 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
                }
            }
#line 643 "StatisticsModule.cs"
#line 643 "StatisticsModule.cs"
            float* csharp2cuda_temp_66 = &(right_total);
#line 643 "StatisticsModule.cs"
            float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
            (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 645 "StatisticsModule.cs"
        __syncthreads();
#line 646 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 647 "StatisticsModule.cs"
        {
#line 647 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 648 "StatisticsModule.cs"
                {
#line 648 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 649 "StatisticsModule.cs"
#line 649 "StatisticsModule.cs"
                        float* csharp2cuda_temp_71 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 649 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 650 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 650 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), left_mean)));
#line 648 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                    }
                }
#line 647 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 647 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
            }
        }
#line 651 "StatisticsModule.cs"
        __syncthreads();
#line 652 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 653 "StatisticsModule.cs"
#line 653 "StatisticsModule.cs"
            float* csharp2cuda_temp_75 = &((output)->scalar_value);
            (*(csharp2cuda_temp_75) = right_total);
        }
#line 654 "StatisticsModule.cs"
        {
#line 654 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 655 "StatisticsModule.cs"
                {
#line 656 "StatisticsModule.cs"
#line 656 "StatisticsModule.cs"
                    float* csharp2cuda_temp_78 = &((row_means)[row]);
                    (*(csharp2cuda_temp_78) = 0.0f);
#line 657 "StatisticsModule.cs"
                    {
#line 657 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 658 "StatisticsModule.cs"
#line 658 "StatisticsModule.cs"
                            float* csharp2cuda_temp_80 = &((row_means)[row]);
#line 658 "StatisticsModule.cs"
                            float csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
#line 658 "StatisticsModule.cs"
                            float csharp2cuda_temp_82 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_80) = __fadd_rn(csharp2cuda_temp_81, csharp2cuda_temp_82));
#line 657 "StatisticsModule.cs"
                            int* csharp2cuda_temp_79 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_79));
                        }
                    }
#line 659 "StatisticsModule.cs"
#line 659 "StatisticsModule.cs"
                    float* csharp2cuda_temp_83 = &((row_means)[row]);
#line 659 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = *(csharp2cuda_temp_83);
                    (*(csharp2cuda_temp_83) = __fdiv_rn(csharp2cuda_temp_84, ((float)(distance_count))));
                }
#line 654 "StatisticsModule.cs"
                int* csharp2cuda_temp_76 = &(row);
#line 654 "StatisticsModule.cs"
                int csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                (*(csharp2cuda_temp_76) = csharp2cuda_i32_add(csharp2cuda_temp_77, blockDim.x));
            }
        }
#line 661 "StatisticsModule.cs"
        __syncthreads();
#line 662 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 663 "StatisticsModule.cs"
        {
#line 663 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 664 "StatisticsModule.cs"
                {
#line 664 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 665 "StatisticsModule.cs"
#line 665 "StatisticsModule.cs"
                        float* csharp2cuda_temp_88 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 665 "StatisticsModule.cs"
                        float csharp2cuda_temp_89 = *(csharp2cuda_temp_88);
#line 666 "StatisticsModule.cs"
                        float csharp2cuda_temp_90 = (row_means)[row];
#line 666 "StatisticsModule.cs"
                        float csharp2cuda_temp_91 = (row_means)[column];
                        (*(csharp2cuda_temp_88) = __fsub_rn(csharp2cuda_temp_89, __fsub_rn(__fadd_rn(csharp2cuda_temp_90, csharp2cuda_temp_91), right_mean)));
#line 664 "StatisticsModule.cs"
                        int* csharp2cuda_temp_87 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_87));
                    }
                }
#line 663 "StatisticsModule.cs"
                int* csharp2cuda_temp_85 = &(row);
#line 663 "StatisticsModule.cs"
                int csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
                (*(csharp2cuda_temp_85) = csharp2cuda_i32_add(csharp2cuda_temp_86, blockDim.x));
            }
        }
#line 667 "StatisticsModule.cs"
        __syncthreads();
#line 668 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 669 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 670 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 671 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 672 "StatisticsModule.cs"
            {
#line 672 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 673 "StatisticsModule.cs"
#line 673 "StatisticsModule.cs"
                    float* csharp2cuda_temp_93 = &(covariance_moment);
#line 673 "StatisticsModule.cs"
                    float csharp2cuda_temp_94 = *(csharp2cuda_temp_93);
#line 673 "StatisticsModule.cs"
                    float csharp2cuda_temp_95 = (left_distances)[index];
#line 673 "StatisticsModule.cs"
                    float csharp2cuda_temp_96 = (right_distances)[index];
                    (*(csharp2cuda_temp_93) = __fadd_rn(csharp2cuda_temp_94, __fmul_rn(csharp2cuda_temp_95, csharp2cuda_temp_96)));
#line 672 "StatisticsModule.cs"
                    int* csharp2cuda_temp_92 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_92));
                }
            }
        }
#line 674 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 675 "StatisticsModule.cs"
            {
#line 675 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 676 "StatisticsModule.cs"
#line 676 "StatisticsModule.cs"
                    float* csharp2cuda_temp_98 = &(left_moment);
#line 676 "StatisticsModule.cs"
                    float csharp2cuda_temp_99 = *(csharp2cuda_temp_98);
#line 676 "StatisticsModule.cs"
                    float csharp2cuda_temp_100 = (left_distances)[index];
#line 676 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = (left_distances)[index];
                    (*(csharp2cuda_temp_98) = __fadd_rn(csharp2cuda_temp_99, __fmul_rn(csharp2cuda_temp_100, csharp2cuda_temp_101)));
#line 675 "StatisticsModule.cs"
                    int* csharp2cuda_temp_97 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
                }
            }
        }
#line 677 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 678 "StatisticsModule.cs"
            {
#line 678 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 679 "StatisticsModule.cs"
#line 679 "StatisticsModule.cs"
                    float* csharp2cuda_temp_103 = &(right_moment);
#line 679 "StatisticsModule.cs"
                    float csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
#line 679 "StatisticsModule.cs"
                    float csharp2cuda_temp_105 = (right_distances)[index];
#line 679 "StatisticsModule.cs"
                    float csharp2cuda_temp_106 = (right_distances)[index];
                    (*(csharp2cuda_temp_103) = __fadd_rn(csharp2cuda_temp_104, __fmul_rn(csharp2cuda_temp_105, csharp2cuda_temp_106)));
#line 678 "StatisticsModule.cs"
                    int* csharp2cuda_temp_102 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
                }
            }
        }
#line 680 "StatisticsModule.cs"
        __syncthreads();
#line 681 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 682 "StatisticsModule.cs"
#line 682 "StatisticsModule.cs"
            float* csharp2cuda_temp_107 = &((scratch)[0]);
            (*(csharp2cuda_temp_107) = covariance_moment);
        }
#line 683 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 684 "StatisticsModule.cs"
#line 684 "StatisticsModule.cs"
            float* csharp2cuda_temp_108 = &((scratch)[1]);
            (*(csharp2cuda_temp_108) = left_moment);
        }
#line 685 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 686 "StatisticsModule.cs"
#line 686 "StatisticsModule.cs"
            float* csharp2cuda_temp_109 = &((scratch)[2]);
            (*(csharp2cuda_temp_109) = right_moment);
        }
#line 687 "StatisticsModule.cs"
        __syncthreads();
    }
#line 690 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 691 "StatisticsModule.cs"
    {
#line 692 "StatisticsModule.cs"
        switch (opcode)
        {
#line 694 "StatisticsModule.cs"
            case 0:
#line 695 "StatisticsModule.cs"
                {
#line 696 "StatisticsModule.cs"
                    int lag = 0;
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
                    float csharp2cuda_temp_110 = (second)->scalar_value;
#line 697 "StatisticsModule.cs"
                    int* csharp2cuda_temp_111 = &(lag);
#line 697 "StatisticsModule.cs"
                    bool csharp2cuda_temp_112 = mathblocks_sequence_positive_integer(csharp2cuda_temp_110, csharp2cuda_temp_111);
#line 697 "StatisticsModule.cs"
                    bool csharp2cuda_temp_113;
#line 697 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_112))))
                    {
#line 697 "StatisticsModule.cs"
                        int csharp2cuda_temp_114 = (first)->count;
#line 697 "StatisticsModule.cs"
                        csharp2cuda_temp_113 = ((lag) >= (csharp2cuda_temp_114));
                    }
                    else
                    {
#line 697 "StatisticsModule.cs"
                        csharp2cuda_temp_113 = true;
                    }
                    if (csharp2cuda_temp_113)
#line 698 "StatisticsModule.cs"
                    {
#line 699 "StatisticsModule.cs"
#line 699 "StatisticsModule.cs"
                        int* csharp2cuda_temp_115 = &((output)->valid);
                        (*(csharp2cuda_temp_115) = 0);
#line 700 "StatisticsModule.cs"
                        break;
                    }
#line 702 "StatisticsModule.cs"
                    int csharp2cuda_temp_116 = (first)->count;
#line 702 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_116, lag);
#line 703 "StatisticsModule.cs"
#line 703 "StatisticsModule.cs"
                    float* csharp2cuda_temp_117 = &((output)->scalar_value);
#line 703 "StatisticsModule.cs"
                    float csharp2cuda_temp_118 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_117) = csharp2cuda_temp_118);
#line 704 "StatisticsModule.cs"
                    break;
                }
#line 706 "StatisticsModule.cs"
            case 1:
            case 18:
#line 708 "StatisticsModule.cs"
#line 710 "StatisticsModule.cs"
                int csharp2cuda_temp_119 = (first)->count;
#line 711 "StatisticsModule.cs"
                float csharp2cuda_temp_120 = (second)->scalar_value;
#line 713 "StatisticsModule.cs"
                float* csharp2cuda_temp_121 = &((output)->scalar_value);
#line 708 "StatisticsModule.cs"
                bool csharp2cuda_temp_122 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_119, csharp2cuda_temp_120, ((opcode) == (1)), csharp2cuda_temp_121);
                if ((!(csharp2cuda_temp_122)))
                {
#line 714 "StatisticsModule.cs"
#line 714 "StatisticsModule.cs"
                    int* csharp2cuda_temp_123 = &((output)->valid);
                    (*(csharp2cuda_temp_123) = 0);
                }
#line 715 "StatisticsModule.cs"
                break;
#line 716 "StatisticsModule.cs"
            case 2:
#line 717 "StatisticsModule.cs"
                {
#line 718 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 719 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 720 "StatisticsModule.cs"
                    mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 721 "StatisticsModule.cs"
#line 721 "StatisticsModule.cs"
                    bool csharp2cuda_temp_124;
#line 721 "StatisticsModule.cs"
                    if (!(((rows) <= (0))))
                    {
#line 721 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = ((columns) <= (0));
                    }
                    else
                    {
#line 721 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = true;
                    }
#line 721 "StatisticsModule.cs"
                    bool csharp2cuda_temp_125;
#line 721 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_124))
                    {
#line 721 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 721 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = true;
                    }
                    if (csharp2cuda_temp_125)
#line 722 "StatisticsModule.cs"
                    {
#line 723 "StatisticsModule.cs"
#line 723 "StatisticsModule.cs"
                        int* csharp2cuda_temp_126 = &((output)->valid);
                        (*(csharp2cuda_temp_126) = 0);
#line 724 "StatisticsModule.cs"
                        break;
                    }
#line 726 "StatisticsModule.cs"
                    {
#line 726 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 727 "StatisticsModule.cs"
                            {
#line 728 "StatisticsModule.cs"
#line 728 "StatisticsModule.cs"
                                float* csharp2cuda_temp_128 = &((scratch)[column]);
                                (*(csharp2cuda_temp_128) = 0.0f);
#line 729 "StatisticsModule.cs"
                                {
#line 729 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 730 "StatisticsModule.cs"
#line 730 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_130 = &((scratch)[column]);
#line 730 "StatisticsModule.cs"
                                        float csharp2cuda_temp_131 = *(csharp2cuda_temp_130);
#line 730 "StatisticsModule.cs"
                                        float csharp2cuda_temp_132 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 730 "StatisticsModule.cs"
                                        float csharp2cuda_temp_133 = __fdiv_rn(csharp2cuda_temp_132, ((float)(rows)));
                                        (*(csharp2cuda_temp_130) = __fadd_rn(csharp2cuda_temp_131, csharp2cuda_temp_133));
#line 729 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_129 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
                                    }
                                }
                            }
#line 726 "StatisticsModule.cs"
                            int* csharp2cuda_temp_127 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
                        }
                    }
#line 732 "StatisticsModule.cs"
                    {
#line 732 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 733 "StatisticsModule.cs"
                            {
#line 734 "StatisticsModule.cs"
                                {
#line 734 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 735 "StatisticsModule.cs"
                                        {
#line 736 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 737 "StatisticsModule.cs"
                                            {
#line 737 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 738 "StatisticsModule.cs"
                                                    {
#line 739 "StatisticsModule.cs"
#line 739 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_137 = &(sum);
#line 739 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
#line 739 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_139 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 739 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_140 = (scratch)[left];
#line 740 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_141 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 740 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_142 = (scratch)[right];
                                                        (*(csharp2cuda_temp_137) = __fadd_rn(csharp2cuda_temp_138, __fmul_rn(__fsub_rn(csharp2cuda_temp_139, csharp2cuda_temp_140), __fsub_rn(csharp2cuda_temp_141, csharp2cuda_temp_142))));
                                                    }
#line 737 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_136 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                                }
                                            }
#line 742 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 743 "StatisticsModule.cs"
#line 743 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_143 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_143) = covariance);
#line 744 "StatisticsModule.cs"
#line 744 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_144 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_144) = covariance);
#line 745 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 745 "StatisticsModule.cs"
#line 745 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_145 = &((output)->valid);
                                                (*(csharp2cuda_temp_145) = 0);
                                            }
                                        }
#line 734 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_135 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
                                    }
                                }
                            }
#line 732 "StatisticsModule.cs"
                            int* csharp2cuda_temp_134 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 748 "StatisticsModule.cs"
                    break;
                }
#line 750 "StatisticsModule.cs"
            case 3:
#line 751 "StatisticsModule.cs"
                {
#line 752 "StatisticsModule.cs"
                    int count = (first)->count;
#line 753 "StatisticsModule.cs"
#line 753 "StatisticsModule.cs"
                    bool csharp2cuda_temp_146;
#line 753 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 753 "StatisticsModule.cs"
                        int csharp2cuda_temp_147 = (second)->count;
#line 753 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = ((count) != (csharp2cuda_temp_147));
                    }
                    else
                    {
#line 753 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = true;
                    }
#line 753 "StatisticsModule.cs"
                    bool csharp2cuda_temp_148;
#line 753 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_146))
                    {
#line 753 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 753 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = true;
                    }
                    if (csharp2cuda_temp_148)
#line 754 "StatisticsModule.cs"
                    {
#line 755 "StatisticsModule.cs"
#line 755 "StatisticsModule.cs"
                        int* csharp2cuda_temp_149 = &((output)->valid);
                        (*(csharp2cuda_temp_149) = 0);
#line 756 "StatisticsModule.cs"
                        break;
                    }
#line 758 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 759 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 760 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 761 "StatisticsModule.cs"
#line 761 "StatisticsModule.cs"
                    float* csharp2cuda_temp_150 = &(covariance_square);
#line 761 "StatisticsModule.cs"
                    float csharp2cuda_temp_151 = *(csharp2cuda_temp_150);
                    (*(csharp2cuda_temp_150) = __fdiv_rn(csharp2cuda_temp_151, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 762 "StatisticsModule.cs"
#line 762 "StatisticsModule.cs"
                    float* csharp2cuda_temp_152 = &(left_variance_square);
#line 762 "StatisticsModule.cs"
                    float csharp2cuda_temp_153 = *(csharp2cuda_temp_152);
                    (*(csharp2cuda_temp_152) = __fdiv_rn(csharp2cuda_temp_153, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 763 "StatisticsModule.cs"
#line 763 "StatisticsModule.cs"
                    float* csharp2cuda_temp_154 = &(right_variance_square);
#line 763 "StatisticsModule.cs"
                    float csharp2cuda_temp_155 = *(csharp2cuda_temp_154);
                    (*(csharp2cuda_temp_154) = __fdiv_rn(csharp2cuda_temp_155, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 764 "StatisticsModule.cs"
#line 764 "StatisticsModule.cs"
                    float* csharp2cuda_temp_156 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_156) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 766 "StatisticsModule.cs"
                    break;
                }
#line 768 "StatisticsModule.cs"
            case 4:
#line 769 "StatisticsModule.cs"
                {
#line 770 "StatisticsModule.cs"
#line 770 "StatisticsModule.cs"
                    int csharp2cuda_temp_157 = (second)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_157, 1));
#line 771 "StatisticsModule.cs"
                    {
#line 771 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 771 "StatisticsModule.cs"
                            int csharp2cuda_temp_159 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_159))))
                                break;
#line 772 "StatisticsModule.cs"
                            {
#line 773 "StatisticsModule.cs"
#line 773 "StatisticsModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 773 "StatisticsModule.cs"
                                float csharp2cuda_temp_161 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_160) <= (csharp2cuda_temp_161)))
#line 774 "StatisticsModule.cs"
                                {
#line 775 "StatisticsModule.cs"
#line 775 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_162 = &((output)->valid);
                                    (*(csharp2cuda_temp_162) = 0);
#line 776 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 771 "StatisticsModule.cs"
                            int* csharp2cuda_temp_158 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                        }
                    }
#line 779 "StatisticsModule.cs"
                    {
#line 779 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 779 "StatisticsModule.cs"
                            bool csharp2cuda_temp_164 = (output)->valid;
#line 779 "StatisticsModule.cs"
                            bool csharp2cuda_temp_165;
#line 779 "StatisticsModule.cs"
                            if (csharp2cuda_temp_164)
                            {
#line 779 "StatisticsModule.cs"
                                int csharp2cuda_temp_166 = (output)->count;
#line 779 "StatisticsModule.cs"
                                csharp2cuda_temp_165 = ((index) < (csharp2cuda_temp_166));
                            }
                            else
                            {
#line 779 "StatisticsModule.cs"
                                csharp2cuda_temp_165 = false;
                            }
                            if (!(csharp2cuda_temp_165))
                                break;
#line 780 "StatisticsModule.cs"
#line 780 "StatisticsModule.cs"
                            float* csharp2cuda_temp_167 = &((result)[index]);
                            (*(csharp2cuda_temp_167) = 0.0f);
#line 779 "StatisticsModule.cs"
                            int* csharp2cuda_temp_163 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_163));
                        }
                    }
#line 781 "StatisticsModule.cs"
                    {
#line 781 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 781 "StatisticsModule.cs"
                            bool csharp2cuda_temp_169 = (output)->valid;
#line 781 "StatisticsModule.cs"
                            bool csharp2cuda_temp_170;
#line 781 "StatisticsModule.cs"
                            if (csharp2cuda_temp_169)
                            {
#line 781 "StatisticsModule.cs"
                                int csharp2cuda_temp_171 = (first)->count;
#line 781 "StatisticsModule.cs"
                                csharp2cuda_temp_170 = ((value_index) < (csharp2cuda_temp_171));
                            }
                            else
                            {
#line 781 "StatisticsModule.cs"
                                csharp2cuda_temp_170 = false;
                            }
                            if (!(csharp2cuda_temp_170))
                                break;
#line 782 "StatisticsModule.cs"
                            {
#line 783 "StatisticsModule.cs"
                                int lower = 0;
#line 784 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 785 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 786 "StatisticsModule.cs"
                                    {
#line 787 "StatisticsModule.cs"
                                        int csharp2cuda_temp_172 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 787 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_172);
#line 788 "StatisticsModule.cs"
#line 788 "StatisticsModule.cs"
                                        float csharp2cuda_temp_173 = (a)[value_index];
#line 788 "StatisticsModule.cs"
                                        float csharp2cuda_temp_174 = (b)[middle];
                                        if (((csharp2cuda_temp_173) <= (csharp2cuda_temp_174)))
                                        {
#line 789 "StatisticsModule.cs"
#line 789 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_175 = &(upper);
                                            (*(csharp2cuda_temp_175) = middle);
                                        }
                                        else
                                        {
#line 791 "StatisticsModule.cs"
#line 791 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_176 = &(lower);
                                            (*(csharp2cuda_temp_176) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 793 "StatisticsModule.cs"
#line 793 "StatisticsModule.cs"
                                float* csharp2cuda_temp_177 = &((result)[lower]);
#line 793 "StatisticsModule.cs"
                                float csharp2cuda_temp_178 = *(csharp2cuda_temp_177);
                                (*(csharp2cuda_temp_177) = __fadd_rn(csharp2cuda_temp_178, 1.0f));
                            }
#line 781 "StatisticsModule.cs"
                            int* csharp2cuda_temp_168 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_168));
                        }
                    }
#line 795 "StatisticsModule.cs"
                    break;
                }
#line 797 "StatisticsModule.cs"
            case 5:
#line 798 "StatisticsModule.cs"
                {
#line 799 "StatisticsModule.cs"
#line 799 "StatisticsModule.cs"
                    int csharp2cuda_temp_179 = (first)->count;
#line 799 "StatisticsModule.cs"
                    bool csharp2cuda_temp_180;
#line 799 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_179) <= (0))))
                    {
#line 799 "StatisticsModule.cs"
                        csharp2cuda_temp_180 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 799 "StatisticsModule.cs"
                        csharp2cuda_temp_180 = true;
                    }
                    if (csharp2cuda_temp_180)
#line 800 "StatisticsModule.cs"
                    {
#line 801 "StatisticsModule.cs"
#line 801 "StatisticsModule.cs"
                        int* csharp2cuda_temp_181 = &((output)->valid);
                        (*(csharp2cuda_temp_181) = 0);
#line 802 "StatisticsModule.cs"
                        break;
                    }
#line 804 "StatisticsModule.cs"
#line 804 "StatisticsModule.cs"
                    int csharp2cuda_temp_182 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_182, scratch, false);
#line 805 "StatisticsModule.cs"
#line 805 "StatisticsModule.cs"
                    float* csharp2cuda_temp_183 = &((output)->scalar_value);
#line 806 "StatisticsModule.cs"
                    int csharp2cuda_temp_184 = (first)->count;
#line 806 "StatisticsModule.cs"
                    float csharp2cuda_temp_185 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_184, 0.75f);
#line 807 "StatisticsModule.cs"
                    int csharp2cuda_temp_186 = (first)->count;
#line 807 "StatisticsModule.cs"
                    float csharp2cuda_temp_187 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_186, 0.25f);
                    (*(csharp2cuda_temp_183) = __fsub_rn(csharp2cuda_temp_185, csharp2cuda_temp_187));
#line 808 "StatisticsModule.cs"
                    break;
                }
#line 810 "StatisticsModule.cs"
            case 6:
#line 811 "StatisticsModule.cs"
                {
#line 812 "StatisticsModule.cs"
#line 812 "StatisticsModule.cs"
                    int csharp2cuda_temp_188 = (first)->count;
#line 812 "StatisticsModule.cs"
                    int csharp2cuda_temp_189 = (second)->count;
#line 812 "StatisticsModule.cs"
                    bool csharp2cuda_temp_190;
#line 812 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_188) != (csharp2cuda_temp_189))))
                    {
#line 812 "StatisticsModule.cs"
                        int csharp2cuda_temp_191 = (first)->count;
#line 812 "StatisticsModule.cs"
                        bool csharp2cuda_temp_192;
#line 812 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_191) > (24)))
                        {
#line 812 "StatisticsModule.cs"
                            csharp2cuda_temp_192 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 812 "StatisticsModule.cs"
                            csharp2cuda_temp_192 = false;
                        }
#line 812 "StatisticsModule.cs"
                        csharp2cuda_temp_190 = csharp2cuda_temp_192;
                    }
                    else
                    {
#line 812 "StatisticsModule.cs"
                        csharp2cuda_temp_190 = true;
                    }
                    if (csharp2cuda_temp_190)
#line 813 "StatisticsModule.cs"
                    {
#line 814 "StatisticsModule.cs"
#line 814 "StatisticsModule.cs"
                        int* csharp2cuda_temp_193 = &((output)->valid);
                        (*(csharp2cuda_temp_193) = 0);
#line 815 "StatisticsModule.cs"
                        break;
                    }
#line 817 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 818 "StatisticsModule.cs"
                    {
#line 818 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 818 "StatisticsModule.cs"
                            int csharp2cuda_temp_195 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_195))))
                                break;
#line 819 "StatisticsModule.cs"
#line 819 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_196 = &(finite_operands);
#line 819 "StatisticsModule.cs"
                            bool csharp2cuda_temp_197;
#line 819 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 819 "StatisticsModule.cs"
                                float csharp2cuda_temp_198 = (a)[index];
#line 819 "StatisticsModule.cs"
                                csharp2cuda_temp_197 = isfinite(csharp2cuda_temp_198);
                            }
                            else
                            {
#line 819 "StatisticsModule.cs"
                                csharp2cuda_temp_197 = false;
                            }
#line 819 "StatisticsModule.cs"
                            bool csharp2cuda_temp_199;
#line 819 "StatisticsModule.cs"
                            if (csharp2cuda_temp_197)
                            {
#line 819 "StatisticsModule.cs"
                                float csharp2cuda_temp_200 = (b)[index];
#line 819 "StatisticsModule.cs"
                                csharp2cuda_temp_199 = isfinite(csharp2cuda_temp_200);
                            }
                            else
                            {
#line 819 "StatisticsModule.cs"
                                csharp2cuda_temp_199 = false;
                            }
                            (*(csharp2cuda_temp_196) = csharp2cuda_temp_199);
#line 818 "StatisticsModule.cs"
                            int* csharp2cuda_temp_194 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_194));
                        }
                    }
#line 820 "StatisticsModule.cs"
#line 820 "StatisticsModule.cs"
                    bool csharp2cuda_temp_201;
#line 820 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 821 "StatisticsModule.cs"
                        int csharp2cuda_temp_202 = (first)->count;
#line 821 "StatisticsModule.cs"
                        float* csharp2cuda_temp_203 = &((output)->scalar_value);
#line 821 "StatisticsModule.cs"
                        bool csharp2cuda_temp_204 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_202, scratch, 1, csharp2cuda_temp_203);
#line 820 "StatisticsModule.cs"
                        csharp2cuda_temp_201 = (!(csharp2cuda_temp_204));
                    }
                    else
                    {
#line 820 "StatisticsModule.cs"
                        csharp2cuda_temp_201 = true;
                    }
                    if (csharp2cuda_temp_201)
                    {
#line 822 "StatisticsModule.cs"
#line 822 "StatisticsModule.cs"
                        int* csharp2cuda_temp_205 = &((output)->valid);
                        (*(csharp2cuda_temp_205) = 0);
                    }
#line 823 "StatisticsModule.cs"
                    break;
                }
#line 825 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 831 "StatisticsModule.cs"
                {
#line 832 "StatisticsModule.cs"
#line 832 "StatisticsModule.cs"
                    int csharp2cuda_temp_206 = (first)->count;
#line 832 "StatisticsModule.cs"
                    bool csharp2cuda_temp_207;
#line 832 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_206) <= (0))))
                    {
#line 832 "StatisticsModule.cs"
                        int csharp2cuda_temp_208 = (first)->count;
#line 832 "StatisticsModule.cs"
                        int csharp2cuda_temp_209 = (second)->count;
#line 832 "StatisticsModule.cs"
                        csharp2cuda_temp_207 = ((csharp2cuda_temp_208) != (csharp2cuda_temp_209));
                    }
                    else
                    {
#line 832 "StatisticsModule.cs"
                        csharp2cuda_temp_207 = true;
                    }
                    if (csharp2cuda_temp_207)
#line 833 "StatisticsModule.cs"
                    {
#line 834 "StatisticsModule.cs"
#line 834 "StatisticsModule.cs"
                        int* csharp2cuda_temp_210 = &((output)->valid);
                        (*(csharp2cuda_temp_210) = 0);
#line 835 "StatisticsModule.cs"
                        break;
                    }
#line 837 "StatisticsModule.cs"
                    int csharp2cuda_temp_211 = (first)->count;
#line 837 "StatisticsModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_211);
#line 838 "StatisticsModule.cs"
#line 838 "StatisticsModule.cs"
                    bool csharp2cuda_temp_212;
#line 838 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = ((opcode) == (20));
                    }
                    else
                    {
#line 838 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = true;
                    }
                    if (csharp2cuda_temp_212)
#line 839 "StatisticsModule.cs"
                    {
#line 840 "StatisticsModule.cs"
#line 840 "StatisticsModule.cs"
                        float* csharp2cuda_temp_213 = &((output)->scalar_value);
#line 840 "StatisticsModule.cs"
                        float csharp2cuda_temp_214;
#line 840 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 840 "StatisticsModule.cs"
                            csharp2cuda_temp_214 = covariance;
                        }
                        else
                        {
#line 842 "StatisticsModule.cs"
                            int csharp2cuda_temp_215 = (first)->count;
#line 842 "StatisticsModule.cs"
                            int csharp2cuda_temp_216 = (first)->count;
#line 840 "StatisticsModule.cs"
                            csharp2cuda_temp_214 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_215))), __fsub_rn(((float)(csharp2cuda_temp_216)), 1.0f));
                        }
                        (*(csharp2cuda_temp_213) = csharp2cuda_temp_214);
                    }
                    else
                    {
#line 844 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 845 "StatisticsModule.cs"
                        {
#line 846 "StatisticsModule.cs"
#line 846 "StatisticsModule.cs"
                            float* csharp2cuda_temp_217 = &((output)->scalar_value);
#line 847 "StatisticsModule.cs"
                            int csharp2cuda_temp_218 = (first)->count;
#line 847 "StatisticsModule.cs"
                            float csharp2cuda_temp_219 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_218);
                            (*(csharp2cuda_temp_217) = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_219));
                        }
                        else
                        {
#line 849 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 850 "StatisticsModule.cs"
                            {
#line 852 "StatisticsModule.cs"
                                int csharp2cuda_temp_220 = (first)->count;
#line 852 "StatisticsModule.cs"
                                float csharp2cuda_temp_221 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_220);
#line 851 "StatisticsModule.cs"
                                float slope = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_221);
#line 853 "StatisticsModule.cs"
#line 853 "StatisticsModule.cs"
                                float* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 853 "StatisticsModule.cs"
                                int csharp2cuda_temp_223 = (first)->count;
#line 853 "StatisticsModule.cs"
                                float csharp2cuda_temp_224 = mathblocks_statistics_mean(b, csharp2cuda_temp_223);
#line 854 "StatisticsModule.cs"
                                int csharp2cuda_temp_225 = (first)->count;
#line 854 "StatisticsModule.cs"
                                float csharp2cuda_temp_226 = mathblocks_statistics_mean(a, csharp2cuda_temp_225);
                                (*(csharp2cuda_temp_222) = __fsub_rn(csharp2cuda_temp_224, __fmul_rn(slope, csharp2cuda_temp_226)));
                            }
                            else
#line 857 "StatisticsModule.cs"
                            {
#line 860 "StatisticsModule.cs"
                                int csharp2cuda_temp_227 = (first)->count;
#line 860 "StatisticsModule.cs"
                                float csharp2cuda_temp_228 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_227);
#line 861 "StatisticsModule.cs"
                                int csharp2cuda_temp_229 = (first)->count;
#line 861 "StatisticsModule.cs"
                                float csharp2cuda_temp_230 = mathblocks_statistics_population_variance(b, csharp2cuda_temp_229);
#line 858 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_correlation_value(covariance, csharp2cuda_temp_228, csharp2cuda_temp_230);
#line 862 "StatisticsModule.cs"
#line 862 "StatisticsModule.cs"
                                float* csharp2cuda_temp_231 = &((output)->scalar_value);
#line 862 "StatisticsModule.cs"
                                float csharp2cuda_temp_232;
#line 862 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 862 "StatisticsModule.cs"
                                    csharp2cuda_temp_232 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 862 "StatisticsModule.cs"
                                    csharp2cuda_temp_232 = correlation;
                                }
                                (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
                            }
                        }
                    }
#line 864 "StatisticsModule.cs"
                    break;
                }
#line 866 "StatisticsModule.cs"
            case 10:
#line 867 "StatisticsModule.cs"
                {
#line 868 "StatisticsModule.cs"
#line 868 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 868 "StatisticsModule.cs"
                    bool csharp2cuda_temp_234;
#line 868 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_233) <= (0))))
                    {
#line 868 "StatisticsModule.cs"
                        csharp2cuda_temp_234 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 868 "StatisticsModule.cs"
                        csharp2cuda_temp_234 = true;
                    }
                    if (csharp2cuda_temp_234)
#line 869 "StatisticsModule.cs"
                    {
#line 870 "StatisticsModule.cs"
#line 870 "StatisticsModule.cs"
                        int* csharp2cuda_temp_235 = &((output)->valid);
                        (*(csharp2cuda_temp_235) = 0);
#line 871 "StatisticsModule.cs"
                        break;
                    }
#line 873 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 874 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 874 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_236);
#line 875 "StatisticsModule.cs"
#line 875 "StatisticsModule.cs"
                    int csharp2cuda_temp_237 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_237, sorted, false);
#line 876 "StatisticsModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
#line 876 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_238, 0.5f);
#line 877 "StatisticsModule.cs"
                    {
#line 877 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 877 "StatisticsModule.cs"
                            int csharp2cuda_temp_240 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_240))))
                                break;
#line 878 "StatisticsModule.cs"
#line 878 "StatisticsModule.cs"
                            float* csharp2cuda_temp_241 = &((deviations)[index]);
#line 878 "StatisticsModule.cs"
                            float csharp2cuda_temp_242 = (a)[index];
                            (*(csharp2cuda_temp_241) = fabsf(__fsub_rn(csharp2cuda_temp_242, median)));
#line 877 "StatisticsModule.cs"
                            int* csharp2cuda_temp_239 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_239));
                        }
                    }
#line 879 "StatisticsModule.cs"
#line 879 "StatisticsModule.cs"
                    int csharp2cuda_temp_243 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_243, sorted, false);
#line 880 "StatisticsModule.cs"
#line 880 "StatisticsModule.cs"
                    float* csharp2cuda_temp_244 = &((output)->scalar_value);
#line 880 "StatisticsModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
#line 880 "StatisticsModule.cs"
                    float csharp2cuda_temp_246 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_245, 0.5f);
                    (*(csharp2cuda_temp_244) = csharp2cuda_temp_246);
#line 881 "StatisticsModule.cs"
                    break;
                }
#line 883 "StatisticsModule.cs"
            case 13:
            case 14:
#line 885 "StatisticsModule.cs"
#line 887 "StatisticsModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
#line 889 "StatisticsModule.cs"
                float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 885 "StatisticsModule.cs"
                bool csharp2cuda_temp_249 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_247, ((opcode) == (13)), csharp2cuda_temp_248);
                if ((!(csharp2cuda_temp_249)))
                {
#line 890 "StatisticsModule.cs"
#line 890 "StatisticsModule.cs"
                    int* csharp2cuda_temp_250 = &((output)->valid);
                    (*(csharp2cuda_temp_250) = 0);
                }
#line 891 "StatisticsModule.cs"
                break;
#line 892 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 896 "StatisticsModule.cs"
                {
#line 897 "StatisticsModule.cs"
#line 897 "StatisticsModule.cs"
                    int csharp2cuda_temp_251 = (first)->count;
                    if (((csharp2cuda_temp_251) <= (0)))
#line 898 "StatisticsModule.cs"
                    {
#line 899 "StatisticsModule.cs"
#line 899 "StatisticsModule.cs"
                        int* csharp2cuda_temp_252 = &((output)->valid);
                        (*(csharp2cuda_temp_252) = 0);
#line 900 "StatisticsModule.cs"
                        break;
                    }
#line 902 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (first)->count;
#line 902 "StatisticsModule.cs"
                    float variance = mathblocks_statistics_population_variance(a, csharp2cuda_temp_253);
#line 903 "StatisticsModule.cs"
#line 903 "StatisticsModule.cs"
                    bool csharp2cuda_temp_254;
#line 903 "StatisticsModule.cs"
                    if (!(((opcode) == (21))))
                    {
#line 903 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = ((opcode) == (22));
                    }
                    else
                    {
#line 903 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = true;
                    }
                    if (csharp2cuda_temp_254)
                    {
#line 904 "StatisticsModule.cs"
#line 904 "StatisticsModule.cs"
                        float* csharp2cuda_temp_255 = &(variance);
#line 904 "StatisticsModule.cs"
                        int csharp2cuda_temp_256 = (first)->count;
#line 904 "StatisticsModule.cs"
                        int csharp2cuda_temp_257 = (first)->count;
#line 904 "StatisticsModule.cs"
                        float csharp2cuda_temp_258 = __fdiv_rn(__fmul_rn(variance, ((float)(csharp2cuda_temp_256))), __fsub_rn(((float)(csharp2cuda_temp_257)), 1.0f));
                        (*(csharp2cuda_temp_255) = csharp2cuda_temp_258);
                    }
#line 905 "StatisticsModule.cs"
#line 905 "StatisticsModule.cs"
                    float* csharp2cuda_temp_259 = &((output)->scalar_value);
#line 905 "StatisticsModule.cs"
                    bool csharp2cuda_temp_260;
#line 905 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 905 "StatisticsModule.cs"
                        csharp2cuda_temp_260 = ((opcode) == (21));
                    }
                    else
                    {
#line 905 "StatisticsModule.cs"
                        csharp2cuda_temp_260 = true;
                    }
#line 905 "StatisticsModule.cs"
                    float csharp2cuda_temp_261;
#line 905 "StatisticsModule.cs"
                    if (csharp2cuda_temp_260)
                    {
#line 905 "StatisticsModule.cs"
                        csharp2cuda_temp_261 = mathblocks_square_root(variance);
                    }
                    else
                    {
#line 905 "StatisticsModule.cs"
                        csharp2cuda_temp_261 = variance;
                    }
                    (*(csharp2cuda_temp_259) = csharp2cuda_temp_261);
#line 908 "StatisticsModule.cs"
                    break;
                }
#line 910 "StatisticsModule.cs"
            case 17:
#line 911 "StatisticsModule.cs"
                {
#line 912 "StatisticsModule.cs"
#line 912 "StatisticsModule.cs"
                    int csharp2cuda_temp_262 = (first)->count;
#line 912 "StatisticsModule.cs"
                    bool csharp2cuda_temp_263;
#line 912 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_262) <= (0))))
                    {
#line 912 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 912 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = true;
                    }
                    if (csharp2cuda_temp_263)
#line 913 "StatisticsModule.cs"
                    {
#line 914 "StatisticsModule.cs"
#line 914 "StatisticsModule.cs"
                        int* csharp2cuda_temp_264 = &((output)->valid);
                        (*(csharp2cuda_temp_264) = 0);
#line 915 "StatisticsModule.cs"
                        break;
                    }
#line 917 "StatisticsModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 917 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_265, scratch);
#line 918 "StatisticsModule.cs"
#line 918 "StatisticsModule.cs"
                    float* csharp2cuda_temp_266 = &((output)->scalar_value);
#line 918 "StatisticsModule.cs"
                    float csharp2cuda_temp_267 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_266) = csharp2cuda_temp_267);
#line 919 "StatisticsModule.cs"
                    break;
                }
#line 921 "StatisticsModule.cs"
            case 19:
#line 922 "StatisticsModule.cs"
#line 922 "StatisticsModule.cs"
                float* csharp2cuda_temp_268 = &((output)->scalar_value);
#line 923 "StatisticsModule.cs"
                int csharp2cuda_temp_269 = (first)->count;
#line 923 "StatisticsModule.cs"
                int csharp2cuda_temp_270 = (first)->count;
#line 923 "StatisticsModule.cs"
                float csharp2cuda_temp_271 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_269), ((float)(csharp2cuda_temp_270)));
                (*(csharp2cuda_temp_268) = mathblocks_square_root(csharp2cuda_temp_271));
#line 924 "StatisticsModule.cs"
                break;
#line 925 "StatisticsModule.cs"
            case 23:
#line 926 "StatisticsModule.cs"
                {
#line 927 "StatisticsModule.cs"
#line 927 "StatisticsModule.cs"
                    int csharp2cuda_temp_272 = (first)->count;
#line 927 "StatisticsModule.cs"
                    bool csharp2cuda_temp_273;
#line 927 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_272) <= (0))))
                    {
#line 927 "StatisticsModule.cs"
                        int csharp2cuda_temp_274 = (first)->count;
#line 927 "StatisticsModule.cs"
                        int csharp2cuda_temp_275 = (second)->count;
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_273 = ((csharp2cuda_temp_274) != (csharp2cuda_temp_275));
                    }
                    else
                    {
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_273 = true;
                    }
#line 927 "StatisticsModule.cs"
                    bool csharp2cuda_temp_276;
#line 927 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_273))
                    {
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_276 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_276 = true;
                    }
                    if (csharp2cuda_temp_276)
#line 928 "StatisticsModule.cs"
                    {
#line 929 "StatisticsModule.cs"
#line 929 "StatisticsModule.cs"
                        int* csharp2cuda_temp_277 = &((output)->valid);
                        (*(csharp2cuda_temp_277) = 0);
#line 930 "StatisticsModule.cs"
                        break;
                    }
#line 933 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 934 "StatisticsModule.cs"
                    int csharp2cuda_temp_278 = (first)->count;
#line 934 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_278);
#line 935 "StatisticsModule.cs"
#line 935 "StatisticsModule.cs"
                    float* csharp2cuda_temp_279 = &((output)->scalar_value);
#line 938 "StatisticsModule.cs"
                    int csharp2cuda_temp_280 = (first)->count;
#line 935 "StatisticsModule.cs"
                    float csharp2cuda_temp_281 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_280);
                    (*(csharp2cuda_temp_279) = csharp2cuda_temp_281);
#line 939 "StatisticsModule.cs"
                    break;
                }
#line 941 "StatisticsModule.cs"
            case 24:
#line 942 "StatisticsModule.cs"
                {
#line 943 "StatisticsModule.cs"
#line 943 "StatisticsModule.cs"
                    int csharp2cuda_temp_282 = (first)->count;
#line 943 "StatisticsModule.cs"
                    int csharp2cuda_temp_283 = (second)->count;
#line 943 "StatisticsModule.cs"
                    bool csharp2cuda_temp_284;
#line 943 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_282) != (csharp2cuda_temp_283))))
                    {
#line 943 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 943 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = true;
                    }
                    if (csharp2cuda_temp_284)
#line 944 "StatisticsModule.cs"
                    {
#line 945 "StatisticsModule.cs"
#line 945 "StatisticsModule.cs"
                        int* csharp2cuda_temp_285 = &((output)->valid);
                        (*(csharp2cuda_temp_285) = 0);
#line 946 "StatisticsModule.cs"
                        break;
                    }
#line 948 "StatisticsModule.cs"
                    int csharp2cuda_temp_286 = (first)->count;
#line 948 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_286, scratch);
#line 949 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 950 "StatisticsModule.cs"
#line 950 "StatisticsModule.cs"
                        int* csharp2cuda_temp_287 = &((output)->valid);
                        (*(csharp2cuda_temp_287) = 0);
                    }
                    else
                    {
#line 952 "StatisticsModule.cs"
#line 952 "StatisticsModule.cs"
                        float* csharp2cuda_temp_288 = &((output)->scalar_value);
#line 952 "StatisticsModule.cs"
                        float csharp2cuda_temp_289 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_288) = csharp2cuda_temp_289);
                    }
#line 953 "StatisticsModule.cs"
                    break;
                }
#line 955 "StatisticsModule.cs"
            case 25:
            case 26:
#line 957 "StatisticsModule.cs"
#line 957 "StatisticsModule.cs"
                int csharp2cuda_temp_290 = (first)->count;
#line 957 "StatisticsModule.cs"
                int csharp2cuda_temp_291 = (second)->count;
#line 957 "StatisticsModule.cs"
                bool csharp2cuda_temp_292;
#line 957 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_290) != (csharp2cuda_temp_291))))
                {
#line 961 "StatisticsModule.cs"
                    int csharp2cuda_temp_293 = (first)->count;
#line 963 "StatisticsModule.cs"
                    float* csharp2cuda_temp_294 = &((output)->scalar_value);
#line 958 "StatisticsModule.cs"
                    bool csharp2cuda_temp_295 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_293, ((opcode) == (26)), csharp2cuda_temp_294);
#line 957 "StatisticsModule.cs"
                    csharp2cuda_temp_292 = (!(csharp2cuda_temp_295));
                }
                else
                {
#line 957 "StatisticsModule.cs"
                    csharp2cuda_temp_292 = true;
                }
                if (csharp2cuda_temp_292)
                {
#line 964 "StatisticsModule.cs"
#line 964 "StatisticsModule.cs"
                    int* csharp2cuda_temp_296 = &((output)->valid);
                    (*(csharp2cuda_temp_296) = 0);
                }
#line 965 "StatisticsModule.cs"
                break;
        }
#line 967 "StatisticsModule.cs"
#line 967 "StatisticsModule.cs"
        bool csharp2cuda_temp_297 = (output)->valid;
#line 967 "StatisticsModule.cs"
        bool csharp2cuda_temp_298;
#line 967 "StatisticsModule.cs"
        if (csharp2cuda_temp_297)
        {
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_298 = ((opcode) != (2));
        }
        else
        {
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_298 = false;
        }
#line 967 "StatisticsModule.cs"
        bool csharp2cuda_temp_299;
#line 967 "StatisticsModule.cs"
        if (csharp2cuda_temp_298)
        {
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_299 = ((opcode) != (4));
        }
        else
        {
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_299 = false;
        }
#line 967 "StatisticsModule.cs"
        bool csharp2cuda_temp_300;
#line 967 "StatisticsModule.cs"
        if (csharp2cuda_temp_299)
        {
#line 967 "StatisticsModule.cs"
            float csharp2cuda_temp_301 = (output)->scalar_value;
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_300 = (!(isfinite(csharp2cuda_temp_301)));
        }
        else
        {
#line 967 "StatisticsModule.cs"
            csharp2cuda_temp_300 = false;
        }
        if (csharp2cuda_temp_300)
        {
#line 968 "StatisticsModule.cs"
#line 968 "StatisticsModule.cs"
            int* csharp2cuda_temp_302 = &((output)->valid);
            (*(csharp2cuda_temp_302) = 0);
        }
    }
}

#line 106 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 111 "StatisticsModule.cs"
{
#line 112 "StatisticsModule.cs"
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
#line 113 "StatisticsModule.cs"
#line 113 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 113 "StatisticsModule.cs"
    if (!((!(isfinite(covariance_square)))))
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(isfinite(left_variance_square)));
    }
    else
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 113 "StatisticsModule.cs"
    bool csharp2cuda_temp_1;
#line 113 "StatisticsModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (!(isfinite(right_variance_square)));
    }
    else
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 113 "StatisticsModule.cs"
    bool csharp2cuda_temp_2;
#line 113 "StatisticsModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_2 = (!(isfinite(denominator)));
    }
    else
    {
#line 113 "StatisticsModule.cs"
        csharp2cuda_temp_2 = true;
    }
    if (csharp2cuda_temp_2)
    {
#line 115 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 116 "StatisticsModule.cs"
#line 116 "StatisticsModule.cs"
    float csharp2cuda_temp_3 = __fdiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_3);
}

#line 250 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 252 "StatisticsModule.cs"
{
#line 253 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 254 "StatisticsModule.cs"
    int run_start = 0;
#line 255 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 256 "StatisticsModule.cs"
    {
#line 256 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 257 "StatisticsModule.cs"
            {
#line 258 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 259 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 260 "StatisticsModule.cs"
                {
#line 261 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 262 "StatisticsModule.cs"
#line 262 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 262 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 262 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 263 "StatisticsModule.cs"
#line 263 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 264 "StatisticsModule.cs"
#line 264 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 256 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 267 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 268 "StatisticsModule.cs"
#line 268 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 348 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 356 "StatisticsModule.cs"
{
#line 357 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 358 "StatisticsModule.cs"
    {
#line 359 "StatisticsModule.cs"
#line 359 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 360 "StatisticsModule.cs"
        return false;
    }
#line 362 "StatisticsModule.cs"
    if (((count) <= (24)))
#line 363 "StatisticsModule.cs"
    {
#line 364 "StatisticsModule.cs"
        long long concordant_small = ((long long)(0));
#line 365 "StatisticsModule.cs"
        long long discordant_small = ((long long)(0));
#line 366 "StatisticsModule.cs"
        long long left_ties_small = ((long long)(0));
#line 367 "StatisticsModule.cs"
        long long right_ties_small = ((long long)(0));
#line 368 "StatisticsModule.cs"
        {
#line 368 "StatisticsModule.cs"
            int first = 0;
            while (true)
            {
                if (!(((first) < (csharp2cuda_i32_sub(count, 1)))))
                    break;
#line 369 "StatisticsModule.cs"
                {
#line 370 "StatisticsModule.cs"
                    float x_first = (left_values)[first];
#line 371 "StatisticsModule.cs"
                    float y_first = (right_values)[first];
#line 372 "StatisticsModule.cs"
                    {
#line 372 "StatisticsModule.cs"
                        int second = csharp2cuda_i32_add(first, 1);
                        while (true)
                        {
                            if (!(((second) < (count))))
                                break;
#line 373 "StatisticsModule.cs"
                            {
#line 374 "StatisticsModule.cs"
                                float x_second = (left_values)[second];
#line 375 "StatisticsModule.cs"
                                float y_second = (right_values)[second];
#line 376 "StatisticsModule.cs"
                                if (((x_first) == (x_second)))
#line 377 "StatisticsModule.cs"
                                {
#line 378 "StatisticsModule.cs"
                                    if (((y_first) != (y_second)))
                                    {
#line 379 "StatisticsModule.cs"
#line 379 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_3 = &(left_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_3));
                                    }
                                }
                                else
                                {
#line 381 "StatisticsModule.cs"
                                    if (((y_first) == (y_second)))
#line 382 "StatisticsModule.cs"
                                    {
#line 383 "StatisticsModule.cs"
#line 383 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_4 = &(right_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_4));
                                    }
                                    else
                                    {
#line 385 "StatisticsModule.cs"
                                        if (((((x_first) < (x_second))) == (((y_first) < (y_second)))))
#line 386 "StatisticsModule.cs"
                                        {
#line 387 "StatisticsModule.cs"
#line 387 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_5 = &(concordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                                        }
                                        else
#line 390 "StatisticsModule.cs"
                                        {
#line 391 "StatisticsModule.cs"
#line 391 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_6 = &(discordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_6));
                                        }
                                    }
                                }
                            }
#line 372 "StatisticsModule.cs"
                            int* csharp2cuda_temp_2 = &(second);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                        }
                    }
                }
#line 368 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(first);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 395 "StatisticsModule.cs"
#line 395 "StatisticsModule.cs"
        float* csharp2cuda_temp_7 = value;
#line 395 "StatisticsModule.cs"
        float csharp2cuda_temp_8 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant_small, discordant_small))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), left_ties_small))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), right_ties_small))))));
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 399 "StatisticsModule.cs"
#line 399 "StatisticsModule.cs"
        float csharp2cuda_temp_9 = *(value);
        return isfinite(csharp2cuda_temp_9);
    }
#line 401 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 402 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 403 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 404 "StatisticsModule.cs"
    float* csharp2cuda_temp_10;
#line 404 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 404 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(second_half));
    }
    else
    {
#line 404 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(first_half));
    }
#line 404 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_10;
#line 405 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 407 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 408 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 409 "StatisticsModule.cs"
    int x_run_start = 0;
#line 410 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 411 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 412 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 413 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 414 "StatisticsModule.cs"
#line 414 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = &((y_values)[0]);
    (*(csharp2cuda_temp_11) = y_joint_value);
#line 415 "StatisticsModule.cs"
    {
#line 415 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 416 "StatisticsModule.cs"
            {
#line 417 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 418 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 419 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 420 "StatisticsModule.cs"
#line 420 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_13) = current_y);
#line 421 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 422 "StatisticsModule.cs"
                {
#line 423 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 424 "StatisticsModule.cs"
#line 424 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_14 = &(left_group_pairs);
#line 424 "StatisticsModule.cs"
                    long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 424 "StatisticsModule.cs"
                    long long csharp2cuda_temp_16 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
#line 425 "StatisticsModule.cs"
#line 425 "StatisticsModule.cs"
                    int* csharp2cuda_temp_17 = &(x_run_start);
                    (*(csharp2cuda_temp_17) = index);
#line 426 "StatisticsModule.cs"
#line 426 "StatisticsModule.cs"
                    float* csharp2cuda_temp_18 = &(x_run_value);
                    (*(csharp2cuda_temp_18) = current_x);
#line 427 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 428 "StatisticsModule.cs"
#line 428 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_19 = &(joint_ties);
#line 428 "StatisticsModule.cs"
                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 428 "StatisticsModule.cs"
                    long long csharp2cuda_temp_21 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 429 "StatisticsModule.cs"
#line 429 "StatisticsModule.cs"
                    int* csharp2cuda_temp_22 = &(joint_run_start);
                    (*(csharp2cuda_temp_22) = index);
#line 430 "StatisticsModule.cs"
#line 430 "StatisticsModule.cs"
                    float* csharp2cuda_temp_23 = &(y_joint_value);
                    (*(csharp2cuda_temp_23) = current_y);
                }
                else
                {
#line 432 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 433 "StatisticsModule.cs"
                    {
#line 434 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 435 "StatisticsModule.cs"
#line 435 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_24 = &(joint_ties);
#line 435 "StatisticsModule.cs"
                        long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 435 "StatisticsModule.cs"
                        long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 436 "StatisticsModule.cs"
#line 436 "StatisticsModule.cs"
                        int* csharp2cuda_temp_27 = &(joint_run_start);
                        (*(csharp2cuda_temp_27) = index);
#line 437 "StatisticsModule.cs"
#line 437 "StatisticsModule.cs"
                        float* csharp2cuda_temp_28 = &(y_joint_value);
                        (*(csharp2cuda_temp_28) = current_y);
                    }
                }
            }
#line 415 "StatisticsModule.cs"
            int* csharp2cuda_temp_12 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 440 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 441 "StatisticsModule.cs"
#line 441 "StatisticsModule.cs"
    long long* csharp2cuda_temp_29 = &(left_group_pairs);
#line 441 "StatisticsModule.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 441 "StatisticsModule.cs"
    long long csharp2cuda_temp_31 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, csharp2cuda_temp_31));
#line 442 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 443 "StatisticsModule.cs"
#line 443 "StatisticsModule.cs"
    long long* csharp2cuda_temp_32 = &(joint_ties);
#line 443 "StatisticsModule.cs"
    long long csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 443 "StatisticsModule.cs"
    long long csharp2cuda_temp_34 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_32) = csharp2cuda_i64_add(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 444 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 446 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 447 "StatisticsModule.cs"
    long long* csharp2cuda_temp_35 = &(discordant);
#line 447 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_35);
#line 448 "StatisticsModule.cs"
    long long csharp2cuda_temp_36 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 448 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_36, joint_ties);
#line 449 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 450 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 451 "StatisticsModule.cs"
#line 451 "StatisticsModule.cs"
    float* csharp2cuda_temp_37 = value;
#line 451 "StatisticsModule.cs"
    float csharp2cuda_temp_38 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
#line 455 "StatisticsModule.cs"
#line 455 "StatisticsModule.cs"
    float csharp2cuda_temp_39 = *(value);
    return isfinite(csharp2cuda_temp_39);
}

#line 49 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 51 "StatisticsModule.cs"
{
#line 52 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
}

#line 166 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 168 "StatisticsModule.cs"
{
#line 169 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 170 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 230 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 237 "StatisticsModule.cs"
{
#line 238 "StatisticsModule.cs"
    int order = 0;
#line 239 "StatisticsModule.cs"
#line 239 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 239 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 240 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 240 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 239 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 239 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 241 "StatisticsModule.cs"
        return false;
    }
#line 242 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 242 "StatisticsModule.cs"
    if (central)
    {
#line 242 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 242 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 242 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 243 "StatisticsModule.cs"
    float sum = 0.0f;
#line 244 "StatisticsModule.cs"
    {
#line 244 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 245 "StatisticsModule.cs"
#line 245 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 245 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 245 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 244 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 246 "StatisticsModule.cs"
#line 246 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 246 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 247 "StatisticsModule.cs"
#line 247 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 516 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 521 "StatisticsModule.cs"
{
#line 522 "StatisticsModule.cs"
    int average_count = 0;
#line 523 "StatisticsModule.cs"
    {
#line 523 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 524 "StatisticsModule.cs"
            {
#line 524 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 525 "StatisticsModule.cs"
#line 525 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 525 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 525 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 525 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 525 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 525 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 524 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 523 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 526 "StatisticsModule.cs"
    return average_count;
}

#line 531 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 537 "StatisticsModule.cs"
{
#line 538 "StatisticsModule.cs"
    int slope_count = 0;
#line 539 "StatisticsModule.cs"
    {
#line 539 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 540 "StatisticsModule.cs"
            {
#line 541 "StatisticsModule.cs"
                {
#line 541 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 542 "StatisticsModule.cs"
                        {
#line 543 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 543 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 543 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 545 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 546 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 547 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 548 "StatisticsModule.cs"
                            {
#line 549 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 549 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 549 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 550 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 551 "StatisticsModule.cs"
#line 551 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 551 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 551 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 551 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 552 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 553 "StatisticsModule.cs"
#line 553 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 553 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 553 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 541 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 539 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 557 "StatisticsModule.cs"
    return slope_count;
}

#line 119 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 124 "StatisticsModule.cs"
{
#line 125 "StatisticsModule.cs"
#line 126 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_population_covariance(left, right, count);
#line 127 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_population_variance(left, count);
#line 128 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = mathblocks_statistics_population_variance(right, count);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 70 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 75 "StatisticsModule.cs"
{
#line 76 "StatisticsModule.cs"
    float left_mean = mathblocks_statistics_mean(left, count);
#line 77 "StatisticsModule.cs"
    float right_mean = mathblocks_statistics_mean(right, count);
#line 78 "StatisticsModule.cs"
    float sum = 0.0f;
#line 79 "StatisticsModule.cs"
    {
#line 79 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 80 "StatisticsModule.cs"
#line 80 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 80 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 80 "StatisticsModule.cs"
            float csharp2cuda_temp_3 = (left)[index];
#line 80 "StatisticsModule.cs"
            float csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, __fmul_rn(__fsub_rn(csharp2cuda_temp_3, left_mean), __fsub_rn(csharp2cuda_temp_4, right_mean))));
#line 79 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 81 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 55 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_variance(
    const float* values,
    int count)
#line 59 "StatisticsModule.cs"
{
#line 60 "StatisticsModule.cs"
    float mean = mathblocks_statistics_mean(values, count);
#line 61 "StatisticsModule.cs"
    float sum = 0.0f;
#line 62 "StatisticsModule.cs"
    {
#line 62 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 63 "StatisticsModule.cs"
            {
#line 64 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 64 "StatisticsModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 65 "StatisticsModule.cs"
#line 65 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(sum);
#line 65 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 62 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 67 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 85 "StatisticsModule.cs"
__device__ float mathblocks_statistics_quotient_by_variance(float covariance, float variance)
#line 87 "StatisticsModule.cs"
{
#line 88 "StatisticsModule.cs"
    if ((!(isfinite(variance))))
    {
#line 89 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 90 "StatisticsModule.cs"
    return __fdiv_rn(covariance, variance);
}

#line 193 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result)
#line 198 "StatisticsModule.cs"
{
#line 199 "StatisticsModule.cs"
    {
#line 199 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 200 "StatisticsModule.cs"
#line 200 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 200 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = mathblocks_statistics_rank_at(values, count, index);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 199 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 175 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index)
#line 180 "StatisticsModule.cs"
{
#line 181 "StatisticsModule.cs"
    int lower = 0;
#line 182 "StatisticsModule.cs"
    int equal = 0;
#line 183 "StatisticsModule.cs"
    {
#line 183 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 184 "StatisticsModule.cs"
            {
#line 185 "StatisticsModule.cs"
#line 185 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[candidate];
#line 185 "StatisticsModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 186 "StatisticsModule.cs"
#line 186 "StatisticsModule.cs"
                    int* csharp2cuda_temp_3 = &(lower);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 187 "StatisticsModule.cs"
#line 187 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[candidate];
#line 187 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 188 "StatisticsModule.cs"
#line 188 "StatisticsModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 183 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 190 "StatisticsModule.cs"
#line 190 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_7);
}

#line 458 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 464 "StatisticsModule.cs"
{
#line 465 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 466 "StatisticsModule.cs"
        return false;
    }
#line 467 "StatisticsModule.cs"
    float mean = mathblocks_statistics_mean(values, count);
#line 468 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 469 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 470 "StatisticsModule.cs"
    {
#line 470 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 471 "StatisticsModule.cs"
            {
#line 472 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 472 "StatisticsModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 473 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 474 "StatisticsModule.cs"
#line 474 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 474 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 475 "StatisticsModule.cs"
#line 475 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 475 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 475 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 475 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 475 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 475 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 470 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 477 "StatisticsModule.cs"
#line 477 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 477 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 478 "StatisticsModule.cs"
#line 478 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 478 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 479 "StatisticsModule.cs"
#line 479 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 479 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 479 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 480 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 479 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 479 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 482 "StatisticsModule.cs"
#line 482 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 141 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 147 "StatisticsModule.cs"
{
#line 148 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 271 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 278 "StatisticsModule.cs"
{
#line 279 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 280 "StatisticsModule.cs"
    const int run_width = 8;
#line 281 "StatisticsModule.cs"
    {
#line 281 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 282 "StatisticsModule.cs"
            {
#line 283 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 283 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 283 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 283 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 283 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 284 "StatisticsModule.cs"
                {
#line 284 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 285 "StatisticsModule.cs"
                        {
#line 286 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 287 "StatisticsModule.cs"
                            int position = index;
#line 288 "StatisticsModule.cs"
                            while (true)
                            {
#line 288 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 288 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 288 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 288 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 288 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 289 "StatisticsModule.cs"
                                {
#line 290 "StatisticsModule.cs"
#line 290 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 290 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 291 "StatisticsModule.cs"
#line 291 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 293 "StatisticsModule.cs"
#line 293 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 294 "StatisticsModule.cs"
#line 294 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 294 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 284 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 281 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 281 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 297 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 298 "StatisticsModule.cs"
    {
#line 299 "StatisticsModule.cs"
#line 299 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 300 "StatisticsModule.cs"
        return values;
    }
#line 302 "StatisticsModule.cs"
    float* source = values;
#line 303 "StatisticsModule.cs"
    float* target = buffer;
#line 304 "StatisticsModule.cs"
    {
#line 304 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 305 "StatisticsModule.cs"
            {
#line 306 "StatisticsModule.cs"
                int start = 0;
#line 307 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 308 "StatisticsModule.cs"
                    {
#line 309 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 310 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 310 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 310 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 310 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 310 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 311 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 311 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 311 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 311 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 311 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 312 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 312 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 312 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 312 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 312 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 313 "StatisticsModule.cs"
                        int left = start;
#line 314 "StatisticsModule.cs"
                        int right = middle;
#line 315 "StatisticsModule.cs"
                        int position = start;
#line 316 "StatisticsModule.cs"
                        while (true)
                        {
#line 316 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 316 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 316 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 316 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 317 "StatisticsModule.cs"
                            {
#line 318 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 319 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 320 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 321 "StatisticsModule.cs"
                                {
#line 322 "StatisticsModule.cs"
#line 322 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 322 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 323 "StatisticsModule.cs"
#line 323 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 323 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 323 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 324 "StatisticsModule.cs"
#line 324 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 327 "StatisticsModule.cs"
                                {
#line 328 "StatisticsModule.cs"
#line 328 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 328 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 328 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 329 "StatisticsModule.cs"
#line 329 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 332 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 333 "StatisticsModule.cs"
#line 333 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 333 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 333 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 333 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 333 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 333 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 334 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 335 "StatisticsModule.cs"
#line 335 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 335 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 335 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 335 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 335 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 335 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 336 "StatisticsModule.cs"
#line 336 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 338 "StatisticsModule.cs"
                float* sorted = target;
#line 339 "StatisticsModule.cs"
#line 339 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 340 "StatisticsModule.cs"
#line 340 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 341 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 342 "StatisticsModule.cs"
                    break;
                }
            }
#line 304 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 304 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 344 "StatisticsModule.cs"
#line 344 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 345 "StatisticsModule.cs"
    return source;
}

#line 151 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 156 "StatisticsModule.cs"
{
#line 157 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 158 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 159 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 160 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 161 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 162 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 163 "StatisticsModule.cs"
#line 163 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 163 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 485 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value)
#line 492 "StatisticsModule.cs"
{
#line 493 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 494 "StatisticsModule.cs"
        return false;
    }
#line 495 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, count);
#line 496 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 497 "StatisticsModule.cs"
    if ((!(variance)))
#line 498 "StatisticsModule.cs"
    {
#line 499 "StatisticsModule.cs"
#line 499 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 502 "StatisticsModule.cs"
    {
#line 503 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 504 "StatisticsModule.cs"
        {
#line 504 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 505 "StatisticsModule.cs"
                {
#line 506 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 506 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 507 "StatisticsModule.cs"
#line 507 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 507 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 507 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 504 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 509 "StatisticsModule.cs"
#line 509 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 509 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}