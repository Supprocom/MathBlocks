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

#line 273 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 173 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 592 "StatisticsModule.cs"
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

#line 320 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 418 "StatisticsModule.cs"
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

#line 300 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 548 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 563 "StatisticsModule.cs"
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

#line 489 "StatisticsModule.cs"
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

#line 341 "StatisticsModule.cs"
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

#line 251 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer);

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

#line 518 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 273 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 279 "StatisticsModule.cs"
{
#line 280 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 281 "StatisticsModule.cs"
    {
#line 281 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 282 "StatisticsModule.cs"
            {
#line 283 "StatisticsModule.cs"
#line 283 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 284 "StatisticsModule.cs"
                {
#line 284 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 285 "StatisticsModule.cs"
                        {
#line 286 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 286 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 286 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 287 "StatisticsModule.cs"
#line 287 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 288 "StatisticsModule.cs"
#line 288 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 288 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 289 "StatisticsModule.cs"
#line 289 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 289 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 284 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 291 "StatisticsModule.cs"
#line 291 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 291 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 281 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 293 "StatisticsModule.cs"
#line 293 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 293 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 294 "StatisticsModule.cs"
    {
#line 294 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 295 "StatisticsModule.cs"
            {
#line 295 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 296 "StatisticsModule.cs"
#line 296 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 296 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 297 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 297 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 295 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 294 "StatisticsModule.cs"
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

#line 592 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 598 "StatisticsModule.cs"
{
#line 599 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 600 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 600 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 600 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 600 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 600 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 601 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 601 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 601 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 601 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 601 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 602 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 603 "StatisticsModule.cs"
    {
#line 604 "StatisticsModule.cs"
#line 604 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 605 "StatisticsModule.cs"
#line 605 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 606 "StatisticsModule.cs"
#line 606 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 607 "StatisticsModule.cs"
#line 607 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 608 "StatisticsModule.cs"
#line 608 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 608 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 608 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 608 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 608 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 609 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 610 "StatisticsModule.cs"
#line 610 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 610 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 610 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 610 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 610 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 610 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 612 "StatisticsModule.cs"
    __syncthreads();
#line 613 "StatisticsModule.cs"
#line 613 "StatisticsModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 614 "StatisticsModule.cs"
        return;
    }
#line 616 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 616 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 616 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 616 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 616 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 616 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 617 "StatisticsModule.cs"
    float* csharp2cuda_temp_14;
#line 617 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 617 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 617 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 617 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 617 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 618 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 618 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 619 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 619 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 626 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 626 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 626 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
    }
    else
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
    }
#line 626 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 626 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
    {
#line 626 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 626 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
    }
    else
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
    }
#line 626 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 626 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 626 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_23;
#line 627 "StatisticsModule.cs"
    if (distance_parallel)
#line 628 "StatisticsModule.cs"
    {
#line 629 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 630 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 631 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 632 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 633 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 634 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 635 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 637 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
#line 638 "StatisticsModule.cs"
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
#line 639 "StatisticsModule.cs"
        {
#line 639 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 640 "StatisticsModule.cs"
                {
#line 641 "StatisticsModule.cs"
#line 641 "StatisticsModule.cs"
                    float* csharp2cuda_temp_26 = &((row_means)[row]);
                    (*(csharp2cuda_temp_26) = 0.0f);
#line 642 "StatisticsModule.cs"
                    {
#line 642 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 643 "StatisticsModule.cs"
                            {
#line 644 "StatisticsModule.cs"
                                float csharp2cuda_temp_28 = (a)[row];
#line 644 "StatisticsModule.cs"
                                float csharp2cuda_temp_29 = (a)[column];
#line 644 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_28, left_scale), __fmul_rn(csharp2cuda_temp_29, left_scale)));
#line 645 "StatisticsModule.cs"
#line 645 "StatisticsModule.cs"
                                float* csharp2cuda_temp_30 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_30) = distance);
#line 646 "StatisticsModule.cs"
#line 646 "StatisticsModule.cs"
                                float* csharp2cuda_temp_31 = &((row_means)[row]);
#line 646 "StatisticsModule.cs"
                                float csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                                (*(csharp2cuda_temp_31) = __fadd_rn(csharp2cuda_temp_32, distance));
#line 647 "StatisticsModule.cs"
#line 647 "StatisticsModule.cs"
                                float* csharp2cuda_temp_33 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 647 "StatisticsModule.cs"
                                float csharp2cuda_temp_34 = (b)[row];
#line 647 "StatisticsModule.cs"
                                float csharp2cuda_temp_35 = (b)[column];
                                (*(csharp2cuda_temp_33) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_34, right_scale), __fmul_rn(csharp2cuda_temp_35, right_scale))));
                            }
#line 642 "StatisticsModule.cs"
                            int* csharp2cuda_temp_27 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
                        }
                    }
#line 649 "StatisticsModule.cs"
#line 649 "StatisticsModule.cs"
                    float* csharp2cuda_temp_36 = &((row_means)[row]);
#line 649 "StatisticsModule.cs"
                    float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                    (*(csharp2cuda_temp_36) = __fdiv_rn(csharp2cuda_temp_37, ((float)(distance_count))));
                }
#line 639 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(row);
#line 639 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
            }
        }
#line 651 "StatisticsModule.cs"
        __syncthreads();
#line 652 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 653 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 654 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 655 "StatisticsModule.cs"
        {
#line 656 "StatisticsModule.cs"
            {
#line 656 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 657 "StatisticsModule.cs"
#line 657 "StatisticsModule.cs"
                    float* csharp2cuda_temp_39 = &(left_total);
#line 657 "StatisticsModule.cs"
                    float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 657 "StatisticsModule.cs"
                    float csharp2cuda_temp_41 = (left_distances)[index];
                    (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, csharp2cuda_temp_41));
#line 656 "StatisticsModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                }
            }
#line 658 "StatisticsModule.cs"
#line 658 "StatisticsModule.cs"
            float* csharp2cuda_temp_42 = &(left_total);
#line 658 "StatisticsModule.cs"
            float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
            (*(csharp2cuda_temp_42) = __fdiv_rn(csharp2cuda_temp_43, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 659 "StatisticsModule.cs"
#line 659 "StatisticsModule.cs"
            float* csharp2cuda_temp_44 = &((output)->scalar_value);
            (*(csharp2cuda_temp_44) = left_total);
        }
#line 661 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 662 "StatisticsModule.cs"
        {
#line 663 "StatisticsModule.cs"
            {
#line 663 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 664 "StatisticsModule.cs"
#line 664 "StatisticsModule.cs"
                    float* csharp2cuda_temp_46 = &(right_total);
#line 664 "StatisticsModule.cs"
                    float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
#line 664 "StatisticsModule.cs"
                    float csharp2cuda_temp_48 = (right_distances)[index];
                    (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 663 "StatisticsModule.cs"
                    int* csharp2cuda_temp_45 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
                }
            }
#line 665 "StatisticsModule.cs"
#line 665 "StatisticsModule.cs"
            float* csharp2cuda_temp_49 = &(right_total);
#line 665 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
            (*(csharp2cuda_temp_49) = __fdiv_rn(csharp2cuda_temp_50, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 667 "StatisticsModule.cs"
        __syncthreads();
#line 668 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 669 "StatisticsModule.cs"
        {
#line 669 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 670 "StatisticsModule.cs"
                {
#line 670 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 671 "StatisticsModule.cs"
#line 671 "StatisticsModule.cs"
                        float* csharp2cuda_temp_54 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 671 "StatisticsModule.cs"
                        float csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
#line 672 "StatisticsModule.cs"
                        float csharp2cuda_temp_56 = (row_means)[row];
#line 672 "StatisticsModule.cs"
                        float csharp2cuda_temp_57 = (row_means)[column];
                        (*(csharp2cuda_temp_54) = __fsub_rn(csharp2cuda_temp_55, __fsub_rn(__fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57), left_mean)));
#line 670 "StatisticsModule.cs"
                        int* csharp2cuda_temp_53 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                    }
                }
#line 669 "StatisticsModule.cs"
                int* csharp2cuda_temp_51 = &(row);
#line 669 "StatisticsModule.cs"
                int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
                (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
            }
        }
#line 673 "StatisticsModule.cs"
        __syncthreads();
#line 674 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 675 "StatisticsModule.cs"
#line 675 "StatisticsModule.cs"
            float* csharp2cuda_temp_58 = &((output)->scalar_value);
            (*(csharp2cuda_temp_58) = right_total);
        }
#line 676 "StatisticsModule.cs"
        {
#line 676 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 677 "StatisticsModule.cs"
                {
#line 678 "StatisticsModule.cs"
#line 678 "StatisticsModule.cs"
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
                    (*(csharp2cuda_temp_61) = 0.0f);
#line 679 "StatisticsModule.cs"
                    {
#line 679 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 680 "StatisticsModule.cs"
#line 680 "StatisticsModule.cs"
                            float* csharp2cuda_temp_63 = &((row_means)[row]);
#line 680 "StatisticsModule.cs"
                            float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 680 "StatisticsModule.cs"
                            float csharp2cuda_temp_65 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 679 "StatisticsModule.cs"
                            int* csharp2cuda_temp_62 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
                        }
                    }
#line 681 "StatisticsModule.cs"
#line 681 "StatisticsModule.cs"
                    float* csharp2cuda_temp_66 = &((row_means)[row]);
#line 681 "StatisticsModule.cs"
                    float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
                    (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(distance_count))));
                }
