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

#line 246 "StatisticsModule.cs"
__device__ float mathblocks_compensated_sum_strided(const float* values, int count, int stride);

#line 299 "StatisticsModule.cs"
__device__ void mathblocks_statistics_assign_ranks_strided(
    const float* values,
    const int* ordered,
    int count,
    int stride,
    float* ranks_out);

#line 199 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 94 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 682 "StatisticsModule.cs"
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

#line 372 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 470 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 49 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 172 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 226 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 638 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 653 "StatisticsModule.cs"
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

#line 263 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson_ranks_strided(
    const float* left_ranks,
    const float* right_ranks,
    int count,
    int stride);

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

#line 181 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index);

#line 580 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 147 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 393 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 157 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 321 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_spearman_window_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 607 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value);

#line 246 "StatisticsModule.cs"
__device__ float mathblocks_compensated_sum_strided(const float* values, int count, int stride)
#line 248 "StatisticsModule.cs"
{
#line 249 "StatisticsModule.cs"
    float sum = 0.0f;
#line 250 "StatisticsModule.cs"
    float correction = 0.0f;
#line 251 "StatisticsModule.cs"
    {
#line 251 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 252 "StatisticsModule.cs"
            {
#line 253 "StatisticsModule.cs"
                float value = (values)[csharp2cuda_i32_mul(index, stride)];
#line 254 "StatisticsModule.cs"
                float next = __fadd_rn(sum, value);
#line 255 "StatisticsModule.cs"
#line 255 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &(correction);
#line 255 "StatisticsModule.cs"
                float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 255 "StatisticsModule.cs"
                float csharp2cuda_temp_3;
#line 255 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 255 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 255 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 258 "StatisticsModule.cs"
#line 258 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(sum);
                (*(csharp2cuda_temp_4) = next);
            }
#line 251 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 260 "StatisticsModule.cs"
    return __fadd_rn(sum, correction);
}

#line 299 "StatisticsModule.cs"
__device__ void mathblocks_statistics_assign_ranks_strided(
    const float* values,
    const int* ordered,
    int count,
    int stride,
    float* ranks_out)
#line 306 "StatisticsModule.cs"
{
#line 307 "StatisticsModule.cs"
    int start = 0;
#line 308 "StatisticsModule.cs"
    while (true)
    {
        if (!(((start) < (count))))
            break;
#line 309 "StatisticsModule.cs"
        {
#line 310 "StatisticsModule.cs"
            int csharp2cuda_temp_0 = (ordered)[csharp2cuda_i32_mul(start, stride)];
#line 310 "StatisticsModule.cs"
            float start_value = (values)[csharp2cuda_temp_0];
#line 311 "StatisticsModule.cs"
            int end = csharp2cuda_i32_add(start, 1);
#line 312 "StatisticsModule.cs"
            while (true)
            {
#line 312 "StatisticsModule.cs"
                bool csharp2cuda_temp_1;
#line 312 "StatisticsModule.cs"
                if (((end) < (count)))
                {
#line 312 "StatisticsModule.cs"
                    int csharp2cuda_temp_2 = (ordered)[csharp2cuda_i32_mul(end, stride)];
#line 312 "StatisticsModule.cs"
                    float csharp2cuda_temp_3 = (values)[csharp2cuda_temp_2];
#line 312 "StatisticsModule.cs"
                    csharp2cuda_temp_1 = ((csharp2cuda_temp_3) == (start_value));
                }
                else
                {
#line 312 "StatisticsModule.cs"
                    csharp2cuda_temp_1 = false;
                }
                if (!(csharp2cuda_temp_1))
                    break;
#line 313 "StatisticsModule.cs"
#line 313 "StatisticsModule.cs"
                int* csharp2cuda_temp_4 = &(end);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
            }
#line 314 "StatisticsModule.cs"
            float csharp2cuda_temp_5 = __fdiv_rn(__fadd_rn(((float)(csharp2cuda_i32_sub(end, start))), 1.0f), 2.0f);
#line 314 "StatisticsModule.cs"
            float mid_rank = __fadd_rn(((float)(start)), csharp2cuda_temp_5);
#line 315 "StatisticsModule.cs"
            {
#line 315 "StatisticsModule.cs"
                int index = start;
                while (true)
                {
                    if (!(((index) < (end))))
                        break;
#line 316 "StatisticsModule.cs"
#line 316 "StatisticsModule.cs"
                    int csharp2cuda_temp_7 = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 316 "StatisticsModule.cs"
                    float* csharp2cuda_temp_8 = &((ranks_out)[csharp2cuda_i32_mul(csharp2cuda_temp_7, stride)]);
                    (*(csharp2cuda_temp_8) = mid_rank);
#line 315 "StatisticsModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                }
            }
#line 317 "StatisticsModule.cs"
#line 317 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &(start);
            (*(csharp2cuda_temp_9) = end);
        }
    }
}

#line 199 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 205 "StatisticsModule.cs"
{
#line 206 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 207 "StatisticsModule.cs"
    {
#line 207 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 208 "StatisticsModule.cs"
            {
#line 209 "StatisticsModule.cs"
#line 209 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 210 "StatisticsModule.cs"
                {
#line 210 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 211 "StatisticsModule.cs"
                        {
#line 212 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 212 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 212 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 213 "StatisticsModule.cs"
#line 213 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 214 "StatisticsModule.cs"
#line 214 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 214 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 215 "StatisticsModule.cs"
#line 215 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 215 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 210 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 217 "StatisticsModule.cs"
#line 217 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 217 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 207 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 219 "StatisticsModule.cs"
#line 219 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 219 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 220 "StatisticsModule.cs"
    {
#line 220 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 221 "StatisticsModule.cs"
            {
#line 221 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 222 "StatisticsModule.cs"
#line 222 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 222 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 223 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 223 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 221 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 220 "StatisticsModule.cs"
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

#line 682 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 688 "StatisticsModule.cs"
{
#line 689 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 690 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 690 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 690 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 690 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 690 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 691 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 691 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 691 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 691 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 691 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 692 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 693 "StatisticsModule.cs"
    {
#line 694 "StatisticsModule.cs"
#line 694 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 695 "StatisticsModule.cs"
#line 695 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 696 "StatisticsModule.cs"
#line 696 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 698 "StatisticsModule.cs"
#line 698 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 699 "StatisticsModule.cs"
#line 699 "StatisticsModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 699 "StatisticsModule.cs"
        bool csharp2cuda_temp_8;
#line 699 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 699 "StatisticsModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 699 "StatisticsModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 700 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 701 "StatisticsModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 701 "StatisticsModule.cs"
            bool csharp2cuda_temp_11;
#line 701 "StatisticsModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 701 "StatisticsModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 701 "StatisticsModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 703 "StatisticsModule.cs"
    __syncthreads();
#line 704 "StatisticsModule.cs"
#line 704 "StatisticsModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 705 "StatisticsModule.cs"
        return;
    }
#line 707 "StatisticsModule.cs"
    float* csharp2cuda_temp_13;
#line 707 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 707 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((float*)(nullptr));
    }
    else
    {
#line 707 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 707 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((float*)(csharp2cuda_temp_14));
    }
#line 707 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_13;
#line 708 "StatisticsModule.cs"
    float* csharp2cuda_temp_15;
#line 708 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 708 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((float*)(nullptr));
    }
    else
    {
#line 708 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 708 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((float*)(csharp2cuda_temp_16));
    }
#line 708 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_15;
#line 709 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 709 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_17));
#line 710 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 710 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_18));
#line 714 "StatisticsModule.cs"
#line 714 "StatisticsModule.cs"
    bool csharp2cuda_temp_19;
#line 714 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 714 "StatisticsModule.cs"
        int csharp2cuda_temp_20 = (first)->count;
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_19 = ((csharp2cuda_temp_20) > (0));
    }
    else
    {
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_19 = false;
    }
#line 714 "StatisticsModule.cs"
    bool csharp2cuda_temp_21;
#line 714 "StatisticsModule.cs"
    if (csharp2cuda_temp_19)
    {
#line 714 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (first)->count;
#line 714 "StatisticsModule.cs"
        int csharp2cuda_temp_23 = (second)->count;
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_21 = ((csharp2cuda_temp_22) == (csharp2cuda_temp_23));
    }
    else
    {
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_21 = false;
    }
#line 714 "StatisticsModule.cs"
    bool csharp2cuda_temp_24;
#line 714 "StatisticsModule.cs"
    if (csharp2cuda_temp_21)
    {
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_24 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 714 "StatisticsModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
#line 715 "StatisticsModule.cs"
    {
#line 716 "StatisticsModule.cs"
#line 716 "StatisticsModule.cs"
        int csharp2cuda_temp_25 = (first)->count;
        if (((csharp2cuda_temp_25) >= (64)))
#line 717 "StatisticsModule.cs"
        {
#line 718 "StatisticsModule.cs"
            int csharp2cuda_temp_26 = (first)->count;
#line 718 "StatisticsModule.cs"
            unsigned int* radix_work = ((unsigned int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_26))));
#line 719 "StatisticsModule.cs"
#line 719 "StatisticsModule.cs"
            int csharp2cuda_temp_27 = (first)->count;
            mathblocks_parallel_radix_ranks(a, csharp2cuda_temp_27, scratch, radix_work, output);
#line 720 "StatisticsModule.cs"
            if ((output)->valid)
            {
#line 721 "StatisticsModule.cs"
#line 721 "StatisticsModule.cs"
                int csharp2cuda_temp_28 = (first)->count;
#line 721 "StatisticsModule.cs"
                int csharp2cuda_temp_29 = (first)->count;
                mathblocks_parallel_radix_ranks(b, csharp2cuda_temp_28, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_29), radix_work, output);
            }
        }
        else
#line 724 "StatisticsModule.cs"
        {
#line 725 "StatisticsModule.cs"
            {
#line 725 "StatisticsModule.cs"
                int index = thread;
                while (true)
                {
#line 725 "StatisticsModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
                    if (!(((index) < (csharp2cuda_temp_32))))
                        break;
#line 726 "StatisticsModule.cs"
                    {
#line 727 "StatisticsModule.cs"
#line 727 "StatisticsModule.cs"
                        float csharp2cuda_temp_33 = (a)[index];
#line 727 "StatisticsModule.cs"
                        bool csharp2cuda_temp_34;
#line 727 "StatisticsModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_33)))))
                        {
#line 727 "StatisticsModule.cs"
                            float csharp2cuda_temp_35 = (b)[index];
#line 727 "StatisticsModule.cs"
                            csharp2cuda_temp_34 = (!(isfinite(csharp2cuda_temp_35)));
                        }
                        else
                        {
#line 727 "StatisticsModule.cs"
                            csharp2cuda_temp_34 = true;
                        }
                        if (csharp2cuda_temp_34)
                        {
#line 728 "StatisticsModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 729 "StatisticsModule.cs"
#line 729 "StatisticsModule.cs"
                        float* csharp2cuda_temp_36 = &((scratch)[index]);
#line 729 "StatisticsModule.cs"
                        int csharp2cuda_temp_37 = (first)->count;
#line 729 "StatisticsModule.cs"
                        float csharp2cuda_temp_38 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_37, index);
                        (*(csharp2cuda_temp_36) = csharp2cuda_temp_38);
#line 730 "StatisticsModule.cs"
#line 730 "StatisticsModule.cs"
                        int csharp2cuda_temp_39 = (first)->count;
#line 730 "StatisticsModule.cs"
                        float* csharp2cuda_temp_40 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_39, index)]);
#line 730 "StatisticsModule.cs"
                        int csharp2cuda_temp_41 = (first)->count;
#line 730 "StatisticsModule.cs"
                        float csharp2cuda_temp_42 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_41, index);
                        (*(csharp2cuda_temp_40) = csharp2cuda_temp_42);
                    }
#line 725 "StatisticsModule.cs"
                    int* csharp2cuda_temp_30 = &(index);
#line 725 "StatisticsModule.cs"
                    int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, blockDim.x));
                }
            }
#line 732 "StatisticsModule.cs"
            __syncthreads();
        }
    }
