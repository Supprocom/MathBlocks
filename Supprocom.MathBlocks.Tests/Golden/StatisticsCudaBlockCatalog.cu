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

#line 294 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 189 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 670 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 197 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 341 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 439 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 174 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count);

#line 162 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count);

#line 68 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 257 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 321 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 626 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages);

#line 641 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 207 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 136 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 284 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result);

#line 266 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index);

#line 120 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale);

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale,
    float y_scale);

#line 75 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale);

#line 549 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 232 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 362 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 242 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 106 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample);

#line 92 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample);

#line 578 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 294 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 300 "StatisticsModule.cs"
{
#line 301 "StatisticsModule.cs"
    float total_mean = 0.0f;
#line 302 "StatisticsModule.cs"
    {
#line 302 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 303 "StatisticsModule.cs"
            {
#line 304 "StatisticsModule.cs"
#line 304 "StatisticsModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 305 "StatisticsModule.cs"
                {
#line 305 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 306 "StatisticsModule.cs"
                        {
#line 307 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 307 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 307 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 308 "StatisticsModule.cs"
#line 308 "StatisticsModule.cs"
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
                            (*(csharp2cuda_temp_5) = distance);
#line 309 "StatisticsModule.cs"
#line 309 "StatisticsModule.cs"
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 309 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
#line 310 "StatisticsModule.cs"
#line 310 "StatisticsModule.cs"
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 310 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
                        }
#line 305 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 312 "StatisticsModule.cs"
#line 312 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 312 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
            }
#line 302 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 314 "StatisticsModule.cs"
#line 314 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 314 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 315 "StatisticsModule.cs"
    {
#line 315 "StatisticsModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 316 "StatisticsModule.cs"
            {
#line 316 "StatisticsModule.cs"
                int column = 0;
                while (true)
                {
                    if (!(((column) < (count))))
                        break;
#line 317 "StatisticsModule.cs"
#line 317 "StatisticsModule.cs"
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 317 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 318 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 318 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 316 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                }
            }
#line 315 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
}

#line 189 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 191 "StatisticsModule.cs"
{
#line 192 "StatisticsModule.cs"
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
#line 193 "StatisticsModule.cs"
    return __fdiv_rn(covariance, denominator);
}

#line 670 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 676 "StatisticsModule.cs"
{
#line 677 "StatisticsModule.cs"
    int thread = threadIdx.x;
#line 678 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 678 "StatisticsModule.cs"
    if (((input_count) > (0)))
    {
#line 678 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 678 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 678 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 679 "StatisticsModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 679 "StatisticsModule.cs"
    if (((input_count) > (1)))
    {
#line 679 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 679 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 679 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 680 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 681 "StatisticsModule.cs"
    {
#line 682 "StatisticsModule.cs"
#line 682 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
        (*(csharp2cuda_temp_2) = 0.0f);
#line 683 "StatisticsModule.cs"
#line 683 "StatisticsModule.cs"
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
        (*(csharp2cuda_temp_3) = 0);
#line 684 "StatisticsModule.cs"
#line 684 "StatisticsModule.cs"
        int* csharp2cuda_temp_4 = &((output)->rows);
        (*(csharp2cuda_temp_4) = 0);
#line 685 "StatisticsModule.cs"
#line 685 "StatisticsModule.cs"
        int* csharp2cuda_temp_5 = &((output)->count);
        (*(csharp2cuda_temp_5) = 0);
#line 686 "StatisticsModule.cs"
#line 686 "StatisticsModule.cs"
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 686 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 686 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 686 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
        }
        else
        {
#line 686 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
        }
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 687 "StatisticsModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 688 "StatisticsModule.cs"
#line 688 "StatisticsModule.cs"
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 688 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 688 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 688 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
            {
#line 688 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
            }
            else
            {
#line 688 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
            }
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
        }
    }
#line 690 "StatisticsModule.cs"
    __syncthreads();
#line 691 "StatisticsModule.cs"
#line 691 "StatisticsModule.cs"
    bool csharp2cuda_temp_11 = (output)->valid;
    if ((!(csharp2cuda_temp_11)))
    {
#line 692 "StatisticsModule.cs"
        return;
    }
#line 694 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 694 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 694 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
    }
    else
    {
#line 694 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 694 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
    }
#line 694 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
#line 695 "StatisticsModule.cs"
    float* csharp2cuda_temp_14;
#line 695 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 695 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
    }
    else
    {
#line 695 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 695 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
    }
#line 695 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
#line 696 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 696 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
#line 697 "StatisticsModule.cs"
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 697 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 701 "StatisticsModule.cs"
#line 701 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 701 "StatisticsModule.cs"
    if (((opcode) == (23)))
    {
#line 701 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
    }
    else
    {
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
    }
#line 701 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 701 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
    {
#line 701 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 701 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
    }
    else
    {
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
    }
#line 701 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 701 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
    {
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 701 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
    }
    if (csharp2cuda_temp_23)
#line 702 "StatisticsModule.cs"
    {
#line 703 "StatisticsModule.cs"
        {
#line 703 "StatisticsModule.cs"
            int index = thread;
            while (true)
            {
#line 703 "StatisticsModule.cs"
                int csharp2cuda_temp_26 = (first)->count;
                if (!(((index) < (csharp2cuda_temp_26))))
                    break;
#line 704 "StatisticsModule.cs"
                {
#line 705 "StatisticsModule.cs"
#line 705 "StatisticsModule.cs"
                    float* csharp2cuda_temp_27 = &((scratch)[index]);
#line 705 "StatisticsModule.cs"
                    int csharp2cuda_temp_28 = (first)->count;
#line 705 "StatisticsModule.cs"
                    float csharp2cuda_temp_29 = mathblocks_statistics_rank_at(a, csharp2cuda_temp_28, index);
                    (*(csharp2cuda_temp_27) = csharp2cuda_temp_29);
#line 706 "StatisticsModule.cs"
#line 706 "StatisticsModule.cs"
                    int csharp2cuda_temp_30 = (first)->count;
#line 706 "StatisticsModule.cs"
                    float* csharp2cuda_temp_31 = &((scratch)[csharp2cuda_i32_add(csharp2cuda_temp_30, index)]);
#line 706 "StatisticsModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
#line 706 "StatisticsModule.cs"
                    float csharp2cuda_temp_33 = mathblocks_statistics_rank_at(b, csharp2cuda_temp_32, index);
                    (*(csharp2cuda_temp_31) = csharp2cuda_temp_33);
                }
#line 703 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(index);
#line 703 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
            }
        }
#line 708 "StatisticsModule.cs"
        __syncthreads();
    }
#line 716 "StatisticsModule.cs"
    bool csharp2cuda_temp_34;
#line 716 "StatisticsModule.cs"
    if (((opcode) == (3)))
    {
#line 716 "StatisticsModule.cs"
        int csharp2cuda_temp_35 = (first)->count;
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_34 = ((csharp2cuda_temp_35) > (0));
    }
    else
    {
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_34 = false;
    }
#line 716 "StatisticsModule.cs"
    bool csharp2cuda_temp_36;
#line 716 "StatisticsModule.cs"
    if (csharp2cuda_temp_34)
    {
#line 716 "StatisticsModule.cs"
        int csharp2cuda_temp_37 = (first)->count;
#line 716 "StatisticsModule.cs"
        int csharp2cuda_temp_38 = (second)->count;
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_36 = ((csharp2cuda_temp_37) == (csharp2cuda_temp_38));
    }
    else
    {
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_36 = false;
    }
#line 716 "StatisticsModule.cs"
    bool csharp2cuda_temp_39;
#line 716 "StatisticsModule.cs"
    if (csharp2cuda_temp_36)
    {
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_39 = ((((void*)(scratch))) != (((void*)(nullptr))));
    }
    else
    {
#line 716 "StatisticsModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 716 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_39;
#line 717 "StatisticsModule.cs"
    if (distance_parallel)
#line 718 "StatisticsModule.cs"
    {
#line 719 "StatisticsModule.cs"
        int distance_count = (first)->count;
#line 720 "StatisticsModule.cs"
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
#line 721 "StatisticsModule.cs"
        float* left_distances = scratch;
#line 722 "StatisticsModule.cs"
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
#line 723 "StatisticsModule.cs"
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
#line 724 "StatisticsModule.cs"
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
#line 725 "StatisticsModule.cs"
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 727 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
#line 728 "StatisticsModule.cs"
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
#line 729 "StatisticsModule.cs"
        {
#line 729 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 730 "StatisticsModule.cs"
                {
#line 731 "StatisticsModule.cs"
#line 731 "StatisticsModule.cs"
                    float* csharp2cuda_temp_42 = &((row_means)[row]);
                    (*(csharp2cuda_temp_42) = 0.0f);
#line 732 "StatisticsModule.cs"
                    {
#line 732 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 733 "StatisticsModule.cs"
                            {
#line 734 "StatisticsModule.cs"
                                float csharp2cuda_temp_44 = (a)[row];
#line 734 "StatisticsModule.cs"
                                float csharp2cuda_temp_45 = (a)[column];
#line 734 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_44, left_scale), __fmul_rn(csharp2cuda_temp_45, left_scale)));
#line 735 "StatisticsModule.cs"
#line 735 "StatisticsModule.cs"
                                float* csharp2cuda_temp_46 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
                                (*(csharp2cuda_temp_46) = distance);
#line 736 "StatisticsModule.cs"
#line 736 "StatisticsModule.cs"
                                float* csharp2cuda_temp_47 = &((row_means)[row]);
#line 736 "StatisticsModule.cs"
                                float csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
                                (*(csharp2cuda_temp_47) = __fadd_rn(csharp2cuda_temp_48, distance));
#line 737 "StatisticsModule.cs"
#line 737 "StatisticsModule.cs"
                                float* csharp2cuda_temp_49 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 737 "StatisticsModule.cs"
                                float csharp2cuda_temp_50 = (b)[row];
#line 737 "StatisticsModule.cs"
                                float csharp2cuda_temp_51 = (b)[column];
                                (*(csharp2cuda_temp_49) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_50, right_scale), __fmul_rn(csharp2cuda_temp_51, right_scale))));
                            }
#line 732 "StatisticsModule.cs"
                            int* csharp2cuda_temp_43 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_43));
                        }
                    }
#line 739 "StatisticsModule.cs"
#line 739 "StatisticsModule.cs"
                    float* csharp2cuda_temp_52 = &((row_means)[row]);
#line 739 "StatisticsModule.cs"
                    float csharp2cuda_temp_53 = *(csharp2cuda_temp_52);
                    (*(csharp2cuda_temp_52) = __fdiv_rn(csharp2cuda_temp_53, ((float)(distance_count))));
                }
#line 729 "StatisticsModule.cs"
                int* csharp2cuda_temp_40 = &(row);
#line 729 "StatisticsModule.cs"
                int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
            }
        }
#line 741 "StatisticsModule.cs"
        __syncthreads();
#line 742 "StatisticsModule.cs"
        float left_total = 0.0f;
#line 743 "StatisticsModule.cs"
        float right_total = 0.0f;
#line 744 "StatisticsModule.cs"
        if (((thread) == (0)))
#line 745 "StatisticsModule.cs"
        {
#line 746 "StatisticsModule.cs"
            {
#line 746 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 747 "StatisticsModule.cs"
#line 747 "StatisticsModule.cs"
                    float* csharp2cuda_temp_55 = &(left_total);
#line 747 "StatisticsModule.cs"
                    float csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
#line 747 "StatisticsModule.cs"
                    float csharp2cuda_temp_57 = (left_distances)[index];
                    (*(csharp2cuda_temp_55) = __fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57));
#line 746 "StatisticsModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
                }
            }
#line 748 "StatisticsModule.cs"
#line 748 "StatisticsModule.cs"
            float* csharp2cuda_temp_58 = &(left_total);
#line 748 "StatisticsModule.cs"
            float csharp2cuda_temp_59 = *(csharp2cuda_temp_58);
            (*(csharp2cuda_temp_58) = __fdiv_rn(csharp2cuda_temp_59, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 749 "StatisticsModule.cs"
#line 749 "StatisticsModule.cs"
            float* csharp2cuda_temp_60 = &((output)->scalar_value);
            (*(csharp2cuda_temp_60) = left_total);
        }
#line 751 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 752 "StatisticsModule.cs"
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
                    float* csharp2cuda_temp_62 = &(right_total);
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_63 = *(csharp2cuda_temp_62);
#line 754 "StatisticsModule.cs"
                    float csharp2cuda_temp_64 = (right_distances)[index];
                    (*(csharp2cuda_temp_62) = __fadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64));
