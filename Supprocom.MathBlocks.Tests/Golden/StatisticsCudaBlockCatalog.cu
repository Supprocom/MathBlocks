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

#line 200 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const double* values,
    int count,
    double* result,
    double* row_means);

#line 94 "StatisticsModule.cs"
__device__ double mathblocks_statistics_correlation_value(double covariance, double left_variance, double right_variance);

#line 387 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 106 "StatisticsModule.cs"
__device__ double mathblocks_statistics_distance_correlation_value(
    double covariance_square,
    double left_variance_square,
    double right_variance_square);

#line 247 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const double* left_values,
    const double* right_values,
    int count,
    double* value);

#line 49 "StatisticsModule.cs"
__device__ double mathblocks_statistics_mean(const double* values, int count);

#line 163 "StatisticsModule.cs"
__device__ double mathblocks_statistics_median(double* values, int count);

#line 227 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const double* values,
    int count,
    double order_value,
    bool central,
    double* value);

#line 343 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const double* values,
    int count,
    double* averages);

#line 358 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const double* x,
    const double* y,
    int count,
    double* slopes);

#line 119 "StatisticsModule.cs"
__device__ double mathblocks_statistics_pearson(
    const double* left,
    const double* right,
    int count);

#line 70 "StatisticsModule.cs"
__device__ double mathblocks_statistics_population_covariance(
    const double* left,
    const double* right,
    int count);

#line 55 "StatisticsModule.cs"
__device__ double mathblocks_statistics_population_variance(
    const double* values,
    int count);

#line 85 "StatisticsModule.cs"
__device__ double mathblocks_statistics_quotient_by_variance(double covariance, double variance);

#line 190 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const double* values,
    int count,
    double* result);

#line 172 "StatisticsModule.cs"
__device__ double mathblocks_statistics_rank_at(
    const double* values,
    int count,
    int index);

#line 285 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const double* values,
    int count,
    bool kurtosis,
    double* value);

#line 138 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const double* values,
    int count,
    double* result,
    bool descending);

#line 148 "StatisticsModule.cs"
__device__ double mathblocks_statistics_sorted_quantile(
    const double* sorted,
    int count,
    double probability);

#line 312 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const double* values,
    const double* weights,
    int count,
    bool variance,
    double* value);

#line 200 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const double* values,
    int count,
    double* result,
    double* row_means)
#line 206 "StatisticsModule.cs"
{
#line 207 "StatisticsModule.cs"
    double total_mean = 0.0;
#line 208 "StatisticsModule.cs"
    {
#line 208 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 209 "StatisticsModule.cs"
            {
#line 210 "StatisticsModule.cs"
#line 210 "StatisticsModule.cs"
                double* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0);
#line 211 "StatisticsModule.cs"
                {
#line 211 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 212 "StatisticsModule.cs"
                        {
#line 213 "StatisticsModule.cs"
                            double csharp2cuda_temp_3 = (values)[row];
#line 213 "StatisticsModule.cs"
                            double csharp2cuda_temp_4 = (values)[column];
#line 213 "StatisticsModule.cs"
                            double distance = fabs(__dsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 214 "StatisticsModule.cs"
#line 214 "StatisticsModule.cs"
                            double* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 215 "StatisticsModule.cs"
#line 215 "StatisticsModule.cs"
                            double* csharp2cuda_temp_6 = &((row_means)[row]);
#line 215 "StatisticsModule.cs"
                            double csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __dadd_rn(csharp2cuda_temp_7, distance));
#line 216 "StatisticsModule.cs"
#line 216 "StatisticsModule.cs"
                            double* csharp2cuda_temp_8 = &(total_mean);
#line 216 "StatisticsModule.cs"
                            double csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __dadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 211 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 218 "StatisticsModule.cs"
#line 218 "StatisticsModule.cs"
                double* csharp2cuda_temp_10 = &((row_means)[row]);
#line 218 "StatisticsModule.cs"
                double csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __ddiv_rn(csharp2cuda_temp_11, ((double)(count))));
            }
#line 208 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 220 "StatisticsModule.cs"
#line 220 "StatisticsModule.cs"
    double* csharp2cuda_temp_12 = &(total_mean);
#line 220 "StatisticsModule.cs"
    double csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __ddiv_rn(csharp2cuda_temp_13, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 221 "StatisticsModule.cs"
    {
#line 221 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 222 "StatisticsModule.cs"
            {
#line 222 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 223 "StatisticsModule.cs"
#line 223 "StatisticsModule.cs"
                    double* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 223 "StatisticsModule.cs"
                    double csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 224 "StatisticsModule.cs"
                    double csharp2cuda_temp_18 = (row_means)[row];
#line 224 "StatisticsModule.cs"
                    double csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __dsub_rn(csharp2cuda_temp_17, __dsub_rn(__dadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 222 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 221 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 94 "StatisticsModule.cs"
__device__ double mathblocks_statistics_correlation_value(double covariance, double left_variance, double right_variance)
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
    double denominator = __dmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 100 "StatisticsModule.cs"
    if ((!(isfinite(denominator))))
    {
#line 101 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 102 "StatisticsModule.cs"
    return __ddiv_rn(covariance, denominator);
}

#line 387 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 393 "StatisticsModule.cs"
{
#line 394 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 395 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 395 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 395 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 395 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 395 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 396 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 396 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 396 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 397 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 398 "StatisticsModule.cs"
    {
#line 399 "StatisticsModule.cs"
#line 399 "StatisticsModule.cs"
        double* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0);
#line 400 "StatisticsModule.cs"
#line 400 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 401 "StatisticsModule.cs"
#line 401 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 402 "StatisticsModule.cs"
#line 402 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 403 "StatisticsModule.cs"
#line 403 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 404 "StatisticsModule.cs"
#line 404 "StatisticsModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 404 "StatisticsModule.cs"
        bool csharp2cuda_temp_8;
#line 404 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 404 "StatisticsModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 404 "StatisticsModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 405 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 406 "StatisticsModule.cs"
#line 406 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 406 "StatisticsModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 406 "StatisticsModule.cs"
            bool csharp2cuda_temp_11;
#line 406 "StatisticsModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 406 "StatisticsModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 406 "StatisticsModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 408 "StatisticsModule.cs"
    __syncthreads();
#line 409 "StatisticsModule.cs"
#line 409 "StatisticsModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 410 "StatisticsModule.cs"
        return;
    }
#line 412 "StatisticsModule.cs"
    double* csharp2cuda_temp_13;
#line 412 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 412 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((double*)(nullptr));
    }
    else
    {
#line 412 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 412 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((double*)(csharp2cuda_temp_14));
    }
#line 412 "StatisticsModule.cs"
    const double* a = csharp2cuda_temp_13;
#line 413 "StatisticsModule.cs"
    double* csharp2cuda_temp_15;
#line 413 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 413 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((double*)(nullptr));
    }
    else
    {
#line 413 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 413 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((double*)(csharp2cuda_temp_16));
    }
#line 413 "StatisticsModule.cs"
    const double* b = csharp2cuda_temp_15;
#line 414 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 414 "StatisticsModule.cs"
    double* result = ((double*)(csharp2cuda_temp_17));
#line 415 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 415 "StatisticsModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_18));
#line 419 "StatisticsModule.cs"
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_19;
#line 419 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_20 = (first)->count;
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_19 = ((csharp2cuda_temp_20) > (0));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_19 = false;
    }
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_21;
#line 419 "StatisticsModule.cs"
    if (csharp2cuda_temp_19)
    {
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (first)->count;
#line 419 "StatisticsModule.cs"
        int csharp2cuda_temp_23 = (second)->count;
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_21 = ((csharp2cuda_temp_22) == (csharp2cuda_temp_23));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_21 = false;
    }
#line 419 "StatisticsModule.cs"
    bool csharp2cuda_temp_24;
#line 419 "StatisticsModule.cs"
    if (csharp2cuda_temp_21)
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_24 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 419 "StatisticsModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
#line 420 "StatisticsModule.cs"
    {
#line 421 "StatisticsModule.cs"
        {
#line 421 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 421 "StatisticsModule.cs"
                int csharp2cuda_temp_27 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_27))))
                    break;
#line 422 "StatisticsModule.cs"
                {
#line 423 "StatisticsModule.cs"
#line 423 "StatisticsModule.cs"
                    double* csharp2cuda_temp_28 = &((scratch)[index]);
#line 423 "StatisticsModule.cs"
                    int csharp2cuda_temp_29 = (first)->count;
#line 423 "StatisticsModule.cs"
                    double csharp2cuda_temp_30 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_29, index);
                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_30);
#line 424 "StatisticsModule.cs"
#line 424 "StatisticsModule.cs"
                    int csharp2cuda_temp_31 = (first)->count;
#line 424 "StatisticsModule.cs"
                    double* csharp2cuda_temp_32 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_31, index)]);
#line 424 "StatisticsModule.cs"
                    int csharp2cuda_temp_33 = (first)->count;
#line 424 "StatisticsModule.cs"
                    double csharp2cuda_temp_34 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_33, index);
                    (*(csharp2cuda_temp_32) = csharp2cuda_temp_34);
                }
#line 421 "StatisticsModule.cs"
                int* csharp2cuda_temp_25 = &(index);
#line 421 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = *(csharp2cuda_temp_25);
                (*(csharp2cuda_temp_25) = csharp2cuda_i32_add(csharp2cuda_temp_26, blockDim.x));
            }
        }
