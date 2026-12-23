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

#line 301 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 198 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 618 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 206 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 348 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 446 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 183 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count);

#line 169 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count);

#line 59 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 269 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 328 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 589 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 216 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 142 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 576 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch);

#line 111 "StatisticsModule.cs"
__device__ int mathblocks_statistics_scale_exponent(float scale);

#line 126 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale);

#line 156 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale,
    float y_scale);

#line 66 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale);

#line 517 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 118 "StatisticsModule.cs"
__device__ float mathblocks_statistics_shift(float value, int exponent);

#line 244 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 369 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 254 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 279 "StatisticsModule.cs"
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

#line 546 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 301 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 307 "StatisticsModule.cs"
{
#line 308 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 309 "StatisticsModule.cs"
    {
#line 309 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 310 "StatisticsModule.cs"
            {
#line 311 "StatisticsModule.cs"
#line 311 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 312 "StatisticsModule.cs"
                {
#line 312 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 313 "StatisticsModule.cs"
                        {
#line 314 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 314 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 314 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 315 "StatisticsModule.cs"
#line 315 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 316 "StatisticsModule.cs"
#line 316 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 316 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 317 "StatisticsModule.cs"
#line 317 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 317 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 312 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 319 "StatisticsModule.cs"
#line 319 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 319 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 309 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 321 "StatisticsModule.cs"
#line 321 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 321 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 322 "StatisticsModule.cs"
    {
#line 322 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 323 "StatisticsModule.cs"
            {
#line 323 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 324 "StatisticsModule.cs"
#line 324 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 324 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 325 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 325 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 323 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 322 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 198 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 200 "StatisticsModule.cs"
{
#line 201 "StatisticsModule.cs"
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 202 "StatisticsModule.cs"
    return __fdiv_rn(covariance, denominator);
}

#line 618 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 624 "StatisticsModule.cs"
{
#line 625 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 626 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 626 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 626 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 626 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 627 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 627 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 627 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 627 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 627 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 628 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 629 "StatisticsModule.cs"
    {
#line 630 "StatisticsModule.cs"
#line 630 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 631 "StatisticsModule.cs"
#line 631 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 632 "StatisticsModule.cs"
#line 632 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 633 "StatisticsModule.cs"
#line 633 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 634 "StatisticsModule.cs"
#line 634 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 634 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 634 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 634 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 634 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 635 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 636 "StatisticsModule.cs"
#line 636 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 636 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 636 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 636 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 636 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 636 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 638 "StatisticsModule.cs"
    __syncthreads();
#line 639 "StatisticsModule.cs"
#line 639 "StatisticsModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 640 "StatisticsModule.cs"
        return;
    }
#line 642 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 642 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 642 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 642 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 642 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 642 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 643 "StatisticsModule.cs"
    float* csharp2cuda_temp_14;
#line 643 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 643 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 643 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 643 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 643 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 644 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 644 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 645 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 645 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 652 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 652 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 652 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
    }
    else
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
    }
#line 652 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 652 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
    {
#line 652 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 652 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
    }
    else
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
    }
#line 652 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 652 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 652 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_23;
#line 653 "StatisticsModule.cs"
    if (distance_parallel)
#line 654 "StatisticsModule.cs"
    {
#line 655 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 656 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 657 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 658 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 659 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 660 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 661 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 663 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
#line 664 "StatisticsModule.cs"
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
#line 665 "StatisticsModule.cs"
        {
#line 665 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 666 "StatisticsModule.cs"
                {
#line 667 "StatisticsModule.cs"
#line 667 "StatisticsModule.cs"
                    float* csharp2cuda_temp_26 = &((row_means)[row]);
                    (*(csharp2cuda_temp_26) = 0.0f);
#line 668 "StatisticsModule.cs"
                    {
#line 668 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 669 "StatisticsModule.cs"
                            {
#line 670 "StatisticsModule.cs"
                                float csharp2cuda_temp_28 = (a)[row];
#line 670 "StatisticsModule.cs"
                                float csharp2cuda_temp_29 = (a)[column];
#line 670 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_28, left_scale), __fmul_rn(csharp2cuda_temp_29, left_scale)));
#line 671 "StatisticsModule.cs"
#line 671 "StatisticsModule.cs"
                                float* csharp2cuda_temp_30 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_30) = distance);
#line 672 "StatisticsModule.cs"
#line 672 "StatisticsModule.cs"
                                float* csharp2cuda_temp_31 = &((row_means)[row]);
#line 672 "StatisticsModule.cs"
                                float csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                                (*(csharp2cuda_temp_31) = __fadd_rn(csharp2cuda_temp_32, distance));
#line 673 "StatisticsModule.cs"
#line 673 "StatisticsModule.cs"
                                float* csharp2cuda_temp_33 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 673 "StatisticsModule.cs"
                                float csharp2cuda_temp_34 = (b)[row];
#line 673 "StatisticsModule.cs"
                                float csharp2cuda_temp_35 = (b)[column];
                                (*(csharp2cuda_temp_33) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_34, right_scale), __fmul_rn(csharp2cuda_temp_35, right_scale))));
                            }
#line 668 "StatisticsModule.cs"
                            int* csharp2cuda_temp_27 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
                        }
                    }
#line 675 "StatisticsModule.cs"
#line 675 "StatisticsModule.cs"
                    float* csharp2cuda_temp_36 = &((row_means)[row]);
#line 675 "StatisticsModule.cs"
                    float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                    (*(csharp2cuda_temp_36) = __fdiv_rn(csharp2cuda_temp_37, ((float)(distance_count))));
                }
#line 665 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(row);
#line 665 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
            }
        }
#line 677 "StatisticsModule.cs"
        __syncthreads();
#line 678 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 679 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 680 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 681 "StatisticsModule.cs"
        {
#line 682 "StatisticsModule.cs"
            {
#line 682 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 683 "StatisticsModule.cs"
#line 683 "StatisticsModule.cs"
                    float* csharp2cuda_temp_39 = &(left_total);
#line 683 "StatisticsModule.cs"
                    float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 683 "StatisticsModule.cs"
                    float csharp2cuda_temp_41 = (left_distances)[index];
                    (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, csharp2cuda_temp_41));
#line 682 "StatisticsModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
                }
            }
#line 684 "StatisticsModule.cs"
#line 684 "StatisticsModule.cs"
            float* csharp2cuda_temp_42 = &(left_total);
#line 684 "StatisticsModule.cs"
            float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
            (*(csharp2cuda_temp_42) = __fdiv_rn(csharp2cuda_temp_43, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 685 "StatisticsModule.cs"
#line 685 "StatisticsModule.cs"
            float* csharp2cuda_temp_44 = &((output)->scalar_value);
            (*(csharp2cuda_temp_44) = left_total);
        }
#line 687 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 688 "StatisticsModule.cs"
        {
#line 689 "StatisticsModule.cs"
            {
#line 689 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 690 "StatisticsModule.cs"
#line 690 "StatisticsModule.cs"
                    float* csharp2cuda_temp_46 = &(right_total);
#line 690 "StatisticsModule.cs"
                    float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
#line 690 "StatisticsModule.cs"
                    float csharp2cuda_temp_48 = (right_distances)[index];
                    (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 689 "StatisticsModule.cs"
                    int* csharp2cuda_temp_45 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
                }
            }
#line 691 "StatisticsModule.cs"
#line 691 "StatisticsModule.cs"
            float* csharp2cuda_temp_49 = &(right_total);
#line 691 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
            (*(csharp2cuda_temp_49) = __fdiv_rn(csharp2cuda_temp_50, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 693 "StatisticsModule.cs"
        __syncthreads();
#line 694 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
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
#line 696 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 697 "StatisticsModule.cs"
#line 697 "StatisticsModule.cs"
                        float* csharp2cuda_temp_54 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 697 "StatisticsModule.cs"
                        float csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
#line 698 "StatisticsModule.cs"
                        float csharp2cuda_temp_56 = (row_means)[row];
#line 698 "StatisticsModule.cs"
                        float csharp2cuda_temp_57 = (row_means)[column];
                        (*(csharp2cuda_temp_54) = __fsub_rn(csharp2cuda_temp_55, __fsub_rn(__fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57), left_mean)));
#line 696 "StatisticsModule.cs"
                        int* csharp2cuda_temp_53 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                    }
                }
#line 695 "StatisticsModule.cs"
                int* csharp2cuda_temp_51 = &(row);
#line 695 "StatisticsModule.cs"
                int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
                (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
            }
        }
#line 699 "StatisticsModule.cs"
        __syncthreads();
#line 700 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
            float* csharp2cuda_temp_58 = &((output)->scalar_value);
            (*(csharp2cuda_temp_58) = right_total);
        }
