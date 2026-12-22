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

#line 85 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 71 "TransportModule.cs"
__device__ float mathblocks_transport_mean_pairwise(
    const float* left,
    int left_count,
    const float* right,
    int right_count);

#line 85 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 91 "TransportModule.cs"
{
#line 92 "TransportModule.cs"
    int thread = threadIdx.x;
#line 93 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 93 "TransportModule.cs"
    if (((input_count) > (0)))
    {
#line 93 "TransportModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 93 "TransportModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 93 "TransportModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 94 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 94 "TransportModule.cs"
    if (((input_count) > (1)))
    {
#line 94 "TransportModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 94 "TransportModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 94 "TransportModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 95 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 95 "TransportModule.cs"
    if (((input_count) > (2)))
    {
#line 95 "TransportModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 95 "TransportModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 95 "TransportModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 96 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 96 "TransportModule.cs"
    if (((input_count) > (3)))
    {
#line 96 "TransportModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 96 "TransportModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 96 "TransportModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 97 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 97 "TransportModule.cs"
    if (((input_count) > (4)))
    {
#line 97 "TransportModule.cs"
        csharp2cuda_temp_4 = (inputs)[4];
    }
    else
    {
#line 97 "TransportModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 97 "TransportModule.cs"
    const MathBlockSlot* fifth = csharp2cuda_temp_4;
#line 98 "TransportModule.cs"
    if (((thread) == (0)))
#line 99 "TransportModule.cs"
    {
#line 100 "TransportModule.cs"
#line 100 "TransportModule.cs"
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0f);
#line 101 "TransportModule.cs"
#line 101 "TransportModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 102 "TransportModule.cs"
#line 102 "TransportModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 103 "TransportModule.cs"
#line 103 "TransportModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 104 "TransportModule.cs"
#line 104 "TransportModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
        (*(csharp2cuda_temp_9) = 1);
#line 105 "TransportModule.cs"
        {
#line 105 "TransportModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 106 "TransportModule.cs"
#line 106 "TransportModule.cs"
                MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 106 "TransportModule.cs"
                bool csharp2cuda_temp_12;
#line 106 "TransportModule.cs"
                if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
                {
#line 106 "TransportModule.cs"
                    MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 106 "TransportModule.cs"
                    bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 106 "TransportModule.cs"
                    csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
                }
                else
                {
#line 106 "TransportModule.cs"
                    csharp2cuda_temp_12 = true;
                }
                if (csharp2cuda_temp_12)
                {
#line 106 "TransportModule.cs"
#line 106 "TransportModule.cs"
                    int* csharp2cuda_temp_15 = &((output)->valid);
                    (*(csharp2cuda_temp_15) = 0);
                }
#line 105 "TransportModule.cs"
                int* csharp2cuda_temp_10 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
            }
        }
    }
#line 108 "TransportModule.cs"
    __syncthreads();
#line 109 "TransportModule.cs"
#line 109 "TransportModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 110 "TransportModule.cs"
        return;
    }
#line 112 "TransportModule.cs"
    float* csharp2cuda_temp_17;
#line 112 "TransportModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 112 "TransportModule.cs"
        csharp2cuda_temp_17 = ((float*)(nullptr));
    }
    else
    {
#line 112 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 112 "TransportModule.cs"
        csharp2cuda_temp_17 = ((float*)(csharp2cuda_temp_18));
    }
#line 112 "TransportModule.cs"
    const float* a = csharp2cuda_temp_17;
#line 113 "TransportModule.cs"
    float* csharp2cuda_temp_19;
#line 113 "TransportModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 113 "TransportModule.cs"
        csharp2cuda_temp_19 = ((float*)(nullptr));
    }
    else
    {
#line 113 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 113 "TransportModule.cs"
        csharp2cuda_temp_19 = ((float*)(csharp2cuda_temp_20));
    }
#line 113 "TransportModule.cs"
    const float* b = csharp2cuda_temp_19;
#line 114 "TransportModule.cs"
    float* csharp2cuda_temp_21;
#line 114 "TransportModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 114 "TransportModule.cs"
        csharp2cuda_temp_21 = ((float*)(nullptr));
    }
    else
    {
#line 114 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 114 "TransportModule.cs"
        csharp2cuda_temp_21 = ((float*)(csharp2cuda_temp_22));
    }
#line 114 "TransportModule.cs"
    const float* c = csharp2cuda_temp_21;
#line 115 "TransportModule.cs"
    float* csharp2cuda_temp_23;
#line 115 "TransportModule.cs"
    if (((((void*)(fourth))) == (((void*)(nullptr)))))
    {
#line 115 "TransportModule.cs"
        csharp2cuda_temp_23 = ((float*)(nullptr));
    }
    else
    {
#line 115 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_24 = (fourth)->data_pointer;
#line 115 "TransportModule.cs"
        csharp2cuda_temp_23 = ((float*)(csharp2cuda_temp_24));
    }
#line 115 "TransportModule.cs"
    const float* d = csharp2cuda_temp_23;
#line 116 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_25 = (output)->data_pointer;
#line 116 "TransportModule.cs"
    float* result = ((float*)(csharp2cuda_temp_25));
#line 117 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->scratch_pointer;
#line 117 "TransportModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_26));
#line 119 "TransportModule.cs"
    if (((thread) == (0)))
#line 120 "TransportModule.cs"
    {
#line 121 "TransportModule.cs"
        switch (opcode)
        {
#line 123 "TransportModule.cs"
            case 0:
#line 124 "TransportModule.cs"
#line 124 "TransportModule.cs"
                int csharp2cuda_temp_27 = (first)->rows;
#line 124 "TransportModule.cs"
                int csharp2cuda_temp_28 = (first)->columns;
#line 124 "TransportModule.cs"
                bool csharp2cuda_temp_29;
#line 124 "TransportModule.cs"
                if (!(((csharp2cuda_temp_27) != (csharp2cuda_temp_28))))
                {
#line 124 "TransportModule.cs"
                    int csharp2cuda_temp_30 = (second)->count;
#line 124 "TransportModule.cs"
                    int csharp2cuda_temp_31 = (first)->rows;
#line 124 "TransportModule.cs"
                    csharp2cuda_temp_29 = ((csharp2cuda_temp_30) != (csharp2cuda_temp_31));
                }
                else
                {
#line 124 "TransportModule.cs"
                    csharp2cuda_temp_29 = true;
                }
                if (csharp2cuda_temp_29)
#line 125 "TransportModule.cs"
                {
#line 126 "TransportModule.cs"
#line 126 "TransportModule.cs"
                    int* csharp2cuda_temp_32 = &((output)->valid);
                    (*(csharp2cuda_temp_32) = 0);
#line 127 "TransportModule.cs"
                    break;
                }
#line 129 "TransportModule.cs"
                {
#line 130 "TransportModule.cs"
                    float total = 0.0f;
#line 131 "TransportModule.cs"
                    {
#line 131 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 131 "TransportModule.cs"
                            int csharp2cuda_temp_34 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_34))))
                                break;
#line 132 "TransportModule.cs"
                            {
#line 133 "TransportModule.cs"
                                int column = 0;
#line 134 "TransportModule.cs"
#line 134 "TransportModule.cs"
                                float csharp2cuda_temp_35 = (b)[row];
#line 134 "TransportModule.cs"
                                int* csharp2cuda_temp_36 = &(column);
#line 134 "TransportModule.cs"
                                bool csharp2cuda_temp_37 = mathblocks_nonnegative_integer(csharp2cuda_temp_35, csharp2cuda_temp_36);
#line 134 "TransportModule.cs"
                                bool csharp2cuda_temp_38;
#line 134 "TransportModule.cs"
                                if (!((!(csharp2cuda_temp_37))))
                                {
#line 134 "TransportModule.cs"
                                    int csharp2cuda_temp_39 = (first)->columns;
#line 134 "TransportModule.cs"
                                    csharp2cuda_temp_38 = ((column) >= (csharp2cuda_temp_39));
                                }
                                else
                                {
#line 134 "TransportModule.cs"
                                    csharp2cuda_temp_38 = true;
                                }
                                if (csharp2cuda_temp_38)
#line 135 "TransportModule.cs"
                                {
#line 136 "TransportModule.cs"
#line 136 "TransportModule.cs"
                                    int* csharp2cuda_temp_40 = &((output)->valid);
                                    (*(csharp2cuda_temp_40) = 0);
#line 137 "TransportModule.cs"
                                    break;
                                }
#line 139 "TransportModule.cs"
#line 139 "TransportModule.cs"
                                float* csharp2cuda_temp_41 = &(total);
#line 139 "TransportModule.cs"
                                float csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
#line 139 "TransportModule.cs"
                                int csharp2cuda_temp_43 = (first)->columns;
#line 139 "TransportModule.cs"
                                float csharp2cuda_temp_44 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_43), column)];
                                (*(csharp2cuda_temp_41) = __fadd_rn(csharp2cuda_temp_42, csharp2cuda_temp_44));
                            }