#line 741 "StatisticsModule.cs"
    bool csharp2cuda_temp_43;
#line 741 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 741 "StatisticsModule.cs"
        int csharp2cuda_temp_44 = (first)->count;
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_43 = ((csharp2cuda_temp_44) > (0));
    }
    else
    {
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_43 = false;
    }
#line 741 "StatisticsModule.cs"
    bool csharp2cuda_temp_45;
#line 741 "StatisticsModule.cs"
    if (csharp2cuda_temp_43)
    {
#line 741 "StatisticsModule.cs"
        int csharp2cuda_temp_46 = (first)->count;
#line 741 "StatisticsModule.cs"
        int csharp2cuda_temp_47 = (second)->count;
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_45 = ((csharp2cuda_temp_46) == (csharp2cuda_temp_47));
    }
    else
    {
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_45 = false;
    }
#line 741 "StatisticsModule.cs"
    bool csharp2cuda_temp_48;
#line 741 "StatisticsModule.cs"
    if (csharp2cuda_temp_45)
    {
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_48 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 741 "StatisticsModule.cs"
        csharp2cuda_temp_48 = false;
    }
#line 741 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_48;
#line 742 "StatisticsModule.cs"
    if (distance_parallel)
#line 743 "StatisticsModule.cs"
    {
#line 744 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 745 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 746 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 747 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 748 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 749 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 750 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 751 "StatisticsModule.cs"
        {
#line 751 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 752 "StatisticsModule.cs"
                {
#line 753 "StatisticsModule.cs"
#line 753 "StatisticsModule.cs"
                    float* csharp2cuda_temp_51 = &((row_means)[row]);
                    (*(csharp2cuda_temp_51) = 0.0f);
#line 754 "StatisticsModule.cs"
                    {
#line 754 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 755 "StatisticsModule.cs"
                            {
#line 756 "StatisticsModule.cs"
                                float csharp2cuda_temp_53 = (a)[row];
#line 756 "StatisticsModule.cs"
                                float csharp2cuda_temp_54 = (a)[column];
#line 756 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(csharp2cuda_temp_53, csharp2cuda_temp_54));
#line 757 "StatisticsModule.cs"
#line 757 "StatisticsModule.cs"
                                float* csharp2cuda_temp_55 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_55) = distance);
#line 758 "StatisticsModule.cs"
#line 758 "StatisticsModule.cs"
                                float* csharp2cuda_temp_56 = &((row_means)[row]);
#line 758 "StatisticsModule.cs"
                                float csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
                                (*(csharp2cuda_temp_56) = __fadd_rn(csharp2cuda_temp_57, distance));
#line 759 "StatisticsModule.cs"
#line 759 "StatisticsModule.cs"
                                float* csharp2cuda_temp_58 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 759 "StatisticsModule.cs"
                                float csharp2cuda_temp_59 = (b)[row];
#line 759 "StatisticsModule.cs"
                                float csharp2cuda_temp_60 = (b)[column];
                                (*(csharp2cuda_temp_58) = fabsf(__fsub_rn(csharp2cuda_temp_59, csharp2cuda_temp_60)));
                            }
#line 754 "StatisticsModule.cs"
                            int* csharp2cuda_temp_52 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
                        }
                    }
#line 761 "StatisticsModule.cs"
#line 761 "StatisticsModule.cs"
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
#line 761 "StatisticsModule.cs"
                    float csharp2cuda_temp_62 = *(csharp2cuda_temp_61);
                    (*(csharp2cuda_temp_61) = __fdiv_rn(csharp2cuda_temp_62, ((float)(distance_count))));
                }
#line 751 "StatisticsModule.cs"
                int* csharp2cuda_temp_49 = &(row);
#line 751 "StatisticsModule.cs"
                int csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
                (*(csharp2cuda_temp_49) = csharp2cuda_i32_add(csharp2cuda_temp_50, blockDim.x));
            }
        }
#line 763 "StatisticsModule.cs"
        __syncthreads();
#line 764 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 765 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 766 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 767 "StatisticsModule.cs"
        {
#line 768 "StatisticsModule.cs"
            {
#line 768 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 769 "StatisticsModule.cs"
#line 769 "StatisticsModule.cs"
                    float* csharp2cuda_temp_64 = &(left_total);
#line 769 "StatisticsModule.cs"
                    float csharp2cuda_temp_65 = *(csharp2cuda_temp_64);
#line 769 "StatisticsModule.cs"
                    float csharp2cuda_temp_66 = (left_distances)[index];
                    (*(csharp2cuda_temp_64) = __fadd_rn(csharp2cuda_temp_65, csharp2cuda_temp_66));
#line 768 "StatisticsModule.cs"
                    int* csharp2cuda_temp_63 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_63));
                }
            }
#line 770 "StatisticsModule.cs"
#line 770 "StatisticsModule.cs"
            float* csharp2cuda_temp_67 = &(left_total);
#line 770 "StatisticsModule.cs"
            float csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
            (*(csharp2cuda_temp_67) = __fdiv_rn(csharp2cuda_temp_68, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 771 "StatisticsModule.cs"
#line 771 "StatisticsModule.cs"
            float* csharp2cuda_temp_69 = &((output)->scalar_value);
            (*(csharp2cuda_temp_69) = left_total);
        }
#line 773 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 774 "StatisticsModule.cs"
        {
#line 775 "StatisticsModule.cs"
            {
#line 775 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 776 "StatisticsModule.cs"
#line 776 "StatisticsModule.cs"
                    float* csharp2cuda_temp_71 = &(right_total);
#line 776 "StatisticsModule.cs"
                    float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 776 "StatisticsModule.cs"
                    float csharp2cuda_temp_73 = (right_distances)[index];
                    (*(csharp2cuda_temp_71) = __fadd_rn(csharp2cuda_temp_72, csharp2cuda_temp_73));
#line 775 "StatisticsModule.cs"
                    int* csharp2cuda_temp_70 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                }
            }
#line 777 "StatisticsModule.cs"
#line 777 "StatisticsModule.cs"
            float* csharp2cuda_temp_74 = &(right_total);
#line 777 "StatisticsModule.cs"
            float csharp2cuda_temp_75 = *(csharp2cuda_temp_74);
            (*(csharp2cuda_temp_74) = __fdiv_rn(csharp2cuda_temp_75, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 779 "StatisticsModule.cs"
        __syncthreads();
#line 780 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 781 "StatisticsModule.cs"
        {
#line 781 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 782 "StatisticsModule.cs"
                {
#line 782 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 783 "StatisticsModule.cs"
#line 783 "StatisticsModule.cs"
                        float* csharp2cuda_temp_79 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 783 "StatisticsModule.cs"
                        float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 784 "StatisticsModule.cs"
                        float csharp2cuda_temp_81 = (row_means)[row];
#line 784 "StatisticsModule.cs"
                        float csharp2cuda_temp_82 = (row_means)[column];
                        (*(csharp2cuda_temp_79) = __fsub_rn(csharp2cuda_temp_80, __fsub_rn(__fadd_rn(csharp2cuda_temp_81, csharp2cuda_temp_82), left_mean)));
#line 782 "StatisticsModule.cs"
                        int* csharp2cuda_temp_78 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                    }
                }
#line 781 "StatisticsModule.cs"
                int* csharp2cuda_temp_76 = &(row);
#line 781 "StatisticsModule.cs"
                int csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                (*(csharp2cuda_temp_76) = csharp2cuda_i32_add(csharp2cuda_temp_77, blockDim.x));
            }
        }
#line 785 "StatisticsModule.cs"
        __syncthreads();
#line 786 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 787 "StatisticsModule.cs"
#line 787 "StatisticsModule.cs"
            float* csharp2cuda_temp_83 = &((output)->scalar_value);
            (*(csharp2cuda_temp_83) = right_total);
        }
#line 788 "StatisticsModule.cs"
        {
#line 788 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 789 "StatisticsModule.cs"
                {
#line 790 "StatisticsModule.cs"
#line 790 "StatisticsModule.cs"
                    float* csharp2cuda_temp_86 = &((row_means)[row]);
                    (*(csharp2cuda_temp_86) = 0.0f);
#line 791 "StatisticsModule.cs"
                    {
#line 791 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 792 "StatisticsModule.cs"
#line 792 "StatisticsModule.cs"
                            float* csharp2cuda_temp_88 = &((row_means)[row]);
#line 792 "StatisticsModule.cs"
                            float csharp2cuda_temp_89 = *(csharp2cuda_temp_88);
#line 792 "StatisticsModule.cs"
                            float csharp2cuda_temp_90 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_88) = __fadd_rn(csharp2cuda_temp_89, csharp2cuda_temp_90));
#line 791 "StatisticsModule.cs"
                            int* csharp2cuda_temp_87 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_87));
                        }
                    }
#line 793 "StatisticsModule.cs"
#line 793 "StatisticsModule.cs"
                    float* csharp2cuda_temp_91 = &((row_means)[row]);
#line 793 "StatisticsModule.cs"
                    float csharp2cuda_temp_92 = *(csharp2cuda_temp_91);
                    (*(csharp2cuda_temp_91) = __fdiv_rn(csharp2cuda_temp_92, ((float)(distance_count))));
                }
#line 788 "StatisticsModule.cs"
                int* csharp2cuda_temp_84 = &(row);
#line 788 "StatisticsModule.cs"
                int csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                (*(csharp2cuda_temp_84) = csharp2cuda_i32_add(csharp2cuda_temp_85, blockDim.x));
            }
        }
#line 795 "StatisticsModule.cs"
        __syncthreads();
#line 796 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 797 "StatisticsModule.cs"
        {
#line 797 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 798 "StatisticsModule.cs"
                {
#line 798 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 799 "StatisticsModule.cs"
#line 799 "StatisticsModule.cs"
                        float* csharp2cuda_temp_96 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 799 "StatisticsModule.cs"
                        float csharp2cuda_temp_97 = *(csharp2cuda_temp_96);
#line 800 "StatisticsModule.cs"
                        float csharp2cuda_temp_98 = (row_means)[row];
#line 800 "StatisticsModule.cs"
                        float csharp2cuda_temp_99 = (row_means)[column];
                        (*(csharp2cuda_temp_96) = __fsub_rn(csharp2cuda_temp_97, __fsub_rn(__fadd_rn(csharp2cuda_temp_98, csharp2cuda_temp_99), right_mean)));
#line 798 "StatisticsModule.cs"
                        int* csharp2cuda_temp_95 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_95));
                    }
                }
#line 797 "StatisticsModule.cs"
                int* csharp2cuda_temp_93 = &(row);
#line 797 "StatisticsModule.cs"
                int csharp2cuda_temp_94 = *(csharp2cuda_temp_93);
                (*(csharp2cuda_temp_93) = csharp2cuda_i32_add(csharp2cuda_temp_94, blockDim.x));
            }
        }
#line 801 "StatisticsModule.cs"
        __syncthreads();
#line 802 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 803 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 804 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 805 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 806 "StatisticsModule.cs"
            {
#line 806 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 807 "StatisticsModule.cs"
#line 807 "StatisticsModule.cs"
                    float* csharp2cuda_temp_101 = &(covariance_moment);
#line 807 "StatisticsModule.cs"
                    float csharp2cuda_temp_102 = *(csharp2cuda_temp_101);
#line 807 "StatisticsModule.cs"
                    float csharp2cuda_temp_103 = (left_distances)[index];
#line 807 "StatisticsModule.cs"
                    float csharp2cuda_temp_104 = (right_distances)[index];
                    (*(csharp2cuda_temp_101) = __fadd_rn(csharp2cuda_temp_102, __fmul_rn(csharp2cuda_temp_103, csharp2cuda_temp_104)));
#line 806 "StatisticsModule.cs"
                    int* csharp2cuda_temp_100 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_100));
                }
            }
        }