#line 702 "StatisticsModule.cs"
        {
#line 702 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 703 "StatisticsModule.cs"
                {
#line 704 "StatisticsModule.cs"
#line 704 "StatisticsModule.cs"
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
                    (*(csharp2cuda_temp_61) = 0.0f);
#line 705 "StatisticsModule.cs"
                    {
#line 705 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 706 "StatisticsModule.cs"
#line 706 "StatisticsModule.cs"
                            float* csharp2cuda_temp_63 = &((row_means)[row]);
#line 706 "StatisticsModule.cs"
                            float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 706 "StatisticsModule.cs"
                            float csharp2cuda_temp_65 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 705 "StatisticsModule.cs"
                            int* csharp2cuda_temp_62 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
                        }
                    }
#line 707 "StatisticsModule.cs"
#line 707 "StatisticsModule.cs"
                    float* csharp2cuda_temp_66 = &((row_means)[row]);
#line 707 "StatisticsModule.cs"
                    float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
                    (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(distance_count))));
                }
#line 702 "StatisticsModule.cs"
                int* csharp2cuda_temp_59 = &(row);
#line 702 "StatisticsModule.cs"
                int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
                (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, blockDim.x));
            }
        }
#line 709 "StatisticsModule.cs"
        __syncthreads();
#line 710 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 711 "StatisticsModule.cs"
        {
#line 711 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 712 "StatisticsModule.cs"
                {
#line 712 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 713 "StatisticsModule.cs"
#line 713 "StatisticsModule.cs"
                        float* csharp2cuda_temp_71 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 713 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 714 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 714 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), right_mean)));
#line 712 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
                    }
                }
#line 711 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 711 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
            }
        }
#line 715 "StatisticsModule.cs"
        __syncthreads();
#line 716 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 717 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 718 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 719 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 720 "StatisticsModule.cs"
            {
#line 720 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 721 "StatisticsModule.cs"
#line 721 "StatisticsModule.cs"
                    float* csharp2cuda_temp_76 = &(covariance_moment);
#line 721 "StatisticsModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 721 "StatisticsModule.cs"
                    float csharp2cuda_temp_78 = (left_distances)[index];
#line 721 "StatisticsModule.cs"
                    float csharp2cuda_temp_79 = (right_distances)[index];
                    (*(csharp2cuda_temp_76) = __fadd_rn(csharp2cuda_temp_77, __fmul_rn(csharp2cuda_temp_78, csharp2cuda_temp_79)));
#line 720 "StatisticsModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
                }
            }
        }
#line 722 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 723 "StatisticsModule.cs"
            {
#line 723 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 724 "StatisticsModule.cs"
#line 724 "StatisticsModule.cs"
                    float* csharp2cuda_temp_81 = &(left_moment);
#line 724 "StatisticsModule.cs"
                    float csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 724 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = (left_distances)[index];
#line 724 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = (left_distances)[index];
                    (*(csharp2cuda_temp_81) = __fadd_rn(csharp2cuda_temp_82, __fmul_rn(csharp2cuda_temp_83, csharp2cuda_temp_84)));
#line 723 "StatisticsModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
                }
            }
        }
#line 725 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 726 "StatisticsModule.cs"
            {
#line 726 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 727 "StatisticsModule.cs"
#line 727 "StatisticsModule.cs"
                    float* csharp2cuda_temp_86 = &(right_moment);
#line 727 "StatisticsModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 727 "StatisticsModule.cs"
                    float csharp2cuda_temp_88 = (right_distances)[index];
#line 727 "StatisticsModule.cs"
                    float csharp2cuda_temp_89 = (right_distances)[index];
                    (*(csharp2cuda_temp_86) = __fadd_rn(csharp2cuda_temp_87, __fmul_rn(csharp2cuda_temp_88, csharp2cuda_temp_89)));
#line 726 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                }
            }
        }
#line 728 "StatisticsModule.cs"
        __syncthreads();
#line 729 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 730 "StatisticsModule.cs"
#line 730 "StatisticsModule.cs"
            float* csharp2cuda_temp_90 = &((scratch)[0]);
            (*(csharp2cuda_temp_90) = covariance_moment);
        }
#line 731 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 732 "StatisticsModule.cs"
#line 732 "StatisticsModule.cs"
            float* csharp2cuda_temp_91 = &((scratch)[1]);
            (*(csharp2cuda_temp_91) = left_moment);
        }
#line 733 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 734 "StatisticsModule.cs"
#line 734 "StatisticsModule.cs"
            float* csharp2cuda_temp_92 = &((scratch)[2]);
            (*(csharp2cuda_temp_92) = right_moment);
        }
#line 735 "StatisticsModule.cs"
        __syncthreads();
    }
#line 738 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 739 "StatisticsModule.cs"
    {
#line 740 "StatisticsModule.cs"
        switch (opcode)
        {
#line 742 "StatisticsModule.cs"
            case 0:
#line 743 "StatisticsModule.cs"
                {
#line 744 "StatisticsModule.cs"
                    int lag = 0;
#line 745 "StatisticsModule.cs"
#line 745 "StatisticsModule.cs"
                    float csharp2cuda_temp_93 = (second)->scalar_value;
#line 745 "StatisticsModule.cs"
                    int* csharp2cuda_temp_94 = &(lag);
#line 745 "StatisticsModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_positive_integer(csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 745 "StatisticsModule.cs"
                    bool csharp2cuda_temp_96;
#line 745 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_95))))
                    {
#line 745 "StatisticsModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 745 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = ((lag) >= (csharp2cuda_temp_97));
                    }
                    else
                    {
#line 745 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = true;
                    }
                    if (csharp2cuda_temp_96)
#line 746 "StatisticsModule.cs"
                    {
#line 747 "StatisticsModule.cs"
#line 747 "StatisticsModule.cs"
                        int* csharp2cuda_temp_98 = &((output)->valid);
                        (*(csharp2cuda_temp_98) = 0);
#line 748 "StatisticsModule.cs"
                        break;
                    }
#line 750 "StatisticsModule.cs"
                    int csharp2cuda_temp_99 = (first)->count;
#line 750 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_99, lag);
#line 751 "StatisticsModule.cs"
#line 751 "StatisticsModule.cs"
                    float* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 751 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
#line 752 "StatisticsModule.cs"
                    break;
                }
#line 754 "StatisticsModule.cs"
            case 1:
            case 18:
#line 756 "StatisticsModule.cs"
#line 758 "StatisticsModule.cs"
                int csharp2cuda_temp_102 = (first)->count;
#line 759 "StatisticsModule.cs"
                float csharp2cuda_temp_103 = (second)->scalar_value;
#line 761 "StatisticsModule.cs"
                float* csharp2cuda_temp_104 = &((output)->scalar_value);
#line 756 "StatisticsModule.cs"
                bool csharp2cuda_temp_105 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_102, csharp2cuda_temp_103, ((opcode) == (1)), csharp2cuda_temp_104);
                if ((!(csharp2cuda_temp_105)))
                {
#line 762 "StatisticsModule.cs"
#line 762 "StatisticsModule.cs"
                    int* csharp2cuda_temp_106 = &((output)->valid);
                    (*(csharp2cuda_temp_106) = 0);
                }
#line 763 "StatisticsModule.cs"
                break;
#line 764 "StatisticsModule.cs"
            case 2:
#line 765 "StatisticsModule.cs"
                {
#line 766 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 767 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 768 "StatisticsModule.cs"
#line 768 "StatisticsModule.cs"
                    bool csharp2cuda_temp_107 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_107)))
                    {
#line 769 "StatisticsModule.cs"
                        break;
                    }
#line 771 "StatisticsModule.cs"
#line 771 "StatisticsModule.cs"
                    bool csharp2cuda_temp_108;
#line 771 "StatisticsModule.cs"
                    if (((columns) > (0)))
                    {
#line 771 "StatisticsModule.cs"
                        bool csharp2cuda_temp_109;
#line 771 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
                        {
#line 771 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 771 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = true;
                        }
#line 771 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = csharp2cuda_temp_109;
                    }
                    else
                    {
#line 771 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = false;
                    }
                    if (csharp2cuda_temp_108)
#line 772 "StatisticsModule.cs"
                    {
#line 773 "StatisticsModule.cs"
#line 773 "StatisticsModule.cs"
                        int* csharp2cuda_temp_110 = &((output)->valid);
                        (*(csharp2cuda_temp_110) = 0);
#line 774 "StatisticsModule.cs"
                        break;
                    }
#line 776 "StatisticsModule.cs"
                    {
#line 776 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 777 "StatisticsModule.cs"
                            {
#line 778 "StatisticsModule.cs"
#line 778 "StatisticsModule.cs"
                                float* csharp2cuda_temp_112 = &((scratch)[column]);
                                (*(csharp2cuda_temp_112) = 0.0f);
#line 779 "StatisticsModule.cs"
                                {
#line 779 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 780 "StatisticsModule.cs"
#line 780 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_114 = &((scratch)[column]);
#line 780 "StatisticsModule.cs"
                                        float csharp2cuda_temp_115 = *(csharp2cuda_temp_114);
#line 780 "StatisticsModule.cs"
                                        float csharp2cuda_temp_116 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 780 "StatisticsModule.cs"
                                        float csharp2cuda_temp_117 = __fdiv_rn(csharp2cuda_temp_116, ((float)(rows)));
                                        (*(csharp2cuda_temp_114) = __fadd_rn(csharp2cuda_temp_115, csharp2cuda_temp_117));
#line 779 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_113 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                                    }
                                }
                            }
#line 776 "StatisticsModule.cs"
                            int* csharp2cuda_temp_111 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
                        }
                    }