#line 426 "StatisticsModule.cs"
        __syncthreads();
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_35;
#line 434 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_36 = (first)->count;
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_35 = ((csharp2cuda_temp_36) > (0));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_35 = false;
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_37;
#line 434 "StatisticsModule.cs"
    if (csharp2cuda_temp_35)
    {
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (first)->count;
#line 434 "StatisticsModule.cs"
        int csharp2cuda_temp_39 = (second)->count;
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_37 = ((csharp2cuda_temp_38) == (csharp2cuda_temp_39));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_37 = false;
    }
#line 434 "StatisticsModule.cs"
    bool csharp2cuda_temp_40;
#line 434 "StatisticsModule.cs"
    if (csharp2cuda_temp_37)
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_40 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 434 "StatisticsModule.cs"
        csharp2cuda_temp_40 = false;
    }
#line 434 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_40;
#line 435 "StatisticsModule.cs"
    if (distance_parallel)
#line 436 "StatisticsModule.cs"
    {
#line 437 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 438 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 439 "StatisticsModule.cs"
        double* left_distances = scratch;
#line 440 "StatisticsModule.cs"
        double* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 441 "StatisticsModule.cs"
        double* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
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
                    double* csharp2cuda_temp_43 = &((row_means)[row]);
                    (*(csharp2cuda_temp_43) = 0.0);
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
                                double csharp2cuda_temp_45 = (a)[row];
#line 449 "StatisticsModule.cs"
                                double csharp2cuda_temp_46 = (a)[column];
#line 449 "StatisticsModule.cs"
                                double distance = fabs(__dsub_rn(csharp2cuda_temp_45, csharp2cuda_temp_46));
#line 450 "StatisticsModule.cs"
#line 450 "StatisticsModule.cs"
                                double* csharp2cuda_temp_47 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_47) = distance);
#line 451 "StatisticsModule.cs"
#line 451 "StatisticsModule.cs"
                                double* csharp2cuda_temp_48 = &((row_means)[row]);
#line 451 "StatisticsModule.cs"
                                double csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
                                (*(csharp2cuda_temp_48) = __dadd_rn(csharp2cuda_temp_49, distance));
#line 452 "StatisticsModule.cs"
#line 452 "StatisticsModule.cs"
                                double* csharp2cuda_temp_50 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 452 "StatisticsModule.cs"
                                double csharp2cuda_temp_51 = (b)[row];
#line 452 "StatisticsModule.cs"
                                double csharp2cuda_temp_52 = (b)[column];
                                (*(csharp2cuda_temp_50) = fabs(__dsub_rn(csharp2cuda_temp_51, csharp2cuda_temp_52)));
                            }
#line 447 "StatisticsModule.cs"
                            int* csharp2cuda_temp_44 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_44));
                        }
                    }
#line 454 "StatisticsModule.cs"
#line 454 "StatisticsModule.cs"
                    double* csharp2cuda_temp_53 = &((row_means)[row]);
#line 454 "StatisticsModule.cs"
                    double csharp2cuda_temp_54 = *(csharp2cuda_temp_53);
                    (*(csharp2cuda_temp_53) = __ddiv_rn(csharp2cuda_temp_54, ((double)(distance_count))));
                }
#line 444 "StatisticsModule.cs"
                int* csharp2cuda_temp_41 = &(row);
#line 444 "StatisticsModule.cs"
                int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, blockDim.x));
            }
        }
#line 456 "StatisticsModule.cs"
        __syncthreads();
#line 457 "StatisticsModule.cs"
        double left_total = 0.0;
#line 458 "StatisticsModule.cs"
        double right_total = 0.0;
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
                    double* csharp2cuda_temp_56 = &(left_total);
#line 462 "StatisticsModule.cs"
                    double csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
#line 462 "StatisticsModule.cs"
                    double csharp2cuda_temp_58 = (left_distances)[index];
                    (*(csharp2cuda_temp_56) = __dadd_rn(csharp2cuda_temp_57, csharp2cuda_temp_58));
#line 461 "StatisticsModule.cs"
                    int* csharp2cuda_temp_55 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                }
            }
#line 463 "StatisticsModule.cs"
#line 463 "StatisticsModule.cs"
            double* csharp2cuda_temp_59 = &(left_total);
#line 463 "StatisticsModule.cs"
            double csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
            (*(csharp2cuda_temp_59) = __ddiv_rn(csharp2cuda_temp_60, ((double)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 464 "StatisticsModule.cs"
#line 464 "StatisticsModule.cs"
            double* csharp2cuda_temp_61 = &((output)->scalar_value);
            (*(csharp2cuda_temp_61) = left_total);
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
                    double* csharp2cuda_temp_63 = &(right_total);
#line 469 "StatisticsModule.cs"
                    double csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 469 "StatisticsModule.cs"
                    double csharp2cuda_temp_65 = (right_distances)[index];
                    (*(csharp2cuda_temp_63) = __dadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 468 "StatisticsModule.cs"
                    int* csharp2cuda_temp_62 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
                }
            }
#line 470 "StatisticsModule.cs"
#line 470 "StatisticsModule.cs"
            double* csharp2cuda_temp_66 = &(right_total);
#line 470 "StatisticsModule.cs"
            double csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
            (*(csharp2cuda_temp_66) = __ddiv_rn(csharp2cuda_temp_67, ((double)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 472 "StatisticsModule.cs"
        __syncthreads();
#line 473 "StatisticsModule.cs"
        double left_mean = (output)->scalar_value;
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
                        double* csharp2cuda_temp_71 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 476 "StatisticsModule.cs"
                        double csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 477 "StatisticsModule.cs"
                        double csharp2cuda_temp_73 = (row_means)[row];
#line 477 "StatisticsModule.cs"
                        double csharp2cuda_temp_74 = (row_means)[column];
                        (*(csharp2cuda_temp_71) = __dsub_rn(csharp2cuda_temp_72, __dsub_rn(__dadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), left_mean)));
#line 475 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                    }
                }
#line 474 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 474 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
            }
        }
#line 478 "StatisticsModule.cs"
        __syncthreads();
#line 479 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 480 "StatisticsModule.cs"
#line 480 "StatisticsModule.cs"
            double* csharp2cuda_temp_75 = &((output)->scalar_value);
            (*(csharp2cuda_temp_75) = right_total);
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
                    double* csharp2cuda_temp_78 = &((row_means)[row]);
                    (*(csharp2cuda_temp_78) = 0.0);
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
                            double* csharp2cuda_temp_80 = &((row_means)[row]);
#line 485 "StatisticsModule.cs"
                            double csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
#line 485 "StatisticsModule.cs"
                            double csharp2cuda_temp_82 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_80) = __dadd_rn(csharp2cuda_temp_81, csharp2cuda_temp_82));
#line 484 "StatisticsModule.cs"
                            int* csharp2cuda_temp_79 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_79));
                        }
                    }
#line 486 "StatisticsModule.cs"
#line 486 "StatisticsModule.cs"
                    double* csharp2cuda_temp_83 = &((row_means)[row]);
#line 486 "StatisticsModule.cs"
                    double csharp2cuda_temp_84 = *(csharp2cuda_temp_83);
                    (*(csharp2cuda_temp_83) = __ddiv_rn(csharp2cuda_temp_84, ((double)(distance_count))));
                }
#line 481 "StatisticsModule.cs"
                int* csharp2cuda_temp_76 = &(row);
#line 481 "StatisticsModule.cs"
                int csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                (*(csharp2cuda_temp_76) = csharp2cuda_i32_add(csharp2cuda_temp_77, blockDim.x));
            }
        }
#line 488 "StatisticsModule.cs"
        __syncthreads();
#line 489 "StatisticsModule.cs"
        double right_mean = (output)->scalar_value;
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
                        double* csharp2cuda_temp_88 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 492 "StatisticsModule.cs"
                        double csharp2cuda_temp_89 = *(csharp2cuda_temp_88);
#line 493 "StatisticsModule.cs"
                        double csharp2cuda_temp_90 = (row_means)[row];
#line 493 "StatisticsModule.cs"
                        double csharp2cuda_temp_91 = (row_means)[column];
                        (*(csharp2cuda_temp_88) = __dsub_rn(csharp2cuda_temp_89, __dsub_rn(__dadd_rn(csharp2cuda_temp_90, csharp2cuda_temp_91), right_mean)));
#line 491 "StatisticsModule.cs"
                        int* csharp2cuda_temp_87 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_87));
                    }
                }
#line 490 "StatisticsModule.cs"
                int* csharp2cuda_temp_85 = &(row);
#line 490 "StatisticsModule.cs"
                int csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
                (*(csharp2cuda_temp_85) = csharp2cuda_i32_add(csharp2cuda_temp_86, blockDim.x));
            }
        }
#line 494 "StatisticsModule.cs"
        __syncthreads();
#line 495 "StatisticsModule.cs"
        double covariance_moment = 0.0;
#line 496 "StatisticsModule.cs"
        double left_moment = 0.0;
#line 497 "StatisticsModule.cs"
        double right_moment = 0.0;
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
                    double* csharp2cuda_temp_93 = &(covariance_moment);
#line 500 "StatisticsModule.cs"
                    double csharp2cuda_temp_94 = *(csharp2cuda_temp_93);
#line 500 "StatisticsModule.cs"
                    double csharp2cuda_temp_95 = (left_distances)[index];