#line 808 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 809 "StatisticsModule.cs"
            {
#line 809 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 810 "StatisticsModule.cs"
#line 810 "StatisticsModule.cs"
                    float* csharp2cuda_temp_106 = &(left_moment);
#line 810 "StatisticsModule.cs"
                    float csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
#line 810 "StatisticsModule.cs"
                    float csharp2cuda_temp_108 = (left_distances)[index];
#line 810 "StatisticsModule.cs"
                    float csharp2cuda_temp_109 = (left_distances)[index];
                    (*(csharp2cuda_temp_106) = __fadd_rn(csharp2cuda_temp_107, __fmul_rn(csharp2cuda_temp_108, csharp2cuda_temp_109)));
#line 809 "StatisticsModule.cs"
                    int* csharp2cuda_temp_105 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_105));
                }
            }
        }
#line 811 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 812 "StatisticsModule.cs"
            {
#line 812 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 813 "StatisticsModule.cs"
#line 813 "StatisticsModule.cs"
                    float* csharp2cuda_temp_111 = &(right_moment);
#line 813 "StatisticsModule.cs"
                    float csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 813 "StatisticsModule.cs"
                    float csharp2cuda_temp_113 = (right_distances)[index];
#line 813 "StatisticsModule.cs"
                    float csharp2cuda_temp_114 = (right_distances)[index];
                    (*(csharp2cuda_temp_111) = __fadd_rn(csharp2cuda_temp_112, __fmul_rn(csharp2cuda_temp_113, csharp2cuda_temp_114)));
#line 812 "StatisticsModule.cs"
                    int* csharp2cuda_temp_110 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_110));
                }
            }
        }
#line 814 "StatisticsModule.cs"
        __syncthreads();
#line 815 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 816 "StatisticsModule.cs"
#line 816 "StatisticsModule.cs"
            float* csharp2cuda_temp_115 = &((scratch)[0]);
            (*(csharp2cuda_temp_115) = covariance_moment);
        }
#line 817 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 818 "StatisticsModule.cs"
#line 818 "StatisticsModule.cs"
            float* csharp2cuda_temp_116 = &((scratch)[1]);
            (*(csharp2cuda_temp_116) = left_moment);
        }
#line 819 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 820 "StatisticsModule.cs"
#line 820 "StatisticsModule.cs"
            float* csharp2cuda_temp_117 = &((scratch)[2]);
            (*(csharp2cuda_temp_117) = right_moment);
        }
#line 821 "StatisticsModule.cs"
        __syncthreads();
    }
#line 824 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 825 "StatisticsModule.cs"
    {
#line 826 "StatisticsModule.cs"
        switch (opcode)
        {
#line 828 "StatisticsModule.cs"
            case 0:
#line 829 "StatisticsModule.cs"
                {
#line 830 "StatisticsModule.cs"
                    int lag = 0;
#line 831 "StatisticsModule.cs"
#line 831 "StatisticsModule.cs"
                    float csharp2cuda_temp_118 = (second)->scalar_value;
#line 831 "StatisticsModule.cs"
                    int* csharp2cuda_temp_119 = &(lag);
#line 831 "StatisticsModule.cs"
                    bool csharp2cuda_temp_120 = mathblocks_sequence_positive_integer(csharp2cuda_temp_118, csharp2cuda_temp_119);
#line 831 "StatisticsModule.cs"
                    bool csharp2cuda_temp_121;
#line 831 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_120))))
                    {
#line 831 "StatisticsModule.cs"
                        int csharp2cuda_temp_122 = (first)->count;
#line 831 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = ((lag) >= (csharp2cuda_temp_122));
                    }
                    else
                    {
#line 831 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = true;
                    }
                    if (csharp2cuda_temp_121)
#line 832 "StatisticsModule.cs"
                    {
#line 833 "StatisticsModule.cs"
#line 833 "StatisticsModule.cs"
                        int* csharp2cuda_temp_123 = &((output)->valid);
                        (*(csharp2cuda_temp_123) = 0);
#line 834 "StatisticsModule.cs"
                        break;
                    }
#line 836 "StatisticsModule.cs"
                    int csharp2cuda_temp_124 = (first)->count;
#line 836 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_124, lag);
#line 837 "StatisticsModule.cs"
#line 837 "StatisticsModule.cs"
                    float* csharp2cuda_temp_125 = &((output)->scalar_value);
#line 837 "StatisticsModule.cs"
                    float csharp2cuda_temp_126 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_125) = csharp2cuda_temp_126);
#line 838 "StatisticsModule.cs"
                    break;
                }
#line 840 "StatisticsModule.cs"
            case 1:
            case 18:
#line 842 "StatisticsModule.cs"
#line 844 "StatisticsModule.cs"
                int csharp2cuda_temp_127 = (first)->count;
#line 845 "StatisticsModule.cs"
                float csharp2cuda_temp_128 = (second)->scalar_value;
#line 847 "StatisticsModule.cs"
                float* csharp2cuda_temp_129 = &((output)->scalar_value);
#line 842 "StatisticsModule.cs"
                bool csharp2cuda_temp_130 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_127, csharp2cuda_temp_128, ((opcode) == (1)), csharp2cuda_temp_129);
                if ((!(csharp2cuda_temp_130)))
                {
#line 848 "StatisticsModule.cs"
#line 848 "StatisticsModule.cs"
                    int* csharp2cuda_temp_131 = &((output)->valid);
                    (*(csharp2cuda_temp_131) = 0);
                }
#line 849 "StatisticsModule.cs"
                break;
#line 850 "StatisticsModule.cs"
            case 2:
#line 851 "StatisticsModule.cs"
                {
#line 852 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 853 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 854 "StatisticsModule.cs"
                    mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 855 "StatisticsModule.cs"
#line 855 "StatisticsModule.cs"
                    bool csharp2cuda_temp_132;
#line 855 "StatisticsModule.cs"
                    if (!(((rows) <= (0))))
                    {
#line 855 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = ((columns) <= (0));
                    }
                    else
                    {
#line 855 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = true;
                    }
#line 855 "StatisticsModule.cs"
                    bool csharp2cuda_temp_133;
#line 855 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_132))
                    {
#line 855 "StatisticsModule.cs"
                        csharp2cuda_temp_133 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 855 "StatisticsModule.cs"
                        csharp2cuda_temp_133 = true;
                    }
                    if (csharp2cuda_temp_133)
#line 856 "StatisticsModule.cs"
                    {
#line 857 "StatisticsModule.cs"
#line 857 "StatisticsModule.cs"
                        int* csharp2cuda_temp_134 = &((output)->valid);
                        (*(csharp2cuda_temp_134) = 0);
#line 858 "StatisticsModule.cs"
                        break;
                    }
#line 860 "StatisticsModule.cs"
                    {
#line 860 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 861 "StatisticsModule.cs"
                            {
#line 862 "StatisticsModule.cs"
#line 862 "StatisticsModule.cs"
                                float* csharp2cuda_temp_136 = &((scratch)[column]);
                                (*(csharp2cuda_temp_136) = 0.0f);
#line 863 "StatisticsModule.cs"
                                {
#line 863 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 864 "StatisticsModule.cs"
#line 864 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_138 = &((scratch)[column]);
#line 864 "StatisticsModule.cs"
                                        float csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
#line 864 "StatisticsModule.cs"
                                        float csharp2cuda_temp_140 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 864 "StatisticsModule.cs"
                                        float csharp2cuda_temp_141 = __fdiv_rn(csharp2cuda_temp_140, ((float)(rows)));
                                        (*(csharp2cuda_temp_138) = __fadd_rn(csharp2cuda_temp_139, csharp2cuda_temp_141));
#line 863 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_137 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_137));
                                    }
                                }
                            }
#line 860 "StatisticsModule.cs"
                            int* csharp2cuda_temp_135 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
                        }
                    }
#line 866 "StatisticsModule.cs"
                    {
#line 866 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 867 "StatisticsModule.cs"
                            {
#line 868 "StatisticsModule.cs"
                                {
#line 868 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 869 "StatisticsModule.cs"
                                        {
#line 870 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 871 "StatisticsModule.cs"
                                            {
#line 871 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 872 "StatisticsModule.cs"
                                                    {
#line 873 "StatisticsModule.cs"
#line 873 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_145 = &(sum);
#line 873 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 873 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_147 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 873 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_148 = (scratch)[left];
#line 874 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_149 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 874 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_150 = (scratch)[right];
                                                        (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, __fmul_rn(__fsub_rn(csharp2cuda_temp_147, csharp2cuda_temp_148), __fsub_rn(csharp2cuda_temp_149, csharp2cuda_temp_150))));
                                                    }
#line 871 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_144 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
                                                }
                                            }
#line 876 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 877 "StatisticsModule.cs"
#line 877 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_151 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_151) = covariance);
#line 878 "StatisticsModule.cs"
#line 878 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_152 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_152) = covariance);
#line 879 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 879 "StatisticsModule.cs"
#line 879 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_153 = &((output)->valid);
                                                (*(csharp2cuda_temp_153) = 0);
                                            }
                                        }
#line 868 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_143 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                                    }
                                }
                            }
#line 866 "StatisticsModule.cs"
                            int* csharp2cuda_temp_142 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                        }
                    }
#line 882 "StatisticsModule.cs"
                    break;
                }
#line 884 "StatisticsModule.cs"
            case 3:
#line 885 "StatisticsModule.cs"
                {
#line 886 "StatisticsModule.cs"
                    int count = (first)->count;
#line 887 "StatisticsModule.cs"
#line 887 "StatisticsModule.cs"
                    bool csharp2cuda_temp_154;
#line 887 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 887 "StatisticsModule.cs"
                        int csharp2cuda_temp_155 = (second)->count;
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_154 = ((count) != (csharp2cuda_temp_155));
                    }
                    else
                    {
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_154 = true;
                    }
#line 887 "StatisticsModule.cs"
                    bool csharp2cuda_temp_156;
#line 887 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_154))
                    {
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 887 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = true;
                    }
                    if (csharp2cuda_temp_156)
#line 888 "StatisticsModule.cs"
                    {
#line 889 "StatisticsModule.cs"
#line 889 "StatisticsModule.cs"
                        int* csharp2cuda_temp_157 = &((output)->valid);
                        (*(csharp2cuda_temp_157) = 0);
#line 890 "StatisticsModule.cs"
                        break;
                    }
#line 892 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 893 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 894 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 895 "StatisticsModule.cs"
#line 895 "StatisticsModule.cs"
                    float* csharp2cuda_temp_158 = &(covariance_square);
#line 895 "StatisticsModule.cs"
                    float csharp2cuda_temp_159 = *(csharp2cuda_temp_158);
                    (*(csharp2cuda_temp_158) = __fdiv_rn(csharp2cuda_temp_159, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 896 "StatisticsModule.cs"
#line 896 "StatisticsModule.cs"
                    float* csharp2cuda_temp_160 = &(left_variance_square);
#line 896 "StatisticsModule.cs"
                    float csharp2cuda_temp_161 = *(csharp2cuda_temp_160);
                    (*(csharp2cuda_temp_160) = __fdiv_rn(csharp2cuda_temp_161, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 897 "StatisticsModule.cs"
#line 897 "StatisticsModule.cs"
                    float* csharp2cuda_temp_162 = &(right_variance_square);
#line 897 "StatisticsModule.cs"
                    float csharp2cuda_temp_163 = *(csharp2cuda_temp_162);
                    (*(csharp2cuda_temp_162) = __fdiv_rn(csharp2cuda_temp_163, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 898 "StatisticsModule.cs"
#line 898 "StatisticsModule.cs"
                    float* csharp2cuda_temp_164 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_164) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 900 "StatisticsModule.cs"
                    break;
                }
#line 902 "StatisticsModule.cs"
            case 4:
#line 903 "StatisticsModule.cs"
                {
#line 904 "StatisticsModule.cs"
#line 904 "StatisticsModule.cs"
                    int csharp2cuda_temp_165 = (second)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_165, 1));
#line 905 "StatisticsModule.cs"
                    {
#line 905 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 905 "StatisticsModule.cs"
                            int csharp2cuda_temp_167 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_167))))
                                break;