#line 676 "StatisticsModule.cs"
                int* csharp2cuda_temp_59 = &(row);
#line 676 "StatisticsModule.cs"
                int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
                (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, blockDim.x));
            }
        }
#line 683 "StatisticsModule.cs"
        __syncthreads();
#line 684 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 685 "StatisticsModule.cs"
        {
#line 685 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 686 "StatisticsModule.cs"
                {
#line 686 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 687 "StatisticsModule.cs"
#line 687 "StatisticsModule.cs"
                        float* csharp2cuda_temp_71 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 687 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 688 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 688 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), right_mean)));
#line 686 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                    }
                }
#line 685 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 685 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
            }
        }
#line 689 "StatisticsModule.cs"
        __syncthreads();
#line 690 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 691 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 692 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 693 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 694 "StatisticsModule.cs"
            {
#line 694 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 695 "StatisticsModule.cs"
#line 695 "StatisticsModule.cs"
                    float* csharp2cuda_temp_76 = &(covariance_moment);
#line 695 "StatisticsModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 695 "StatisticsModule.cs"
                    float csharp2cuda_temp_78 = (left_distances)[index];
#line 695 "StatisticsModule.cs"
                    float csharp2cuda_temp_79 = (right_distances)[index];
                    (*(csharp2cuda_temp_76) = __fadd_rn(csharp2cuda_temp_77, __fmul_rn(csharp2cuda_temp_78, csharp2cuda_temp_79)));
#line 694 "StatisticsModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
                }
            }
        }
#line 696 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 697 "StatisticsModule.cs"
            {
#line 697 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 698 "StatisticsModule.cs"
#line 698 "StatisticsModule.cs"
                    float* csharp2cuda_temp_81 = &(left_moment);
#line 698 "StatisticsModule.cs"
                    float csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 698 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = (left_distances)[index];
#line 698 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = (left_distances)[index];
                    (*(csharp2cuda_temp_81) = __fadd_rn(csharp2cuda_temp_82, __fmul_rn(csharp2cuda_temp_83, csharp2cuda_temp_84)));
#line 697 "StatisticsModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
                }
            }
        }
#line 699 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 700 "StatisticsModule.cs"
            {
#line 700 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
                    float* csharp2cuda_temp_86 = &(right_moment);
#line 701 "StatisticsModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 701 "StatisticsModule.cs"
                    float csharp2cuda_temp_88 = (right_distances)[index];
#line 701 "StatisticsModule.cs"
                    float csharp2cuda_temp_89 = (right_distances)[index];
                    (*(csharp2cuda_temp_86) = __fadd_rn(csharp2cuda_temp_87, __fmul_rn(csharp2cuda_temp_88, csharp2cuda_temp_89)));
#line 700 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                }
            }
        }
#line 702 "StatisticsModule.cs"
        __syncthreads();
#line 703 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 704 "StatisticsModule.cs"
#line 704 "StatisticsModule.cs"
            float* csharp2cuda_temp_90 = &((scratch)[0]);
            (*(csharp2cuda_temp_90) = covariance_moment);
        }
#line 705 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 706 "StatisticsModule.cs"
#line 706 "StatisticsModule.cs"
            float* csharp2cuda_temp_91 = &((scratch)[1]);
            (*(csharp2cuda_temp_91) = left_moment);
        }
#line 707 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 708 "StatisticsModule.cs"
#line 708 "StatisticsModule.cs"
            float* csharp2cuda_temp_92 = &((scratch)[2]);
            (*(csharp2cuda_temp_92) = right_moment);
        }
#line 709 "StatisticsModule.cs"
        __syncthreads();
    }
#line 712 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 713 "StatisticsModule.cs"
    {
#line 714 "StatisticsModule.cs"
        switch (opcode)
        {
#line 716 "StatisticsModule.cs"
            case 0:
#line 717 "StatisticsModule.cs"
                {
#line 718 "StatisticsModule.cs"
                    int lag = 0;
#line 719 "StatisticsModule.cs"
#line 719 "StatisticsModule.cs"
                    float csharp2cuda_temp_93 = (second)->scalar_value;
#line 719 "StatisticsModule.cs"
                    int* csharp2cuda_temp_94 = &(lag);
#line 719 "StatisticsModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_positive_integer(csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 719 "StatisticsModule.cs"
                    bool csharp2cuda_temp_96;
#line 719 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_95))))
                    {
#line 719 "StatisticsModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 719 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = ((lag) >= (csharp2cuda_temp_97));
                    }
                    else
                    {
#line 719 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = true;
                    }
                    if (csharp2cuda_temp_96)
#line 720 "StatisticsModule.cs"
                    {
#line 721 "StatisticsModule.cs"
#line 721 "StatisticsModule.cs"
                        int* csharp2cuda_temp_98 = &((output)->valid);
                        (*(csharp2cuda_temp_98) = 0);
#line 722 "StatisticsModule.cs"
                        break;
                    }
#line 724 "StatisticsModule.cs"
                    int csharp2cuda_temp_99 = (first)->count;
#line 724 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_99, lag);
#line 725 "StatisticsModule.cs"
#line 725 "StatisticsModule.cs"
                    float* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 725 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
#line 726 "StatisticsModule.cs"
                    break;
                }
#line 728 "StatisticsModule.cs"
            case 1:
            case 18:
#line 730 "StatisticsModule.cs"
#line 732 "StatisticsModule.cs"
                int csharp2cuda_temp_102 = (first)->count;
#line 733 "StatisticsModule.cs"
                float csharp2cuda_temp_103 = (second)->scalar_value;
#line 735 "StatisticsModule.cs"
                float* csharp2cuda_temp_104 = &((output)->scalar_value);
#line 730 "StatisticsModule.cs"
                bool csharp2cuda_temp_105 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_102, csharp2cuda_temp_103, ((opcode) == (1)), csharp2cuda_temp_104);
                if ((!(csharp2cuda_temp_105)))
                {
#line 736 "StatisticsModule.cs"
#line 736 "StatisticsModule.cs"
                    int* csharp2cuda_temp_106 = &((output)->valid);
                    (*(csharp2cuda_temp_106) = 0);
                }
#line 737 "StatisticsModule.cs"
                break;
#line 738 "StatisticsModule.cs"
            case 2:
#line 739 "StatisticsModule.cs"
                {
#line 740 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 741 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 742 "StatisticsModule.cs"
#line 742 "StatisticsModule.cs"
                    bool csharp2cuda_temp_107 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_107)))
                    {
#line 743 "StatisticsModule.cs"
                        break;
                    }
#line 745 "StatisticsModule.cs"
#line 745 "StatisticsModule.cs"
                    bool csharp2cuda_temp_108;
#line 745 "StatisticsModule.cs"
                    if (((columns) > (0)))
                    {
#line 745 "StatisticsModule.cs"
                        bool csharp2cuda_temp_109;
#line 745 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
                        {
#line 745 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 745 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = true;
                        }
#line 745 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = csharp2cuda_temp_109;
                    }
                    else
                    {
#line 745 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = false;
                    }
                    if (csharp2cuda_temp_108)
#line 746 "StatisticsModule.cs"
                    {
#line 747 "StatisticsModule.cs"
#line 747 "StatisticsModule.cs"
                        int* csharp2cuda_temp_110 = &((output)->valid);
                        (*(csharp2cuda_temp_110) = 0);
#line 748 "StatisticsModule.cs"
                        break;
                    }