#line 753 "StatisticsModule.cs"
                    int* csharp2cuda_temp_61 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
                }
            }
#line 755 "StatisticsModule.cs"
#line 755 "StatisticsModule.cs"
            float* csharp2cuda_temp_65 = &(right_total);
#line 755 "StatisticsModule.cs"
            float csharp2cuda_temp_66 = *(csharp2cuda_temp_65);
            (*(csharp2cuda_temp_65) = __fdiv_rn(csharp2cuda_temp_66, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
        }
#line 757 "StatisticsModule.cs"
        __syncthreads();
#line 758 "StatisticsModule.cs"
        float left_mean = (output)->scalar_value;
#line 759 "StatisticsModule.cs"
        {
#line 759 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 760 "StatisticsModule.cs"
                {
#line 760 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 761 "StatisticsModule.cs"
#line 761 "StatisticsModule.cs"
                        float* csharp2cuda_temp_70 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 761 "StatisticsModule.cs"
                        float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 762 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = (row_means)[row];
#line 762 "StatisticsModule.cs"
                        float csharp2cuda_temp_73 = (row_means)[column];
                        (*(csharp2cuda_temp_70) = __fsub_rn(csharp2cuda_temp_71, __fsub_rn(__fadd_rn(csharp2cuda_temp_72, csharp2cuda_temp_73), left_mean)));
#line 760 "StatisticsModule.cs"
                        int* csharp2cuda_temp_69 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_69));
                    }
                }
#line 759 "StatisticsModule.cs"
                int* csharp2cuda_temp_67 = &(row);
#line 759 "StatisticsModule.cs"
                int csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
                (*(csharp2cuda_temp_67) = csharp2cuda_i32_add(csharp2cuda_temp_68, blockDim.x));
            }
        }
#line 763 "StatisticsModule.cs"
        __syncthreads();
#line 764 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 765 "StatisticsModule.cs"
#line 765 "StatisticsModule.cs"
            float* csharp2cuda_temp_74 = &((output)->scalar_value);
            (*(csharp2cuda_temp_74) = right_total);
        }
#line 766 "StatisticsModule.cs"
        {
#line 766 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 767 "StatisticsModule.cs"
                {
#line 768 "StatisticsModule.cs"
#line 768 "StatisticsModule.cs"
                    float* csharp2cuda_temp_77 = &((row_means)[row]);
                    (*(csharp2cuda_temp_77) = 0.0f);
#line 769 "StatisticsModule.cs"
                    {
#line 769 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (distance_count))))
                                break;
#line 770 "StatisticsModule.cs"
#line 770 "StatisticsModule.cs"
                            float* csharp2cuda_temp_79 = &((row_means)[row]);
#line 770 "StatisticsModule.cs"
                            float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 770 "StatisticsModule.cs"
                            float csharp2cuda_temp_81 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
                            (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, csharp2cuda_temp_81));
#line 769 "StatisticsModule.cs"
                            int* csharp2cuda_temp_78 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_78));
                        }
                    }
#line 771 "StatisticsModule.cs"
#line 771 "StatisticsModule.cs"
                    float* csharp2cuda_temp_82 = &((row_means)[row]);
#line 771 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = __fdiv_rn(csharp2cuda_temp_83, ((float)(distance_count))));
                }
#line 766 "StatisticsModule.cs"
                int* csharp2cuda_temp_75 = &(row);
#line 766 "StatisticsModule.cs"
                int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
                (*(csharp2cuda_temp_75) = csharp2cuda_i32_add(csharp2cuda_temp_76, blockDim.x));
            }
        }
#line 773 "StatisticsModule.cs"
        __syncthreads();
#line 774 "StatisticsModule.cs"
        float right_mean = (output)->scalar_value;
#line 775 "StatisticsModule.cs"
        {
#line 775 "StatisticsModule.cs"
            int row = thread;
            while (true)
            {
                if (!(((row) < (distance_count))))
                    break;
#line 776 "StatisticsModule.cs"
                {
#line 776 "StatisticsModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (distance_count))))
                            break;
#line 777 "StatisticsModule.cs"
#line 777 "StatisticsModule.cs"
                        float* csharp2cuda_temp_87 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 777 "StatisticsModule.cs"
                        float csharp2cuda_temp_88 = *(csharp2cuda_temp_87);
#line 778 "StatisticsModule.cs"
                        float csharp2cuda_temp_89 = (row_means)[row];
#line 778 "StatisticsModule.cs"
                        float csharp2cuda_temp_90 = (row_means)[column];
                        (*(csharp2cuda_temp_87) = __fsub_rn(csharp2cuda_temp_88, __fsub_rn(__fadd_rn(csharp2cuda_temp_89, csharp2cuda_temp_90), right_mean)));
#line 776 "StatisticsModule.cs"
                        int* csharp2cuda_temp_86 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_86));
                    }
                }
#line 775 "StatisticsModule.cs"
                int* csharp2cuda_temp_84 = &(row);
#line 775 "StatisticsModule.cs"
                int csharp2cuda_temp_85 = *(csharp2cuda_temp_84);
                (*(csharp2cuda_temp_84) = csharp2cuda_i32_add(csharp2cuda_temp_85, blockDim.x));
            }
        }
#line 779 "StatisticsModule.cs"
        __syncthreads();
#line 780 "StatisticsModule.cs"
        float covariance_moment = 0.0f;
#line 781 "StatisticsModule.cs"
        float left_moment = 0.0f;
#line 782 "StatisticsModule.cs"
        float right_moment = 0.0f;
#line 783 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 784 "StatisticsModule.cs"
            {
#line 784 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 785 "StatisticsModule.cs"
#line 785 "StatisticsModule.cs"
                    float* csharp2cuda_temp_92 = &(covariance_moment);
#line 785 "StatisticsModule.cs"
                    float csharp2cuda_temp_93 = *(csharp2cuda_temp_92);
#line 785 "StatisticsModule.cs"
                    float csharp2cuda_temp_94 = (left_distances)[index];
#line 785 "StatisticsModule.cs"
                    float csharp2cuda_temp_95 = (right_distances)[index];
                    (*(csharp2cuda_temp_92) = __fadd_rn(csharp2cuda_temp_93, __fmul_rn(csharp2cuda_temp_94, csharp2cuda_temp_95)));
#line 784 "StatisticsModule.cs"
                    int* csharp2cuda_temp_91 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                }
            }
        }
#line 786 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 787 "StatisticsModule.cs"
            {
#line 787 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 788 "StatisticsModule.cs"
#line 788 "StatisticsModule.cs"
                    float* csharp2cuda_temp_97 = &(left_moment);
#line 788 "StatisticsModule.cs"
                    float csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
#line 788 "StatisticsModule.cs"
                    float csharp2cuda_temp_99 = (left_distances)[index];
#line 788 "StatisticsModule.cs"
                    float csharp2cuda_temp_100 = (left_distances)[index];
                    (*(csharp2cuda_temp_97) = __fadd_rn(csharp2cuda_temp_98, __fmul_rn(csharp2cuda_temp_99, csharp2cuda_temp_100)));
#line 787 "StatisticsModule.cs"
                    int* csharp2cuda_temp_96 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_96));
                }
            }
        }
#line 789 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 790 "StatisticsModule.cs"
            {
#line 790 "StatisticsModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (distance_cells))))
                        break;
#line 791 "StatisticsModule.cs"
#line 791 "StatisticsModule.cs"
                    float* csharp2cuda_temp_102 = &(right_moment);
#line 791 "StatisticsModule.cs"
                    float csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
#line 791 "StatisticsModule.cs"
                    float csharp2cuda_temp_104 = (right_distances)[index];
#line 791 "StatisticsModule.cs"
                    float csharp2cuda_temp_105 = (right_distances)[index];
                    (*(csharp2cuda_temp_102) = __fadd_rn(csharp2cuda_temp_103, __fmul_rn(csharp2cuda_temp_104, csharp2cuda_temp_105)));
#line 790 "StatisticsModule.cs"
                    int* csharp2cuda_temp_101 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_101));
                }
            }
        }
#line 792 "StatisticsModule.cs"
        __syncthreads();
#line 793 "StatisticsModule.cs"
        if (((thread) == (0)))
        {
#line 794 "StatisticsModule.cs"
#line 794 "StatisticsModule.cs"
            float* csharp2cuda_temp_106 = &((scratch)[0]);
            (*(csharp2cuda_temp_106) = covariance_moment);
        }
#line 795 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
#line 796 "StatisticsModule.cs"
#line 796 "StatisticsModule.cs"
            float* csharp2cuda_temp_107 = &((scratch)[1]);
            (*(csharp2cuda_temp_107) = left_moment);
        }
#line 797 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
        {
#line 798 "StatisticsModule.cs"
#line 798 "StatisticsModule.cs"
            float* csharp2cuda_temp_108 = &((scratch)[2]);
            (*(csharp2cuda_temp_108) = right_moment);
        }
#line 799 "StatisticsModule.cs"
        __syncthreads();
    }
#line 802 "StatisticsModule.cs"
    if (((thread) == (0)))