#line 906 "StatisticsModule.cs"
                            {
#line 907 "StatisticsModule.cs"
#line 907 "StatisticsModule.cs"
                                float csharp2cuda_temp_168 = (b)[index];
#line 907 "StatisticsModule.cs"
                                float csharp2cuda_temp_169 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_168) <= (csharp2cuda_temp_169)))
#line 908 "StatisticsModule.cs"
                                {
#line 909 "StatisticsModule.cs"
#line 909 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_170 = &((output)->valid);
                                    (*(csharp2cuda_temp_170) = 0);
#line 910 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 905 "StatisticsModule.cs"
                            int* csharp2cuda_temp_166 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_166));
                        }
                    }
#line 913 "StatisticsModule.cs"
                    {
#line 913 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 913 "StatisticsModule.cs"
                            bool csharp2cuda_temp_172 = (output)->valid;
#line 913 "StatisticsModule.cs"
                            bool csharp2cuda_temp_173;
#line 913 "StatisticsModule.cs"
                            if (csharp2cuda_temp_172)
                            {
#line 913 "StatisticsModule.cs"
                                int csharp2cuda_temp_174 = (output)->count;
#line 913 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = ((index) < (csharp2cuda_temp_174));
                            }
                            else
                            {
#line 913 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = false;
                            }
                            if (!(csharp2cuda_temp_173))
                                break;
#line 914 "StatisticsModule.cs"
#line 914 "StatisticsModule.cs"
                            float* csharp2cuda_temp_175 = &((result)[index]);
                            (*(csharp2cuda_temp_175) = 0.0f);
#line 913 "StatisticsModule.cs"
                            int* csharp2cuda_temp_171 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_171));
                        }
                    }
#line 915 "StatisticsModule.cs"
                    {
#line 915 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 915 "StatisticsModule.cs"
                            bool csharp2cuda_temp_177 = (output)->valid;
#line 915 "StatisticsModule.cs"
                            bool csharp2cuda_temp_178;
#line 915 "StatisticsModule.cs"
                            if (csharp2cuda_temp_177)
                            {
#line 915 "StatisticsModule.cs"
                                int csharp2cuda_temp_179 = (first)->count;
#line 915 "StatisticsModule.cs"
                                csharp2cuda_temp_178 = ((value_index) < (csharp2cuda_temp_179));
                            }
                            else
                            {
#line 915 "StatisticsModule.cs"
                                csharp2cuda_temp_178 = false;
                            }
                            if (!(csharp2cuda_temp_178))
                                break;
#line 916 "StatisticsModule.cs"
                            {
#line 917 "StatisticsModule.cs"
                                int lower = 0;
#line 918 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 919 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 920 "StatisticsModule.cs"
                                    {
#line 921 "StatisticsModule.cs"
                                        int csharp2cuda_temp_180 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 921 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_180);
#line 922 "StatisticsModule.cs"
#line 922 "StatisticsModule.cs"
                                        float csharp2cuda_temp_181 = (a)[value_index];
#line 922 "StatisticsModule.cs"
                                        float csharp2cuda_temp_182 = (b)[middle];
                                        if (((csharp2cuda_temp_181) <= (csharp2cuda_temp_182)))
                                        {
#line 923 "StatisticsModule.cs"
#line 923 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_183 = &(upper);
                                            (*(csharp2cuda_temp_183) = middle);
                                        }
                                        else
                                        {
#line 925 "StatisticsModule.cs"
#line 925 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_184 = &(lower);
                                            (*(csharp2cuda_temp_184) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 927 "StatisticsModule.cs"
#line 927 "StatisticsModule.cs"
                                float* csharp2cuda_temp_185 = &((result)[lower]);
#line 927 "StatisticsModule.cs"
                                float csharp2cuda_temp_186 = *(csharp2cuda_temp_185);
                                (*(csharp2cuda_temp_185) = __fadd_rn(csharp2cuda_temp_186, 1.0f));
                            }
#line 915 "StatisticsModule.cs"
                            int* csharp2cuda_temp_176 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_176));
                        }
                    }
#line 929 "StatisticsModule.cs"
                    break;
                }
#line 931 "StatisticsModule.cs"
            case 5:
#line 932 "StatisticsModule.cs"
                {
#line 933 "StatisticsModule.cs"
#line 933 "StatisticsModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 933 "StatisticsModule.cs"
                    bool csharp2cuda_temp_188;
#line 933 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_187) <= (0))))
                    {
#line 933 "StatisticsModule.cs"
                        csharp2cuda_temp_188 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 933 "StatisticsModule.cs"
                        csharp2cuda_temp_188 = true;
                    }
                    if (csharp2cuda_temp_188)
#line 934 "StatisticsModule.cs"
                    {
#line 935 "StatisticsModule.cs"
#line 935 "StatisticsModule.cs"
                        int* csharp2cuda_temp_189 = &((output)->valid);
                        (*(csharp2cuda_temp_189) = 0);
#line 936 "StatisticsModule.cs"
                        break;
                    }
#line 938 "StatisticsModule.cs"
#line 938 "StatisticsModule.cs"
                    int csharp2cuda_temp_190 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_190, scratch, false);
#line 939 "StatisticsModule.cs"
#line 939 "StatisticsModule.cs"
                    float* csharp2cuda_temp_191 = &((output)->scalar_value);
#line 940 "StatisticsModule.cs"
                    int csharp2cuda_temp_192 = (first)->count;
#line 940 "StatisticsModule.cs"
                    float csharp2cuda_temp_193 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_192, 0.75f);
#line 941 "StatisticsModule.cs"
                    int csharp2cuda_temp_194 = (first)->count;
#line 941 "StatisticsModule.cs"
                    float csharp2cuda_temp_195 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_194, 0.25f);
                    (*(csharp2cuda_temp_191) = __fsub_rn(csharp2cuda_temp_193, csharp2cuda_temp_195));
#line 942 "StatisticsModule.cs"
                    break;
                }
#line 944 "StatisticsModule.cs"
            case 6:
#line 945 "StatisticsModule.cs"
                {
#line 946 "StatisticsModule.cs"
#line 946 "StatisticsModule.cs"
                    int csharp2cuda_temp_196 = (first)->count;
#line 946 "StatisticsModule.cs"
                    int csharp2cuda_temp_197 = (second)->count;
#line 946 "StatisticsModule.cs"
                    bool csharp2cuda_temp_198;
#line 946 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_196) != (csharp2cuda_temp_197))))
                    {
#line 946 "StatisticsModule.cs"
                        int csharp2cuda_temp_199 = (first)->count;
#line 946 "StatisticsModule.cs"
                        bool csharp2cuda_temp_200;
#line 946 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_199) > (24)))
                        {
#line 946 "StatisticsModule.cs"
                            csharp2cuda_temp_200 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 946 "StatisticsModule.cs"
                            csharp2cuda_temp_200 = false;
                        }
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_198 = csharp2cuda_temp_200;
                    }
                    else
                    {
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_198 = true;
                    }
                    if (csharp2cuda_temp_198)
#line 947 "StatisticsModule.cs"
                    {
#line 948 "StatisticsModule.cs"
#line 948 "StatisticsModule.cs"
                        int* csharp2cuda_temp_201 = &((output)->valid);
                        (*(csharp2cuda_temp_201) = 0);
#line 949 "StatisticsModule.cs"
                        break;
                    }
#line 951 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 952 "StatisticsModule.cs"
                    {
#line 952 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 952 "StatisticsModule.cs"
                            int csharp2cuda_temp_203 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_203))))
                                break;
#line 953 "StatisticsModule.cs"
#line 953 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_204 = &(finite_operands);
#line 953 "StatisticsModule.cs"
                            bool csharp2cuda_temp_205;
#line 953 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 953 "StatisticsModule.cs"
                                float csharp2cuda_temp_206 = (a)[index];
#line 953 "StatisticsModule.cs"
                                csharp2cuda_temp_205 = isfinite(csharp2cuda_temp_206);
                            }
                            else
                            {
#line 953 "StatisticsModule.cs"
                                csharp2cuda_temp_205 = false;
                            }
#line 953 "StatisticsModule.cs"
                            bool csharp2cuda_temp_207;
#line 953 "StatisticsModule.cs"
                            if (csharp2cuda_temp_205)
                            {
#line 953 "StatisticsModule.cs"
                                float csharp2cuda_temp_208 = (b)[index];
#line 953 "StatisticsModule.cs"
                                csharp2cuda_temp_207 = isfinite(csharp2cuda_temp_208);
                            }
                            else
                            {
#line 953 "StatisticsModule.cs"
                                csharp2cuda_temp_207 = false;
                            }
                            (*(csharp2cuda_temp_204) = csharp2cuda_temp_207);
#line 952 "StatisticsModule.cs"
                            int* csharp2cuda_temp_202 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_202));
                        }
                    }
#line 954 "StatisticsModule.cs"
#line 954 "StatisticsModule.cs"
                    bool csharp2cuda_temp_209;
#line 954 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 955 "StatisticsModule.cs"
                        int csharp2cuda_temp_210 = (first)->count;
#line 955 "StatisticsModule.cs"
                        float* csharp2cuda_temp_211 = &((output)->scalar_value);
#line 955 "StatisticsModule.cs"
                        bool csharp2cuda_temp_212 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_210, scratch, 1, csharp2cuda_temp_211);
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_209 = (!(csharp2cuda_temp_212));
                    }
                    else
                    {
#line 954 "StatisticsModule.cs"
                        csharp2cuda_temp_209 = true;
                    }
                    if (csharp2cuda_temp_209)
                    {
#line 956 "StatisticsModule.cs"
#line 956 "StatisticsModule.cs"
                        int* csharp2cuda_temp_213 = &((output)->valid);
                        (*(csharp2cuda_temp_213) = 0);
                    }
#line 957 "StatisticsModule.cs"
                    break;
                }
#line 959 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 965 "StatisticsModule.cs"
                {
#line 966 "StatisticsModule.cs"
#line 966 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 966 "StatisticsModule.cs"
                    bool csharp2cuda_temp_215;
#line 966 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_214) <= (0))))
                    {
#line 966 "StatisticsModule.cs"
                        int csharp2cuda_temp_216 = (first)->count;
#line 966 "StatisticsModule.cs"
                        int csharp2cuda_temp_217 = (second)->count;
#line 966 "StatisticsModule.cs"
                        csharp2cuda_temp_215 = ((csharp2cuda_temp_216) != (csharp2cuda_temp_217));
                    }
                    else
                    {
#line 966 "StatisticsModule.cs"
                        csharp2cuda_temp_215 = true;
                    }
                    if (csharp2cuda_temp_215)
#line 967 "StatisticsModule.cs"
                    {
#line 968 "StatisticsModule.cs"
#line 968 "StatisticsModule.cs"
                        int* csharp2cuda_temp_218 = &((output)->valid);
                        (*(csharp2cuda_temp_218) = 0);
#line 969 "StatisticsModule.cs"
                        break;
                    }
#line 971 "StatisticsModule.cs"
                    int csharp2cuda_temp_219 = (first)->count;
#line 971 "StatisticsModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_219);
#line 972 "StatisticsModule.cs"
#line 972 "StatisticsModule.cs"
                    bool csharp2cuda_temp_220;
#line 972 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 972 "StatisticsModule.cs"
                        csharp2cuda_temp_220 = ((opcode) == (20));
                    }
                    else
                    {
#line 972 "StatisticsModule.cs"
                        csharp2cuda_temp_220 = true;
                    }
                    if (csharp2cuda_temp_220)