#line 750 "StatisticsModule.cs"
                    {
#line 750 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 751 "StatisticsModule.cs"
                            {
#line 752 "StatisticsModule.cs"
#line 752 "StatisticsModule.cs"
                                float* csharp2cuda_temp_112 = &((scratch)[column]);
                                (*(csharp2cuda_temp_112) = 0.0f);
#line 753 "StatisticsModule.cs"
                                {
#line 753 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 754 "StatisticsModule.cs"
#line 754 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_114 = &((scratch)[column]);
#line 754 "StatisticsModule.cs"
                                        float csharp2cuda_temp_115 = *(csharp2cuda_temp_114);
#line 754 "StatisticsModule.cs"
                                        float csharp2cuda_temp_116 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 754 "StatisticsModule.cs"
                                        float csharp2cuda_temp_117 = __fdiv_rn(csharp2cuda_temp_116, ((float)(rows)));
                                        (*(csharp2cuda_temp_114) = __fadd_rn(csharp2cuda_temp_115, csharp2cuda_temp_117));
#line 753 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_113 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                                    }
                                }
                            }
#line 750 "StatisticsModule.cs"
                            int* csharp2cuda_temp_111 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
                        }
                    }
#line 756 "StatisticsModule.cs"
                    {
#line 756 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 757 "StatisticsModule.cs"
                            {
#line 758 "StatisticsModule.cs"
                                {
#line 758 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 759 "StatisticsModule.cs"
                                        {
#line 760 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 761 "StatisticsModule.cs"
                                            {
#line 761 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 762 "StatisticsModule.cs"
                                                    {
#line 763 "StatisticsModule.cs"
#line 763 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_121 = &(sum);
#line 763 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_122 = *(csharp2cuda_temp_121);
#line 763 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_123 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 763 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_124 = (scratch)[left];
#line 764 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_125 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 764 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_126 = (scratch)[right];
                                                        (*(csharp2cuda_temp_121) = __fadd_rn(csharp2cuda_temp_122, __fmul_rn(__fsub_rn(csharp2cuda_temp_123, csharp2cuda_temp_124), __fsub_rn(csharp2cuda_temp_125, csharp2cuda_temp_126))));
                                                    }
#line 761 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_120 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_120));
                                                }
                                            }
#line 766 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 767 "StatisticsModule.cs"
#line 767 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_127 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_127) = covariance);
#line 768 "StatisticsModule.cs"
#line 768 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_128 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_128) = covariance);
#line 769 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 769 "StatisticsModule.cs"
#line 769 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_129 = &((output)->valid);
                                                (*(csharp2cuda_temp_129) = 0);
                                            }
                                        }
#line 758 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_119 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                                    }
                                }
                            }
#line 756 "StatisticsModule.cs"
                            int* csharp2cuda_temp_118 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
                        }
                    }
#line 772 "StatisticsModule.cs"
                    break;
                }
#line 774 "StatisticsModule.cs"
            case 3:
#line 775 "StatisticsModule.cs"
                {
#line 776 "StatisticsModule.cs"
                    int count = (first)->count;
#line 777 "StatisticsModule.cs"
#line 777 "StatisticsModule.cs"
                    bool csharp2cuda_temp_130;
#line 777 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 777 "StatisticsModule.cs"
                        int csharp2cuda_temp_131 = (second)->count;
#line 777 "StatisticsModule.cs"
                        csharp2cuda_temp_130 = ((count) != (csharp2cuda_temp_131));
                    }
                    else
                    {
#line 777 "StatisticsModule.cs"
                        csharp2cuda_temp_130 = true;
                    }
#line 777 "StatisticsModule.cs"
                    bool csharp2cuda_temp_132;
#line 777 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_130))
                    {
#line 777 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 777 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = true;
                    }
                    if (csharp2cuda_temp_132)
#line 778 "StatisticsModule.cs"
                    {
#line 779 "StatisticsModule.cs"
#line 779 "StatisticsModule.cs"
                        int* csharp2cuda_temp_133 = &((output)->valid);
                        (*(csharp2cuda_temp_133) = 0);
#line 780 "StatisticsModule.cs"
                        break;
                    }
#line 782 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 783 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 784 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 785 "StatisticsModule.cs"
#line 785 "StatisticsModule.cs"
                    float* csharp2cuda_temp_134 = &(covariance_square);
#line 785 "StatisticsModule.cs"
                    float csharp2cuda_temp_135 = *(csharp2cuda_temp_134);
                    (*(csharp2cuda_temp_134) = __fdiv_rn(csharp2cuda_temp_135, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 786 "StatisticsModule.cs"
#line 786 "StatisticsModule.cs"
                    float* csharp2cuda_temp_136 = &(left_variance_square);
#line 786 "StatisticsModule.cs"
                    float csharp2cuda_temp_137 = *(csharp2cuda_temp_136);
                    (*(csharp2cuda_temp_136) = __fdiv_rn(csharp2cuda_temp_137, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 787 "StatisticsModule.cs"
#line 787 "StatisticsModule.cs"
                    float* csharp2cuda_temp_138 = &(right_variance_square);
#line 787 "StatisticsModule.cs"
                    float csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
                    (*(csharp2cuda_temp_138) = __fdiv_rn(csharp2cuda_temp_139, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 788 "StatisticsModule.cs"
#line 788 "StatisticsModule.cs"
                    float* csharp2cuda_temp_140 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_140) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 790 "StatisticsModule.cs"
                    break;
                }
#line 792 "StatisticsModule.cs"
            case 4:
#line 793 "StatisticsModule.cs"
                {
#line 794 "StatisticsModule.cs"
#line 794 "StatisticsModule.cs"
                    int csharp2cuda_temp_141 = (second)->count;
#line 794 "StatisticsModule.cs"
                    bool csharp2cuda_temp_142 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_141, 1));
                    if ((!(csharp2cuda_temp_142)))
                    {
#line 795 "StatisticsModule.cs"
                        break;
                    }
#line 796 "StatisticsModule.cs"
                    {
#line 796 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 796 "StatisticsModule.cs"
                            int csharp2cuda_temp_144 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_144))))
                                break;
#line 797 "StatisticsModule.cs"
                            {
#line 798 "StatisticsModule.cs"
#line 798 "StatisticsModule.cs"
                                float csharp2cuda_temp_145 = (b)[index];
#line 798 "StatisticsModule.cs"
                                float csharp2cuda_temp_146 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_145) <= (csharp2cuda_temp_146)))
#line 799 "StatisticsModule.cs"
                                {
#line 800 "StatisticsModule.cs"
#line 800 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_147 = &((output)->valid);
                                    (*(csharp2cuda_temp_147) = 0);
#line 801 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 796 "StatisticsModule.cs"
                            int* csharp2cuda_temp_143 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                        }
                    }
#line 804 "StatisticsModule.cs"
                    {
#line 804 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 804 "StatisticsModule.cs"
                            bool csharp2cuda_temp_149 = (output)->valid;
#line 804 "StatisticsModule.cs"
                            bool csharp2cuda_temp_150;
#line 804 "StatisticsModule.cs"
                            if (csharp2cuda_temp_149)
                            {
#line 804 "StatisticsModule.cs"
                                int csharp2cuda_temp_151 = (output)->count;
#line 804 "StatisticsModule.cs"
                                csharp2cuda_temp_150 = ((index) < (csharp2cuda_temp_151));
                            }
                            else
                            {
#line 804 "StatisticsModule.cs"
                                csharp2cuda_temp_150 = false;
                            }
                            if (!(csharp2cuda_temp_150))
                                break;
#line 805 "StatisticsModule.cs"
#line 805 "StatisticsModule.cs"
                            float* csharp2cuda_temp_152 = &((result)[index]);
                            (*(csharp2cuda_temp_152) = 0.0f);
#line 804 "StatisticsModule.cs"
                            int* csharp2cuda_temp_148 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_148));
                        }
                    }
