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

#line 398 "StatisticsModule.cs"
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
__device__ bool mathblocks_statistics_kendall_finish(
    long long concordant,
    long long discordant,
    long long left_ties,
    long long right_ties,
    double* value);

#line 262 "StatisticsModule.cs"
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

#line 354 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const double* values,
    int count,
    double* averages);

#line 369 "StatisticsModule.cs"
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

#line 296 "StatisticsModule.cs"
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

#line 323 "StatisticsModule.cs"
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

#line 398 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 404 "StatisticsModule.cs"
{
#line 405 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 406 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 406 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 406 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 406 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 406 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 407 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 407 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 407 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 407 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 407 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 408 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 409 "StatisticsModule.cs"
    {
#line 410 "StatisticsModule.cs"
#line 410 "StatisticsModule.cs"
        double* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0);
#line 411 "StatisticsModule.cs"
#line 411 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 412 "StatisticsModule.cs"
#line 412 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 413 "StatisticsModule.cs"
#line 413 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->columns);
        (*(csharp2cuda_temp_5) = 0);
#line 414 "StatisticsModule.cs"
#line 414 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 415 "StatisticsModule.cs"
#line 415 "StatisticsModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 415 "StatisticsModule.cs"
        bool csharp2cuda_temp_8;
#line 415 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 415 "StatisticsModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 415 "StatisticsModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 416 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 417 "StatisticsModule.cs"
#line 417 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 417 "StatisticsModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 417 "StatisticsModule.cs"
            bool csharp2cuda_temp_11;
#line 417 "StatisticsModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 417 "StatisticsModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 417 "StatisticsModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
    }
#line 419 "StatisticsModule.cs"
    __syncthreads();
#line 420 "StatisticsModule.cs"
#line 420 "StatisticsModule.cs"
    bool csharp2cuda_temp_12 = (output)->valid;
    if ((!(csharp2cuda_temp_12)))
    {
#line 421 "StatisticsModule.cs"
        return;
    }
#line 423 "StatisticsModule.cs"
    double* csharp2cuda_temp_13;
#line 423 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 423 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((double*)(nullptr));
    }
    else
    {
#line 423 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 423 "StatisticsModule.cs"
        csharp2cuda_temp_13 = ((double*)(csharp2cuda_temp_14));
    }
#line 423 "StatisticsModule.cs"
    const double* a = csharp2cuda_temp_13;
#line 424 "StatisticsModule.cs"
    double* csharp2cuda_temp_15;
#line 424 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 424 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((double*)(nullptr));
    }
    else
    {
#line 424 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 424 "StatisticsModule.cs"
        csharp2cuda_temp_15 = ((double*)(csharp2cuda_temp_16));
    }
#line 424 "StatisticsModule.cs"
    const double* b = csharp2cuda_temp_15;
#line 425 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->data_pointer;
#line 425 "StatisticsModule.cs"
    double* result = ((double*)(csharp2cuda_temp_17));
#line 426 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_18 = (output)->scratch_pointer;
#line 426 "StatisticsModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_18));
#line 430 "StatisticsModule.cs"
#line 430 "StatisticsModule.cs"
    bool csharp2cuda_temp_19;
#line 430 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 430 "StatisticsModule.cs"
        int csharp2cuda_temp_20 = (first)->count;
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_19 = ((csharp2cuda_temp_20) > (0));
    }
    else
    {
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_19 = false;
    }
#line 430 "StatisticsModule.cs"
    bool csharp2cuda_temp_21;
#line 430 "StatisticsModule.cs"
    if (csharp2cuda_temp_19)
    {
#line 430 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (first)->count;
#line 430 "StatisticsModule.cs"
        int csharp2cuda_temp_23 = (second)->count;
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_21 = ((csharp2cuda_temp_22) == (csharp2cuda_temp_23));
    }
    else
    {
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_21 = false;
    }
#line 430 "StatisticsModule.cs"
    bool csharp2cuda_temp_24;
#line 430 "StatisticsModule.cs"
    if (csharp2cuda_temp_21)
    {
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_24 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 430 "StatisticsModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
#line 431 "StatisticsModule.cs"
    {
#line 432 "StatisticsModule.cs"
        {
#line 432 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 432 "StatisticsModule.cs"
                int csharp2cuda_temp_27 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_27))))
                    break;
#line 433 "StatisticsModule.cs"
                {
#line 434 "StatisticsModule.cs"
#line 434 "StatisticsModule.cs"
                    double* csharp2cuda_temp_28 = &((scratch)[index]);
#line 434 "StatisticsModule.cs"
                    int csharp2cuda_temp_29 = (first)->count;
#line 434 "StatisticsModule.cs"
                    double csharp2cuda_temp_30 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_29, index);
                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_30);
#line 435 "StatisticsModule.cs"
#line 435 "StatisticsModule.cs"
                    int csharp2cuda_temp_31 = (first)->count;
#line 435 "StatisticsModule.cs"
                    double* csharp2cuda_temp_32 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_31, index)]);
#line 435 "StatisticsModule.cs"
                    int csharp2cuda_temp_33 = (first)->count;
#line 435 "StatisticsModule.cs"
                    double csharp2cuda_temp_34 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_33, index);
                    (*(csharp2cuda_temp_32) = csharp2cuda_temp_34);
                }
#line 432 "StatisticsModule.cs"
                int* csharp2cuda_temp_25 = &(index);
#line 432 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = *(csharp2cuda_temp_25);
                (*(csharp2cuda_temp_25) = csharp2cuda_i32_add(csharp2cuda_temp_26, blockDim.x));
            }
        }
#line 437 "StatisticsModule.cs"
        __syncthreads();
    }
#line 445 "StatisticsModule.cs"
    bool csharp2cuda_temp_35;
#line 445 "StatisticsModule.cs"
    if (((opcode) == (6)))
    {
#line 445 "StatisticsModule.cs"
        int csharp2cuda_temp_36 = (first)->count;
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_35 = ((csharp2cuda_temp_36) > (1));
    }
    else
    {
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_35 = false;
    }
#line 445 "StatisticsModule.cs"
    bool csharp2cuda_temp_37;
#line 445 "StatisticsModule.cs"
    if (csharp2cuda_temp_35)
    {
#line 445 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (first)->count;
#line 445 "StatisticsModule.cs"
        int csharp2cuda_temp_39 = (second)->count;
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_37 = ((csharp2cuda_temp_38) == (csharp2cuda_temp_39));
    }
    else
    {
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_37 = false;
    }
#line 445 "StatisticsModule.cs"
    bool csharp2cuda_temp_40;
#line 445 "StatisticsModule.cs"
    if (csharp2cuda_temp_37)
    {
#line 445 "StatisticsModule.cs"
        int csharp2cuda_temp_41 = (first)->count;
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_40 = ((csharp2cuda_temp_41) <= (65536));
    }
    else
    {
#line 445 "StatisticsModule.cs"
        csharp2cuda_temp_40 = false;
    }
#line 445 "StatisticsModule.cs"
    bool kendall_parallel = csharp2cuda_temp_40;
#line 446 "StatisticsModule.cs"
    if (kendall_parallel)
#line 447 "StatisticsModule.cs"
    {
#line 448 "StatisticsModule.cs"
        int kendall_count = (first)->count;
#line 449 "StatisticsModule.cs"
        int concordant_pairs = 0;
#line 450 "StatisticsModule.cs"
        int discordant_pairs = 0;
#line 451 "StatisticsModule.cs"
        int left_tied_pairs = 0;
#line 452 "StatisticsModule.cs"
        int right_tied_pairs = 0;
#line 453 "StatisticsModule.cs"
        {
#line 453 "StatisticsModule.cs"
            int left = thread;
            while (true)
            {
                if (!(((left) < (kendall_count))))
                    break;
#line 454 "StatisticsModule.cs"
                {
#line 455 "StatisticsModule.cs"
                    {
#line 455 "StatisticsModule.cs"
                        int right = csharp2cuda_i32_add(left, 1);
                        while (true)
                        {
                            if (!(((right) < (kendall_count))))
                                break;
#line 456 "StatisticsModule.cs"
                            {
#line 457 "StatisticsModule.cs"
                                double csharp2cuda_temp_45 = (a)[left];
#line 457 "StatisticsModule.cs"
                                double csharp2cuda_temp_46 = (a)[right];
#line 457 "StatisticsModule.cs"
                                double left_difference = __dsub_rn(csharp2cuda_temp_45, csharp2cuda_temp_46);
#line 458 "StatisticsModule.cs"
                                double csharp2cuda_temp_47 = (b)[left];
#line 458 "StatisticsModule.cs"
                                double csharp2cuda_temp_48 = (b)[right];
#line 458 "StatisticsModule.cs"
                                double right_difference = __dsub_rn(csharp2cuda_temp_47, csharp2cuda_temp_48);
#line 459 "StatisticsModule.cs"
                                int csharp2cuda_temp_49;
#line 459 "StatisticsModule.cs"
                                if (((left_difference) > (0.0)))
                                {
#line 459 "StatisticsModule.cs"
                                    csharp2cuda_temp_49 = 1;
                                }
                                else
                                {
#line 459 "StatisticsModule.cs"
                                    int csharp2cuda_temp_50;
#line 459 "StatisticsModule.cs"
                                    if (((left_difference) < (0.0)))
                                    {
#line 459 "StatisticsModule.cs"
                                        csharp2cuda_temp_50 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 459 "StatisticsModule.cs"
                                        csharp2cuda_temp_50 = 0;
                                    }
#line 459 "StatisticsModule.cs"
                                    csharp2cuda_temp_49 = csharp2cuda_temp_50;
                                }
#line 459 "StatisticsModule.cs"
                                int left_sign = csharp2cuda_temp_49;
#line 460 "StatisticsModule.cs"
                                int csharp2cuda_temp_51;
#line 460 "StatisticsModule.cs"
                                if (((right_difference) > (0.0)))
                                {
#line 460 "StatisticsModule.cs"
                                    csharp2cuda_temp_51 = 1;
                                }
                                else
                                {
#line 460 "StatisticsModule.cs"
                                    int csharp2cuda_temp_52;
#line 460 "StatisticsModule.cs"
                                    if (((right_difference) < (0.0)))
                                    {
#line 460 "StatisticsModule.cs"
                                        csharp2cuda_temp_52 = csharp2cuda_i32_neg(1);
                                    }
                                    else
                                    {
#line 460 "StatisticsModule.cs"
                                        csharp2cuda_temp_52 = 0;
                                    }
#line 460 "StatisticsModule.cs"
                                    csharp2cuda_temp_51 = csharp2cuda_temp_52;
                                }
#line 460 "StatisticsModule.cs"
                                int right_sign = csharp2cuda_temp_51;
#line 461 "StatisticsModule.cs"
#line 461 "StatisticsModule.cs"
                                bool csharp2cuda_temp_53;
#line 461 "StatisticsModule.cs"
                                if (((left_sign) == (0)))
                                {
#line 461 "StatisticsModule.cs"
                                    csharp2cuda_temp_53 = ((right_sign) == (0));
                                }
                                else
                                {
#line 461 "StatisticsModule.cs"
                                    csharp2cuda_temp_53 = false;
                                }
                                if (csharp2cuda_temp_53)
                                {
#line 462 "StatisticsModule.cs"
                                    goto csharp2cuda_for_continue_1;
                                }
#line 463 "StatisticsModule.cs"
                                if (((left_sign) == (0)))
                                {
#line 464 "StatisticsModule.cs"
#line 464 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_54 = &(left_tied_pairs);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
                                }
                                else
                                {
#line 465 "StatisticsModule.cs"
                                    if (((right_sign) == (0)))
                                    {
#line 466 "StatisticsModule.cs"
#line 466 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_55 = &(right_tied_pairs);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                                    }
                                    else
                                    {
#line 467 "StatisticsModule.cs"
                                        if (((left_sign) == (right_sign)))
                                        {
#line 468 "StatisticsModule.cs"
#line 468 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_56 = &(concordant_pairs);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_56));
                                        }
                                        else
                                        {
#line 470 "StatisticsModule.cs"
#line 470 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_57 = &(discordant_pairs);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_57));
                                        }
                                    }
                                }
                            }
                            csharp2cuda_for_continue_1:
#line 455 "StatisticsModule.cs"
                            int* csharp2cuda_temp_44 = &(right);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_44));
                        }
                    }
                }
#line 453 "StatisticsModule.cs"
                int* csharp2cuda_temp_42 = &(left);
#line 453 "StatisticsModule.cs"
                int csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
                (*(csharp2cuda_temp_42) = csharp2cuda_i32_add(csharp2cuda_temp_43, blockDim.x));
            }
        }