#line 131 "TransportModule.cs"
                            int* csharp2cuda_temp_33 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
                        }
                    }
#line 141 "TransportModule.cs"
#line 141 "TransportModule.cs"
                    float* csharp2cuda_temp_45 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_45) = total);
#line 142 "TransportModule.cs"
                    break;
                }
#line 144 "TransportModule.cs"
            case 1:
#line 145 "TransportModule.cs"
#line 145 "TransportModule.cs"
                int csharp2cuda_temp_46 = (first)->rows;
#line 145 "TransportModule.cs"
                int csharp2cuda_temp_47 = (second)->rows;
#line 145 "TransportModule.cs"
                bool csharp2cuda_temp_48;
#line 145 "TransportModule.cs"
                if (!(((csharp2cuda_temp_46) != (csharp2cuda_temp_47))))
                {
#line 145 "TransportModule.cs"
                    int csharp2cuda_temp_49 = (first)->columns;
#line 145 "TransportModule.cs"
                    int csharp2cuda_temp_50 = (second)->columns;
#line 145 "TransportModule.cs"
                    csharp2cuda_temp_48 = ((csharp2cuda_temp_49) != (csharp2cuda_temp_50));
                }
                else
                {
#line 145 "TransportModule.cs"
                    csharp2cuda_temp_48 = true;
                }
                if (csharp2cuda_temp_48)
#line 146 "TransportModule.cs"
                {
#line 147 "TransportModule.cs"
#line 147 "TransportModule.cs"
                    int* csharp2cuda_temp_51 = &((output)->valid);
                    (*(csharp2cuda_temp_51) = 0);
#line 148 "TransportModule.cs"
                    break;
                }
#line 150 "TransportModule.cs"
                {
#line 151 "TransportModule.cs"
                    float total = 0.0f;
#line 152 "TransportModule.cs"
                    {
#line 152 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 152 "TransportModule.cs"
                            int csharp2cuda_temp_53 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_53))))
                                break;
#line 153 "TransportModule.cs"
                            {
#line 153 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 153 "TransportModule.cs"
                                    int csharp2cuda_temp_55 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_55))))
                                        break;
#line 154 "TransportModule.cs"
#line 154 "TransportModule.cs"
                                    float* csharp2cuda_temp_56 = &(total);
#line 154 "TransportModule.cs"
                                    float csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
#line 154 "TransportModule.cs"
                                    int csharp2cuda_temp_58 = (first)->columns;
#line 154 "TransportModule.cs"
                                    float csharp2cuda_temp_59 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_58), column)];
#line 155 "TransportModule.cs"
                                    int csharp2cuda_temp_60 = (first)->columns;
#line 155 "TransportModule.cs"
                                    float csharp2cuda_temp_61 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_60), column)];
                                    (*(csharp2cuda_temp_56) = __fadd_rn(csharp2cuda_temp_57, __fmul_rn(csharp2cuda_temp_59, csharp2cuda_temp_61)));
#line 153 "TransportModule.cs"
                                    int* csharp2cuda_temp_54 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
                                }
                            }
#line 152 "TransportModule.cs"
                            int* csharp2cuda_temp_52 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
                        }
                    }
#line 156 "TransportModule.cs"
#line 156 "TransportModule.cs"
                    float* csharp2cuda_temp_62 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_62) = total);
#line 157 "TransportModule.cs"
                    break;
                }
#line 159 "TransportModule.cs"
            case 2:
#line 160 "TransportModule.cs"
#line 160 "TransportModule.cs"
                int csharp2cuda_temp_63 = (first)->count;
#line 160 "TransportModule.cs"
                bool csharp2cuda_temp_64;
#line 160 "TransportModule.cs"
                if (!(((csharp2cuda_temp_63) <= (0))))
                {
#line 160 "TransportModule.cs"
                    int csharp2cuda_temp_65 = (second)->count;
#line 160 "TransportModule.cs"
                    csharp2cuda_temp_64 = ((csharp2cuda_temp_65) <= (0));
                }
                else
                {
#line 160 "TransportModule.cs"
                    csharp2cuda_temp_64 = true;
                }
                if (csharp2cuda_temp_64)
#line 161 "TransportModule.cs"
                {
#line 162 "TransportModule.cs"
#line 162 "TransportModule.cs"
                    int* csharp2cuda_temp_66 = &((output)->valid);
                    (*(csharp2cuda_temp_66) = 0);
#line 163 "TransportModule.cs"
                    break;
                }
#line 165 "TransportModule.cs"
                {
#line 167 "TransportModule.cs"
                    int csharp2cuda_temp_67 = (first)->count;
#line 167 "TransportModule.cs"
                    int csharp2cuda_temp_68 = (second)->count;
#line 166 "TransportModule.cs"
                    float cross = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_67, b, csharp2cuda_temp_68);
#line 169 "TransportModule.cs"
                    int csharp2cuda_temp_69 = (first)->count;
#line 169 "TransportModule.cs"
                    int csharp2cuda_temp_70 = (first)->count;
#line 168 "TransportModule.cs"
                    float left_within = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_69, a, csharp2cuda_temp_70);
#line 171 "TransportModule.cs"
                    int csharp2cuda_temp_71 = (second)->count;
#line 171 "TransportModule.cs"
                    int csharp2cuda_temp_72 = (second)->count;
#line 170 "TransportModule.cs"
                    float right_within = mathblocks_transport_mean_pairwise(b, csharp2cuda_temp_71, b, csharp2cuda_temp_72);
#line 172 "TransportModule.cs"
                    float squared = __fsub_rn(__fsub_rn(__fmul_rn(2.0f, cross), left_within), right_within);
#line 174 "TransportModule.cs"
#line 174 "TransportModule.cs"
                    float* csharp2cuda_temp_73 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_73) = mathblocks_square_root(mathblocks_maximum(squared, 0.0f)));
#line 175 "TransportModule.cs"
                    break;
                }
#line 177 "TransportModule.cs"
            case 3:
#line 178 "TransportModule.cs"
#line 178 "TransportModule.cs"
                int csharp2cuda_temp_74 = (first)->rows;
#line 178 "TransportModule.cs"
                int csharp2cuda_temp_75 = (first)->columns;
#line 178 "TransportModule.cs"
                bool csharp2cuda_temp_76;
#line 178 "TransportModule.cs"
                if (!(((csharp2cuda_temp_74) != (csharp2cuda_temp_75))))
                {
#line 178 "TransportModule.cs"
                    int csharp2cuda_temp_77 = (first)->rows;
#line 178 "TransportModule.cs"
                    csharp2cuda_temp_76 = ((csharp2cuda_temp_77) > (mathblocks_limit_explicit_subset_size()));
                }
                else
                {
#line 178 "TransportModule.cs"
                    csharp2cuda_temp_76 = true;
                }
#line 178 "TransportModule.cs"
                bool csharp2cuda_temp_78;
#line 178 "TransportModule.cs"
                if (!(csharp2cuda_temp_76))
                {
#line 178 "TransportModule.cs"
                    csharp2cuda_temp_78 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 178 "TransportModule.cs"
                    csharp2cuda_temp_78 = true;
                }
                if (csharp2cuda_temp_78)
#line 179 "TransportModule.cs"
                {
#line 180 "TransportModule.cs"
#line 180 "TransportModule.cs"
                    int* csharp2cuda_temp_79 = &((output)->valid);
                    (*(csharp2cuda_temp_79) = 0);
#line 181 "TransportModule.cs"
                    break;
                }
#line 183 "TransportModule.cs"
                {
#line 184 "TransportModule.cs"
                    int size = (first)->rows;
#line 185 "TransportModule.cs"
                    int state_count = csharp2cuda_i32_shl(1, size);
#line 186 "TransportModule.cs"
                    mathblocks_sequence_set_vector_shape(output, size);
#line 187 "TransportModule.cs"
                    float* values = scratch;
#line 188 "TransportModule.cs"
                    int* previous_mask = ((int*)(csharp2cuda_pointer_add(values, state_count)));
#line 189 "TransportModule.cs"
                    int* chosen_column = csharp2cuda_pointer_add(previous_mask, state_count);
#line 190 "TransportModule.cs"
                    {
#line 190 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (state_count))))
                                break;
#line 191 "TransportModule.cs"
                            {
#line 192 "TransportModule.cs"
#line 192 "TransportModule.cs"
                                float* csharp2cuda_temp_81 = &((values)[index]);
                                (*(csharp2cuda_temp_81) = mathblocks_positive_infinity());
#line 193 "TransportModule.cs"
#line 193 "TransportModule.cs"
                                int* csharp2cuda_temp_82 = &((previous_mask)[index]);
                                (*(csharp2cuda_temp_82) = 0);
#line 194 "TransportModule.cs"
#line 194 "TransportModule.cs"
                                int* csharp2cuda_temp_83 = &((chosen_column)[index]);
                                (*(csharp2cuda_temp_83) = 0);
                            }
#line 190 "TransportModule.cs"
                            int* csharp2cuda_temp_80 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
                        }
                    }