#line 806 "StatisticsModule.cs"
                    {
#line 806 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 806 "StatisticsModule.cs"
                            bool csharp2cuda_temp_154 = (output)->valid;
#line 806 "StatisticsModule.cs"
                            bool csharp2cuda_temp_155;
#line 806 "StatisticsModule.cs"
                            if (csharp2cuda_temp_154)
                            {
#line 806 "StatisticsModule.cs"
                                int csharp2cuda_temp_156 = (first)->count;
#line 806 "StatisticsModule.cs"
                                csharp2cuda_temp_155 = ((value_index) < (csharp2cuda_temp_156));
                            }
                            else
                            {
#line 806 "StatisticsModule.cs"
                                csharp2cuda_temp_155 = false;
                            }
                            if (!(csharp2cuda_temp_155))
                                break;
#line 807 "StatisticsModule.cs"
                            {
#line 808 "StatisticsModule.cs"
                                int lower = 0;
#line 809 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 810 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 811 "StatisticsModule.cs"
                                    {
#line 812 "StatisticsModule.cs"
                                        int csharp2cuda_temp_157 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 812 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_157);
#line 813 "StatisticsModule.cs"
#line 813 "StatisticsModule.cs"
                                        float csharp2cuda_temp_158 = (a)[value_index];
#line 813 "StatisticsModule.cs"
                                        float csharp2cuda_temp_159 = (b)[middle];
                                        if (((csharp2cuda_temp_158) <= (csharp2cuda_temp_159)))
                                        {
#line 814 "StatisticsModule.cs"
#line 814 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_160 = &(upper);
                                            (*(csharp2cuda_temp_160) = middle);
                                        }
                                        else
                                        {
#line 816 "StatisticsModule.cs"
#line 816 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_161 = &(lower);
                                            (*(csharp2cuda_temp_161) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 818 "StatisticsModule.cs"
#line 818 "StatisticsModule.cs"
                                float* csharp2cuda_temp_162 = &((result)[lower]);
#line 818 "StatisticsModule.cs"
                                float csharp2cuda_temp_163 = *(csharp2cuda_temp_162);
                                (*(csharp2cuda_temp_162) = __fadd_rn(csharp2cuda_temp_163, 1.0f));
                            }
#line 806 "StatisticsModule.cs"
                            int* csharp2cuda_temp_153 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_153));
                        }
                    }
#line 820 "StatisticsModule.cs"
                    break;
                }
#line 822 "StatisticsModule.cs"
            case 5:
#line 823 "StatisticsModule.cs"
                {
#line 824 "StatisticsModule.cs"
#line 824 "StatisticsModule.cs"
                    int csharp2cuda_temp_164 = (first)->count;
#line 824 "StatisticsModule.cs"
                    bool csharp2cuda_temp_165;
#line 824 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_164) <= (0))))
                    {
#line 824 "StatisticsModule.cs"
                        csharp2cuda_temp_165 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 824 "StatisticsModule.cs"
                        csharp2cuda_temp_165 = true;
                    }
                    if (csharp2cuda_temp_165)
#line 825 "StatisticsModule.cs"
                    {
#line 826 "StatisticsModule.cs"
#line 826 "StatisticsModule.cs"
                        int* csharp2cuda_temp_166 = &((output)->valid);
                        (*(csharp2cuda_temp_166) = 0);
#line 827 "StatisticsModule.cs"
                        break;
                    }
#line 829 "StatisticsModule.cs"
#line 829 "StatisticsModule.cs"
                    int csharp2cuda_temp_167 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_167, scratch, false);
#line 830 "StatisticsModule.cs"
#line 830 "StatisticsModule.cs"
                    float* csharp2cuda_temp_168 = &((output)->scalar_value);
#line 831 "StatisticsModule.cs"
                    int csharp2cuda_temp_169 = (first)->count;
#line 831 "StatisticsModule.cs"
                    float csharp2cuda_temp_170 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_169, 0.75f);
#line 832 "StatisticsModule.cs"
                    int csharp2cuda_temp_171 = (first)->count;
#line 832 "StatisticsModule.cs"
                    float csharp2cuda_temp_172 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_171, 0.25f);
                    (*(csharp2cuda_temp_168) = __fsub_rn(csharp2cuda_temp_170, csharp2cuda_temp_172));
#line 833 "StatisticsModule.cs"
                    break;
                }
#line 835 "StatisticsModule.cs"
            case 6:
#line 836 "StatisticsModule.cs"
                {
#line 837 "StatisticsModule.cs"
#line 837 "StatisticsModule.cs"
                    int csharp2cuda_temp_173 = (first)->count;
#line 837 "StatisticsModule.cs"
                    int csharp2cuda_temp_174 = (second)->count;
#line 837 "StatisticsModule.cs"
                    bool csharp2cuda_temp_175;
#line 837 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_173) != (csharp2cuda_temp_174))))
                    {
#line 837 "StatisticsModule.cs"
                        int csharp2cuda_temp_176 = (first)->count;
#line 837 "StatisticsModule.cs"
                        bool csharp2cuda_temp_177;
#line 837 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_176) > (24)))
                        {
#line 837 "StatisticsModule.cs"
                            csharp2cuda_temp_177 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 837 "StatisticsModule.cs"
                            csharp2cuda_temp_177 = false;
                        }
#line 837 "StatisticsModule.cs"
                        csharp2cuda_temp_175 = csharp2cuda_temp_177;
                    }
                    else
                    {
#line 837 "StatisticsModule.cs"
                        csharp2cuda_temp_175 = true;
                    }
                    if (csharp2cuda_temp_175)
#line 838 "StatisticsModule.cs"
                    {
#line 839 "StatisticsModule.cs"
#line 839 "StatisticsModule.cs"
                        int* csharp2cuda_temp_178 = &((output)->valid);
                        (*(csharp2cuda_temp_178) = 0);
#line 840 "StatisticsModule.cs"
                        break;
                    }
#line 842 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 843 "StatisticsModule.cs"
                    {
#line 843 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 843 "StatisticsModule.cs"
                            int csharp2cuda_temp_180 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_180))))
                                break;
#line 844 "StatisticsModule.cs"
#line 844 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_181 = &(finite_operands);
#line 844 "StatisticsModule.cs"
                            bool csharp2cuda_temp_182;
#line 844 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 844 "StatisticsModule.cs"
                                float csharp2cuda_temp_183 = (a)[index];
#line 844 "StatisticsModule.cs"
                                csharp2cuda_temp_182 = isfinite(csharp2cuda_temp_183);
                            }
                            else
                            {
#line 844 "StatisticsModule.cs"
                                csharp2cuda_temp_182 = false;
                            }
#line 844 "StatisticsModule.cs"
                            bool csharp2cuda_temp_184;
#line 844 "StatisticsModule.cs"
                            if (csharp2cuda_temp_182)
                            {
#line 844 "StatisticsModule.cs"
                                float csharp2cuda_temp_185 = (b)[index];
#line 844 "StatisticsModule.cs"
                                csharp2cuda_temp_184 = isfinite(csharp2cuda_temp_185);
                            }
                            else
                            {
#line 844 "StatisticsModule.cs"
                                csharp2cuda_temp_184 = false;
                            }
                            (*(csharp2cuda_temp_181) = csharp2cuda_temp_184);
#line 843 "StatisticsModule.cs"
                            int* csharp2cuda_temp_179 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_179));
                        }
                    }
#line 845 "StatisticsModule.cs"
#line 845 "StatisticsModule.cs"
                    bool csharp2cuda_temp_186;
#line 845 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 846 "StatisticsModule.cs"
                        int csharp2cuda_temp_187 = (first)->count;
#line 846 "StatisticsModule.cs"
                        float* csharp2cuda_temp_188 = &((output)->scalar_value);
#line 846 "StatisticsModule.cs"
                        bool csharp2cuda_temp_189 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_187, scratch, 1, csharp2cuda_temp_188);
#line 845 "StatisticsModule.cs"
                        csharp2cuda_temp_186 = (!(csharp2cuda_temp_189));
                    }
                    else
                    {
#line 845 "StatisticsModule.cs"
                        csharp2cuda_temp_186 = true;
                    }
                    if (csharp2cuda_temp_186)
                    {
#line 847 "StatisticsModule.cs"
#line 847 "StatisticsModule.cs"
                        int* csharp2cuda_temp_190 = &((output)->valid);
                        (*(csharp2cuda_temp_190) = 0);
                    }
#line 848 "StatisticsModule.cs"
                    break;
                }