#line 473 "StatisticsModule.cs"
        if (((concordant_pairs) != (0)))
        {
#line 474 "StatisticsModule.cs"
            atomicAdd(&((output)->boolean_value), concordant_pairs);
        }
#line 475 "StatisticsModule.cs"
        if (((discordant_pairs) != (0)))
        {
#line 476 "StatisticsModule.cs"
            atomicAdd(&((output)->rows), discordant_pairs);
        }
#line 477 "StatisticsModule.cs"
        if (((left_tied_pairs) != (0)))
        {
#line 478 "StatisticsModule.cs"
            atomicAdd(&((output)->columns), left_tied_pairs);
        }
#line 479 "StatisticsModule.cs"
        if (((right_tied_pairs) != (0)))
        {
#line 480 "StatisticsModule.cs"
            atomicAdd(&((output)->count), right_tied_pairs);
        }
#line 481 "StatisticsModule.cs"
        __syncthreads();
    }
#line 489 "StatisticsModule.cs"
    bool csharp2cuda_temp_58;
#line 489 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 489 "StatisticsModule.cs"
        int csharp2cuda_temp_59 = (first)->count;
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_58 = ((csharp2cuda_temp_59) > (0));
    }
    else
    {
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_58 = false;
    }
#line 489 "StatisticsModule.cs"
    bool csharp2cuda_temp_60;
#line 489 "StatisticsModule.cs"
    if (csharp2cuda_temp_58)
    {
#line 489 "StatisticsModule.cs"
        int csharp2cuda_temp_61 = (first)->count;
#line 489 "StatisticsModule.cs"
        int csharp2cuda_temp_62 = (second)->count;
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_60 = ((csharp2cuda_temp_61) == (csharp2cuda_temp_62));
    }
    else
    {
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_60 = false;
    }
#line 489 "StatisticsModule.cs"
    bool csharp2cuda_temp_63;
#line 489 "StatisticsModule.cs"
    if (csharp2cuda_temp_60)
    {
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_63 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 489 "StatisticsModule.cs"
        csharp2cuda_temp_63 = false;
    }
#line 489 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_63;
#line 490 "StatisticsModule.cs"
    if (distance_parallel)
#line 491 "StatisticsModule.cs"
    {
#line 492 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 493 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 494 "StatisticsModule.cs"
        double* left_distances = scratch;
#line 495 "StatisticsModule.cs"
        double* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 496 "StatisticsModule.cs"
        double* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 497 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 498 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 499 "StatisticsModule.cs"
        {
#line 499 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 500 "StatisticsModule.cs"
                {
#line 501 "StatisticsModule.cs"
#line 501 "StatisticsModule.cs"
                    double* csharp2cuda_temp_66 = &((row_means)[row]);
                    (*(csharp2cuda_temp_66) = 0.0);
#line 502 "StatisticsModule.cs"
                    {
#line 502 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 503 "StatisticsModule.cs"
                            {
#line 504 "StatisticsModule.cs"
                                double csharp2cuda_temp_68 = (a)[row];
#line 504 "StatisticsModule.cs"
                                double csharp2cuda_temp_69 = (a)[column];
#line 504 "StatisticsModule.cs"
                                double distance = fabs(__dsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69));
#line 505 "StatisticsModule.cs"
#line 505 "StatisticsModule.cs"
                                double* csharp2cuda_temp_70 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_70) = distance);
#line 506 "StatisticsModule.cs"
#line 506 "StatisticsModule.cs"
                                double* csharp2cuda_temp_71 = &((row_means)[row]);
#line 506 "StatisticsModule.cs"
                                double csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
                                (*(csharp2cuda_temp_71) = __dadd_rn(csharp2cuda_temp_72, distance));
#line 507 "StatisticsModule.cs"
#line 507 "StatisticsModule.cs"
                                double* csharp2cuda_temp_73 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 507 "StatisticsModule.cs"
                                double csharp2cuda_temp_74 = (b)[row];
#line 507 "StatisticsModule.cs"
                                double csharp2cuda_temp_75 = (b)[column];
                                (*(csharp2cuda_temp_73) = fabs(__dsub_rn(csharp2cuda_temp_74, csharp2cuda_temp_75)));
                            }
#line 502 "StatisticsModule.cs"
                            int* csharp2cuda_temp_67 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_67));
                        }
                    }
#line 509 "StatisticsModule.cs"
#line 509 "StatisticsModule.cs"
                    double* csharp2cuda_temp_76 = &((row_means)[row]);
#line 509 "StatisticsModule.cs"
                    double csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
                    (*(csharp2cuda_temp_76) = __ddiv_rn(csharp2cuda_temp_77, ((double)(distance_count))));
                }
#line 499 "StatisticsModule.cs"
                int* csharp2cuda_temp_64 = &(row);
#line 499 "StatisticsModule.cs"
                int csharp2cuda_temp_65 = *(csharp2cuda_temp_64);
                (*(csharp2cuda_temp_64) = csharp2cuda_i32_add(csharp2cuda_temp_65, blockDim.x));
            }
        }
#line 511 "StatisticsModule.cs"
        __syncthreads();
#line 512 "StatisticsModule.cs"
        double left_total = 0.0;
#line 513 "StatisticsModule.cs"
        double right_total = 0.0;
#line 514 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 515 "StatisticsModule.cs"
        {
#line 516 "StatisticsModule.cs"
            {
#line 516 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 517 "StatisticsModule.cs"
#line 517 "StatisticsModule.cs"
                    double* csharp2cuda_temp_79 = &(left_total);
#line 517 "StatisticsModule.cs"
                    double csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 517 "StatisticsModule.cs"
                    double csharp2cuda_temp_81 = (left_distances)[index];
                    (*(csharp2cuda_temp_79) = __dadd_rn(csharp2cuda_temp_80, csharp2cuda_temp_81));
#line 516 "StatisticsModule.cs"
                    int* csharp2cuda_temp_78 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                }
            }
#line 518 "StatisticsModule.cs"
#line 518 "StatisticsModule.cs"
            double* csharp2cuda_temp_82 = &(left_total);