#line 782 "StatisticsModule.cs"
                    {
#line 782 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 783 "StatisticsModule.cs"
                            {
#line 784 "StatisticsModule.cs"
                                {
#line 784 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 785 "StatisticsModule.cs"
                                        {
#line 786 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 787 "StatisticsModule.cs"
                                            {
#line 787 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 788 "StatisticsModule.cs"
                                                    {
#line 789 "StatisticsModule.cs"
#line 789 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_121 = &(sum);
#line 789 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_122 = *(csharp2cuda_temp_121);
#line 789 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_123 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 789 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_124 = (scratch)[left];
#line 790 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_125 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 790 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_126 = (scratch)[right];
                                                        (*(csharp2cuda_temp_121) = __fadd_rn(csharp2cuda_temp_122, __fmul_rn(__fsub_rn(csharp2cuda_temp_123, csharp2cuda_temp_124), __fsub_rn(csharp2cuda_temp_125, csharp2cuda_temp_126))));
                                                    }
#line 787 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_120 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_120));
                                                }
                                            }
#line 792 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 793 "StatisticsModule.cs"
#line 793 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_127 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_127) = covariance);
#line 794 "StatisticsModule.cs"
#line 794 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_128 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_128) = covariance);
#line 795 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 795 "StatisticsModule.cs"
#line 795 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_129 = &((output)->valid);
                                                (*(csharp2cuda_temp_129) = 0);
                                            }
                                        }
#line 784 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_119 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                                    }
                                }
                            }
#line 782 "StatisticsModule.cs"
                            int* csharp2cuda_temp_118 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
                        }
                    }
#line 798 "StatisticsModule.cs"
                    break;
                }
#line 800 "StatisticsModule.cs"
            case 3:
#line 801 "StatisticsModule.cs"
                {
#line 802 "StatisticsModule.cs"
                    int count = (first)->count;
#line 803 "StatisticsModule.cs"
#line 803 "StatisticsModule.cs"
                    bool csharp2cuda_temp_130;
#line 803 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 803 "StatisticsModule.cs"
                        int csharp2cuda_temp_131 = (second)->count;
#line 803 "StatisticsModule.cs"
                        csharp2cuda_temp_130 = ((count) != (csharp2cuda_temp_131));
                    }
                    else
                    {
#line 803 "StatisticsModule.cs"
                        csharp2cuda_temp_130 = true;
                    }
#line 803 "StatisticsModule.cs"
                    bool csharp2cuda_temp_132;
#line 803 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_130))
                    {
#line 803 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 803 "StatisticsModule.cs"
                        csharp2cuda_temp_132 = true;
                    }
                    if (csharp2cuda_temp_132)
#line 804 "StatisticsModule.cs"
                    {
#line 805 "StatisticsModule.cs"
#line 805 "StatisticsModule.cs"
                        int* csharp2cuda_temp_133 = &((output)->valid);
                        (*(csharp2cuda_temp_133) = 0);
#line 806 "StatisticsModule.cs"
                        break;
                    }
#line 808 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 809 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 810 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 811 "StatisticsModule.cs"
#line 811 "StatisticsModule.cs"
                    float* csharp2cuda_temp_134 = &(covariance_square);
#line 811 "StatisticsModule.cs"
                    float csharp2cuda_temp_135 = *(csharp2cuda_temp_134);
                    (*(csharp2cuda_temp_134) = __fdiv_rn(csharp2cuda_temp_135, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 812 "StatisticsModule.cs"
#line 812 "StatisticsModule.cs"
                    float* csharp2cuda_temp_136 = &(left_variance_square);
#line 812 "StatisticsModule.cs"
                    float csharp2cuda_temp_137 = *(csharp2cuda_temp_136);
                    (*(csharp2cuda_temp_136) = __fdiv_rn(csharp2cuda_temp_137, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 813 "StatisticsModule.cs"
#line 813 "StatisticsModule.cs"
                    float* csharp2cuda_temp_138 = &(right_variance_square);
#line 813 "StatisticsModule.cs"
                    float csharp2cuda_temp_139 = *(csharp2cuda_temp_138);
                    (*(csharp2cuda_temp_138) = __fdiv_rn(csharp2cuda_temp_139, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 814 "StatisticsModule.cs"
#line 814 "StatisticsModule.cs"
                    float* csharp2cuda_temp_140 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_140) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 816 "StatisticsModule.cs"
                    break;
                }
#line 818 "StatisticsModule.cs"
            case 4:
#line 819 "StatisticsModule.cs"
                {
#line 820 "StatisticsModule.cs"
#line 820 "StatisticsModule.cs"
                    int csharp2cuda_temp_141 = (second)->count;
#line 820 "StatisticsModule.cs"
                    bool csharp2cuda_temp_142 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_141, 1));
                    if ((!(csharp2cuda_temp_142)))
                    {
#line 821 "StatisticsModule.cs"
                        break;
                    }
#line 822 "StatisticsModule.cs"
                    {
#line 822 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 822 "StatisticsModule.cs"
                            int csharp2cuda_temp_144 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_144))))
                                break;
#line 823 "StatisticsModule.cs"
                            {
#line 824 "StatisticsModule.cs"
#line 824 "StatisticsModule.cs"
                                float csharp2cuda_temp_145 = (b)[index];
#line 824 "StatisticsModule.cs"
                                float csharp2cuda_temp_146 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_145) <= (csharp2cuda_temp_146)))
#line 825 "StatisticsModule.cs"
                                {
#line 826 "StatisticsModule.cs"
#line 826 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_147 = &((output)->valid);
                                    (*(csharp2cuda_temp_147) = 0);
#line 827 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 822 "StatisticsModule.cs"
                            int* csharp2cuda_temp_143 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                        }
                    }
#line 830 "StatisticsModule.cs"
                    {
#line 830 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 830 "StatisticsModule.cs"
                            bool csharp2cuda_temp_149 = (output)->valid;
#line 830 "StatisticsModule.cs"
                            bool csharp2cuda_temp_150;
#line 830 "StatisticsModule.cs"
                            if (csharp2cuda_temp_149)
                            {
#line 830 "StatisticsModule.cs"
                                int csharp2cuda_temp_151 = (output)->count;
#line 830 "StatisticsModule.cs"
                                csharp2cuda_temp_150 = ((index) < (csharp2cuda_temp_151));
                            }
                            else
                            {
#line 830 "StatisticsModule.cs"
                                csharp2cuda_temp_150 = false;
                            }
                            if (!(csharp2cuda_temp_150))
                                break;
#line 831 "StatisticsModule.cs"
#line 831 "StatisticsModule.cs"
                            float* csharp2cuda_temp_152 = &((result)[index]);
                            (*(csharp2cuda_temp_152) = 0.0f);
#line 830 "StatisticsModule.cs"
                            int* csharp2cuda_temp_148 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_148));
                        }
                    }
#line 832 "StatisticsModule.cs"
                    {
#line 832 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 832 "StatisticsModule.cs"
                            bool csharp2cuda_temp_154 = (output)->valid;
#line 832 "StatisticsModule.cs"
                            bool csharp2cuda_temp_155;
#line 832 "StatisticsModule.cs"
                            if (csharp2cuda_temp_154)
                            {
#line 832 "StatisticsModule.cs"
                                int csharp2cuda_temp_156 = (first)->count;
#line 832 "StatisticsModule.cs"
                                csharp2cuda_temp_155 = ((value_index) < (csharp2cuda_temp_156));
                            }
                            else
                            {
#line 832 "StatisticsModule.cs"
                                csharp2cuda_temp_155 = false;
                            }
                            if (!(csharp2cuda_temp_155))
                                break;
#line 833 "StatisticsModule.cs"
                            {
#line 834 "StatisticsModule.cs"
                                int lower = 0;
#line 835 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 836 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 837 "StatisticsModule.cs"
                                    {
#line 838 "StatisticsModule.cs"
                                        int csharp2cuda_temp_157 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 838 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_157);
#line 839 "StatisticsModule.cs"
#line 839 "StatisticsModule.cs"
                                        float csharp2cuda_temp_158 = (a)[value_index];
#line 839 "StatisticsModule.cs"
                                        float csharp2cuda_temp_159 = (b)[middle];
                                        if (((csharp2cuda_temp_158) <= (csharp2cuda_temp_159)))
                                        {
#line 840 "StatisticsModule.cs"
#line 840 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_160 = &(upper);
                                            (*(csharp2cuda_temp_160) = middle);
                                        }
                                        else
                                        {
#line 842 "StatisticsModule.cs"
#line 842 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_161 = &(lower);
                                            (*(csharp2cuda_temp_161) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 844 "StatisticsModule.cs"
#line 844 "StatisticsModule.cs"
                                float* csharp2cuda_temp_162 = &((result)[lower]);
#line 844 "StatisticsModule.cs"
                                float csharp2cuda_temp_163 = *(csharp2cuda_temp_162);
                                (*(csharp2cuda_temp_162) = __fadd_rn(csharp2cuda_temp_163, 1.0f));
                            }
#line 832 "StatisticsModule.cs"
                            int* csharp2cuda_temp_153 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_153));
                        }
                    }