#line 973 "StatisticsModule.cs"
                    {
#line 974 "StatisticsModule.cs"
#line 974 "StatisticsModule.cs"
                        float* csharp2cuda_temp_221 = &((output)->scalar_value);
#line 974 "StatisticsModule.cs"
                        float csharp2cuda_temp_222;
#line 974 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 974 "StatisticsModule.cs"
                            csharp2cuda_temp_222 = covariance;
                        }
                        else
                        {
#line 976 "StatisticsModule.cs"
                            int csharp2cuda_temp_223 = (first)->count;
#line 976 "StatisticsModule.cs"
                            int csharp2cuda_temp_224 = (first)->count;
#line 974 "StatisticsModule.cs"
                            csharp2cuda_temp_222 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_223))), __fsub_rn(((float)(csharp2cuda_temp_224)), 1.0f));
                        }
                        (*(csharp2cuda_temp_221) = csharp2cuda_temp_222);
                    }
                    else
                    {
#line 978 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 979 "StatisticsModule.cs"
                        {
#line 980 "StatisticsModule.cs"
#line 980 "StatisticsModule.cs"
                            float* csharp2cuda_temp_225 = &((output)->scalar_value);
#line 981 "StatisticsModule.cs"
                            int csharp2cuda_temp_226 = (first)->count;
#line 981 "StatisticsModule.cs"
                            float csharp2cuda_temp_227 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_226);
                            (*(csharp2cuda_temp_225) = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_227));
                        }
                        else
                        {
#line 983 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 984 "StatisticsModule.cs"
                            {
#line 986 "StatisticsModule.cs"
                                int csharp2cuda_temp_228 = (first)->count;
#line 986 "StatisticsModule.cs"
                                float csharp2cuda_temp_229 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_228);
#line 985 "StatisticsModule.cs"
                                float slope = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_229);
#line 987 "StatisticsModule.cs"
#line 987 "StatisticsModule.cs"
                                float* csharp2cuda_temp_230 = &((output)->scalar_value);
#line 987 "StatisticsModule.cs"
                                int csharp2cuda_temp_231 = (first)->count;
#line 987 "StatisticsModule.cs"
                                float csharp2cuda_temp_232 = mathblocks_statistics_mean(b, csharp2cuda_temp_231);
#line 988 "StatisticsModule.cs"
                                int csharp2cuda_temp_233 = (first)->count;
#line 988 "StatisticsModule.cs"
                                float csharp2cuda_temp_234 = mathblocks_statistics_mean(a, csharp2cuda_temp_233);
                                (*(csharp2cuda_temp_230) = __fsub_rn(csharp2cuda_temp_232, __fmul_rn(slope, csharp2cuda_temp_234)));
                            }
                            else
#line 991 "StatisticsModule.cs"
                            {
#line 994 "StatisticsModule.cs"
                                int csharp2cuda_temp_235 = (first)->count;
#line 994 "StatisticsModule.cs"
                                float csharp2cuda_temp_236 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_235);
#line 995 "StatisticsModule.cs"
                                int csharp2cuda_temp_237 = (first)->count;
#line 995 "StatisticsModule.cs"
                                float csharp2cuda_temp_238 = mathblocks_statistics_population_variance(b, csharp2cuda_temp_237);
#line 992 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_correlation_value(covariance, csharp2cuda_temp_236, csharp2cuda_temp_238);
#line 996 "StatisticsModule.cs"
#line 996 "StatisticsModule.cs"
                                float* csharp2cuda_temp_239 = &((output)->scalar_value);
#line 996 "StatisticsModule.cs"
                                float csharp2cuda_temp_240;
#line 996 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 996 "StatisticsModule.cs"
                                    csharp2cuda_temp_240 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 996 "StatisticsModule.cs"
                                    csharp2cuda_temp_240 = correlation;
                                }
                                (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
                            }
                        }
                    }
#line 998 "StatisticsModule.cs"
                    break;
                }
#line 1000 "StatisticsModule.cs"
            case 10:
#line 1001 "StatisticsModule.cs"
                {
#line 1002 "StatisticsModule.cs"
#line 1002 "StatisticsModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
#line 1002 "StatisticsModule.cs"
                    bool csharp2cuda_temp_242;
#line 1002 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_241) <= (0))))
                    {
#line 1002 "StatisticsModule.cs"
                        csharp2cuda_temp_242 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1002 "StatisticsModule.cs"
                        csharp2cuda_temp_242 = true;
                    }
                    if (csharp2cuda_temp_242)
#line 1003 "StatisticsModule.cs"
                    {
#line 1004 "StatisticsModule.cs"
#line 1004 "StatisticsModule.cs"
                        int* csharp2cuda_temp_243 = &((output)->valid);
                        (*(csharp2cuda_temp_243) = 0);
#line 1005 "StatisticsModule.cs"
                        break;
                    }
#line 1007 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 1008 "StatisticsModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 1008 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_244);
#line 1009 "StatisticsModule.cs"
#line 1009 "StatisticsModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_245, sorted, false);
#line 1010 "StatisticsModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1010 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_246, 0.5f);
#line 1011 "StatisticsModule.cs"
                    {
#line 1011 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 1011 "StatisticsModule.cs"
                            int csharp2cuda_temp_248 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_248))))
                                break;
#line 1012 "StatisticsModule.cs"
#line 1012 "StatisticsModule.cs"
                            float* csharp2cuda_temp_249 = &((deviations)[index]);
#line 1012 "StatisticsModule.cs"
                            float csharp2cuda_temp_250 = (a)[index];
                            (*(csharp2cuda_temp_249) = fabsf(__fsub_rn(csharp2cuda_temp_250, median)));
#line 1011 "StatisticsModule.cs"
                            int* csharp2cuda_temp_247 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_247));
                        }
                    }
#line 1013 "StatisticsModule.cs"
#line 1013 "StatisticsModule.cs"
                    int csharp2cuda_temp_251 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_251, sorted, false);
#line 1014 "StatisticsModule.cs"
#line 1014 "StatisticsModule.cs"
                    float* csharp2cuda_temp_252 = &((output)->scalar_value);
#line 1014 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (first)->count;
#line 1014 "StatisticsModule.cs"
                    float csharp2cuda_temp_254 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_253, 0.5f);
                    (*(csharp2cuda_temp_252) = csharp2cuda_temp_254);
#line 1015 "StatisticsModule.cs"
                    break;
                }
#line 1017 "StatisticsModule.cs"
            case 13:
            case 14:
#line 1019 "StatisticsModule.cs"
#line 1021 "StatisticsModule.cs"
                int csharp2cuda_temp_255 = (first)->count;
#line 1023 "StatisticsModule.cs"
                float* csharp2cuda_temp_256 = &((output)->scalar_value);
#line 1019 "StatisticsModule.cs"
                bool csharp2cuda_temp_257 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_255, ((opcode) == (13)), csharp2cuda_temp_256);
                if ((!(csharp2cuda_temp_257)))
                {
#line 1024 "StatisticsModule.cs"
#line 1024 "StatisticsModule.cs"
                    int* csharp2cuda_temp_258 = &((output)->valid);
                    (*(csharp2cuda_temp_258) = 0);
                }
#line 1025 "StatisticsModule.cs"
                break;
#line 1026 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 1030 "StatisticsModule.cs"
                {
#line 1031 "StatisticsModule.cs"
#line 1031 "StatisticsModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
                    if (((csharp2cuda_temp_259) <= (0)))
#line 1032 "StatisticsModule.cs"
                    {
#line 1033 "StatisticsModule.cs"
#line 1033 "StatisticsModule.cs"
                        int* csharp2cuda_temp_260 = &((output)->valid);
                        (*(csharp2cuda_temp_260) = 0);
#line 1034 "StatisticsModule.cs"
                        break;
                    }
#line 1036 "StatisticsModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
#line 1036 "StatisticsModule.cs"
                    float variance = mathblocks_statistics_population_variance(a, csharp2cuda_temp_261);
#line 1037 "StatisticsModule.cs"
#line 1037 "StatisticsModule.cs"
                    bool csharp2cuda_temp_262;
#line 1037 "StatisticsModule.cs"
                    if (!(((opcode) == (21))))
                    {
#line 1037 "StatisticsModule.cs"
                        csharp2cuda_temp_262 = ((opcode) == (22));
                    }
                    else
                    {
#line 1037 "StatisticsModule.cs"
                        csharp2cuda_temp_262 = true;
                    }
                    if (csharp2cuda_temp_262)
                    {
#line 1038 "StatisticsModule.cs"
#line 1038 "StatisticsModule.cs"
                        float* csharp2cuda_temp_263 = &(variance);
#line 1038 "StatisticsModule.cs"
                        int csharp2cuda_temp_264 = (first)->count;
#line 1038 "StatisticsModule.cs"
                        int csharp2cuda_temp_265 = (first)->count;
#line 1038 "StatisticsModule.cs"
                        float csharp2cuda_temp_266 = __fdiv_rn(__fmul_rn(variance, ((float)(csharp2cuda_temp_264))), __fsub_rn(((float)(csharp2cuda_temp_265)), 1.0f));
                        (*(csharp2cuda_temp_263) = csharp2cuda_temp_266);
                    }
#line 1039 "StatisticsModule.cs"
#line 1039 "StatisticsModule.cs"
                    float* csharp2cuda_temp_267 = &((output)->scalar_value);
#line 1039 "StatisticsModule.cs"
                    bool csharp2cuda_temp_268;
#line 1039 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 1039 "StatisticsModule.cs"
                        csharp2cuda_temp_268 = ((opcode) == (21));
                    }
                    else
                    {
#line 1039 "StatisticsModule.cs"
                        csharp2cuda_temp_268 = true;
                    }
#line 1039 "StatisticsModule.cs"
                    float csharp2cuda_temp_269;
#line 1039 "StatisticsModule.cs"
                    if (csharp2cuda_temp_268)
                    {
#line 1039 "StatisticsModule.cs"
                        csharp2cuda_temp_269 = mathblocks_square_root(variance);
                    }
                    else
                    {
#line 1039 "StatisticsModule.cs"
                        csharp2cuda_temp_269 = variance;
                    }
                    (*(csharp2cuda_temp_267) = csharp2cuda_temp_269);
#line 1042 "StatisticsModule.cs"
                    break;
                }
#line 1044 "StatisticsModule.cs"
            case 17:
#line 1045 "StatisticsModule.cs"
                {
#line 1046 "StatisticsModule.cs"
#line 1046 "StatisticsModule.cs"
                    int csharp2cuda_temp_270 = (first)->count;
#line 1046 "StatisticsModule.cs"
                    bool csharp2cuda_temp_271;
#line 1046 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_270) <= (0))))
                    {
#line 1046 "StatisticsModule.cs"
                        csharp2cuda_temp_271 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1046 "StatisticsModule.cs"
                        csharp2cuda_temp_271 = true;
                    }
                    if (csharp2cuda_temp_271)
#line 1047 "StatisticsModule.cs"
                    {
#line 1048 "StatisticsModule.cs"
#line 1048 "StatisticsModule.cs"
                        int* csharp2cuda_temp_272 = &((output)->valid);
                        (*(csharp2cuda_temp_272) = 0);
#line 1049 "StatisticsModule.cs"
                        break;
                    }
#line 1051 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (first)->count;
#line 1051 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_273, scratch);
#line 1052 "StatisticsModule.cs"
#line 1052 "StatisticsModule.cs"
                    float* csharp2cuda_temp_274 = &((output)->scalar_value);
#line 1052 "StatisticsModule.cs"
                    float csharp2cuda_temp_275 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_274) = csharp2cuda_temp_275);