#line 803 "StatisticsModule.cs"
    {
#line 804 "StatisticsModule.cs"
        switch (opcode)
        {
#line 806 "StatisticsModule.cs"
            case 0:
#line 807 "StatisticsModule.cs"
                {
#line 808 "StatisticsModule.cs"
                    int lag = 0;
#line 809 "StatisticsModule.cs"
#line 809 "StatisticsModule.cs"
                    float csharp2cuda_temp_109 = (second)->scalar_value;
#line 809 "StatisticsModule.cs"
                    int* csharp2cuda_temp_110 = &(lag);
#line 809 "StatisticsModule.cs"
                    bool csharp2cuda_temp_111 = mathblocks_sequence_positive_integer(csharp2cuda_temp_109, csharp2cuda_temp_110);
#line 809 "StatisticsModule.cs"
                    bool csharp2cuda_temp_112;
#line 809 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_111))))
                    {
#line 809 "StatisticsModule.cs"
                        int csharp2cuda_temp_113 = (first)->count;
#line 809 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = ((lag) >= (csharp2cuda_temp_113));
                    }
                    else
                    {
#line 809 "StatisticsModule.cs"
                        csharp2cuda_temp_112 = true;
                    }
                    if (csharp2cuda_temp_112)
#line 810 "StatisticsModule.cs"
                    {
#line 811 "StatisticsModule.cs"
#line 811 "StatisticsModule.cs"
                        int* csharp2cuda_temp_114 = &((output)->valid);
                        (*(csharp2cuda_temp_114) = 0);
#line 812 "StatisticsModule.cs"
                        break;
                    }
#line 814 "StatisticsModule.cs"
                    int csharp2cuda_temp_115 = (first)->count;
#line 814 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_115, lag);
#line 815 "StatisticsModule.cs"
#line 815 "StatisticsModule.cs"
                    float* csharp2cuda_temp_116 = &((output)->scalar_value);
#line 815 "StatisticsModule.cs"
                    float csharp2cuda_temp_117 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
                    (*(csharp2cuda_temp_116) = csharp2cuda_temp_117);
#line 816 "StatisticsModule.cs"
                    break;
                }
#line 818 "StatisticsModule.cs"
            case 1:
            case 18:
#line 820 "StatisticsModule.cs"
#line 822 "StatisticsModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
#line 823 "StatisticsModule.cs"
                float csharp2cuda_temp_119 = (second)->scalar_value;
#line 825 "StatisticsModule.cs"
                float* csharp2cuda_temp_120 = &((output)->scalar_value);
#line 820 "StatisticsModule.cs"
                bool csharp2cuda_temp_121 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_118, csharp2cuda_temp_119, ((opcode) == (1)), csharp2cuda_temp_120);
                if ((!(csharp2cuda_temp_121)))
                {
#line 826 "StatisticsModule.cs"
#line 826 "StatisticsModule.cs"
                    int* csharp2cuda_temp_122 = &((output)->valid);
                    (*(csharp2cuda_temp_122) = 0);
                }
#line 827 "StatisticsModule.cs"
                break;
#line 828 "StatisticsModule.cs"
            case 2:
#line 829 "StatisticsModule.cs"
                {
#line 830 "StatisticsModule.cs"
                    int rows = (first)->rows;
#line 831 "StatisticsModule.cs"
                    int columns = (first)->columns;
#line 832 "StatisticsModule.cs"
#line 832 "StatisticsModule.cs"
                    bool csharp2cuda_temp_123 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
                    if ((!(csharp2cuda_temp_123)))
                    {
#line 833 "StatisticsModule.cs"
                        break;
                    }
#line 835 "StatisticsModule.cs"
#line 835 "StatisticsModule.cs"
                    bool csharp2cuda_temp_124;
#line 835 "StatisticsModule.cs"
                    if (((columns) > (0)))
                    {
#line 835 "StatisticsModule.cs"
                        bool csharp2cuda_temp_125;
#line 835 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
                        {
#line 835 "StatisticsModule.cs"
                            csharp2cuda_temp_125 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 835 "StatisticsModule.cs"
                            csharp2cuda_temp_125 = true;
                        }
#line 835 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = csharp2cuda_temp_125;
                    }
                    else
                    {
#line 835 "StatisticsModule.cs"
                        csharp2cuda_temp_124 = false;
                    }
                    if (csharp2cuda_temp_124)
#line 836 "StatisticsModule.cs"
                    {
#line 837 "StatisticsModule.cs"
#line 837 "StatisticsModule.cs"
                        int* csharp2cuda_temp_126 = &((output)->valid);
                        (*(csharp2cuda_temp_126) = 0);
#line 838 "StatisticsModule.cs"
                        break;
                    }
#line 840 "StatisticsModule.cs"
                    {
#line 840 "StatisticsModule.cs"
                        int column = 0;
                        while (true)
                        {
                            if (!(((column) < (columns))))
                                break;
#line 841 "StatisticsModule.cs"
                            {
#line 842 "StatisticsModule.cs"
#line 842 "StatisticsModule.cs"
                                float* csharp2cuda_temp_128 = &((scratch)[column]);
                                (*(csharp2cuda_temp_128) = 0.0f);
#line 843 "StatisticsModule.cs"
                                {
#line 843 "StatisticsModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
                                        if (!(((row) < (rows))))
                                            break;
#line 844 "StatisticsModule.cs"
#line 844 "StatisticsModule.cs"
                                        float* csharp2cuda_temp_130 = &((scratch)[column]);
#line 844 "StatisticsModule.cs"
                                        float csharp2cuda_temp_131 = *(csharp2cuda_temp_130);
#line 844 "StatisticsModule.cs"
                                        float csharp2cuda_temp_132 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 844 "StatisticsModule.cs"
                                        float csharp2cuda_temp_133 = __fdiv_rn(csharp2cuda_temp_132, ((float)(rows)));
                                        (*(csharp2cuda_temp_130) = __fadd_rn(csharp2cuda_temp_131, csharp2cuda_temp_133));
#line 843 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_129 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
                                    }
                                }
                            }
#line 840 "StatisticsModule.cs"
                            int* csharp2cuda_temp_127 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
                        }
                    }
#line 846 "StatisticsModule.cs"
                    {
#line 846 "StatisticsModule.cs"
                        int left = 0;
                        while (true)
                        {
                            if (!(((left) < (columns))))
                                break;
#line 847 "StatisticsModule.cs"
                            {
#line 848 "StatisticsModule.cs"
                                {
#line 848 "StatisticsModule.cs"
                                    int right = left;
                                    while (true)
                                    {
                                        if (!(((right) < (columns))))
                                            break;
#line 849 "StatisticsModule.cs"
                                        {
#line 850 "StatisticsModule.cs"
                                            float sum = 0.0f;
#line 851 "StatisticsModule.cs"
                                            {
#line 851 "StatisticsModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
                                                    if (!(((row) < (rows))))
                                                        break;
#line 852 "StatisticsModule.cs"
                                                    {
#line 853 "StatisticsModule.cs"
#line 853 "StatisticsModule.cs"
                                                        float* csharp2cuda_temp_137 = &(sum);
#line 853 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
#line 853 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_139 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), left)];
#line 853 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_140 = (scratch)[left];
#line 854 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_141 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), right)];
#line 854 "StatisticsModule.cs"
                                                        float csharp2cuda_temp_142 = (scratch)[right];
                                                        (*(csharp2cuda_temp_137) = __fadd_rn(csharp2cuda_temp_138, __fmul_rn(__fsub_rn(csharp2cuda_temp_139, csharp2cuda_temp_140), __fsub_rn(csharp2cuda_temp_141, csharp2cuda_temp_142))));
                                                    }
#line 851 "StatisticsModule.cs"
                                                    int* csharp2cuda_temp_136 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_136));
                                                }
                                            }
#line 856 "StatisticsModule.cs"
                                            float covariance = __fdiv_rn(sum, ((float)(rows)));
#line 857 "StatisticsModule.cs"
#line 857 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_143 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
                                            (*(csharp2cuda_temp_143) = covariance);
#line 858 "StatisticsModule.cs"
#line 858 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_144 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
                                            (*(csharp2cuda_temp_144) = covariance);
#line 859 "StatisticsModule.cs"
                                            if ((!(isfinite(covariance))))
                                            {
#line 859 "StatisticsModule.cs"
#line 859 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_145 = &((output)->valid);
                                                (*(csharp2cuda_temp_145) = 0);
                                            }
                                        }
#line 848 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_135 = &(right);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_135));
                                    }
                                }
                            }
#line 846 "StatisticsModule.cs"
                            int* csharp2cuda_temp_134 = &(left);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
                        }
                    }
#line 862 "StatisticsModule.cs"
                    break;
                }
#line 864 "StatisticsModule.cs"
            case 3:
#line 865 "StatisticsModule.cs"
                {
#line 866 "StatisticsModule.cs"
                    int count = (first)->count;
#line 867 "StatisticsModule.cs"
#line 867 "StatisticsModule.cs"
                    bool csharp2cuda_temp_146;
#line 867 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
                    {
#line 867 "StatisticsModule.cs"
                        int csharp2cuda_temp_147 = (second)->count;
#line 867 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = ((count) != (csharp2cuda_temp_147));
                    }
                    else
                    {
#line 867 "StatisticsModule.cs"
                        csharp2cuda_temp_146 = true;
                    }
#line 867 "StatisticsModule.cs"
                    bool csharp2cuda_temp_148;
#line 867 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_146))
                    {
#line 867 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 867 "StatisticsModule.cs"
                        csharp2cuda_temp_148 = true;
                    }
                    if (csharp2cuda_temp_148)
#line 868 "StatisticsModule.cs"
                    {
#line 869 "StatisticsModule.cs"
#line 869 "StatisticsModule.cs"
                        int* csharp2cuda_temp_149 = &((output)->valid);
                        (*(csharp2cuda_temp_149) = 0);
#line 870 "StatisticsModule.cs"
                        break;
                    }
#line 872 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
#line 873 "StatisticsModule.cs"
                    float left_variance_square = (scratch)[1];
#line 874 "StatisticsModule.cs"
                    float right_variance_square = (scratch)[2];
#line 875 "StatisticsModule.cs"
#line 875 "StatisticsModule.cs"
                    float* csharp2cuda_temp_150 = &(covariance_square);
#line 875 "StatisticsModule.cs"
                    float csharp2cuda_temp_151 = *(csharp2cuda_temp_150);
                    (*(csharp2cuda_temp_150) = __fdiv_rn(csharp2cuda_temp_151, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 876 "StatisticsModule.cs"
#line 876 "StatisticsModule.cs"
                    float* csharp2cuda_temp_152 = &(left_variance_square);
#line 876 "StatisticsModule.cs"
                    float csharp2cuda_temp_153 = *(csharp2cuda_temp_152);
                    (*(csharp2cuda_temp_152) = __fdiv_rn(csharp2cuda_temp_153, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 877 "StatisticsModule.cs"
#line 877 "StatisticsModule.cs"
                    float* csharp2cuda_temp_154 = &(right_variance_square);
#line 877 "StatisticsModule.cs"
                    float csharp2cuda_temp_155 = *(csharp2cuda_temp_154);
                    (*(csharp2cuda_temp_154) = __fdiv_rn(csharp2cuda_temp_155, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 878 "StatisticsModule.cs"
#line 878 "StatisticsModule.cs"
                    float* csharp2cuda_temp_156 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_156) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 880 "StatisticsModule.cs"
                    break;
                }
#line 882 "StatisticsModule.cs"
            case 4:
#line 883 "StatisticsModule.cs"
                {
#line 884 "StatisticsModule.cs"
#line 884 "StatisticsModule.cs"
                    int csharp2cuda_temp_157 = (second)->count;
#line 884 "StatisticsModule.cs"
                    bool csharp2cuda_temp_158 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_157, 1));
                    if ((!(csharp2cuda_temp_158)))
                    {
#line 885 "StatisticsModule.cs"
                        break;
                    }
#line 886 "StatisticsModule.cs"
                    {
#line 886 "StatisticsModule.cs"
                        int index = 1;
                        while (true)
                        {
#line 886 "StatisticsModule.cs"
                            int csharp2cuda_temp_160 = (second)->count;
                            if (!(((index) < (csharp2cuda_temp_160))))
                                break;
#line 887 "StatisticsModule.cs"
                            {
#line 888 "StatisticsModule.cs"
#line 888 "StatisticsModule.cs"
                                float csharp2cuda_temp_161 = (b)[index];
#line 888 "StatisticsModule.cs"
                                float csharp2cuda_temp_162 = (b)[csharp2cuda_i32_sub(index, 1)];
                                if (((csharp2cuda_temp_161) <= (csharp2cuda_temp_162)))
#line 889 "StatisticsModule.cs"
                                {
#line 890 "StatisticsModule.cs"
#line 890 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_163 = &((output)->valid);
                                    (*(csharp2cuda_temp_163) = 0);
#line 891 "StatisticsModule.cs"
                                    break;
                                }
                            }
#line 886 "StatisticsModule.cs"
                            int* csharp2cuda_temp_159 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
                        }
                    }
#line 894 "StatisticsModule.cs"
                    {
#line 894 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 894 "StatisticsModule.cs"
                            bool csharp2cuda_temp_165 = (output)->valid;
#line 894 "StatisticsModule.cs"
                            bool csharp2cuda_temp_166;
#line 894 "StatisticsModule.cs"
                            if (csharp2cuda_temp_165)
                            {
#line 894 "StatisticsModule.cs"
                                int csharp2cuda_temp_167 = (output)->count;
#line 894 "StatisticsModule.cs"
                                csharp2cuda_temp_166 = ((index) < (csharp2cuda_temp_167));
                            }
                            else
                            {
#line 894 "StatisticsModule.cs"
                                csharp2cuda_temp_166 = false;
                            }
                            if (!(csharp2cuda_temp_166))
                                break;
#line 895 "StatisticsModule.cs"
#line 895 "StatisticsModule.cs"
                            float* csharp2cuda_temp_168 = &((result)[index]);
                            (*(csharp2cuda_temp_168) = 0.0f);
#line 894 "StatisticsModule.cs"
                            int* csharp2cuda_temp_164 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
                        }
                    }
#line 896 "StatisticsModule.cs"
                    {
#line 896 "StatisticsModule.cs"
                        int value_index = 0;
                        while (true)
                        {
#line 896 "StatisticsModule.cs"
                            bool csharp2cuda_temp_170 = (output)->valid;
#line 896 "StatisticsModule.cs"
                            bool csharp2cuda_temp_171;
#line 896 "StatisticsModule.cs"
                            if (csharp2cuda_temp_170)
                            {
#line 896 "StatisticsModule.cs"
                                int csharp2cuda_temp_172 = (first)->count;
#line 896 "StatisticsModule.cs"
                                csharp2cuda_temp_171 = ((value_index) < (csharp2cuda_temp_172));
                            }
                            else
                            {
#line 896 "StatisticsModule.cs"
                                csharp2cuda_temp_171 = false;
                            }
                            if (!(csharp2cuda_temp_171))
                                break;
#line 897 "StatisticsModule.cs"
                            {
#line 898 "StatisticsModule.cs"
                                int lower = 0;
#line 899 "StatisticsModule.cs"
                                int upper = (second)->count;
#line 900 "StatisticsModule.cs"
                                while (true)
                                {
                                    if (!(((lower) < (upper))))
                                        break;
#line 901 "StatisticsModule.cs"
                                    {
#line 902 "StatisticsModule.cs"
                                        int csharp2cuda_temp_173 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 902 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_173);
#line 903 "StatisticsModule.cs"
#line 903 "StatisticsModule.cs"
                                        float csharp2cuda_temp_174 = (a)[value_index];
#line 903 "StatisticsModule.cs"
                                        float csharp2cuda_temp_175 = (b)[middle];
                                        if (((csharp2cuda_temp_174) <= (csharp2cuda_temp_175)))
                                        {
#line 904 "StatisticsModule.cs"
#line 904 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_176 = &(upper);
                                            (*(csharp2cuda_temp_176) = middle);
                                        }
                                        else
                                        {
#line 906 "StatisticsModule.cs"
#line 906 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_177 = &(lower);
                                            (*(csharp2cuda_temp_177) = csharp2cuda_i32_add(middle, 1));
                                        }
                                    }
                                }
#line 908 "StatisticsModule.cs"
#line 908 "StatisticsModule.cs"
                                float* csharp2cuda_temp_178 = &((result)[lower]);
#line 908 "StatisticsModule.cs"
                                float csharp2cuda_temp_179 = *(csharp2cuda_temp_178);
                                (*(csharp2cuda_temp_178) = __fadd_rn(csharp2cuda_temp_179, 1.0f));
                            }
#line 896 "StatisticsModule.cs"
                            int* csharp2cuda_temp_169 = &(value_index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
                        }
                    }
#line 910 "StatisticsModule.cs"
                    break;
                }
#line 912 "StatisticsModule.cs"
            case 5:
#line 913 "StatisticsModule.cs"
                {
#line 914 "StatisticsModule.cs"
#line 914 "StatisticsModule.cs"
                    int csharp2cuda_temp_180 = (first)->count;
#line 914 "StatisticsModule.cs"
                    bool csharp2cuda_temp_181;
#line 914 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_180) <= (0))))
                    {
#line 914 "StatisticsModule.cs"
                        csharp2cuda_temp_181 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 914 "StatisticsModule.cs"
                        csharp2cuda_temp_181 = true;
                    }
                    if (csharp2cuda_temp_181)
#line 915 "StatisticsModule.cs"
                    {
#line 916 "StatisticsModule.cs"
#line 916 "StatisticsModule.cs"
                        int* csharp2cuda_temp_182 = &((output)->valid);
                        (*(csharp2cuda_temp_182) = 0);
#line 917 "StatisticsModule.cs"
                        break;
                    }
#line 919 "StatisticsModule.cs"
#line 919 "StatisticsModule.cs"
                    int csharp2cuda_temp_183 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_183, scratch, false);
#line 920 "StatisticsModule.cs"
#line 920 "StatisticsModule.cs"
                    float* csharp2cuda_temp_184 = &((output)->scalar_value);
#line 921 "StatisticsModule.cs"
                    int csharp2cuda_temp_185 = (first)->count;
#line 921 "StatisticsModule.cs"
                    float csharp2cuda_temp_186 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_185, 0.75f);
#line 922 "StatisticsModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 922 "StatisticsModule.cs"
                    float csharp2cuda_temp_188 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_187, 0.25f);
                    (*(csharp2cuda_temp_184) = __fsub_rn(csharp2cuda_temp_186, csharp2cuda_temp_188));
