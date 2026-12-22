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

#line 103 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 89 "TransportModule.cs"
__device__ double mathblocks_transport_mean_pairwise(
    const double* left,
    int left_count,
    const double* right,
    int right_count);

#line 71 "TransportModule.cs"
__device__ void mathblocks_transport_sort_indices(
    const double* locations,
    int count,
    int* result);

#line 52 "TransportModule.cs"
__device__ void mathblocks_transport_sort_values(
    const double* values,
    int count,
    double* result);

#line 103 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 109 "TransportModule.cs"
{
#line 110 "TransportModule.cs"
    int thread = threadIdx.x;
#line 111 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 111 "TransportModule.cs"
    if (((input_count) > (0)))
    {
#line 111 "TransportModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 111 "TransportModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 111 "TransportModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 112 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 112 "TransportModule.cs"
    if (((input_count) > (1)))
    {
#line 112 "TransportModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 112 "TransportModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 112 "TransportModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 113 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 113 "TransportModule.cs"
    if (((input_count) > (2)))
    {
#line 113 "TransportModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 113 "TransportModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 113 "TransportModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 114 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 114 "TransportModule.cs"
    if (((input_count) > (3)))
    {
#line 114 "TransportModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 114 "TransportModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 114 "TransportModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 115 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 115 "TransportModule.cs"
    if (((input_count) > (4)))
    {
#line 115 "TransportModule.cs"
        csharp2cuda_temp_4 = (inputs)[4];
    }
    else
    {
#line 115 "TransportModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 115 "TransportModule.cs"
    const MathBlockSlot* fifth = csharp2cuda_temp_4;
#line 116 "TransportModule.cs"
    if (((thread) == (0)))
#line 117 "TransportModule.cs"
    {
#line 118 "TransportModule.cs"
#line 118 "TransportModule.cs"
        double* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0);
#line 119 "TransportModule.cs"
#line 119 "TransportModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 120 "TransportModule.cs"
#line 120 "TransportModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 121 "TransportModule.cs"
#line 121 "TransportModule.cs"
        int* csharp2cuda_temp_8 = &((output)->columns);
        (*(csharp2cuda_temp_8) = 0);
#line 122 "TransportModule.cs"
#line 122 "TransportModule.cs"
        int* csharp2cuda_temp_9 = &((output)->count);
        (*(csharp2cuda_temp_9) = 0);
#line 123 "TransportModule.cs"
#line 123 "TransportModule.cs"
        int* csharp2cuda_temp_10 = &((output)->valid);
        (*(csharp2cuda_temp_10) = 1);
#line 124 "TransportModule.cs"
        {
#line 124 "TransportModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 125 "TransportModule.cs"
#line 125 "TransportModule.cs"
                MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 125 "TransportModule.cs"
                bool csharp2cuda_temp_13;
#line 125 "TransportModule.cs"
                if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
                {
#line 125 "TransportModule.cs"
                    MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 125 "TransportModule.cs"
                    bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 125 "TransportModule.cs"
                    csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
                }
                else
                {
#line 125 "TransportModule.cs"
                    csharp2cuda_temp_13 = true;
                }
                if (csharp2cuda_temp_13)
                {
#line 125 "TransportModule.cs"
#line 125 "TransportModule.cs"
                    int* csharp2cuda_temp_16 = &((output)->valid);
                    (*(csharp2cuda_temp_16) = 0);
                }
#line 124 "TransportModule.cs"
                int* csharp2cuda_temp_11 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
            }
        }
    }
#line 127 "TransportModule.cs"
    __syncthreads();
#line 128 "TransportModule.cs"
#line 128 "TransportModule.cs"
    bool csharp2cuda_temp_17 = (output)->valid;
    if ((!(csharp2cuda_temp_17)))
    {
#line 129 "TransportModule.cs"
        return;
    }
#line 131 "TransportModule.cs"
    double* csharp2cuda_temp_18;
#line 131 "TransportModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 131 "TransportModule.cs"
        csharp2cuda_temp_18 = ((double*)(nullptr));
    }
    else
    {
#line 131 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_19 = (first)->data_pointer;
#line 131 "TransportModule.cs"
        csharp2cuda_temp_18 = ((double*)(csharp2cuda_temp_19));
    }
#line 131 "TransportModule.cs"
    const double* a = csharp2cuda_temp_18;
#line 132 "TransportModule.cs"
    double* csharp2cuda_temp_20;
#line 132 "TransportModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 132 "TransportModule.cs"
        csharp2cuda_temp_20 = ((double*)(nullptr));
    }
    else
    {
#line 132 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_21 = (second)->data_pointer;
#line 132 "TransportModule.cs"
        csharp2cuda_temp_20 = ((double*)(csharp2cuda_temp_21));
    }
#line 132 "TransportModule.cs"
    const double* b = csharp2cuda_temp_20;
#line 133 "TransportModule.cs"
    double* csharp2cuda_temp_22;
#line 133 "TransportModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 133 "TransportModule.cs"
        csharp2cuda_temp_22 = ((double*)(nullptr));
    }
    else
    {
#line 133 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_23 = (third)->data_pointer;
#line 133 "TransportModule.cs"
        csharp2cuda_temp_22 = ((double*)(csharp2cuda_temp_23));
    }
#line 133 "TransportModule.cs"
    const double* c = csharp2cuda_temp_22;
#line 134 "TransportModule.cs"
    double* csharp2cuda_temp_24;
#line 134 "TransportModule.cs"
    if (((((void*)(fourth))) == (((void*)(nullptr)))))
    {
#line 134 "TransportModule.cs"
        csharp2cuda_temp_24 = ((double*)(nullptr));
    }
    else
    {
#line 134 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_25 = (fourth)->data_pointer;
#line 134 "TransportModule.cs"
        csharp2cuda_temp_24 = ((double*)(csharp2cuda_temp_25));
    }
#line 134 "TransportModule.cs"
    const double* d = csharp2cuda_temp_24;
#line 135 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->data_pointer;
#line 135 "TransportModule.cs"
    double* result = ((double*)(csharp2cuda_temp_26));
#line 136 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_27 = (output)->scratch_pointer;
#line 136 "TransportModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_27));
#line 138 "TransportModule.cs"
    if (((thread) == (0)))
#line 139 "TransportModule.cs"
    {
#line 140 "TransportModule.cs"
        switch (opcode)
        {
#line 142 "TransportModule.cs"
            case 0:
#line 143 "TransportModule.cs"
#line 143 "TransportModule.cs"
                int csharp2cuda_temp_28 = (first)->rows;
#line 143 "TransportModule.cs"
                int csharp2cuda_temp_29 = (first)->columns;
#line 143 "TransportModule.cs"
                bool csharp2cuda_temp_30;
#line 143 "TransportModule.cs"
                if (!(((csharp2cuda_temp_28) != (csharp2cuda_temp_29))))
                {
#line 143 "TransportModule.cs"
                    int csharp2cuda_temp_31 = (second)->count;
#line 143 "TransportModule.cs"
                    int csharp2cuda_temp_32 = (first)->rows;
#line 143 "TransportModule.cs"
                    csharp2cuda_temp_30 = ((csharp2cuda_temp_31) != (csharp2cuda_temp_32));
                }
                else
                {
#line 143 "TransportModule.cs"
                    csharp2cuda_temp_30 = true;
                }
                if (csharp2cuda_temp_30)
#line 144 "TransportModule.cs"
                {
#line 145 "TransportModule.cs"
#line 145 "TransportModule.cs"
                    int* csharp2cuda_temp_33 = &((output)->valid);
                    (*(csharp2cuda_temp_33) = 0);
#line 146 "TransportModule.cs"
                    break;
                }
#line 148 "TransportModule.cs"
                {
#line 149 "TransportModule.cs"
                    double total = 0.0;
#line 150 "TransportModule.cs"
                    {
#line 150 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 150 "TransportModule.cs"
                            int csharp2cuda_temp_35 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_35))))
                                break;
#line 151 "TransportModule.cs"
                            {
#line 152 "TransportModule.cs"
                                int column = 0;
#line 153 "TransportModule.cs"
#line 153 "TransportModule.cs"
                                double csharp2cuda_temp_36 = (b)[row];
#line 153 "TransportModule.cs"
                                int* csharp2cuda_temp_37 = &(column);
#line 153 "TransportModule.cs"
                                bool csharp2cuda_temp_38 = mathblocks_nonnegative_integer(csharp2cuda_temp_36, csharp2cuda_temp_37);
#line 153 "TransportModule.cs"
                                bool csharp2cuda_temp_39;
#line 153 "TransportModule.cs"
                                if (!((!(csharp2cuda_temp_38))))
                                {
#line 153 "TransportModule.cs"
                                    int csharp2cuda_temp_40 = (first)->columns;
#line 153 "TransportModule.cs"
                                    csharp2cuda_temp_39 = ((column) >= (csharp2cuda_temp_40));
                                }
                                else
                                {
#line 153 "TransportModule.cs"
                                    csharp2cuda_temp_39 = true;
                                }
                                if (csharp2cuda_temp_39)
#line 154 "TransportModule.cs"
                                {
#line 155 "TransportModule.cs"
#line 155 "TransportModule.cs"
                                    int* csharp2cuda_temp_41 = &((output)->valid);
                                    (*(csharp2cuda_temp_41) = 0);
#line 156 "TransportModule.cs"
                                    break;
                                }
#line 158 "TransportModule.cs"
#line 158 "TransportModule.cs"
                                double* csharp2cuda_temp_42 = &(total);
#line 158 "TransportModule.cs"
                                double csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 158 "TransportModule.cs"
                                int csharp2cuda_temp_44 = (first)->columns;
#line 158 "TransportModule.cs"
                                double csharp2cuda_temp_45 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_44), column)];
                                (*(csharp2cuda_temp_42) = __dadd_rn(csharp2cuda_temp_43, csharp2cuda_temp_45));
                            }