#line 500 "StatisticsModule.cs"
                    double csharp2cuda_temp_96 = (right_distances)[index];
                    (*(csharp2cuda_temp_93) = __dadd_rn(csharp2cuda_temp_94, __dmul_rn(csharp2cuda_temp_95, csharp2cuda_temp_96)));
#line 499 "StatisticsModule.cs"
                    int* csharp2cuda_temp_92 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_92));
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
                    double* csharp2cuda_temp_98 = &(left_moment);
#line 503 "StatisticsModule.cs"
                    double csharp2cuda_temp_99 = *(csharp2cuda_temp_98);
#line 503 "StatisticsModule.cs"
                    double csharp2cuda_temp_100 = (left_distances)[index];
#line 503 "StatisticsModule.cs"
                    double csharp2cuda_temp_101 = (left_distances)[index];
                    (*(csharp2cuda_temp_98) = __dadd_rn(csharp2cuda_temp_99, __dmul_rn(csharp2cuda_temp_100, csharp2cuda_temp_101)));
#line 502 "StatisticsModule.cs"
                    int* csharp2cuda_temp_97 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_97));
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
                    double* csharp2cuda_temp_103 = &(right_moment);
#line 506 "StatisticsModule.cs"
                    double csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
#line 506 "StatisticsModule.cs"
                    double csharp2cuda_temp_105 = (right_distances)[index];
#line 506 "StatisticsModule.cs"
                    double csharp2cuda_temp_106 = (right_distances)[index];
                    (*(csharp2cuda_temp_103) = __dadd_rn(csharp2cuda_temp_104, __dmul_rn(csharp2cuda_temp_105, csharp2cuda_temp_106)));
#line 505 "StatisticsModule.cs"
                    int* csharp2cuda_temp_102 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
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
            double* csharp2cuda_temp_107 = &((scratch)[0]);
            (*(csharp2cuda_temp_107) = covariance_moment);
        }
#line 510 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
            double* csharp2cuda_temp_108 = &((scratch)[1]);
            (*(csharp2cuda_temp_108) = left_moment);
        }
#line 512 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 513 "StatisticsModule.cs"
#line 513 "StatisticsModule.cs"
            double* csharp2cuda_temp_109 = &((scratch)[2]);
            (*(csharp2cuda_temp_109) = right_moment);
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
                    double csharp2cuda_temp_110 = (second)->scalar_value;
#line 524 "StatisticsModule.cs"
                    int* csharp2cuda_temp_111 = &(lag);
#line 524 "StatisticsModule.cs"
                    bool csharp2cuda_temp_112 = mathblocks_sequence_positive_integer(csharp2cuda_temp_110, csharp2cuda_temp_111);
#line 524 "StatisticsModule.cs"
                    bool csharp2cuda_temp_113;
#line 524 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_112))))
                    {
#line 524 "StatisticsModule.cs"
                        int csharp2cuda_temp_114 = (first)->count;
#line 524 "StatisticsModule.cs"
                        csharp2cuda_temp_113 = ((lag) >= (csharp2cuda_temp_114));
                    }
                    else
                    {
#line 524 "StatisticsModule.cs"
                        csharp2cuda_temp_113 = true;
                    }
                    if (csharp2cuda_temp_113)
#line 525 "StatisticsModule.cs"
                    {
#line 526 "StatisticsModule.cs"
#line 526 "StatisticsModule.cs"
                        int* csharp2cuda_temp_115 = &((output)->valid);
                        (*(csharp2cuda_temp_115) = 0);
#line 527 "StatisticsModule.cs"
                        break;
                    }
#line 529 "StatisticsModule.cs"
                    int csharp2cuda_temp_116 = (first)->count;
#line 529 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_116, lag);
#line 530 "StatisticsModule.cs"
#line 530 "StatisticsModule.cs"
                    double* csharp2cuda_temp_117 = &((output)->scalar_value);
#line 530 "StatisticsModule.cs"
                    double csharp2cuda_temp_118 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_117) = csharp2cuda_temp_118);
#line 531 "StatisticsModule.cs"
                    break;
                }
#line 533 "StatisticsModule.cs"
            case 1:
            case 18:
#line 535 "StatisticsModule.cs"
#line 537 "StatisticsModule.cs"
                int csharp2cuda_temp_119 = (first)->count;
#line 538 "StatisticsModule.cs"
                double csharp2cuda_temp_120 = (second)->scalar_value;
#line 540 "StatisticsModule.cs"
                double* csharp2cuda_temp_121 = &((output)->scalar_value);
#line 535 "StatisticsModule.cs"
                bool csharp2cuda_temp_122 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_119, csharp2cuda_temp_120, ((opcode) == (1)), csharp2cuda_temp_121);
                if ((!(csharp2cuda_temp_122)))
                {
#line 541 "StatisticsModule.cs"
#line 541 "StatisticsModule.cs"
                    int* csharp2cuda_temp_123 = &((output)->valid);
                    (*(csharp2cuda_temp_123) = 0);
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
                    bool csharp2cuda_temp_124 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_124)))
                    {
#line 548 "StatisticsModule.cs"
                        break;
                    }
#line 549 "StatisticsModule.cs"
#line 549 "StatisticsModule.cs"
                    bool csharp2cuda_temp_125;
#line 549 "StatisticsModule.cs"
                    if (!(((rows) <= (0))))
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = ((columns) <= (0));
                    }
                    else
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_125 = true;
                    }
#line 549 "StatisticsModule.cs"
                    bool csharp2cuda_temp_126;
#line 549 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_125))
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_126 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 549 "StatisticsModule.cs"
                        csharp2cuda_temp_126 = true;
                    }
                    if (csharp2cuda_temp_126)
#line 550 "StatisticsModule.cs"
                    {
#line 551 "StatisticsModule.cs"
#line 551 "StatisticsModule.cs"
                        int* csharp2cuda_temp_127 = &((output)->valid);
                        (*(csharp2cuda_temp_127) = 0);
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
                                double* csharp2cuda_temp_129 = &((scratch)[column]);
                                (*(csharp2cuda_temp_129) = 0.0);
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
                                        double* csharp2cuda_temp_131 = &((scratch)[column]);
#line 558 "StatisticsModule.cs"
                                        double csharp2cuda_temp_132 = *(csharp2cuda_temp_131);
#line 558 "StatisticsModule.cs"
                                        double csharp2cuda_temp_133 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 558 "StatisticsModule.cs"
                                        double csharp2cuda_temp_134 = __ddiv_rn(csharp2cuda_temp_133, ((double)(rows)));
                                        (*(csharp2cuda_temp_131) = __dadd_rn(csharp2cuda_temp_132, csharp2cuda_temp_134));
#line 557 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_130 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_130));
                                    }
                                }
                            }
#line 554 "StatisticsModule.cs"
                            int* csharp2cuda_temp_128 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_128));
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
                                            double sum = 0.0;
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
                                                        double* csharp2cuda_temp_138 = &(sum);
#line 567 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
#line 567 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_140 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 567 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_141 = (scratch)[left];
#line 568 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_142 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 568 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_143 = (scratch)[right];
                                                        (*(csharp2cuda_temp_138) = __dadd_rn(csharp2cuda_temp_139, __dmul_rn(__dsub_rn(csharp2cuda_temp_140, csharp2cuda_temp_141), __dsub_rn(csharp2cuda_temp_142, csharp2cuda_temp_143))));
                                                    }
#line 565 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_137 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_137));
                                                }
                                            }
#line 570 "StatisticsModule.cs"
                                            double covariance = __ddiv_rn(sum, ((double)(rows)));
#line 571 "StatisticsModule.cs"
#line 571 "StatisticsModule.cs"
                                            double* csharp2cuda_temp_144 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_144) = covariance);
#line 572 "StatisticsModule.cs"
#line 572 "StatisticsModule.cs"
                                            double* csharp2cuda_temp_145 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_145) = covariance);
#line 573 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 573 "StatisticsModule.cs"
#line 573 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_146 = &((output)->valid);
                                                (*(csharp2cuda_temp_146) = 0);
                                            }
                                        }
#line 562 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_136 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                    }
                                }
                            }
#line 560 "StatisticsModule.cs"
                            int* csharp2cuda_temp_135 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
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
                    bool csharp2cuda_temp_147;
#line 581 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 581 "StatisticsModule.cs"
                        int csharp2cuda_temp_148 = (second)->count;
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = ((count) != (csharp2cuda_temp_148));
                    }
                    else
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = true;
                    }
#line 581 "StatisticsModule.cs"
                    bool csharp2cuda_temp_149;
#line 581 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_147))
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_149 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 581 "StatisticsModule.cs"
                        csharp2cuda_temp_149 = true;
                    }
                    if (csharp2cuda_temp_149)
#line 582 "StatisticsModule.cs"
                    {
#line 583 "StatisticsModule.cs"
#line 583 "StatisticsModule.cs"
                        int* csharp2cuda_temp_150 = &((output)->valid);
                        (*(csharp2cuda_temp_150) = 0);
#line 584 "StatisticsModule.cs"
                        break;
                    }
#line 586 "StatisticsModule.cs"
                    double covariance_square = (scratch)[0];
#line 587 "StatisticsModule.cs"
                    double left_variance_square = (scratch)[1];
#line 588 "StatisticsModule.cs"
                    double right_variance_square = (scratch)[2];