#line 846 "StatisticsModule.cs"
                    break;
                }
#line 848 "StatisticsModule.cs"
            case 5:
#line 849 "StatisticsModule.cs"
                {
#line 850 "StatisticsModule.cs"
#line 850 "StatisticsModule.cs"
                    int csharp2cuda_temp_164 = (first)->count;
#line 850 "StatisticsModule.cs"
                    bool csharp2cuda_temp_165;
#line 850 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_164) <= (0))))
                    {
#line 850 "StatisticsModule.cs"
                        csharp2cuda_temp_165 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 850 "StatisticsModule.cs"
                        csharp2cuda_temp_165 = true;
                    }
                    if (csharp2cuda_temp_165)
#line 851 "StatisticsModule.cs"
                    {
#line 852 "StatisticsModule.cs"
#line 852 "StatisticsModule.cs"
                        int* csharp2cuda_temp_166 = &((output)->valid);
                        (*(csharp2cuda_temp_166) = 0);
#line 853 "StatisticsModule.cs"
                        break;
                    }
#line 855 "StatisticsModule.cs"
#line 855 "StatisticsModule.cs"
                    int csharp2cuda_temp_167 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_167, scratch, false);
#line 856 "StatisticsModule.cs"
#line 856 "StatisticsModule.cs"
                    float* csharp2cuda_temp_168 = &((output)->scalar_value);
#line 857 "StatisticsModule.cs"
                    int csharp2cuda_temp_169 = (first)->count;
#line 857 "StatisticsModule.cs"
                    float csharp2cuda_temp_170 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_169, 0.75f);
#line 858 "StatisticsModule.cs"
                    int csharp2cuda_temp_171 = (first)->count;
#line 858 "StatisticsModule.cs"
                    float csharp2cuda_temp_172 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_171, 0.25f);
                    (*(csharp2cuda_temp_168) = __fsub_rn(csharp2cuda_temp_170, csharp2cuda_temp_172));
#line 859 "StatisticsModule.cs"
                    break;
                }
#line 861 "StatisticsModule.cs"
            case 6:
#line 862 "StatisticsModule.cs"
                {
#line 863 "StatisticsModule.cs"
#line 863 "StatisticsModule.cs"
                    int csharp2cuda_temp_173 = (first)->count;
#line 863 "StatisticsModule.cs"
                    int csharp2cuda_temp_174 = (second)->count;
#line 863 "StatisticsModule.cs"
                    bool csharp2cuda_temp_175;
#line 863 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_173) != (csharp2cuda_temp_174))))
                    {
#line 863 "StatisticsModule.cs"
                        int csharp2cuda_temp_176 = (first)->count;
#line 863 "StatisticsModule.cs"
                        bool csharp2cuda_temp_177;
#line 863 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_176) > (24)))
                        {
#line 863 "StatisticsModule.cs"
                            csharp2cuda_temp_177 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 863 "StatisticsModule.cs"
                            csharp2cuda_temp_177 = false;
                        }
#line 863 "StatisticsModule.cs"
                        csharp2cuda_temp_175 = csharp2cuda_temp_177;
                    }
                    else
                    {
#line 863 "StatisticsModule.cs"
                        csharp2cuda_temp_175 = true;
                    }
                    if (csharp2cuda_temp_175)
#line 864 "StatisticsModule.cs"
                    {
#line 865 "StatisticsModule.cs"
#line 865 "StatisticsModule.cs"
                        int* csharp2cuda_temp_178 = &((output)->valid);
                        (*(csharp2cuda_temp_178) = 0);
#line 866 "StatisticsModule.cs"
                        break;
                    }
#line 868 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 869 "StatisticsModule.cs"
                    {
#line 869 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 869 "StatisticsModule.cs"
                            int csharp2cuda_temp_180 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_180))))
                                break;
#line 870 "StatisticsModule.cs"
#line 870 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_181 = &(finite_operands);
#line 870 "StatisticsModule.cs"
                            bool csharp2cuda_temp_182;
#line 870 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 870 "StatisticsModule.cs"
                                float csharp2cuda_temp_183 = (a)[index];
#line 870 "StatisticsModule.cs"
                                csharp2cuda_temp_182 = isfinite(csharp2cuda_temp_183);
                            }
                            else
                            {
#line 870 "StatisticsModule.cs"
                                csharp2cuda_temp_182 = false;
                            }
#line 870 "StatisticsModule.cs"
                            bool csharp2cuda_temp_184;
#line 870 "StatisticsModule.cs"
                            if (csharp2cuda_temp_182)
                            {
#line 870 "StatisticsModule.cs"
                                float csharp2cuda_temp_185 = (b)[index];
#line 870 "StatisticsModule.cs"
                                csharp2cuda_temp_184 = isfinite(csharp2cuda_temp_185);
                            }
                            else
                            {
#line 870 "StatisticsModule.cs"
                                csharp2cuda_temp_184 = false;
                            }
                            (*(csharp2cuda_temp_181) = csharp2cuda_temp_184);
#line 869 "StatisticsModule.cs"
                            int* csharp2cuda_temp_179 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_179));
                        }
                    }
#line 871 "StatisticsModule.cs"
#line 871 "StatisticsModule.cs"
                    bool csharp2cuda_temp_186;
#line 871 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 872 "StatisticsModule.cs"
                        int csharp2cuda_temp_187 = (first)->count;
#line 872 "StatisticsModule.cs"
                        float* csharp2cuda_temp_188 = &((output)->scalar_value);
#line 872 "StatisticsModule.cs"
                        bool csharp2cuda_temp_189 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_187, scratch, 1, csharp2cuda_temp_188);
#line 871 "StatisticsModule.cs"
                        csharp2cuda_temp_186 = (!(csharp2cuda_temp_189));
                    }
                    else
                    {
#line 871 "StatisticsModule.cs"
                        csharp2cuda_temp_186 = true;
                    }
                    if (csharp2cuda_temp_186)
                    {
#line 873 "StatisticsModule.cs"
#line 873 "StatisticsModule.cs"
                        int* csharp2cuda_temp_190 = &((output)->valid);
                        (*(csharp2cuda_temp_190) = 0);
                    }
#line 874 "StatisticsModule.cs"
                    break;
                }
#line 876 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 882 "StatisticsModule.cs"
                {
#line 883 "StatisticsModule.cs"
#line 883 "StatisticsModule.cs"
                    int csharp2cuda_temp_191 = (first)->count;
#line 883 "StatisticsModule.cs"
                    bool csharp2cuda_temp_192;
#line 883 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_191) <= (0))))
                    {
#line 883 "StatisticsModule.cs"
                        int csharp2cuda_temp_193 = (first)->count;
#line 883 "StatisticsModule.cs"
                        int csharp2cuda_temp_194 = (second)->count;
#line 883 "StatisticsModule.cs"
                        csharp2cuda_temp_192 = ((csharp2cuda_temp_193) != (csharp2cuda_temp_194));
                    }
                    else
                    {
#line 883 "StatisticsModule.cs"
                        csharp2cuda_temp_192 = true;
                    }
                    if (csharp2cuda_temp_192)
#line 884 "StatisticsModule.cs"
                    {
#line 885 "StatisticsModule.cs"
#line 885 "StatisticsModule.cs"
                        int* csharp2cuda_temp_195 = &((output)->valid);
                        (*(csharp2cuda_temp_195) = 0);
#line 886 "StatisticsModule.cs"
                        break;
                    }
#line 888 "StatisticsModule.cs"
#line 888 "StatisticsModule.cs"
                    bool csharp2cuda_temp_196;
#line 888 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 888 "StatisticsModule.cs"
                        csharp2cuda_temp_196 = ((opcode) == (20));
                    }
                    else
                    {
#line 888 "StatisticsModule.cs"
                        csharp2cuda_temp_196 = true;
                    }
                    if (csharp2cuda_temp_196)