#line 150 "TransportModule.cs"
                            int* csharp2cuda_temp_34 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                        }
                    }
#line 160 "TransportModule.cs"
#line 160 "TransportModule.cs"
                    double* csharp2cuda_temp_46 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_46) = total);
#line 161 "TransportModule.cs"
                    break;
                }
#line 163 "TransportModule.cs"
            case 1:
#line 164 "TransportModule.cs"
#line 164 "TransportModule.cs"
                int csharp2cuda_temp_47 = (first)->rows;
#line 164 "TransportModule.cs"
                int csharp2cuda_temp_48 = (second)->rows;
#line 164 "TransportModule.cs"
                bool csharp2cuda_temp_49;
#line 164 "TransportModule.cs"
                if (!(((csharp2cuda_temp_47) != (csharp2cuda_temp_48))))
                {
#line 164 "TransportModule.cs"
                    int csharp2cuda_temp_50 = (first)->columns;
#line 164 "TransportModule.cs"
                    int csharp2cuda_temp_51 = (second)->columns;
#line 164 "TransportModule.cs"
                    csharp2cuda_temp_49 = ((csharp2cuda_temp_50) != (csharp2cuda_temp_51));
                }
                else
                {
#line 164 "TransportModule.cs"
                    csharp2cuda_temp_49 = true;
                }
                if (csharp2cuda_temp_49)
#line 165 "TransportModule.cs"
                {
#line 166 "TransportModule.cs"
#line 166 "TransportModule.cs"
                    int* csharp2cuda_temp_52 = &((output)->valid);
                    (*(csharp2cuda_temp_52) = 0);
#line 167 "TransportModule.cs"
                    break;
                }
#line 169 "TransportModule.cs"
                {
#line 170 "TransportModule.cs"
                    double total = 0.0;
#line 171 "TransportModule.cs"
                    {
#line 171 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 171 "TransportModule.cs"
                            int csharp2cuda_temp_54 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_54))))
                                break;
#line 172 "TransportModule.cs"
                            {
#line 172 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 172 "TransportModule.cs"
                                    int csharp2cuda_temp_56 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_56))))
                                        break;
#line 173 "TransportModule.cs"
#line 173 "TransportModule.cs"
                                    double* csharp2cuda_temp_57 = &(total);
#line 173 "TransportModule.cs"
                                    double csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
#line 173 "TransportModule.cs"
                                    int csharp2cuda_temp_59 = (first)->columns;
#line 173 "TransportModule.cs"
                                    double csharp2cuda_temp_60 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_59), column)];
#line 174 "TransportModule.cs"
                                    int csharp2cuda_temp_61 = (first)->columns;
#line 174 "TransportModule.cs"
                                    double csharp2cuda_temp_62 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_61), column)];
                                    (*(csharp2cuda_temp_57) = __dadd_rn(csharp2cuda_temp_58, __dmul_rn(csharp2cuda_temp_60, csharp2cuda_temp_62)));
#line 172 "TransportModule.cs"
                                    int* csharp2cuda_temp_55 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                                }
                            }
#line 171 "TransportModule.cs"
                            int* csharp2cuda_temp_53 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                        }
                    }
#line 175 "TransportModule.cs"
#line 175 "TransportModule.cs"
                    double* csharp2cuda_temp_63 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_63) = total);
#line 176 "TransportModule.cs"
                    break;
                }
#line 178 "TransportModule.cs"
            case 2:
#line 179 "TransportModule.cs"
#line 179 "TransportModule.cs"
                int csharp2cuda_temp_64 = (first)->count;
#line 179 "TransportModule.cs"
                bool csharp2cuda_temp_65;
#line 179 "TransportModule.cs"
                if (!(((csharp2cuda_temp_64) <= (0))))
                {
#line 179 "TransportModule.cs"
                    int csharp2cuda_temp_66 = (second)->count;
#line 179 "TransportModule.cs"
                    csharp2cuda_temp_65 = ((csharp2cuda_temp_66) <= (0));
                }
                else
                {
#line 179 "TransportModule.cs"
                    csharp2cuda_temp_65 = true;
                }
                if (csharp2cuda_temp_65)
#line 180 "TransportModule.cs"
                {
#line 181 "TransportModule.cs"
#line 181 "TransportModule.cs"
                    int* csharp2cuda_temp_67 = &((output)->valid);
                    (*(csharp2cuda_temp_67) = 0);
#line 182 "TransportModule.cs"
                    break;
                }
#line 184 "TransportModule.cs"
                {
#line 186 "TransportModule.cs"
                    int csharp2cuda_temp_68 = (first)->count;
#line 186 "TransportModule.cs"
                    int csharp2cuda_temp_69 = (second)->count;
#line 185 "TransportModule.cs"
                    double cross = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_68, b, csharp2cuda_temp_69);
#line 188 "TransportModule.cs"
                    int csharp2cuda_temp_70 = (first)->count;
#line 188 "TransportModule.cs"
                    int csharp2cuda_temp_71 = (first)->count;
#line 187 "TransportModule.cs"
                    double left_within = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_70, a, csharp2cuda_temp_71);
#line 190 "TransportModule.cs"
                    int csharp2cuda_temp_72 = (second)->count;
#line 190 "TransportModule.cs"
                    int csharp2cuda_temp_73 = (second)->count;
#line 189 "TransportModule.cs"
                    double right_within = mathblocks_transport_mean_pairwise(b, csharp2cuda_temp_72, b, csharp2cuda_temp_73);
#line 191 "TransportModule.cs"
                    double squared = __dsub_rn(__dsub_rn(__dmul_rn(2.0, cross), left_within), right_within);
#line 192 "TransportModule.cs"
#line 192 "TransportModule.cs"
                    double* csharp2cuda_temp_74 = &((output)->scalar_value);
#line 192 "TransportModule.cs"
                    double csharp2cuda_temp_75;
#line 192 "TransportModule.cs"
                    if (((squared) > (0.0)))
                    {
#line 192 "TransportModule.cs"
                        csharp2cuda_temp_75 = squared;
                    }
                    else
                    {
#line 192 "TransportModule.cs"
                        csharp2cuda_temp_75 = 0.0;
                    }
                    (*(csharp2cuda_temp_74) = mathblocks_square_root(csharp2cuda_temp_75));
#line 193 "TransportModule.cs"
                    break;
                }
#line 195 "TransportModule.cs"
            case 3:
#line 196 "TransportModule.cs"
#line 196 "TransportModule.cs"
                int csharp2cuda_temp_76 = (first)->rows;
#line 196 "TransportModule.cs"
                int csharp2cuda_temp_77 = (first)->columns;
#line 196 "TransportModule.cs"
                bool csharp2cuda_temp_78;
#line 196 "TransportModule.cs"
                if (!(((csharp2cuda_temp_76) != (csharp2cuda_temp_77))))
                {
#line 196 "TransportModule.cs"
                    int csharp2cuda_temp_79 = (first)->rows;
#line 196 "TransportModule.cs"
                    csharp2cuda_temp_78 = ((csharp2cuda_temp_79) > (20));
                }
                else
                {
#line 196 "TransportModule.cs"
                    csharp2cuda_temp_78 = true;
                }
#line 196 "TransportModule.cs"
                bool csharp2cuda_temp_80;
#line 196 "TransportModule.cs"
                if (!(csharp2cuda_temp_78))
                {
#line 196 "TransportModule.cs"
                    csharp2cuda_temp_80 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 196 "TransportModule.cs"
                    csharp2cuda_temp_80 = true;
                }
                if (csharp2cuda_temp_80)
#line 197 "TransportModule.cs"
                {
#line 198 "TransportModule.cs"
#line 198 "TransportModule.cs"
                    int* csharp2cuda_temp_81 = &((output)->valid);
                    (*(csharp2cuda_temp_81) = 0);
#line 199 "TransportModule.cs"
                    break;
                }
#line 201 "TransportModule.cs"
                {
#line 202 "TransportModule.cs"
                    int size = (first)->rows;
#line 203 "TransportModule.cs"
                    int state_count = csharp2cuda_i32_shl(1, size);
#line 204 "TransportModule.cs"
#line 204 "TransportModule.cs"
                    bool csharp2cuda_temp_82 = mathblocks_sequence_set_vector_shape(output, size);
                    if ((!(csharp2cuda_temp_82)))
                    {
#line 205 "TransportModule.cs"
                        break;
                    }
#line 206 "TransportModule.cs"
                    double* values = scratch;
#line 207 "TransportModule.cs"
                    int* previous_mask = ((int*)(csharp2cuda_pointer_add(values, state_count)));
#line 208 "TransportModule.cs"
                    int* chosen_column = csharp2cuda_pointer_add(previous_mask, state_count);
#line 209 "TransportModule.cs"
                    {
#line 209 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (state_count))))
                                break;
#line 210 "TransportModule.cs"
                            {
#line 211 "TransportModule.cs"
#line 211 "TransportModule.cs"
                                double* csharp2cuda_temp_84 = &((values)[index]);
                                (*(csharp2cuda_temp_84) = mathblocks_positive_infinity());
#line 212 "TransportModule.cs"
#line 212 "TransportModule.cs"
                                int* csharp2cuda_temp_85 = &((previous_mask)[index]);
                                (*(csharp2cuda_temp_85) = 0);
#line 213 "TransportModule.cs"
#line 213 "TransportModule.cs"
                                int* csharp2cuda_temp_86 = &((chosen_column)[index]);
                                (*(csharp2cuda_temp_86) = 0);
                            }
#line 209 "TransportModule.cs"
                            int* csharp2cuda_temp_83 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_83));
                        }
                    }