#line 518 "StatisticsModule.cs"
            double csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
            (*(csharp2cuda_temp_82) = __ddiv_rn(csharp2cuda_temp_83, ((double)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 519 "StatisticsModule.cs"
#line 519 "StatisticsModule.cs"
            double* csharp2cuda_temp_84 = &((output)->scalar_value);
            (*(csharp2cuda_temp_84) = left_total);
        }
#line 521 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 522 "StatisticsModule.cs"
        {
#line 523 "StatisticsModule.cs"
            {
#line 523 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 524 "StatisticsModule.cs"
#line 524 "StatisticsModule.cs"
                    double* csharp2cuda_temp_86 = &(right_total);
#line 524 "StatisticsModule.cs"
                    double csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 524 "StatisticsModule.cs"
                    double csharp2cuda_temp_88 = (right_distances)[index];
                    (*(csharp2cuda_temp_86) = __dadd_rn(csharp2cuda_temp_87, csharp2cuda_temp_88));
#line 523 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                }
            }
#line 525 "StatisticsModule.cs"
#line 525 "StatisticsModule.cs"
            double* csharp2cuda_temp_89 = &(right_total);
#line 525 "StatisticsModule.cs"
            double csharp2cuda_temp_90 = *(csharp2cuda_temp_89);
            (*(csharp2cuda_temp_89) = __ddiv_rn(csharp2cuda_temp_90, ((double)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 527 "StatisticsModule.cs"
        __syncthreads();
#line 528 "StatisticsModule.cs"
        double left_mean = (output)->scalar_value;
#line 529 "StatisticsModule.cs"
        {
#line 529 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 530 "StatisticsModule.cs"
                {
#line 530 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 531 "StatisticsModule.cs"
#line 531 "StatisticsModule.cs"
                        double* csharp2cuda_temp_94 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 531 "StatisticsModule.cs"
                        double csharp2cuda_temp_95 = *(csharp2cuda_temp_94);
#line 532 "StatisticsModule.cs"
                        double csharp2cuda_temp_96 = (row_means)[row];
#line 532 "StatisticsModule.cs"
                        double csharp2cuda_temp_97 = (row_means)[column];
                        (*(csharp2cuda_temp_94) = __dsub_rn(csharp2cuda_temp_95, __dsub_rn(__dadd_rn(csharp2cuda_temp_96, csharp2cuda_temp_97), left_mean)));
#line 530 "StatisticsModule.cs"
                        int* csharp2cuda_temp_93 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_93));
                    }
                }
#line 529 "StatisticsModule.cs"
                int* csharp2cuda_temp_91 = &(row);
#line 529 "StatisticsModule.cs"
                int csharp2cuda_temp_92 = *(csharp2cuda_temp_91);
                (*(csharp2cuda_temp_91) = csharp2cuda_i32_add(csharp2cuda_temp_92, blockDim.x));
            }
        }
#line 533 "StatisticsModule.cs"
        __syncthreads();
#line 534 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 535 "StatisticsModule.cs"
#line 535 "StatisticsModule.cs"
            double* csharp2cuda_temp_98 = &((output)->scalar_value);
            (*(csharp2cuda_temp_98) = right_total);
        }
#line 536 "StatisticsModule.cs"
        {
#line 536 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 537 "StatisticsModule.cs"
                {
#line 538 "StatisticsModule.cs"
#line 538 "StatisticsModule.cs"
                    double* csharp2cuda_temp_101 = &((row_means)[row]);
                    (*(csharp2cuda_temp_101) = 0.0);
#line 539 "StatisticsModule.cs"
                    {
#line 539 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 540 "StatisticsModule.cs"
#line 540 "StatisticsModule.cs"
                            double* csharp2cuda_temp_103 = &((row_means)[row]);
#line 540 "StatisticsModule.cs"
                            double csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
#line 540 "StatisticsModule.cs"
                            double csharp2cuda_temp_105 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_103) = __dadd_rn(csharp2cuda_temp_104, csharp2cuda_temp_105));
#line 539 "StatisticsModule.cs"
                            int* csharp2cuda_temp_102 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
                        }
                    }
#line 541 "StatisticsModule.cs"
#line 541 "StatisticsModule.cs"
                    double* csharp2cuda_temp_106 = &((row_means)[row]);
#line 541 "StatisticsModule.cs"
                    double csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
                    (*(csharp2cuda_temp_106) = __ddiv_rn(csharp2cuda_temp_107, ((double)(distance_count))));
                }
#line 536 "StatisticsModule.cs"
                int* csharp2cuda_temp_99 = &(row);
#line 536 "StatisticsModule.cs"
                int csharp2cuda_temp_100 = *(csharp2cuda_temp_99);
                (*(csharp2cuda_temp_99) = csharp2cuda_i32_add(csharp2cuda_temp_100, blockDim.x));
            }
        }
#line 543 "StatisticsModule.cs"
        __syncthreads();
#line 544 "StatisticsModule.cs"
        double right_mean = (output)->scalar_value;
#line 545 "StatisticsModule.cs"
        {
#line 545 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 546 "StatisticsModule.cs"
                {
#line 546 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 547 "StatisticsModule.cs"
#line 547 "StatisticsModule.cs"
                        double* csharp2cuda_temp_111 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 547 "StatisticsModule.cs"
                        double csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 548 "StatisticsModule.cs"
                        double csharp2cuda_temp_113 = (row_means)[row];
#line 548 "StatisticsModule.cs"
                        double csharp2cuda_temp_114 = (row_means)[column];
                        (*(csharp2cuda_temp_111) = __dsub_rn(csharp2cuda_temp_112, __dsub_rn(__dadd_rn(csharp2cuda_temp_113, csharp2cuda_temp_114), right_mean)));
#line 546 "StatisticsModule.cs"
                        int* csharp2cuda_temp_110 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_110));
                    }
                }
#line 545 "StatisticsModule.cs"
                int* csharp2cuda_temp_108 = &(row);
#line 545 "StatisticsModule.cs"
                int csharp2cuda_temp_109 = *(csharp2cuda_temp_108);
                (*(csharp2cuda_temp_108) = csharp2cuda_i32_add(csharp2cuda_temp_109, blockDim.x));
            }
        }
#line 549 "StatisticsModule.cs"
        __syncthreads();
#line 550 "StatisticsModule.cs"
        double covariance_moment = 0.0;
#line 551 "StatisticsModule.cs"
        double left_moment = 0.0;
#line 552 "StatisticsModule.cs"
        double right_moment = 0.0;
#line 553 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 554 "StatisticsModule.cs"
            {
#line 554 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 555 "StatisticsModule.cs"
#line 555 "StatisticsModule.cs"
                    double* csharp2cuda_temp_116 = &(covariance_moment);
#line 555 "StatisticsModule.cs"
                    double csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
#line 555 "StatisticsModule.cs"
                    double csharp2cuda_temp_118 = (left_distances)[index];
#line 555 "StatisticsModule.cs"
                    double csharp2cuda_temp_119 = (right_distances)[index];
                    (*(csharp2cuda_temp_116) = __dadd_rn(csharp2cuda_temp_117, __dmul_rn(csharp2cuda_temp_118, csharp2cuda_temp_119)));
#line 554 "StatisticsModule.cs"
                    int* csharp2cuda_temp_115 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
                }
            }
        }
#line 556 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 557 "StatisticsModule.cs"
            {
#line 557 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 558 "StatisticsModule.cs"
#line 558 "StatisticsModule.cs"
                    double* csharp2cuda_temp_121 = &(left_moment);
#line 558 "StatisticsModule.cs"
                    double csharp2cuda_temp_122 = *(csharp2cuda_temp_121);
#line 558 "StatisticsModule.cs"
                    double csharp2cuda_temp_123 = (left_distances)[index];
#line 558 "StatisticsModule.cs"
                    double csharp2cuda_temp_124 = (left_distances)[index];
                    (*(csharp2cuda_temp_121) = __dadd_rn(csharp2cuda_temp_122, __dmul_rn(csharp2cuda_temp_123, csharp2cuda_temp_124)));
#line 557 "StatisticsModule.cs"
                    int* csharp2cuda_temp_120 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_120));
                }
            }
        }
#line 559 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 560 "StatisticsModule.cs"
            {
#line 560 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 561 "StatisticsModule.cs"
#line 561 "StatisticsModule.cs"
                    double* csharp2cuda_temp_126 = &(right_moment);
#line 561 "StatisticsModule.cs"
                    double csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 561 "StatisticsModule.cs"
                    double csharp2cuda_temp_128 = (right_distances)[index];
#line 561 "StatisticsModule.cs"
                    double csharp2cuda_temp_129 = (right_distances)[index];
                    (*(csharp2cuda_temp_126) = __dadd_rn(csharp2cuda_temp_127, __dmul_rn(csharp2cuda_temp_128, csharp2cuda_temp_129)));
#line 560 "StatisticsModule.cs"
                    int* csharp2cuda_temp_125 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_125));
                }
            }
        }
#line 562 "StatisticsModule.cs"
        __syncthreads();
#line 563 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 564 "StatisticsModule.cs"
#line 564 "StatisticsModule.cs"
            double* csharp2cuda_temp_130 = &((scratch)[0]);
            (*(csharp2cuda_temp_130) = covariance_moment);
        }
#line 565 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 566 "StatisticsModule.cs"
#line 566 "StatisticsModule.cs"
            double* csharp2cuda_temp_131 = &((scratch)[1]);
            (*(csharp2cuda_temp_131) = left_moment);
        }
#line 567 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 568 "StatisticsModule.cs"
#line 568 "StatisticsModule.cs"
            double* csharp2cuda_temp_132 = &((scratch)[2]);
            (*(csharp2cuda_temp_132) = right_moment);
        }
#line 569 "StatisticsModule.cs"
        __syncthreads();
    }
#line 572 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 573 "StatisticsModule.cs"
    {
#line 574 "StatisticsModule.cs"
        switch (opcode)
        {
#line 576 "StatisticsModule.cs"
            case 0:
#line 577 "StatisticsModule.cs"
                {
#line 578 "StatisticsModule.cs"
                    int lag = 0;
#line 579 "StatisticsModule.cs"
#line 579 "StatisticsModule.cs"
                    double csharp2cuda_temp_133 = (second)->scalar_value;
#line 579 "StatisticsModule.cs"
                    int* csharp2cuda_temp_134 = &(lag);
#line 579 "StatisticsModule.cs"
                    bool csharp2cuda_temp_135 = mathblocks_sequence_positive_integer(csharp2cuda_temp_133, csharp2cuda_temp_134);
#line 579 "StatisticsModule.cs"
                    bool csharp2cuda_temp_136;
#line 579 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_135))))
                    {
#line 579 "StatisticsModule.cs"
                        int csharp2cuda_temp_137 = (first)->count;
#line 579 "StatisticsModule.cs"
                        csharp2cuda_temp_136 = ((lag) >= (csharp2cuda_temp_137));
                    }
                    else
                    {
#line 579 "StatisticsModule.cs"
                        csharp2cuda_temp_136 = true;
                    }
                    if (csharp2cuda_temp_136)
#line 580 "StatisticsModule.cs"
                    {
#line 581 "StatisticsModule.cs"
#line 581 "StatisticsModule.cs"
                        int* csharp2cuda_temp_138 = &((output)->valid);
                        (*(csharp2cuda_temp_138) = 0);
#line 582 "StatisticsModule.cs"
                        break;
                    }
#line 584 "StatisticsModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 584 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_139, lag);
#line 585 "StatisticsModule.cs"
#line 585 "StatisticsModule.cs"
                    double* csharp2cuda_temp_140 = &((output)->scalar_value);
#line 585 "StatisticsModule.cs"
                    double csharp2cuda_temp_141 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_140) = csharp2cuda_temp_141);
#line 586 "StatisticsModule.cs"
                    break;
                }
#line 588 "StatisticsModule.cs"
            case 1:
            case 18:
#line 590 "StatisticsModule.cs"
#line 592 "StatisticsModule.cs"
                int csharp2cuda_temp_142 = (first)->count;