#line 196 "TransportModule.cs"
#line 196 "TransportModule.cs"
                    float* csharp2cuda_temp_84 = &((values)[0]);
                    (*(csharp2cuda_temp_84) = 0.0f);
#line 197 "TransportModule.cs"
                    {
#line 197 "TransportModule.cs"
                        int mask = 0;
                        while (true)
                        {
                            if (!(((mask) < (state_count))))
                                break;
#line 198 "TransportModule.cs"
                            {
#line 199 "TransportModule.cs"
                                int row = mathblocks_advanced_popcount(mask);
#line 200 "TransportModule.cs"
#line 200 "TransportModule.cs"
                                bool csharp2cuda_temp_86;
#line 200 "TransportModule.cs"
                                if (!(((row) >= (size))))
                                {
#line 200 "TransportModule.cs"
                                    float csharp2cuda_temp_87 = (values)[mask];
#line 200 "TransportModule.cs"
                                    csharp2cuda_temp_86 = (!(isfinite(csharp2cuda_temp_87)));
                                }
                                else
                                {
#line 200 "TransportModule.cs"
                                    csharp2cuda_temp_86 = true;
                                }
                                if (csharp2cuda_temp_86)
                                {
#line 201 "TransportModule.cs"
                                    goto csharp2cuda_for_continue_6;
                                }
#line 202 "TransportModule.cs"
                                {
#line 202 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 203 "TransportModule.cs"
                                        {
#line 204 "TransportModule.cs"
                                            if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, column))) != (0)))
                                            {
#line 205 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 206 "TransportModule.cs"
                                            int next = csharp2cuda_i32_or(mask, csharp2cuda_i32_shl(1, column));
#line 207 "TransportModule.cs"
                                            float csharp2cuda_temp_89 = (values)[mask];
#line 207 "TransportModule.cs"
                                            float csharp2cuda_temp_90 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 207 "TransportModule.cs"
                                            float candidate = __fadd_rn(csharp2cuda_temp_89, csharp2cuda_temp_90);
#line 208 "TransportModule.cs"
#line 208 "TransportModule.cs"
                                            float csharp2cuda_temp_91 = (values)[next];
                                            if (((candidate) >= (csharp2cuda_temp_91)))
                                            {
#line 209 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 210 "TransportModule.cs"
#line 210 "TransportModule.cs"
                                            float* csharp2cuda_temp_92 = &((values)[next]);
                                            (*(csharp2cuda_temp_92) = candidate);
#line 211 "TransportModule.cs"
#line 211 "TransportModule.cs"
                                            int* csharp2cuda_temp_93 = &((previous_mask)[next]);
                                            (*(csharp2cuda_temp_93) = mask);
#line 212 "TransportModule.cs"
#line 212 "TransportModule.cs"
                                            int* csharp2cuda_temp_94 = &((chosen_column)[next]);
                                            (*(csharp2cuda_temp_94) = column);
                                        }
                                        csharp2cuda_for_continue_5:
#line 202 "TransportModule.cs"
                                        int* csharp2cuda_temp_88 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_88));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_6:
#line 197 "TransportModule.cs"
                            int* csharp2cuda_temp_85 = &(mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
                        }
                    }
#line 215 "TransportModule.cs"
                    int current = csharp2cuda_i32_sub(state_count, 1);
#line 216 "TransportModule.cs"
                    {
#line 216 "TransportModule.cs"
                        int row = csharp2cuda_i32_sub(size, 1);
                        while (true)
                        {
                            if (!(((row) >= (0))))
                                break;
#line 217 "TransportModule.cs"
                            {
#line 218 "TransportModule.cs"
#line 218 "TransportModule.cs"
                                float* csharp2cuda_temp_96 = &((result)[row]);
#line 218 "TransportModule.cs"
                                int csharp2cuda_temp_97 = (chosen_column)[current];
                                (*(csharp2cuda_temp_96) = ((float)(csharp2cuda_temp_97)));
#line 219 "TransportModule.cs"
#line 219 "TransportModule.cs"
                                int* csharp2cuda_temp_98 = &(current);
#line 219 "TransportModule.cs"
                                int csharp2cuda_temp_99 = (previous_mask)[current];
                                (*(csharp2cuda_temp_98) = csharp2cuda_temp_99);
                            }
#line 216 "TransportModule.cs"
                            int* csharp2cuda_temp_95 = &(row);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_95));
                        }
                    }
#line 221 "TransportModule.cs"
                    break;
                }
#line 223 "TransportModule.cs"
            case 4:
#line 224 "TransportModule.cs"
#line 224 "TransportModule.cs"
                int csharp2cuda_temp_100 = (first)->count;
#line 224 "TransportModule.cs"
                int csharp2cuda_temp_101 = (second)->count;
                mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_100, csharp2cuda_temp_101);
#line 225 "TransportModule.cs"
#line 225 "TransportModule.cs"
                int csharp2cuda_temp_102 = (first)->count;
#line 225 "TransportModule.cs"
                bool csharp2cuda_temp_103;
#line 225 "TransportModule.cs"
                if (!((!(mathblocks_advanced_distribution(a, csharp2cuda_temp_102)))))
                {
#line 226 "TransportModule.cs"
                    int csharp2cuda_temp_104 = (second)->count;
#line 225 "TransportModule.cs"
                    csharp2cuda_temp_103 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_104)));
                }
                else
                {
#line 225 "TransportModule.cs"
                    csharp2cuda_temp_103 = true;
                }
                if (csharp2cuda_temp_103)
#line 227 "TransportModule.cs"
                {
#line 228 "TransportModule.cs"
#line 228 "TransportModule.cs"
                    int* csharp2cuda_temp_105 = &((output)->valid);
                    (*(csharp2cuda_temp_105) = 0);
#line 229 "TransportModule.cs"
                    break;
                }
#line 231 "TransportModule.cs"
                {
#line 231 "TransportModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 231 "TransportModule.cs"
                        int csharp2cuda_temp_107 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_107))))
                            break;
#line 232 "TransportModule.cs"
#line 232 "TransportModule.cs"
                        float* csharp2cuda_temp_108 = &((result)[index]);
                        (*(csharp2cuda_temp_108) = 0.0f);
#line 231 "TransportModule.cs"
                        int* csharp2cuda_temp_106 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_106));
                    }
                }
#line 233 "TransportModule.cs"
                {
#line 234 "TransportModule.cs"
                    int left_index = 0;
#line 235 "TransportModule.cs"
                    int right_index = 0;
#line 236 "TransportModule.cs"
                    float left_remaining = (a)[0];
#line 237 "TransportModule.cs"
                    float right_remaining = (b)[0];
#line 238 "TransportModule.cs"
                    while (true)
                    {
#line 238 "TransportModule.cs"
                        int csharp2cuda_temp_109 = (first)->count;
#line 238 "TransportModule.cs"
                        bool csharp2cuda_temp_110;
#line 238 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_109)))
                        {
#line 238 "TransportModule.cs"
                            int csharp2cuda_temp_111 = (second)->count;
#line 238 "TransportModule.cs"
                            csharp2cuda_temp_110 = ((right_index) < (csharp2cuda_temp_111));
                        }
                        else
                        {
#line 238 "TransportModule.cs"
                            csharp2cuda_temp_110 = false;
                        }
                        if (!(csharp2cuda_temp_110))
                            break;
#line 239 "TransportModule.cs"
                        {
#line 240 "TransportModule.cs"
                            float csharp2cuda_temp_112;
#line 240 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 240 "TransportModule.cs"
                                csharp2cuda_temp_112 = left_remaining;
                            }
                            else
                            {
#line 240 "TransportModule.cs"
                                csharp2cuda_temp_112 = right_remaining;
                            }
#line 240 "TransportModule.cs"
                            float amount = csharp2cuda_temp_112;
#line 243 "TransportModule.cs"
#line 243 "TransportModule.cs"
                            int csharp2cuda_temp_113 = (second)->count;
#line 243 "TransportModule.cs"
                            float* csharp2cuda_temp_114 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_index, csharp2cuda_temp_113), right_index)]);