#line 215 "TransportModule.cs"
#line 215 "TransportModule.cs"
                    double* csharp2cuda_temp_87 = &((values)[0]);
                    (*(csharp2cuda_temp_87) = 0.0);
#line 216 "TransportModule.cs"
                    {
#line 216 "TransportModule.cs"
                        int mask = 0;
                        while (true)
                        {
                            if (!(((mask) < (state_count))))
                                break;
#line 217 "TransportModule.cs"
                            {
#line 218 "TransportModule.cs"
                                int row = mathblocks_advanced_popcount(mask);
#line 219 "TransportModule.cs"
#line 219 "TransportModule.cs"
                                bool csharp2cuda_temp_89;
#line 219 "TransportModule.cs"
                                if (!(((row) >= (size))))
                                {
#line 219 "TransportModule.cs"
                                    double csharp2cuda_temp_90 = (values)[mask];
#line 219 "TransportModule.cs"
                                    csharp2cuda_temp_89 = (!(isfinite(csharp2cuda_temp_90)));
                                }
                                else
                                {
#line 219 "TransportModule.cs"
                                    csharp2cuda_temp_89 = true;
                                }
                                if (csharp2cuda_temp_89)
                                {
#line 220 "TransportModule.cs"
                                    goto csharp2cuda_for_continue_6;
                                }
#line 221 "TransportModule.cs"
                                {
#line 221 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 222 "TransportModule.cs"
                                        {
#line 223 "TransportModule.cs"
                                            if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, column))) != (0)))
                                            {
#line 224 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 225 "TransportModule.cs"
                                            int next = csharp2cuda_i32_or(mask, csharp2cuda_i32_shl(1, column));
#line 226 "TransportModule.cs"
                                            double csharp2cuda_temp_92 = (values)[mask];
#line 226 "TransportModule.cs"
                                            double csharp2cuda_temp_93 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 226 "TransportModule.cs"
                                            double candidate = __dadd_rn(csharp2cuda_temp_92, csharp2cuda_temp_93);
#line 227 "TransportModule.cs"
#line 227 "TransportModule.cs"
                                            double csharp2cuda_temp_94 = (values)[next];
                                            if (((candidate) >= (csharp2cuda_temp_94)))
                                            {
#line 228 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 229 "TransportModule.cs"
#line 229 "TransportModule.cs"
                                            double* csharp2cuda_temp_95 = &((values)[next]);
                                            (*(csharp2cuda_temp_95) = candidate);
#line 230 "TransportModule.cs"
#line 230 "TransportModule.cs"
                                            int* csharp2cuda_temp_96 = &((previous_mask)[next]);
                                            (*(csharp2cuda_temp_96) = mask);
#line 231 "TransportModule.cs"
#line 231 "TransportModule.cs"
                                            int* csharp2cuda_temp_97 = &((chosen_column)[next]);
                                            (*(csharp2cuda_temp_97) = column);
                                        }
                                        csharp2cuda_for_continue_5:
#line 221 "TransportModule.cs"
                                        int* csharp2cuda_temp_91 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_6:
#line 216 "TransportModule.cs"
                            int* csharp2cuda_temp_88 = &(mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_88));
                        }
                    }
#line 234 "TransportModule.cs"
                    int current = csharp2cuda_i32_sub(state_count, 1);
#line 235 "TransportModule.cs"
                    {
#line 235 "TransportModule.cs"
                        int row = csharp2cuda_i32_sub(size, 1);
                        while (true)
                        {
                            if (!(((row) >= (0))))
                                break;
#line 236 "TransportModule.cs"
                            {
#line 237 "TransportModule.cs"
#line 237 "TransportModule.cs"
                                double* csharp2cuda_temp_99 = &((result)[row]);
#line 237 "TransportModule.cs"
                                int csharp2cuda_temp_100 = (chosen_column)[current];
                                (*(csharp2cuda_temp_99) = ((double)(csharp2cuda_temp_100)));
#line 238 "TransportModule.cs"
#line 238 "TransportModule.cs"
                                int* csharp2cuda_temp_101 = &(current);
#line 238 "TransportModule.cs"
                                int csharp2cuda_temp_102 = (previous_mask)[current];
                                (*(csharp2cuda_temp_101) = csharp2cuda_temp_102);
                            }
#line 235 "TransportModule.cs"
                            int* csharp2cuda_temp_98 = &(row);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_98));
                        }
                    }
#line 240 "TransportModule.cs"
                    break;
                }
#line 242 "TransportModule.cs"
            case 4:
#line 243 "TransportModule.cs"
#line 243 "TransportModule.cs"
                int csharp2cuda_temp_103 = (first)->count;
#line 243 "TransportModule.cs"
                int csharp2cuda_temp_104 = (second)->count;
#line 243 "TransportModule.cs"
                bool csharp2cuda_temp_105 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_103, csharp2cuda_temp_104);
                if ((!(csharp2cuda_temp_105)))
                {
#line 244 "TransportModule.cs"
                    break;
                }
#line 245 "TransportModule.cs"
#line 245 "TransportModule.cs"
                int csharp2cuda_temp_106 = (first)->count;
#line 245 "TransportModule.cs"
                bool csharp2cuda_temp_107;
#line 245 "TransportModule.cs"
                if (!((!(mathblocks_advanced_distribution(a, csharp2cuda_temp_106)))))
                {
#line 246 "TransportModule.cs"
                    int csharp2cuda_temp_108 = (second)->count;
#line 245 "TransportModule.cs"
                    csharp2cuda_temp_107 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_108)));
                }
                else
                {
#line 245 "TransportModule.cs"
                    csharp2cuda_temp_107 = true;
                }
                if (csharp2cuda_temp_107)
#line 247 "TransportModule.cs"
                {
#line 248 "TransportModule.cs"
#line 248 "TransportModule.cs"
                    int* csharp2cuda_temp_109 = &((output)->valid);
                    (*(csharp2cuda_temp_109) = 0);
#line 249 "TransportModule.cs"
                    break;
                }
#line 251 "TransportModule.cs"
                {
#line 251 "TransportModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 251 "TransportModule.cs"
                        int csharp2cuda_temp_111 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_111))))
                            break;
#line 252 "TransportModule.cs"
#line 252 "TransportModule.cs"
                        double* csharp2cuda_temp_112 = &((result)[index]);
                        (*(csharp2cuda_temp_112) = 0.0);
#line 251 "TransportModule.cs"
                        int* csharp2cuda_temp_110 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_110));
                    }
                }
#line 253 "TransportModule.cs"
                {
#line 254 "TransportModule.cs"
                    int left_index = 0;
#line 255 "TransportModule.cs"
                    int right_index = 0;
#line 256 "TransportModule.cs"
                    double left_remaining = (a)[0];
#line 257 "TransportModule.cs"
                    double right_remaining = (b)[0];
#line 258 "TransportModule.cs"
                    while (true)
                    {
#line 258 "TransportModule.cs"
                        int csharp2cuda_temp_113 = (first)->count;
#line 258 "TransportModule.cs"
                        bool csharp2cuda_temp_114;
#line 258 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_113)))
                        {
#line 258 "TransportModule.cs"
                            int csharp2cuda_temp_115 = (second)->count;
#line 258 "TransportModule.cs"
                            csharp2cuda_temp_114 = ((right_index) < (csharp2cuda_temp_115));
                        }
                        else
                        {
#line 258 "TransportModule.cs"
                            csharp2cuda_temp_114 = false;
                        }
                        if (!(csharp2cuda_temp_114))
                            break;
#line 259 "TransportModule.cs"
                        {
#line 260 "TransportModule.cs"
                            double csharp2cuda_temp_116;
#line 260 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 260 "TransportModule.cs"
                                csharp2cuda_temp_116 = left_remaining;
                            }
                            else
                            {
#line 260 "TransportModule.cs"
                                csharp2cuda_temp_116 = right_remaining;
                            }
#line 260 "TransportModule.cs"
                            double amount = csharp2cuda_temp_116;
#line 263 "TransportModule.cs"
#line 263 "TransportModule.cs"
                            int csharp2cuda_temp_117 = (second)->count;
#line 263 "TransportModule.cs"
                            double* csharp2cuda_temp_118 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_index, csharp2cuda_temp_117), right_index)]);
#line 263 "TransportModule.cs"
                            double csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
                            (*(csharp2cuda_temp_118) = __dadd_rn(csharp2cuda_temp_119, amount));
#line 264 "TransportModule.cs"
#line 264 "TransportModule.cs"
                            double* csharp2cuda_temp_120 = &(left_remaining);
#line 264 "TransportModule.cs"
                            double csharp2cuda_temp_121 = *(csharp2cuda_temp_120);
                            (*(csharp2cuda_temp_120) = __dsub_rn(csharp2cuda_temp_121, amount));