#line 593 "StatisticsModule.cs"
                double csharp2cuda_temp_143 = (second)->scalar_value;
#line 595 "StatisticsModule.cs"
                double* csharp2cuda_temp_144 = &((output)->scalar_value);
#line 590 "StatisticsModule.cs"
                bool csharp2cuda_temp_145 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_142, csharp2cuda_temp_143, ((opcode) == (1)), csharp2cuda_temp_144);
                if ((!(csharp2cuda_temp_145)))
                {
#line 596 "StatisticsModule.cs"
#line 596 "StatisticsModule.cs"
                    int* csharp2cuda_temp_146 = &((output)->valid);
                    (*(csharp2cuda_temp_146) = 0);
                }
#line 597 "StatisticsModule.cs"
                break;
#line 598 "StatisticsModule.cs"
            case 2:
#line 599 "StatisticsModule.cs"
                {
#line 600 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 601 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 602 "StatisticsModule.cs"
                    mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 603 "StatisticsModule.cs"
#line 603 "StatisticsModule.cs"
                    bool csharp2cuda_temp_147;
#line 603 "StatisticsModule.cs"
                    if (!(((rows) <= (0))))
                    {
#line 603 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = ((columns) <= (0));
                    }
                    else
                    {
#line 603 "StatisticsModule.cs"
                        csharp2cuda_temp_147 = true;
                    }
#line 603 "StatisticsModule.cs"
                    bool csharp2cuda_temp_148;
#line 603 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_147))
                    {
#line 603 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 603 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = true;
                    }
                    if (csharp2cuda_temp_148)
#line 604 "StatisticsModule.cs"
                    {
#line 605 "StatisticsModule.cs"
#line 605 "StatisticsModule.cs"
                        int* csharp2cuda_temp_149 = &((output)->valid);
                        (*(csharp2cuda_temp_149) = 0);
#line 606 "StatisticsModule.cs"
                        break;
                    }
#line 608 "StatisticsModule.cs"
                    {
#line 608 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 609 "StatisticsModule.cs"
                            {
#line 610 "StatisticsModule.cs"
#line 610 "StatisticsModule.cs"
                                double* csharp2cuda_temp_151 = &((scratch)[column]);
                                (*(csharp2cuda_temp_151) = 0.0);
#line 611 "StatisticsModule.cs"
                                {
#line 611 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 612 "StatisticsModule.cs"
#line 612 "StatisticsModule.cs"
                                        double* csharp2cuda_temp_153 = &((scratch)[column]);
#line 612 "StatisticsModule.cs"
                                        double csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
#line 612 "StatisticsModule.cs"
                                        double csharp2cuda_temp_155 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 612 "StatisticsModule.cs"
                                        double csharp2cuda_temp_156 = __ddiv_rn(csharp2cuda_temp_155, ((double)(rows)));
                                        (*(csharp2cuda_temp_153) = __dadd_rn(csharp2cuda_temp_154, csharp2cuda_temp_156));
#line 611 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_152 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_152));
                                    }
                                }
                            }
#line 608 "StatisticsModule.cs"
                            int* csharp2cuda_temp_150 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_150));
                        }
                    }
#line 614 "StatisticsModule.cs"
                    {
#line 614 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 615 "StatisticsModule.cs"
                            {
#line 616 "StatisticsModule.cs"
                                {
#line 616 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 617 "StatisticsModule.cs"
                                        {
#line 618 "StatisticsModule.cs"
                                            double sum = 0.0;
#line 619 "StatisticsModule.cs"
                                            {
#line 619 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 620 "StatisticsModule.cs"
                                                    {
#line 621 "StatisticsModule.cs"
#line 621 "StatisticsModule.cs"
                                                        double* csharp2cuda_temp_160 = &(sum);
#line 621 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_161 = *(csharp2cuda_temp_160);
#line 621 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_162 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 621 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_163 = (scratch)[left];
#line 622 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_164 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 622 "StatisticsModule.cs"
                                                        double csharp2cuda_temp_165 = (scratch)[right];
                                                        (*(csharp2cuda_temp_160) = __dadd_rn(csharp2cuda_temp_161, __dmul_rn(__dsub_rn(csharp2cuda_temp_162, csharp2cuda_temp_163), __dsub_rn(csharp2cuda_temp_164, csharp2cuda_temp_165))));
                                                    }
#line 619 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_159 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                                                }
                                            }
#line 624 "StatisticsModule.cs"
                                            double covariance = __ddiv_rn(sum, ((double)(rows)));
#line 625 "StatisticsModule.cs"
#line 625 "StatisticsModule.cs"
                                            double* csharp2cuda_temp_166 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_166) = covariance);
#line 626 "StatisticsModule.cs"
#line 626 "StatisticsModule.cs"
                                            double* csharp2cuda_temp_167 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_167) = covariance);
#line 627 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 627 "StatisticsModule.cs"
#line 627 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_168 = &((output)->valid);
                                                (*(csharp2cuda_temp_168) = 0);
                                            }
                                        }
#line 616 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_158 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_158));
                                    }
                                }
                            }
#line 614 "StatisticsModule.cs"
                            int* csharp2cuda_temp_157 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_157));
                        }
                    }
#line 630 "StatisticsModule.cs"
                    break;
                }
#line 632 "StatisticsModule.cs"
            case 3:
#line 633 "StatisticsModule.cs"
                {
#line 634 "StatisticsModule.cs"
                    int count = (first)->count;
#line 635 "StatisticsModule.cs"
#line 635 "StatisticsModule.cs"
                    bool csharp2cuda_temp_169;
#line 635 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 635 "StatisticsModule.cs"
                        int csharp2cuda_temp_170 = (second)->count;
#line 635 "StatisticsModule.cs"
                        csharp2cuda_temp_169 = ((count) != (csharp2cuda_temp_170));
                    }
                    else
                    {
#line 635 "StatisticsModule.cs"
                        csharp2cuda_temp_169 = true;
                    }
#line 635 "StatisticsModule.cs"
                    bool csharp2cuda_temp_171;
#line 635 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_169))
                    {
#line 635 "StatisticsModule.cs"
                        csharp2cuda_temp_171 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 635 "StatisticsModule.cs"
                        csharp2cuda_temp_171 = true;
                    }
                    if (csharp2cuda_temp_171)
#line 636 "StatisticsModule.cs"
                    {
#line 637 "StatisticsModule.cs"
#line 637 "StatisticsModule.cs"
                        int* csharp2cuda_temp_172 = &((output)->valid);
                        (*(csharp2cuda_temp_172) = 0);
#line 638 "StatisticsModule.cs"
                        break;
                    }
#line 640 "StatisticsModule.cs"
                    double covariance_square = (scratch)[0];
#line 641 "StatisticsModule.cs"
                    double left_variance_square = (scratch)[1];
#line 642 "StatisticsModule.cs"
                    double right_variance_square = (scratch)[2];
#line 643 "StatisticsModule.cs"
#line 643 "StatisticsModule.cs"
                    double* csharp2cuda_temp_173 = &(covariance_square);
#line 643 "StatisticsModule.cs"
                    double csharp2cuda_temp_174 = *(csharp2cuda_temp_173);
                    (*(csharp2cuda_temp_173) = __ddiv_rn(csharp2cuda_temp_174, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 644 "StatisticsModule.cs"
#line 644 "StatisticsModule.cs"
                    double* csharp2cuda_temp_175 = &(left_variance_square);
#line 644 "StatisticsModule.cs"
                    double csharp2cuda_temp_176 = *(csharp2cuda_temp_175);
                    (*(csharp2cuda_temp_175) = __ddiv_rn(csharp2cuda_temp_176, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 645 "StatisticsModule.cs"
#line 645 "StatisticsModule.cs"
                    double* csharp2cuda_temp_177 = &(right_variance_square);
#line 645 "StatisticsModule.cs"
                    double csharp2cuda_temp_178 = *(csharp2cuda_temp_177);
                    (*(csharp2cuda_temp_177) = __ddiv_rn(csharp2cuda_temp_178, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 646 "StatisticsModule.cs"
#line 646 "StatisticsModule.cs"
                    double* csharp2cuda_temp_179 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_179) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 648 "StatisticsModule.cs"
                    break;
                }
#line 650 "StatisticsModule.cs"
            case 4:
#line 651 "StatisticsModule.cs"
                {
#line 652 "StatisticsModule.cs"
#line 652 "StatisticsModule.cs"
                    int csharp2cuda_temp_180 = (second)->count;
                    mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_180, 1));
#line 653 "StatisticsModule.cs"
                    {
#line 653 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 653 "StatisticsModule.cs"
                            int csharp2cuda_temp_182 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_182))))
                                break;
#line 654 "StatisticsModule.cs"
                            {
#line 655 "StatisticsModule.cs"
#line 655 "StatisticsModule.cs"
                                double csharp2cuda_temp_183 = (b)[index];
#line 655 "StatisticsModule.cs"
                                double csharp2cuda_temp_184 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_183) <= (csharp2cuda_temp_184)))
#line 656 "StatisticsModule.cs"
                                {
#line 657 "StatisticsModule.cs"
#line 657 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_185 = &((output)->valid);
                                    (*(csharp2cuda_temp_185) = 0);
#line 658 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 653 "StatisticsModule.cs"
                            int* csharp2cuda_temp_181 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_181));
                        }
                    }
#line 661 "StatisticsModule.cs"
                    {
#line 661 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 661 "StatisticsModule.cs"
                            bool csharp2cuda_temp_187 = (output)->valid;
#line 661 "StatisticsModule.cs"
                            bool csharp2cuda_temp_188;
#line 661 "StatisticsModule.cs"
                            if (csharp2cuda_temp_187)
                            {
#line 661 "StatisticsModule.cs"
                                int csharp2cuda_temp_189 = (output)->count;
#line 661 "StatisticsModule.cs"
                                csharp2cuda_temp_188 = ((index) < (csharp2cuda_temp_189));
                            }
                            else
                            {
#line 661 "StatisticsModule.cs"
                                csharp2cuda_temp_188 = false;
                            }
                            if (!(csharp2cuda_temp_188))
                                break;
#line 662 "StatisticsModule.cs"
#line 662 "StatisticsModule.cs"
                            double* csharp2cuda_temp_190 = &((result)[index]);
                            (*(csharp2cuda_temp_190) = 0.0);
#line 661 "StatisticsModule.cs"
                            int* csharp2cuda_temp_186 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_186));
                        }
                    }