#line 1053 "StatisticsModule.cs"
                    break;
                }
#line 1055 "StatisticsModule.cs"
            case 19:
#line 1056 "StatisticsModule.cs"
#line 1056 "StatisticsModule.cs"
                float* csharp2cuda_temp_276 = &((output)->scalar_value);
#line 1057 "StatisticsModule.cs"
                int csharp2cuda_temp_277 = (first)->count;
#line 1057 "StatisticsModule.cs"
                int csharp2cuda_temp_278 = (first)->count;
#line 1057 "StatisticsModule.cs"
                float csharp2cuda_temp_279 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_277), ((float)(csharp2cuda_temp_278)));
                (*(csharp2cuda_temp_276) = mathblocks_square_root(csharp2cuda_temp_279));
#line 1058 "StatisticsModule.cs"
                break;
#line 1059 "StatisticsModule.cs"
            case 23:
#line 1060 "StatisticsModule.cs"
                {
#line 1061 "StatisticsModule.cs"
#line 1061 "StatisticsModule.cs"
                    int csharp2cuda_temp_280 = (first)->count;
#line 1061 "StatisticsModule.cs"
                    bool csharp2cuda_temp_281;
#line 1061 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_280) <= (0))))
                    {
#line 1061 "StatisticsModule.cs"
                        int csharp2cuda_temp_282 = (first)->count;
#line 1061 "StatisticsModule.cs"
                        int csharp2cuda_temp_283 = (second)->count;
#line 1061 "StatisticsModule.cs"
                        csharp2cuda_temp_281 = ((csharp2cuda_temp_282) != (csharp2cuda_temp_283));
                    }
                    else
                    {
#line 1061 "StatisticsModule.cs"
                        csharp2cuda_temp_281 = true;
                    }
#line 1061 "StatisticsModule.cs"
                    bool csharp2cuda_temp_284;
#line 1061 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_281))
                    {
#line 1061 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1061 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = true;
                    }
                    if (csharp2cuda_temp_284)
#line 1062 "StatisticsModule.cs"
                    {
#line 1063 "StatisticsModule.cs"
#line 1063 "StatisticsModule.cs"
                        int* csharp2cuda_temp_285 = &((output)->valid);
                        (*(csharp2cuda_temp_285) = 0);
#line 1064 "StatisticsModule.cs"
                        break;
                    }
#line 1066 "StatisticsModule.cs"
#line 1066 "StatisticsModule.cs"
                    bool csharp2cuda_temp_286 = (output)->valid;
                    if ((!(csharp2cuda_temp_286)))
                    {
#line 1067 "StatisticsModule.cs"
                        break;
                    }
#line 1069 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 1070 "StatisticsModule.cs"
                    int csharp2cuda_temp_287 = (first)->count;
#line 1070 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_287);
#line 1071 "StatisticsModule.cs"
#line 1071 "StatisticsModule.cs"
                    float* csharp2cuda_temp_288 = &((output)->scalar_value);
#line 1074 "StatisticsModule.cs"
                    int csharp2cuda_temp_289 = (first)->count;
#line 1071 "StatisticsModule.cs"
                    float csharp2cuda_temp_290 = mathblocks_statistics_pearson_ranks_strided(left_ranks, right_ranks, csharp2cuda_temp_289, 1);
                    (*(csharp2cuda_temp_288) = csharp2cuda_temp_290);
#line 1076 "StatisticsModule.cs"
                    break;
                }
#line 1078 "StatisticsModule.cs"
            case 24:
#line 1079 "StatisticsModule.cs"
                {
#line 1080 "StatisticsModule.cs"
#line 1080 "StatisticsModule.cs"
                    int csharp2cuda_temp_291 = (first)->count;
#line 1080 "StatisticsModule.cs"
                    int csharp2cuda_temp_292 = (second)->count;
#line 1080 "StatisticsModule.cs"
                    bool csharp2cuda_temp_293;
#line 1080 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_291) != (csharp2cuda_temp_292))))
                    {
#line 1080 "StatisticsModule.cs"
                        csharp2cuda_temp_293 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1080 "StatisticsModule.cs"
                        csharp2cuda_temp_293 = true;
                    }
                    if (csharp2cuda_temp_293)
#line 1081 "StatisticsModule.cs"
                    {
#line 1082 "StatisticsModule.cs"
#line 1082 "StatisticsModule.cs"
                        int* csharp2cuda_temp_294 = &((output)->valid);
                        (*(csharp2cuda_temp_294) = 0);
#line 1083 "StatisticsModule.cs"
                        break;
                    }
#line 1085 "StatisticsModule.cs"
                    int csharp2cuda_temp_295 = (first)->count;
#line 1085 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_295, scratch);
#line 1086 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 1087 "StatisticsModule.cs"
#line 1087 "StatisticsModule.cs"
                        int* csharp2cuda_temp_296 = &((output)->valid);
                        (*(csharp2cuda_temp_296) = 0);
                    }
                    else
                    {
#line 1089 "StatisticsModule.cs"
#line 1089 "StatisticsModule.cs"
                        float* csharp2cuda_temp_297 = &((output)->scalar_value);
#line 1089 "StatisticsModule.cs"
                        float csharp2cuda_temp_298 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_297) = csharp2cuda_temp_298);
                    }
#line 1090 "StatisticsModule.cs"
                    break;
                }
#line 1092 "StatisticsModule.cs"
            case 25:
            case 26:
#line 1094 "StatisticsModule.cs"
#line 1094 "StatisticsModule.cs"
                int csharp2cuda_temp_299 = (first)->count;
#line 1094 "StatisticsModule.cs"
                int csharp2cuda_temp_300 = (second)->count;
#line 1094 "StatisticsModule.cs"
                bool csharp2cuda_temp_301;
#line 1094 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_299) != (csharp2cuda_temp_300))))
                {
#line 1098 "StatisticsModule.cs"
                    int csharp2cuda_temp_302 = (first)->count;
#line 1100 "StatisticsModule.cs"
                    float* csharp2cuda_temp_303 = &((output)->scalar_value);
#line 1095 "StatisticsModule.cs"
                    bool csharp2cuda_temp_304 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_302, ((opcode) == (26)), csharp2cuda_temp_303);
#line 1094 "StatisticsModule.cs"
                    csharp2cuda_temp_301 = (!(csharp2cuda_temp_304));
                }
                else
                {
#line 1094 "StatisticsModule.cs"
                    csharp2cuda_temp_301 = true;
                }
                if (csharp2cuda_temp_301)
                {
#line 1101 "StatisticsModule.cs"
#line 1101 "StatisticsModule.cs"
                    int* csharp2cuda_temp_305 = &((output)->valid);
                    (*(csharp2cuda_temp_305) = 0);
                }
#line 1102 "StatisticsModule.cs"
                break;
        }
#line 1104 "StatisticsModule.cs"
#line 1104 "StatisticsModule.cs"
        bool csharp2cuda_temp_306 = (output)->valid;
#line 1104 "StatisticsModule.cs"
        bool csharp2cuda_temp_307;
#line 1104 "StatisticsModule.cs"
        if (csharp2cuda_temp_306)
        {
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_307 = ((opcode) != (2));
        }
        else
        {
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_307 = false;
        }
#line 1104 "StatisticsModule.cs"
        bool csharp2cuda_temp_308;
#line 1104 "StatisticsModule.cs"
        if (csharp2cuda_temp_307)
        {
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_308 = ((opcode) != (4));
        }
        else
        {
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_308 = false;
        }
#line 1104 "StatisticsModule.cs"
        bool csharp2cuda_temp_309;
#line 1104 "StatisticsModule.cs"
        if (csharp2cuda_temp_308)
        {
#line 1104 "StatisticsModule.cs"
            float csharp2cuda_temp_310 = (output)->scalar_value;
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_309 = (!(isfinite(csharp2cuda_temp_310)));
        }
        else
        {
#line 1104 "StatisticsModule.cs"
            csharp2cuda_temp_309 = false;
        }
        if (csharp2cuda_temp_309)
        {
#line 1105 "StatisticsModule.cs"
#line 1105 "StatisticsModule.cs"
            int* csharp2cuda_temp_311 = &((output)->valid);
            (*(csharp2cuda_temp_311) = 0);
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

#line 372 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 374 "StatisticsModule.cs"
{
#line 375 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 376 "StatisticsModule.cs"
    int run_start = 0;
#line 377 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 378 "StatisticsModule.cs"
    {
#line 378 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 379 "StatisticsModule.cs"
            {
#line 380 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 381 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 382 "StatisticsModule.cs"
                {
#line 383 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 384 "StatisticsModule.cs"
#line 384 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 384 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 384 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 385 "StatisticsModule.cs"
#line 385 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 386 "StatisticsModule.cs"
#line 386 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 378 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 389 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 390 "StatisticsModule.cs"
#line 390 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 470 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 478 "StatisticsModule.cs"
{
#line 479 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 480 "StatisticsModule.cs"
    {
#line 481 "StatisticsModule.cs"
#line 481 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 482 "StatisticsModule.cs"
        return false;
    }
#line 484 "StatisticsModule.cs"
    if (((count) <= (24)))
#line 485 "StatisticsModule.cs"
    {
#line 486 "StatisticsModule.cs"
        long long concordant_small = ((long long)(0));
#line 487 "StatisticsModule.cs"
        long long discordant_small = ((long long)(0));
#line 488 "StatisticsModule.cs"
        long long left_ties_small = ((long long)(0));
#line 489 "StatisticsModule.cs"
        long long right_ties_small = ((long long)(0));
#line 490 "StatisticsModule.cs"
        {
#line 490 "StatisticsModule.cs"
            int first = 0;
            while (true)
            {
                if (!(((first) < (csharp2cuda_i32_sub(count, 1)))))
                    break;
#line 491 "StatisticsModule.cs"
                {
#line 492 "StatisticsModule.cs"
                    float x_first = (left_values)[first];
#line 493 "StatisticsModule.cs"
                    float y_first = (right_values)[first];
#line 494 "StatisticsModule.cs"
                    {
#line 494 "StatisticsModule.cs"
                        int second = csharp2cuda_i32_add(first, 1);
                        while (true)
                        {
                            if (!(((second) < (count))))
                                break;
#line 495 "StatisticsModule.cs"
                            {
#line 496 "StatisticsModule.cs"
                                float x_second = (left_values)[second];
#line 497 "StatisticsModule.cs"
                                float y_second = (right_values)[second];
#line 498 "StatisticsModule.cs"
                                if (((x_first) == (x_second)))
#line 499 "StatisticsModule.cs"
                                {
#line 500 "StatisticsModule.cs"
                                    if (((y_first) != (y_second)))
                                    {
#line 501 "StatisticsModule.cs"
#line 501 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_3 = &(left_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_3));
                                    }
                                }
                                else
                                {
#line 503 "StatisticsModule.cs"
                                    if (((y_first) == (y_second)))
#line 504 "StatisticsModule.cs"
                                    {
#line 505 "StatisticsModule.cs"
#line 505 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_4 = &(right_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_4));
                                    }
                                    else
                                    {
#line 507 "StatisticsModule.cs"
                                        if (((((x_first) < (x_second))) == (((y_first) < (y_second)))))
#line 508 "StatisticsModule.cs"
                                        {
#line 509 "StatisticsModule.cs"
#line 509 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_5 = &(concordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                                        }
                                        else
#line 512 "StatisticsModule.cs"
                                        {
#line 513 "StatisticsModule.cs"
#line 513 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_6 = &(discordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_6));
                                        }
                                    }
                                }
                            }
#line 494 "StatisticsModule.cs"
                            int* csharp2cuda_temp_2 = &(second);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                        }
                    }
                }
#line 490 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(first);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 517 "StatisticsModule.cs"
#line 517 "StatisticsModule.cs"
        float* csharp2cuda_temp_7 = value;
#line 517 "StatisticsModule.cs"
        float csharp2cuda_temp_8 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant_small, discordant_small))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), left_ties_small))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), right_ties_small))))));
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 521 "StatisticsModule.cs"
#line 521 "StatisticsModule.cs"
        float csharp2cuda_temp_9 = *(value);
        return isfinite(csharp2cuda_temp_9);
    }