#line 589 "StatisticsModule.cs"
#line 589 "StatisticsModule.cs"
                    double* csharp2cuda_temp_151 = &(covariance_square);
#line 589 "StatisticsModule.cs"
                    double csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                    (*(csharp2cuda_temp_151) = __ddiv_rn(csharp2cuda_temp_152, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 590 "StatisticsModule.cs"
#line 590 "StatisticsModule.cs"
                    double* csharp2cuda_temp_153 = &(left_variance_square);
#line 590 "StatisticsModule.cs"
                    double csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
                    (*(csharp2cuda_temp_153) = __ddiv_rn(csharp2cuda_temp_154, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 591 "StatisticsModule.cs"
#line 591 "StatisticsModule.cs"
                    double* csharp2cuda_temp_155 = &(right_variance_square);
#line 591 "StatisticsModule.cs"
                    double csharp2cuda_temp_156 = *(csharp2cuda_temp_155);
                    (*(csharp2cuda_temp_155) = __ddiv_rn(csharp2cuda_temp_156, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 592 "StatisticsModule.cs"
#line 592 "StatisticsModule.cs"
                    double* csharp2cuda_temp_157 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_157) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 594 "StatisticsModule.cs"
                    break;
                }
#line 596 "StatisticsModule.cs"
            case 4:
#line 597 "StatisticsModule.cs"
                {
#line 598 "StatisticsModule.cs"
#line 598 "StatisticsModule.cs"
                    int csharp2cuda_temp_158 = (second)->count;
#line 598 "StatisticsModule.cs"
                    bool csharp2cuda_temp_159 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_158, 1));
                    if ((!(csharp2cuda_temp_159)))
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
                            int csharp2cuda_temp_161 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_161))))
                                break;
#line 601 "StatisticsModule.cs"
                            {
#line 602 "StatisticsModule.cs"
#line 602 "StatisticsModule.cs"
                                double csharp2cuda_temp_162 = (b)[index];
#line 602 "StatisticsModule.cs"
                                double csharp2cuda_temp_163 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_162) <= (csharp2cuda_temp_163)))
#line 603 "StatisticsModule.cs"
                                {
#line 604 "StatisticsModule.cs"
#line 604 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_164 = &((output)->valid);
                                    (*(csharp2cuda_temp_164) = 0);
#line 605 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 600 "StatisticsModule.cs"
                            int* csharp2cuda_temp_160 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_160));
                        }
                    }
#line 608 "StatisticsModule.cs"
                    {
#line 608 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 608 "StatisticsModule.cs"
                            bool csharp2cuda_temp_166 = (output)->valid;
#line 608 "StatisticsModule.cs"
                            bool csharp2cuda_temp_167;
#line 608 "StatisticsModule.cs"
                            if (csharp2cuda_temp_166)
                            {
#line 608 "StatisticsModule.cs"
                                int csharp2cuda_temp_168 = (output)->count;
#line 608 "StatisticsModule.cs"
                                csharp2cuda_temp_167 = ((index) < (csharp2cuda_temp_168));
                            }
                            else
                            {
#line 608 "StatisticsModule.cs"
                                csharp2cuda_temp_167 = false;
                            }
                            if (!(csharp2cuda_temp_167))
                                break;
#line 609 "StatisticsModule.cs"
#line 609 "StatisticsModule.cs"
                            double* csharp2cuda_temp_169 = &((result)[index]);
                            (*(csharp2cuda_temp_169) = 0.0);
#line 608 "StatisticsModule.cs"
                            int* csharp2cuda_temp_165 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_165));
                        }
                    }
#line 610 "StatisticsModule.cs"
                    {
#line 610 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 610 "StatisticsModule.cs"
                            bool csharp2cuda_temp_171 = (output)->valid;
#line 610 "StatisticsModule.cs"
                            bool csharp2cuda_temp_172;
#line 610 "StatisticsModule.cs"
                            if (csharp2cuda_temp_171)
                            {
#line 610 "StatisticsModule.cs"
                                int csharp2cuda_temp_173 = (first)->count;
#line 610 "StatisticsModule.cs"
                                csharp2cuda_temp_172 = ((value_index) < (csharp2cuda_temp_173));
                            }
                            else
                            {
#line 610 "StatisticsModule.cs"
                                csharp2cuda_temp_172 = false;
                            }
                            if (!(csharp2cuda_temp_172))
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
                                        int csharp2cuda_temp_174 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 616 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_174);
#line 617 "StatisticsModule.cs"
#line 617 "StatisticsModule.cs"
                                        double csharp2cuda_temp_175 = (a)[value_index];
#line 617 "StatisticsModule.cs"
                                        double csharp2cuda_temp_176 = (b)[middle];
                                        if (((csharp2cuda_temp_175) <= (csharp2cuda_temp_176)))
                                        {
#line 618 "StatisticsModule.cs"
#line 618 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_177 = &(upper);
                                            (*(csharp2cuda_temp_177) = middle);
                                        }
                                        else
                                        {
#line 620 "StatisticsModule.cs"
#line 620 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_178 = &(lower);
                                            (*(csharp2cuda_temp_178) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 622 "StatisticsModule.cs"
#line 622 "StatisticsModule.cs"
                                double* csharp2cuda_temp_179 = &((result)[lower]);
#line 622 "StatisticsModule.cs"
                                double csharp2cuda_temp_180 = *(csharp2cuda_temp_179);
                                (*(csharp2cuda_temp_179) = __dadd_rn(csharp2cuda_temp_180, 1.0));
                            }
#line 610 "StatisticsModule.cs"
                            int* csharp2cuda_temp_170 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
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
                    int csharp2cuda_temp_181 = (first)->count;
#line 628 "StatisticsModule.cs"
                    bool csharp2cuda_temp_182;
#line 628 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_181) <= (0))))
                    {
#line 628 "StatisticsModule.cs"
                        csharp2cuda_temp_182 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 628 "StatisticsModule.cs"
                        csharp2cuda_temp_182 = true;
                    }
                    if (csharp2cuda_temp_182)
#line 629 "StatisticsModule.cs"
                    {
#line 630 "StatisticsModule.cs"
#line 630 "StatisticsModule.cs"
                        int* csharp2cuda_temp_183 = &((output)->valid);
                        (*(csharp2cuda_temp_183) = 0);
#line 631 "StatisticsModule.cs"
                        break;
                    }
#line 633 "StatisticsModule.cs"
#line 633 "StatisticsModule.cs"
                    int csharp2cuda_temp_184 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_184, scratch, false);
#line 634 "StatisticsModule.cs"
#line 634 "StatisticsModule.cs"
                    double* csharp2cuda_temp_185 = &((output)->scalar_value);
#line 635 "StatisticsModule.cs"
                    int csharp2cuda_temp_186 = (first)->count;
#line 635 "StatisticsModule.cs"
                    double csharp2cuda_temp_187 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_186, 0.75);
#line 636 "StatisticsModule.cs"
                    int csharp2cuda_temp_188 = (first)->count;
#line 636 "StatisticsModule.cs"
                    double csharp2cuda_temp_189 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_188, 0.25);
                    (*(csharp2cuda_temp_185) = __dsub_rn(csharp2cuda_temp_187, csharp2cuda_temp_189));
#line 637 "StatisticsModule.cs"
                    break;
                }
#line 639 "StatisticsModule.cs"
            case 6:
#line 640 "StatisticsModule.cs"
#line 640 "StatisticsModule.cs"
                int csharp2cuda_temp_190 = (first)->count;
#line 640 "StatisticsModule.cs"
                int csharp2cuda_temp_191 = (second)->count;
#line 640 "StatisticsModule.cs"
                bool csharp2cuda_temp_192;
#line 640 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_190) != (csharp2cuda_temp_191))))
                {
#line 641 "StatisticsModule.cs"
                    int csharp2cuda_temp_193 = (first)->count;
#line 641 "StatisticsModule.cs"
                    double* csharp2cuda_temp_194 = &((output)->scalar_value);
#line 641 "StatisticsModule.cs"
                    bool csharp2cuda_temp_195 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_193, csharp2cuda_temp_194);
#line 640 "StatisticsModule.cs"
                    csharp2cuda_temp_192 = (!(csharp2cuda_temp_195));
                }
                else
                {
#line 640 "StatisticsModule.cs"
                    csharp2cuda_temp_192 = true;
                }
                if (csharp2cuda_temp_192)
                {
#line 642 "StatisticsModule.cs"
#line 642 "StatisticsModule.cs"
                    int* csharp2cuda_temp_196 = &((output)->valid);
                    (*(csharp2cuda_temp_196) = 0);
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
                    int csharp2cuda_temp_197 = (first)->count;
#line 651 "StatisticsModule.cs"
                    bool csharp2cuda_temp_198;
#line 651 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_197) <= (0))))
                    {
#line 651 "StatisticsModule.cs"
                        int csharp2cuda_temp_199 = (first)->count;
#line 651 "StatisticsModule.cs"
                        int csharp2cuda_temp_200 = (second)->count;
#line 651 "StatisticsModule.cs"
                        csharp2cuda_temp_198 = ((csharp2cuda_temp_199) != (csharp2cuda_temp_200));
                    }
                    else
                    {
#line 651 "StatisticsModule.cs"
                        csharp2cuda_temp_198 = true;
                    }
                    if (csharp2cuda_temp_198)
#line 652 "StatisticsModule.cs"
                    {
#line 653 "StatisticsModule.cs"
#line 653 "StatisticsModule.cs"
                        int* csharp2cuda_temp_201 = &((output)->valid);
                        (*(csharp2cuda_temp_201) = 0);
#line 654 "StatisticsModule.cs"
                        break;
                    }
#line 656 "StatisticsModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 656 "StatisticsModule.cs"
                    double covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_202);