#line 265 "TransportModule.cs"
#line 265 "TransportModule.cs"
                            double* csharp2cuda_temp_122 = &(right_remaining);
#line 265 "TransportModule.cs"
                            double csharp2cuda_temp_123 = *(csharp2cuda_temp_122);
                            (*(csharp2cuda_temp_122) = __dsub_rn(csharp2cuda_temp_123, amount));
#line 266 "TransportModule.cs"
#line 266 "TransportModule.cs"
                            bool csharp2cuda_temp_124;
#line 266 "TransportModule.cs"
                            if (((left_remaining) == (0.0)))
                            {
#line 266 "TransportModule.cs"
                                int* csharp2cuda_temp_125 = &(left_index);
#line 266 "TransportModule.cs"
                                int csharp2cuda_temp_126 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_125));
#line 266 "TransportModule.cs"
                                int csharp2cuda_temp_127 = (first)->count;
#line 266 "TransportModule.cs"
                                csharp2cuda_temp_124 = ((csharp2cuda_temp_126) < (csharp2cuda_temp_127));
                            }
                            else
                            {
#line 266 "TransportModule.cs"
                                csharp2cuda_temp_124 = false;
                            }
                            if (csharp2cuda_temp_124)
                            {
#line 267 "TransportModule.cs"
#line 267 "TransportModule.cs"
                                double* csharp2cuda_temp_128 = &(left_remaining);
#line 267 "TransportModule.cs"
                                double csharp2cuda_temp_129 = (a)[left_index];
                                (*(csharp2cuda_temp_128) = csharp2cuda_temp_129);
                            }
#line 268 "TransportModule.cs"
#line 268 "TransportModule.cs"
                            bool csharp2cuda_temp_130;
#line 268 "TransportModule.cs"
                            if (((right_remaining) == (0.0)))
                            {
#line 268 "TransportModule.cs"
                                int* csharp2cuda_temp_131 = &(right_index);
#line 268 "TransportModule.cs"
                                int csharp2cuda_temp_132 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_131));
#line 268 "TransportModule.cs"
                                int csharp2cuda_temp_133 = (second)->count;
#line 268 "TransportModule.cs"
                                csharp2cuda_temp_130 = ((csharp2cuda_temp_132) < (csharp2cuda_temp_133));
                            }
                            else
                            {
#line 268 "TransportModule.cs"
                                csharp2cuda_temp_130 = false;
                            }
                            if (csharp2cuda_temp_130)
                            {
#line 269 "TransportModule.cs"
#line 269 "TransportModule.cs"
                                double* csharp2cuda_temp_134 = &(right_remaining);
#line 269 "TransportModule.cs"
                                double csharp2cuda_temp_135 = (b)[right_index];
                                (*(csharp2cuda_temp_134) = csharp2cuda_temp_135);
                            }
                        }
                    }
#line 271 "TransportModule.cs"
                    break;
                }
#line 273 "TransportModule.cs"
            case 5:
#line 274 "TransportModule.cs"
#line 274 "TransportModule.cs"
                int csharp2cuda_temp_136 = (first)->count;
#line 274 "TransportModule.cs"
                int csharp2cuda_temp_137 = (second)->count;
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_138;
#line 274 "TransportModule.cs"
                if (!(((csharp2cuda_temp_136) != (csharp2cuda_temp_137))))
                {
#line 275 "TransportModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_138 = (!(mathblocks_advanced_distribution(a, csharp2cuda_temp_139)));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_138 = true;
                }
#line 274 "TransportModule.cs"
                bool csharp2cuda_temp_140;
#line 274 "TransportModule.cs"
                if (!(csharp2cuda_temp_138))
                {
#line 276 "TransportModule.cs"
                    int csharp2cuda_temp_141 = (second)->count;
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_140 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_141)));
                }
                else
                {
#line 274 "TransportModule.cs"
                    csharp2cuda_temp_140 = true;
                }
                if (csharp2cuda_temp_140)
#line 277 "TransportModule.cs"
                {
#line 278 "TransportModule.cs"
#line 278 "TransportModule.cs"
                    int* csharp2cuda_temp_142 = &((output)->valid);
                    (*(csharp2cuda_temp_142) = 0);
#line 279 "TransportModule.cs"
                    break;
                }
#line 281 "TransportModule.cs"
                {
#line 282 "TransportModule.cs"
                    double cumulative = 0.0;
#line 283 "TransportModule.cs"
                    double total = 0.0;
#line 284 "TransportModule.cs"
                    {
#line 284 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 284 "TransportModule.cs"
                            int csharp2cuda_temp_144 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_144, 1)))))
                                break;
#line 285 "TransportModule.cs"
                            {
#line 286 "TransportModule.cs"
#line 286 "TransportModule.cs"
                                double* csharp2cuda_temp_145 = &(cumulative);
#line 286 "TransportModule.cs"
                                double csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 286 "TransportModule.cs"
                                double csharp2cuda_temp_147 = (a)[index];
#line 286 "TransportModule.cs"
                                double csharp2cuda_temp_148 = (b)[index];
                                (*(csharp2cuda_temp_145) = __dadd_rn(csharp2cuda_temp_146, __dsub_rn(csharp2cuda_temp_147, csharp2cuda_temp_148)));
#line 287 "TransportModule.cs"
#line 287 "TransportModule.cs"
                                double* csharp2cuda_temp_149 = &(total);
#line 287 "TransportModule.cs"
                                double csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
                                (*(csharp2cuda_temp_149) = __dadd_rn(csharp2cuda_temp_150, fabs(cumulative)));
                            }
#line 284 "TransportModule.cs"
                            int* csharp2cuda_temp_143 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
                        }
                    }
#line 289 "TransportModule.cs"
#line 289 "TransportModule.cs"
                    double* csharp2cuda_temp_151 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_151) = total);
#line 290 "TransportModule.cs"
                    break;
                }
#line 292 "TransportModule.cs"
            case 6:
#line 293 "TransportModule.cs"
#line 293 "TransportModule.cs"
                int csharp2cuda_temp_152 = (first)->rows;
#line 293 "TransportModule.cs"
                int csharp2cuda_temp_153 = (first)->columns;
#line 293 "TransportModule.cs"
                bool csharp2cuda_temp_154 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_152, csharp2cuda_temp_153);
                if ((!(csharp2cuda_temp_154)))
                {
#line 294 "TransportModule.cs"
                    break;
                }
#line 295 "TransportModule.cs"
#line 295 "TransportModule.cs"
                int csharp2cuda_temp_155 = (first)->rows;
#line 295 "TransportModule.cs"
                int csharp2cuda_temp_156 = (second)->count;
#line 295 "TransportModule.cs"
                bool csharp2cuda_temp_157;
#line 295 "TransportModule.cs"
                if (!(((csharp2cuda_temp_155) != (csharp2cuda_temp_156))))
                {
#line 295 "TransportModule.cs"
                    int csharp2cuda_temp_158 = (first)->columns;
#line 295 "TransportModule.cs"
                    int csharp2cuda_temp_159 = (third)->count;
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_157 = ((csharp2cuda_temp_158) != (csharp2cuda_temp_159));
                }
                else
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_157 = true;
                }
#line 295 "TransportModule.cs"
                bool csharp2cuda_temp_160;
#line 295 "TransportModule.cs"
                if (!(csharp2cuda_temp_157))
                {
#line 296 "TransportModule.cs"
                    int csharp2cuda_temp_161 = (second)->count;
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_160 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_161)));
                }
                else
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_160 = true;
                }
#line 295 "TransportModule.cs"
                bool csharp2cuda_temp_162;
#line 295 "TransportModule.cs"
                if (!(csharp2cuda_temp_160))
                {
#line 297 "TransportModule.cs"
                    int csharp2cuda_temp_163 = (third)->count;
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_162 = (!(mathblocks_advanced_distribution(c, csharp2cuda_temp_163)));
                }
                else
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_162 = true;
                }
#line 295 "TransportModule.cs"
                bool csharp2cuda_temp_164;
#line 295 "TransportModule.cs"
                if (!(csharp2cuda_temp_162))
                {
#line 298 "TransportModule.cs"
                    double csharp2cuda_temp_165 = (fourth)->scalar_value;
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_164 = ((csharp2cuda_temp_165) <= (0.0));
                }
                else
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_164 = true;
                }
#line 295 "TransportModule.cs"
                bool csharp2cuda_temp_166;
#line 295 "TransportModule.cs"
                if (!(csharp2cuda_temp_164))
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_166 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 295 "TransportModule.cs"
                    csharp2cuda_temp_166 = true;
                }
                if (csharp2cuda_temp_166)
#line 299 "TransportModule.cs"
                {
#line 300 "TransportModule.cs"
#line 300 "TransportModule.cs"
                    int* csharp2cuda_temp_167 = &((output)->valid);
                    (*(csharp2cuda_temp_167) = 0);
#line 301 "TransportModule.cs"
                    break;
                }