#line 523 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 524 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 525 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 526 "StatisticsModule.cs"
    float* csharp2cuda_temp_10;
#line 526 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 526 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(second_half));
    }
    else
    {
#line 526 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(first_half));
    }
#line 526 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_10;
#line 527 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 529 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 530 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 531 "StatisticsModule.cs"
    int x_run_start = 0;
#line 532 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 533 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 534 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 535 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 536 "StatisticsModule.cs"
#line 536 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = &((y_values)[0]);
    (*(csharp2cuda_temp_11) = y_joint_value);
#line 537 "StatisticsModule.cs"
    {
#line 537 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 538 "StatisticsModule.cs"
            {
#line 539 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 540 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 541 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 542 "StatisticsModule.cs"
#line 542 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_13) = current_y);
#line 543 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 544 "StatisticsModule.cs"
                {
#line 545 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 546 "StatisticsModule.cs"
#line 546 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_14 = &(left_group_pairs);
#line 546 "StatisticsModule.cs"
                    long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 546 "StatisticsModule.cs"
                    long long csharp2cuda_temp_16 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
#line 547 "StatisticsModule.cs"
#line 547 "StatisticsModule.cs"
                    int* csharp2cuda_temp_17 = &(x_run_start);
                    (*(csharp2cuda_temp_17) = index);
#line 548 "StatisticsModule.cs"
#line 548 "StatisticsModule.cs"
                    float* csharp2cuda_temp_18 = &(x_run_value);
                    (*(csharp2cuda_temp_18) = current_x);
#line 549 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 550 "StatisticsModule.cs"
#line 550 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_19 = &(joint_ties);
#line 550 "StatisticsModule.cs"
                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 550 "StatisticsModule.cs"
                    long long csharp2cuda_temp_21 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 551 "StatisticsModule.cs"
#line 551 "StatisticsModule.cs"
                    int* csharp2cuda_temp_22 = &(joint_run_start);
                    (*(csharp2cuda_temp_22) = index);
#line 552 "StatisticsModule.cs"
#line 552 "StatisticsModule.cs"
                    float* csharp2cuda_temp_23 = &(y_joint_value);
                    (*(csharp2cuda_temp_23) = current_y);
                }
                else
                {
#line 554 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 555 "StatisticsModule.cs"
                    {
#line 556 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 557 "StatisticsModule.cs"
#line 557 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_24 = &(joint_ties);
#line 557 "StatisticsModule.cs"
                        long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 557 "StatisticsModule.cs"
                        long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 558 "StatisticsModule.cs"
#line 558 "StatisticsModule.cs"
                        int* csharp2cuda_temp_27 = &(joint_run_start);
                        (*(csharp2cuda_temp_27) = index);
#line 559 "StatisticsModule.cs"
#line 559 "StatisticsModule.cs"
                        float* csharp2cuda_temp_28 = &(y_joint_value);
                        (*(csharp2cuda_temp_28) = current_y);
                    }
                }
            }
#line 537 "StatisticsModule.cs"
            int* csharp2cuda_temp_12 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 562 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 563 "StatisticsModule.cs"
#line 563 "StatisticsModule.cs"
    long long* csharp2cuda_temp_29 = &(left_group_pairs);
#line 563 "StatisticsModule.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 563 "StatisticsModule.cs"
    long long csharp2cuda_temp_31 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, csharp2cuda_temp_31));
#line 564 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 565 "StatisticsModule.cs"
#line 565 "StatisticsModule.cs"
    long long* csharp2cuda_temp_32 = &(joint_ties);
#line 565 "StatisticsModule.cs"
    long long csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 565 "StatisticsModule.cs"
    long long csharp2cuda_temp_34 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_32) = csharp2cuda_i64_add(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 566 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 568 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 569 "StatisticsModule.cs"
    long long* csharp2cuda_temp_35 = &(discordant);
#line 569 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_35);
#line 570 "StatisticsModule.cs"
    long long csharp2cuda_temp_36 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 570 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_36, joint_ties);
#line 571 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 572 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 573 "StatisticsModule.cs"
#line 573 "StatisticsModule.cs"
    float* csharp2cuda_temp_37 = value;
#line 573 "StatisticsModule.cs"
    float csharp2cuda_temp_38 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
#line 577 "StatisticsModule.cs"
#line 577 "StatisticsModule.cs"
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