#line 657 "StatisticsModule.cs"
#line 657 "StatisticsModule.cs"
                    bool csharp2cuda_temp_203;
#line 657 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 657 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = ((opcode) == (20));
                    }
                    else
                    {
#line 657 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = true;
                    }
                    if (csharp2cuda_temp_203)
#line 658 "StatisticsModule.cs"
                    {
#line 659 "StatisticsModule.cs"
#line 659 "StatisticsModule.cs"
                        double* csharp2cuda_temp_204 = &((output)->scalar_value);
#line 659 "StatisticsModule.cs"
                        double csharp2cuda_temp_205;
#line 659 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 659 "StatisticsModule.cs"
                            csharp2cuda_temp_205 = covariance;
                        }
                        else
                        {
#line 661 "StatisticsModule.cs"
                            int csharp2cuda_temp_206 = (first)->count;
#line 661 "StatisticsModule.cs"
                            int csharp2cuda_temp_207 = (first)->count;
#line 659 "StatisticsModule.cs"
                            csharp2cuda_temp_205 = __ddiv_rn(__dmul_rn(covariance, ((double)(csharp2cuda_temp_206))), __dsub_rn(((double)(csharp2cuda_temp_207)), 1.0));
                        }
                        (*(csharp2cuda_temp_204) = csharp2cuda_temp_205);
                    }
                    else
                    {
#line 663 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 664 "StatisticsModule.cs"
                        {
#line 665 "StatisticsModule.cs"
#line 665 "StatisticsModule.cs"
                            double* csharp2cuda_temp_208 = &((output)->scalar_value);
#line 666 "StatisticsModule.cs"
                            int csharp2cuda_temp_209 = (first)->count;
#line 666 "StatisticsModule.cs"
                            double csharp2cuda_temp_210 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_209);
                            (*(csharp2cuda_temp_208) = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_210));
                        }
                        else
                        {
#line 668 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 669 "StatisticsModule.cs"
                            {
#line 671 "StatisticsModule.cs"
                                int csharp2cuda_temp_211 = (first)->count;
#line 671 "StatisticsModule.cs"
                                double csharp2cuda_temp_212 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_211);
#line 670 "StatisticsModule.cs"
                                double slope = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_212);
#line 672 "StatisticsModule.cs"
#line 672 "StatisticsModule.cs"
                                double* csharp2cuda_temp_213 = &((output)->scalar_value);
#line 672 "StatisticsModule.cs"
                                int csharp2cuda_temp_214 = (first)->count;
#line 672 "StatisticsModule.cs"
                                double csharp2cuda_temp_215 = mathblocks_statistics_mean(b, csharp2cuda_temp_214);
#line 673 "StatisticsModule.cs"
                                int csharp2cuda_temp_216 = (first)->count;
#line 673 "StatisticsModule.cs"
                                double csharp2cuda_temp_217 = mathblocks_statistics_mean(a, csharp2cuda_temp_216);
                                (*(csharp2cuda_temp_213) = __dsub_rn(csharp2cuda_temp_215, __dmul_rn(slope, csharp2cuda_temp_217)));
                            }
                            else
#line 676 "StatisticsModule.cs"
                            {
#line 679 "StatisticsModule.cs"
                                int csharp2cuda_temp_218 = (first)->count;
#line 679 "StatisticsModule.cs"
                                double csharp2cuda_temp_219 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_218);
#line 680 "StatisticsModule.cs"
                                int csharp2cuda_temp_220 = (first)->count;
#line 680 "StatisticsModule.cs"
                                double csharp2cuda_temp_221 = mathblocks_statistics_population_variance(b, csharp2cuda_temp_220);
#line 677 "StatisticsModule.cs"
                                double correlation = mathblocks_statistics_correlation_value(covariance, csharp2cuda_temp_219, csharp2cuda_temp_221);
#line 681 "StatisticsModule.cs"
#line 681 "StatisticsModule.cs"
                                double* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 681 "StatisticsModule.cs"
                                double csharp2cuda_temp_223;
#line 681 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 681 "StatisticsModule.cs"
                                    csharp2cuda_temp_223 = __dmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 681 "StatisticsModule.cs"
                                    csharp2cuda_temp_223 = correlation;
                                }
                                (*(csharp2cuda_temp_222) = csharp2cuda_temp_223);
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
                    int csharp2cuda_temp_224 = (first)->count;
#line 687 "StatisticsModule.cs"
                    bool csharp2cuda_temp_225;
#line 687 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_224) <= (0))))
                    {
#line 687 "StatisticsModule.cs"
                        csharp2cuda_temp_225 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 687 "StatisticsModule.cs"
                        csharp2cuda_temp_225 = true;
                    }
                    if (csharp2cuda_temp_225)
#line 688 "StatisticsModule.cs"
                    {
#line 689 "StatisticsModule.cs"
#line 689 "StatisticsModule.cs"
                        int* csharp2cuda_temp_226 = &((output)->valid);
                        (*(csharp2cuda_temp_226) = 0);
#line 690 "StatisticsModule.cs"
                        break;
                    }
#line 692 "StatisticsModule.cs"
                    double* sorted = scratch;
#line 693 "StatisticsModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
#line 693 "StatisticsModule.cs"
                    double* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_227);
#line 694 "StatisticsModule.cs"
#line 694 "StatisticsModule.cs"
                    int csharp2cuda_temp_228 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_228, sorted, false);
#line 695 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
#line 695 "StatisticsModule.cs"
                    double median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_229, 0.5);
#line 696 "StatisticsModule.cs"
                    {
#line 696 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 696 "StatisticsModule.cs"
                            int csharp2cuda_temp_231 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_231))))
                                break;
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
                            double* csharp2cuda_temp_232 = &((deviations)[index]);
#line 697 "StatisticsModule.cs"
                            double csharp2cuda_temp_233 = (a)[index];
                            (*(csharp2cuda_temp_232) = fabs(__dsub_rn(csharp2cuda_temp_233, median)));
#line 696 "StatisticsModule.cs"
                            int* csharp2cuda_temp_230 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_230));
                        }
                    }
#line 698 "StatisticsModule.cs"
#line 698 "StatisticsModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_234, sorted, false);
#line 699 "StatisticsModule.cs"
#line 699 "StatisticsModule.cs"
                    double* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 699 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 699 "StatisticsModule.cs"
                    double csharp2cuda_temp_237 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_236, 0.5);
                    (*(csharp2cuda_temp_235) = csharp2cuda_temp_237);
#line 700 "StatisticsModule.cs"
                    break;
                }
#line 702 "StatisticsModule.cs"
            case 13:
            case 14:
#line 704 "StatisticsModule.cs"
#line 706 "StatisticsModule.cs"
                int csharp2cuda_temp_238 = (first)->count;
#line 708 "StatisticsModule.cs"
                double* csharp2cuda_temp_239 = &((output)->scalar_value);
#line 704 "StatisticsModule.cs"
                bool csharp2cuda_temp_240 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_238, ((opcode) == (13)), csharp2cuda_temp_239);
                if ((!(csharp2cuda_temp_240)))
                {
#line 709 "StatisticsModule.cs"
#line 709 "StatisticsModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->valid);
                    (*(csharp2cuda_temp_241) = 0);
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
                    int csharp2cuda_temp_242 = (first)->count;
                    if (((csharp2cuda_temp_242) <= (0)))
#line 717 "StatisticsModule.cs"
                    {
#line 718 "StatisticsModule.cs"
#line 718 "StatisticsModule.cs"
                        int* csharp2cuda_temp_243 = &((output)->valid);
                        (*(csharp2cuda_temp_243) = 0);
#line 719 "StatisticsModule.cs"
                        break;
                    }
#line 721 "StatisticsModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 721 "StatisticsModule.cs"
                    double variance = mathblocks_statistics_population_variance(a, csharp2cuda_temp_244);
#line 722 "StatisticsModule.cs"
#line 722 "StatisticsModule.cs"
                    bool csharp2cuda_temp_245;
#line 722 "StatisticsModule.cs"
                    if (!(((opcode) == (21))))
                    {
#line 722 "StatisticsModule.cs"
                        csharp2cuda_temp_245 = ((opcode) == (22));
                    }
                    else
                    {
#line 722 "StatisticsModule.cs"
                        csharp2cuda_temp_245 = true;
                    }
                    if (csharp2cuda_temp_245)
                    {
#line 723 "StatisticsModule.cs"
#line 723 "StatisticsModule.cs"
                        double* csharp2cuda_temp_246 = &(variance);
#line 723 "StatisticsModule.cs"
                        int csharp2cuda_temp_247 = (first)->count;
#line 723 "StatisticsModule.cs"
                        int csharp2cuda_temp_248 = (first)->count;
#line 723 "StatisticsModule.cs"
                        double csharp2cuda_temp_249 = __ddiv_rn(__dmul_rn(variance, ((double)(csharp2cuda_temp_247))), __dsub_rn(((double)(csharp2cuda_temp_248)), 1.0));
                        (*(csharp2cuda_temp_246) = csharp2cuda_temp_249);
                    }
#line 724 "StatisticsModule.cs"
#line 724 "StatisticsModule.cs"
                    double* csharp2cuda_temp_250 = &((output)->scalar_value);
#line 724 "StatisticsModule.cs"
                    bool csharp2cuda_temp_251;
#line 724 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = ((opcode) == (21));
                    }
                    else
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_251 = true;
                    }