#line 850 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 856 "StatisticsModule.cs"
                {
#line 857 "StatisticsModule.cs"
#line 857 "StatisticsModule.cs"
                    int csharp2cuda_temp_191 = (first)->count;
#line 857 "StatisticsModule.cs"
                    bool csharp2cuda_temp_192;
#line 857 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_191) <= (0))))
                    {
#line 857 "StatisticsModule.cs"
                        int csharp2cuda_temp_193 = (first)->count;
#line 857 "StatisticsModule.cs"
                        int csharp2cuda_temp_194 = (second)->count;
#line 857 "StatisticsModule.cs"
                        csharp2cuda_temp_192 = ((csharp2cuda_temp_193) != (csharp2cuda_temp_194));
                    }
                    else
                    {
#line 857 "StatisticsModule.cs"
                        csharp2cuda_temp_192 = true;
                    }
                    if (csharp2cuda_temp_192)
#line 858 "StatisticsModule.cs"
                    {
#line 859 "StatisticsModule.cs"
#line 859 "StatisticsModule.cs"
                        int* csharp2cuda_temp_195 = &((output)->valid);
                        (*(csharp2cuda_temp_195) = 0);
#line 860 "StatisticsModule.cs"
                        break;
                    }
#line 862 "StatisticsModule.cs"
#line 862 "StatisticsModule.cs"
                    bool csharp2cuda_temp_196;
#line 862 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 862 "StatisticsModule.cs"
                        csharp2cuda_temp_196 = ((opcode) == (20));
                    }
                    else
                    {
#line 862 "StatisticsModule.cs"
                        csharp2cuda_temp_196 = true;
                    }
                    if (csharp2cuda_temp_196)
#line 863 "StatisticsModule.cs"
                    {
#line 864 "StatisticsModule.cs"
                        int csharp2cuda_temp_197 = (first)->count;
#line 864 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_197);
#line 865 "StatisticsModule.cs"
#line 865 "StatisticsModule.cs"
                        float* csharp2cuda_temp_198 = &((output)->scalar_value);
#line 865 "StatisticsModule.cs"
                        float csharp2cuda_temp_199;
#line 865 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 865 "StatisticsModule.cs"
                            csharp2cuda_temp_199 = covariance;
                        }
                        else
                        {
#line 867 "StatisticsModule.cs"
                            int csharp2cuda_temp_200 = (first)->count;
#line 867 "StatisticsModule.cs"
                            int csharp2cuda_temp_201 = (first)->count;
#line 865 "StatisticsModule.cs"
                            csharp2cuda_temp_199 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_200))), __fsub_rn(((float)(csharp2cuda_temp_201)), 1.0f));
                        }
                        (*(csharp2cuda_temp_198) = csharp2cuda_temp_199);
                    }
                    else
                    {
#line 869 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 870 "StatisticsModule.cs"
                        {
#line 871 "StatisticsModule.cs"
#line 871 "StatisticsModule.cs"
                            float* csharp2cuda_temp_202 = &((output)->scalar_value);
#line 871 "StatisticsModule.cs"
                            int csharp2cuda_temp_203 = (first)->count;
#line 871 "StatisticsModule.cs"
                            float csharp2cuda_temp_204 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_203);
                            (*(csharp2cuda_temp_202) = csharp2cuda_temp_204);
                        }
                        else
                        {
#line 873 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 874 "StatisticsModule.cs"
                            {
#line 875 "StatisticsModule.cs"
#line 875 "StatisticsModule.cs"
                                float* csharp2cuda_temp_205 = &((output)->scalar_value);
#line 875 "StatisticsModule.cs"
                                int csharp2cuda_temp_206 = (first)->count;
#line 875 "StatisticsModule.cs"
                                float csharp2cuda_temp_207 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_206);
                                (*(csharp2cuda_temp_205) = csharp2cuda_temp_207);
                            }
                            else
#line 878 "StatisticsModule.cs"
                            {
#line 879 "StatisticsModule.cs"
                                int csharp2cuda_temp_208 = (first)->count;
#line 879 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_208);
#line 880 "StatisticsModule.cs"
#line 880 "StatisticsModule.cs"
                                float* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 880 "StatisticsModule.cs"
                                float csharp2cuda_temp_210;
#line 880 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 880 "StatisticsModule.cs"
                                    csharp2cuda_temp_210 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 880 "StatisticsModule.cs"
                                    csharp2cuda_temp_210 = correlation;
                                }
                                (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
                            }
                        }
                    }
#line 882 "StatisticsModule.cs"
                    break;
                }
#line 884 "StatisticsModule.cs"
            case 10:
#line 885 "StatisticsModule.cs"
                {
#line 886 "StatisticsModule.cs"
#line 886 "StatisticsModule.cs"
                    int csharp2cuda_temp_211 = (first)->count;
#line 886 "StatisticsModule.cs"
                    bool csharp2cuda_temp_212;
#line 886 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_211) <= (0))))
                    {
#line 886 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 886 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = true;
                    }
                    if (csharp2cuda_temp_212)
#line 887 "StatisticsModule.cs"
                    {
#line 888 "StatisticsModule.cs"
#line 888 "StatisticsModule.cs"
                        int* csharp2cuda_temp_213 = &((output)->valid);
                        (*(csharp2cuda_temp_213) = 0);
#line 889 "StatisticsModule.cs"
                        break;
                    }
#line 891 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 892 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 892 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_214);
#line 893 "StatisticsModule.cs"
#line 893 "StatisticsModule.cs"
                    int csharp2cuda_temp_215 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_215, sorted, false);
#line 894 "StatisticsModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 894 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_216, 0.5f);
#line 895 "StatisticsModule.cs"
                    {
#line 895 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 895 "StatisticsModule.cs"
                            int csharp2cuda_temp_218 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_218))))
                                break;
#line 896 "StatisticsModule.cs"
#line 896 "StatisticsModule.cs"
                            float* csharp2cuda_temp_219 = &((deviations)[index]);
#line 896 "StatisticsModule.cs"
                            float csharp2cuda_temp_220 = (a)[index];
                            (*(csharp2cuda_temp_219) = fabsf(__fsub_rn(csharp2cuda_temp_220, median)));
#line 895 "StatisticsModule.cs"
                            int* csharp2cuda_temp_217 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                        }
                    }
#line 897 "StatisticsModule.cs"
#line 897 "StatisticsModule.cs"
                    int csharp2cuda_temp_221 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_221, sorted, false);
#line 898 "StatisticsModule.cs"
#line 898 "StatisticsModule.cs"
                    float* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 898 "StatisticsModule.cs"
                    int csharp2cuda_temp_223 = (first)->count;
#line 898 "StatisticsModule.cs"
                    float csharp2cuda_temp_224 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_223, 0.5f);
                    (*(csharp2cuda_temp_222) = csharp2cuda_temp_224);
#line 899 "StatisticsModule.cs"
                    break;
                }
#line 901 "StatisticsModule.cs"
            case 13:
            case 14:
#line 903 "StatisticsModule.cs"
#line 905 "StatisticsModule.cs"
                int csharp2cuda_temp_225 = (first)->count;
#line 907 "StatisticsModule.cs"
                float* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 903 "StatisticsModule.cs"
                bool csharp2cuda_temp_227 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_225, ((opcode) == (13)), csharp2cuda_temp_226);
                if ((!(csharp2cuda_temp_227)))
                {
#line 908 "StatisticsModule.cs"
#line 908 "StatisticsModule.cs"
                    int* csharp2cuda_temp_228 = &((output)->valid);
                    (*(csharp2cuda_temp_228) = 0);
                }
#line 909 "StatisticsModule.cs"
                break;
#line 910 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 914 "StatisticsModule.cs"
                {
#line 915 "StatisticsModule.cs"
#line 915 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
                    if (((csharp2cuda_temp_229) <= (0)))
#line 916 "StatisticsModule.cs"
                    {
#line 917 "StatisticsModule.cs"
#line 917 "StatisticsModule.cs"
                        int* csharp2cuda_temp_230 = &((output)->valid);
                        (*(csharp2cuda_temp_230) = 0);
#line 918 "StatisticsModule.cs"
                        break;
                    }
#line 920 "StatisticsModule.cs"
#line 920 "StatisticsModule.cs"
                    bool csharp2cuda_temp_231;
#line 920 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 920 "StatisticsModule.cs"
                        csharp2cuda_temp_231 = ((opcode) == (21));
                    }
                    else
                    {
#line 920 "StatisticsModule.cs"
                        csharp2cuda_temp_231 = true;
                    }
                    if (csharp2cuda_temp_231)
#line 921 "StatisticsModule.cs"
                    {
#line 922 "StatisticsModule.cs"
#line 922 "StatisticsModule.cs"
                        float* csharp2cuda_temp_232 = &((output)->scalar_value);
#line 922 "StatisticsModule.cs"
                        int csharp2cuda_temp_233 = (first)->count;
#line 922 "StatisticsModule.cs"
                        float csharp2cuda_temp_234 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_233, ((opcode) == (21)));
                        (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
#line 923 "StatisticsModule.cs"
                        break;
                    }