#line 889 "StatisticsModule.cs"
                    {
#line 890 "StatisticsModule.cs"
                        int csharp2cuda_temp_197 = (first)->count;
#line 890 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_197);
#line 891 "StatisticsModule.cs"
#line 891 "StatisticsModule.cs"
                        float* csharp2cuda_temp_198 = &((output)->scalar_value);
#line 891 "StatisticsModule.cs"
                        float csharp2cuda_temp_199;
#line 891 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 891 "StatisticsModule.cs"
                            csharp2cuda_temp_199 = covariance;
                        }
                        else
                        {
#line 893 "StatisticsModule.cs"
                            int csharp2cuda_temp_200 = (first)->count;
#line 893 "StatisticsModule.cs"
                            int csharp2cuda_temp_201 = (first)->count;
#line 891 "StatisticsModule.cs"
                            csharp2cuda_temp_199 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_200))), __fsub_rn(((float)(csharp2cuda_temp_201)), 1.0f));
                        }
                        (*(csharp2cuda_temp_198) = csharp2cuda_temp_199);
                    }
                    else
                    {
#line 895 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 896 "StatisticsModule.cs"
                        {
#line 897 "StatisticsModule.cs"
#line 897 "StatisticsModule.cs"
                            float* csharp2cuda_temp_202 = &((output)->scalar_value);
#line 897 "StatisticsModule.cs"
                            int csharp2cuda_temp_203 = (first)->count;
#line 897 "StatisticsModule.cs"
                            float csharp2cuda_temp_204 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_203);
                            (*(csharp2cuda_temp_202) = csharp2cuda_temp_204);
                        }
                        else
                        {
#line 899 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 900 "StatisticsModule.cs"
                            {
#line 901 "StatisticsModule.cs"
#line 901 "StatisticsModule.cs"
                                float* csharp2cuda_temp_205 = &((output)->scalar_value);
#line 901 "StatisticsModule.cs"
                                int csharp2cuda_temp_206 = (first)->count;
#line 901 "StatisticsModule.cs"
                                float csharp2cuda_temp_207 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_206);
                                (*(csharp2cuda_temp_205) = csharp2cuda_temp_207);
                            }
                            else
#line 904 "StatisticsModule.cs"
                            {
#line 905 "StatisticsModule.cs"
                                int csharp2cuda_temp_208 = (first)->count;
#line 905 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_208);
#line 906 "StatisticsModule.cs"
#line 906 "StatisticsModule.cs"
                                float* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 906 "StatisticsModule.cs"
                                float csharp2cuda_temp_210;
#line 906 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 906 "StatisticsModule.cs"
                                    csharp2cuda_temp_210 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 906 "StatisticsModule.cs"
                                    csharp2cuda_temp_210 = correlation;
                                }
                                (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
                            }
                        }
                    }
#line 908 "StatisticsModule.cs"
                    break;
                }
#line 910 "StatisticsModule.cs"
            case 10:
#line 911 "StatisticsModule.cs"
                {
#line 912 "StatisticsModule.cs"
#line 912 "StatisticsModule.cs"
                    int csharp2cuda_temp_211 = (first)->count;
#line 912 "StatisticsModule.cs"
                    bool csharp2cuda_temp_212;
#line 912 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_211) <= (0))))
                    {
#line 912 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 912 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = true;
                    }
                    if (csharp2cuda_temp_212)
#line 913 "StatisticsModule.cs"
                    {
#line 914 "StatisticsModule.cs"
#line 914 "StatisticsModule.cs"
                        int* csharp2cuda_temp_213 = &((output)->valid);
                        (*(csharp2cuda_temp_213) = 0);
#line 915 "StatisticsModule.cs"
                        break;
                    }
#line 917 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 918 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 918 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_214);
#line 919 "StatisticsModule.cs"
#line 919 "StatisticsModule.cs"
                    int csharp2cuda_temp_215 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_215, sorted, false);
#line 920 "StatisticsModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 920 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_216, 0.5f);
#line 921 "StatisticsModule.cs"
                    {
#line 921 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 921 "StatisticsModule.cs"
                            int csharp2cuda_temp_218 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_218))))
                                break;
#line 922 "StatisticsModule.cs"
#line 922 "StatisticsModule.cs"
                            float* csharp2cuda_temp_219 = &((deviations)[index]);
#line 922 "StatisticsModule.cs"
                            float csharp2cuda_temp_220 = (a)[index];
                            (*(csharp2cuda_temp_219) = fabsf(__fsub_rn(csharp2cuda_temp_220, median)));
#line 921 "StatisticsModule.cs"
                            int* csharp2cuda_temp_217 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                        }
                    }
#line 923 "StatisticsModule.cs"
#line 923 "StatisticsModule.cs"
                    int csharp2cuda_temp_221 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_221, sorted, false);
#line 924 "StatisticsModule.cs"
#line 924 "StatisticsModule.cs"
                    float* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 924 "StatisticsModule.cs"
                    int csharp2cuda_temp_223 = (first)->count;
#line 924 "StatisticsModule.cs"
                    float csharp2cuda_temp_224 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_223, 0.5f);
                    (*(csharp2cuda_temp_222) = csharp2cuda_temp_224);
#line 925 "StatisticsModule.cs"
                    break;
                }
#line 927 "StatisticsModule.cs"
            case 13:
            case 14:
#line 929 "StatisticsModule.cs"
#line 931 "StatisticsModule.cs"
                int csharp2cuda_temp_225 = (first)->count;
#line 933 "StatisticsModule.cs"
                float* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 929 "StatisticsModule.cs"
                bool csharp2cuda_temp_227 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_225, ((opcode) == (13)), csharp2cuda_temp_226);
                if ((!(csharp2cuda_temp_227)))
                {
#line 934 "StatisticsModule.cs"
#line 934 "StatisticsModule.cs"
                    int* csharp2cuda_temp_228 = &((output)->valid);
                    (*(csharp2cuda_temp_228) = 0);
                }
#line 935 "StatisticsModule.cs"
                break;
#line 936 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 940 "StatisticsModule.cs"
                {
#line 941 "StatisticsModule.cs"
#line 941 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
                    if (((csharp2cuda_temp_229) <= (0)))
#line 942 "StatisticsModule.cs"
                    {
#line 943 "StatisticsModule.cs"
#line 943 "StatisticsModule.cs"
                        int* csharp2cuda_temp_230 = &((output)->valid);
                        (*(csharp2cuda_temp_230) = 0);
#line 944 "StatisticsModule.cs"
                        break;
                    }
#line 946 "StatisticsModule.cs"
#line 946 "StatisticsModule.cs"
                    bool csharp2cuda_temp_231;
#line 946 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_231 = ((opcode) == (21));
                    }
                    else
                    {
#line 946 "StatisticsModule.cs"
                        csharp2cuda_temp_231 = true;
                    }
                    if (csharp2cuda_temp_231)
#line 947 "StatisticsModule.cs"
                    {
#line 948 "StatisticsModule.cs"
#line 948 "StatisticsModule.cs"
                        float* csharp2cuda_temp_232 = &((output)->scalar_value);
#line 948 "StatisticsModule.cs"
                        int csharp2cuda_temp_233 = (first)->count;
#line 948 "StatisticsModule.cs"
                        float csharp2cuda_temp_234 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_233, ((opcode) == (21)));
                        (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
#line 949 "StatisticsModule.cs"
                        break;
                    }
#line 951 "StatisticsModule.cs"
#line 951 "StatisticsModule.cs"
                    float* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 951 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 951 "StatisticsModule.cs"
                    float csharp2cuda_temp_237 = mathblocks_statistics_variance(a, csharp2cuda_temp_236, ((opcode) == (22)));
                    (*(csharp2cuda_temp_235) = csharp2cuda_temp_237);
#line 952 "StatisticsModule.cs"
                    break;
                }
#line 954 "StatisticsModule.cs"
            case 17:
#line 955 "StatisticsModule.cs"
                {
#line 956 "StatisticsModule.cs"
#line 956 "StatisticsModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
#line 956 "StatisticsModule.cs"
                    bool csharp2cuda_temp_239;
#line 956 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_238) <= (0))))
                    {
#line 956 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 956 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = true;
                    }
                    if (csharp2cuda_temp_239)
#line 957 "StatisticsModule.cs"
                    {
#line 958 "StatisticsModule.cs"
#line 958 "StatisticsModule.cs"
                        int* csharp2cuda_temp_240 = &((output)->valid);
                        (*(csharp2cuda_temp_240) = 0);
#line 959 "StatisticsModule.cs"
                        break;
                    }
#line 961 "StatisticsModule.cs"
#line 961 "StatisticsModule.cs"
                    float* csharp2cuda_temp_241 = &((output)->scalar_value);
#line 961 "StatisticsModule.cs"
                    int csharp2cuda_temp_242 = (first)->count;
#line 961 "StatisticsModule.cs"
                    float csharp2cuda_temp_243 = mathblocks_statistics_pseudomedian(a, csharp2cuda_temp_242, scratch);
                    (*(csharp2cuda_temp_241) = csharp2cuda_temp_243);
#line 962 "StatisticsModule.cs"
                    break;
                }
#line 964 "StatisticsModule.cs"
            case 19:
#line 965 "StatisticsModule.cs"
#line 965 "StatisticsModule.cs"
                float* csharp2cuda_temp_244 = &((output)->scalar_value);
#line 965 "StatisticsModule.cs"
                int csharp2cuda_temp_245 = (first)->count;
                (*(csharp2cuda_temp_244) = mathblocks_root_mean_square(a, csharp2cuda_temp_245));
#line 966 "StatisticsModule.cs"
                break;
#line 967 "StatisticsModule.cs"
            case 23:
#line 968 "StatisticsModule.cs"
                {
#line 969 "StatisticsModule.cs"
#line 969 "StatisticsModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 969 "StatisticsModule.cs"
                    bool csharp2cuda_temp_247;
#line 969 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_246) <= (0))))
                    {
#line 969 "StatisticsModule.cs"
                        int csharp2cuda_temp_248 = (first)->count;
#line 969 "StatisticsModule.cs"
                        int csharp2cuda_temp_249 = (second)->count;
#line 969 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = ((csharp2cuda_temp_248) != (csharp2cuda_temp_249));
                    }
                    else
                    {
#line 969 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = true;
                    }
#line 969 "StatisticsModule.cs"
                    bool csharp2cuda_temp_250;
#line 969 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_247))
                    {
#line 969 "StatisticsModule.cs"
                        csharp2cuda_temp_250 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 969 "StatisticsModule.cs"
                        csharp2cuda_temp_250 = true;
                    }
                    if (csharp2cuda_temp_250)
#line 970 "StatisticsModule.cs"
                    {
#line 971 "StatisticsModule.cs"
#line 971 "StatisticsModule.cs"
                        int* csharp2cuda_temp_251 = &((output)->valid);
                        (*(csharp2cuda_temp_251) = 0);
#line 972 "StatisticsModule.cs"
                        break;
                    }
#line 975 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 976 "StatisticsModule.cs"
                    int csharp2cuda_temp_252 = (first)->count;
#line 976 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_252);
#line 977 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (first)->count;
#line 977 "StatisticsModule.cs"
                    int* order = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_253))));
#line 978 "StatisticsModule.cs"
#line 978 "StatisticsModule.cs"
                    int csharp2cuda_temp_254 = (first)->count;
#line 978 "StatisticsModule.cs"
                    int csharp2cuda_temp_255 = (first)->count;
                    mathblocks_statistics_sorted_ranks(a, csharp2cuda_temp_254, left_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_255));
#line 979 "StatisticsModule.cs"
#line 979 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 979 "StatisticsModule.cs"
                    int csharp2cuda_temp_257 = (first)->count;
                    mathblocks_statistics_sorted_ranks(b, csharp2cuda_temp_256, right_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_257));
#line 980 "StatisticsModule.cs"
#line 980 "StatisticsModule.cs"
                    float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 983 "StatisticsModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
#line 980 "StatisticsModule.cs"
                    float csharp2cuda_temp_260 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_259);
                    (*(csharp2cuda_temp_258) = csharp2cuda_temp_260);
#line 984 "StatisticsModule.cs"
                    break;
                }
#line 986 "StatisticsModule.cs"
            case 24:
#line 987 "StatisticsModule.cs"
                {
#line 988 "StatisticsModule.cs"
#line 988 "StatisticsModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
#line 988 "StatisticsModule.cs"
                    int csharp2cuda_temp_262 = (second)->count;
#line 988 "StatisticsModule.cs"
                    bool csharp2cuda_temp_263;
#line 988 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_261) != (csharp2cuda_temp_262))))
                    {
#line 988 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 988 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = true;
                    }
                    if (csharp2cuda_temp_263)
#line 989 "StatisticsModule.cs"
                    {
#line 990 "StatisticsModule.cs"
#line 990 "StatisticsModule.cs"
                        int* csharp2cuda_temp_264 = &((output)->valid);
                        (*(csharp2cuda_temp_264) = 0);
#line 991 "StatisticsModule.cs"
                        break;
                    }
#line 993 "StatisticsModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 993 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_265, scratch);
#line 994 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 995 "StatisticsModule.cs"
#line 995 "StatisticsModule.cs"
                        int* csharp2cuda_temp_266 = &((output)->valid);
                        (*(csharp2cuda_temp_266) = 0);
                    }
                    else
                    {
#line 997 "StatisticsModule.cs"
#line 997 "StatisticsModule.cs"
                        float* csharp2cuda_temp_267 = &((output)->scalar_value);
#line 997 "StatisticsModule.cs"
                        float csharp2cuda_temp_268 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
                    }
#line 998 "StatisticsModule.cs"
                    break;
                }
#line 1000 "StatisticsModule.cs"
            case 25:
            case 26:
#line 1002 "StatisticsModule.cs"
#line 1002 "StatisticsModule.cs"
                int csharp2cuda_temp_269 = (first)->count;
#line 1002 "StatisticsModule.cs"
                int csharp2cuda_temp_270 = (second)->count;
#line 1002 "StatisticsModule.cs"
                bool csharp2cuda_temp_271;
#line 1002 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_269) != (csharp2cuda_temp_270))))
                {
#line 1006 "StatisticsModule.cs"
                    int csharp2cuda_temp_272 = (first)->count;
#line 1007 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (second)->count;
#line 1009 "StatisticsModule.cs"
                    float* csharp2cuda_temp_274 = &((output)->scalar_value);
#line 1003 "StatisticsModule.cs"
                    bool csharp2cuda_temp_275 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_272, csharp2cuda_temp_273, ((opcode) == (26)), csharp2cuda_temp_274);
#line 1002 "StatisticsModule.cs"
                    csharp2cuda_temp_271 = (!(csharp2cuda_temp_275));
                }
                else
                {
#line 1002 "StatisticsModule.cs"
                    csharp2cuda_temp_271 = true;
                }
                if (csharp2cuda_temp_271)
                {
#line 1010 "StatisticsModule.cs"
#line 1010 "StatisticsModule.cs"
                    int* csharp2cuda_temp_276 = &((output)->valid);
                    (*(csharp2cuda_temp_276) = 0);
                }
#line 1011 "StatisticsModule.cs"
                break;
        }
#line 1013 "StatisticsModule.cs"
#line 1013 "StatisticsModule.cs"
        bool csharp2cuda_temp_277 = (output)->valid;
#line 1013 "StatisticsModule.cs"
        bool csharp2cuda_temp_278;
#line 1013 "StatisticsModule.cs"
        if (csharp2cuda_temp_277)
        {
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_278 = ((opcode) != (2));
        }
        else
        {
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_278 = false;
        }
#line 1013 "StatisticsModule.cs"
        bool csharp2cuda_temp_279;
#line 1013 "StatisticsModule.cs"
        if (csharp2cuda_temp_278)
        {
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_279 = ((opcode) != (4));
        }
        else
        {
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_279 = false;
        }
#line 1013 "StatisticsModule.cs"
        bool csharp2cuda_temp_280;
#line 1013 "StatisticsModule.cs"
        if (csharp2cuda_temp_279)
        {
#line 1013 "StatisticsModule.cs"
            float csharp2cuda_temp_281 = (output)->scalar_value;
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_280 = (!(isfinite(csharp2cuda_temp_281)));
        }
        else
        {
#line 1013 "StatisticsModule.cs"
            csharp2cuda_temp_280 = false;
        }
        if (csharp2cuda_temp_280)
        {
#line 1014 "StatisticsModule.cs"
#line 1014 "StatisticsModule.cs"
            int* csharp2cuda_temp_282 = &((output)->valid);
            (*(csharp2cuda_temp_282) = 0);
        }
    }
}

#line 206 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 211 "StatisticsModule.cs"
{
#line 212 "StatisticsModule.cs"
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
#line 213 "StatisticsModule.cs"
#line 213 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = __fdiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_0);
}