#line 303 "TransportModule.cs"
                {
#line 304 "TransportModule.cs"
                    int iterations = 0;
#line 305 "TransportModule.cs"
#line 305 "TransportModule.cs"
                    double csharp2cuda_temp_168 = (fifth)->scalar_value;
#line 305 "TransportModule.cs"
                    int* csharp2cuda_temp_169 = &(iterations);
#line 305 "TransportModule.cs"
                    bool csharp2cuda_temp_170 = mathblocks_sequence_positive_integer(csharp2cuda_temp_168, csharp2cuda_temp_169);
#line 305 "TransportModule.cs"
                    bool csharp2cuda_temp_171;
#line 305 "TransportModule.cs"
                    if (!((!(csharp2cuda_temp_170))))
                    {
#line 305 "TransportModule.cs"
                        csharp2cuda_temp_171 = ((iterations) > (10000));
                    }
                    else
                    {
#line 305 "TransportModule.cs"
                        csharp2cuda_temp_171 = true;
                    }
                    if (csharp2cuda_temp_171)
#line 306 "TransportModule.cs"
                    {
#line 307 "TransportModule.cs"
#line 307 "TransportModule.cs"
                        int* csharp2cuda_temp_172 = &((output)->valid);
                        (*(csharp2cuda_temp_172) = 0);
#line 308 "TransportModule.cs"
                        break;
                    }
#line 310 "TransportModule.cs"
                    double* kernel = scratch;
#line 311 "TransportModule.cs"
                    int csharp2cuda_temp_173 = (first)->count;
#line 311 "TransportModule.cs"
                    double* left_scale = csharp2cuda_pointer_add(kernel, csharp2cuda_temp_173);
#line 312 "TransportModule.cs"
                    int csharp2cuda_temp_174 = (first)->rows;
#line 312 "TransportModule.cs"
                    double* right_scale = csharp2cuda_pointer_add(left_scale, csharp2cuda_temp_174);
#line 313 "TransportModule.cs"
                    {
#line 313 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 313 "TransportModule.cs"
                            int csharp2cuda_temp_176 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_176))))
                                break;
#line 314 "TransportModule.cs"
                            {
#line 314 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 314 "TransportModule.cs"
                                    int csharp2cuda_temp_178 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_178))))
                                        break;
#line 315 "TransportModule.cs"
#line 315 "TransportModule.cs"
                                    int csharp2cuda_temp_179 = (first)->columns;
#line 315 "TransportModule.cs"
                                    double* csharp2cuda_temp_180 = &((kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_179), column)]);
#line 316 "TransportModule.cs"
                                    int csharp2cuda_temp_181 = (first)->columns;
#line 316 "TransportModule.cs"
                                    double csharp2cuda_temp_182 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_181), column)];
#line 317 "TransportModule.cs"
                                    double csharp2cuda_temp_183 = (fourth)->scalar_value;
#line 316 "TransportModule.cs"
                                    double csharp2cuda_temp_184 = __ddiv_rn((-(csharp2cuda_temp_182)), csharp2cuda_temp_183);
                                    (*(csharp2cuda_temp_180) = mathblocks_exponential(csharp2cuda_temp_184));
#line 314 "TransportModule.cs"
                                    int* csharp2cuda_temp_177 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_177));
                                }
                            }
#line 313 "TransportModule.cs"
                            int* csharp2cuda_temp_175 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_175));
                        }
                    }
#line 318 "TransportModule.cs"
                    {
#line 318 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 318 "TransportModule.cs"
                            int csharp2cuda_temp_186 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_186))))
                                break;
#line 319 "TransportModule.cs"
#line 319 "TransportModule.cs"
                            double* csharp2cuda_temp_187 = &((left_scale)[row]);
                            (*(csharp2cuda_temp_187) = 1.0);
#line 318 "TransportModule.cs"
                            int* csharp2cuda_temp_185 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_185));
                        }
                    }
#line 320 "TransportModule.cs"
                    {
#line 320 "TransportModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 320 "TransportModule.cs"
                            int csharp2cuda_temp_189 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_189))))
                                break;
#line 321 "TransportModule.cs"
#line 321 "TransportModule.cs"
                            double* csharp2cuda_temp_190 = &((right_scale)[column]);
                            (*(csharp2cuda_temp_190) = 1.0);
#line 320 "TransportModule.cs"
                            int* csharp2cuda_temp_188 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
                        }
                    }
#line 322 "TransportModule.cs"
                    {
#line 322 "TransportModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 323 "TransportModule.cs"
                            {
#line 324 "TransportModule.cs"
                                {
#line 324 "TransportModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 324 "TransportModule.cs"
                                        int csharp2cuda_temp_193 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_193))))
                                            break;
#line 325 "TransportModule.cs"
                                        {
#line 326 "TransportModule.cs"
                                            double sum = 0.0;
#line 327 "TransportModule.cs"
                                            {
#line 327 "TransportModule.cs"
                                                int column = 0;
                                                while (true)
                                                {
#line 327 "TransportModule.cs"
                                                    int csharp2cuda_temp_195 = (first)->columns;
                                                    if (!(((column) < (csharp2cuda_temp_195))))
                                                        break;
#line 328 "TransportModule.cs"
#line 328 "TransportModule.cs"
                                                    double* csharp2cuda_temp_196 = &(sum);
#line 328 "TransportModule.cs"
                                                    double csharp2cuda_temp_197 = *(csharp2cuda_temp_196);
#line 328 "TransportModule.cs"
                                                    int csharp2cuda_temp_198 = (first)->columns;
#line 328 "TransportModule.cs"
                                                    double csharp2cuda_temp_199 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_198), column)];
#line 328 "TransportModule.cs"
                                                    double csharp2cuda_temp_200 = (right_scale)[column];
                                                    (*(csharp2cuda_temp_196) = __dadd_rn(csharp2cuda_temp_197, __dmul_rn(csharp2cuda_temp_199, csharp2cuda_temp_200)));
#line 327 "TransportModule.cs"
                                                    int* csharp2cuda_temp_194 = &(column);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_194));
                                                }
                                            }
#line 329 "TransportModule.cs"
#line 329 "TransportModule.cs"
                                            double* csharp2cuda_temp_201 = &((left_scale)[row]);
#line 329 "TransportModule.cs"
                                            double csharp2cuda_temp_202 = (b)[row];
#line 329 "TransportModule.cs"
                                            double csharp2cuda_temp_203 = __ddiv_rn(csharp2cuda_temp_202, sum);
                                            (*(csharp2cuda_temp_201) = csharp2cuda_temp_203);
                                        }
#line 324 "TransportModule.cs"
                                        int* csharp2cuda_temp_192 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_192));
                                    }
                                }
#line 331 "TransportModule.cs"
                                {
#line 331 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
#line 331 "TransportModule.cs"
                                        int csharp2cuda_temp_205 = (first)->columns;
                                        if (!(((column) < (csharp2cuda_temp_205))))
                                            break;
#line 332 "TransportModule.cs"
                                        {
#line 333 "TransportModule.cs"
                                            double sum = 0.0;
#line 334 "TransportModule.cs"
                                            {
#line 334 "TransportModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
#line 334 "TransportModule.cs"
                                                    int csharp2cuda_temp_207 = (first)->rows;
                                                    if (!(((row) < (csharp2cuda_temp_207))))
                                                        break;
#line 335 "TransportModule.cs"
#line 335 "TransportModule.cs"
                                                    double* csharp2cuda_temp_208 = &(sum);
#line 335 "TransportModule.cs"
                                                    double csharp2cuda_temp_209 = *(csharp2cuda_temp_208);
#line 335 "TransportModule.cs"
                                                    int csharp2cuda_temp_210 = (first)->columns;
#line 335 "TransportModule.cs"
                                                    double csharp2cuda_temp_211 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_210), column)];
#line 335 "TransportModule.cs"
                                                    double csharp2cuda_temp_212 = (left_scale)[row];
                                                    (*(csharp2cuda_temp_208) = __dadd_rn(csharp2cuda_temp_209, __dmul_rn(csharp2cuda_temp_211, csharp2cuda_temp_212)));
#line 334 "TransportModule.cs"
                                                    int* csharp2cuda_temp_206 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_206));
                                                }
                                            }
#line 336 "TransportModule.cs"
#line 336 "TransportModule.cs"
                                            double* csharp2cuda_temp_213 = &((right_scale)[column]);
#line 336 "TransportModule.cs"
                                            double csharp2cuda_temp_214 = (c)[column];
#line 336 "TransportModule.cs"
                                            double csharp2cuda_temp_215 = __ddiv_rn(csharp2cuda_temp_214, sum);
                                            (*(csharp2cuda_temp_213) = csharp2cuda_temp_215);
                                        }
#line 331 "TransportModule.cs"
                                        int* csharp2cuda_temp_204 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_204));
                                    }
                                }
                            }
#line 322 "TransportModule.cs"
                            int* csharp2cuda_temp_191 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_191));
                        }
                    }
#line 339 "TransportModule.cs"
                    {
#line 339 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 339 "TransportModule.cs"
                            int csharp2cuda_temp_217 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_217))))
                                break;
#line 340 "TransportModule.cs"
                            {
#line 340 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 340 "TransportModule.cs"
                                    int csharp2cuda_temp_219 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_219))))
                                        break;
#line 341 "TransportModule.cs"
#line 341 "TransportModule.cs"
                                    int csharp2cuda_temp_220 = (first)->columns;
#line 341 "TransportModule.cs"
                                    double* csharp2cuda_temp_221 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_220), column)]);
#line 342 "TransportModule.cs"
                                    double csharp2cuda_temp_222 = (left_scale)[row];
#line 342 "TransportModule.cs"
                                    int csharp2cuda_temp_223 = (first)->columns;
#line 342 "TransportModule.cs"
                                    double csharp2cuda_temp_224 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_223), column)];