#line 172 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 174 "StatisticsModule.cs"
{
#line 175 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 176 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 226 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 233 "StatisticsModule.cs"
{
#line 234 "StatisticsModule.cs"
    int order = 0;
#line 235 "StatisticsModule.cs"
#line 235 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 235 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 236 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 236 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 235 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 235 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 237 "StatisticsModule.cs"
        return false;
    }
#line 238 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 238 "StatisticsModule.cs"
    if (central)
    {
#line 238 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 238 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 238 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 239 "StatisticsModule.cs"
    float sum = 0.0f;
#line 240 "StatisticsModule.cs"
    {
#line 240 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 241 "StatisticsModule.cs"
#line 241 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 241 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 241 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 240 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 242 "StatisticsModule.cs"
#line 242 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 242 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 243 "StatisticsModule.cs"
#line 243 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 638 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 643 "StatisticsModule.cs"
{
#line 644 "StatisticsModule.cs"
    int average_count = 0;
#line 645 "StatisticsModule.cs"
    {
#line 645 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 646 "StatisticsModule.cs"
            {
#line 646 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 647 "StatisticsModule.cs"
#line 647 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 647 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 647 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 647 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 647 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 647 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 646 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 645 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 648 "StatisticsModule.cs"
    return average_count;
}

#line 653 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 659 "StatisticsModule.cs"
{
#line 660 "StatisticsModule.cs"
    int slope_count = 0;
#line 661 "StatisticsModule.cs"
    {
#line 661 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 662 "StatisticsModule.cs"
            {
#line 663 "StatisticsModule.cs"
                {
#line 663 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 664 "StatisticsModule.cs"
                        {
#line 665 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 665 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 665 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 667 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 668 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 669 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 670 "StatisticsModule.cs"
                            {
#line 671 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 671 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 671 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 672 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 673 "StatisticsModule.cs"
#line 673 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 673 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 673 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 673 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 674 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 675 "StatisticsModule.cs"
#line 675 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 675 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 675 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 663 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 661 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 679 "StatisticsModule.cs"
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

#line 263 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson_ranks_strided(
    const float* left_ranks,
    const float* right_ranks,
    int count,
    int stride)
#line 269 "StatisticsModule.cs"
{
#line 270 "StatisticsModule.cs"
    float left_mean;
#line 271 "StatisticsModule.cs"
    float right_mean;
#line 272 "StatisticsModule.cs"
    if (((count) <= (4095)))
#line 273 "StatisticsModule.cs"
    {
#line 274 "StatisticsModule.cs"
#line 274 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = &(left_mean);
        (*(csharp2cuda_temp_0) = __fmul_rn(__fadd_rn(((float)(count)), 1.0f), 0.5f));
#line 275 "StatisticsModule.cs"
#line 275 "StatisticsModule.cs"
        float* csharp2cuda_temp_1 = &(right_mean);
        (*(csharp2cuda_temp_1) = left_mean);
    }
    else
#line 278 "StatisticsModule.cs"
    {
#line 279 "StatisticsModule.cs"
#line 279 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &(left_mean);
#line 279 "StatisticsModule.cs"
        float csharp2cuda_temp_3 = mathblocks_compensated_sum_strided(left_ranks, count, stride);
#line 279 "StatisticsModule.cs"
        float csharp2cuda_temp_4 = __fdiv_rn(csharp2cuda_temp_3, ((float)(count)));
        (*(csharp2cuda_temp_2) = csharp2cuda_temp_4);
#line 280 "StatisticsModule.cs"
#line 280 "StatisticsModule.cs"
        float* csharp2cuda_temp_5 = &(right_mean);
#line 280 "StatisticsModule.cs"
        float csharp2cuda_temp_6 = mathblocks_compensated_sum_strided(right_ranks, count, stride);
#line 280 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
        (*(csharp2cuda_temp_5) = csharp2cuda_temp_7);
    }
#line 282 "StatisticsModule.cs"
    float left_variance_sum = 0.0f;
#line 283 "StatisticsModule.cs"
    float right_variance_sum = 0.0f;
#line 284 "StatisticsModule.cs"
    float covariance_sum = 0.0f;
#line 285 "StatisticsModule.cs"
    {
#line 285 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 286 "StatisticsModule.cs"
            {
#line 287 "StatisticsModule.cs"
                float csharp2cuda_temp_9 = (left_ranks)[csharp2cuda_i32_mul(index, stride)];
#line 287 "StatisticsModule.cs"
                float left_diff = __fsub_rn(csharp2cuda_temp_9, left_mean);
#line 288 "StatisticsModule.cs"
                float csharp2cuda_temp_10 = (right_ranks)[csharp2cuda_i32_mul(index, stride)];
#line 288 "StatisticsModule.cs"
                float right_diff = __fsub_rn(csharp2cuda_temp_10, right_mean);
#line 289 "StatisticsModule.cs"
#line 289 "StatisticsModule.cs"
                float* csharp2cuda_temp_11 = &(left_variance_sum);
#line 289 "StatisticsModule.cs"
                float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                (*(csharp2cuda_temp_11) = __fadd_rn(csharp2cuda_temp_12, __fmul_rn(left_diff, left_diff)));
#line 290 "StatisticsModule.cs"
#line 290 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &(right_variance_sum);
#line 290 "StatisticsModule.cs"
                float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                (*(csharp2cuda_temp_13) = __fadd_rn(csharp2cuda_temp_14, __fmul_rn(right_diff, right_diff)));
#line 291 "StatisticsModule.cs"
#line 291 "StatisticsModule.cs"
                float* csharp2cuda_temp_15 = &(covariance_sum);
#line 291 "StatisticsModule.cs"
                float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, __fmul_rn(left_diff, right_diff)));
            }
#line 285 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
        }
    }
#line 293 "StatisticsModule.cs"
#line 294 "StatisticsModule.cs"
    float csharp2cuda_temp_17 = __fdiv_rn(covariance_sum, ((float)(count)));
#line 295 "StatisticsModule.cs"
    float csharp2cuda_temp_18 = __fdiv_rn(left_variance_sum, ((float)(count)));
#line 296 "StatisticsModule.cs"
    float csharp2cuda_temp_19 = __fdiv_rn(right_variance_sum, ((float)(count)));
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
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

#line 181 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index)
#line 186 "StatisticsModule.cs"
{
#line 187 "StatisticsModule.cs"
    float target = (values)[index];
#line 188 "StatisticsModule.cs"
    int lower = 0;
#line 189 "StatisticsModule.cs"
    int equal = 0;
#line 190 "StatisticsModule.cs"
    {
#line 190 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 191 "StatisticsModule.cs"
            {
#line 192 "StatisticsModule.cs"
                float current = (values)[candidate];
#line 193 "StatisticsModule.cs"
#line 193 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(lower);
#line 193 "StatisticsModule.cs"
                int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, ((((current) < (target))) ? 1 : 0)));
#line 194 "StatisticsModule.cs"
#line 194 "StatisticsModule.cs"
                int* csharp2cuda_temp_3 = &(equal);
#line 194 "StatisticsModule.cs"
                int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, ((((current) == (target))) ? 1 : 0)));
            }
#line 190 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 196 "StatisticsModule.cs"
#line 196 "StatisticsModule.cs"
    float csharp2cuda_temp_5 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_5);
}

#line 580 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 586 "StatisticsModule.cs"
{
#line 587 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 588 "StatisticsModule.cs"
        return false;
    }
#line 589 "StatisticsModule.cs"
    float mean = mathblocks_statistics_mean(values, count);
#line 590 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 591 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 592 "StatisticsModule.cs"
    {
#line 592 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 593 "StatisticsModule.cs"
            {
#line 594 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 594 "StatisticsModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 595 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 596 "StatisticsModule.cs"
#line 596 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 596 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 597 "StatisticsModule.cs"
#line 597 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 597 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 597 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 597 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 597 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 597 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 592 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 599 "StatisticsModule.cs"
#line 599 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 599 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 600 "StatisticsModule.cs"
#line 600 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 600 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 601 "StatisticsModule.cs"
#line 601 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 601 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 601 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 602 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 601 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 601 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 604 "StatisticsModule.cs"
#line 604 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 147 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 153 "StatisticsModule.cs"
{
#line 154 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 393 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 400 "StatisticsModule.cs"
{
#line 401 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 402 "StatisticsModule.cs"
    const int run_width = 8;
#line 403 "StatisticsModule.cs"
    {
#line 403 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 404 "StatisticsModule.cs"
            {
#line 405 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 405 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 405 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 405 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 405 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 406 "StatisticsModule.cs"
                {
#line 406 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 407 "StatisticsModule.cs"
                        {
#line 408 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 409 "StatisticsModule.cs"
                            int position = index;
#line 410 "StatisticsModule.cs"
                            while (true)
                            {
#line 410 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 410 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 410 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 410 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 410 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 411 "StatisticsModule.cs"
                                {
#line 412 "StatisticsModule.cs"
#line 412 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 412 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 413 "StatisticsModule.cs"
#line 413 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 415 "StatisticsModule.cs"
#line 415 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 416 "StatisticsModule.cs"
#line 416 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 416 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 406 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 403 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 403 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 419 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 420 "StatisticsModule.cs"
    {
#line 421 "StatisticsModule.cs"
#line 421 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 422 "StatisticsModule.cs"
        return values;
    }
#line 424 "StatisticsModule.cs"
    float* source = values;
#line 425 "StatisticsModule.cs"
    float* target = buffer;
#line 426 "StatisticsModule.cs"
    {
#line 426 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 427 "StatisticsModule.cs"
            {
#line 428 "StatisticsModule.cs"
                int start = 0;
#line 429 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 430 "StatisticsModule.cs"
                    {
#line 431 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 432 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 432 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 432 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 432 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 432 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 433 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 433 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 433 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 433 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 433 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 434 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 434 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 434 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 434 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 434 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 435 "StatisticsModule.cs"
                        int left = start;
#line 436 "StatisticsModule.cs"
                        int right = middle;
#line 437 "StatisticsModule.cs"
                        int position = start;
#line 438 "StatisticsModule.cs"
                        while (true)
                        {
#line 438 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 438 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 438 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 438 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 439 "StatisticsModule.cs"
                            {
#line 440 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 441 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 442 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 443 "StatisticsModule.cs"
                                {
#line 444 "StatisticsModule.cs"
#line 444 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 444 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 445 "StatisticsModule.cs"
#line 445 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 445 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 445 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 446 "StatisticsModule.cs"
#line 446 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 449 "StatisticsModule.cs"
                                {
#line 450 "StatisticsModule.cs"
#line 450 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 450 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 450 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 451 "StatisticsModule.cs"
#line 451 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 454 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 455 "StatisticsModule.cs"
#line 455 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 455 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 455 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 455 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 455 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 455 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 456 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 457 "StatisticsModule.cs"
#line 457 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 457 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 457 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 457 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 457 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 457 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 458 "StatisticsModule.cs"
#line 458 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 460 "StatisticsModule.cs"
                float* sorted = target;
#line 461 "StatisticsModule.cs"
#line 461 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 462 "StatisticsModule.cs"
#line 462 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 463 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 464 "StatisticsModule.cs"
                    break;
                }
            }
#line 426 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 426 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 466 "StatisticsModule.cs"
#line 466 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 467 "StatisticsModule.cs"
    return source;
}

#line 157 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 162 "StatisticsModule.cs"
{
#line 163 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 164 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 165 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 166 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 167 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 168 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 169 "StatisticsModule.cs"
#line 169 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 169 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 321 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_spearman_window_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 329 "StatisticsModule.cs"
{
#line 330 "StatisticsModule.cs"
#line 330 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 330 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 330 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((((void*)(scratch))) == (((void*)(nullptr))));
    }
    else
    {
#line 330 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 331 "StatisticsModule.cs"
        return false;
    }
#line 332 "StatisticsModule.cs"
    float* left_ranks = scratch;
#line 333 "StatisticsModule.cs"
    float* work_first = csharp2cuda_pointer_add(left_ranks, csharp2cuda_i32_mul(count, stride));
#line 334 "StatisticsModule.cs"
    if (((count) <= (16)))
#line 335 "StatisticsModule.cs"
    {
#line 336 "StatisticsModule.cs"
        {
#line 336 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 337 "StatisticsModule.cs"
                {
#line 338 "StatisticsModule.cs"
                    float target_left = (left_values)[index];
#line 339 "StatisticsModule.cs"
                    float target_right = (right_values)[index];
#line 340 "StatisticsModule.cs"
                    int lower_left = 0;
#line 341 "StatisticsModule.cs"
                    int equal_left = 0;
#line 342 "StatisticsModule.cs"
                    int lower_right = 0;
#line 343 "StatisticsModule.cs"
                    int equal_right = 0;
#line 344 "StatisticsModule.cs"
                    {
#line 344 "StatisticsModule.cs"
                        int other = 0;
                        while (true)
                        {
                            if (!(((other) < (count))))
                                break;
#line 345 "StatisticsModule.cs"
                            {
#line 346 "StatisticsModule.cs"
                                float cur_left = (left_values)[other];
#line 347 "StatisticsModule.cs"
                                float cur_right = (right_values)[other];
#line 348 "StatisticsModule.cs"
#line 348 "StatisticsModule.cs"
                                int* csharp2cuda_temp_3 = &(lower_left);
#line 348 "StatisticsModule.cs"
                                int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                                (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, ((((cur_left) < (target_left))) ? 1 : 0)));
#line 349 "StatisticsModule.cs"
#line 349 "StatisticsModule.cs"
                                int* csharp2cuda_temp_5 = &(equal_left);
#line 349 "StatisticsModule.cs"
                                int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                                (*(csharp2cuda_temp_5) = csharp2cuda_i32_add(csharp2cuda_temp_6, ((((cur_left) == (target_left))) ? 1 : 0)));
#line 350 "StatisticsModule.cs"
#line 350 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(lower_right);
#line 350 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                                (*(csharp2cuda_temp_7) = csharp2cuda_i32_add(csharp2cuda_temp_8, ((((cur_right) < (target_right))) ? 1 : 0)));
#line 351 "StatisticsModule.cs"
#line 351 "StatisticsModule.cs"
                                int* csharp2cuda_temp_9 = &(equal_right);
#line 351 "StatisticsModule.cs"
                                int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                                (*(csharp2cuda_temp_9) = csharp2cuda_i32_add(csharp2cuda_temp_10, ((((cur_right) == (target_right))) ? 1 : 0)));
                            }
#line 344 "StatisticsModule.cs"
                            int* csharp2cuda_temp_2 = &(other);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                        }
                    }
#line 353 "StatisticsModule.cs"
#line 353 "StatisticsModule.cs"
                    float* csharp2cuda_temp_11 = &((left_ranks)[csharp2cuda_i32_mul(index, stride)]);
#line 353 "StatisticsModule.cs"
                    float csharp2cuda_temp_12 = __fdiv_rn(__fadd_rn(((float)(equal_left)), 1.0f), 2.0f);
                    (*(csharp2cuda_temp_11) = __fadd_rn(((float)(lower_left)), csharp2cuda_temp_12));
#line 354 "StatisticsModule.cs"
#line 354 "StatisticsModule.cs"
                    float* csharp2cuda_temp_13 = &((work_first)[csharp2cuda_i32_mul(index, stride)]);
#line 354 "StatisticsModule.cs"
                    float csharp2cuda_temp_14 = __fdiv_rn(__fadd_rn(((float)(equal_right)), 1.0f), 2.0f);
                    (*(csharp2cuda_temp_13) = __fadd_rn(((float)(lower_right)), csharp2cuda_temp_14));
                }
#line 336 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 356 "StatisticsModule.cs"
#line 356 "StatisticsModule.cs"
        float* csharp2cuda_temp_15 = value;
#line 356 "StatisticsModule.cs"
        float csharp2cuda_temp_16 = mathblocks_statistics_pearson_ranks_strided(left_ranks, work_first, count, stride);
        (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 357 "StatisticsModule.cs"
#line 357 "StatisticsModule.cs"
        float csharp2cuda_temp_17 = *(value);
        return isfinite(csharp2cuda_temp_17);
    }
#line 360 "StatisticsModule.cs"
    float* work_second = csharp2cuda_pointer_add(work_first, csharp2cuda_i32_mul(count, stride));
#line 361 "StatisticsModule.cs"
    int* ordered_left = mathblocks_stable_index_sort(left_values, count, ((int*)(work_first)), ((int*)(work_second)), stride, false);
#line 362 "StatisticsModule.cs"
    mathblocks_statistics_assign_ranks_strided(left_values, ordered_left, count, stride, left_ranks);
#line 364 "StatisticsModule.cs"
    int* ordered_right = mathblocks_stable_index_sort(right_values, count, ((int*)(work_first)), ((int*)(work_second)), stride, false);
#line 365 "StatisticsModule.cs"
    float* csharp2cuda_temp_18;
#line 365 "StatisticsModule.cs"
    if (((((void*)(ordered_right))) == (((void*)(((int*)(work_first)))))))
    {
#line 365 "StatisticsModule.cs"
        csharp2cuda_temp_18 = work_second;
    }
    else
    {
#line 365 "StatisticsModule.cs"
        csharp2cuda_temp_18 = work_first;
    }
#line 365 "StatisticsModule.cs"
    float* right_ranks = csharp2cuda_temp_18;
#line 366 "StatisticsModule.cs"
    mathblocks_statistics_assign_ranks_strided(right_values, ordered_right, count, stride, right_ranks);
#line 368 "StatisticsModule.cs"
#line 368 "StatisticsModule.cs"
    float* csharp2cuda_temp_19 = value;
#line 368 "StatisticsModule.cs"
    float csharp2cuda_temp_20 = mathblocks_statistics_pearson_ranks_strided(left_ranks, right_ranks, count, stride);
    (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
#line 369 "StatisticsModule.cs"
#line 369 "StatisticsModule.cs"
    float csharp2cuda_temp_21 = *(value);
    return isfinite(csharp2cuda_temp_21);
}

#line 607 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    bool variance,
    float* value)
#line 614 "StatisticsModule.cs"
{
#line 615 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 616 "StatisticsModule.cs"
        return false;
    }
#line 617 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, count);
#line 618 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 619 "StatisticsModule.cs"
    if ((!(variance)))
#line 620 "StatisticsModule.cs"
    {
#line 621 "StatisticsModule.cs"
#line 621 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 624 "StatisticsModule.cs"
    {
#line 625 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 626 "StatisticsModule.cs"
        {
#line 626 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 627 "StatisticsModule.cs"
                {
#line 628 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 628 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 629 "StatisticsModule.cs"
#line 629 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 629 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 629 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 626 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 631 "StatisticsModule.cs"
#line 631 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 631 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 633 "StatisticsModule.cs"
#line 633 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}