#line 243 "TransportModule.cs"
                            float csharp2cuda_temp_115 = *(csharp2cuda_temp_114);
                            (*(csharp2cuda_temp_114) = __fadd_rn(csharp2cuda_temp_115, amount));
#line 244 "TransportModule.cs"
#line 244 "TransportModule.cs"
                            float* csharp2cuda_temp_116 = &(left_remaining);
#line 244 "TransportModule.cs"
                            float csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
                            (*(csharp2cuda_temp_116) = __fsub_rn(csharp2cuda_temp_117, amount));
#line 245 "TransportModule.cs"
#line 245 "TransportModule.cs"
                            float* csharp2cuda_temp_118 = &(right_remaining);
#line 245 "TransportModule.cs"
                            float csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
                            (*(csharp2cuda_temp_118) = __fsub_rn(csharp2cuda_temp_119, amount));
#line 246 "TransportModule.cs"
#line 246 "TransportModule.cs"
                            bool csharp2cuda_temp_120;
#line 246 "TransportModule.cs"
                            if (((left_remaining) == (0.0f)))
                            {
#line 246 "TransportModule.cs"
                                int* csharp2cuda_temp_121 = &(left_index);
#line 246 "TransportModule.cs"
                                int csharp2cuda_temp_122 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_121));
#line 246 "TransportModule.cs"
                                int csharp2cuda_temp_123 = (first)->count;
#line 246 "TransportModule.cs"
                                csharp2cuda_temp_120 = ((csharp2cuda_temp_122) < (csharp2cuda_temp_123));
                            }
                            else
                            {
#line 246 "TransportModule.cs"
                                csharp2cuda_temp_120 = false;
                            }
                            if (csharp2cuda_temp_120)
                            {
#line 247 "TransportModule.cs"
#line 247 "TransportModule.cs"
                                float* csharp2cuda_temp_124 = &(left_remaining);
#line 247 "TransportModule.cs"
                                float csharp2cuda_temp_125 = (a)[left_index];
                                (*(csharp2cuda_temp_124) = csharp2cuda_temp_125);
                            }
#line 248 "TransportModule.cs"
#line 248 "TransportModule.cs"
                            bool csharp2cuda_temp_126;
#line 248 "TransportModule.cs"
                            if (((right_remaining) == (0.0f)))
                            {
#line 248 "TransportModule.cs"
                                int* csharp2cuda_temp_127 = &(right_index);
#line 248 "TransportModule.cs"
                                int csharp2cuda_temp_128 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_127));
#line 248 "TransportModule.cs"
                                int csharp2cuda_temp_129 = (second)->count;
#line 248 "TransportModule.cs"
                                csharp2cuda_temp_126 = ((csharp2cuda_temp_128) < (csharp2cuda_temp_129));
                            }
                            else
                            {
#line 248 "TransportModule.cs"
                                csharp2cuda_temp_126 = false;
                            }
                            if (csharp2cuda_temp_126)
                            {
#line 249 "TransportModule.cs"
#line 249 "TransportModule.cs"
                                float* csharp2cuda_temp_130 = &(right_remaining);
#line 249 "TransportModule.cs"
                                float csharp2cuda_temp_131 = (b)[right_index];
                                (*(csharp2cuda_temp_130) = csharp2cuda_temp_131);
                            }
                        }
                    }
#line 251 "TransportModule.cs"
                    break;
                }
#line 253 "TransportModule.cs"
            case 5:
#line 254 "TransportModule.cs"
#line 254 "TransportModule.cs"
                int csharp2cuda_temp_132 = (first)->count;
#line 254 "TransportModule.cs"
                int csharp2cuda_temp_133 = (second)->count;
#line 254 "TransportModule.cs"
                bool csharp2cuda_temp_134;
#line 254 "TransportModule.cs"
                if (!(((csharp2cuda_temp_132) != (csharp2cuda_temp_133))))
                {
#line 255 "TransportModule.cs"
                    int csharp2cuda_temp_135 = (first)->count;
#line 254 "TransportModule.cs"
                    csharp2cuda_temp_134 = (!(mathblocks_advanced_distribution(a, csharp2cuda_temp_135)));
                }
                else
                {
#line 254 "TransportModule.cs"
                    csharp2cuda_temp_134 = true;
                }
#line 254 "TransportModule.cs"
                bool csharp2cuda_temp_136;
#line 254 "TransportModule.cs"
                if (!(csharp2cuda_temp_134))
                {
#line 256 "TransportModule.cs"
                    int csharp2cuda_temp_137 = (second)->count;
#line 254 "TransportModule.cs"
                    csharp2cuda_temp_136 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_137)));
                }
                else
                {
#line 254 "TransportModule.cs"
                    csharp2cuda_temp_136 = true;
                }
                if (csharp2cuda_temp_136)
#line 257 "TransportModule.cs"
                {
#line 258 "TransportModule.cs"
#line 258 "TransportModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
#line 259 "TransportModule.cs"
                    break;
                }
#line 261 "TransportModule.cs"
                {
#line 262 "TransportModule.cs"
                    float cumulative = 0.0f;
#line 263 "TransportModule.cs"
                    float total = 0.0f;
#line 264 "TransportModule.cs"
                    {
#line 264 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 264 "TransportModule.cs"
                            int csharp2cuda_temp_140 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_140, 1)))))
                                break;
#line 265 "TransportModule.cs"
                            {
#line 266 "TransportModule.cs"
#line 266 "TransportModule.cs"
                                float* csharp2cuda_temp_141 = &(cumulative);
#line 266 "TransportModule.cs"
                                float csharp2cuda_temp_142 = *(csharp2cuda_temp_141);
#line 266 "TransportModule.cs"
                                float csharp2cuda_temp_143 = (a)[index];
#line 266 "TransportModule.cs"
                                float csharp2cuda_temp_144 = (b)[index];
                                (*(csharp2cuda_temp_141) = __fadd_rn(csharp2cuda_temp_142, __fsub_rn(csharp2cuda_temp_143, csharp2cuda_temp_144)));
#line 267 "TransportModule.cs"
#line 267 "TransportModule.cs"
                                float* csharp2cuda_temp_145 = &(total);
#line 267 "TransportModule.cs"
                                float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
                                (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, fabsf(cumulative)));
                            }
#line 264 "TransportModule.cs"
                            int* csharp2cuda_temp_139 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_139));
                        }
                    }
#line 269 "TransportModule.cs"
#line 269 "TransportModule.cs"
                    float* csharp2cuda_temp_147 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_147) = total);
#line 270 "TransportModule.cs"
                    break;
                }
#line 272 "TransportModule.cs"
            case 6:
#line 273 "TransportModule.cs"
#line 273 "TransportModule.cs"
                int csharp2cuda_temp_148 = (first)->rows;
#line 273 "TransportModule.cs"
                int csharp2cuda_temp_149 = (first)->columns;
                mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_148, csharp2cuda_temp_149);
#line 274 "TransportModule.cs"
#line 274 "TransportModule.cs"
                int csharp2cuda_temp_150 = (first)->rows;
#line 274 "TransportModule.cs"
                int csharp2cuda_temp_151 = (second)->count;
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_152;
#line 274 "TransportModule.cs"
                if (!(((csharp2cuda_temp_150) != (csharp2cuda_temp_151))))
                {
#line 274 "TransportModule.cs"
                    int csharp2cuda_temp_153 = (first)->columns;
#line 274 "TransportModule.cs"
                    int csharp2cuda_temp_154 = (third)->count;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_152 = ((csharp2cuda_temp_153) != (csharp2cuda_temp_154));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_152 = true;
                }
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_155;
#line 274 "TransportModule.cs"
                if (!(csharp2cuda_temp_152))
                {
#line 275 "TransportModule.cs"
                    int csharp2cuda_temp_156 = (second)->count;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_155 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_156)));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_155 = true;
                }
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_157;
#line 274 "TransportModule.cs"
                if (!(csharp2cuda_temp_155))
                {
#line 276 "TransportModule.cs"
                    int csharp2cuda_temp_158 = (third)->count;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_157 = (!(mathblocks_advanced_distribution(c, csharp2cuda_temp_158)));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_157 = true;
                }
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_159;
#line 274 "TransportModule.cs"
                if (!(csharp2cuda_temp_157))
                {
#line 277 "TransportModule.cs"
                    float csharp2cuda_temp_160 = (fourth)->scalar_value;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_159 = ((csharp2cuda_temp_160) <= (0.0f));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_159 = true;
                }
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_161;
#line 274 "TransportModule.cs"
                if (!(csharp2cuda_temp_159))
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_161 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_161 = true;
                }
                if (csharp2cuda_temp_161)