#line 925 "StatisticsModule.cs"
#line 925 "StatisticsModule.cs"
                    float* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 925 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 925 "StatisticsModule.cs"
                    float csharp2cuda_temp_237 = mathblocks_statistics_variance(a, csharp2cuda_temp_236, ((opcode) == (22)));
                    (*(csharp2cuda_temp_235) = csharp2cuda_temp_237);
#line 926 "StatisticsModule.cs"
                    break;
                }
#line 928 "StatisticsModule.cs"
            case 17:
#line 929 "StatisticsModule.cs"
                {
#line 930 "StatisticsModule.cs"
#line 930 "StatisticsModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
#line 930 "StatisticsModule.cs"
                    bool csharp2cuda_temp_239;
#line 930 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_238) <= (0))))
                    {
#line 930 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 930 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = true;
                    }
                    if (csharp2cuda_temp_239)
#line 931 "StatisticsModule.cs"
                    {
#line 932 "StatisticsModule.cs"
#line 932 "StatisticsModule.cs"
                        int* csharp2cuda_temp_240 = &((output)->valid);
                        (*(csharp2cuda_temp_240) = 0);
#line 933 "StatisticsModule.cs"
                        break;
                    }
#line 935 "StatisticsModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
#line 935 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_241, scratch);
#line 936 "StatisticsModule.cs"
                    if (((csharp2cuda_i32_and(count, 1)) != (0)))
#line 937 "StatisticsModule.cs"
                    {
#line 938 "StatisticsModule.cs"
#line 938 "StatisticsModule.cs"
                        float* csharp2cuda_temp_242 = &((output)->scalar_value);
#line 938 "StatisticsModule.cs"
                        float csharp2cuda_temp_243 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_242) = csharp2cuda_temp_243);
#line 939 "StatisticsModule.cs"
                        break;
                    }
#line 942 "StatisticsModule.cs"
                    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 943 "StatisticsModule.cs"
                    int csharp2cuda_temp_244 = csharp2cuda_i32_div(count, 2);
#line 943 "StatisticsModule.cs"
                    float lower = (sorted)[csharp2cuda_i32_sub(csharp2cuda_temp_244, 1)];
#line 944 "StatisticsModule.cs"
                    int csharp2cuda_temp_245 = csharp2cuda_i32_div(count, 2);
#line 944 "StatisticsModule.cs"
                    float upper = (sorted)[csharp2cuda_temp_245];
#line 945 "StatisticsModule.cs"
                    float sum = __fadd_rn(lower, upper);
#line 946 "StatisticsModule.cs"
#line 946 "StatisticsModule.cs"
                    float* csharp2cuda_temp_246 = &((output)->scalar_value);
#line 946 "StatisticsModule.cs"
                    float csharp2cuda_temp_247;
#line 946 "StatisticsModule.cs"
                    if (isfinite(sum))
                    {
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = __fmul_rn(sum, 0.5f);
                    }
                    else
                    {
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = __fadd_rn(__fmul_rn(lower, 0.5f), __fmul_rn(upper, 0.5f));
                    }
                    (*(csharp2cuda_temp_246) = csharp2cuda_temp_247);
#line 947 "StatisticsModule.cs"
                    break;
                }
#line 949 "StatisticsModule.cs"
            case 19:
#line 950 "StatisticsModule.cs"
#line 950 "StatisticsModule.cs"
                float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 950 "StatisticsModule.cs"
                int csharp2cuda_temp_249 = (first)->count;
                (*(csharp2cuda_temp_248) = mathblocks_root_mean_square(a, csharp2cuda_temp_249));
#line 951 "StatisticsModule.cs"
                break;
#line 952 "StatisticsModule.cs"
            case 23:
#line 953 "StatisticsModule.cs"
                {
#line 954 "StatisticsModule.cs"
#line 954 "StatisticsModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 954 "StatisticsModule.cs"
                    bool csharp2cuda_temp_251;
#line 954 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_250) <= (0))))
                    {
#line 954 "StatisticsModule.cs"
                        int csharp2cuda_temp_252 = (first)->count;
#line 954 "StatisticsModule.cs"
                        int csharp2cuda_temp_253 = (second)->count;
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = ((csharp2cuda_temp_252) != (csharp2cuda_temp_253));
                    }
                    else
                    {
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = true;
                    }
#line 954 "StatisticsModule.cs"
                    bool csharp2cuda_temp_254;
#line 954 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_251))
                    {
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = true;
                    }
                    if (csharp2cuda_temp_254)
#line 955 "StatisticsModule.cs"
                    {
#line 956 "StatisticsModule.cs"
#line 956 "StatisticsModule.cs"
                        int* csharp2cuda_temp_255 = &((output)->valid);
                        (*(csharp2cuda_temp_255) = 0);
#line 957 "StatisticsModule.cs"
                        break;
                    }
#line 960 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 961 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 961 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_256);
#line 962 "StatisticsModule.cs"
                    int csharp2cuda_temp_257 = (first)->count;
#line 962 "StatisticsModule.cs"
                    int* order = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_257))));
#line 963 "StatisticsModule.cs"
#line 963 "StatisticsModule.cs"
                    int csharp2cuda_temp_258 = (first)->count;
#line 963 "StatisticsModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
                    mathblocks_statistics_sorted_ranks(a, csharp2cuda_temp_258, left_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_259));
#line 964 "StatisticsModule.cs"
#line 964 "StatisticsModule.cs"
                    int csharp2cuda_temp_260 = (first)->count;
#line 964 "StatisticsModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
                    mathblocks_statistics_sorted_ranks(b, csharp2cuda_temp_260, right_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_261));
#line 965 "StatisticsModule.cs"
#line 965 "StatisticsModule.cs"
                    float* csharp2cuda_temp_262 = &((output)->scalar_value);
#line 968 "StatisticsModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
#line 965 "StatisticsModule.cs"
                    float csharp2cuda_temp_264 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_263);
                    (*(csharp2cuda_temp_262) = csharp2cuda_temp_264);
#line 969 "StatisticsModule.cs"
                    break;
                }
#line 971 "StatisticsModule.cs"
            case 24:
#line 972 "StatisticsModule.cs"
                {
#line 973 "StatisticsModule.cs"
#line 973 "StatisticsModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 973 "StatisticsModule.cs"
                    int csharp2cuda_temp_266 = (second)->count;
#line 973 "StatisticsModule.cs"
                    bool csharp2cuda_temp_267;
#line 973 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_265) != (csharp2cuda_temp_266))))
                    {
#line 973 "StatisticsModule.cs"
                        csharp2cuda_temp_267 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 973 "StatisticsModule.cs"
                        csharp2cuda_temp_267 = true;
                    }
                    if (csharp2cuda_temp_267)
#line 974 "StatisticsModule.cs"
                    {
#line 975 "StatisticsModule.cs"
#line 975 "StatisticsModule.cs"
                        int* csharp2cuda_temp_268 = &((output)->valid);
                        (*(csharp2cuda_temp_268) = 0);
#line 976 "StatisticsModule.cs"
                        break;
                    }
#line 978 "StatisticsModule.cs"
                    int csharp2cuda_temp_269 = (first)->count;
#line 978 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_269, scratch);
#line 979 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 980 "StatisticsModule.cs"
#line 980 "StatisticsModule.cs"
                        int* csharp2cuda_temp_270 = &((output)->valid);
                        (*(csharp2cuda_temp_270) = 0);
                    }
                    else
                    {
#line 982 "StatisticsModule.cs"
#line 982 "StatisticsModule.cs"
                        float* csharp2cuda_temp_271 = &((output)->scalar_value);
#line 982 "StatisticsModule.cs"
                        float csharp2cuda_temp_272 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_271) = csharp2cuda_temp_272);
                    }
#line 983 "StatisticsModule.cs"
                    break;
                }
#line 985 "StatisticsModule.cs"
            case 25:
            case 26:
#line 987 "StatisticsModule.cs"
#line 987 "StatisticsModule.cs"
                int csharp2cuda_temp_273 = (first)->count;
#line 987 "StatisticsModule.cs"
                int csharp2cuda_temp_274 = (second)->count;
#line 987 "StatisticsModule.cs"
                bool csharp2cuda_temp_275;