#line 923 "StatisticsModule.cs"
                    break;
                }
#line 925 "StatisticsModule.cs"
            case 6:
#line 926 "StatisticsModule.cs"
                {
#line 927 "StatisticsModule.cs"
#line 927 "StatisticsModule.cs"
                    int csharp2cuda_temp_189 = (first)->count;
#line 927 "StatisticsModule.cs"
                    int csharp2cuda_temp_190 = (second)->count;
#line 927 "StatisticsModule.cs"
                    bool csharp2cuda_temp_191;
#line 927 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_189) != (csharp2cuda_temp_190))))
                    {
#line 927 "StatisticsModule.cs"
                        int csharp2cuda_temp_192 = (first)->count;
#line 927 "StatisticsModule.cs"
                        bool csharp2cuda_temp_193;
#line 927 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_192) > (24)))
                        {
#line 927 "StatisticsModule.cs"
                            csharp2cuda_temp_193 = ((((void*)(scratch))) == (((void*)(nullptr))));
                        }
                        else
                        {
#line 927 "StatisticsModule.cs"
                            csharp2cuda_temp_193 = false;
                        }
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_191 = csharp2cuda_temp_193;
                    }
                    else
                    {
#line 927 "StatisticsModule.cs"
                        csharp2cuda_temp_191 = true;
                    }
                    if (csharp2cuda_temp_191)
#line 928 "StatisticsModule.cs"
                    {
#line 929 "StatisticsModule.cs"
#line 929 "StatisticsModule.cs"
                        int* csharp2cuda_temp_194 = &((output)->valid);
                        (*(csharp2cuda_temp_194) = 0);
#line 930 "StatisticsModule.cs"
                        break;
                    }
#line 932 "StatisticsModule.cs"
                    bool finite_operands = true;
#line 933 "StatisticsModule.cs"
                    {
#line 933 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 933 "StatisticsModule.cs"
                            int csharp2cuda_temp_196 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_196))))
                                break;
#line 934 "StatisticsModule.cs"
#line 934 "StatisticsModule.cs"
                            bool* csharp2cuda_temp_197 = &(finite_operands);
#line 934 "StatisticsModule.cs"
                            bool csharp2cuda_temp_198;
#line 934 "StatisticsModule.cs"
                            if (finite_operands)
                            {
#line 934 "StatisticsModule.cs"
                                float csharp2cuda_temp_199 = (a)[index];
#line 934 "StatisticsModule.cs"
                                csharp2cuda_temp_198 = isfinite(csharp2cuda_temp_199);
                            }
                            else
                            {
#line 934 "StatisticsModule.cs"
                                csharp2cuda_temp_198 = false;
                            }
#line 934 "StatisticsModule.cs"
                            bool csharp2cuda_temp_200;
#line 934 "StatisticsModule.cs"
                            if (csharp2cuda_temp_198)
                            {
#line 934 "StatisticsModule.cs"
                                float csharp2cuda_temp_201 = (b)[index];
#line 934 "StatisticsModule.cs"
                                csharp2cuda_temp_200 = isfinite(csharp2cuda_temp_201);
                            }
                            else
                            {
#line 934 "StatisticsModule.cs"
                                csharp2cuda_temp_200 = false;
                            }
                            (*(csharp2cuda_temp_197) = csharp2cuda_temp_200);
#line 933 "StatisticsModule.cs"
                            int* csharp2cuda_temp_195 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_195));
                        }
                    }
#line 935 "StatisticsModule.cs"
#line 935 "StatisticsModule.cs"
                    bool csharp2cuda_temp_202;
#line 935 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
                    {
#line 936 "StatisticsModule.cs"
                        int csharp2cuda_temp_203 = (first)->count;
#line 936 "StatisticsModule.cs"
                        float* csharp2cuda_temp_204 = &((output)->scalar_value);
#line 936 "StatisticsModule.cs"
                        bool csharp2cuda_temp_205 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_203, scratch, 1, csharp2cuda_temp_204);
#line 935 "StatisticsModule.cs"
                        csharp2cuda_temp_202 = (!(csharp2cuda_temp_205));
                    }
                    else
                    {
#line 935 "StatisticsModule.cs"
                        csharp2cuda_temp_202 = true;
                    }
                    if (csharp2cuda_temp_202)
                    {
#line 937 "StatisticsModule.cs"
#line 937 "StatisticsModule.cs"
                        int* csharp2cuda_temp_206 = &((output)->valid);
                        (*(csharp2cuda_temp_206) = 0);
                    }
#line 938 "StatisticsModule.cs"
                    break;
                }
#line 940 "StatisticsModule.cs"
            case 7:
            case 8:
            case 9:
            case 11:
            case 12:
            case 20:
#line 946 "StatisticsModule.cs"
                {
#line 947 "StatisticsModule.cs"
#line 947 "StatisticsModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 947 "StatisticsModule.cs"
                    bool csharp2cuda_temp_208;
#line 947 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_207) <= (0))))
                    {
#line 947 "StatisticsModule.cs"
                        int csharp2cuda_temp_209 = (first)->count;
#line 947 "StatisticsModule.cs"
                        int csharp2cuda_temp_210 = (second)->count;
#line 947 "StatisticsModule.cs"
                        csharp2cuda_temp_208 = ((csharp2cuda_temp_209) != (csharp2cuda_temp_210));
                    }
                    else
                    {
#line 947 "StatisticsModule.cs"
                        csharp2cuda_temp_208 = true;
                    }
                    if (csharp2cuda_temp_208)
#line 948 "StatisticsModule.cs"
                    {
#line 949 "StatisticsModule.cs"
#line 949 "StatisticsModule.cs"
                        int* csharp2cuda_temp_211 = &((output)->valid);
                        (*(csharp2cuda_temp_211) = 0);
#line 950 "StatisticsModule.cs"
                        break;
                    }
#line 952 "StatisticsModule.cs"
#line 952 "StatisticsModule.cs"
                    bool csharp2cuda_temp_212;
#line 952 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
                    {
#line 952 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = ((opcode) == (20));
                    }
                    else
                    {
#line 952 "StatisticsModule.cs"
                        csharp2cuda_temp_212 = true;
                    }
                    if (csharp2cuda_temp_212)
#line 953 "StatisticsModule.cs"
                    {
#line 954 "StatisticsModule.cs"
                        int csharp2cuda_temp_213 = (first)->count;
#line 954 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_213);
#line 955 "StatisticsModule.cs"
#line 955 "StatisticsModule.cs"
                        float* csharp2cuda_temp_214 = &((output)->scalar_value);
#line 955 "StatisticsModule.cs"
                        float csharp2cuda_temp_215;
#line 955 "StatisticsModule.cs"
                        if (((opcode) == (12)))
                        {
#line 955 "StatisticsModule.cs"
                            csharp2cuda_temp_215 = covariance;
                        }
                        else
                        {
#line 957 "StatisticsModule.cs"
                            int csharp2cuda_temp_216 = (first)->count;
#line 957 "StatisticsModule.cs"
                            int csharp2cuda_temp_217 = (first)->count;
#line 955 "StatisticsModule.cs"
                            csharp2cuda_temp_215 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_216))), __fsub_rn(((float)(csharp2cuda_temp_217)), 1.0f));
                        }
                        (*(csharp2cuda_temp_214) = csharp2cuda_temp_215);
                    }
                    else
                    {
#line 959 "StatisticsModule.cs"
                        if (((opcode) == (9)))
#line 960 "StatisticsModule.cs"
                        {
#line 961 "StatisticsModule.cs"
#line 961 "StatisticsModule.cs"
                            float* csharp2cuda_temp_218 = &((output)->scalar_value);
#line 961 "StatisticsModule.cs"
                            int csharp2cuda_temp_219 = (first)->count;
#line 961 "StatisticsModule.cs"
                            float csharp2cuda_temp_220 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_219);
                            (*(csharp2cuda_temp_218) = csharp2cuda_temp_220);
                        }
                        else
                        {
#line 963 "StatisticsModule.cs"
                            if (((opcode) == (7)))
#line 964 "StatisticsModule.cs"
                            {
#line 965 "StatisticsModule.cs"
#line 965 "StatisticsModule.cs"
                                float* csharp2cuda_temp_221 = &((output)->scalar_value);
#line 965 "StatisticsModule.cs"
                                int csharp2cuda_temp_222 = (first)->count;
#line 965 "StatisticsModule.cs"
                                float csharp2cuda_temp_223 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_222);
                                (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
                            }
                            else
#line 968 "StatisticsModule.cs"
                            {
#line 969 "StatisticsModule.cs"
                                int csharp2cuda_temp_224 = (first)->count;
#line 969 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_224);
#line 970 "StatisticsModule.cs"
#line 970 "StatisticsModule.cs"
                                float* csharp2cuda_temp_225 = &((output)->scalar_value);
#line 970 "StatisticsModule.cs"
                                float csharp2cuda_temp_226;
#line 970 "StatisticsModule.cs"
                                if (((opcode) == (8)))
                                {
#line 970 "StatisticsModule.cs"
                                    csharp2cuda_temp_226 = __fmul_rn(correlation, correlation);
                                }
                                else
                                {
#line 970 "StatisticsModule.cs"
                                    csharp2cuda_temp_226 = correlation;
                                }
                                (*(csharp2cuda_temp_225) = csharp2cuda_temp_226);
                            }
                        }
                    }
#line 972 "StatisticsModule.cs"
                    break;
                }
#line 974 "StatisticsModule.cs"
            case 10:
#line 975 "StatisticsModule.cs"
                {
#line 976 "StatisticsModule.cs"
#line 976 "StatisticsModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
#line 976 "StatisticsModule.cs"
                    bool csharp2cuda_temp_228;
#line 976 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_227) <= (0))))
                    {
#line 976 "StatisticsModule.cs"
                        csharp2cuda_temp_228 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 976 "StatisticsModule.cs"
                        csharp2cuda_temp_228 = true;
                    }
                    if (csharp2cuda_temp_228)
#line 977 "StatisticsModule.cs"
                    {
#line 978 "StatisticsModule.cs"
#line 978 "StatisticsModule.cs"
                        int* csharp2cuda_temp_229 = &((output)->valid);
                        (*(csharp2cuda_temp_229) = 0);
#line 979 "StatisticsModule.cs"
                        break;
                    }
#line 981 "StatisticsModule.cs"
                    float* sorted = scratch;
#line 982 "StatisticsModule.cs"
                    int csharp2cuda_temp_230 = (first)->count;
#line 982 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_230);
#line 983 "StatisticsModule.cs"
#line 983 "StatisticsModule.cs"
                    int csharp2cuda_temp_231 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_231, sorted, false);
#line 984 "StatisticsModule.cs"
                    int csharp2cuda_temp_232 = (first)->count;
#line 984 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_232, 0.5f);
#line 985 "StatisticsModule.cs"
                    {
#line 985 "StatisticsModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 985 "StatisticsModule.cs"
                            int csharp2cuda_temp_234 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_234))))
                                break;
#line 986 "StatisticsModule.cs"
#line 986 "StatisticsModule.cs"
                            float* csharp2cuda_temp_235 = &((deviations)[index]);
#line 986 "StatisticsModule.cs"
                            float csharp2cuda_temp_236 = (a)[index];
                            (*(csharp2cuda_temp_235) = fabsf(__fsub_rn(csharp2cuda_temp_236, median)));
#line 985 "StatisticsModule.cs"
                            int* csharp2cuda_temp_233 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_233));
                        }
                    }
#line 987 "StatisticsModule.cs"
#line 987 "StatisticsModule.cs"
                    int csharp2cuda_temp_237 = (first)->count;
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_237, sorted, false);
#line 988 "StatisticsModule.cs"
#line 988 "StatisticsModule.cs"
                    float* csharp2cuda_temp_238 = &((output)->scalar_value);
#line 988 "StatisticsModule.cs"
                    int csharp2cuda_temp_239 = (first)->count;
#line 988 "StatisticsModule.cs"
                    float csharp2cuda_temp_240 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_239, 0.5f);
                    (*(csharp2cuda_temp_238) = csharp2cuda_temp_240);
#line 989 "StatisticsModule.cs"
                    break;
                }
#line 991 "StatisticsModule.cs"
            case 13:
            case 14:
#line 993 "StatisticsModule.cs"
#line 995 "StatisticsModule.cs"
                int csharp2cuda_temp_241 = (first)->count;
#line 997 "StatisticsModule.cs"
                float* csharp2cuda_temp_242 = &((output)->scalar_value);
#line 993 "StatisticsModule.cs"
                bool csharp2cuda_temp_243 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_241, ((opcode) == (13)), csharp2cuda_temp_242);
                if ((!(csharp2cuda_temp_243)))
                {
#line 998 "StatisticsModule.cs"
#line 998 "StatisticsModule.cs"
                    int* csharp2cuda_temp_244 = &((output)->valid);
                    (*(csharp2cuda_temp_244) = 0);
                }
#line 999 "StatisticsModule.cs"
                break;
#line 1000 "StatisticsModule.cs"
            case 15:
            case 16:
            case 21:
            case 22:
#line 1004 "StatisticsModule.cs"
                {
#line 1005 "StatisticsModule.cs"
#line 1005 "StatisticsModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
                    if (((csharp2cuda_temp_245) <= (0)))
#line 1006 "StatisticsModule.cs"
                    {
#line 1007 "StatisticsModule.cs"
#line 1007 "StatisticsModule.cs"
                        int* csharp2cuda_temp_246 = &((output)->valid);
                        (*(csharp2cuda_temp_246) = 0);
#line 1008 "StatisticsModule.cs"
                        break;
                    }
#line 1010 "StatisticsModule.cs"
#line 1010 "StatisticsModule.cs"
                    bool csharp2cuda_temp_247;
#line 1010 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
                    {
#line 1010 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = ((opcode) == (21));
                    }
                    else
                    {
#line 1010 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = true;
                    }
                    if (csharp2cuda_temp_247)
#line 1011 "StatisticsModule.cs"
                    {
#line 1012 "StatisticsModule.cs"
#line 1012 "StatisticsModule.cs"
                        float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 1012 "StatisticsModule.cs"
                        int csharp2cuda_temp_249 = (first)->count;
#line 1012 "StatisticsModule.cs"
                        float csharp2cuda_temp_250 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_249, ((opcode) == (21)));
                        (*(csharp2cuda_temp_248) = csharp2cuda_temp_250);
#line 1013 "StatisticsModule.cs"
                        break;
                    }
#line 1015 "StatisticsModule.cs"
#line 1015 "StatisticsModule.cs"
                    float* csharp2cuda_temp_251 = &((output)->scalar_value);
#line 1015 "StatisticsModule.cs"
                    int csharp2cuda_temp_252 = (first)->count;
#line 1015 "StatisticsModule.cs"
                    float csharp2cuda_temp_253 = mathblocks_statistics_variance(a, csharp2cuda_temp_252, ((opcode) == (22)));
                    (*(csharp2cuda_temp_251) = csharp2cuda_temp_253);
#line 1016 "StatisticsModule.cs"
                    break;
                }
#line 1018 "StatisticsModule.cs"
            case 17:
#line 1019 "StatisticsModule.cs"
                {
#line 1020 "StatisticsModule.cs"
#line 1020 "StatisticsModule.cs"
                    int csharp2cuda_temp_254 = (first)->count;
#line 1020 "StatisticsModule.cs"
                    bool csharp2cuda_temp_255;
#line 1020 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_254) <= (0))))
                    {
#line 1020 "StatisticsModule.cs"
                        csharp2cuda_temp_255 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1020 "StatisticsModule.cs"
                        csharp2cuda_temp_255 = true;
                    }
                    if (csharp2cuda_temp_255)
#line 1021 "StatisticsModule.cs"
                    {
#line 1022 "StatisticsModule.cs"
#line 1022 "StatisticsModule.cs"
                        int* csharp2cuda_temp_256 = &((output)->valid);
                        (*(csharp2cuda_temp_256) = 0);
#line 1023 "StatisticsModule.cs"
                        break;
                    }
#line 1025 "StatisticsModule.cs"
                    int csharp2cuda_temp_257 = (first)->count;
#line 1025 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_averages(a, csharp2cuda_temp_257, scratch);
#line 1026 "StatisticsModule.cs"
#line 1026 "StatisticsModule.cs"
                    float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 1026 "StatisticsModule.cs"
                    float csharp2cuda_temp_259 = mathblocks_statistics_median(scratch, count);
                    (*(csharp2cuda_temp_258) = csharp2cuda_temp_259);
#line 1027 "StatisticsModule.cs"
                    break;
                }
#line 1029 "StatisticsModule.cs"
            case 19:
#line 1030 "StatisticsModule.cs"
#line 1030 "StatisticsModule.cs"
                float* csharp2cuda_temp_260 = &((output)->scalar_value);
#line 1030 "StatisticsModule.cs"
                int csharp2cuda_temp_261 = (first)->count;
                (*(csharp2cuda_temp_260) = mathblocks_root_mean_square(a, csharp2cuda_temp_261));
#line 1031 "StatisticsModule.cs"
                break;
#line 1032 "StatisticsModule.cs"
            case 23:
#line 1033 "StatisticsModule.cs"
                {
#line 1034 "StatisticsModule.cs"
#line 1034 "StatisticsModule.cs"
                    int csharp2cuda_temp_262 = (first)->count;
#line 1034 "StatisticsModule.cs"
                    bool csharp2cuda_temp_263;
#line 1034 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_262) <= (0))))
                    {
#line 1034 "StatisticsModule.cs"
                        int csharp2cuda_temp_264 = (first)->count;
#line 1034 "StatisticsModule.cs"
                        int csharp2cuda_temp_265 = (second)->count;
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = ((csharp2cuda_temp_264) != (csharp2cuda_temp_265));
                    }
                    else
                    {
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_263 = true;
                    }
#line 1034 "StatisticsModule.cs"
                    bool csharp2cuda_temp_266;
#line 1034 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_263))
                    {
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_266 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_266 = true;
                    }
                    if (csharp2cuda_temp_266)
#line 1035 "StatisticsModule.cs"
                    {
#line 1036 "StatisticsModule.cs"
#line 1036 "StatisticsModule.cs"
                        int* csharp2cuda_temp_267 = &((output)->valid);
                        (*(csharp2cuda_temp_267) = 0);
#line 1037 "StatisticsModule.cs"
                        break;
                    }
#line 1040 "StatisticsModule.cs"
                    float* left_ranks = scratch;
#line 1041 "StatisticsModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 1041 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_268);
#line 1042 "StatisticsModule.cs"
#line 1042 "StatisticsModule.cs"
                    float* csharp2cuda_temp_269 = &((output)->scalar_value);
#line 1045 "StatisticsModule.cs"
                    int csharp2cuda_temp_270 = (first)->count;
#line 1042 "StatisticsModule.cs"
                    float csharp2cuda_temp_271 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_270);
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_271);
#line 1046 "StatisticsModule.cs"
                    break;
                }
#line 1048 "StatisticsModule.cs"
            case 24:
#line 1049 "StatisticsModule.cs"
                {
#line 1050 "StatisticsModule.cs"
#line 1050 "StatisticsModule.cs"
                    int csharp2cuda_temp_272 = (first)->count;
#line 1050 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (second)->count;
#line 1050 "StatisticsModule.cs"
                    bool csharp2cuda_temp_274;
#line 1050 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_272) != (csharp2cuda_temp_273))))
                    {
#line 1050 "StatisticsModule.cs"
                        csharp2cuda_temp_274 = ((((void*)(scratch))) == (((void*)(nullptr))));
                    }
                    else
                    {
#line 1050 "StatisticsModule.cs"
                        csharp2cuda_temp_274 = true;
                    }
                    if (csharp2cuda_temp_274)
#line 1051 "StatisticsModule.cs"
                    {
#line 1052 "StatisticsModule.cs"
#line 1052 "StatisticsModule.cs"
                        int* csharp2cuda_temp_275 = &((output)->valid);
                        (*(csharp2cuda_temp_275) = 0);
#line 1053 "StatisticsModule.cs"
                        break;
                    }
#line 1055 "StatisticsModule.cs"
                    int csharp2cuda_temp_276 = (first)->count;
#line 1055 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_276, scratch);
#line 1056 "StatisticsModule.cs"
                    if (((count) <= (0)))
                    {
#line 1057 "StatisticsModule.cs"
#line 1057 "StatisticsModule.cs"
                        int* csharp2cuda_temp_277 = &((output)->valid);
                        (*(csharp2cuda_temp_277) = 0);
                    }
                    else
                    {
#line 1059 "StatisticsModule.cs"
#line 1059 "StatisticsModule.cs"
                        float* csharp2cuda_temp_278 = &((output)->scalar_value);
#line 1059 "StatisticsModule.cs"
                        float csharp2cuda_temp_279 = mathblocks_statistics_median(scratch, count);
                        (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
                    }
#line 1060 "StatisticsModule.cs"
                    break;
                }
#line 1062 "StatisticsModule.cs"
            case 25:
            case 26:
#line 1064 "StatisticsModule.cs"
#line 1064 "StatisticsModule.cs"
                int csharp2cuda_temp_280 = (first)->count;
#line 1064 "StatisticsModule.cs"
                int csharp2cuda_temp_281 = (second)->count;
#line 1064 "StatisticsModule.cs"
                bool csharp2cuda_temp_282;
#line 1064 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_280) != (csharp2cuda_temp_281))))
                {
#line 1068 "StatisticsModule.cs"
                    int csharp2cuda_temp_283 = (first)->count;
#line 1069 "StatisticsModule.cs"
                    int csharp2cuda_temp_284 = (second)->count;
#line 1071 "StatisticsModule.cs"
                    float* csharp2cuda_temp_285 = &((output)->scalar_value);
#line 1065 "StatisticsModule.cs"
                    bool csharp2cuda_temp_286 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_283, csharp2cuda_temp_284, ((opcode) == (26)), csharp2cuda_temp_285);
#line 1064 "StatisticsModule.cs"
                    csharp2cuda_temp_282 = (!(csharp2cuda_temp_286));
                }
                else
                {
#line 1064 "StatisticsModule.cs"
                    csharp2cuda_temp_282 = true;
                }
                if (csharp2cuda_temp_282)
                {
#line 1072 "StatisticsModule.cs"
#line 1072 "StatisticsModule.cs"
                    int* csharp2cuda_temp_287 = &((output)->valid);
                    (*(csharp2cuda_temp_287) = 0);
                }