#line 724 "StatisticsModule.cs"
                    double csharp2cuda_temp_252;
#line 724 "StatisticsModule.cs"
                    if (csharp2cuda_temp_251)
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_252 = mathblocks_square_root(variance);
                    }
                    else
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_252 = variance;
                    }
                    (*(csharp2cuda_temp_250) = csharp2cuda_temp_252);
#line 727 "StatisticsModule.cs"
                    break;
                }
#line 729 "StatisticsModule.cs"
            case 17:
#line 730 "StatisticsModule.cs"
                {
#line 731 "StatisticsModule.cs"
#line 731 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (first)->count;
#line 731 "StatisticsModule.cs"
                    bool csharp2cuda_temp_254;
#line 731 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_253) <= (0))))
                    {
#line 731 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 731 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = true;
                    }
                    if (csharp2cuda_temp_254)
#line 732 "StatisticsModule.cs"
                    {
#line 733 "StatisticsModule.cs"
#line 733 "StatisticsModule.cs"
                        int* csharp2cuda_temp_255 = &((output)->valid);
                        (*(csharp2cuda_temp_255) = 0);
#line 734 "StatisticsModule.cs"
                        break;
                    }
#line 736 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 736 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_256, scratch);
#line 737 "StatisticsModule.cs"
#line 737 "StatisticsModule.cs"
                    double* csharp2cuda_temp_257 = &((output)->scalar_value);
#line 737 "StatisticsModule.cs"
                    double csharp2cuda_temp_258 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_257) = csharp2cuda_temp_258);
#line 738 "StatisticsModule.cs"
                    break;
                }
#line 740 "StatisticsModule.cs"
            case 19:
#line 741 "StatisticsModule.cs"
#line 741 "StatisticsModule.cs"
                double* csharp2cuda_temp_259 = &((output)->scalar_value);
#line 742 "StatisticsModule.cs"
                int csharp2cuda_temp_260 = (first)->count;
#line 742 "StatisticsModule.cs"
                int csharp2cuda_temp_261 = (first)->count;
#line 742 "StatisticsModule.cs"
                double csharp2cuda_temp_262 = __ddiv_rn(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_260), ((double)(csharp2cuda_temp_261)));
                (*(csharp2cuda_temp_259) = mathblocks_square_root(csharp2cuda_temp_262));
#line 743 "StatisticsModule.cs"
                break;
#line 744 "StatisticsModule.cs"
            case 23:
#line 745 "StatisticsModule.cs"
                {
#line 746 "StatisticsModule.cs"
#line 746 "StatisticsModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_264;
#line 746 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_263) <= (0))))
                    {
#line 746 "StatisticsModule.cs"
                        int csharp2cuda_temp_265 = (first)->count;
#line 746 "StatisticsModule.cs"
                        int csharp2cuda_temp_266 = (second)->count;
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_264 = ((csharp2cuda_temp_265) != (csharp2cuda_temp_266));
                    }
                    else
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_264 = true;
                    }
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_267;
#line 746 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_264))
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_267 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_267 = true;
                    }
                    if (csharp2cuda_temp_267)
#line 747 "StatisticsModule.cs"
                    {
#line 748 "StatisticsModule.cs"
#line 748 "StatisticsModule.cs"
                        int* csharp2cuda_temp_268 = &((output)->valid);
                        (*(csharp2cuda_temp_268) = 0);
#line 749 "StatisticsModule.cs"
                        break;
                    }
#line 752 "StatisticsModule.cs"
                    double* left_ranks = scratch;
#line 753 "StatisticsModule.cs"
                    int csharp2cuda_temp_269 = (first)->count;
#line 753 "StatisticsModule.cs"
                    double* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_269);
#line 754 "StatisticsModule.cs"
#line 754 "StatisticsModule.cs"
                    double* csharp2cuda_temp_270 = &((output)->scalar_value);
#line 757 "StatisticsModule.cs"
                    int csharp2cuda_temp_271 = (first)->count;
#line 754 "StatisticsModule.cs"
                    double csharp2cuda_temp_272 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_271);
                    (*(csharp2cuda_temp_270) = csharp2cuda_temp_272);
#line 758 "StatisticsModule.cs"
                    break;
                }
#line 760 "StatisticsModule.cs"
            case 24:
#line 761 "StatisticsModule.cs"
                {
#line 762 "StatisticsModule.cs"
#line 762 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (first)->count;
#line 762 "StatisticsModule.cs"
                    int csharp2cuda_temp_274 = (second)->count;
#line 762 "StatisticsModule.cs"
                    bool csharp2cuda_temp_275;
#line 762 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_273) != (csharp2cuda_temp_274))))
                    {
#line 762 "StatisticsModule.cs"
                        csharp2cuda_temp_275 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 762 "StatisticsModule.cs"
                        csharp2cuda_temp_275 = true;
                    }
                    if (csharp2cuda_temp_275)
#line 763 "StatisticsModule.cs"
                    {
#line 764 "StatisticsModule.cs"
#line 764 "StatisticsModule.cs"
                        int* csharp2cuda_temp_276 = &((output)->valid);
                        (*(csharp2cuda_temp_276) = 0);
#line 765 "StatisticsModule.cs"
                        break;
                    }
#line 767 "StatisticsModule.cs"
                    int csharp2cuda_temp_277 = (first)->count;
#line 767 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_277, scratch);
#line 768 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 769 "StatisticsModule.cs"
#line 769 "StatisticsModule.cs"
                        int* csharp2cuda_temp_278 = &((output)->valid);
                        (*(csharp2cuda_temp_278) = 0);
                    }
                    else
                    {
#line 771 "StatisticsModule.cs"
#line 771 "StatisticsModule.cs"
                        double* csharp2cuda_temp_279 = &((output)->scalar_value);
#line 771 "StatisticsModule.cs"
                        double csharp2cuda_temp_280 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_279) = csharp2cuda_temp_280);
                    }
#line 772 "StatisticsModule.cs"
                    break;
                }
#line 774 "StatisticsModule.cs"
            case 25:
            case 26:
#line 776 "StatisticsModule.cs"
#line 776 "StatisticsModule.cs"
                int csharp2cuda_temp_281 = (first)->count;
#line 776 "StatisticsModule.cs"
                int csharp2cuda_temp_282 = (second)->count;
#line 776 "StatisticsModule.cs"
                bool csharp2cuda_temp_283;
#line 776 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_281) != (csharp2cuda_temp_282))))
                {
#line 780 "StatisticsModule.cs"
                    int csharp2cuda_temp_284 = (first)->count;
#line 782 "StatisticsModule.cs"
                    double* csharp2cuda_temp_285 = &((output)->scalar_value);
#line 777 "StatisticsModule.cs"
                    bool csharp2cuda_temp_286 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_284, ((opcode) == (26)), csharp2cuda_temp_285);
#line 776 "StatisticsModule.cs"
                    csharp2cuda_temp_283 = (!(csharp2cuda_temp_286));
                }
                else
                {
#line 776 "StatisticsModule.cs"
                    csharp2cuda_temp_283 = true;
                }
                if (csharp2cuda_temp_283)
                {
#line 783 "StatisticsModule.cs"
#line 783 "StatisticsModule.cs"
                    int* csharp2cuda_temp_287 = &((output)->valid);
                    (*(csharp2cuda_temp_287) = 0);
                }
#line 784 "StatisticsModule.cs"
                break;
        }
#line 786 "StatisticsModule.cs"
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_288 = (output)->valid;
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_289;
#line 786 "StatisticsModule.cs"
        if (csharp2cuda_temp_288)
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_289 = ((opcode) != (2));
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
            csharp2cuda_temp_290 = ((opcode) != (4));
        }
        else
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_290 = false;
        }
#line 786 "StatisticsModule.cs"
        bool csharp2cuda_temp_291;
#line 786 "StatisticsModule.cs"
        if (csharp2cuda_temp_290)
        {
#line 786 "StatisticsModule.cs"
            double csharp2cuda_temp_292 = (output)->scalar_value;
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_291 = (!(isfinite(csharp2cuda_temp_292)));
        }
        else
        {
#line 786 "StatisticsModule.cs"
            csharp2cuda_temp_291 = false;
        }
        if (csharp2cuda_temp_291)
        {
#line 787 "StatisticsModule.cs"
#line 787 "StatisticsModule.cs"
            int* csharp2cuda_temp_293 = &((output)->valid);
            (*(csharp2cuda_temp_293) = 0);
        }
    }
}

#line 106 "StatisticsModule.cs"
__device__ double mathblocks_statistics_distance_correlation_value(
    double covariance_square,
    double left_variance_square,
    double right_variance_square)
#line 111 "StatisticsModule.cs"
{
#line 112 "StatisticsModule.cs"
    double denominator = mathblocks_square_root(__dmul_rn(left_variance_square, right_variance_square));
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
    double csharp2cuda_temp_3 = __ddiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_3);
}

#line 247 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const double* left_values,
    const double* right_values,
    int count,
    double* value)