#line 348 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 350 "StatisticsModule.cs"
{
#line 351 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 352 "StatisticsModule.cs"
    int run_start = 0;
#line 353 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 354 "StatisticsModule.cs"
    {
#line 354 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 355 "StatisticsModule.cs"
            {
#line 356 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 357 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 358 "StatisticsModule.cs"
                {
#line 359 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 360 "StatisticsModule.cs"
#line 360 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 360 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 360 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 361 "StatisticsModule.cs"
#line 361 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 362 "StatisticsModule.cs"
#line 362 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 354 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 365 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 366 "StatisticsModule.cs"
#line 366 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 446 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 454 "StatisticsModule.cs"
{
#line 455 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 456 "StatisticsModule.cs"
    {
#line 457 "StatisticsModule.cs"
#line 457 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 458 "StatisticsModule.cs"
        return false;
    }
#line 460 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 461 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 462 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 463 "StatisticsModule.cs"
    float* csharp2cuda_temp_1;
#line 463 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 463 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(second_half));
    }
    else
    {
#line 463 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(first_half));
    }
#line 463 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_1;
#line 464 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 466 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 467 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 468 "StatisticsModule.cs"
    int x_run_start = 0;
#line 469 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 470 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 471 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 472 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 473 "StatisticsModule.cs"
#line 473 "StatisticsModule.cs"
    float* csharp2cuda_temp_2 = &((y_values)[0]);
    (*(csharp2cuda_temp_2) = y_joint_value);
#line 474 "StatisticsModule.cs"
    {
#line 474 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 475 "StatisticsModule.cs"
            {
#line 476 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 477 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 478 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 479 "StatisticsModule.cs"
#line 479 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_4) = current_y);
#line 480 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 481 "StatisticsModule.cs"
                {
#line 482 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 483 "StatisticsModule.cs"
#line 483 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_5 = &(left_group_pairs);
#line 483 "StatisticsModule.cs"
                    long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 483 "StatisticsModule.cs"
                    long long csharp2cuda_temp_7 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_5) = csharp2cuda_i64_add(csharp2cuda_temp_6, csharp2cuda_temp_7));
#line 484 "StatisticsModule.cs"
#line 484 "StatisticsModule.cs"
                    int* csharp2cuda_temp_8 = &(x_run_start);
                    (*(csharp2cuda_temp_8) = index);
#line 485 "StatisticsModule.cs"
#line 485 "StatisticsModule.cs"
                    float* csharp2cuda_temp_9 = &(x_run_value);
                    (*(csharp2cuda_temp_9) = current_x);
#line 486 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 487 "StatisticsModule.cs"
#line 487 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_10 = &(joint_ties);
#line 487 "StatisticsModule.cs"
                    long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 487 "StatisticsModule.cs"
                    long long csharp2cuda_temp_12 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, csharp2cuda_temp_12));
#line 488 "StatisticsModule.cs"
#line 488 "StatisticsModule.cs"
                    int* csharp2cuda_temp_13 = &(joint_run_start);
                    (*(csharp2cuda_temp_13) = index);
#line 489 "StatisticsModule.cs"
#line 489 "StatisticsModule.cs"
                    float* csharp2cuda_temp_14 = &(y_joint_value);
                    (*(csharp2cuda_temp_14) = current_y);
                }
                else
                {
#line 491 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 492 "StatisticsModule.cs"
                    {
#line 493 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 494 "StatisticsModule.cs"
#line 494 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_15 = &(joint_ties);
#line 494 "StatisticsModule.cs"
                        long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 494 "StatisticsModule.cs"
                        long long csharp2cuda_temp_17 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, csharp2cuda_temp_17));
#line 495 "StatisticsModule.cs"
#line 495 "StatisticsModule.cs"
                        int* csharp2cuda_temp_18 = &(joint_run_start);
                        (*(csharp2cuda_temp_18) = index);
#line 496 "StatisticsModule.cs"
#line 496 "StatisticsModule.cs"
                        float* csharp2cuda_temp_19 = &(y_joint_value);
                        (*(csharp2cuda_temp_19) = current_y);
                    }
                }
            }
#line 474 "StatisticsModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 499 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 500 "StatisticsModule.cs"
#line 500 "StatisticsModule.cs"
    long long* csharp2cuda_temp_20 = &(left_group_pairs);
#line 500 "StatisticsModule.cs"
    long long csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 500 "StatisticsModule.cs"
    long long csharp2cuda_temp_22 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_20) = csharp2cuda_i64_add(csharp2cuda_temp_21, csharp2cuda_temp_22));
#line 501 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 502 "StatisticsModule.cs"
#line 502 "StatisticsModule.cs"
    long long* csharp2cuda_temp_23 = &(joint_ties);
#line 502 "StatisticsModule.cs"
    long long csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
#line 502 "StatisticsModule.cs"
    long long csharp2cuda_temp_25 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_23) = csharp2cuda_i64_add(csharp2cuda_temp_24, csharp2cuda_temp_25));
#line 503 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 505 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 506 "StatisticsModule.cs"
    long long* csharp2cuda_temp_26 = &(discordant);
#line 506 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_26);
#line 507 "StatisticsModule.cs"
    long long csharp2cuda_temp_27 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 507 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_27, joint_ties);
#line 508 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 509 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 510 "StatisticsModule.cs"
#line 510 "StatisticsModule.cs"
    float* csharp2cuda_temp_28 = value;
#line 510 "StatisticsModule.cs"
    float csharp2cuda_temp_29 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 514 "StatisticsModule.cs"
#line 514 "StatisticsModule.cs"
    float csharp2cuda_temp_30 = *(value);
    return isfinite(csharp2cuda_temp_30);
}

#line 183 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count)
#line 188 "StatisticsModule.cs"
{
#line 189 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 190 "StatisticsModule.cs"
    float y_scale = mathblocks_square_values_scale(y, count, 47);
#line 191 "StatisticsModule.cs"
    float slope = mathblocks_statistics_scaled_slope(x, y, count, x_scale, y_scale);
#line 192 "StatisticsModule.cs"
    float x_mean = __fdiv_rn(mathblocks_scaled_sum(x, count, x_scale), ((float)(count)));
#line 193 "StatisticsModule.cs"
    float y_mean = __fdiv_rn(mathblocks_scaled_sum(y, count, y_scale), ((float)(count)));
#line 194 "StatisticsModule.cs"
    return mathblocks_statistics_shift(__fsub_rn(y_mean, __fmul_rn(slope, x_mean)), csharp2cuda_i32_neg(mathblocks_statistics_scale_exponent(y_scale)));
}

#line 169 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 174 "StatisticsModule.cs"
{
#line 175 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 176 "StatisticsModule.cs"
    float y_scale = mathblocks_square_values_scale(y, count, 47);
#line 177 "StatisticsModule.cs"
#line 178 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(x, y, count, x_scale, y_scale);
#line 178 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(x, count, x_scale);
#line 178 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
    return mathblocks_statistics_shift(csharp2cuda_temp_2, csharp2cuda_i32_sub(mathblocks_statistics_scale_exponent(x_scale), mathblocks_statistics_scale_exponent(y_scale)));
}

#line 59 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 61 "StatisticsModule.cs"
{
#line 62 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
}