#line 987 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_273) != (csharp2cuda_temp_274))))
                {
#line 991 "StatisticsModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 992 "StatisticsModule.cs"
                    int csharp2cuda_temp_277 = (second)->count;
#line 994 "StatisticsModule.cs"
                    float* csharp2cuda_temp_278 = &((output)->scalar_value);
#line 988 "StatisticsModule.cs"
                    bool csharp2cuda_temp_279 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_276, csharp2cuda_temp_277, ((opcode) == (26)), csharp2cuda_temp_278);
#line 987 "StatisticsModule.cs"
                    csharp2cuda_temp_275 = (!(csharp2cuda_temp_279));
                }
                else
                {
#line 987 "StatisticsModule.cs"
                    csharp2cuda_temp_275 = true;
                }
                if (csharp2cuda_temp_275)
                {
#line 995 "StatisticsModule.cs"
#line 995 "StatisticsModule.cs"
                    int* csharp2cuda_temp_280 = &((output)->valid);
                    (*(csharp2cuda_temp_280) = 0);
                }
#line 996 "StatisticsModule.cs"
                break;
        }
#line 998 "StatisticsModule.cs"
#line 998 "StatisticsModule.cs"
        bool csharp2cuda_temp_281 = (output)->valid;
#line 998 "StatisticsModule.cs"
        bool csharp2cuda_temp_282;
#line 998 "StatisticsModule.cs"
        if (csharp2cuda_temp_281)
        {
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_282 = ((opcode) != (2));
        }
        else
        {
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_282 = false;
        }
#line 998 "StatisticsModule.cs"
        bool csharp2cuda_temp_283;
#line 998 "StatisticsModule.cs"
        if (csharp2cuda_temp_282)
        {
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_283 = ((opcode) != (4));
        }
        else
        {
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_283 = false;
        }
#line 998 "StatisticsModule.cs"
        bool csharp2cuda_temp_284;
#line 998 "StatisticsModule.cs"
        if (csharp2cuda_temp_283)
        {
#line 998 "StatisticsModule.cs"
            float csharp2cuda_temp_285 = (output)->scalar_value;
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_284 = (!(isfinite(csharp2cuda_temp_285)));
        }
        else
        {
#line 998 "StatisticsModule.cs"
            csharp2cuda_temp_284 = false;
        }
        if (csharp2cuda_temp_284)
        {
#line 999 "StatisticsModule.cs"
#line 999 "StatisticsModule.cs"
            int* csharp2cuda_temp_286 = &((output)->valid);
            (*(csharp2cuda_temp_286) = 0);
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

#line 320 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 322 "StatisticsModule.cs"
{
#line 323 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 324 "StatisticsModule.cs"
    int run_start = 0;
#line 325 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 326 "StatisticsModule.cs"
    {
#line 326 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 327 "StatisticsModule.cs"
            {
#line 328 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 329 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 330 "StatisticsModule.cs"
                {
#line 331 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 332 "StatisticsModule.cs"
#line 332 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 332 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 332 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 333 "StatisticsModule.cs"
#line 333 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 334 "StatisticsModule.cs"
#line 334 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 326 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 337 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 338 "StatisticsModule.cs"
#line 338 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 418 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 426 "StatisticsModule.cs"
{
#line 427 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 428 "StatisticsModule.cs"
    {
#line 429 "StatisticsModule.cs"
#line 429 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 430 "StatisticsModule.cs"
        return false;
    }
#line 432 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 433 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 434 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 435 "StatisticsModule.cs"
    float* csharp2cuda_temp_1;
#line 435 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 435 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(second_half));
    }
    else
    {
#line 435 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(first_half));
    }
#line 435 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_1;
#line 436 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 438 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 439 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 440 "StatisticsModule.cs"
    int x_run_start = 0;
#line 441 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 442 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 443 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 444 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 445 "StatisticsModule.cs"
#line 445 "StatisticsModule.cs"
    float* csharp2cuda_temp_2 = &((y_values)[0]);
    (*(csharp2cuda_temp_2) = y_joint_value);
#line 446 "StatisticsModule.cs"
    {
#line 446 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 447 "StatisticsModule.cs"
            {
#line 448 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 449 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 450 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 451 "StatisticsModule.cs"
#line 451 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_4) = current_y);
#line 452 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 453 "StatisticsModule.cs"
                {
#line 454 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 455 "StatisticsModule.cs"
#line 455 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_5 = &(left_group_pairs);
#line 455 "StatisticsModule.cs"
                    long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 455 "StatisticsModule.cs"
                    long long csharp2cuda_temp_7 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_5) = csharp2cuda_i64_add(csharp2cuda_temp_6, csharp2cuda_temp_7));
#line 456 "StatisticsModule.cs"
#line 456 "StatisticsModule.cs"
                    int* csharp2cuda_temp_8 = &(x_run_start);
                    (*(csharp2cuda_temp_8) = index);
#line 457 "StatisticsModule.cs"
#line 457 "StatisticsModule.cs"
                    float* csharp2cuda_temp_9 = &(x_run_value);
                    (*(csharp2cuda_temp_9) = current_x);
#line 458 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 459 "StatisticsModule.cs"
#line 459 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_10 = &(joint_ties);
#line 459 "StatisticsModule.cs"
                    long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 459 "StatisticsModule.cs"
                    long long csharp2cuda_temp_12 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, csharp2cuda_temp_12));
#line 460 "StatisticsModule.cs"
#line 460 "StatisticsModule.cs"
                    int* csharp2cuda_temp_13 = &(joint_run_start);
                    (*(csharp2cuda_temp_13) = index);
#line 461 "StatisticsModule.cs"
#line 461 "StatisticsModule.cs"
                    float* csharp2cuda_temp_14 = &(y_joint_value);
                    (*(csharp2cuda_temp_14) = current_y);
                }
                else
                {
#line 463 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 464 "StatisticsModule.cs"
                    {
#line 465 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 466 "StatisticsModule.cs"
#line 466 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_15 = &(joint_ties);
#line 466 "StatisticsModule.cs"
                        long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 466 "StatisticsModule.cs"
                        long long csharp2cuda_temp_17 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 467 "StatisticsModule.cs"
#line 467 "StatisticsModule.cs"
                        int* csharp2cuda_temp_18 = &(joint_run_start);
                        (*(csharp2cuda_temp_18) = index);
#line 468 "StatisticsModule.cs"
#line 468 "StatisticsModule.cs"
                        float* csharp2cuda_temp_19 = &(y_joint_value);
                        (*(csharp2cuda_temp_19) = current_y);
                    }
                }
            }
#line 446 "StatisticsModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 471 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 472 "StatisticsModule.cs"
#line 472 "StatisticsModule.cs"
    long long* csharp2cuda_temp_20 = &(left_group_pairs);
#line 472 "StatisticsModule.cs"
    long long csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 472 "StatisticsModule.cs"
    long long csharp2cuda_temp_22 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_20) = csharp2cuda_i64_add(csharp2cuda_temp_21, csharp2cuda_temp_22));
#line 473 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 474 "StatisticsModule.cs"
#line 474 "StatisticsModule.cs"
    long long* csharp2cuda_temp_23 = &(joint_ties);
#line 474 "StatisticsModule.cs"
    long long csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
#line 474 "StatisticsModule.cs"
    long long csharp2cuda_temp_25 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_23) = csharp2cuda_i64_add(csharp2cuda_temp_24, csharp2cuda_temp_25));
#line 475 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 477 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 478 "StatisticsModule.cs"
    long long* csharp2cuda_temp_26 = &(discordant);
#line 478 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_26);
#line 479 "StatisticsModule.cs"
    long long csharp2cuda_temp_27 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 479 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_27, joint_ties);
#line 480 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 481 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 482 "StatisticsModule.cs"
#line 482 "StatisticsModule.cs"
    float* csharp2cuda_temp_28 = value;
#line 482 "StatisticsModule.cs"
    float csharp2cuda_temp_29 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 486 "StatisticsModule.cs"
#line 486 "StatisticsModule.cs"
    float csharp2cuda_temp_30 = *(value);
    return isfinite(csharp2cuda_temp_30);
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

#line 300 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 307 "StatisticsModule.cs"
{
#line 308 "StatisticsModule.cs"
    int order = 0;
#line 309 "StatisticsModule.cs"
#line 309 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 309 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 310 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 310 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 309 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 309 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 311 "StatisticsModule.cs"
        return false;
    }