#line 278 "TransportModule.cs"
                {
#line 279 "TransportModule.cs"
#line 279 "TransportModule.cs"
                    int* csharp2cuda_temp_162 = &((output)->valid);
                    (*(csharp2cuda_temp_162) = 0);
#line 280 "TransportModule.cs"
                    break;
                }
#line 282 "TransportModule.cs"
                {
#line 283 "TransportModule.cs"
                    int iterations = 0;
#line 284 "TransportModule.cs"
#line 284 "TransportModule.cs"
                    float csharp2cuda_temp_163 = (fifth)->scalar_value;
#line 284 "TransportModule.cs"
                    int* csharp2cuda_temp_164 = &(iterations);
#line 284 "TransportModule.cs"
                    bool csharp2cuda_temp_165 = mathblocks_sequence_positive_integer(csharp2cuda_temp_163, csharp2cuda_temp_164);
#line 284 "TransportModule.cs"
                    bool csharp2cuda_temp_166;
#line 284 "TransportModule.cs"
                    if (!((!(csharp2cuda_temp_165))))
                    {
#line 284 "TransportModule.cs"
                        csharp2cuda_temp_166 = ((iterations) > (mathblocks_limit_iteration_count()));
                    }
                    else
                    {
#line 284 "TransportModule.cs"
                        csharp2cuda_temp_166 = true;
                    }
                    if (csharp2cuda_temp_166)
#line 285 "TransportModule.cs"
                    {
#line 286 "TransportModule.cs"
#line 286 "TransportModule.cs"
                        int* csharp2cuda_temp_167 = &((output)->valid);
                        (*(csharp2cuda_temp_167) = 0);
#line 287 "TransportModule.cs"
                        break;
                    }
#line 289 "TransportModule.cs"
                    float* kernel = scratch;
#line 290 "TransportModule.cs"
                    int csharp2cuda_temp_168 = (first)->count;
#line 290 "TransportModule.cs"
                    float* left_scale = csharp2cuda_pointer_add(kernel, csharp2cuda_temp_168);
#line 291 "TransportModule.cs"
                    int csharp2cuda_temp_169 = (first)->rows;
#line 291 "TransportModule.cs"
                    float* right_scale = csharp2cuda_pointer_add(left_scale, csharp2cuda_temp_169);
#line 292 "TransportModule.cs"
                    {
#line 292 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 292 "TransportModule.cs"
                            int csharp2cuda_temp_171 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_171))))
                                break;
#line 293 "TransportModule.cs"
                            {
#line 293 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 293 "TransportModule.cs"
                                    int csharp2cuda_temp_173 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_173))))
                                        break;
#line 294 "TransportModule.cs"
#line 294 "TransportModule.cs"
                                    int csharp2cuda_temp_174 = (first)->columns;
#line 294 "TransportModule.cs"
                                    float* csharp2cuda_temp_175 = &((kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_174), column)]);
#line 295 "TransportModule.cs"
                                    int csharp2cuda_temp_176 = (first)->columns;
#line 295 "TransportModule.cs"
                                    float csharp2cuda_temp_177 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_176), column)];
#line 296 "TransportModule.cs"
                                    float csharp2cuda_temp_178 = (fourth)->scalar_value;
#line 295 "TransportModule.cs"
                                    float csharp2cuda_temp_179 = __fdiv_rn((-(csharp2cuda_temp_177)), csharp2cuda_temp_178);
                                    (*(csharp2cuda_temp_175) = mathblocks_exponential(csharp2cuda_temp_179));
#line 293 "TransportModule.cs"
                                    int* csharp2cuda_temp_172 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_172));
                                }
                            }
#line 292 "TransportModule.cs"
                            int* csharp2cuda_temp_170 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
                        }
                    }
#line 297 "TransportModule.cs"
                    {
#line 297 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 297 "TransportModule.cs"
                            int csharp2cuda_temp_181 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_181))))
                                break;
#line 298 "TransportModule.cs"
#line 298 "TransportModule.cs"
                            float* csharp2cuda_temp_182 = &((left_scale)[row]);
                            (*(csharp2cuda_temp_182) = 1.0f);
#line 297 "TransportModule.cs"
                            int* csharp2cuda_temp_180 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_180));
                        }
                    }
#line 299 "TransportModule.cs"
                    {
#line 299 "TransportModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 299 "TransportModule.cs"
                            int csharp2cuda_temp_184 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_184))))
                                break;
#line 300 "TransportModule.cs"
#line 300 "TransportModule.cs"
                            float* csharp2cuda_temp_185 = &((right_scale)[column]);
                            (*(csharp2cuda_temp_185) = 1.0f);
#line 299 "TransportModule.cs"
                            int* csharp2cuda_temp_183 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_183));
                        }
                    }
#line 301 "TransportModule.cs"
                    {
#line 301 "TransportModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 302 "TransportModule.cs"
                            {
#line 303 "TransportModule.cs"
                                {
#line 303 "TransportModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 303 "TransportModule.cs"
                                        int csharp2cuda_temp_188 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_188))))
                                            break;
#line 304 "TransportModule.cs"
                                        {
#line 305 "TransportModule.cs"
                                            float sum = 0.0f;
#line 306 "TransportModule.cs"
                                            {
#line 306 "TransportModule.cs"
                                                int column = 0;
                                                while (true)
                                                {
#line 306 "TransportModule.cs"
                                                    int csharp2cuda_temp_190 = (first)->columns;
                                                    if (!(((column) < (csharp2cuda_temp_190))))
                                                        break;
#line 307 "TransportModule.cs"
#line 307 "TransportModule.cs"
                                                    float* csharp2cuda_temp_191 = &(sum);
#line 307 "TransportModule.cs"
                                                    float csharp2cuda_temp_192 = *(csharp2cuda_temp_191);
#line 307 "TransportModule.cs"
                                                    int csharp2cuda_temp_193 = (first)->columns;
#line 307 "TransportModule.cs"
                                                    float csharp2cuda_temp_194 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_193), column)];
#line 307 "TransportModule.cs"
                                                    float csharp2cuda_temp_195 = (right_scale)[column];
                                                    (*(csharp2cuda_temp_191) = __fadd_rn(csharp2cuda_temp_192, __fmul_rn(csharp2cuda_temp_194, csharp2cuda_temp_195)));
#line 306 "TransportModule.cs"
                                                    int* csharp2cuda_temp_189 = &(column);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_189));
                                                }
                                            }
#line 308 "TransportModule.cs"
#line 308 "TransportModule.cs"
                                            float* csharp2cuda_temp_196 = &((left_scale)[row]);
#line 308 "TransportModule.cs"
                                            float csharp2cuda_temp_197 = (b)[row];
#line 308 "TransportModule.cs"
                                            float csharp2cuda_temp_198 = __fdiv_rn(csharp2cuda_temp_197, sum);
                                            (*(csharp2cuda_temp_196) = csharp2cuda_temp_198);
                                        }
#line 303 "TransportModule.cs"
                                        int* csharp2cuda_temp_187 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_187));
                                    }
                                }
#line 310 "TransportModule.cs"
                                {
#line 310 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
#line 310 "TransportModule.cs"
                                        int csharp2cuda_temp_200 = (first)->columns;
                                        if (!(((column) < (csharp2cuda_temp_200))))
                                            break;
#line 311 "TransportModule.cs"
                                        {
#line 312 "TransportModule.cs"
                                            float sum = 0.0f;
#line 313 "TransportModule.cs"
                                            {
#line 313 "TransportModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
#line 313 "TransportModule.cs"
                                                    int csharp2cuda_temp_202 = (first)->rows;
                                                    if (!(((row) < (csharp2cuda_temp_202))))
                                                        break;
#line 314 "TransportModule.cs"
#line 314 "TransportModule.cs"
                                                    float* csharp2cuda_temp_203 = &(sum);
#line 314 "TransportModule.cs"
                                                    float csharp2cuda_temp_204 = *(csharp2cuda_temp_203);
#line 314 "TransportModule.cs"
                                                    int csharp2cuda_temp_205 = (first)->columns;
#line 314 "TransportModule.cs"
                                                    float csharp2cuda_temp_206 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_205), column)];
#line 314 "TransportModule.cs"
                                                    float csharp2cuda_temp_207 = (left_scale)[row];
                                                    (*(csharp2cuda_temp_203) = __fadd_rn(csharp2cuda_temp_204, __fmul_rn(csharp2cuda_temp_206, csharp2cuda_temp_207)));
#line 313 "TransportModule.cs"
                                                    int* csharp2cuda_temp_201 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_201));
                                                }
                                            }
#line 315 "TransportModule.cs"
#line 315 "TransportModule.cs"
                                            float* csharp2cuda_temp_208 = &((right_scale)[column]);
#line 315 "TransportModule.cs"
                                            float csharp2cuda_temp_209 = (c)[column];