#line 343 "TransportModule.cs"
                                    double csharp2cuda_temp_225 = (right_scale)[column];
                                    (*(csharp2cuda_temp_221) = __dmul_rn(__dmul_rn(csharp2cuda_temp_222, csharp2cuda_temp_224), csharp2cuda_temp_225));
#line 340 "TransportModule.cs"
                                    int* csharp2cuda_temp_218 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_218));
                                }
                            }
#line 339 "TransportModule.cs"
                            int* csharp2cuda_temp_216 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_216));
                        }
                    }
#line 344 "TransportModule.cs"
                    break;
                }
#line 346 "TransportModule.cs"
            case 7:
#line 347 "TransportModule.cs"
#line 347 "TransportModule.cs"
                int csharp2cuda_temp_226 = (first)->count;
#line 347 "TransportModule.cs"
                bool csharp2cuda_temp_227;
#line 347 "TransportModule.cs"
                if (!(((csharp2cuda_temp_226) <= (0))))
                {
#line 347 "TransportModule.cs"
                    int csharp2cuda_temp_228 = (first)->count;
#line 347 "TransportModule.cs"
                    int csharp2cuda_temp_229 = (second)->count;
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_227 = ((csharp2cuda_temp_228) != (csharp2cuda_temp_229));
                }
                else
                {
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_227 = true;
                }
#line 347 "TransportModule.cs"
                bool csharp2cuda_temp_230;
#line 347 "TransportModule.cs"
                if (!(csharp2cuda_temp_227))
                {
#line 348 "TransportModule.cs"
                    double csharp2cuda_temp_231 = (third)->scalar_value;
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_230 = ((csharp2cuda_temp_231) < (1.0));
                }
                else
                {
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_230 = true;
                }
#line 347 "TransportModule.cs"
                bool csharp2cuda_temp_232;
#line 347 "TransportModule.cs"
                if (!(csharp2cuda_temp_230))
                {
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_232 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 347 "TransportModule.cs"
                    csharp2cuda_temp_232 = true;
                }
                if (csharp2cuda_temp_232)
#line 349 "TransportModule.cs"
                {
#line 350 "TransportModule.cs"
#line 350 "TransportModule.cs"
                    int* csharp2cuda_temp_233 = &((output)->valid);
                    (*(csharp2cuda_temp_233) = 0);
#line 351 "TransportModule.cs"
                    break;
                }
#line 353 "TransportModule.cs"
                {
#line 354 "TransportModule.cs"
                    double* left_sorted = scratch;
#line 355 "TransportModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
#line 355 "TransportModule.cs"
                    double* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_234);
#line 356 "TransportModule.cs"
#line 356 "TransportModule.cs"
                    int csharp2cuda_temp_235 = (first)->count;
                    mathblocks_transport_sort_values(a, csharp2cuda_temp_235, left_sorted);
#line 357 "TransportModule.cs"
#line 357 "TransportModule.cs"
                    int csharp2cuda_temp_236 = (second)->count;
                    mathblocks_transport_sort_values(b, csharp2cuda_temp_236, right_sorted);
#line 358 "TransportModule.cs"
                    double sum = 0.0;
#line 359 "TransportModule.cs"
                    {
#line 359 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 359 "TransportModule.cs"
                            int csharp2cuda_temp_238 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_238))))
                                break;
#line 360 "TransportModule.cs"
#line 360 "TransportModule.cs"
                            double* csharp2cuda_temp_239 = &(sum);
#line 360 "TransportModule.cs"
                            double csharp2cuda_temp_240 = *(csharp2cuda_temp_239);
#line 361 "TransportModule.cs"
                            double csharp2cuda_temp_241 = (left_sorted)[index];
#line 361 "TransportModule.cs"
                            double csharp2cuda_temp_242 = (right_sorted)[index];
#line 362 "TransportModule.cs"
                            double csharp2cuda_temp_243 = (third)->scalar_value;
                            (*(csharp2cuda_temp_239) = __dadd_rn(csharp2cuda_temp_240, mathblocks_power(fabs(__dsub_rn(csharp2cuda_temp_241, csharp2cuda_temp_242)), csharp2cuda_temp_243)));
#line 359 "TransportModule.cs"
                            int* csharp2cuda_temp_237 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
                        }
                    }
#line 363 "TransportModule.cs"
#line 363 "TransportModule.cs"
                    double* csharp2cuda_temp_244 = &((output)->scalar_value);
#line 364 "TransportModule.cs"
                    int csharp2cuda_temp_245 = (first)->count;
#line 364 "TransportModule.cs"
                    double csharp2cuda_temp_246 = __ddiv_rn(sum, ((double)(csharp2cuda_temp_245)));
#line 365 "TransportModule.cs"
                    double csharp2cuda_temp_247 = (third)->scalar_value;
#line 365 "TransportModule.cs"
                    double csharp2cuda_temp_248 = __ddiv_rn(1.0, csharp2cuda_temp_247);
                    (*(csharp2cuda_temp_244) = mathblocks_power(csharp2cuda_temp_246, csharp2cuda_temp_248));
#line 366 "TransportModule.cs"
                    break;
                }
#line 368 "TransportModule.cs"
            case 8:
#line 369 "TransportModule.cs"
#line 369 "TransportModule.cs"
                int csharp2cuda_temp_249 = (first)->count;
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_250;
#line 369 "TransportModule.cs"
                if (!(((csharp2cuda_temp_249) <= (0))))
                {
#line 369 "TransportModule.cs"
                    int csharp2cuda_temp_251 = (first)->count;
#line 369 "TransportModule.cs"
                    int csharp2cuda_temp_252 = (second)->count;
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_250 = ((csharp2cuda_temp_251) != (csharp2cuda_temp_252));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_250 = true;
                }
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_253;
#line 369 "TransportModule.cs"
                if (!(csharp2cuda_temp_250))
                {
#line 370 "TransportModule.cs"
                    int csharp2cuda_temp_254 = (third)->count;
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_253 = ((csharp2cuda_temp_254) <= (0));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_253 = true;
                }
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_255;
#line 369 "TransportModule.cs"
                if (!(csharp2cuda_temp_253))
                {
#line 370 "TransportModule.cs"
                    int csharp2cuda_temp_256 = (third)->count;
#line 370 "TransportModule.cs"
                    int csharp2cuda_temp_257 = (fourth)->count;
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_255 = ((csharp2cuda_temp_256) != (csharp2cuda_temp_257));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_255 = true;
                }
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_258;
#line 369 "TransportModule.cs"
                if (!(csharp2cuda_temp_255))
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_258 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_258 = true;
                }
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_259;
#line 369 "TransportModule.cs"
                if (!(csharp2cuda_temp_258))
                {
#line 371 "TransportModule.cs"
                    int csharp2cuda_temp_260 = (second)->count;
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_259 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_260)));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_259 = true;
                }
#line 369 "TransportModule.cs"
                bool csharp2cuda_temp_261;
#line 369 "TransportModule.cs"
                if (!(csharp2cuda_temp_259))
                {
#line 372 "TransportModule.cs"
                    int csharp2cuda_temp_262 = (fourth)->count;
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_261 = (!(mathblocks_advanced_distribution(d, csharp2cuda_temp_262)));
                }
                else
                {
#line 369 "TransportModule.cs"
                    csharp2cuda_temp_261 = true;
                }
                if (csharp2cuda_temp_261)
#line 373 "TransportModule.cs"
                {
#line 374 "TransportModule.cs"
#line 374 "TransportModule.cs"
                    int* csharp2cuda_temp_263 = &((output)->valid);
                    (*(csharp2cuda_temp_263) = 0);
#line 375 "TransportModule.cs"
                    break;
                }