#line 1073 "StatisticsModule.cs"
                break;
        }
#line 1075 "StatisticsModule.cs"
#line 1075 "StatisticsModule.cs"
        bool csharp2cuda_temp_288 = (output)->valid;
#line 1075 "StatisticsModule.cs"
        bool csharp2cuda_temp_289;
#line 1075 "StatisticsModule.cs"
        if (csharp2cuda_temp_288)
        {
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_289 = ((opcode) != (2));
        }
        else
        {
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_289 = false;
        }
#line 1075 "StatisticsModule.cs"
        bool csharp2cuda_temp_290;
#line 1075 "StatisticsModule.cs"
        if (csharp2cuda_temp_289)
        {
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_290 = ((opcode) != (4));
        }
        else
        {
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_290 = false;
        }
#line 1075 "StatisticsModule.cs"
        bool csharp2cuda_temp_291;
#line 1075 "StatisticsModule.cs"
        if (csharp2cuda_temp_290)
        {
#line 1075 "StatisticsModule.cs"
            float csharp2cuda_temp_292 = (output)->scalar_value;
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_291 = (!(isfinite(csharp2cuda_temp_292)));
        }
        else
        {
#line 1075 "StatisticsModule.cs"
            csharp2cuda_temp_291 = false;
        }
        if (csharp2cuda_temp_291)
        {
#line 1076 "StatisticsModule.cs"
#line 1076 "StatisticsModule.cs"
            int* csharp2cuda_temp_293 = &((output)->valid);
            (*(csharp2cuda_temp_293) = 0);
        }
    }
}

#line 197 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 202 "StatisticsModule.cs"
{
#line 203 "StatisticsModule.cs"
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
#line 204 "StatisticsModule.cs"
#line 204 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = __fdiv_rn(covariance_square, denominator);
    return mathblocks_square_root(csharp2cuda_temp_0);
}

#line 341 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 343 "StatisticsModule.cs"
{
#line 344 "StatisticsModule.cs"
    long long pairs = ((long long)(0));
#line 345 "StatisticsModule.cs"
    int run_start = 0;
#line 346 "StatisticsModule.cs"
    float run_value = (sorted)[0];
#line 347 "StatisticsModule.cs"
    {
#line 347 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 348 "StatisticsModule.cs"
            {
#line 349 "StatisticsModule.cs"
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
#line 350 "StatisticsModule.cs"
                if (((current) != (run_value)))
#line 351 "StatisticsModule.cs"
                {
#line 352 "StatisticsModule.cs"
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
#line 353 "StatisticsModule.cs"
#line 353 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 353 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 353 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 354 "StatisticsModule.cs"
#line 354 "StatisticsModule.cs"
                    int* csharp2cuda_temp_4 = &(run_start);
                    (*(csharp2cuda_temp_4) = index);
#line 355 "StatisticsModule.cs"
#line 355 "StatisticsModule.cs"
                    float* csharp2cuda_temp_5 = &(run_value);
                    (*(csharp2cuda_temp_5) = current);
                }
            }
#line 347 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 358 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
#line 359 "StatisticsModule.cs"
#line 359 "StatisticsModule.cs"
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
}

#line 439 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 447 "StatisticsModule.cs"
{
#line 448 "StatisticsModule.cs"
    if (((count) <= (1)))
#line 449 "StatisticsModule.cs"
    {
#line 450 "StatisticsModule.cs"
#line 450 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
#line 451 "StatisticsModule.cs"
        return false;
    }
#line 453 "StatisticsModule.cs"
    if (((count) <= (24)))
#line 454 "StatisticsModule.cs"
    {
#line 455 "StatisticsModule.cs"
        long long concordant_small = ((long long)(0));
#line 456 "StatisticsModule.cs"
        long long discordant_small = ((long long)(0));
#line 457 "StatisticsModule.cs"
        long long left_ties_small = ((long long)(0));
#line 458 "StatisticsModule.cs"
        long long right_ties_small = ((long long)(0));
#line 459 "StatisticsModule.cs"
        {
#line 459 "StatisticsModule.cs"
            int first = 0;
            while (true)
            {
                if (!(((first) < (csharp2cuda_i32_sub(count, 1)))))
                    break;
#line 460 "StatisticsModule.cs"
                {
#line 461 "StatisticsModule.cs"
                    float x_first = (left_values)[first];
#line 462 "StatisticsModule.cs"
                    float y_first = (right_values)[first];
#line 463 "StatisticsModule.cs"
                    {
#line 463 "StatisticsModule.cs"
                        int second = csharp2cuda_i32_add(first, 1);
                        while (true)
                        {
                            if (!(((second) < (count))))
                                break;
#line 464 "StatisticsModule.cs"
                            {
#line 465 "StatisticsModule.cs"
                                float x_second = (left_values)[second];
#line 466 "StatisticsModule.cs"
                                float y_second = (right_values)[second];
#line 467 "StatisticsModule.cs"
                                if (((x_first) == (x_second)))
#line 468 "StatisticsModule.cs"
                                {
#line 469 "StatisticsModule.cs"
                                    if (((y_first) != (y_second)))
                                    {
#line 470 "StatisticsModule.cs"
#line 470 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_3 = &(left_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_3));
                                    }
                                }
                                else
                                {
#line 472 "StatisticsModule.cs"
                                    if (((y_first) == (y_second)))
#line 473 "StatisticsModule.cs"
                                    {
#line 474 "StatisticsModule.cs"
#line 474 "StatisticsModule.cs"
                                        long long* csharp2cuda_temp_4 = &(right_ties_small);
                                        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_4));
                                    }
                                    else
                                    {
#line 476 "StatisticsModule.cs"
                                        if (((((x_first) < (x_second))) == (((y_first) < (y_second)))))
#line 477 "StatisticsModule.cs"
                                        {
#line 478 "StatisticsModule.cs"
#line 478 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_5 = &(concordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
                                        }
                                        else
#line 481 "StatisticsModule.cs"
                                        {
#line 482 "StatisticsModule.cs"
#line 482 "StatisticsModule.cs"
                                            long long* csharp2cuda_temp_6 = &(discordant_small);
                                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_6));
                                        }
                                    }
                                }
                            }
#line 463 "StatisticsModule.cs"
                            int* csharp2cuda_temp_2 = &(second);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                        }
                    }
                }
#line 459 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(first);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 486 "StatisticsModule.cs"
#line 486 "StatisticsModule.cs"
        float* csharp2cuda_temp_7 = value;
#line 486 "StatisticsModule.cs"
        float csharp2cuda_temp_8 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant_small, discordant_small))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), left_ties_small))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant_small, discordant_small), right_ties_small))))));
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 490 "StatisticsModule.cs"
#line 490 "StatisticsModule.cs"
        float csharp2cuda_temp_9 = *(value);
        return isfinite(csharp2cuda_temp_9);
    }
#line 492 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
#line 493 "StatisticsModule.cs"
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
#line 494 "StatisticsModule.cs"
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
#line 495 "StatisticsModule.cs"
    float* csharp2cuda_temp_10;
#line 495 "StatisticsModule.cs"
    if (((((void*)(ordered))) == (((void*)(first_half)))))
    {
#line 495 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(second_half));
    }
    else
    {
#line 495 "StatisticsModule.cs"
        csharp2cuda_temp_10 = ((float*)(first_half));
    }
#line 495 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_10;
#line 496 "StatisticsModule.cs"
    float* y_buffer = ((float*)(ordered));
#line 498 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
#line 499 "StatisticsModule.cs"
    long long joint_ties = ((long long)(0));
#line 500 "StatisticsModule.cs"
    int x_run_start = 0;
#line 501 "StatisticsModule.cs"
    int joint_run_start = 0;
#line 502 "StatisticsModule.cs"
    int first_item = (ordered)[0];
#line 503 "StatisticsModule.cs"
    float x_run_value = (left_values)[first_item];
#line 504 "StatisticsModule.cs"
    float y_joint_value = (right_values)[first_item];
#line 505 "StatisticsModule.cs"
#line 505 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = &((y_values)[0]);
    (*(csharp2cuda_temp_11) = y_joint_value);
#line 506 "StatisticsModule.cs"
    {
#line 506 "StatisticsModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 507 "StatisticsModule.cs"
            {
#line 508 "StatisticsModule.cs"
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
#line 509 "StatisticsModule.cs"
                float current_x = (left_values)[item];
#line 510 "StatisticsModule.cs"
                float current_y = (right_values)[item];
#line 511 "StatisticsModule.cs"
#line 511 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
                (*(csharp2cuda_temp_13) = current_y);
#line 512 "StatisticsModule.cs"
                if (((current_x) != (x_run_value)))
#line 513 "StatisticsModule.cs"
                {
#line 514 "StatisticsModule.cs"
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
#line 515 "StatisticsModule.cs"
#line 515 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_14 = &(left_group_pairs);
#line 515 "StatisticsModule.cs"
                    long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 515 "StatisticsModule.cs"
                    long long csharp2cuda_temp_16 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
#line 516 "StatisticsModule.cs"
#line 516 "StatisticsModule.cs"
                    int* csharp2cuda_temp_17 = &(x_run_start);
                    (*(csharp2cuda_temp_17) = index);
#line 517 "StatisticsModule.cs"
#line 517 "StatisticsModule.cs"
                    float* csharp2cuda_temp_18 = &(x_run_value);
                    (*(csharp2cuda_temp_18) = current_x);
#line 518 "StatisticsModule.cs"
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 519 "StatisticsModule.cs"
#line 519 "StatisticsModule.cs"
                    long long* csharp2cuda_temp_19 = &(joint_ties);
#line 519 "StatisticsModule.cs"
                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 519 "StatisticsModule.cs"
                    long long csharp2cuda_temp_21 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 520 "StatisticsModule.cs"
#line 520 "StatisticsModule.cs"
                    int* csharp2cuda_temp_22 = &(joint_run_start);
                    (*(csharp2cuda_temp_22) = index);
#line 521 "StatisticsModule.cs"
#line 521 "StatisticsModule.cs"
                    float* csharp2cuda_temp_23 = &(y_joint_value);
                    (*(csharp2cuda_temp_23) = current_y);
                }
                else
                {
#line 523 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
#line 524 "StatisticsModule.cs"
                    {
#line 525 "StatisticsModule.cs"
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
#line 526 "StatisticsModule.cs"
#line 526 "StatisticsModule.cs"
                        long long* csharp2cuda_temp_24 = &(joint_ties);
#line 526 "StatisticsModule.cs"
                        long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 526 "StatisticsModule.cs"
                        long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
                        (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 527 "StatisticsModule.cs"
#line 527 "StatisticsModule.cs"
                        int* csharp2cuda_temp_27 = &(joint_run_start);
                        (*(csharp2cuda_temp_27) = index);
#line 528 "StatisticsModule.cs"
#line 528 "StatisticsModule.cs"
                        float* csharp2cuda_temp_28 = &(y_joint_value);
                        (*(csharp2cuda_temp_28) = current_y);
                    }
                }
            }
#line 506 "StatisticsModule.cs"
            int* csharp2cuda_temp_12 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 531 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
#line 532 "StatisticsModule.cs"
#line 532 "StatisticsModule.cs"
    long long* csharp2cuda_temp_29 = &(left_group_pairs);
#line 532 "StatisticsModule.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 532 "StatisticsModule.cs"
    long long csharp2cuda_temp_31 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, csharp2cuda_temp_31));
#line 533 "StatisticsModule.cs"
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
#line 534 "StatisticsModule.cs"
#line 534 "StatisticsModule.cs"
    long long* csharp2cuda_temp_32 = &(joint_ties);