#line 315 "TransportModule.cs"
                                            float csharp2cuda_temp_210 = __fdiv_rn(csharp2cuda_temp_209, sum);
                                            (*(csharp2cuda_temp_208) = csharp2cuda_temp_210);
                                        }
#line 310 "TransportModule.cs"
                                        int* csharp2cuda_temp_199 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_199));
                                    }
                                }
                            }
#line 301 "TransportModule.cs"
                            int* csharp2cuda_temp_186 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_186));
                        }
                    }
#line 318 "TransportModule.cs"
                    {
#line 318 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 318 "TransportModule.cs"
                            int csharp2cuda_temp_212 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_212))))
                                break;
#line 319 "TransportModule.cs"
                            {
#line 319 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 319 "TransportModule.cs"
                                    int csharp2cuda_temp_214 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_214))))
                                        break;
#line 320 "TransportModule.cs"
#line 320 "TransportModule.cs"
                                    int csharp2cuda_temp_215 = (first)->columns;
#line 320 "TransportModule.cs"
                                    float* csharp2cuda_temp_216 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_215), column)]);
#line 321 "TransportModule.cs"
                                    float csharp2cuda_temp_217 = (left_scale)[row];
#line 321 "TransportModule.cs"
                                    int csharp2cuda_temp_218 = (first)->columns;
#line 321 "TransportModule.cs"
                                    float csharp2cuda_temp_219 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_218), column)];
#line 322 "TransportModule.cs"
                                    float csharp2cuda_temp_220 = (right_scale)[column];
                                    (*(csharp2cuda_temp_216) = __fmul_rn(__fmul_rn(csharp2cuda_temp_217, csharp2cuda_temp_219), csharp2cuda_temp_220));
#line 319 "TransportModule.cs"
                                    int* csharp2cuda_temp_213 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_213));
                                }
                            }
#line 318 "TransportModule.cs"
                            int* csharp2cuda_temp_211 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_211));
                        }
                    }
#line 323 "TransportModule.cs"
                    break;
                }
#line 325 "TransportModule.cs"
            case 7:
#line 326 "TransportModule.cs"
#line 326 "TransportModule.cs"
                int csharp2cuda_temp_221 = (first)->count;
#line 326 "TransportModule.cs"
                bool csharp2cuda_temp_222;
#line 326 "TransportModule.cs"
                if (!(((csharp2cuda_temp_221) <= (0))))
                {
#line 326 "TransportModule.cs"
                    int csharp2cuda_temp_223 = (first)->count;
#line 326 "TransportModule.cs"
                    int csharp2cuda_temp_224 = (second)->count;
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_222 = ((csharp2cuda_temp_223) != (csharp2cuda_temp_224));
                }
                else
                {
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_222 = true;
                }
#line 326 "TransportModule.cs"
                bool csharp2cuda_temp_225;
#line 326 "TransportModule.cs"
                if (!(csharp2cuda_temp_222))
                {
#line 327 "TransportModule.cs"
                    float csharp2cuda_temp_226 = (third)->scalar_value;
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_225 = ((csharp2cuda_temp_226) < (1.0f));
                }
                else
                {
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_225 = true;
                }
#line 326 "TransportModule.cs"
                bool csharp2cuda_temp_227;
#line 326 "TransportModule.cs"
                if (!(csharp2cuda_temp_225))
                {
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_227 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 326 "TransportModule.cs"
                    csharp2cuda_temp_227 = true;
                }
                if (csharp2cuda_temp_227)
#line 328 "TransportModule.cs"
                {
#line 329 "TransportModule.cs"
#line 329 "TransportModule.cs"
                    int* csharp2cuda_temp_228 = &((output)->valid);
                    (*(csharp2cuda_temp_228) = 0);
#line 330 "TransportModule.cs"
                    break;
                }
#line 332 "TransportModule.cs"
                {
#line 333 "TransportModule.cs"
                    float* left_sorted = scratch;
#line 334 "TransportModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
#line 334 "TransportModule.cs"
                    float* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_229);
#line 335 "TransportModule.cs"
#line 335 "TransportModule.cs"
                    int csharp2cuda_temp_230 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_230, left_sorted, false);
#line 336 "TransportModule.cs"
#line 336 "TransportModule.cs"
                    int csharp2cuda_temp_231 = (second)->count;
                    mathblocks_statistics_sort_copy(b, csharp2cuda_temp_231, right_sorted, false);
#line 337 "TransportModule.cs"
                    float sum = 0.0f;
#line 338 "TransportModule.cs"
                    {
#line 338 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 338 "TransportModule.cs"
                            int csharp2cuda_temp_233 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_233))))
                                break;
#line 339 "TransportModule.cs"
#line 339 "TransportModule.cs"
                            float* csharp2cuda_temp_234 = &(sum);
#line 339 "TransportModule.cs"
                            float csharp2cuda_temp_235 = *(csharp2cuda_temp_234);
#line 340 "TransportModule.cs"
                            float csharp2cuda_temp_236 = (left_sorted)[index];
#line 340 "TransportModule.cs"
                            float csharp2cuda_temp_237 = (right_sorted)[index];
#line 341 "TransportModule.cs"
                            float csharp2cuda_temp_238 = (third)->scalar_value;
                            (*(csharp2cuda_temp_234) = __fadd_rn(csharp2cuda_temp_235, mathblocks_power(fabsf(__fsub_rn(csharp2cuda_temp_236, csharp2cuda_temp_237)), csharp2cuda_temp_238)));
#line 338 "TransportModule.cs"
                            int* csharp2cuda_temp_232 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_232));
                        }
                    }
#line 342 "TransportModule.cs"
#line 342 "TransportModule.cs"
                    float* csharp2cuda_temp_239 = &((output)->scalar_value);
#line 343 "TransportModule.cs"
                    int csharp2cuda_temp_240 = (first)->count;
#line 343 "TransportModule.cs"
                    float csharp2cuda_temp_241 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_240)));
#line 344 "TransportModule.cs"
                    float csharp2cuda_temp_242 = (third)->scalar_value;
#line 344 "TransportModule.cs"
                    float csharp2cuda_temp_243 = __fdiv_rn(1.0f, csharp2cuda_temp_242);
                    (*(csharp2cuda_temp_239) = mathblocks_power(csharp2cuda_temp_241, csharp2cuda_temp_243));
#line 345 "TransportModule.cs"
                    break;
                }
#line 347 "TransportModule.cs"
            case 8:
#line 348 "TransportModule.cs"
#line 348 "TransportModule.cs"
                int csharp2cuda_temp_244 = (first)->count;
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_245;
#line 348 "TransportModule.cs"
                if (!(((csharp2cuda_temp_244) <= (0))))
                {
#line 348 "TransportModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 348 "TransportModule.cs"
                    int csharp2cuda_temp_247 = (second)->count;
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_245 = ((csharp2cuda_temp_246) != (csharp2cuda_temp_247));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_245 = true;
                }
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_248;
#line 348 "TransportModule.cs"
                if (!(csharp2cuda_temp_245))
                {
#line 349 "TransportModule.cs"
                    int csharp2cuda_temp_249 = (third)->count;
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_248 = ((csharp2cuda_temp_249) <= (0));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_248 = true;
                }
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_250;
#line 348 "TransportModule.cs"
                if (!(csharp2cuda_temp_248))
                {
#line 349 "TransportModule.cs"
                    int csharp2cuda_temp_251 = (third)->count;
#line 349 "TransportModule.cs"
                    int csharp2cuda_temp_252 = (fourth)->count;
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_250 = ((csharp2cuda_temp_251) != (csharp2cuda_temp_252));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_250 = true;
                }
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_253;
#line 348 "TransportModule.cs"
                if (!(csharp2cuda_temp_250))
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_253 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_253 = true;
                }
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_254;
#line 348 "TransportModule.cs"
                if (!(csharp2cuda_temp_253))
                {
#line 350 "TransportModule.cs"
                    int csharp2cuda_temp_255 = (second)->count;
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_254 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_255)));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_254 = true;
                }
#line 348 "TransportModule.cs"
                bool csharp2cuda_temp_256;
#line 348 "TransportModule.cs"
                if (!(csharp2cuda_temp_254))
                {
#line 351 "TransportModule.cs"
                    int csharp2cuda_temp_257 = (fourth)->count;
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_256 = (!(mathblocks_advanced_distribution(d, csharp2cuda_temp_257)));
                }
                else
                {
#line 348 "TransportModule.cs"
                    csharp2cuda_temp_256 = true;
                }
                if (csharp2cuda_temp_256)