#line 663 "StatisticsModule.cs"
                    {
#line 663 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 663 "StatisticsModule.cs"
                            bool csharp2cuda_temp_192 = (output)->valid;
#line 663 "StatisticsModule.cs"
                            bool csharp2cuda_temp_193;
#line 663 "StatisticsModule.cs"
                            if (csharp2cuda_temp_192)
                            {
#line 663 "StatisticsModule.cs"
                                int csharp2cuda_temp_194 = (first)->count;
#line 663 "StatisticsModule.cs"
                                csharp2cuda_temp_193 = ((value_index) < (csharp2cuda_temp_194));
                            }
                            else
                            {
#line 663 "StatisticsModule.cs"
                                csharp2cuda_temp_193 = false;
                            }
                            if (!(csharp2cuda_temp_193))
                                break;
#line 664 "StatisticsModule.cs"
                            {
#line 665 "StatisticsModule.cs"
                                int lower = 0;
#line 666 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 667 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 668 "StatisticsModule.cs"
                                    {
#line 669 "StatisticsModule.cs"
                                        int csharp2cuda_temp_195 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 669 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_195);
#line 670 "StatisticsModule.cs"
#line 670 "StatisticsModule.cs"
                                        double csharp2cuda_temp_196 = (a)[value_index];
#line 670 "StatisticsModule.cs"
                                        double csharp2cuda_temp_197 = (b)[middle];
                                        if (((csharp2cuda_temp_196) <= (csharp2cuda_temp_197)))
                                        {
#line 671 "StatisticsModule.cs"
#line 671 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_198 = &(upper);
                                            (*(csharp2cuda_temp_198) = middle);
                                        }
                                        else
                                        {
#line 673 "StatisticsModule.cs"
#line 673 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_199 = &(lower);
                                            (*(csharp2cuda_temp_199) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 675 "StatisticsModule.cs"
#line 675 "StatisticsModule.cs"
                                double* csharp2cuda_temp_200 = &((result)[lower]);
#line 675 "StatisticsModule.cs"
                                double csharp2cuda_temp_201 = *(csharp2cuda_temp_200);
                                (*(csharp2cuda_temp_200) = __dadd_rn(csharp2cuda_temp_201, 1.0));
                            }
#line 663 "StatisticsModule.cs"
                            int* csharp2cuda_temp_191 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_191));
                        }
                    }
#line 677 "StatisticsModule.cs"
                    break;
                }
#line 679 "StatisticsModule.cs"
            case 5:
#line 680 "StatisticsModule.cs"
                {
#line 681 "StatisticsModule.cs"
#line 681 "StatisticsModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 681 "StatisticsModule.cs"
                    bool csharp2cuda_temp_203;
#line 681 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_202) <= (0))))
                    {
#line 681 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 681 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = true;
                    }
                    if (csharp2cuda_temp_203)
#line 682 "StatisticsModule.cs"
                    {
#line 683 "StatisticsModule.cs"
#line 683 "StatisticsModule.cs"
                        int* csharp2cuda_temp_204 = &((output)->valid);
                        (*(csharp2cuda_temp_204) = 0);
#line 684 "StatisticsModule.cs"
                        break;
                    }
#line 686 "StatisticsModule.cs"
#line 686 "StatisticsModule.cs"
                    int csharp2cuda_temp_205 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_205, scratch, false);
#line 687 "StatisticsModule.cs"
#line 687 "StatisticsModule.cs"
                    double* csharp2cuda_temp_206 = &((output)->scalar_value);
#line 688 "StatisticsModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 688 "StatisticsModule.cs"
                    double csharp2cuda_temp_208 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_207, 0.75);
#line 689 "StatisticsModule.cs"
                    int csharp2cuda_temp_209 = (first)->count;
#line 689 "StatisticsModule.cs"
                    double csharp2cuda_temp_210 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_209, 0.25);
                    (*(csharp2cuda_temp_206) = __dsub_rn(csharp2cuda_temp_208, csharp2cuda_temp_210));
#line 690 "StatisticsModule.cs"
                    break;
                }
#line 692 "StatisticsModule.cs"
            case 6:
#line 693 "StatisticsModule.cs"
                if (kendall_parallel)
#line 694 "StatisticsModule.cs"
                {
#line 695 "StatisticsModule.cs"
                    int csharp2cuda_temp_211 = (output)->boolean_value;
#line 695 "StatisticsModule.cs"
                    long long concordant = ((long long)(csharp2cuda_temp_211));
#line 696 "StatisticsModule.cs"
                    int csharp2cuda_temp_212 = (output)->rows;
#line 696 "StatisticsModule.cs"
                    long long discordant = ((long long)(csharp2cuda_temp_212));
#line 697 "StatisticsModule.cs"
                    int csharp2cuda_temp_213 = (output)->columns;
#line 697 "StatisticsModule.cs"
                    long long left_ties = ((long long)(csharp2cuda_temp_213));
#line 698 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (output)->count;
#line 698 "StatisticsModule.cs"
                    long long right_ties = ((long long)(csharp2cuda_temp_214));
#line 699 "StatisticsModule.cs"
#line 699 "StatisticsModule.cs"
                    int* csharp2cuda_temp_215 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_215) = 0);
#line 700 "StatisticsModule.cs"
#line 700 "StatisticsModule.cs"
                    int* csharp2cuda_temp_216 = &((output)->rows);
                    (*(csharp2cuda_temp_216) = 0);
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
                    int* csharp2cuda_temp_217 = &((output)->columns);
                    (*(csharp2cuda_temp_217) = 0);
#line 702 "StatisticsModule.cs"
#line 702 "StatisticsModule.cs"
                    int* csharp2cuda_temp_218 = &((output)->count);
                    (*(csharp2cuda_temp_218) = 0);
#line 703 "StatisticsModule.cs"
#line 704 "StatisticsModule.cs"
                    double* csharp2cuda_temp_219 = &((output)->scalar_value);
#line 703 "StatisticsModule.cs"
                    bool csharp2cuda_temp_220 = mathblocks_statistics_kendall_finish(concordant, discordant, left_ties, right_ties, csharp2cuda_temp_219);
                    if ((!(csharp2cuda_temp_220)))
                    {
#line 705 "StatisticsModule.cs"
#line 705 "StatisticsModule.cs"
                        int* csharp2cuda_temp_221 = &((output)->valid);
                        (*(csharp2cuda_temp_221) = 0);
                    }
                }
                else
                {
#line 707 "StatisticsModule.cs"
#line 707 "StatisticsModule.cs"
                    int csharp2cuda_temp_222 = (first)->count;
#line 707 "StatisticsModule.cs"
                    int csharp2cuda_temp_223 = (second)->count;
#line 707 "StatisticsModule.cs"
                    bool csharp2cuda_temp_224;
#line 707 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_222) != (csharp2cuda_temp_223))))
                    {
#line 708 "StatisticsModule.cs"
                        int csharp2cuda_temp_225 = (first)->count;
#line 708 "StatisticsModule.cs"
                        double* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 708 "StatisticsModule.cs"
                        bool csharp2cuda_temp_227 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_225, csharp2cuda_temp_226);
#line 707 "StatisticsModule.cs"
                        csharp2cuda_temp_224 = (!(csharp2cuda_temp_227));
                    }
                    else
                    {
#line 707 "StatisticsModule.cs"
                        csharp2cuda_temp_224 = true;
                    }
                    if (csharp2cuda_temp_224)
                    {
#line 709 "StatisticsModule.cs"
#line 709 "StatisticsModule.cs"
                        int* csharp2cuda_temp_228 = &((output)->valid);
                        (*(csharp2cuda_temp_228) = 0);
                    }
                }
#line 710 "StatisticsModule.cs"
                break;
#line 711 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 717 "StatisticsModule.cs"
                {
#line 718 "StatisticsModule.cs"
#line 718 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
#line 718 "StatisticsModule.cs"
                    bool csharp2cuda_temp_230;
#line 718 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_229) <= (0))))
                    {
#line 718 "StatisticsModule.cs"
                        int csharp2cuda_temp_231 = (first)->count;
#line 718 "StatisticsModule.cs"
                        int csharp2cuda_temp_232 = (second)->count;
#line 718 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = ((csharp2cuda_temp_231) != (csharp2cuda_temp_232));
                    }
                    else
                    {
#line 718 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = true;
                    }
                    if (csharp2cuda_temp_230)
#line 719 "StatisticsModule.cs"
                    {
#line 720 "StatisticsModule.cs"
#line 720 "StatisticsModule.cs"
                        int* csharp2cuda_temp_233 = &((output)->valid);
                        (*(csharp2cuda_temp_233) = 0);
#line 721 "StatisticsModule.cs"
                        break;
                    }
#line 723 "StatisticsModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
#line 723 "StatisticsModule.cs"
                    double covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_234);
#line 724 "StatisticsModule.cs"
#line 724 "StatisticsModule.cs"
                    bool csharp2cuda_temp_235;
#line 724 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_235 = ((opcode) == (20));
                    }
                    else
                    {
#line 724 "StatisticsModule.cs"
                        csharp2cuda_temp_235 = true;
                    }
                    if (csharp2cuda_temp_235)