#line 312 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 312 "StatisticsModule.cs"
    if (central)
    {
#line 312 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 312 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 312 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 313 "StatisticsModule.cs"
    float sum = 0.0f;
#line 314 "StatisticsModule.cs"
    {
#line 314 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 315 "StatisticsModule.cs"
#line 315 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 315 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 315 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 314 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 316 "StatisticsModule.cs"
#line 316 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 316 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 317 "StatisticsModule.cs"
#line 317 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 548 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 553 "StatisticsModule.cs"
{
#line 554 "StatisticsModule.cs"
    int average_count = 0;
#line 555 "StatisticsModule.cs"
    {
#line 555 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 556 "StatisticsModule.cs"
            {
#line 556 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 557 "StatisticsModule.cs"
#line 557 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 557 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 557 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 557 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 557 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 557 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 556 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 555 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 558 "StatisticsModule.cs"
    return average_count;
}

#line 563 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 569 "StatisticsModule.cs"
{
#line 570 "StatisticsModule.cs"
    int slope_count = 0;
#line 571 "StatisticsModule.cs"
    {
#line 571 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 572 "StatisticsModule.cs"
            {
#line 573 "StatisticsModule.cs"
                {
#line 573 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 574 "StatisticsModule.cs"
                        {
#line 575 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 575 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 575 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 577 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 578 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 579 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 580 "StatisticsModule.cs"
                            {
#line 581 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 581 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 581 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 582 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 583 "StatisticsModule.cs"
#line 583 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 583 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 583 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 583 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 584 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 585 "StatisticsModule.cs"
#line 585 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 585 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 585 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 573 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 571 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 589 "StatisticsModule.cs"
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

#line 489 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 495 "StatisticsModule.cs"
{
#line 496 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 497 "StatisticsModule.cs"
        return false;
    }
#line 499 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 500 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 501 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 502 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 503 "StatisticsModule.cs"
    {
#line 503 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 504 "StatisticsModule.cs"
            {
#line 505 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 505 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 506 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 507 "StatisticsModule.cs"
#line 507 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 507 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 508 "StatisticsModule.cs"
#line 508 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 508 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 508 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 508 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 508 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 508 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 503 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 510 "StatisticsModule.cs"
#line 510 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 510 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 511 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 512 "StatisticsModule.cs"
#line 512 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 512 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 512 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 513 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 512 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 512 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 515 "StatisticsModule.cs"
#line 515 "StatisticsModule.cs"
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

#line 341 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 348 "StatisticsModule.cs"
{
#line 349 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 350 "StatisticsModule.cs"
    const int run_width = 8;
#line 351 "StatisticsModule.cs"
    {
#line 351 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 352 "StatisticsModule.cs"
            {
#line 353 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 353 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 353 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 353 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 353 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 354 "StatisticsModule.cs"
                {
#line 354 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 355 "StatisticsModule.cs"
                        {
#line 356 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 357 "StatisticsModule.cs"
                            int position = index;
#line 358 "StatisticsModule.cs"
                            while (true)
                            {
#line 358 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 358 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 358 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 358 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 358 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 359 "StatisticsModule.cs"
                                {
#line 360 "StatisticsModule.cs"
#line 360 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 360 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 361 "StatisticsModule.cs"
#line 361 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 363 "StatisticsModule.cs"
#line 363 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 364 "StatisticsModule.cs"
#line 364 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 364 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 354 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 351 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 351 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 367 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 368 "StatisticsModule.cs"
    {
#line 369 "StatisticsModule.cs"
#line 369 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 370 "StatisticsModule.cs"
        return values;
    }
#line 372 "StatisticsModule.cs"
    float* source = values;
#line 373 "StatisticsModule.cs"
    float* target = buffer;
#line 374 "StatisticsModule.cs"
    {
#line 374 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 375 "StatisticsModule.cs"
            {
#line 376 "StatisticsModule.cs"
                int start = 0;
#line 377 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 378 "StatisticsModule.cs"
                    {
#line 379 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 380 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 380 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 380 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 380 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 380 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 381 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 381 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 381 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 381 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 381 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 382 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 382 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 382 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 382 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 382 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 383 "StatisticsModule.cs"
                        int left = start;
#line 384 "StatisticsModule.cs"
                        int right = middle;
#line 385 "StatisticsModule.cs"
                        int position = start;
#line 386 "StatisticsModule.cs"
                        while (true)
                        {
#line 386 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 386 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 386 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 386 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 387 "StatisticsModule.cs"
                            {
#line 388 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 389 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 390 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 391 "StatisticsModule.cs"
                                {
#line 392 "StatisticsModule.cs"
#line 392 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 392 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 393 "StatisticsModule.cs"
#line 393 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 393 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 393 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 394 "StatisticsModule.cs"
#line 394 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 397 "StatisticsModule.cs"
                                {
#line 398 "StatisticsModule.cs"
#line 398 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 398 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 398 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 399 "StatisticsModule.cs"
#line 399 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 402 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 403 "StatisticsModule.cs"
#line 403 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 403 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 403 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 403 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 403 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 403 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 404 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 405 "StatisticsModule.cs"
#line 405 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 405 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 405 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 405 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 405 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 405 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 406 "StatisticsModule.cs"
#line 406 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 408 "StatisticsModule.cs"
                float* sorted = target;
#line 409 "StatisticsModule.cs"
#line 409 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 410 "StatisticsModule.cs"
#line 410 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 411 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 412 "StatisticsModule.cs"
                    break;
                }
            }
#line 374 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 374 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 414 "StatisticsModule.cs"
#line 414 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 415 "StatisticsModule.cs"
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

#line 251 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer)
#line 258 "StatisticsModule.cs"
{
#line 259 "StatisticsModule.cs"
    int* sorted = mathblocks_stable_pair_index_sort(values, values, count, order, buffer, 1);
#line 260 "StatisticsModule.cs"
    int start = 0;
#line 261 "StatisticsModule.cs"
    while (true)
    {
        if (!(((start) < (count))))
            break;
#line 262 "StatisticsModule.cs"
        {
#line 263 "StatisticsModule.cs"
            int end = csharp2cuda_i32_add(start, 1);
#line 264 "StatisticsModule.cs"
            while (true)
            {
#line 264 "StatisticsModule.cs"
                bool csharp2cuda_temp_0;
#line 264 "StatisticsModule.cs"
                if (((end) < (count)))
                {
#line 264 "StatisticsModule.cs"
                    int csharp2cuda_temp_1 = (sorted)[end];
#line 264 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_temp_1];
#line 264 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = (sorted)[start];
#line 264 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_temp_3];
#line 264 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = ((csharp2cuda_temp_2) == (csharp2cuda_temp_4));
                }
                else
                {
#line 264 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = false;
                }
                if (!(csharp2cuda_temp_0))
                    break;
#line 265 "StatisticsModule.cs"
#line 265 "StatisticsModule.cs"
                int* csharp2cuda_temp_5 = &(end);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
#line 266 "StatisticsModule.cs"
            float rank = __fdiv_rn(__fadd_rn(__fadd_rn(((float)(start)), 1.0f), ((float)(end))), 2.0f);
#line 267 "StatisticsModule.cs"
            {
#line 267 "StatisticsModule.cs"
                int index = start;
                while (true)
                {
                    if (!(((index) < (end))))
                        break;
#line 268 "StatisticsModule.cs"
#line 268 "StatisticsModule.cs"
                    int csharp2cuda_temp_7 = (sorted)[index];
#line 268 "StatisticsModule.cs"
                    float* csharp2cuda_temp_8 = &((ranks)[csharp2cuda_temp_7]);
                    (*(csharp2cuda_temp_8) = rank);
#line 267 "StatisticsModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                }
            }
#line 269 "StatisticsModule.cs"
#line 269 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &(start);
            (*(csharp2cuda_temp_9) = end);
        }
    }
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

#line 518 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 526 "StatisticsModule.cs"
{
#line 527 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, weight_count);
#line 528 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 529 "StatisticsModule.cs"
    if ((!(variance)))
#line 530 "StatisticsModule.cs"
    {
#line 531 "StatisticsModule.cs"
#line 531 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 534 "StatisticsModule.cs"
    {
#line 535 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 536 "StatisticsModule.cs"
        {
#line 536 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 537 "StatisticsModule.cs"
                {
#line 538 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 538 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 539 "StatisticsModule.cs"
#line 539 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 539 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 539 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 536 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 541 "StatisticsModule.cs"
#line 541 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 541 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 543 "StatisticsModule.cs"
#line 543 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}