#line 377 "TransportModule.cs"
                {
#line 378 "TransportModule.cs"
                    int* left_order = ((int*)(scratch));
#line 379 "TransportModule.cs"
                    int csharp2cuda_temp_264 = (first)->count;
#line 379 "TransportModule.cs"
                    int* right_order = csharp2cuda_pointer_add(left_order, csharp2cuda_temp_264);
#line 380 "TransportModule.cs"
#line 380 "TransportModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
                    mathblocks_transport_sort_indices(a, csharp2cuda_temp_265, left_order);
#line 381 "TransportModule.cs"
#line 381 "TransportModule.cs"
                    int csharp2cuda_temp_266 = (third)->count;
                    mathblocks_transport_sort_indices(c, csharp2cuda_temp_266, right_order);
#line 382 "TransportModule.cs"
                    int left_index = 0;
#line 383 "TransportModule.cs"
                    int right_index = 0;
#line 384 "TransportModule.cs"
                    int csharp2cuda_temp_267 = (left_order)[0];
#line 384 "TransportModule.cs"
                    double left_remaining = (b)[csharp2cuda_temp_267];
#line 385 "TransportModule.cs"
                    int csharp2cuda_temp_268 = (right_order)[0];
#line 385 "TransportModule.cs"
                    double right_remaining = (d)[csharp2cuda_temp_268];
#line 386 "TransportModule.cs"
                    double total = 0.0;
#line 387 "TransportModule.cs"
                    while (true)
                    {
#line 387 "TransportModule.cs"
                        int csharp2cuda_temp_269 = (first)->count;
#line 387 "TransportModule.cs"
                        bool csharp2cuda_temp_270;
#line 387 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_269)))
                        {
#line 387 "TransportModule.cs"
                            int csharp2cuda_temp_271 = (third)->count;
#line 387 "TransportModule.cs"
                            csharp2cuda_temp_270 = ((right_index) < (csharp2cuda_temp_271));
                        }
                        else
                        {
#line 387 "TransportModule.cs"
                            csharp2cuda_temp_270 = false;
                        }
                        if (!(csharp2cuda_temp_270))
                            break;
#line 388 "TransportModule.cs"
                        {
#line 389 "TransportModule.cs"
                            double csharp2cuda_temp_272;
#line 389 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 389 "TransportModule.cs"
                                csharp2cuda_temp_272 = left_remaining;
                            }
                            else
                            {
#line 389 "TransportModule.cs"
                                csharp2cuda_temp_272 = right_remaining;
                            }
#line 389 "TransportModule.cs"
                            double amount = csharp2cuda_temp_272;
#line 392 "TransportModule.cs"
#line 392 "TransportModule.cs"
                            double* csharp2cuda_temp_273 = &(total);
#line 392 "TransportModule.cs"
                            double csharp2cuda_temp_274 = *(csharp2cuda_temp_273);
#line 393 "TransportModule.cs"
                            int csharp2cuda_temp_275 = (left_order)[left_index];
#line 393 "TransportModule.cs"
                            double csharp2cuda_temp_276 = (a)[csharp2cuda_temp_275];
#line 393 "TransportModule.cs"
                            int csharp2cuda_temp_277 = (right_order)[right_index];
#line 393 "TransportModule.cs"
                            double csharp2cuda_temp_278 = (c)[csharp2cuda_temp_277];
                            (*(csharp2cuda_temp_273) = __dadd_rn(csharp2cuda_temp_274, __dmul_rn(amount, fabs(__dsub_rn(csharp2cuda_temp_276, csharp2cuda_temp_278)))));
#line 394 "TransportModule.cs"
#line 394 "TransportModule.cs"
                            double* csharp2cuda_temp_279 = &(left_remaining);
#line 394 "TransportModule.cs"
                            double csharp2cuda_temp_280 = *(csharp2cuda_temp_279);
                            (*(csharp2cuda_temp_279) = __dsub_rn(csharp2cuda_temp_280, amount));
#line 395 "TransportModule.cs"
#line 395 "TransportModule.cs"
                            double* csharp2cuda_temp_281 = &(right_remaining);
#line 395 "TransportModule.cs"
                            double csharp2cuda_temp_282 = *(csharp2cuda_temp_281);
                            (*(csharp2cuda_temp_281) = __dsub_rn(csharp2cuda_temp_282, amount));
#line 396 "TransportModule.cs"
#line 396 "TransportModule.cs"
                            bool csharp2cuda_temp_283;
#line 396 "TransportModule.cs"
                            if (((left_remaining) == (0.0)))
                            {
#line 396 "TransportModule.cs"
                                int* csharp2cuda_temp_284 = &(left_index);
#line 396 "TransportModule.cs"
                                int csharp2cuda_temp_285 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_284));
#line 396 "TransportModule.cs"
                                int csharp2cuda_temp_286 = (first)->count;
#line 396 "TransportModule.cs"
                                csharp2cuda_temp_283 = ((csharp2cuda_temp_285) < (csharp2cuda_temp_286));
                            }
                            else
                            {
#line 396 "TransportModule.cs"
                                csharp2cuda_temp_283 = false;
                            }
                            if (csharp2cuda_temp_283)
                            {
#line 397 "TransportModule.cs"
#line 397 "TransportModule.cs"
                                double* csharp2cuda_temp_287 = &(left_remaining);
#line 397 "TransportModule.cs"
                                int csharp2cuda_temp_288 = (left_order)[left_index];
#line 397 "TransportModule.cs"
                                double csharp2cuda_temp_289 = (b)[csharp2cuda_temp_288];
                                (*(csharp2cuda_temp_287) = csharp2cuda_temp_289);
                            }
#line 398 "TransportModule.cs"
#line 398 "TransportModule.cs"
                            bool csharp2cuda_temp_290;
#line 398 "TransportModule.cs"
                            if (((right_remaining) == (0.0)))
                            {
#line 398 "TransportModule.cs"
                                int* csharp2cuda_temp_291 = &(right_index);
#line 398 "TransportModule.cs"
                                int csharp2cuda_temp_292 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_291));
#line 398 "TransportModule.cs"
                                int csharp2cuda_temp_293 = (third)->count;
#line 398 "TransportModule.cs"
                                csharp2cuda_temp_290 = ((csharp2cuda_temp_292) < (csharp2cuda_temp_293));
                            }
                            else
                            {
#line 398 "TransportModule.cs"
                                csharp2cuda_temp_290 = false;
                            }
                            if (csharp2cuda_temp_290)
                            {
#line 399 "TransportModule.cs"
#line 399 "TransportModule.cs"
                                double* csharp2cuda_temp_294 = &(right_remaining);
#line 399 "TransportModule.cs"
                                int csharp2cuda_temp_295 = (right_order)[right_index];
#line 399 "TransportModule.cs"
                                double csharp2cuda_temp_296 = (d)[csharp2cuda_temp_295];
                                (*(csharp2cuda_temp_294) = csharp2cuda_temp_296);
                            }
                        }
                    }
#line 401 "TransportModule.cs"
#line 401 "TransportModule.cs"
                    double* csharp2cuda_temp_297 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_297) = total);
#line 402 "TransportModule.cs"
                    break;
                }
#line 404 "TransportModule.cs"
            case 9:
            case 10:
#line 406 "TransportModule.cs"
#line 406 "TransportModule.cs"
                int csharp2cuda_temp_298 = (first)->rows;
#line 406 "TransportModule.cs"
                int csharp2cuda_temp_299 = (second)->columns;
#line 406 "TransportModule.cs"
                bool csharp2cuda_temp_300 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_298, csharp2cuda_temp_299);
                if ((!(csharp2cuda_temp_300)))
                {
#line 407 "TransportModule.cs"
                    break;
                }
#line 408 "TransportModule.cs"
#line 408 "TransportModule.cs"
                int csharp2cuda_temp_301 = (first)->columns;
#line 408 "TransportModule.cs"
                int csharp2cuda_temp_302 = (second)->rows;
                if (((csharp2cuda_temp_301) != (csharp2cuda_temp_302)))
#line 409 "TransportModule.cs"
                {
#line 410 "TransportModule.cs"
#line 410 "TransportModule.cs"
                    int* csharp2cuda_temp_303 = &((output)->valid);
                    (*(csharp2cuda_temp_303) = 0);
#line 411 "TransportModule.cs"
                    break;
                }
#line 413 "TransportModule.cs"
                {
#line 413 "TransportModule.cs"
                    int row = 0;
                    while (true)
                    {
#line 413 "TransportModule.cs"
                        int csharp2cuda_temp_305 = (first)->rows;
                        if (!(((row) < (csharp2cuda_temp_305))))
                            break;
#line 414 "TransportModule.cs"
                        {
#line 414 "TransportModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 414 "TransportModule.cs"
                                int csharp2cuda_temp_307 = (second)->columns;
                                if (!(((column) < (csharp2cuda_temp_307))))
                                    break;
#line 415 "TransportModule.cs"
                                {
#line 416 "TransportModule.cs"
                                    double csharp2cuda_temp_308;
#line 416 "TransportModule.cs"
                                    if (((opcode) == (9)))
                                    {
#line 416 "TransportModule.cs"
                                        csharp2cuda_temp_308 = (-(mathblocks_positive_infinity()));
                                    }
                                    else
                                    {
#line 416 "TransportModule.cs"
                                        csharp2cuda_temp_308 = mathblocks_positive_infinity();
                                    }
#line 416 "TransportModule.cs"
                                    double selected = csharp2cuda_temp_308;
#line 419 "TransportModule.cs"
                                    {
#line 419 "TransportModule.cs"
                                        int inner = 0;
                                        while (true)
                                        {
#line 419 "TransportModule.cs"
                                            int csharp2cuda_temp_310 = (first)->columns;
                                            if (!(((inner) < (csharp2cuda_temp_310))))
                                                break;
#line 420 "TransportModule.cs"
                                            {
#line 421 "TransportModule.cs"
                                                int csharp2cuda_temp_311 = (first)->columns;
#line 421 "TransportModule.cs"
                                                double csharp2cuda_temp_312 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_311), inner)];
#line 422 "TransportModule.cs"
                                                int csharp2cuda_temp_313 = (second)->columns;
#line 422 "TransportModule.cs"
                                                double csharp2cuda_temp_314 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_313), column)];
#line 421 "TransportModule.cs"
                                                double candidate = __dadd_rn(csharp2cuda_temp_312, csharp2cuda_temp_314);
#line 423 "TransportModule.cs"
#line 423 "TransportModule.cs"
                                                double* csharp2cuda_temp_315 = &(selected);
#line 423 "TransportModule.cs"
                                                double csharp2cuda_temp_316;
#line 423 "TransportModule.cs"
                                                if (((opcode) == (9)))
                                                {
#line 424 "TransportModule.cs"
                                                    double csharp2cuda_temp_317;
#line 424 "TransportModule.cs"
                                                    if (((selected) > (candidate)))
                                                    {
#line 424 "TransportModule.cs"
                                                        csharp2cuda_temp_317 = selected;
                                                    }
                                                    else
                                                    {
#line 424 "TransportModule.cs"
                                                        csharp2cuda_temp_317 = candidate;
                                                    }
#line 423 "TransportModule.cs"
                                                    csharp2cuda_temp_316 = csharp2cuda_temp_317;
                                                }
                                                else
                                                {
#line 425 "TransportModule.cs"
                                                    double csharp2cuda_temp_318;
#line 425 "TransportModule.cs"
                                                    if (((selected) < (candidate)))
                                                    {
#line 425 "TransportModule.cs"
                                                        csharp2cuda_temp_318 = selected;
                                                    }
                                                    else
                                                    {
#line 425 "TransportModule.cs"
                                                        csharp2cuda_temp_318 = candidate;
                                                    }
#line 423 "TransportModule.cs"
                                                    csharp2cuda_temp_316 = csharp2cuda_temp_318;
                                                }
                                                (*(csharp2cuda_temp_315) = csharp2cuda_temp_316);
                                            }