#line 534 "StatisticsModule.cs"
    long long csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 534 "StatisticsModule.cs"
    long long csharp2cuda_temp_34 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
    (*(csharp2cuda_temp_32) = csharp2cuda_i64_add(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 535 "StatisticsModule.cs"
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 537 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
#line 538 "StatisticsModule.cs"
    long long* csharp2cuda_temp_35 = &(discordant);
#line 538 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_35);
#line 539 "StatisticsModule.cs"
    long long csharp2cuda_temp_36 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 539 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_36, joint_ties);
#line 540 "StatisticsModule.cs"
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
#line 541 "StatisticsModule.cs"
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
#line 542 "StatisticsModule.cs"
#line 542 "StatisticsModule.cs"
    float* csharp2cuda_temp_37 = value;
#line 542 "StatisticsModule.cs"
    float csharp2cuda_temp_38 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
    (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
#line 546 "StatisticsModule.cs"
#line 546 "StatisticsModule.cs"
    float csharp2cuda_temp_39 = *(value);
    return isfinite(csharp2cuda_temp_39);
}

#line 174 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count)
#line 179 "StatisticsModule.cs"
{
#line 180 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 181 "StatisticsModule.cs"
    float y_scale = mathblocks_square_values_scale(y, count, 47);
#line 182 "StatisticsModule.cs"
    float slope = mathblocks_statistics_scaled_slope(x, y, count, x_scale, y_scale);
#line 183 "StatisticsModule.cs"
    float x_mean = __fdiv_rn(mathblocks_scaled_sum(x, count, x_scale), ((float)(count)));
#line 184 "StatisticsModule.cs"
    float y_mean = __fdiv_rn(mathblocks_scaled_sum(y, count, y_scale), ((float)(count)));
#line 185 "StatisticsModule.cs"
    return __fdiv_rn(__fsub_rn(y_mean, __fmul_rn(slope, x_mean)), y_scale);
}

#line 162 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 167 "StatisticsModule.cs"
{
#line 168 "StatisticsModule.cs"
    float x_scale = mathblocks_square_values_scale(x, count, 47);
#line 169 "StatisticsModule.cs"
    float y_scale = mathblocks_square_values_scale(y, count, 47);
#line 170 "StatisticsModule.cs"
#line 170 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_slope(x, y, count, x_scale, y_scale);
    return mathblocks_rescale(csharp2cuda_temp_0, x_scale, y_scale);
}

#line 68 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 70 "StatisticsModule.cs"
{
#line 71 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
}

#line 257 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 259 "StatisticsModule.cs"
{
#line 260 "StatisticsModule.cs"
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
#line 261 "StatisticsModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 321 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 328 "StatisticsModule.cs"
{
#line 329 "StatisticsModule.cs"
    int order = 0;
#line 330 "StatisticsModule.cs"
#line 330 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 330 "StatisticsModule.cs"
    if (!(((count) <= (0))))
    {
#line 331 "StatisticsModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 331 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 330 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 330 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 332 "StatisticsModule.cs"
        return false;
    }
#line 333 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 333 "StatisticsModule.cs"
    if (central)
    {
#line 333 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
    }
    else
    {
#line 333 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
    }
#line 333 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
#line 334 "StatisticsModule.cs"
    float sum = 0.0f;
#line 335 "StatisticsModule.cs"
    {
#line 335 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 336 "StatisticsModule.cs"
#line 336 "StatisticsModule.cs"
            float* csharp2cuda_temp_5 = &(sum);
#line 336 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 336 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 335 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 337 "StatisticsModule.cs"
#line 337 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 337 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 338 "StatisticsModule.cs"
#line 338 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(value);
    return isfinite(csharp2cuda_temp_10);
}

#line 626 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_averages(
    const float* values,
    int count,
    float* averages)
#line 631 "StatisticsModule.cs"
{
#line 632 "StatisticsModule.cs"
    int average_count = 0;
#line 633 "StatisticsModule.cs"
    {
#line 633 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 634 "StatisticsModule.cs"
            {
#line 634 "StatisticsModule.cs"
                int right = left;
                while (true)
                {
                    if (!(((right) < (count))))
                        break;
#line 635 "StatisticsModule.cs"
#line 635 "StatisticsModule.cs"
                    int* csharp2cuda_temp_2 = &(average_count);
#line 635 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 635 "StatisticsModule.cs"
                    float* csharp2cuda_temp_4 = &((averages)[csharp2cuda_temp_3]);
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[left];
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_6 = (values)[right];
#line 635 "StatisticsModule.cs"
                    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6), 2.0f);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 634 "StatisticsModule.cs"
                    int* csharp2cuda_temp_1 = &(right);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 633 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 636 "StatisticsModule.cs"
    return average_count;
}

#line 641 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 647 "StatisticsModule.cs"
{
#line 648 "StatisticsModule.cs"
    int slope_count = 0;
#line 649 "StatisticsModule.cs"
    {
#line 649 "StatisticsModule.cs"
        int left = 0;
        while (true)
        {
            if (!(((left) < (count))))
                break;
#line 650 "StatisticsModule.cs"
            {
#line 651 "StatisticsModule.cs"
                {
#line 651 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
                    while (true)
                    {
                        if (!(((right) < (count))))
                            break;
#line 652 "StatisticsModule.cs"
                        {
#line 653 "StatisticsModule.cs"
                            float csharp2cuda_temp_2 = (x)[right];
#line 653 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 653 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 655 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
                            {
#line 656 "StatisticsModule.cs"
                                return csharp2cuda_i32_neg(1);
                            }
#line 657 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
#line 658 "StatisticsModule.cs"
                            {
#line 659 "StatisticsModule.cs"
                                float csharp2cuda_temp_4 = (y)[right];
#line 659 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 659 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 660 "StatisticsModule.cs"
                                float slope = __fdiv_rn(rise, difference);
#line 661 "StatisticsModule.cs"
#line 661 "StatisticsModule.cs"
                                bool csharp2cuda_temp_6;
#line 661 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
                                {
#line 661 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
                                }
                                else
                                {
#line 661 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
                                }
                                if (csharp2cuda_temp_6)
                                {
#line 662 "StatisticsModule.cs"
                                    return csharp2cuda_i32_neg(1);
                                }
#line 663 "StatisticsModule.cs"
#line 663 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 663 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 663 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
                                (*(csharp2cuda_temp_9) = slope);
                            }
                        }
#line 651 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 649 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 667 "StatisticsModule.cs"
    return slope_count;
}

#line 207 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 212 "StatisticsModule.cs"
{
#line 214 "StatisticsModule.cs"
    float left_scale = mathblocks_square_values_scale(left, count, 16);
#line 215 "StatisticsModule.cs"
    float right_scale = mathblocks_square_values_scale(right, count, 16);
#line 216 "StatisticsModule.cs"
#line 217 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale);
#line 218 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(left, count, left_scale);
#line 219 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = mathblocks_statistics_scaled_variance(right, count, right_scale);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
}

#line 136 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 141 "StatisticsModule.cs"
{
#line 142 "StatisticsModule.cs"
    float left_scale = mathblocks_square_values_scale(left, count, 47);
#line 143 "StatisticsModule.cs"
    float right_scale = mathblocks_square_values_scale(right, count, 47);
#line 144 "StatisticsModule.cs"
#line 145 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(left, right, count, left_scale, right_scale);
    return mathblocks_divide_scales(csharp2cuda_temp_0, left_scale, right_scale);
}

#line 284 "StatisticsModule.cs"
__device__ void mathblocks_statistics_rank(
    const float* values,
    int count,
    float* result)
#line 289 "StatisticsModule.cs"
{
#line 290 "StatisticsModule.cs"
    {
#line 290 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 291 "StatisticsModule.cs"
#line 291 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 291 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = mathblocks_statistics_rank_at(values, count, index);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 290 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 266 "StatisticsModule.cs"
__device__ float mathblocks_statistics_rank_at(
    const float* values,
    int count,
    int index)
#line 271 "StatisticsModule.cs"
{
#line 272 "StatisticsModule.cs"
    int lower = 0;
#line 273 "StatisticsModule.cs"
    int equal = 0;
#line 274 "StatisticsModule.cs"
    {
#line 274 "StatisticsModule.cs"
        int candidate = 0;
        while (true)
        {
            if (!(((candidate) < (count))))
                break;
#line 275 "StatisticsModule.cs"
            {
#line 276 "StatisticsModule.cs"
#line 276 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[candidate];
#line 276 "StatisticsModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 277 "StatisticsModule.cs"
#line 277 "StatisticsModule.cs"
                    int* csharp2cuda_temp_3 = &(lower);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 278 "StatisticsModule.cs"
#line 278 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[candidate];
#line 278 "StatisticsModule.cs"
                    float csharp2cuda_temp_5 = (values)[index];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 279 "StatisticsModule.cs"
#line 279 "StatisticsModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 274 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(candidate);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 281 "StatisticsModule.cs"
#line 281 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_7);
}

#line 120 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_covariance(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale)
#line 127 "StatisticsModule.cs"
{
#line 128 "StatisticsModule.cs"
    float left_mean = __fdiv_rn(mathblocks_scaled_sum(left, count, left_scale), ((float)(count)));
#line 129 "StatisticsModule.cs"
    float right_mean = __fdiv_rn(mathblocks_scaled_sum(right, count, right_scale), ((float)(count)));
#line 130 "StatisticsModule.cs"
    float sum = 0.0f;
#line 131 "StatisticsModule.cs"
    {
#line 131 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 132 "StatisticsModule.cs"
#line 132 "StatisticsModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 132 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 132 "StatisticsModule.cs"
            float csharp2cuda_temp_3 = (left)[index];
#line 132 "StatisticsModule.cs"
            float csharp2cuda_temp_4 = (right)[index];
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, __fmul_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_3, left_scale), left_mean), __fsub_rn(__fmul_rn(csharp2cuda_temp_4, right_scale), right_mean))));
#line 131 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 133 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 149 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_slope(
    const float* x,
    const float* y,
    int count,
    float x_scale,
    float y_scale)
#line 156 "StatisticsModule.cs"
{
#line 157 "StatisticsModule.cs"
#line 157 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = mathblocks_statistics_scaled_covariance(x, y, count, x_scale, y_scale);
#line 158 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scaled_variance(x, count, x_scale);
    return __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
}

#line 75 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale)
#line 80 "StatisticsModule.cs"
{
#line 81 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 82 "StatisticsModule.cs"
    float sum = 0.0f;
#line 83 "StatisticsModule.cs"
    {
#line 83 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 84 "StatisticsModule.cs"
            {
#line 85 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 85 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 86 "StatisticsModule.cs"
#line 86 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(sum);
#line 86 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 83 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 88 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
}

#line 549 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 555 "StatisticsModule.cs"
{
#line 556 "StatisticsModule.cs"
    if (((count) <= (0)))
    {
#line 557 "StatisticsModule.cs"
        return false;
    }
#line 559 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 560 "StatisticsModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 561 "StatisticsModule.cs"
    float second_moment = 0.0f;
#line 562 "StatisticsModule.cs"
    float higher_moment = 0.0f;
#line 563 "StatisticsModule.cs"
    {
#line 563 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 564 "StatisticsModule.cs"
            {
#line 565 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 565 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 566 "StatisticsModule.cs"
                float square = __fmul_rn(difference, difference);
#line 567 "StatisticsModule.cs"
#line 567 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(second_moment);
#line 567 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
#line 568 "StatisticsModule.cs"
#line 568 "StatisticsModule.cs"
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 568 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 568 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 568 "StatisticsModule.cs"
                if (kurtosis)
                {
#line 568 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
                }
                else
                {
#line 568 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
            }
#line 563 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 570 "StatisticsModule.cs"
#line 570 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 570 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
#line 571 "StatisticsModule.cs"
#line 571 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 571 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
#line 572 "StatisticsModule.cs"
#line 572 "StatisticsModule.cs"
    float* csharp2cuda_temp_11 = value;
#line 572 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 572 "StatisticsModule.cs"
    if (kurtosis)
    {
#line 573 "StatisticsModule.cs"
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 572 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
    }
    else
    {
#line 572 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 575 "StatisticsModule.cs"
#line 575 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
    return isfinite(csharp2cuda_temp_14);
}

#line 232 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 238 "StatisticsModule.cs"
{
#line 239 "StatisticsModule.cs"
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
}

#line 362 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 369 "StatisticsModule.cs"
{
#line 370 "StatisticsModule.cs"
    long long count_inversions = ((long long)(0));
#line 371 "StatisticsModule.cs"
    const int run_width = 8;
#line 372 "StatisticsModule.cs"
    {
#line 372 "StatisticsModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 373 "StatisticsModule.cs"
            {
#line 374 "StatisticsModule.cs"
                int csharp2cuda_temp_2;
#line 374 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 374 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 374 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 374 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 375 "StatisticsModule.cs"
                {
#line 375 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 376 "StatisticsModule.cs"
                        {
#line 377 "StatisticsModule.cs"
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
#line 378 "StatisticsModule.cs"
                            int position = index;
#line 379 "StatisticsModule.cs"
                            while (true)
                            {
#line 379 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 379 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
                                {
#line 379 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 379 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
                                }
                                else
                                {
#line 379 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
                                }
                                if (!(csharp2cuda_temp_4))
                                    break;
#line 380 "StatisticsModule.cs"
                                {
#line 381 "StatisticsModule.cs"
#line 381 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 381 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 382 "StatisticsModule.cs"
#line 382 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_8 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
                                }
                            }
#line 384 "StatisticsModule.cs"
#line 384 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_9) = current);
#line 385 "StatisticsModule.cs"
#line 385 "StatisticsModule.cs"
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 385 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
                        }
#line 375 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                    }
                }
            }
#line 372 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 372 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 388 "StatisticsModule.cs"
    if (((count) <= (run_width)))
#line 389 "StatisticsModule.cs"
    {
#line 390 "StatisticsModule.cs"
#line 390 "StatisticsModule.cs"
        long long* csharp2cuda_temp_12 = inversions;
        (*(csharp2cuda_temp_12) = count_inversions);
#line 391 "StatisticsModule.cs"
        return values;
    }
#line 393 "StatisticsModule.cs"
    float* source = values;
#line 394 "StatisticsModule.cs"
    float* target = buffer;
#line 395 "StatisticsModule.cs"
    {
#line 395 "StatisticsModule.cs"
        int width = run_width;
        while (true)
        {
#line 396 "StatisticsModule.cs"
            {
#line 397 "StatisticsModule.cs"
                int start = 0;
#line 398 "StatisticsModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 399 "StatisticsModule.cs"
                    {
#line 400 "StatisticsModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 401 "StatisticsModule.cs"
                        int csharp2cuda_temp_15;
#line 401 "StatisticsModule.cs"
                        if (((width) < (remaining)))
                        {
#line 401 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 401 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 401 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
#line 402 "StatisticsModule.cs"
                        int csharp2cuda_temp_16;
#line 402 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 402 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
                        }
                        else
                        {
#line 402 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
                        }
#line 402 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
#line 403 "StatisticsModule.cs"
                        int csharp2cuda_temp_17;
#line 403 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 403 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 403 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
                        }
#line 403 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
#line 404 "StatisticsModule.cs"
                        int left = start;
#line 405 "StatisticsModule.cs"
                        int right = middle;
#line 406 "StatisticsModule.cs"
                        int position = start;
#line 407 "StatisticsModule.cs"
                        while (true)
                        {
#line 407 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 407 "StatisticsModule.cs"
                            if (((left) < (middle)))
                            {
#line 407 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
                            }
                            else
                            {
#line 407 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (!(csharp2cuda_temp_18))
                                break;
#line 408 "StatisticsModule.cs"
                            {
#line 409 "StatisticsModule.cs"
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
#line 410 "StatisticsModule.cs"
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
#line 411 "StatisticsModule.cs"
                                if (((right_val) < (left_val)))
#line 412 "StatisticsModule.cs"
                                {
#line 413 "StatisticsModule.cs"
#line 413 "StatisticsModule.cs"
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 413 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
#line 414 "StatisticsModule.cs"
#line 414 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_21 = &(position);
#line 414 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 414 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
                                    (*(csharp2cuda_temp_23) = right_val);
#line 415 "StatisticsModule.cs"
#line 415 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_24 = &(right);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                                }
                                else
#line 418 "StatisticsModule.cs"
                                {
#line 419 "StatisticsModule.cs"
#line 419 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_25 = &(position);
#line 419 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 419 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
                                    (*(csharp2cuda_temp_27) = left_val);
#line 420 "StatisticsModule.cs"
#line 420 "StatisticsModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                                }
                            }
                        }
#line 423 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 424 "StatisticsModule.cs"
#line 424 "StatisticsModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 424 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 424 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 424 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 424 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 424 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 425 "StatisticsModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 426 "StatisticsModule.cs"
#line 426 "StatisticsModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 426 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 426 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 426 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 426 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 426 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 427 "StatisticsModule.cs"
#line 427 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 429 "StatisticsModule.cs"
                float* sorted = target;
#line 430 "StatisticsModule.cs"
#line 430 "StatisticsModule.cs"
                float** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 431 "StatisticsModule.cs"
#line 431 "StatisticsModule.cs"
                float** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 432 "StatisticsModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 433 "StatisticsModule.cs"
                    break;
                }
            }
#line 395 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 395 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
        }
    }
#line 435 "StatisticsModule.cs"
#line 435 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
    (*(csharp2cuda_temp_44) = count_inversions);
#line 436 "StatisticsModule.cs"
    return source;
}

#line 242 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 247 "StatisticsModule.cs"
{
#line 248 "StatisticsModule.cs"
    if (((count) == (1)))
    {
#line 249 "StatisticsModule.cs"
        return (sorted)[0];
    }
#line 250 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 251 "StatisticsModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 252 "StatisticsModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 253 "StatisticsModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 254 "StatisticsModule.cs"
#line 254 "StatisticsModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 254 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 106 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample)
#line 111 "StatisticsModule.cs"
{
#line 112 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 113 "StatisticsModule.cs"
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
#line 114 "StatisticsModule.cs"
    if (sample)
    {
#line 115 "StatisticsModule.cs"
#line 115 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = &(variance);
#line 115 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    }
#line 116 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_square_root(variance), scale);
}

#line 92 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample)
#line 97 "StatisticsModule.cs"
{
#line 98 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 99 "StatisticsModule.cs"
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
#line 100 "StatisticsModule.cs"
    if (sample)
    {
#line 101 "StatisticsModule.cs"
#line 101 "StatisticsModule.cs"
        float* csharp2cuda_temp_0 = &(variance);
#line 101 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    }
#line 102 "StatisticsModule.cs"
#line 102 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(variance, scale);
    return __fdiv_rn(csharp2cuda_temp_2, scale);
}

#line 578 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 586 "StatisticsModule.cs"
{
#line 588 "StatisticsModule.cs"
    float largest = 0.0f;
#line 589 "StatisticsModule.cs"
    {
#line 589 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 590 "StatisticsModule.cs"
            {
#line 591 "StatisticsModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 591 "StatisticsModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
#line 592 "StatisticsModule.cs"
#line 592 "StatisticsModule.cs"
                float* csharp2cuda_temp_2 = &(largest);
#line 592 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = (weights)[index];
#line 592 "StatisticsModule.cs"
                bool csharp2cuda_temp_4;
#line 592 "StatisticsModule.cs"
                if (((csharp2cuda_temp_3) != (0.0f)))
                {
#line 592 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = ((magnitude) > (largest));
                }
                else
                {
#line 592 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = false;
                }
#line 592 "StatisticsModule.cs"
                float csharp2cuda_temp_5;
#line 592 "StatisticsModule.cs"
                if (csharp2cuda_temp_4)
                {
#line 592 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = magnitude;
                }
                else
                {
#line 592 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = largest;
                }
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_5);
            }
#line 589 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 594 "StatisticsModule.cs"
    float value_scale = mathblocks_square_scale(largest, 47);
#line 595 "StatisticsModule.cs"
    float weight_scale = mathblocks_square_values_scale(weights, count, 47);
#line 596 "StatisticsModule.cs"
    float weight_sum = mathblocks_scaled_sum(weights, weight_count, weight_scale);
#line 597 "StatisticsModule.cs"
    float sum = 0.0f;
#line 598 "StatisticsModule.cs"
    float correction = 0.0f;
#line 599 "StatisticsModule.cs"
    {
#line 599 "StatisticsModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 600 "StatisticsModule.cs"
            {
#line 601 "StatisticsModule.cs"
                float csharp2cuda_temp_7 = (weights)[index];
#line 601 "StatisticsModule.cs"
                float csharp2cuda_temp_8;
#line 601 "StatisticsModule.cs"
                if (((csharp2cuda_temp_7) != (0.0f)))
                {
#line 601 "StatisticsModule.cs"
                    float csharp2cuda_temp_9 = (values)[index];
#line 601 "StatisticsModule.cs"
                    float csharp2cuda_temp_10 = (weights)[index];
#line 601 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = __fmul_rn(__fmul_rn(csharp2cuda_temp_9, value_scale), __fmul_rn(csharp2cuda_temp_10, weight_scale));
                }
                else
                {
#line 601 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = 0.0f;
                }
#line 601 "StatisticsModule.cs"
                float product = csharp2cuda_temp_8;
#line 602 "StatisticsModule.cs"
                float next = __fadd_rn(sum, product);
#line 603 "StatisticsModule.cs"
#line 603 "StatisticsModule.cs"
                float* csharp2cuda_temp_11 = &(correction);
#line 603 "StatisticsModule.cs"
                float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 603 "StatisticsModule.cs"
                float csharp2cuda_temp_13;
#line 603 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
                {
#line 603 "StatisticsModule.cs"
                    csharp2cuda_temp_13 = __fadd_rn(__fsub_rn(sum, next), product);
                }
                else
                {
#line 603 "StatisticsModule.cs"
                    csharp2cuda_temp_13 = __fadd_rn(__fsub_rn(product, next), sum);
                }
                (*(csharp2cuda_temp_11) = __fadd_rn(csharp2cuda_temp_12, csharp2cuda_temp_13));
#line 604 "StatisticsModule.cs"
#line 604 "StatisticsModule.cs"
                float* csharp2cuda_temp_14 = &(sum);
                (*(csharp2cuda_temp_14) = next);
            }
#line 599 "StatisticsModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 606 "StatisticsModule.cs"
    float mean = __fdiv_rn(__fadd_rn(sum, correction), weight_sum);
#line 607 "StatisticsModule.cs"
    if ((!(variance)))
#line 608 "StatisticsModule.cs"
    {
#line 609 "StatisticsModule.cs"
#line 609 "StatisticsModule.cs"
        float* csharp2cuda_temp_15 = value;
#line 609 "StatisticsModule.cs"
        float csharp2cuda_temp_16 = __fdiv_rn(mean, value_scale);
        (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
    }
    else
#line 612 "StatisticsModule.cs"
    {
#line 613 "StatisticsModule.cs"
        float numerator = 0.0f;
#line 614 "StatisticsModule.cs"
        {
#line 614 "StatisticsModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 615 "StatisticsModule.cs"
                {
#line 616 "StatisticsModule.cs"
                    float csharp2cuda_temp_18 = (values)[index];
#line 616 "StatisticsModule.cs"
                    float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_18, value_scale), mean);
#line 617 "StatisticsModule.cs"
#line 617 "StatisticsModule.cs"
                    float* csharp2cuda_temp_19 = &(numerator);
#line 617 "StatisticsModule.cs"
                    float csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 617 "StatisticsModule.cs"
                    float csharp2cuda_temp_21 = (weights)[index];
#line 617 "StatisticsModule.cs"
                    float csharp2cuda_temp_22;
#line 617 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_21) != (0.0f)))
                    {
#line 617 "StatisticsModule.cs"
                        float csharp2cuda_temp_23 = (weights)[index];
#line 617 "StatisticsModule.cs"
                        csharp2cuda_temp_22 = __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_23, weight_scale), difference), difference);
                    }
                    else
                    {
#line 617 "StatisticsModule.cs"
                        csharp2cuda_temp_22 = 0.0f;
                    }
                    (*(csharp2cuda_temp_19) = __fadd_rn(csharp2cuda_temp_20, csharp2cuda_temp_22));
                }
#line 614 "StatisticsModule.cs"
                int* csharp2cuda_temp_17 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
            }
        }
#line 619 "StatisticsModule.cs"
#line 619 "StatisticsModule.cs"
        float* csharp2cuda_temp_24 = value;
#line 619 "StatisticsModule.cs"
        float csharp2cuda_temp_25 = __fdiv_rn(numerator, weight_sum);
#line 619 "StatisticsModule.cs"
        float csharp2cuda_temp_26 = __fdiv_rn(csharp2cuda_temp_25, value_scale);
#line 619 "StatisticsModule.cs"
        float csharp2cuda_temp_27 = __fdiv_rn(csharp2cuda_temp_26, value_scale);
        (*(csharp2cuda_temp_24) = csharp2cuda_temp_27);
    }
#line 621 "StatisticsModule.cs"
#line 621 "StatisticsModule.cs"
    float csharp2cuda_temp_28 = *(value);
    return isfinite(csharp2cuda_temp_28);
}