#line 352 "TransportModule.cs"
                {
#line 353 "TransportModule.cs"
#line 353 "TransportModule.cs"
                    int* csharp2cuda_temp_258 = &((output)->valid);
                    (*(csharp2cuda_temp_258) = 0);
#line 354 "TransportModule.cs"
                    break;
                }
#line 356 "TransportModule.cs"
                {
#line 357 "TransportModule.cs"
                    int* left_order = ((int*)(scratch));
#line 358 "TransportModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
#line 358 "TransportModule.cs"
                    int* right_order = csharp2cuda_pointer_add(left_order, csharp2cuda_temp_259);
#line 359 "TransportModule.cs"
                    int csharp2cuda_temp_260 = (third)->count;
#line 359 "TransportModule.cs"
                    int* left_buffer = csharp2cuda_pointer_add(right_order, csharp2cuda_temp_260);
#line 360 "TransportModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
#line 360 "TransportModule.cs"
                    int* right_buffer = csharp2cuda_pointer_add(left_buffer, csharp2cuda_temp_261);
#line 361 "TransportModule.cs"
#line 361 "TransportModule.cs"
                    int csharp2cuda_temp_262 = (first)->count;
                    mathblocks_stable_index_order(a, csharp2cuda_temp_262, left_order, left_buffer);
#line 362 "TransportModule.cs"
#line 362 "TransportModule.cs"
                    int csharp2cuda_temp_263 = (third)->count;
                    mathblocks_stable_index_order(c, csharp2cuda_temp_263, right_order, right_buffer);
#line 363 "TransportModule.cs"
                    int left_index = 0;
#line 364 "TransportModule.cs"
                    int right_index = 0;
#line 365 "TransportModule.cs"
                    int csharp2cuda_temp_264 = (left_order)[0];
#line 365 "TransportModule.cs"
                    float left_remaining = (b)[csharp2cuda_temp_264];
#line 366 "TransportModule.cs"
                    int csharp2cuda_temp_265 = (right_order)[0];
#line 366 "TransportModule.cs"
                    float right_remaining = (d)[csharp2cuda_temp_265];
#line 367 "TransportModule.cs"
                    float total = 0.0f;
#line 368 "TransportModule.cs"
                    while (true)
                    {
#line 368 "TransportModule.cs"
                        int csharp2cuda_temp_266 = (first)->count;
#line 368 "TransportModule.cs"
                        bool csharp2cuda_temp_267;
#line 368 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_266)))
                        {
#line 368 "TransportModule.cs"
                            int csharp2cuda_temp_268 = (third)->count;
#line 368 "TransportModule.cs"
                            csharp2cuda_temp_267 = ((right_index) < (csharp2cuda_temp_268));
                        }
                        else
                        {
#line 368 "TransportModule.cs"
                            csharp2cuda_temp_267 = false;
                        }
                        if (!(csharp2cuda_temp_267))
                            break;
#line 369 "TransportModule.cs"
                        {
#line 370 "TransportModule.cs"
                            float csharp2cuda_temp_269;
#line 370 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 370 "TransportModule.cs"
                                csharp2cuda_temp_269 = left_remaining;
                            }
                            else
                            {
#line 370 "TransportModule.cs"
                                csharp2cuda_temp_269 = right_remaining;
                            }
#line 370 "TransportModule.cs"
                            float amount = csharp2cuda_temp_269;
#line 373 "TransportModule.cs"
#line 373 "TransportModule.cs"
                            float* csharp2cuda_temp_270 = &(total);
#line 373 "TransportModule.cs"
                            float csharp2cuda_temp_271 = *(csharp2cuda_temp_270);
#line 374 "TransportModule.cs"
                            int csharp2cuda_temp_272 = (left_order)[left_index];
#line 374 "TransportModule.cs"
                            float csharp2cuda_temp_273 = (a)[csharp2cuda_temp_272];
#line 374 "TransportModule.cs"
                            int csharp2cuda_temp_274 = (right_order)[right_index];
#line 374 "TransportModule.cs"
                            float csharp2cuda_temp_275 = (c)[csharp2cuda_temp_274];
                            (*(csharp2cuda_temp_270) = __fadd_rn(csharp2cuda_temp_271, __fmul_rn(amount, fabsf(__fsub_rn(csharp2cuda_temp_273, csharp2cuda_temp_275)))));
#line 375 "TransportModule.cs"
#line 375 "TransportModule.cs"
                            float* csharp2cuda_temp_276 = &(left_remaining);
#line 375 "TransportModule.cs"
                            float csharp2cuda_temp_277 = *(csharp2cuda_temp_276);
                            (*(csharp2cuda_temp_276) = __fsub_rn(csharp2cuda_temp_277, amount));
#line 376 "TransportModule.cs"
#line 376 "TransportModule.cs"
                            float* csharp2cuda_temp_278 = &(right_remaining);
#line 376 "TransportModule.cs"
                            float csharp2cuda_temp_279 = *(csharp2cuda_temp_278);
                            (*(csharp2cuda_temp_278) = __fsub_rn(csharp2cuda_temp_279, amount));
#line 377 "TransportModule.cs"
#line 377 "TransportModule.cs"
                            bool csharp2cuda_temp_280;
#line 377 "TransportModule.cs"
                            if (((left_remaining) == (0.0f)))
                            {
#line 377 "TransportModule.cs"
                                int* csharp2cuda_temp_281 = &(left_index);
#line 377 "TransportModule.cs"
                                int csharp2cuda_temp_282 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_281));
#line 377 "TransportModule.cs"
                                int csharp2cuda_temp_283 = (first)->count;
#line 377 "TransportModule.cs"
                                csharp2cuda_temp_280 = ((csharp2cuda_temp_282) < (csharp2cuda_temp_283));
                            }
                            else
                            {
#line 377 "TransportModule.cs"
                                csharp2cuda_temp_280 = false;
                            }
                            if (csharp2cuda_temp_280)
                            {
#line 378 "TransportModule.cs"
#line 378 "TransportModule.cs"
                                float* csharp2cuda_temp_284 = &(left_remaining);
#line 378 "TransportModule.cs"
                                int csharp2cuda_temp_285 = (left_order)[left_index];
#line 378 "TransportModule.cs"
                                float csharp2cuda_temp_286 = (b)[csharp2cuda_temp_285];
                                (*(csharp2cuda_temp_284) = csharp2cuda_temp_286);
                            }
#line 379 "TransportModule.cs"
#line 379 "TransportModule.cs"
                            bool csharp2cuda_temp_287;
#line 379 "TransportModule.cs"
                            if (((right_remaining) == (0.0f)))
                            {
#line 379 "TransportModule.cs"
                                int* csharp2cuda_temp_288 = &(right_index);
#line 379 "TransportModule.cs"
                                int csharp2cuda_temp_289 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_288));
#line 379 "TransportModule.cs"
                                int csharp2cuda_temp_290 = (third)->count;
#line 379 "TransportModule.cs"
                                csharp2cuda_temp_287 = ((csharp2cuda_temp_289) < (csharp2cuda_temp_290));
                            }
                            else
                            {
#line 379 "TransportModule.cs"
                                csharp2cuda_temp_287 = false;
                            }
                            if (csharp2cuda_temp_287)
                            {
#line 380 "TransportModule.cs"
#line 380 "TransportModule.cs"
                                float* csharp2cuda_temp_291 = &(right_remaining);
#line 380 "TransportModule.cs"
                                int csharp2cuda_temp_292 = (right_order)[right_index];
#line 380 "TransportModule.cs"
                                float csharp2cuda_temp_293 = (d)[csharp2cuda_temp_292];
                                (*(csharp2cuda_temp_291) = csharp2cuda_temp_293);
                            }
                        }
                    }
#line 382 "TransportModule.cs"
#line 382 "TransportModule.cs"
                    float* csharp2cuda_temp_294 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_294) = total);
#line 383 "TransportModule.cs"
                    break;
                }
#line 385 "TransportModule.cs"
            case 9:
            case 10:
#line 387 "TransportModule.cs"
#line 387 "TransportModule.cs"
                int csharp2cuda_temp_295 = (first)->rows;
#line 387 "TransportModule.cs"
                int csharp2cuda_temp_296 = (second)->columns;
                mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_295, csharp2cuda_temp_296);
#line 388 "TransportModule.cs"
#line 388 "TransportModule.cs"
                int csharp2cuda_temp_297 = (first)->columns;
#line 388 "TransportModule.cs"
                int csharp2cuda_temp_298 = (second)->rows;
                if (((csharp2cuda_temp_297) != (csharp2cuda_temp_298)))
#line 389 "TransportModule.cs"
                {
#line 390 "TransportModule.cs"
#line 390 "TransportModule.cs"
                    int* csharp2cuda_temp_299 = &((output)->valid);
                    (*(csharp2cuda_temp_299) = 0);
#line 391 "TransportModule.cs"
                    break;
                }