#line 725 "StatisticsModule.cs"
                    {
#line 726 "StatisticsModule.cs"
#line 726 "StatisticsModule.cs"
                        double* csharp2cuda_temp_236 = &((output)->scalar_value);
#line 726 "StatisticsModule.cs"
                        double csharp2cuda_temp_237;
#line 726 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 726 "StatisticsModule.cs"
                            csharp2cuda_temp_237 = covariance;
                        }
                        else
                        {
#line 728 "StatisticsModule.cs"
                            int csharp2cuda_temp_238 = (first)->count;
#line 728 "StatisticsModule.cs"
                            int csharp2cuda_temp_239 = (first)->count;
#line 726 "StatisticsModule.cs"
                            csharp2cuda_temp_237 = __ddiv_rn(__dmul_rn(covariance, ((double)(csharp2cuda_temp_238))), __dsub_rn(((double)(csharp2cuda_temp_239)), 1.0));
                        }
                        (*(csharp2cuda_temp_236) = csharp2cuda_temp_237);
                    }
                    else
                    {
#line 730 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 731 "StatisticsModule.cs"
                        {
#line 732 "StatisticsModule.cs"
#line 732 "StatisticsModule.cs"
                            double* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 733 "StatisticsModule.cs"
                            int csharp2cuda_temp_241 = (first)->count;
#line 733 "StatisticsModule.cs"
                            double csharp2cuda_temp_242 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_241);
                            (*(csharp2cuda_temp_240) = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_242));
                        }
                        else
                        {
#line 735 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 736 "StatisticsModule.cs"
                            {
#line 738 "StatisticsModule.cs"
                                int csharp2cuda_temp_243 = (first)->count;
#line 738 "StatisticsModule.cs"
                                double csharp2cuda_temp_244 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_243);
#line 737 "StatisticsModule.cs"
                                double slope = mathblocks_statistics_quotient_by_variance(covariance, csharp2cuda_temp_244);
#line 739 "StatisticsModule.cs"
#line 739 "StatisticsModule.cs"
                                double* csharp2cuda_temp_245 = &((output)->scalar_value);
#line 739 "StatisticsModule.cs"
                                int csharp2cuda_temp_246 = (first)->count;
#line 739 "StatisticsModule.cs"
                                double csharp2cuda_temp_247 = mathblocks_statistics_mean(b, csharp2cuda_temp_246);
#line 740 "StatisticsModule.cs"
                                int csharp2cuda_temp_248 = (first)->count;
#line 740 "StatisticsModule.cs"
                                double csharp2cuda_temp_249 = mathblocks_statistics_mean(a, csharp2cuda_temp_248);
                                (*(csharp2cuda_temp_245) = __dsub_rn(csharp2cuda_temp_247, __dmul_rn(slope, csharp2cuda_temp_249)));
                            }
                            else
#line 743 "StatisticsModule.cs"
                            {
#line 746 "StatisticsModule.cs"
                                int csharp2cuda_temp_250 = (first)->count;
#line 746 "StatisticsModule.cs"
                                double csharp2cuda_temp_251 = mathblocks_statistics_population_variance(a, csharp2cuda_temp_250);
#line 747 "StatisticsModule.cs"
                                int csharp2cuda_temp_252 = (first)->count;
#line 747 "StatisticsModule.cs"
                                double csharp2cuda_temp_253 = mathblocks_statistics_population_variance(b, csharp2cuda_temp_252);
#line 744 "StatisticsModule.cs"
                                double correlation = mathblocks_statistics_correlation_value(covariance, csharp2cuda_temp_251, csharp2cuda_temp_253);
#line 748 "StatisticsModule.cs"
#line 748 "StatisticsModule.cs"
                                double* csharp2cuda_temp_254 = &((output)->scalar_value);
#line 748 "StatisticsModule.cs"
                                double csharp2cuda_temp_255;
#line 748 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 748 "StatisticsModule.cs"
                                    csharp2cuda_temp_255 = __dmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 748 "StatisticsModule.cs"
                                    csharp2cuda_temp_255 = correlation;
                                }
                                (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
                            }
                        }
                    }
#line 750 "StatisticsModule.cs"
                    break;
                }
#line 752 "StatisticsModule.cs"
            case 10:
#line 753 "StatisticsModule.cs"
                {
#line 754 "StatisticsModule.cs"
#line 754 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 754 "StatisticsModule.cs"
                    bool csharp2cuda_temp_257;
#line 754 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_256) <= (0))))
                    {
#line 754 "StatisticsModule.cs"
                        csharp2cuda_temp_257 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 754 "StatisticsModule.cs"
                        csharp2cuda_temp_257 = true;
                    }
                    if (csharp2cuda_temp_257)
#line 755 "StatisticsModule.cs"
                    {
#line 756 "StatisticsModule.cs"
#line 756 "StatisticsModule.cs"
                        int* csharp2cuda_temp_258 = &((output)->valid);
                        (*(csharp2cuda_temp_258) = 0);
#line 757 "StatisticsModule.cs"
                        break;
                    }
#line 759 "StatisticsModule.cs"
                    double* sorted = scratch;
#line 760 "StatisticsModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
#line 760 "StatisticsModule.cs"
                    double* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_259);
#line 761 "StatisticsModule.cs"
#line 761 "StatisticsModule.cs"
                    int csharp2cuda_temp_260 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_260, sorted, false);
#line 762 "StatisticsModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
#line 762 "StatisticsModule.cs"
                    double median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_261, 0.5);
#line 763 "StatisticsModule.cs"
                    {
#line 763 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 763 "StatisticsModule.cs"
                            int csharp2cuda_temp_263 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_263))))
                                break;
#line 764 "StatisticsModule.cs"
#line 764 "StatisticsModule.cs"
                            double* csharp2cuda_temp_264 = &((deviations)[index]);
#line 764 "StatisticsModule.cs"
                            double csharp2cuda_temp_265 = (a)[index];
                            (*(csharp2cuda_temp_264) = fabs(__dsub_rn(csharp2cuda_temp_265, median)));
#line 763 "StatisticsModule.cs"
                            int* csharp2cuda_temp_262 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_262));
                        }
                    }
#line 765 "StatisticsModule.cs"
#line 765 "StatisticsModule.cs"
                    int csharp2cuda_temp_266 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_266, sorted, false);
#line 766 "StatisticsModule.cs"
#line 766 "StatisticsModule.cs"
                    double* csharp2cuda_temp_267 = &((output)->scalar_value);
#line 766 "StatisticsModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 766 "StatisticsModule.cs"
                    double csharp2cuda_temp_269 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_268, 0.5);
                    (*(csharp2cuda_temp_267) = csharp2cuda_temp_269);
#line 767 "StatisticsModule.cs"
                    break;
                }
#line 769 "StatisticsModule.cs"
            case 13:
            case 14:
#line 771 "StatisticsModule.cs"
#line 773 "StatisticsModule.cs"
                int csharp2cuda_temp_270 = (first)->count;
#line 775 "StatisticsModule.cs"
                double* csharp2cuda_temp_271 = &((output)->scalar_value);
#line 771 "StatisticsModule.cs"
                bool csharp2cuda_temp_272 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_270, ((opcode) == (13)), csharp2cuda_temp_271);
                if ((!(csharp2cuda_temp_272)))
                {
#line 776 "StatisticsModule.cs"
#line 776 "StatisticsModule.cs"
                    int* csharp2cuda_temp_273 = &((output)->valid);
                    (*(csharp2cuda_temp_273) = 0);
                }
#line 777 "StatisticsModule.cs"
                break;
#line 778 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 782 "StatisticsModule.cs"
                {
#line 783 "StatisticsModule.cs"
#line 783 "StatisticsModule.cs"
                    int csharp2cuda_temp_274 = (first)->count;
                    if (((csharp2cuda_temp_274) <= (0)))
#line 784 "StatisticsModule.cs"
                    {
#line 785 "StatisticsModule.cs"
#line 785 "StatisticsModule.cs"
                        int* csharp2cuda_temp_275 = &((output)->valid);
                        (*(csharp2cuda_temp_275) = 0);
#line 786 "StatisticsModule.cs"
                        break;
                    }
#line 788 "StatisticsModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 788 "StatisticsModule.cs"
                    double variance = mathblocks_statistics_population_variance(a, csharp2cuda_temp_276);
#line 789 "StatisticsModule.cs"
#line 789 "StatisticsModule.cs"
                    bool csharp2cuda_temp_277;
#line 789 "StatisticsModule.cs"
                    if (!(((opcode) == (21))))
                    {
#line 789 "StatisticsModule.cs"
                        csharp2cuda_temp_277 = ((opcode) == (22));
                    }
                    else
                    {
#line 789 "StatisticsModule.cs"
                        csharp2cuda_temp_277 = true;
                    }
                    if (csharp2cuda_temp_277)
                    {
#line 790 "StatisticsModule.cs"
#line 790 "StatisticsModule.cs"
                        double* csharp2cuda_temp_278 = &(variance);
#line 790 "StatisticsModule.cs"
                        int csharp2cuda_temp_279 = (first)->count;
#line 790 "StatisticsModule.cs"
                        int csharp2cuda_temp_280 = (first)->count;
#line 790 "StatisticsModule.cs"
                        double csharp2cuda_temp_281 = __ddiv_rn(__dmul_rn(variance, ((double)(csharp2cuda_temp_279))), __dsub_rn(((double)(csharp2cuda_temp_280)), 1.0));
                        (*(csharp2cuda_temp_278) = csharp2cuda_temp_281);
                    }
#line 791 "StatisticsModule.cs"
#line 791 "StatisticsModule.cs"
                    double* csharp2cuda_temp_282 = &((output)->scalar_value);
#line 791 "StatisticsModule.cs"
                    bool csharp2cuda_temp_283;
#line 791 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 791 "StatisticsModule.cs"
                        csharp2cuda_temp_283 = ((opcode) == (21));
                    }
                    else
                    {
#line 791 "StatisticsModule.cs"
                        csharp2cuda_temp_283 = true;
                    }
#line 791 "StatisticsModule.cs"
                    double csharp2cuda_temp_284;
#line 791 "StatisticsModule.cs"
                    if (csharp2cuda_temp_283)
                    {
#line 791 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = mathblocks_square_root(variance);
                    }
                    else
                    {
#line 791 "StatisticsModule.cs"
                        csharp2cuda_temp_284 = variance;
                    }
                    (*(csharp2cuda_temp_282) = csharp2cuda_temp_284);
#line 794 "StatisticsModule.cs"
                    break;
                }
#line 796 "StatisticsModule.cs"
            case 17:
#line 797 "StatisticsModule.cs"
                {
#line 798 "StatisticsModule.cs"
#line 798 "StatisticsModule.cs"
                    int csharp2cuda_temp_285 = (first)->count;
#line 798 "StatisticsModule.cs"
                    bool csharp2cuda_temp_286;
#line 798 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_285) <= (0))))
                    {
#line 798 "StatisticsModule.cs"
                        csharp2cuda_temp_286 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 798 "StatisticsModule.cs"
                        csharp2cuda_temp_286 = true;
                    }
                    if (csharp2cuda_temp_286)
#line 799 "StatisticsModule.cs"
                    {
#line 800 "StatisticsModule.cs"
#line 800 "StatisticsModule.cs"
                        int* csharp2cuda_temp_287 = &((output)->valid);
                        (*(csharp2cuda_temp_287) = 0);
#line 801 "StatisticsModule.cs"
                        break;
                    }
#line 803 "StatisticsModule.cs"
                    int csharp2cuda_temp_288 = (first)->count;
#line 803 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_288, scratch);
#line 804 "StatisticsModule.cs"
#line 804 "StatisticsModule.cs"
                    double* csharp2cuda_temp_289 = &((output)->scalar_value);
#line 804 "StatisticsModule.cs"
                    double csharp2cuda_temp_290 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_289) = csharp2cuda_temp_290);
#line 805 "StatisticsModule.cs"
                    break;
                }
#line 807 "StatisticsModule.cs"
            case 19:
#line 808 "StatisticsModule.cs"
#line 808 "StatisticsModule.cs"
                double* csharp2cuda_temp_291 = &((output)->scalar_value);
#line 809 "StatisticsModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
#line 809 "StatisticsModule.cs"
                int csharp2cuda_temp_293 = (first)->count;
#line 809 "StatisticsModule.cs"
                double csharp2cuda_temp_294 = __ddiv_rn(mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_292), ((double)(csharp2cuda_temp_293)));
                (*(csharp2cuda_temp_291) = mathblocks_square_root(csharp2cuda_temp_294));
#line 810 "StatisticsModule.cs"
                break;
#line 811 "StatisticsModule.cs"
            case 23:
#line 812 "StatisticsModule.cs"
                {
#line 813 "StatisticsModule.cs"
#line 813 "StatisticsModule.cs"
                    int csharp2cuda_temp_295 = (first)->count;
#line 813 "StatisticsModule.cs"
                    bool csharp2cuda_temp_296;
#line 813 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_295) <= (0))))
                    {
#line 813 "StatisticsModule.cs"
                        int csharp2cuda_temp_297 = (first)->count;
#line 813 "StatisticsModule.cs"
                        int csharp2cuda_temp_298 = (second)->count;
#line 813 "StatisticsModule.cs"
                        csharp2cuda_temp_296 = ((csharp2cuda_temp_297) != (csharp2cuda_temp_298));
                    }
                    else
                    {
#line 813 "StatisticsModule.cs"
                        csharp2cuda_temp_296 = true;
                    }
#line 813 "StatisticsModule.cs"
                    bool csharp2cuda_temp_299;
#line 813 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_296))
                    {
#line 813 "StatisticsModule.cs"
                        csharp2cuda_temp_299 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 813 "StatisticsModule.cs"
                        csharp2cuda_temp_299 = true;
                    }
                    if (csharp2cuda_temp_299)
#line 814 "StatisticsModule.cs"
                    {
#line 815 "StatisticsModule.cs"
#line 815 "StatisticsModule.cs"
                        int* csharp2cuda_temp_300 = &((output)->valid);
                        (*(csharp2cuda_temp_300) = 0);
#line 816 "StatisticsModule.cs"
                        break;
                    }
#line 819 "StatisticsModule.cs"
                    double* left_ranks = scratch;
#line 820 "StatisticsModule.cs"
                    int csharp2cuda_temp_301 = (first)->count;
#line 820 "StatisticsModule.cs"
                    double* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_301);
#line 821 "StatisticsModule.cs"
#line 821 "StatisticsModule.cs"
                    double* csharp2cuda_temp_302 = &((output)->scalar_value);
#line 824 "StatisticsModule.cs"
                    int csharp2cuda_temp_303 = (first)->count;
#line 821 "StatisticsModule.cs"
                    double csharp2cuda_temp_304 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_303);
                    (*(csharp2cuda_temp_302) = csharp2cuda_temp_304);
#line 825 "StatisticsModule.cs"
                    break;
                }
#line 827 "StatisticsModule.cs"
            case 24:
#line 828 "StatisticsModule.cs"
                {
#line 829 "StatisticsModule.cs"
#line 829 "StatisticsModule.cs"
                    int csharp2cuda_temp_305 = (first)->count;
#line 829 "StatisticsModule.cs"
                    int csharp2cuda_temp_306 = (second)->count;
#line 829 "StatisticsModule.cs"
                    bool csharp2cuda_temp_307;
#line 829 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_305) != (csharp2cuda_temp_306))))
                    {
#line 829 "StatisticsModule.cs"
                        csharp2cuda_temp_307 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 829 "StatisticsModule.cs"
                        csharp2cuda_temp_307 = true;
                    }
                    if (csharp2cuda_temp_307)
#line 830 "StatisticsModule.cs"
                    {
#line 831 "StatisticsModule.cs"
#line 831 "StatisticsModule.cs"
                        int* csharp2cuda_temp_308 = &((output)->valid);
                        (*(csharp2cuda_temp_308) = 0);
#line 832 "StatisticsModule.cs"
                        break;
                    }
#line 834 "StatisticsModule.cs"
                    int csharp2cuda_temp_309 = (first)->count;
#line 834 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_309, scratch);
#line 835 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 836 "StatisticsModule.cs"
#line 836 "StatisticsModule.cs"
                        int* csharp2cuda_temp_310 = &((output)->valid);
                        (*(csharp2cuda_temp_310) = 0);
                    }
                    else
                    {
#line 838 "StatisticsModule.cs"
#line 838 "StatisticsModule.cs"
                        double* csharp2cuda_temp_311 = &((output)->scalar_value);
#line 838 "StatisticsModule.cs"
                        double csharp2cuda_temp_312 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_311) = csharp2cuda_temp_312);
                    }
#line 839 "StatisticsModule.cs"
                    break;
                }
#line 841 "StatisticsModule.cs"
            case 25:
            case 26:
#line 843 "StatisticsModule.cs"
#line 843 "StatisticsModule.cs"
                int csharp2cuda_temp_313 = (first)->count;
#line 843 "StatisticsModule.cs"
                int csharp2cuda_temp_314 = (second)->count;
#line 843 "StatisticsModule.cs"
                bool csharp2cuda_temp_315;
#line 843 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_313) != (csharp2cuda_temp_314))))
                {
#line 847 "StatisticsModule.cs"
                    int csharp2cuda_temp_316 = (first)->count;
#line 849 "StatisticsModule.cs"
                    double* csharp2cuda_temp_317 = &((output)->scalar_value);
#line 844 "StatisticsModule.cs"
                    bool csharp2cuda_temp_318 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_316, ((opcode) == (26)), csharp2cuda_temp_317);
#line 843 "StatisticsModule.cs"
                    csharp2cuda_temp_315 = (!(csharp2cuda_temp_318));
                }
                else
                {
#line 843 "StatisticsModule.cs"
                    csharp2cuda_temp_315 = true;
                }
                if (csharp2cuda_temp_315)
                {
#line 850 "StatisticsModule.cs"
#line 850 "StatisticsModule.cs"
                    int* csharp2cuda_temp_319 = &((output)->valid);
                    (*(csharp2cuda_temp_319) = 0);
                }
#line 851 "StatisticsModule.cs"
                break;
        }
#line 853 "StatisticsModule.cs"
#line 853 "StatisticsModule.cs"
        bool csharp2cuda_temp_320 = (output)->valid;
#line 853 "StatisticsModule.cs"
        bool csharp2cuda_temp_321;
#line 853 "StatisticsModule.cs"
        if (csharp2cuda_temp_320)
        {
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_321 = ((opcode) != (2));
        }
        else
        {
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_321 = false;
        }
#line 853 "StatisticsModule.cs"
        bool csharp2cuda_temp_322;
#line 853 "StatisticsModule.cs"
        if (csharp2cuda_temp_321)
        {
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_322 = ((opcode) != (4));
        }
        else
        {
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_322 = false;
        }
#line 853 "StatisticsModule.cs"
        bool csharp2cuda_temp_323;