#line 419 "TransportModule.cs"
                                            int* csharp2cuda_temp_309 = &(inner);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                                        }
                                    }
#line 427 "TransportModule.cs"
#line 427 "TransportModule.cs"
                                    int csharp2cuda_temp_319 = (second)->columns;
#line 427 "TransportModule.cs"
                                    double* csharp2cuda_temp_320 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_319), column)]);
                                    (*(csharp2cuda_temp_320) = selected);
                                }
#line 414 "TransportModule.cs"
                                int* csharp2cuda_temp_306 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_306));
                            }
                        }
#line 413 "TransportModule.cs"
                        int* csharp2cuda_temp_304 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_304));
                    }
                }
#line 429 "TransportModule.cs"
                break;
        }
#line 432 "TransportModule.cs"
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_321 = (output)->valid;
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_322;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_321)
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_322 = ((opcode) != (3));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_322 = false;
        }
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_323;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_322)
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_323 = ((opcode) != (4));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_323 = false;
        }
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_324;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_323)
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_324 = ((opcode) != (6));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_324 = false;
        }
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_325;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_324)
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_325 = ((opcode) != (9));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_325 = false;
        }
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_326;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_325)
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_326 = ((opcode) != (10));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_326 = false;
        }
#line 432 "TransportModule.cs"
        bool csharp2cuda_temp_327;
#line 432 "TransportModule.cs"
        if (csharp2cuda_temp_326)
        {
#line 434 "TransportModule.cs"
            double csharp2cuda_temp_328 = (output)->scalar_value;
#line 432 "TransportModule.cs"
            csharp2cuda_temp_327 = (!(isfinite(csharp2cuda_temp_328)));
        }
        else
        {
#line 432 "TransportModule.cs"
            csharp2cuda_temp_327 = false;
        }
        if (csharp2cuda_temp_327)
#line 435 "TransportModule.cs"
        {
#line 436 "TransportModule.cs"
#line 436 "TransportModule.cs"
            int* csharp2cuda_temp_329 = &((output)->valid);
            (*(csharp2cuda_temp_329) = 0);
        }
#line 438 "TransportModule.cs"
#line 438 "TransportModule.cs"
        bool csharp2cuda_temp_330 = (output)->valid;
#line 438 "TransportModule.cs"
        bool csharp2cuda_temp_331;
#line 438 "TransportModule.cs"
        if (csharp2cuda_temp_330)
        {
#line 438 "TransportModule.cs"
            bool csharp2cuda_temp_332;
#line 438 "TransportModule.cs"
            if (!(((opcode) == (3))))
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_332 = ((opcode) == (4));
            }
            else
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_332 = true;
            }
#line 438 "TransportModule.cs"
            bool csharp2cuda_temp_333;
#line 438 "TransportModule.cs"
            if (!(csharp2cuda_temp_332))
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_333 = ((opcode) == (6));
            }
            else
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_333 = true;
            }
#line 438 "TransportModule.cs"
            bool csharp2cuda_temp_334;
#line 438 "TransportModule.cs"
            if (!(csharp2cuda_temp_333))
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_334 = ((opcode) == (9));
            }
            else
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_334 = true;
            }
#line 438 "TransportModule.cs"
            bool csharp2cuda_temp_335;
#line 438 "TransportModule.cs"
            if (!(csharp2cuda_temp_334))
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_335 = ((opcode) == (10));
            }
            else
            {
#line 438 "TransportModule.cs"
                csharp2cuda_temp_335 = true;
            }
#line 438 "TransportModule.cs"
            csharp2cuda_temp_331 = csharp2cuda_temp_335;
        }
        else
        {
#line 438 "TransportModule.cs"
            csharp2cuda_temp_331 = false;
        }
        if (csharp2cuda_temp_331)
        {
#line 439 "TransportModule.cs"
            {
#line 439 "TransportModule.cs"
                int index = 0;
                while (true)
                {
#line 439 "TransportModule.cs"
                    int csharp2cuda_temp_337 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_337))))
                        break;
#line 440 "TransportModule.cs"
#line 440 "TransportModule.cs"
                    double csharp2cuda_temp_338 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_338))))
                    {
#line 440 "TransportModule.cs"
#line 440 "TransportModule.cs"
                        int* csharp2cuda_temp_339 = &((output)->valid);
                        (*(csharp2cuda_temp_339) = 0);
                    }
#line 439 "TransportModule.cs"
                    int* csharp2cuda_temp_336 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
                }
            }
        }
    }
}

#line 89 "TransportModule.cs"
__device__ double mathblocks_transport_mean_pairwise(
    const double* left,
    int left_count,
    const double* right,
    int right_count)
#line 95 "TransportModule.cs"
{
#line 96 "TransportModule.cs"
    double sum = 0.0;
#line 97 "TransportModule.cs"
    {
#line 97 "TransportModule.cs"
        int left_index = 0;
        while (true)
        {
            if (!(((left_index) < (left_count))))
                break;
#line 98 "TransportModule.cs"
            {
#line 98 "TransportModule.cs"
                int right_index = 0;
                while (true)
                {
                    if (!(((right_index) < (right_count))))
                        break;
#line 99 "TransportModule.cs"
#line 99 "TransportModule.cs"
                    double* csharp2cuda_temp_2 = &(sum);
#line 99 "TransportModule.cs"
                    double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 99 "TransportModule.cs"
                    double csharp2cuda_temp_4 = (left)[left_index];
#line 99 "TransportModule.cs"
                    double csharp2cuda_temp_5 = (right)[right_index];
                    (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, fabs(__dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5))));
#line 98 "TransportModule.cs"
                    int* csharp2cuda_temp_1 = &(right_index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 97 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(left_index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 100 "TransportModule.cs"
    return __ddiv_rn(sum, ((double)(csharp2cuda_i32_mul(left_count, right_count))));
}

#line 71 "TransportModule.cs"
__device__ void mathblocks_transport_sort_indices(
    const double* locations,
    int count,
    int* result)
#line 76 "TransportModule.cs"
{
#line 77 "TransportModule.cs"
    {
#line 77 "TransportModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 78 "TransportModule.cs"
            {
#line 79 "TransportModule.cs"
                int position = index;
#line 80 "TransportModule.cs"
                while (true)
                {
#line 80 "TransportModule.cs"
                    bool csharp2cuda_temp_1;
#line 80 "TransportModule.cs"
                    if (((position) > (0)))
                    {
#line 80 "TransportModule.cs"
                        int csharp2cuda_temp_2 = (result)[csharp2cuda_i32_sub(position, 1)];
#line 80 "TransportModule.cs"
                        double csharp2cuda_temp_3 = (locations)[csharp2cuda_temp_2];
#line 80 "TransportModule.cs"
                        double csharp2cuda_temp_4 = (locations)[index];
#line 80 "TransportModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_3) > (csharp2cuda_temp_4));
                    }
                    else
                    {
#line 80 "TransportModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 81 "TransportModule.cs"
                    {
#line 82 "TransportModule.cs"
#line 82 "TransportModule.cs"
                        int* csharp2cuda_temp_5 = &((result)[position]);
#line 82 "TransportModule.cs"
                        int csharp2cuda_temp_6 = (result)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 83 "TransportModule.cs"
#line 83 "TransportModule.cs"
                        int* csharp2cuda_temp_7 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_7));
                    }
                }
#line 85 "TransportModule.cs"
#line 85 "TransportModule.cs"
                int* csharp2cuda_temp_8 = &((result)[position]);
                (*(csharp2cuda_temp_8) = index);
            }
#line 77 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 52 "TransportModule.cs"
__device__ void mathblocks_transport_sort_values(
    const double* values,
    int count,
    double* result)
#line 57 "TransportModule.cs"
{
#line 58 "TransportModule.cs"
    {
#line 58 "TransportModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 59 "TransportModule.cs"
            {
#line 60 "TransportModule.cs"
                double value = (values)[index];
#line 61 "TransportModule.cs"
                int position = index;
#line 62 "TransportModule.cs"
                while (true)
                {
#line 62 "TransportModule.cs"
                    bool csharp2cuda_temp_1;
#line 62 "TransportModule.cs"
                    if (((position) > (0)))
                    {
#line 62 "TransportModule.cs"
                        double csharp2cuda_temp_2 = (result)[csharp2cuda_i32_sub(position, 1)];
#line 62 "TransportModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 62 "TransportModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 63 "TransportModule.cs"
                    {
#line 64 "TransportModule.cs"
#line 64 "TransportModule.cs"
                        double* csharp2cuda_temp_3 = &((result)[position]);
#line 64 "TransportModule.cs"
                        double csharp2cuda_temp_4 = (result)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 65 "TransportModule.cs"
#line 65 "TransportModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 67 "TransportModule.cs"
#line 67 "TransportModule.cs"
                double* csharp2cuda_temp_6 = &((result)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 58 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}