#line 393 "TransportModule.cs"
                {
#line 393 "TransportModule.cs"
                    int row = 0;
                    while (true)
                    {
#line 393 "TransportModule.cs"
                        int csharp2cuda_temp_301 = (first)->rows;
                        if (!(((row) < (csharp2cuda_temp_301))))
                            break;
#line 394 "TransportModule.cs"
                        {
#line 394 "TransportModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 394 "TransportModule.cs"
                                int csharp2cuda_temp_303 = (second)->columns;
                                if (!(((column) < (csharp2cuda_temp_303))))
                                    break;
#line 395 "TransportModule.cs"
                                {
#line 396 "TransportModule.cs"
                                    float csharp2cuda_temp_304;
#line 396 "TransportModule.cs"
                                    if (((opcode) == (9)))
                                    {
#line 396 "TransportModule.cs"
                                        csharp2cuda_temp_304 = (-(mathblocks_positive_infinity()));
                                    }
                                    else
                                    {
#line 396 "TransportModule.cs"
                                        csharp2cuda_temp_304 = mathblocks_positive_infinity();
                                    }
#line 396 "TransportModule.cs"
                                    float selected = csharp2cuda_temp_304;
#line 399 "TransportModule.cs"
                                    {
#line 399 "TransportModule.cs"
                                        int inner = 0;
                                        while (true)
                                        {
#line 399 "TransportModule.cs"
                                            int csharp2cuda_temp_306 = (first)->columns;
                                            if (!(((inner) < (csharp2cuda_temp_306))))
                                                break;
#line 400 "TransportModule.cs"
                                            {
#line 401 "TransportModule.cs"
                                                int csharp2cuda_temp_307 = (first)->columns;
#line 401 "TransportModule.cs"
                                                float csharp2cuda_temp_308 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_307), inner)];
#line 402 "TransportModule.cs"
                                                int csharp2cuda_temp_309 = (second)->columns;
#line 402 "TransportModule.cs"
                                                float csharp2cuda_temp_310 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_309), column)];
#line 401 "TransportModule.cs"
                                                float candidate = __fadd_rn(csharp2cuda_temp_308, csharp2cuda_temp_310);
#line 404 "TransportModule.cs"
#line 404 "TransportModule.cs"
                                                float* csharp2cuda_temp_311 = &(selected);
#line 404 "TransportModule.cs"
                                                float csharp2cuda_temp_312;
#line 404 "TransportModule.cs"
                                                if (((opcode) == (9)))
                                                {
#line 404 "TransportModule.cs"
                                                    csharp2cuda_temp_312 = mathblocks_maximum(selected, candidate);
                                                }
                                                else
                                                {
#line 404 "TransportModule.cs"
                                                    csharp2cuda_temp_312 = mathblocks_minimum(selected, candidate);
                                                }
                                                (*(csharp2cuda_temp_311) = csharp2cuda_temp_312);
                                            }
#line 399 "TransportModule.cs"
                                            int* csharp2cuda_temp_305 = &(inner);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_305));
                                        }
                                    }
#line 408 "TransportModule.cs"
#line 408 "TransportModule.cs"
                                    int csharp2cuda_temp_313 = (second)->columns;
#line 408 "TransportModule.cs"
                                    float* csharp2cuda_temp_314 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_313), column)]);
                                    (*(csharp2cuda_temp_314) = selected);
                                }
#line 394 "TransportModule.cs"
                                int* csharp2cuda_temp_302 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_302));
                            }
                        }
#line 393 "TransportModule.cs"
                        int* csharp2cuda_temp_300 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_300));
                    }
                }
#line 410 "TransportModule.cs"
                break;
        }
#line 413 "TransportModule.cs"
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_315 = (output)->valid;
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_316;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_315)
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_316 = ((opcode) != (3));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_316 = false;
        }
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_317;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_316)
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_317 = ((opcode) != (4));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_317 = false;
        }
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_318;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_317)
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_318 = ((opcode) != (6));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_318 = false;
        }
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_319;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_318)
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_319 = ((opcode) != (9));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_319 = false;
        }
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_320;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_319)
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_320 = ((opcode) != (10));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_320 = false;
        }
#line 413 "TransportModule.cs"
        bool csharp2cuda_temp_321;
#line 413 "TransportModule.cs"
        if (csharp2cuda_temp_320)
        {
#line 415 "TransportModule.cs"
            float csharp2cuda_temp_322 = (output)->scalar_value;
#line 413 "TransportModule.cs"
            csharp2cuda_temp_321 = (!(isfinite(csharp2cuda_temp_322)));
        }
        else
        {
#line 413 "TransportModule.cs"
            csharp2cuda_temp_321 = false;
        }
        if (csharp2cuda_temp_321)
#line 416 "TransportModule.cs"
        {
#line 417 "TransportModule.cs"
#line 417 "TransportModule.cs"
            int* csharp2cuda_temp_323 = &((output)->valid);
            (*(csharp2cuda_temp_323) = 0);
        }
#line 419 "TransportModule.cs"
#line 419 "TransportModule.cs"
        bool csharp2cuda_temp_324 = (output)->valid;
#line 419 "TransportModule.cs"
        bool csharp2cuda_temp_325;
#line 419 "TransportModule.cs"
        if (csharp2cuda_temp_324)
        {
#line 419 "TransportModule.cs"
            bool csharp2cuda_temp_326;
#line 419 "TransportModule.cs"
            if (!(((opcode) == (3))))
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_326 = ((opcode) == (4));
            }
            else
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_326 = true;
            }
#line 419 "TransportModule.cs"
            bool csharp2cuda_temp_327;
#line 419 "TransportModule.cs"
            if (!(csharp2cuda_temp_326))
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_327 = ((opcode) == (6));
            }
            else
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_327 = true;
            }
#line 419 "TransportModule.cs"
            bool csharp2cuda_temp_328;
#line 419 "TransportModule.cs"
            if (!(csharp2cuda_temp_327))
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_328 = ((opcode) == (9));
            }
            else
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_328 = true;
            }
#line 419 "TransportModule.cs"
            bool csharp2cuda_temp_329;
#line 419 "TransportModule.cs"
            if (!(csharp2cuda_temp_328))
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_329 = ((opcode) == (10));
            }
            else
            {
#line 419 "TransportModule.cs"
                csharp2cuda_temp_329 = true;
            }
#line 419 "TransportModule.cs"
            csharp2cuda_temp_325 = csharp2cuda_temp_329;
        }
        else
        {
#line 419 "TransportModule.cs"
            csharp2cuda_temp_325 = false;
        }
        if (csharp2cuda_temp_325)
        {
#line 420 "TransportModule.cs"
            {
#line 420 "TransportModule.cs"
                int index = 0;
                while (true)
                {
#line 420 "TransportModule.cs"
                    int csharp2cuda_temp_331 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_331))))
                        break;
#line 421 "TransportModule.cs"
#line 421 "TransportModule.cs"
                    float csharp2cuda_temp_332 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_332))))
                    {
#line 421 "TransportModule.cs"
#line 421 "TransportModule.cs"
                        int* csharp2cuda_temp_333 = &((output)->valid);
                        (*(csharp2cuda_temp_333) = 0);
                    }
#line 420 "TransportModule.cs"
                    int* csharp2cuda_temp_330 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                }
            }
        }
    }
}

#line 71 "TransportModule.cs"
__device__ float mathblocks_transport_mean_pairwise(
    const float* left,
    int left_count,
    const float* right,
    int right_count)
#line 77 "TransportModule.cs"
{
#line 78 "TransportModule.cs"
    float sum = 0.0f;
#line 79 "TransportModule.cs"
    {
#line 79 "TransportModule.cs"
        int left_index = 0;
        while (true)
        {
            if (!(((left_index) < (left_count))))
                break;
#line 80 "TransportModule.cs"
            {
#line 80 "TransportModule.cs"
                int right_index = 0;
                while (true)
                {
                    if (!(((right_index) < (right_count))))
                        break;
#line 81 "TransportModule.cs"
#line 81 "TransportModule.cs"
                    float* csharp2cuda_temp_2 = &(sum);
#line 81 "TransportModule.cs"
                    float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 81 "TransportModule.cs"
                    float csharp2cuda_temp_4 = (left)[left_index];
#line 81 "TransportModule.cs"
                    float csharp2cuda_temp_5 = (right)[right_index];
                    (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, fabsf(__fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5))));
#line 80 "TransportModule.cs"
                    int* csharp2cuda_temp_1 = &(right_index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 79 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(left_index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 82 "TransportModule.cs"
    return __fdiv_rn(sum, ((float)(csharp2cuda_i32_mul(left_count, right_count))));
}