#line 853 "StatisticsModule.cs"
        if (csharp2cuda_temp_322)
        {
#line 853 "StatisticsModule.cs"
            double csharp2cuda_temp_324 = (output)->scalar_value;
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_323 = (!(isfinite(csharp2cuda_temp_324)));
        }
        else
        {
#line 853 "StatisticsModule.cs"
            csharp2cuda_temp_323 = false;
        }
        if (csharp2cuda_temp_323)
        {
#line 854 "StatisticsModule.cs"
#line 854 "StatisticsModule.cs"
            int* csharp2cuda_temp_325 = &((output)->valid);
            (*(csharp2cuda_temp_325) = 0);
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
__device__ bool mathblocks_statistics_kendall_finish(
    long long concordant,
    long long discordant,
    long long left_ties,
    long long right_ties,
    double* value)
#line 254 "StatisticsModule.cs"
{
#line 255 "StatisticsModule.cs"
#line 255 "StatisticsModule.cs"
    double* csharp2cuda_temp_0 = value;
#line 255 "StatisticsModule.cs"
    double csharp2cuda_temp_1 = __ddiv_rn(((double)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__dmul_rn(((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((double)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 259 "StatisticsModule.cs"
#line 259 "StatisticsModule.cs"
    double csharp2cuda_temp_2 = *(value);
    return isfinite(csharp2cuda_temp_2);
}

#line 262 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const double* left_values,
    const double* right_values,
    int count,
    double* value)
#line 268 "StatisticsModule.cs"
{
#line 269 "StatisticsModule.cs"
    long long concordant = ((long long)(0));
#line 270 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 271 "StatisticsModule.cs"
    long long left_ties = ((long long)(0));
#line 272 "StatisticsModule.cs"
    long long right_ties = ((long long)(0));
#line 273 "StatisticsModule.cs"
    {
#line 273 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 274 "StatisticsModule.cs"
            {
#line 275 "StatisticsModule.cs"
                {
#line 275 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 276 "StatisticsModule.cs"
                        {
#line 277 "StatisticsModule.cs"
                            double csharp2cuda_temp_2 = (left_values)[left];
#line 277 "StatisticsModule.cs"
                            double csharp2cuda_temp_3 = (left_values)[right];
#line 277 "StatisticsModule.cs"
                            double left_difference = __dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 278 "StatisticsModule.cs"
                            double csharp2cuda_temp_4 = (right_values)[left];
#line 278 "StatisticsModule.cs"
                            double csharp2cuda_temp_5 = (right_values)[right];
#line 278 "StatisticsModule.cs"
                            double right_difference = __dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 279 "StatisticsModule.cs"
                            int csharp2cuda_temp_6;
#line 279 "StatisticsModule.cs"
                            if (((left_difference) > (0.0)))
                            {
#line 279 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = 1;
                            }
                            else
                            {
#line 279 "StatisticsModule.cs"
                                int csharp2cuda_temp_7;
#line 279 "StatisticsModule.cs"
                                if (((left_difference) < (0.0)))
                                {
#line 279 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 279 "StatisticsModule.cs"
                                    csharp2cuda_temp_7 = 0;
                                }
#line 279 "StatisticsModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_temp_7;
                            }
#line 279 "StatisticsModule.cs"
                            int left_sign = csharp2cuda_temp_6;
#line 280 "StatisticsModule.cs"
                            int csharp2cuda_temp_8;
#line 280 "StatisticsModule.cs"
                            if (((right_difference) > (0.0)))
                            {
#line 280 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = 1;
                            }
                            else
                            {
#line 280 "StatisticsModule.cs"
                                int csharp2cuda_temp_9;
#line 280 "StatisticsModule.cs"
                                if (((right_difference) < (0.0)))
                                {
#line 280 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = csharp2cuda_i32_neg(1);
                                }
                                else
                                {
#line 280 "StatisticsModule.cs"
                                    csharp2cuda_temp_9 = 0;
                                }
#line 280 "StatisticsModule.cs"
                                csharp2cuda_temp_8 = csharp2cuda_temp_9;
                            }
#line 280 "StatisticsModule.cs"
                            int right_sign = csharp2cuda_temp_8;
#line 281 "StatisticsModule.cs"
#line 281 "StatisticsModule.cs"
                            bool csharp2cuda_temp_10;
#line 281 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 281 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = ((right_sign) == (0));
                            }
                            else
                            {
#line 281 "StatisticsModule.cs"
                                csharp2cuda_temp_10 = false;
                            }
                            if (csharp2cuda_temp_10)
                            {
#line 282 "StatisticsModule.cs"
                                goto csharp2cuda_for_continue_0;
                            }
#line 283 "StatisticsModule.cs"
                            if (((left_sign) == (0)))
                            {
#line 284 "StatisticsModule.cs"
#line 284 "StatisticsModule.cs"
                                long long* csharp2cuda_temp_11 = &(left_ties);
                                csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
                            }
                            else
                            {
#line 285 "StatisticsModule.cs"
                                if (((right_sign) == (0)))
                                {
#line 286 "StatisticsModule.cs"
#line 286 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_12 = &(right_ties);
                                    csharp2cuda_i64_post_increment(*(csharp2cuda_temp_12));
                                }
                                else
                                {
#line 287 "StatisticsModule.cs"
                                    if (((left_sign) == (right_sign)))
                                    {
#line 288 "StatisticsModule.cs"
#line 288 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_13 = &(concordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_13));
                                    }
                                    else
                                    {
#line 290 "StatisticsModule.cs"
#line 290 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_14 = &(discordant);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_14));
                                    }
                                }
                            }
                        }
                        csharp2cuda_for_continue_0:
#line 275 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 273 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 293 "StatisticsModule.cs"
    return mathblocks_statistics_kendall_finish(concordant, discordant, left_ties, right_ties, value);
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

#line 354 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const double* values,
    int count,
    double* averages)
#line 359 "StatisticsModule.cs"
{
#line 360 "StatisticsModule.cs"
    int average_count = 0;
#line 361 "StatisticsModule.cs"
    {
#line 361 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 362 "StatisticsModule.cs"
            {
#line 362 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 363 "StatisticsModule.cs"
#line 363 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 363 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 363 "StatisticsModule.cs"
                    double* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 363 "StatisticsModule.cs"
                    double csharp2cuda_temp_5 = (values)[left];
#line 363 "StatisticsModule.cs"
                    double csharp2cuda_temp_6 = (values)[right];
#line 363 "StatisticsModule.cs"
                    double csharp2cuda_temp_7 = __ddiv_rn(__dadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 362 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 361 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 364 "StatisticsModule.cs"
    return average_count;
}

#line 369 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const double* x,
    const double* y,
    int count,
    double* slopes)
#line 375 "StatisticsModule.cs"
{
#line 376 "StatisticsModule.cs"
    int slope_count = 0;
#line 377 "StatisticsModule.cs"
    {
#line 377 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 378 "StatisticsModule.cs"
            {
#line 379 "StatisticsModule.cs"
                {
#line 379 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 380 "StatisticsModule.cs"
                        {
#line 381 "StatisticsModule.cs"
                            double csharp2cuda_temp_2 = (x)[right];
#line 381 "StatisticsModule.cs"
                            double csharp2cuda_temp_3 = (x)[left];
#line 381 "StatisticsModule.cs"
                            double difference = __dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 383 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 384 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 385 "StatisticsModule.cs"
                            if (((difference) != (0.0)))
#line 386 "StatisticsModule.cs"
                            {
#line 387 "StatisticsModule.cs"
                                double csharp2cuda_temp_4 = (y)[right];
#line 387 "StatisticsModule.cs"
                                double csharp2cuda_temp_5 = (y)[left];
#line 387 "StatisticsModule.cs"
                                double rise = __dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 388 "StatisticsModule.cs"
                                double slope = __ddiv_rn(rise, difference);
#line 389 "StatisticsModule.cs"
#line 389 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 389 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 389 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 389 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 390 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 391 "StatisticsModule.cs"
#line 391 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 391 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 391 "StatisticsModule.cs"
                                double* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 379 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 377 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 395 "StatisticsModule.cs"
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

#line 296 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const double* values,
    int count,
    bool kurtosis,
    double* value)
#line 302 "StatisticsModule.cs"
{
#line 303 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 304 "StatisticsModule.cs"
        return false;
    }
#line 305 "StatisticsModule.cs"
    double mean = mathblocks_statistics_mean(values, count);
#line 306 "StatisticsModule.cs"
    double second_moment = 0.0;
#line 307 "StatisticsModule.cs"
    double higher_moment = 0.0;
#line 308 "StatisticsModule.cs"
    {
#line 308 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 309 "StatisticsModule.cs"
            {
#line 310 "StatisticsModule.cs"
                double csharp2cuda_temp_1 = (values)[index];
#line 310 "StatisticsModule.cs"
                double difference = __dsub_rn(csharp2cuda_temp_1, mean);
#line 311 "StatisticsModule.cs"
                double square = __dmul_rn(difference, difference);
#line 312 "StatisticsModule.cs"
#line 312 "StatisticsModule.cs"
                double* csharp2cuda_temp_2 = &(second_moment);
#line 312 "StatisticsModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, square));
#line 313 "StatisticsModule.cs"
#line 313 "StatisticsModule.cs"
                double* csharp2cuda_temp_4 = &(higher_moment);
#line 313 "StatisticsModule.cs"
                double csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 313 "StatisticsModule.cs"
                double csharp2cuda_temp_6;
#line 313 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 313 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __dmul_rn(square, square);
                }
                else
                {
#line 313 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __dmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __dadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 308 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 315 "StatisticsModule.cs"
#line 315 "StatisticsModule.cs"
    double* csharp2cuda_temp_7 = &(second_moment);
#line 315 "StatisticsModule.cs"
    double csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __ddiv_rn(csharp2cuda_temp_8, ((double)(count))));
#line 316 "StatisticsModule.cs"
#line 316 "StatisticsModule.cs"
    double* csharp2cuda_temp_9 = &(higher_moment);
#line 316 "StatisticsModule.cs"
    double csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __ddiv_rn(csharp2cuda_temp_10, ((double)(count))));
#line 317 "StatisticsModule.cs"
#line 317 "StatisticsModule.cs"
    double* csharp2cuda_temp_11 = value;
#line 317 "StatisticsModule.cs"
    double csharp2cuda_temp_12;
#line 317 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 318 "StatisticsModule.cs"
        double csharp2cuda_temp_13 = __ddiv_rn(higher_moment, __dmul_rn(second_moment, second_moment));
#line 317 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __dsub_rn(csharp2cuda_temp_13, 3.0);
    }
    else
    {
#line 317 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __ddiv_rn(higher_moment, mathblocks_power(second_moment, 1.5));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 320 "StatisticsModule.cs"
#line 320 "StatisticsModule.cs"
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

#line 323 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const double* values,
    const double* weights,
    int count,
    bool variance,
    double* value)
#line 330 "StatisticsModule.cs"
{
#line 331 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 332 "StatisticsModule.cs"
        return false;
    }
#line 333 "StatisticsModule.cs"
    double weight_sum = mathblocks_compensated_sum(weights, count);
#line 334 "StatisticsModule.cs"
    double mean = __ddiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 335 "StatisticsModule.cs"
    if ((!(variance)))
#line 336 "StatisticsModule.cs"
    {
#line 337 "StatisticsModule.cs"
#line 337 "StatisticsModule.cs"
        double* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 340 "StatisticsModule.cs"
    {
#line 341 "StatisticsModule.cs"
        double numerator = 0.0;
#line 342 "StatisticsModule.cs"
        {
#line 342 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 343 "StatisticsModule.cs"
                {
#line 344 "StatisticsModule.cs"
                    double csharp2cuda_temp_2 = (values)[index];
#line 344 "StatisticsModule.cs"
                    double difference = __dsub_rn(csharp2cuda_temp_2, mean);
#line 345 "StatisticsModule.cs"
#line 345 "StatisticsModule.cs"
                    double* csharp2cuda_temp_3 = &(numerator);
#line 345 "StatisticsModule.cs"
                    double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 345 "StatisticsModule.cs"
                    double csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, __dmul_rn(__dmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 342 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 347 "StatisticsModule.cs"
#line 347 "StatisticsModule.cs"
        double* csharp2cuda_temp_6 = value;
#line 347 "StatisticsModule.cs"
        double csharp2cuda_temp_7 = __ddiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 349 "StatisticsModule.cs"
#line 349 "StatisticsModule.cs"
    double csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}