#line 253 "StatisticsModule.cs"
{
#line 254 "StatisticsModule.cs"
    long long concordant = ((long long)(0));
#line 255 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 256 "StatisticsModule.cs"
    long long left_ties = ((long long)(0));
#line 257 "StatisticsModule.cs"
    long long right_ties = ((long long)(0));
#line 258 "StatisticsModule.cs"
    {
#line 258 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 259 "StatisticsModule.cs"
            {
#line 260 "StatisticsModule.cs"
                {
#line 260 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 261 "StatisticsModule.cs"
                        {
#line 262 "StatisticsModule.cs"
                            double csharp2cuda_temp_2 = (left_values)[left];
#line 262 "StatisticsModule.cs"
                            double csharp2cuda_temp_3 = (left_values)[right];
#line 262 "StatisticsModule.cs"
                            double left_difference = __dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 263 "StatisticsModule.cs"
                            double csharp2cuda_temp_4 = (right_values)[left];
#line 263 "StatisticsModule.cs"
                            double csharp2cuda_temp_5 = (right_values)[right];
#line 263 "StatisticsModule.cs"
                            double right_difference = __dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 264 "StatisticsModule.cs"
                            int csharp2cuda_temp_6;
#line 264 "StatisticsModule.cs"
                            if (((left_difference) > (0.0)))
                            {
#line 264 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = 1;
                            }
                            else
                            {
#line 264 "StatisticsModule.cs"
                                int csharp2cuda_temp_7;
#line 264 "StatisticsModule.cs"
                                if (((left_difference) < (0.0)))
                                {
#line 264 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 264 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = 0;
                                }
#line 264 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_temp_7;
                            }
#line 264 "StatisticsModule.cs"
                            int left_sign = csharp2cuda_temp_6;
#line 265 "StatisticsModule.cs"
                            int csharp2cuda_temp_8;
#line 265 "StatisticsModule.cs"
                            if (((right_difference) > (0.0)))
                            {
#line 265 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = 1;
                            }
                            else
                            {
#line 265 "StatisticsModule.cs"
                                int csharp2cuda_temp_9;
#line 265 "StatisticsModule.cs"
                                if (((right_difference) < (0.0)))
                                {
#line 265 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 265 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = 0;
                                }
#line 265 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = csharp2cuda_temp_9;
                            }
#line 265 "StatisticsModule.cs"
                            int right_sign = csharp2cuda_temp_8;
#line 266 "StatisticsModule.cs"
#line 266 "StatisticsModule.cs"
                            bool csharp2cuda_temp_10;
#line 266 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 266 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = ((right_sign) == (0));
                            }
                            else
                            {
#line 266 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = false;
                            }
                            if (csharp2cuda_temp_10)
                            {
#line 267 "StatisticsModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 268 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 269 "StatisticsModule.cs"
#line 269 "StatisticsModule.cs"
                                long long* csharp2cuda_temp_11 = &(left_ties);
                                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
                            }
                            else
                            {
#line 270 "StatisticsModule.cs"
                                if (((right_sign) == (0)))
                                {
#line 271 "StatisticsModule.cs"
#line 271 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_12 = &(right_ties);
                                    csharp2cuda_i64_post_increment(*(csharp2cuda_temp_12));
                                }
                                else
                                {
#line 272 "StatisticsModule.cs"
                                    if (((left_sign) == (right_sign)))
                                    {
#line 273 "StatisticsModule.cs"
#line 273 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_13 = &(concordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
                                    }
                                    else
                                    {
#line 275 "StatisticsModule.cs"
#line 275 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_14 = &(discordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_14));
                                    }
                                }
                            }
                        }
                        csharp2cuda_for_continue_0:
#line 260 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 258 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 278 "StatisticsModule.cs"
#line 278 "StatisticsModule.cs"
    double* csharp2cuda_temp_15 = value;
#line 278 "StatisticsModule.cs"
    double csharp2cuda_temp_16 = __ddiv_rn(((double)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__dmul_rn(((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 282 "StatisticsModule.cs"
#line 282 "StatisticsModule.cs"
    double csharp2cuda_temp_17 = *(value);
    return isfinite(csharp2cuda_temp_17);
}

#line 49 "StatisticsModule.cs"
__device__ double mathblocks_statistics_mean(const double* values, int count)
#line 51 "StatisticsModule.cs"
{
#line 52 "StatisticsModule.cs"
    return __ddiv_rn(mathblocks_compensated_sum(values, count), ((double)(count)));
}

#line 163 "StatisticsModule.cs"
__device__ double mathblocks_statistics_median(double* values, int count)
#line 165 "StatisticsModule.cs"
{
#line 166 "StatisticsModule.cs"
    double* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 167 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5);
}

#line 227 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const double* values,
    int count,
    double order_value,
    bool central,
    double* value)
#line 234 "StatisticsModule.cs"
{
#line 235 "StatisticsModule.cs"
    int order = 0;
#line 236 "StatisticsModule.cs"
#line 236 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 236 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 237 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 237 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 236 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 236 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 238 "StatisticsModule.cs"
        return false;
    }
#line 239 "StatisticsModule.cs"
    double csharp2cuda_temp_3;
#line 239 "StatisticsModule.cs"
    if (central)
    {
#line 239 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 239 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0;
    }
#line 239 "StatisticsModule.cs"
    double mean = csharp2cuda_temp_3;
#line 240 "StatisticsModule.cs"
    double sum = 0.0;
#line 241 "StatisticsModule.cs"
    {
#line 241 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 242 "StatisticsModule.cs"
#line 242 "StatisticsModule.cs"
            double* csharp2cuda_temp_5 = &(sum);
#line 242 "StatisticsModule.cs"
            double csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 242 "StatisticsModule.cs"
            double csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __dadd_rn(csharp2cuda_temp_6, mathblocks_power(__dsub_rn(csharp2cuda_temp_7, mean), ((double)(order)))));
#line 241 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 243 "StatisticsModule.cs"
#line 243 "StatisticsModule.cs"
    double* csharp2cuda_temp_8 = value;
#line 243 "StatisticsModule.cs"
    double csharp2cuda_temp_9 = __ddiv_rn(sum, ((double)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 244 "StatisticsModule.cs"
#line 244 "StatisticsModule.cs"
    double csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 343 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const double* values,
    int count,
    double* averages)
#line 348 "StatisticsModule.cs"
{
#line 349 "StatisticsModule.cs"
    int average_count = 0;
#line 350 "StatisticsModule.cs"
    {
#line 350 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 351 "StatisticsModule.cs"
            {
#line 351 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 352 "StatisticsModule.cs"
#line 352 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 352 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 352 "StatisticsModule.cs"
                    double* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 352 "StatisticsModule.cs"
                    double csharp2cuda_temp_5 = (values)[left];
#line 352 "StatisticsModule.cs"
                    double csharp2cuda_temp_6 = (values)[right];
#line 352 "StatisticsModule.cs"
                    double csharp2cuda_temp_7 = __ddiv_rn(__dadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 351 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 350 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 353 "StatisticsModule.cs"
    return average_count;
}

#line 358 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const double* x,
    const double* y,
    int count,
    double* slopes)
#line 364 "StatisticsModule.cs"
{
#line 365 "StatisticsModule.cs"
    int slope_count = 0;
#line 366 "StatisticsModule.cs"
    {
#line 366 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 367 "StatisticsModule.cs"
            {
#line 368 "StatisticsModule.cs"
                {
#line 368 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 369 "StatisticsModule.cs"
                        {
#line 370 "StatisticsModule.cs"
                            double csharp2cuda_temp_2 = (x)[right];
#line 370 "StatisticsModule.cs"
                            double csharp2cuda_temp_3 = (x)[left];
#line 370 "StatisticsModule.cs"
                            double difference = __dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 372 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 373 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 374 "StatisticsModule.cs"
                            if (((difference) != (0.0)))
#line 375 "StatisticsModule.cs"
                            {
#line 376 "StatisticsModule.cs"
                                double csharp2cuda_temp_4 = (y)[right];
#line 376 "StatisticsModule.cs"
                                double csharp2cuda_temp_5 = (y)[left];
#line 376 "StatisticsModule.cs"
                                double rise = __dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 377 "StatisticsModule.cs"
                                double slope = __ddiv_rn(rise, difference);
#line 378 "StatisticsModule.cs"
#line 378 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 378 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 378 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 378 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 379 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 380 "StatisticsModule.cs"
#line 380 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 380 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 380 "StatisticsModule.cs"
                                double* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 368 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 366 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 384 "StatisticsModule.cs"
    return slope_count;
}

#line 119 "StatisticsModule.cs"
__device__ double mathblocks_statistics_pearson(
    const double* left,
    const double* right,
    int count)
#line 124 "StatisticsModule.cs"
{
#line 125 "StatisticsModule.cs"
#line 126 "StatisticsModule.cs"
    double csharp2cuda_temp_0 = mathblocks_statistics_population_covariance(left, right, count);
#line 127 "StatisticsModule.cs"
    double csharp2cuda_temp_1 = mathblocks_statistics_population_variance(left, count);
#line 128 "StatisticsModule.cs"
    double csharp2cuda_temp_2 = mathblocks_statistics_population_variance(right, count);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 70 "StatisticsModule.cs"
__device__ double mathblocks_statistics_population_covariance(
    const double* left,
    const double* right,
    int count)
#line 75 "StatisticsModule.cs"
{
#line 76 "StatisticsModule.cs"
    double left_mean = mathblocks_statistics_mean(left, count);
#line 77 "StatisticsModule.cs"
    double right_mean = mathblocks_statistics_mean(right, count);
#line 78 "StatisticsModule.cs"
    double sum = 0.0;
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
            double* csharp2cuda_temp_1 = &(sum);
#line 80 "StatisticsModule.cs"
            double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 80 "StatisticsModule.cs"
            double csharp2cuda_temp_3 = (left)[index];
#line 80 "StatisticsModule.cs"
            double csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __dadd_rn(csharp2cuda_temp_2, __dmul_rn(__dsub_rn(csharp2cuda_temp_3, left_mean), __dsub_rn(csharp2cuda_temp_4, right_mean))));
#line 79 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 81 "StatisticsModule.cs"
    return __ddiv_rn(sum, ((double)(count)));
}

#line 55 "StatisticsModule.cs"
__device__ double mathblocks_statistics_population_variance(
    const double* values,
    int count)
#line 59 "StatisticsModule.cs"
{
#line 60 "StatisticsModule.cs"
    double mean = mathblocks_statistics_mean(values, count);
#line 61 "StatisticsModule.cs"
    double sum = 0.0;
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
                double csharp2cuda_temp_1 = (values)[index];
#line 64 "StatisticsModule.cs"
                double difference = __dsub_rn(csharp2cuda_temp_1, mean);
#line 65 "StatisticsModule.cs"
#line 65 "StatisticsModule.cs"
                double* csharp2cuda_temp_2 = &(sum);
#line 65 "StatisticsModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, __dmul_rn(difference, difference)));
            }
#line 62 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 67 "StatisticsModule.cs"
    return __ddiv_rn(sum, ((double)(count)));
}

#line 85 "StatisticsModule.cs"
__device__ double mathblocks_statistics_quotient_by_variance(double covariance, double variance)
#line 87 "StatisticsModule.cs"
{
#line 88 "StatisticsModule.cs"
    if ((!(isfinite(variance))))
    {
#line 89 "StatisticsModule.cs"
        return mathblocks_quiet_nan();
    }
#line 90 "StatisticsModule.cs"
    return __ddiv_rn(covariance, variance);
}

#line 190 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const double* values,
    int count,
    double* result)
#line 195 "StatisticsModule.cs"
{
#line 196 "StatisticsModule.cs"
    {
#line 196 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 197 "StatisticsModule.cs"
#line 197 "StatisticsModule.cs"
            double* csharp2cuda_temp_1 = &((result)[index]);
#line 197 "StatisticsModule.cs"
            double csharp2cuda_temp_2 = mathblocks_statistics_rank_at(values, count, index);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 196 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 172 "StatisticsModule.cs"
__device__ double mathblocks_statistics_rank_at(
    const double* values,
    int count,
    int index)
#line 177 "StatisticsModule.cs"
{
#line 178 "StatisticsModule.cs"
    int lower = 0;
#line 179 "StatisticsModule.cs"
    int equal = 0;
#line 180 "StatisticsModule.cs"
    {
#line 180 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 181 "StatisticsModule.cs"
            {
#line 182 "StatisticsModule.cs"
#line 182 "StatisticsModule.cs"
                double csharp2cuda_temp_1 = (values)[candidate];
#line 182 "StatisticsModule.cs"
                double csharp2cuda_temp_2 = (values)[index];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 183 "StatisticsModule.cs"
#line 183 "StatisticsModule.cs"
                    int* csharp2cuda_temp_3 = &(lower);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 184 "StatisticsModule.cs"
#line 184 "StatisticsModule.cs"
                    double csharp2cuda_temp_4 = (values)[candidate];
#line 184 "StatisticsModule.cs"
                    double csharp2cuda_temp_5 = (values)[index];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 185 "StatisticsModule.cs"
#line 185 "StatisticsModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 180 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 187 "StatisticsModule.cs"
#line 187 "StatisticsModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(__dadd_rn(((double)(equal)), 1.0), 2.0);
    return __dadd_rn(((double)(lower)), csharp2cuda_temp_7);
}

#line 285 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const double* values,
    int count,
    bool kurtosis,
    double* value)
#line 291 "StatisticsModule.cs"
{
#line 292 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 293 "StatisticsModule.cs"
        return false;
    }
#line 294 "StatisticsModule.cs"
    double mean = mathblocks_statistics_mean(values, count);
#line 295 "StatisticsModule.cs"
    double second_moment = 0.0;
#line 296 "StatisticsModule.cs"
    double higher_moment = 0.0;
#line 297 "StatisticsModule.cs"
    {
#line 297 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 298 "StatisticsModule.cs"
            {
#line 299 "StatisticsModule.cs"
                double csharp2cuda_temp_1 = (values)[index];
#line 299 "StatisticsModule.cs"
                double difference = __dsub_rn(csharp2cuda_temp_1, mean);
#line 300 "StatisticsModule.cs"
                double square = __dmul_rn(difference, difference);
#line 301 "StatisticsModule.cs"
#line 301 "StatisticsModule.cs"
                double* csharp2cuda_temp_2 = &(second_moment);
#line 301 "StatisticsModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, square));
#line 302 "StatisticsModule.cs"
#line 302 "StatisticsModule.cs"
                double* csharp2cuda_temp_4 = &(higher_moment);
#line 302 "StatisticsModule.cs"
                double csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 302 "StatisticsModule.cs"
                double csharp2cuda_temp_6;
#line 302 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 302 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __dmul_rn(square, square);
                }
                else
                {
#line 302 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __dmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __dadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 297 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 304 "StatisticsModule.cs"
#line 304 "StatisticsModule.cs"
    double* csharp2cuda_temp_7 = &(second_moment);
#line 304 "StatisticsModule.cs"
    double csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __ddiv_rn(csharp2cuda_temp_8, ((double)(count))));
#line 305 "StatisticsModule.cs"
#line 305 "StatisticsModule.cs"
    double* csharp2cuda_temp_9 = &(higher_moment);
#line 305 "StatisticsModule.cs"
    double csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __ddiv_rn(csharp2cuda_temp_10, ((double)(count))));
#line 306 "StatisticsModule.cs"
#line 306 "StatisticsModule.cs"
    double* csharp2cuda_temp_11 = value;
#line 306 "StatisticsModule.cs"
    double csharp2cuda_temp_12;
#line 306 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 307 "StatisticsModule.cs"
        double csharp2cuda_temp_13 = __ddiv_rn(higher_moment, __dmul_rn(second_moment, second_moment));
#line 306 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __dsub_rn(csharp2cuda_temp_13, 3.0);
    }
    else
    {
#line 306 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __ddiv_rn(higher_moment, mathblocks_power(second_moment, 1.5));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 309 "StatisticsModule.cs"
#line 309 "StatisticsModule.cs"
    double csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 138 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const double* values,
    int count,
    double* result,
    bool descending)
#line 144 "StatisticsModule.cs"
{
#line 145 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 148 "StatisticsModule.cs"
__device__ double mathblocks_statistics_sorted_quantile(
    const double* sorted,
    int count,
    double probability)
#line 153 "StatisticsModule.cs"
{
#line 154 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 155 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 156 "StatisticsModule.cs"
    double position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(count, 1))));
#line 157 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floor(position));
#line 158 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceil(position));
#line 159 "StatisticsModule.cs"
    double weight = __dsub_rn(position, ((double)(lower)));
#line 160 "StatisticsModule.cs"
#line 160 "StatisticsModule.cs"
    double csharp2cuda_temp_0 = (sorted)[lower];
#line 160 "StatisticsModule.cs"
    double csharp2cuda_temp_1 = (sorted)[upper];
    return __dadd_rn(__dmul_rn(csharp2cuda_temp_0, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_1, weight));
}

#line 312 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const double* values,
    const double* weights,
    int count,
    bool variance,
    double* value)
#line 319 "StatisticsModule.cs"
{
#line 320 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 321 "StatisticsModule.cs"
        return false;
    }
#line 322 "StatisticsModule.cs"
    double weight_sum = mathblocks_compensated_sum(weights, count);
#line 323 "StatisticsModule.cs"
    double mean = __ddiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 324 "StatisticsModule.cs"
    if ((!(variance)))
#line 325 "StatisticsModule.cs"
    {
#line 326 "StatisticsModule.cs"
#line 326 "StatisticsModule.cs"
        double* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 329 "StatisticsModule.cs"
    {
#line 330 "StatisticsModule.cs"
        double numerator = 0.0;
#line 331 "StatisticsModule.cs"
        {
#line 331 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 332 "StatisticsModule.cs"
                {
#line 333 "StatisticsModule.cs"
                    double csharp2cuda_temp_2 = (values)[index];
#line 333 "StatisticsModule.cs"
                    double difference = __dsub_rn(csharp2cuda_temp_2, mean);
#line 334 "StatisticsModule.cs"
#line 334 "StatisticsModule.cs"
                    double* csharp2cuda_temp_3 = &(numerator);
#line 334 "StatisticsModule.cs"
                    double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 334 "StatisticsModule.cs"
                    double csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, __dmul_rn(__dmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 331 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 336 "StatisticsModule.cs"
#line 336 "StatisticsModule.cs"
        double* csharp2cuda_temp_6 = value;
#line 336 "StatisticsModule.cs"
        double csharp2cuda_temp_7 = __ddiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 338 "StatisticsModule.cs"
#line 338 "StatisticsModule.cs"
    double csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}