#line 269 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 271 "StatisticsModule.cs"
{
#line 272 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 273 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 328 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 335 "StatisticsModule.cs"
{
#line 336 "StatisticsModule.cs"
    int order = 0;
#line 337 "StatisticsModule.cs"
#line 337 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 337 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 338 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 338 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 337 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 337 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 339 "StatisticsModule.cs"
        return false;
    }
#line 340 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 340 "StatisticsModule.cs"
    if (central)
    {
#line 340 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 340 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 340 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 341 "StatisticsModule.cs"
    float sum = 0.0f;
#line 342 "StatisticsModule.cs"
    {
#line 342 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 343 "StatisticsModule.cs"
#line 343 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 343 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 343 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 342 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 344 "StatisticsModule.cs"
#line 344 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 344 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 345 "StatisticsModule.cs"
#line 345 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 589 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 595 "StatisticsModule.cs"
{
#line 596 "StatisticsModule.cs"
    int slope_count = 0;
#line 597 "StatisticsModule.cs"
    {
#line 597 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 598 "StatisticsModule.cs"
            {
#line 599 "StatisticsModule.cs"
                {
#line 599 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 600 "StatisticsModule.cs"
                        {
#line 601 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 601 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 601 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 603 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 604 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 605 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 606 "StatisticsModule.cs"
                            {
#line 607 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 607 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 607 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 608 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 609 "StatisticsModule.cs"
#line 609 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 609 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 609 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 609 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 610 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 611 "StatisticsModule.cs"
#line 611 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 611 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 611 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 599 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 597 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 615 "StatisticsModule.cs"
    return slope_count;
}

#line 216 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 221 "StatisticsModule.cs"
{
#line 223 "StatisticsModule.cs"
    float left_scale = mathblocks_square_values_scale(left, count, 16);
#line 224 "StatisticsModule.cs"
    float right_scale = mathblocks_square_values_scale(right, count, 16);
#line 225 "StatisticsModule.cs"
#line 226 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale);
#line 227 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(left, count, left_scale);
#line 228 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = mathblocks_statistics_scaled_variance(right, count, right_scale);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 142 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 147 "StatisticsModule.cs"
{
#line 148 "StatisticsModule.cs"
    float left_scale = mathblocks_square_values_scale(left, count, 47);
#line 149 "StatisticsModule.cs"
    float right_scale = mathblocks_square_values_scale(right, count, 47);
#line 150 "StatisticsModule.cs"
#line 151 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale);
    return mathblocks_statistics_shift(csharp2cuda_temp_0, csharp2cuda_i32_sub(csharp2cuda_i32_neg(mathblocks_statistics_scale_exponent(left_scale)), mathblocks_statistics_scale_exponent(right_scale)));
}

#line 576 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch)
#line 581 "StatisticsModule.cs"
{
#line 582 "StatisticsModule.cs"
    {
#line 582 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 583 "StatisticsModule.cs"
#line 583 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &((scratch)[index]);
#line 583 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, 0.0f));
#line 582 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 584 "StatisticsModule.cs"
#line 584 "StatisticsModule.cs"
    float* csharp2cuda_temp_3 = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
    return mathblocks_pseudomedian_of_sorted(csharp2cuda_temp_3, count);
}

#line 111 "StatisticsModule.cs"
__device__ int mathblocks_statistics_scale_exponent(float scale)
#line 113 "StatisticsModule.cs"
{
#line 114 "StatisticsModule.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(scale), 23), 127);
}

#line 126 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale)
#line 133 "StatisticsModule.cs"
{
#line 134 "StatisticsModule.cs"
    float left_mean = __fdiv_rn(mathblocks_scaled_sum(left, count, left_scale), ((float)(count)));
#line 135 "StatisticsModule.cs"
    float right_mean = __fdiv_rn(mathblocks_scaled_sum(right, count, right_scale), ((float)(count)));
#line 136 "StatisticsModule.cs"
    float sum = 0.0f;
#line 137 "StatisticsModule.cs"
    {
#line 137 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 138 "StatisticsModule.cs"
#line 138 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 138 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 138 "StatisticsModule.cs"
            float csharp2cuda_temp_3 = (left)[index];
#line 138 "StatisticsModule.cs"
            float csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, __fmul_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_3, left_scale), left_mean), __fsub_rn(__fmul_rn(csharp2cuda_temp_4, right_scale), right_mean))));
#line 137 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 139 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 156 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale,
    float y_scale)
#line 163 "StatisticsModule.cs"
{
#line 164 "StatisticsModule.cs"
#line 164 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(x, y, count, x_scale, y_scale);
#line 165 "StatisticsModule.cs"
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

#line 517 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 523 "StatisticsModule.cs"
{
#line 524 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 525 "StatisticsModule.cs"
        return false;
    }
#line 527 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 528 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 529 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 530 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 531 "StatisticsModule.cs"
    {
#line 531 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 532 "StatisticsModule.cs"
            {
#line 533 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 533 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 534 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 535 "StatisticsModule.cs"
#line 535 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 535 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 536 "StatisticsModule.cs"
#line 536 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 536 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 536 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 536 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 536 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 536 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 531 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 538 "StatisticsModule.cs"
#line 538 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 538 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 539 "StatisticsModule.cs"
#line 539 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 539 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 540 "StatisticsModule.cs"
#line 540 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 540 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 540 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 541 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 540 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 540 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 543 "StatisticsModule.cs"
#line 543 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 118 "StatisticsModule.cs"
__device__ float mathblocks_statistics_shift(float value, int exponent)
#line 120 "StatisticsModule.cs"
{
#line 121 "StatisticsModule.cs"
    int half = csharp2cuda_i32_div(exponent, 2);
#line 122 "StatisticsModule.cs"
    return __fmul_rn(__fmul_rn(value, __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, half), 23))), __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_sub(csharp2cuda_i32_add(127, exponent), half), 23)));
}

#line 244 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 250 "StatisticsModule.cs"
{
#line 251 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 369 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 376 "StatisticsModule.cs"
{
#line 377 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 378 "StatisticsModule.cs"
    const int run_width = 8;
#line 379 "StatisticsModule.cs"
    {
#line 379 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 380 "StatisticsModule.cs"
            {
#line 381 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 381 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 381 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 381 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 381 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 382 "StatisticsModule.cs"
                {
#line 382 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 383 "StatisticsModule.cs"
                        {
#line 384 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 385 "StatisticsModule.cs"
                            int position = index;
#line 386 "StatisticsModule.cs"
                            while (true)
                            {
#line 386 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 386 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 386 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 386 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 386 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 387 "StatisticsModule.cs"
                                {
#line 388 "StatisticsModule.cs"
#line 388 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 388 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 389 "StatisticsModule.cs"
#line 389 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 391 "StatisticsModule.cs"
#line 391 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 392 "StatisticsModule.cs"
#line 392 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 392 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 382 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 379 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 379 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 395 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 396 "StatisticsModule.cs"
    {
#line 397 "StatisticsModule.cs"
#line 397 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 398 "StatisticsModule.cs"
        return values;
    }
#line 400 "StatisticsModule.cs"
    float* source = values;
#line 401 "StatisticsModule.cs"
    float* target = buffer;
#line 402 "StatisticsModule.cs"
    {
#line 402 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 403 "StatisticsModule.cs"
            {
#line 404 "StatisticsModule.cs"
                int start = 0;
#line 405 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 406 "StatisticsModule.cs"
                    {
#line 407 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 408 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 408 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 408 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 408 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 408 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 409 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 409 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 409 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 409 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 409 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 410 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 410 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 410 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 410 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 410 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 411 "StatisticsModule.cs"
                        int left = start;
#line 412 "StatisticsModule.cs"
                        int right = middle;
#line 413 "StatisticsModule.cs"
                        int position = start;
#line 414 "StatisticsModule.cs"
                        while (true)
                        {
#line 414 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 414 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 414 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 414 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 415 "StatisticsModule.cs"
                            {
#line 416 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 417 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 418 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 419 "StatisticsModule.cs"
                                {
#line 420 "StatisticsModule.cs"
#line 420 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 420 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 421 "StatisticsModule.cs"
#line 421 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 421 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 421 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 422 "StatisticsModule.cs"
#line 422 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 425 "StatisticsModule.cs"
                                {
#line 426 "StatisticsModule.cs"
#line 426 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 426 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 426 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 427 "StatisticsModule.cs"
#line 427 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 430 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 431 "StatisticsModule.cs"
#line 431 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 431 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 431 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 431 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 431 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 431 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 432 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 433 "StatisticsModule.cs"
#line 433 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 433 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 433 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 433 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 433 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 433 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 434 "StatisticsModule.cs"
#line 434 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 436 "StatisticsModule.cs"
                float* sorted = target;
#line 437 "StatisticsModule.cs"
#line 437 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 438 "StatisticsModule.cs"
#line 438 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 439 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 440 "StatisticsModule.cs"
                    break;
                }
            }
#line 402 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 402 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 442 "StatisticsModule.cs"
#line 442 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 443 "StatisticsModule.cs"
    return source;
}

#line 254 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 259 "StatisticsModule.cs"
{
#line 260 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 261 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 262 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 263 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 264 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 265 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 266 "StatisticsModule.cs"
#line 266 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 266 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 279 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer)
#line 286 "StatisticsModule.cs"
{
#line 287 "StatisticsModule.cs"
    int* sorted = mathblocks_stable_pair_index_sort(values, values, count, order, buffer, 1);
#line 288 "StatisticsModule.cs"
    int start = 0;
#line 289 "StatisticsModule.cs"
    while (true)
    {
        if (!(((start) < (count))))
            break;
#line 290 "StatisticsModule.cs"
        {
#line 291 "StatisticsModule.cs"
            int end = csharp2cuda_i32_add(start, 1);
#line 292 "StatisticsModule.cs"
            while (true)
            {
#line 292 "StatisticsModule.cs"
                bool csharp2cuda_temp_0;
#line 292 "StatisticsModule.cs"
                if (((end) < (count)))
                {
#line 292 "StatisticsModule.cs"
                    int csharp2cuda_temp_1 = (sorted)[end];
#line 292 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_temp_1];
#line 292 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = (sorted)[start];
#line 292 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_temp_3];
#line 292 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = ((csharp2cuda_temp_2) == (csharp2cuda_temp_4));
                }
                else
                {
#line 292 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = false;
                }
                if (!(csharp2cuda_temp_0))
                    break;
#line 293 "StatisticsModule.cs"
#line 293 "StatisticsModule.cs"
                int* csharp2cuda_temp_5 = &(end);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
            }
#line 294 "StatisticsModule.cs"
            float rank = __fdiv_rn(__fadd_rn(__fadd_rn(((float)(start)), 1.0f), ((float)(end))), 2.0f);
#line 295 "StatisticsModule.cs"
            {
#line 295 "StatisticsModule.cs"
                int index = start;
                while (true)
                {
                    if (!(((index) < (end))))
                        break;
#line 296 "StatisticsModule.cs"
#line 296 "StatisticsModule.cs"
                    int csharp2cuda_temp_7 = (sorted)[index];
#line 296 "StatisticsModule.cs"
                    float* csharp2cuda_temp_8 = &((ranks)[csharp2cuda_temp_7]);
                    (*(csharp2cuda_temp_8) = rank);
#line 295 "StatisticsModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                }
            }
#line 297 "StatisticsModule.cs"
#line 297 "StatisticsModule.cs"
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

#line 546 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 554 "StatisticsModule.cs"
{
#line 555 "StatisticsModule.cs"
    float weight_sum = mathblocks_compensated_sum(weights, weight_count);
#line 556 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_product_sum(values, weights, count), weight_sum);
#line 557 "StatisticsModule.cs"
    if ((!(variance)))
#line 558 "StatisticsModule.cs"
    {
#line 559 "StatisticsModule.cs"
#line 559 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mean);
    }
    else
#line 562 "StatisticsModule.cs"
    {
#line 563 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 564 "StatisticsModule.cs"
        {
#line 564 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 565 "StatisticsModule.cs"
                {
#line 566 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[index];
#line 566 "StatisticsModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_2, mean);
#line 567 "StatisticsModule.cs"
#line 567 "StatisticsModule.cs"
                    float* csharp2cuda_temp_3 = &(numerator);
#line 567 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 567 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (weights)[index];
                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(__fmul_rn(csharp2cuda_temp_5, difference), difference)));
                }
#line 564 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 569 "StatisticsModule.cs"
#line 569 "StatisticsModule.cs"
        float* csharp2cuda_temp_6 = value;
#line 569 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(numerator, weight_sum);
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    }
#line 571 "StatisticsModule.cs"
#line 571 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}