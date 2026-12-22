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

#line 78 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 64 "TransportModule.cs"
__device__ double mathblocks_transport_mean_pairwise(
    const double* left,
    int left_count,
    const double* right,
    int right_count);

#line 78 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 84 "TransportModule.cs"
{
#line 85 "TransportModule.cs"
    int thread = threadIdx.x;
#line 86 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 86 "TransportModule.cs"
    if (((input_count) > (0)))
    {
#line 86 "TransportModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 86 "TransportModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 86 "TransportModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 87 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 87 "TransportModule.cs"
    if (((input_count) > (1)))
    {
#line 87 "TransportModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 87 "TransportModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 87 "TransportModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 88 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 88 "TransportModule.cs"
    if (((input_count) > (2)))
    {
#line 88 "TransportModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 88 "TransportModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 88 "TransportModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 89 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 89 "TransportModule.cs"
    if (((input_count) > (3)))
    {
#line 89 "TransportModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
    }
    else
    {
#line 89 "TransportModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 89 "TransportModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
#line 90 "TransportModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 90 "TransportModule.cs"
    if (((input_count) > (4)))
    {
#line 90 "TransportModule.cs"
        csharp2cuda_temp_4 = (inputs)[4];
    }
    else
    {
#line 90 "TransportModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 90 "TransportModule.cs"
    const MathBlockSlot* fifth = csharp2cuda_temp_4;
#line 91 "TransportModule.cs"
    if (((thread) == (0)))
#line 92 "TransportModule.cs"
    {
#line 93 "TransportModule.cs"
#line 93 "TransportModule.cs"
        double* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0);
#line 94 "TransportModule.cs"
#line 94 "TransportModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 95 "TransportModule.cs"
#line 95 "TransportModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 96 "TransportModule.cs"
#line 96 "TransportModule.cs"
        int* csharp2cuda_temp_8 = &((output)->columns);
        (*(csharp2cuda_temp_8) = 0);
#line 97 "TransportModule.cs"
#line 97 "TransportModule.cs"
        int* csharp2cuda_temp_9 = &((output)->count);
        (*(csharp2cuda_temp_9) = 0);
#line 98 "TransportModule.cs"
#line 98 "TransportModule.cs"
        int* csharp2cuda_temp_10 = &((output)->valid);
        (*(csharp2cuda_temp_10) = 1);
#line 99 "TransportModule.cs"
        {
#line 99 "TransportModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (input_count))))
                    break;
#line 100 "TransportModule.cs"
#line 100 "TransportModule.cs"
                MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 100 "TransportModule.cs"
                bool csharp2cuda_temp_13;
#line 100 "TransportModule.cs"
                if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
                {
#line 100 "TransportModule.cs"
                    MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 100 "TransportModule.cs"
                    bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 100 "TransportModule.cs"
                    csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
                }
                else
                {
#line 100 "TransportModule.cs"
                    csharp2cuda_temp_13 = true;
                }
                if (csharp2cuda_temp_13)
                {
#line 100 "TransportModule.cs"
#line 100 "TransportModule.cs"
                    int* csharp2cuda_temp_16 = &((output)->valid);
                    (*(csharp2cuda_temp_16) = 0);
                }
#line 99 "TransportModule.cs"
                int* csharp2cuda_temp_11 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
            }
        }
    }
#line 102 "TransportModule.cs"
    __syncthreads();
#line 103 "TransportModule.cs"
#line 103 "TransportModule.cs"
    bool csharp2cuda_temp_17 = (output)->valid;
    if ((!(csharp2cuda_temp_17)))
    {
#line 104 "TransportModule.cs"
        return;
    }
#line 106 "TransportModule.cs"
    double* csharp2cuda_temp_18;
#line 106 "TransportModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 106 "TransportModule.cs"
        csharp2cuda_temp_18 = ((double*)(nullptr));
    }
    else
    {
#line 106 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_19 = (first)->data_pointer;
#line 106 "TransportModule.cs"
        csharp2cuda_temp_18 = ((double*)(csharp2cuda_temp_19));
    }
#line 106 "TransportModule.cs"
    const double* a = csharp2cuda_temp_18;
#line 107 "TransportModule.cs"
    double* csharp2cuda_temp_20;
#line 107 "TransportModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 107 "TransportModule.cs"
        csharp2cuda_temp_20 = ((double*)(nullptr));
    }
    else
    {
#line 107 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_21 = (second)->data_pointer;
#line 107 "TransportModule.cs"
        csharp2cuda_temp_20 = ((double*)(csharp2cuda_temp_21));
    }
#line 107 "TransportModule.cs"
    const double* b = csharp2cuda_temp_20;
#line 108 "TransportModule.cs"
    double* csharp2cuda_temp_22;
#line 108 "TransportModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 108 "TransportModule.cs"
        csharp2cuda_temp_22 = ((double*)(nullptr));
    }
    else
    {
#line 108 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_23 = (third)->data_pointer;
#line 108 "TransportModule.cs"
        csharp2cuda_temp_22 = ((double*)(csharp2cuda_temp_23));
    }
#line 108 "TransportModule.cs"
    const double* c = csharp2cuda_temp_22;
#line 109 "TransportModule.cs"
    double* csharp2cuda_temp_24;
#line 109 "TransportModule.cs"
    if (((((void*)(fourth))) == (((void*)(nullptr)))))
    {
#line 109 "TransportModule.cs"
        csharp2cuda_temp_24 = ((double*)(nullptr));
    }
    else
    {
#line 109 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_25 = (fourth)->data_pointer;
#line 109 "TransportModule.cs"
        csharp2cuda_temp_24 = ((double*)(csharp2cuda_temp_25));
    }
#line 109 "TransportModule.cs"
    const double* d = csharp2cuda_temp_24;
#line 110 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->data_pointer;
#line 110 "TransportModule.cs"
    double* result = ((double*)(csharp2cuda_temp_26));
#line 111 "TransportModule.cs"
    unsigned long long csharp2cuda_temp_27 = (output)->scratch_pointer;
#line 111 "TransportModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_27));
#line 113 "TransportModule.cs"
    if (((thread) == (0)))
#line 114 "TransportModule.cs"
    {
#line 115 "TransportModule.cs"
        switch (opcode)
        {
#line 117 "TransportModule.cs"
            case 0:
#line 118 "TransportModule.cs"
#line 118 "TransportModule.cs"
                int csharp2cuda_temp_28 = (first)->rows;
#line 118 "TransportModule.cs"
                int csharp2cuda_temp_29 = (first)->columns;
#line 118 "TransportModule.cs"
                bool csharp2cuda_temp_30;
#line 118 "TransportModule.cs"
                if (!(((csharp2cuda_temp_28) != (csharp2cuda_temp_29))))
                {
#line 118 "TransportModule.cs"
                    int csharp2cuda_temp_31 = (second)->count;
#line 118 "TransportModule.cs"
                    int csharp2cuda_temp_32 = (first)->rows;
#line 118 "TransportModule.cs"
                    csharp2cuda_temp_30 = ((csharp2cuda_temp_31) != (csharp2cuda_temp_32));
                }
                else
                {
#line 118 "TransportModule.cs"
                    csharp2cuda_temp_30 = true;
                }
                if (csharp2cuda_temp_30)
#line 119 "TransportModule.cs"
                {
#line 120 "TransportModule.cs"
#line 120 "TransportModule.cs"
                    int* csharp2cuda_temp_33 = &((output)->valid);
                    (*(csharp2cuda_temp_33) = 0);
#line 121 "TransportModule.cs"
                    break;
                }
#line 123 "TransportModule.cs"
                {
#line 124 "TransportModule.cs"
                    double total = 0.0;
#line 125 "TransportModule.cs"
                    {
#line 125 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 125 "TransportModule.cs"
                            int csharp2cuda_temp_35 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_35))))
                                break;
#line 126 "TransportModule.cs"
                            {
#line 127 "TransportModule.cs"
                                int column = 0;
#line 128 "TransportModule.cs"
#line 128 "TransportModule.cs"
                                double csharp2cuda_temp_36 = (b)[row];
#line 128 "TransportModule.cs"
                                int* csharp2cuda_temp_37 = &(column);
#line 128 "TransportModule.cs"
                                bool csharp2cuda_temp_38 = mathblocks_nonnegative_integer(csharp2cuda_temp_36, csharp2cuda_temp_37);
#line 128 "TransportModule.cs"
                                bool csharp2cuda_temp_39;
#line 128 "TransportModule.cs"
                                if (!((!(csharp2cuda_temp_38))))
                                {
#line 128 "TransportModule.cs"
                                    int csharp2cuda_temp_40 = (first)->columns;
#line 128 "TransportModule.cs"
                                    csharp2cuda_temp_39 = ((column) >= (csharp2cuda_temp_40));
                                }
                                else
                                {
#line 128 "TransportModule.cs"
                                    csharp2cuda_temp_39 = true;
                                }
                                if (csharp2cuda_temp_39)
#line 129 "TransportModule.cs"
                                {
#line 130 "TransportModule.cs"
#line 130 "TransportModule.cs"
                                    int* csharp2cuda_temp_41 = &((output)->valid);
                                    (*(csharp2cuda_temp_41) = 0);
#line 131 "TransportModule.cs"
                                    break;
                                }
#line 133 "TransportModule.cs"
#line 133 "TransportModule.cs"
                                double* csharp2cuda_temp_42 = &(total);
#line 133 "TransportModule.cs"
                                double csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 133 "TransportModule.cs"
                                int csharp2cuda_temp_44 = (first)->columns;
#line 133 "TransportModule.cs"
                                double csharp2cuda_temp_45 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_44), column)];
                                (*(csharp2cuda_temp_42) = __dadd_rn(csharp2cuda_temp_43, csharp2cuda_temp_45));
                            }
#line 125 "TransportModule.cs"
                            int* csharp2cuda_temp_34 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
                        }
                    }
#line 135 "TransportModule.cs"
#line 135 "TransportModule.cs"
                    double* csharp2cuda_temp_46 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_46) = total);
#line 136 "TransportModule.cs"
                    break;
                }
#line 138 "TransportModule.cs"
            case 1:
#line 139 "TransportModule.cs"
#line 139 "TransportModule.cs"
                int csharp2cuda_temp_47 = (first)->rows;
#line 139 "TransportModule.cs"
                int csharp2cuda_temp_48 = (second)->rows;
#line 139 "TransportModule.cs"
                bool csharp2cuda_temp_49;
#line 139 "TransportModule.cs"
                if (!(((csharp2cuda_temp_47) != (csharp2cuda_temp_48))))
                {
#line 139 "TransportModule.cs"
                    int csharp2cuda_temp_50 = (first)->columns;
#line 139 "TransportModule.cs"
                    int csharp2cuda_temp_51 = (second)->columns;
#line 139 "TransportModule.cs"
                    csharp2cuda_temp_49 = ((csharp2cuda_temp_50) != (csharp2cuda_temp_51));
                }
                else
                {
#line 139 "TransportModule.cs"
                    csharp2cuda_temp_49 = true;
                }
                if (csharp2cuda_temp_49)
#line 140 "TransportModule.cs"
                {
#line 141 "TransportModule.cs"
#line 141 "TransportModule.cs"
                    int* csharp2cuda_temp_52 = &((output)->valid);
                    (*(csharp2cuda_temp_52) = 0);
#line 142 "TransportModule.cs"
                    break;
                }
#line 144 "TransportModule.cs"
                {
#line 145 "TransportModule.cs"
                    double total = 0.0;
#line 146 "TransportModule.cs"
                    {
#line 146 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 146 "TransportModule.cs"
                            int csharp2cuda_temp_54 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_54))))
                                break;
#line 147 "TransportModule.cs"
                            {
#line 147 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 147 "TransportModule.cs"
                                    int csharp2cuda_temp_56 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_56))))
                                        break;
#line 148 "TransportModule.cs"
#line 148 "TransportModule.cs"
                                    double* csharp2cuda_temp_57 = &(total);
#line 148 "TransportModule.cs"
                                    double csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
#line 148 "TransportModule.cs"
                                    int csharp2cuda_temp_59 = (first)->columns;
#line 148 "TransportModule.cs"
                                    double csharp2cuda_temp_60 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_59), column)];
#line 149 "TransportModule.cs"
                                    int csharp2cuda_temp_61 = (first)->columns;
#line 149 "TransportModule.cs"
                                    double csharp2cuda_temp_62 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_61), column)];
                                    (*(csharp2cuda_temp_57) = __dadd_rn(csharp2cuda_temp_58, __dmul_rn(csharp2cuda_temp_60, csharp2cuda_temp_62)));
#line 147 "TransportModule.cs"
                                    int* csharp2cuda_temp_55 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_55));
                                }
                            }
#line 146 "TransportModule.cs"
                            int* csharp2cuda_temp_53 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
                        }
                    }
#line 150 "TransportModule.cs"
#line 150 "TransportModule.cs"
                    double* csharp2cuda_temp_63 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_63) = total);
#line 151 "TransportModule.cs"
                    break;
                }
#line 153 "TransportModule.cs"
            case 2:
#line 154 "TransportModule.cs"
#line 154 "TransportModule.cs"
                int csharp2cuda_temp_64 = (first)->count;
#line 154 "TransportModule.cs"
                bool csharp2cuda_temp_65;
#line 154 "TransportModule.cs"
                if (!(((csharp2cuda_temp_64) <= (0))))
                {
#line 154 "TransportModule.cs"
                    int csharp2cuda_temp_66 = (second)->count;
#line 154 "TransportModule.cs"
                    csharp2cuda_temp_65 = ((csharp2cuda_temp_66) <= (0));
                }
                else
                {
#line 154 "TransportModule.cs"
                    csharp2cuda_temp_65 = true;
                }
                if (csharp2cuda_temp_65)
#line 155 "TransportModule.cs"
                {
#line 156 "TransportModule.cs"
#line 156 "TransportModule.cs"
                    int* csharp2cuda_temp_67 = &((output)->valid);
                    (*(csharp2cuda_temp_67) = 0);
#line 157 "TransportModule.cs"
                    break;
                }
#line 159 "TransportModule.cs"
                {
#line 161 "TransportModule.cs"
                    int csharp2cuda_temp_68 = (first)->count;
#line 161 "TransportModule.cs"
                    int csharp2cuda_temp_69 = (second)->count;
#line 160 "TransportModule.cs"
                    double cross = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_68, b, csharp2cuda_temp_69);
#line 163 "TransportModule.cs"
                    int csharp2cuda_temp_70 = (first)->count;
#line 163 "TransportModule.cs"
                    int csharp2cuda_temp_71 = (first)->count;
#line 162 "TransportModule.cs"
                    double left_within = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_70, a, csharp2cuda_temp_71);
#line 165 "TransportModule.cs"
                    int csharp2cuda_temp_72 = (second)->count;
#line 165 "TransportModule.cs"
                    int csharp2cuda_temp_73 = (second)->count;
#line 164 "TransportModule.cs"
                    double right_within = mathblocks_transport_mean_pairwise(b, csharp2cuda_temp_72, b, csharp2cuda_temp_73);
#line 166 "TransportModule.cs"
                    double squared = __dsub_rn(__dsub_rn(__dmul_rn(2.0, cross), left_within), right_within);
#line 168 "TransportModule.cs"
#line 168 "TransportModule.cs"
                    double* csharp2cuda_temp_74 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_74) = mathblocks_square_root(mathblocks_maximum(squared, 0.0)));
#line 169 "TransportModule.cs"
                    break;
                }
#line 171 "TransportModule.cs"
            case 3:
#line 172 "TransportModule.cs"
#line 172 "TransportModule.cs"
                int csharp2cuda_temp_75 = (first)->rows;
#line 172 "TransportModule.cs"
                int csharp2cuda_temp_76 = (first)->columns;
#line 172 "TransportModule.cs"
                bool csharp2cuda_temp_77;
#line 172 "TransportModule.cs"
                if (!(((csharp2cuda_temp_75) != (csharp2cuda_temp_76))))
                {
#line 172 "TransportModule.cs"
                    int csharp2cuda_temp_78 = (first)->rows;
#line 172 "TransportModule.cs"
                    csharp2cuda_temp_77 = ((csharp2cuda_temp_78) > (20));
                }
                else
                {
#line 172 "TransportModule.cs"
                    csharp2cuda_temp_77 = true;
                }
#line 172 "TransportModule.cs"
                bool csharp2cuda_temp_79;
#line 172 "TransportModule.cs"
                if (!(csharp2cuda_temp_77))
                {
#line 172 "TransportModule.cs"
                    csharp2cuda_temp_79 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 172 "TransportModule.cs"
                    csharp2cuda_temp_79 = true;
                }
                if (csharp2cuda_temp_79)
#line 173 "TransportModule.cs"
                {
#line 174 "TransportModule.cs"
#line 174 "TransportModule.cs"
                    int* csharp2cuda_temp_80 = &((output)->valid);
                    (*(csharp2cuda_temp_80) = 0);
#line 175 "TransportModule.cs"
                    break;
                }
#line 177 "TransportModule.cs"
                {
#line 178 "TransportModule.cs"
                    int size = (first)->rows;
#line 179 "TransportModule.cs"
                    int state_count = csharp2cuda_i32_shl(1, size);
#line 180 "TransportModule.cs"
#line 180 "TransportModule.cs"
                    bool csharp2cuda_temp_81 = mathblocks_sequence_set_vector_shape(output, size);
                    if ((!(csharp2cuda_temp_81)))
                    {
#line 181 "TransportModule.cs"
                        break;
                    }
#line 182 "TransportModule.cs"
                    double* values = scratch;
#line 183 "TransportModule.cs"
                    int* previous_mask = ((int*)(csharp2cuda_pointer_add(values, state_count)));
#line 184 "TransportModule.cs"
                    int* chosen_column = csharp2cuda_pointer_add(previous_mask, state_count);
#line 185 "TransportModule.cs"
                    {
#line 185 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (state_count))))
                                break;
#line 186 "TransportModule.cs"
                            {
#line 187 "TransportModule.cs"
#line 187 "TransportModule.cs"
                                double* csharp2cuda_temp_83 = &((values)[index]);
                                (*(csharp2cuda_temp_83) = mathblocks_positive_infinity());
#line 188 "TransportModule.cs"
#line 188 "TransportModule.cs"
                                int* csharp2cuda_temp_84 = &((previous_mask)[index]);
                                (*(csharp2cuda_temp_84) = 0);
#line 189 "TransportModule.cs"
#line 189 "TransportModule.cs"
                                int* csharp2cuda_temp_85 = &((chosen_column)[index]);
                                (*(csharp2cuda_temp_85) = 0);
                            }
#line 185 "TransportModule.cs"
                            int* csharp2cuda_temp_82 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_82));
                        }
                    }
#line 191 "TransportModule.cs"
#line 191 "TransportModule.cs"
                    double* csharp2cuda_temp_86 = &((values)[0]);
                    (*(csharp2cuda_temp_86) = 0.0);
#line 192 "TransportModule.cs"
                    {
#line 192 "TransportModule.cs"
                        int mask = 0;
                        while (true)
                        {
                            if (!(((mask) < (state_count))))
                                break;
#line 193 "TransportModule.cs"
                            {
#line 194 "TransportModule.cs"
                                int row = mathblocks_advanced_popcount(mask);
#line 195 "TransportModule.cs"
#line 195 "TransportModule.cs"
                                bool csharp2cuda_temp_88;
#line 195 "TransportModule.cs"
                                if (!(((row) >= (size))))
                                {
#line 195 "TransportModule.cs"
                                    double csharp2cuda_temp_89 = (values)[mask];
#line 195 "TransportModule.cs"
                                    csharp2cuda_temp_88 = (!(isfinite(csharp2cuda_temp_89)));
                                }
                                else
                                {
#line 195 "TransportModule.cs"
                                    csharp2cuda_temp_88 = true;
                                }
                                if (csharp2cuda_temp_88)
                                {
#line 196 "TransportModule.cs"
                                    goto csharp2cuda_for_continue_6;
                                }
#line 197 "TransportModule.cs"
                                {
#line 197 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
                                        if (!(((column) < (size))))
                                            break;
#line 198 "TransportModule.cs"
                                        {
#line 199 "TransportModule.cs"
                                            if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, column))) != (0)))
                                            {
#line 200 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 201 "TransportModule.cs"
                                            int next = csharp2cuda_i32_or(mask, csharp2cuda_i32_shl(1, column));
#line 202 "TransportModule.cs"
                                            double csharp2cuda_temp_91 = (values)[mask];
#line 202 "TransportModule.cs"
                                            double csharp2cuda_temp_92 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 202 "TransportModule.cs"
                                            double candidate = __dadd_rn(csharp2cuda_temp_91, csharp2cuda_temp_92);
#line 203 "TransportModule.cs"
#line 203 "TransportModule.cs"
                                            double csharp2cuda_temp_93 = (values)[next];
                                            if (((candidate) >= (csharp2cuda_temp_93)))
                                            {
#line 204 "TransportModule.cs"
                                                goto csharp2cuda_for_continue_5;
                                            }
#line 205 "TransportModule.cs"
#line 205 "TransportModule.cs"
                                            double* csharp2cuda_temp_94 = &((values)[next]);
                                            (*(csharp2cuda_temp_94) = candidate);
#line 206 "TransportModule.cs"
#line 206 "TransportModule.cs"
                                            int* csharp2cuda_temp_95 = &((previous_mask)[next]);
                                            (*(csharp2cuda_temp_95) = mask);
#line 207 "TransportModule.cs"
#line 207 "TransportModule.cs"
                                            int* csharp2cuda_temp_96 = &((chosen_column)[next]);
                                            (*(csharp2cuda_temp_96) = column);
                                        }
                                        csharp2cuda_for_continue_5:
#line 197 "TransportModule.cs"
                                        int* csharp2cuda_temp_90 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_90));
                                    }
                                }
                            }
                            csharp2cuda_for_continue_6:
#line 192 "TransportModule.cs"
                            int* csharp2cuda_temp_87 = &(mask);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_87));
                        }
                    }
#line 210 "TransportModule.cs"
                    int current = csharp2cuda_i32_sub(state_count, 1);
#line 211 "TransportModule.cs"
                    {
#line 211 "TransportModule.cs"
                        int row = csharp2cuda_i32_sub(size, 1);
                        while (true)
                        {
                            if (!(((row) >= (0))))
                                break;
#line 212 "TransportModule.cs"
                            {
#line 213 "TransportModule.cs"
#line 213 "TransportModule.cs"
                                double* csharp2cuda_temp_98 = &((result)[row]);
#line 213 "TransportModule.cs"
                                int csharp2cuda_temp_99 = (chosen_column)[current];
                                (*(csharp2cuda_temp_98) = ((double)(csharp2cuda_temp_99)));
#line 214 "TransportModule.cs"
#line 214 "TransportModule.cs"
                                int* csharp2cuda_temp_100 = &(current);
#line 214 "TransportModule.cs"
                                int csharp2cuda_temp_101 = (previous_mask)[current];
                                (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
                            }
#line 211 "TransportModule.cs"
                            int* csharp2cuda_temp_97 = &(row);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_97));
                        }
                    }
#line 216 "TransportModule.cs"
                    break;
                }
#line 218 "TransportModule.cs"
            case 4:
#line 219 "TransportModule.cs"
#line 219 "TransportModule.cs"
                int csharp2cuda_temp_102 = (first)->count;
#line 219 "TransportModule.cs"
                int csharp2cuda_temp_103 = (second)->count;
#line 219 "TransportModule.cs"
                bool csharp2cuda_temp_104 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_102, csharp2cuda_temp_103);
                if ((!(csharp2cuda_temp_104)))
                {
#line 220 "TransportModule.cs"
                    break;
                }
#line 221 "TransportModule.cs"
#line 221 "TransportModule.cs"
                int csharp2cuda_temp_105 = (first)->count;
#line 221 "TransportModule.cs"
                bool csharp2cuda_temp_106;
#line 221 "TransportModule.cs"
                if (!((!(mathblocks_advanced_distribution(a, csharp2cuda_temp_105)))))
                {
#line 222 "TransportModule.cs"
                    int csharp2cuda_temp_107 = (second)->count;
#line 221 "TransportModule.cs"
                    csharp2cuda_temp_106 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_107)));
                }
                else
                {
#line 221 "TransportModule.cs"
                    csharp2cuda_temp_106 = true;
                }
                if (csharp2cuda_temp_106)
#line 223 "TransportModule.cs"
                {
#line 224 "TransportModule.cs"
#line 224 "TransportModule.cs"
                    int* csharp2cuda_temp_108 = &((output)->valid);
                    (*(csharp2cuda_temp_108) = 0);
#line 225 "TransportModule.cs"
                    break;
                }
#line 227 "TransportModule.cs"
                {
#line 227 "TransportModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 227 "TransportModule.cs"
                        int csharp2cuda_temp_110 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_110))))
                            break;
#line 228 "TransportModule.cs"
#line 228 "TransportModule.cs"
                        double* csharp2cuda_temp_111 = &((result)[index]);
                        (*(csharp2cuda_temp_111) = 0.0);
#line 227 "TransportModule.cs"
                        int* csharp2cuda_temp_109 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
#line 229 "TransportModule.cs"
                {
#line 230 "TransportModule.cs"
                    int left_index = 0;
#line 231 "TransportModule.cs"
                    int right_index = 0;
#line 232 "TransportModule.cs"
                    double left_remaining = (a)[0];
#line 233 "TransportModule.cs"
                    double right_remaining = (b)[0];
#line 234 "TransportModule.cs"
                    while (true)
                    {
#line 234 "TransportModule.cs"
                        int csharp2cuda_temp_112 = (first)->count;
#line 234 "TransportModule.cs"
                        bool csharp2cuda_temp_113;
#line 234 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_112)))
                        {
#line 234 "TransportModule.cs"
                            int csharp2cuda_temp_114 = (second)->count;
#line 234 "TransportModule.cs"
                            csharp2cuda_temp_113 = ((right_index) < (csharp2cuda_temp_114));
                        }
                        else
                        {
#line 234 "TransportModule.cs"
                            csharp2cuda_temp_113 = false;
                        }
                        if (!(csharp2cuda_temp_113))
                            break;
#line 235 "TransportModule.cs"
                        {
#line 236 "TransportModule.cs"
                            double csharp2cuda_temp_115;
#line 236 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 236 "TransportModule.cs"
                                csharp2cuda_temp_115 = left_remaining;
                            }
                            else
                            {
#line 236 "TransportModule.cs"
                                csharp2cuda_temp_115 = right_remaining;
                            }
#line 236 "TransportModule.cs"
                            double amount = csharp2cuda_temp_115;
#line 239 "TransportModule.cs"
#line 239 "TransportModule.cs"
                            int csharp2cuda_temp_116 = (second)->count;
#line 239 "TransportModule.cs"
                            double* csharp2cuda_temp_117 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_index, csharp2cuda_temp_116), right_index)]);
#line 239 "TransportModule.cs"
                            double csharp2cuda_temp_118 = *(csharp2cuda_temp_117);
                            (*(csharp2cuda_temp_117) = __dadd_rn(csharp2cuda_temp_118, amount));
#line 240 "TransportModule.cs"
#line 240 "TransportModule.cs"
                            double* csharp2cuda_temp_119 = &(left_remaining);
#line 240 "TransportModule.cs"
                            double csharp2cuda_temp_120 = *(csharp2cuda_temp_119);
                            (*(csharp2cuda_temp_119) = __dsub_rn(csharp2cuda_temp_120, amount));
#line 241 "TransportModule.cs"
#line 241 "TransportModule.cs"
                            double* csharp2cuda_temp_121 = &(right_remaining);
#line 241 "TransportModule.cs"
                            double csharp2cuda_temp_122 = *(csharp2cuda_temp_121);
                            (*(csharp2cuda_temp_121) = __dsub_rn(csharp2cuda_temp_122, amount));
#line 242 "TransportModule.cs"
#line 242 "TransportModule.cs"
                            bool csharp2cuda_temp_123;
#line 242 "TransportModule.cs"
                            if (((left_remaining) == (0.0)))
                            {
#line 242 "TransportModule.cs"
                                int* csharp2cuda_temp_124 = &(left_index);
#line 242 "TransportModule.cs"
                                int csharp2cuda_temp_125 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_124));
#line 242 "TransportModule.cs"
                                int csharp2cuda_temp_126 = (first)->count;
#line 242 "TransportModule.cs"
                                csharp2cuda_temp_123 = ((csharp2cuda_temp_125) < (csharp2cuda_temp_126));
                            }
                            else
                            {
#line 242 "TransportModule.cs"
                                csharp2cuda_temp_123 = false;
                            }
                            if (csharp2cuda_temp_123)
                            {
#line 243 "TransportModule.cs"
#line 243 "TransportModule.cs"
                                double* csharp2cuda_temp_127 = &(left_remaining);
#line 243 "TransportModule.cs"
                                double csharp2cuda_temp_128 = (a)[left_index];
                                (*(csharp2cuda_temp_127) = csharp2cuda_temp_128);
                            }
#line 244 "TransportModule.cs"
#line 244 "TransportModule.cs"
                            bool csharp2cuda_temp_129;
#line 244 "TransportModule.cs"
                            if (((right_remaining) == (0.0)))
                            {
#line 244 "TransportModule.cs"
                                int* csharp2cuda_temp_130 = &(right_index);
#line 244 "TransportModule.cs"
                                int csharp2cuda_temp_131 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_130));
#line 244 "TransportModule.cs"
                                int csharp2cuda_temp_132 = (second)->count;
#line 244 "TransportModule.cs"
                                csharp2cuda_temp_129 = ((csharp2cuda_temp_131) < (csharp2cuda_temp_132));
                            }
                            else
                            {
#line 244 "TransportModule.cs"
                                csharp2cuda_temp_129 = false;
                            }
                            if (csharp2cuda_temp_129)
                            {
#line 245 "TransportModule.cs"
#line 245 "TransportModule.cs"
                                double* csharp2cuda_temp_133 = &(right_remaining);
#line 245 "TransportModule.cs"
                                double csharp2cuda_temp_134 = (b)[right_index];
                                (*(csharp2cuda_temp_133) = csharp2cuda_temp_134);
                            }
                        }
                    }
#line 247 "TransportModule.cs"
                    break;
                }
#line 249 "TransportModule.cs"
            case 5:
#line 250 "TransportModule.cs"
#line 250 "TransportModule.cs"
                int csharp2cuda_temp_135 = (first)->count;
#line 250 "TransportModule.cs"
                int csharp2cuda_temp_136 = (second)->count;
#line 250 "TransportModule.cs"
                bool csharp2cuda_temp_137;
#line 250 "TransportModule.cs"
                if (!(((csharp2cuda_temp_135) != (csharp2cuda_temp_136))))
                {
#line 251 "TransportModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
#line 250 "TransportModule.cs"
                    csharp2cuda_temp_137 = (!(mathblocks_advanced_distribution(a, csharp2cuda_temp_138)));
                }
                else
                {
#line 250 "TransportModule.cs"
                    csharp2cuda_temp_137 = true;
                }
#line 250 "TransportModule.cs"
                bool csharp2cuda_temp_139;
#line 250 "TransportModule.cs"
                if (!(csharp2cuda_temp_137))
                {
#line 252 "TransportModule.cs"
                    int csharp2cuda_temp_140 = (second)->count;
#line 250 "TransportModule.cs"
                    csharp2cuda_temp_139 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_140)));
                }
                else
                {
#line 250 "TransportModule.cs"
                    csharp2cuda_temp_139 = true;
                }
                if (csharp2cuda_temp_139)
#line 253 "TransportModule.cs"
                {
#line 254 "TransportModule.cs"
#line 254 "TransportModule.cs"
                    int* csharp2cuda_temp_141 = &((output)->valid);
                    (*(csharp2cuda_temp_141) = 0);
#line 255 "TransportModule.cs"
                    break;
                }
#line 257 "TransportModule.cs"
                {
#line 258 "TransportModule.cs"
                    double cumulative = 0.0;
#line 259 "TransportModule.cs"
                    double total = 0.0;
#line 260 "TransportModule.cs"
                    {
#line 260 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 260 "TransportModule.cs"
                            int csharp2cuda_temp_143 = (first)->count;
                            if (!(((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_143, 1)))))
                                break;
#line 261 "TransportModule.cs"
                            {
#line 262 "TransportModule.cs"
#line 262 "TransportModule.cs"
                                double* csharp2cuda_temp_144 = &(cumulative);
#line 262 "TransportModule.cs"
                                double csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
#line 262 "TransportModule.cs"
                                double csharp2cuda_temp_146 = (a)[index];
#line 262 "TransportModule.cs"
                                double csharp2cuda_temp_147 = (b)[index];
                                (*(csharp2cuda_temp_144) = __dadd_rn(csharp2cuda_temp_145, __dsub_rn(csharp2cuda_temp_146, csharp2cuda_temp_147)));
#line 263 "TransportModule.cs"
#line 263 "TransportModule.cs"
                                double* csharp2cuda_temp_148 = &(total);
#line 263 "TransportModule.cs"
                                double csharp2cuda_temp_149 = *(csharp2cuda_temp_148);
                                (*(csharp2cuda_temp_148) = __dadd_rn(csharp2cuda_temp_149, fabs(cumulative)));
                            }
#line 260 "TransportModule.cs"
                            int* csharp2cuda_temp_142 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
                        }
                    }
#line 265 "TransportModule.cs"
#line 265 "TransportModule.cs"
                    double* csharp2cuda_temp_150 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_150) = total);
#line 266 "TransportModule.cs"
                    break;
                }
#line 268 "TransportModule.cs"
            case 6:
#line 269 "TransportModule.cs"
#line 269 "TransportModule.cs"
                int csharp2cuda_temp_151 = (first)->rows;
#line 269 "TransportModule.cs"
                int csharp2cuda_temp_152 = (first)->columns;
#line 269 "TransportModule.cs"
                bool csharp2cuda_temp_153 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_151, csharp2cuda_temp_152);
                if ((!(csharp2cuda_temp_153)))
                {
#line 270 "TransportModule.cs"
                    break;
                }
#line 271 "TransportModule.cs"
#line 271 "TransportModule.cs"
                int csharp2cuda_temp_154 = (first)->rows;
#line 271 "TransportModule.cs"
                int csharp2cuda_temp_155 = (second)->count;
#line 271 "TransportModule.cs"
                bool csharp2cuda_temp_156;
#line 271 "TransportModule.cs"
                if (!(((csharp2cuda_temp_154) != (csharp2cuda_temp_155))))
                {
#line 271 "TransportModule.cs"
                    int csharp2cuda_temp_157 = (first)->columns;
#line 271 "TransportModule.cs"
                    int csharp2cuda_temp_158 = (third)->count;
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_156 = ((csharp2cuda_temp_157) != (csharp2cuda_temp_158));
                }
                else
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_156 = true;
                }
#line 271 "TransportModule.cs"
                bool csharp2cuda_temp_159;
#line 271 "TransportModule.cs"
                if (!(csharp2cuda_temp_156))
                {
#line 272 "TransportModule.cs"
                    int csharp2cuda_temp_160 = (second)->count;
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_159 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_160)));
                }
                else
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_159 = true;
                }
#line 271 "TransportModule.cs"
                bool csharp2cuda_temp_161;
#line 271 "TransportModule.cs"
                if (!(csharp2cuda_temp_159))
                {
#line 273 "TransportModule.cs"
                    int csharp2cuda_temp_162 = (third)->count;
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_161 = (!(mathblocks_advanced_distribution(c, csharp2cuda_temp_162)));
                }
                else
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_161 = true;
                }
#line 271 "TransportModule.cs"
                bool csharp2cuda_temp_163;
#line 271 "TransportModule.cs"
                if (!(csharp2cuda_temp_161))
                {
#line 274 "TransportModule.cs"
                    double csharp2cuda_temp_164 = (fourth)->scalar_value;
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_163 = ((csharp2cuda_temp_164) <= (0.0));
                }
                else
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_163 = true;
                }
#line 271 "TransportModule.cs"
                bool csharp2cuda_temp_165;
#line 271 "TransportModule.cs"
                if (!(csharp2cuda_temp_163))
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_165 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 271 "TransportModule.cs"
                    csharp2cuda_temp_165 = true;
                }
                if (csharp2cuda_temp_165)
#line 275 "TransportModule.cs"
                {
#line 276 "TransportModule.cs"
#line 276 "TransportModule.cs"
                    int* csharp2cuda_temp_166 = &((output)->valid);
                    (*(csharp2cuda_temp_166) = 0);
#line 277 "TransportModule.cs"
                    break;
                }
#line 279 "TransportModule.cs"
                {
#line 280 "TransportModule.cs"
                    int iterations = 0;
#line 281 "TransportModule.cs"
#line 281 "TransportModule.cs"
                    double csharp2cuda_temp_167 = (fifth)->scalar_value;
#line 281 "TransportModule.cs"
                    int* csharp2cuda_temp_168 = &(iterations);
#line 281 "TransportModule.cs"
                    bool csharp2cuda_temp_169 = mathblocks_sequence_positive_integer(csharp2cuda_temp_167, csharp2cuda_temp_168);
#line 281 "TransportModule.cs"
                    bool csharp2cuda_temp_170;
#line 281 "TransportModule.cs"
                    if (!((!(csharp2cuda_temp_169))))
                    {
#line 281 "TransportModule.cs"
                        csharp2cuda_temp_170 = ((iterations) > (10000));
                    }
                    else
                    {
#line 281 "TransportModule.cs"
                        csharp2cuda_temp_170 = true;
                    }
                    if (csharp2cuda_temp_170)
#line 282 "TransportModule.cs"
                    {
#line 283 "TransportModule.cs"
#line 283 "TransportModule.cs"
                        int* csharp2cuda_temp_171 = &((output)->valid);
                        (*(csharp2cuda_temp_171) = 0);
#line 284 "TransportModule.cs"
                        break;
                    }
#line 286 "TransportModule.cs"
                    double* kernel = scratch;
#line 287 "TransportModule.cs"
                    int csharp2cuda_temp_172 = (first)->count;
#line 287 "TransportModule.cs"
                    double* left_scale = csharp2cuda_pointer_add(kernel, csharp2cuda_temp_172);
#line 288 "TransportModule.cs"
                    int csharp2cuda_temp_173 = (first)->rows;
#line 288 "TransportModule.cs"
                    double* right_scale = csharp2cuda_pointer_add(left_scale, csharp2cuda_temp_173);
#line 289 "TransportModule.cs"
                    {
#line 289 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 289 "TransportModule.cs"
                            int csharp2cuda_temp_175 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_175))))
                                break;
#line 290 "TransportModule.cs"
                            {
#line 290 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 290 "TransportModule.cs"
                                    int csharp2cuda_temp_177 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_177))))
                                        break;
#line 291 "TransportModule.cs"
#line 291 "TransportModule.cs"
                                    int csharp2cuda_temp_178 = (first)->columns;
#line 291 "TransportModule.cs"
                                    double* csharp2cuda_temp_179 = &((kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_178), column)]);
#line 292 "TransportModule.cs"
                                    int csharp2cuda_temp_180 = (first)->columns;
#line 292 "TransportModule.cs"
                                    double csharp2cuda_temp_181 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_180), column)];
#line 293 "TransportModule.cs"
                                    double csharp2cuda_temp_182 = (fourth)->scalar_value;
#line 292 "TransportModule.cs"
                                    double csharp2cuda_temp_183 = __ddiv_rn((-(csharp2cuda_temp_181)), csharp2cuda_temp_182);
                                    (*(csharp2cuda_temp_179) = mathblocks_exponential(csharp2cuda_temp_183));
#line 290 "TransportModule.cs"
                                    int* csharp2cuda_temp_176 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_176));
                                }
                            }
#line 289 "TransportModule.cs"
                            int* csharp2cuda_temp_174 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_174));
                        }
                    }
#line 294 "TransportModule.cs"
                    {
#line 294 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 294 "TransportModule.cs"
                            int csharp2cuda_temp_185 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_185))))
                                break;
#line 295 "TransportModule.cs"
#line 295 "TransportModule.cs"
                            double* csharp2cuda_temp_186 = &((left_scale)[row]);
                            (*(csharp2cuda_temp_186) = 1.0);
#line 294 "TransportModule.cs"
                            int* csharp2cuda_temp_184 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_184));
                        }
                    }
#line 296 "TransportModule.cs"
                    {
#line 296 "TransportModule.cs"
                        int column = 0;
                        while (true)
                        {
#line 296 "TransportModule.cs"
                            int csharp2cuda_temp_188 = (first)->columns;
                            if (!(((column) < (csharp2cuda_temp_188))))
                                break;
#line 297 "TransportModule.cs"
#line 297 "TransportModule.cs"
                            double* csharp2cuda_temp_189 = &((right_scale)[column]);
                            (*(csharp2cuda_temp_189) = 1.0);
#line 296 "TransportModule.cs"
                            int* csharp2cuda_temp_187 = &(column);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_187));
                        }
                    }
#line 298 "TransportModule.cs"
                    {
#line 298 "TransportModule.cs"
                        int iteration = 0;
                        while (true)
                        {
                            if (!(((iteration) < (iterations))))
                                break;
#line 299 "TransportModule.cs"
                            {
#line 300 "TransportModule.cs"
                                {
#line 300 "TransportModule.cs"
                                    int row = 0;
                                    while (true)
                                    {
#line 300 "TransportModule.cs"
                                        int csharp2cuda_temp_192 = (first)->rows;
                                        if (!(((row) < (csharp2cuda_temp_192))))
                                            break;
#line 301 "TransportModule.cs"
                                        {
#line 302 "TransportModule.cs"
                                            double sum = 0.0;
#line 303 "TransportModule.cs"
                                            {
#line 303 "TransportModule.cs"
                                                int column = 0;
                                                while (true)
                                                {
#line 303 "TransportModule.cs"
                                                    int csharp2cuda_temp_194 = (first)->columns;
                                                    if (!(((column) < (csharp2cuda_temp_194))))
                                                        break;
#line 304 "TransportModule.cs"
#line 304 "TransportModule.cs"
                                                    double* csharp2cuda_temp_195 = &(sum);
#line 304 "TransportModule.cs"
                                                    double csharp2cuda_temp_196 = *(csharp2cuda_temp_195);
#line 304 "TransportModule.cs"
                                                    int csharp2cuda_temp_197 = (first)->columns;
#line 304 "TransportModule.cs"
                                                    double csharp2cuda_temp_198 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_197), column)];
#line 304 "TransportModule.cs"
                                                    double csharp2cuda_temp_199 = (right_scale)[column];
                                                    (*(csharp2cuda_temp_195) = __dadd_rn(csharp2cuda_temp_196, __dmul_rn(csharp2cuda_temp_198, csharp2cuda_temp_199)));
#line 303 "TransportModule.cs"
                                                    int* csharp2cuda_temp_193 = &(column);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_193));
                                                }
                                            }
#line 305 "TransportModule.cs"
#line 305 "TransportModule.cs"
                                            double* csharp2cuda_temp_200 = &((left_scale)[row]);
#line 305 "TransportModule.cs"
                                            double csharp2cuda_temp_201 = (b)[row];
#line 305 "TransportModule.cs"
                                            double csharp2cuda_temp_202 = __ddiv_rn(csharp2cuda_temp_201, sum);
                                            (*(csharp2cuda_temp_200) = csharp2cuda_temp_202);
                                        }
#line 300 "TransportModule.cs"
                                        int* csharp2cuda_temp_191 = &(row);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_191));
                                    }
                                }
#line 307 "TransportModule.cs"
                                {
#line 307 "TransportModule.cs"
                                    int column = 0;
                                    while (true)
                                    {
#line 307 "TransportModule.cs"
                                        int csharp2cuda_temp_204 = (first)->columns;
                                        if (!(((column) < (csharp2cuda_temp_204))))
                                            break;
#line 308 "TransportModule.cs"
                                        {
#line 309 "TransportModule.cs"
                                            double sum = 0.0;
#line 310 "TransportModule.cs"
                                            {
#line 310 "TransportModule.cs"
                                                int row = 0;
                                                while (true)
                                                {
#line 310 "TransportModule.cs"
                                                    int csharp2cuda_temp_206 = (first)->rows;
                                                    if (!(((row) < (csharp2cuda_temp_206))))
                                                        break;
#line 311 "TransportModule.cs"
#line 311 "TransportModule.cs"
                                                    double* csharp2cuda_temp_207 = &(sum);
#line 311 "TransportModule.cs"
                                                    double csharp2cuda_temp_208 = *(csharp2cuda_temp_207);
#line 311 "TransportModule.cs"
                                                    int csharp2cuda_temp_209 = (first)->columns;
#line 311 "TransportModule.cs"
                                                    double csharp2cuda_temp_210 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_209), column)];
#line 311 "TransportModule.cs"
                                                    double csharp2cuda_temp_211 = (left_scale)[row];
                                                    (*(csharp2cuda_temp_207) = __dadd_rn(csharp2cuda_temp_208, __dmul_rn(csharp2cuda_temp_210, csharp2cuda_temp_211)));
#line 310 "TransportModule.cs"
                                                    int* csharp2cuda_temp_205 = &(row);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_205));
                                                }
                                            }
#line 312 "TransportModule.cs"
#line 312 "TransportModule.cs"
                                            double* csharp2cuda_temp_212 = &((right_scale)[column]);
#line 312 "TransportModule.cs"
                                            double csharp2cuda_temp_213 = (c)[column];
#line 312 "TransportModule.cs"
                                            double csharp2cuda_temp_214 = __ddiv_rn(csharp2cuda_temp_213, sum);
                                            (*(csharp2cuda_temp_212) = csharp2cuda_temp_214);
                                        }
#line 307 "TransportModule.cs"
                                        int* csharp2cuda_temp_203 = &(column);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_203));
                                    }
                                }
                            }
#line 298 "TransportModule.cs"
                            int* csharp2cuda_temp_190 = &(iteration);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
                        }
                    }
#line 315 "TransportModule.cs"
                    {
#line 315 "TransportModule.cs"
                        int row = 0;
                        while (true)
                        {
#line 315 "TransportModule.cs"
                            int csharp2cuda_temp_216 = (first)->rows;
                            if (!(((row) < (csharp2cuda_temp_216))))
                                break;
#line 316 "TransportModule.cs"
                            {
#line 316 "TransportModule.cs"
                                int column = 0;
                                while (true)
                                {
#line 316 "TransportModule.cs"
                                    int csharp2cuda_temp_218 = (first)->columns;
                                    if (!(((column) < (csharp2cuda_temp_218))))
                                        break;
#line 317 "TransportModule.cs"
#line 317 "TransportModule.cs"
                                    int csharp2cuda_temp_219 = (first)->columns;
#line 317 "TransportModule.cs"
                                    double* csharp2cuda_temp_220 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_219), column)]);
#line 318 "TransportModule.cs"
                                    double csharp2cuda_temp_221 = (left_scale)[row];
#line 318 "TransportModule.cs"
                                    int csharp2cuda_temp_222 = (first)->columns;
#line 318 "TransportModule.cs"
                                    double csharp2cuda_temp_223 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_222), column)];
#line 319 "TransportModule.cs"
                                    double csharp2cuda_temp_224 = (right_scale)[column];
                                    (*(csharp2cuda_temp_220) = __dmul_rn(__dmul_rn(csharp2cuda_temp_221, csharp2cuda_temp_223), csharp2cuda_temp_224));
#line 316 "TransportModule.cs"
                                    int* csharp2cuda_temp_217 = &(column);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
                                }
                            }
#line 315 "TransportModule.cs"
                            int* csharp2cuda_temp_215 = &(row);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_215));
                        }
                    }
#line 320 "TransportModule.cs"
                    break;
                }
#line 322 "TransportModule.cs"
            case 7:
#line 323 "TransportModule.cs"
#line 323 "TransportModule.cs"
                int csharp2cuda_temp_225 = (first)->count;
#line 323 "TransportModule.cs"
                bool csharp2cuda_temp_226;
#line 323 "TransportModule.cs"
                if (!(((csharp2cuda_temp_225) <= (0))))
                {
#line 323 "TransportModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
#line 323 "TransportModule.cs"
                    int csharp2cuda_temp_228 = (second)->count;
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_226 = ((csharp2cuda_temp_227) != (csharp2cuda_temp_228));
                }
                else
                {
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_226 = true;
                }
#line 323 "TransportModule.cs"
                bool csharp2cuda_temp_229;
#line 323 "TransportModule.cs"
                if (!(csharp2cuda_temp_226))
                {
#line 324 "TransportModule.cs"
                    double csharp2cuda_temp_230 = (third)->scalar_value;
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_229 = ((csharp2cuda_temp_230) < (1.0));
                }
                else
                {
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_229 = true;
                }
#line 323 "TransportModule.cs"
                bool csharp2cuda_temp_231;
#line 323 "TransportModule.cs"
                if (!(csharp2cuda_temp_229))
                {
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_231 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 323 "TransportModule.cs"
                    csharp2cuda_temp_231 = true;
                }
                if (csharp2cuda_temp_231)
#line 325 "TransportModule.cs"
                {
#line 326 "TransportModule.cs"
#line 326 "TransportModule.cs"
                    int* csharp2cuda_temp_232 = &((output)->valid);
                    (*(csharp2cuda_temp_232) = 0);
#line 327 "TransportModule.cs"
                    break;
                }
#line 329 "TransportModule.cs"
                {
#line 330 "TransportModule.cs"
                    double* left_sorted = scratch;
#line 331 "TransportModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 331 "TransportModule.cs"
                    double* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_233);
#line 332 "TransportModule.cs"
#line 332 "TransportModule.cs"
                    int csharp2cuda_temp_234 = (first)->count;
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_234, left_sorted, false);
#line 333 "TransportModule.cs"
#line 333 "TransportModule.cs"
                    int csharp2cuda_temp_235 = (second)->count;
                    mathblocks_statistics_sort_copy(b, csharp2cuda_temp_235, right_sorted, false);
#line 334 "TransportModule.cs"
                    double sum = 0.0;
#line 335 "TransportModule.cs"
                    {
#line 335 "TransportModule.cs"
                        int index = 0;
                        while (true)
                        {
#line 335 "TransportModule.cs"
                            int csharp2cuda_temp_237 = (first)->count;
                            if (!(((index) < (csharp2cuda_temp_237))))
                                break;
#line 336 "TransportModule.cs"
#line 336 "TransportModule.cs"
                            double* csharp2cuda_temp_238 = &(sum);
#line 336 "TransportModule.cs"
                            double csharp2cuda_temp_239 = *(csharp2cuda_temp_238);
#line 337 "TransportModule.cs"
                            double csharp2cuda_temp_240 = (left_sorted)[index];
#line 337 "TransportModule.cs"
                            double csharp2cuda_temp_241 = (right_sorted)[index];
#line 338 "TransportModule.cs"
                            double csharp2cuda_temp_242 = (third)->scalar_value;
                            (*(csharp2cuda_temp_238) = __dadd_rn(csharp2cuda_temp_239, mathblocks_power(fabs(__dsub_rn(csharp2cuda_temp_240, csharp2cuda_temp_241)), csharp2cuda_temp_242)));
#line 335 "TransportModule.cs"
                            int* csharp2cuda_temp_236 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_236));
                        }
                    }
#line 339 "TransportModule.cs"
#line 339 "TransportModule.cs"
                    double* csharp2cuda_temp_243 = &((output)->scalar_value);
#line 340 "TransportModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 340 "TransportModule.cs"
                    double csharp2cuda_temp_245 = __ddiv_rn(sum, ((double)(csharp2cuda_temp_244)));
#line 341 "TransportModule.cs"
                    double csharp2cuda_temp_246 = (third)->scalar_value;
#line 341 "TransportModule.cs"
                    double csharp2cuda_temp_247 = __ddiv_rn(1.0, csharp2cuda_temp_246);
                    (*(csharp2cuda_temp_243) = mathblocks_power(csharp2cuda_temp_245, csharp2cuda_temp_247));
#line 342 "TransportModule.cs"
                    break;
                }
#line 344 "TransportModule.cs"
            case 8:
#line 345 "TransportModule.cs"
#line 345 "TransportModule.cs"
                int csharp2cuda_temp_248 = (first)->count;
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_249;
#line 345 "TransportModule.cs"
                if (!(((csharp2cuda_temp_248) <= (0))))
                {
#line 345 "TransportModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 345 "TransportModule.cs"
                    int csharp2cuda_temp_251 = (second)->count;
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_249 = ((csharp2cuda_temp_250) != (csharp2cuda_temp_251));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_249 = true;
                }
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_252;
#line 345 "TransportModule.cs"
                if (!(csharp2cuda_temp_249))
                {
#line 346 "TransportModule.cs"
                    int csharp2cuda_temp_253 = (third)->count;
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_252 = ((csharp2cuda_temp_253) <= (0));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_252 = true;
                }
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_254;
#line 345 "TransportModule.cs"
                if (!(csharp2cuda_temp_252))
                {
#line 346 "TransportModule.cs"
                    int csharp2cuda_temp_255 = (third)->count;
#line 346 "TransportModule.cs"
                    int csharp2cuda_temp_256 = (fourth)->count;
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_254 = ((csharp2cuda_temp_255) != (csharp2cuda_temp_256));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_254 = true;
                }
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_257;
#line 345 "TransportModule.cs"
                if (!(csharp2cuda_temp_254))
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_257 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_257 = true;
                }
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_258;
#line 345 "TransportModule.cs"
                if (!(csharp2cuda_temp_257))
                {
#line 347 "TransportModule.cs"
                    int csharp2cuda_temp_259 = (second)->count;
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_258 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_259)));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_258 = true;
                }
#line 345 "TransportModule.cs"
                bool csharp2cuda_temp_260;
#line 345 "TransportModule.cs"
                if (!(csharp2cuda_temp_258))
                {
#line 348 "TransportModule.cs"
                    int csharp2cuda_temp_261 = (fourth)->count;
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_260 = (!(mathblocks_advanced_distribution(d, csharp2cuda_temp_261)));
                }
                else
                {
#line 345 "TransportModule.cs"
                    csharp2cuda_temp_260 = true;
                }
                if (csharp2cuda_temp_260)
#line 349 "TransportModule.cs"
                {
#line 350 "TransportModule.cs"
#line 350 "TransportModule.cs"
                    int* csharp2cuda_temp_262 = &((output)->valid);
                    (*(csharp2cuda_temp_262) = 0);
#line 351 "TransportModule.cs"
                    break;
                }
#line 353 "TransportModule.cs"
                {
#line 354 "TransportModule.cs"
                    int* left_order = ((int*)(scratch));
#line 355 "TransportModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
#line 355 "TransportModule.cs"
                    int* right_order = csharp2cuda_pointer_add(left_order, csharp2cuda_temp_263);
#line 356 "TransportModule.cs"
                    int csharp2cuda_temp_264 = (third)->count;
#line 356 "TransportModule.cs"
                    int* left_buffer = csharp2cuda_pointer_add(right_order, csharp2cuda_temp_264);
#line 357 "TransportModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 357 "TransportModule.cs"
                    int* right_buffer = csharp2cuda_pointer_add(left_buffer, csharp2cuda_temp_265);
#line 358 "TransportModule.cs"
#line 358 "TransportModule.cs"
                    int csharp2cuda_temp_266 = (first)->count;
                    mathblocks_stable_index_order(a, csharp2cuda_temp_266, left_order, left_buffer);
#line 359 "TransportModule.cs"
#line 359 "TransportModule.cs"
                    int csharp2cuda_temp_267 = (third)->count;
                    mathblocks_stable_index_order(c, csharp2cuda_temp_267, right_order, right_buffer);
#line 360 "TransportModule.cs"
                    int left_index = 0;
#line 361 "TransportModule.cs"
                    int right_index = 0;
#line 362 "TransportModule.cs"
                    int csharp2cuda_temp_268 = (left_order)[0];
#line 362 "TransportModule.cs"
                    double left_remaining = (b)[csharp2cuda_temp_268];
#line 363 "TransportModule.cs"
                    int csharp2cuda_temp_269 = (right_order)[0];
#line 363 "TransportModule.cs"
                    double right_remaining = (d)[csharp2cuda_temp_269];
#line 364 "TransportModule.cs"
                    double total = 0.0;
#line 365 "TransportModule.cs"
                    while (true)
                    {
#line 365 "TransportModule.cs"
                        int csharp2cuda_temp_270 = (first)->count;
#line 365 "TransportModule.cs"
                        bool csharp2cuda_temp_271;
#line 365 "TransportModule.cs"
                        if (((left_index) < (csharp2cuda_temp_270)))
                        {
#line 365 "TransportModule.cs"
                            int csharp2cuda_temp_272 = (third)->count;
#line 365 "TransportModule.cs"
                            csharp2cuda_temp_271 = ((right_index) < (csharp2cuda_temp_272));
                        }
                        else
                        {
#line 365 "TransportModule.cs"
                            csharp2cuda_temp_271 = false;
                        }
                        if (!(csharp2cuda_temp_271))
                            break;
#line 366 "TransportModule.cs"
                        {
#line 367 "TransportModule.cs"
                            double csharp2cuda_temp_273;
#line 367 "TransportModule.cs"
                            if (((left_remaining) < (right_remaining)))
                            {
#line 367 "TransportModule.cs"
                                csharp2cuda_temp_273 = left_remaining;
                            }
                            else
                            {
#line 367 "TransportModule.cs"
                                csharp2cuda_temp_273 = right_remaining;
                            }
#line 367 "TransportModule.cs"
                            double amount = csharp2cuda_temp_273;
#line 370 "TransportModule.cs"
#line 370 "TransportModule.cs"
                            double* csharp2cuda_temp_274 = &(total);
#line 370 "TransportModule.cs"
                            double csharp2cuda_temp_275 = *(csharp2cuda_temp_274);
#line 371 "TransportModule.cs"
                            int csharp2cuda_temp_276 = (left_order)[left_index];
#line 371 "TransportModule.cs"
                            double csharp2cuda_temp_277 = (a)[csharp2cuda_temp_276];
#line 371 "TransportModule.cs"
                            int csharp2cuda_temp_278 = (right_order)[right_index];
#line 371 "TransportModule.cs"
                            double csharp2cuda_temp_279 = (c)[csharp2cuda_temp_278];
                            (*(csharp2cuda_temp_274) = __dadd_rn(csharp2cuda_temp_275, __dmul_rn(amount, fabs(__dsub_rn(csharp2cuda_temp_277, csharp2cuda_temp_279)))));
#line 372 "TransportModule.cs"
#line 372 "TransportModule.cs"
                            double* csharp2cuda_temp_280 = &(left_remaining);
#line 372 "TransportModule.cs"
                            double csharp2cuda_temp_281 = *(csharp2cuda_temp_280);
                            (*(csharp2cuda_temp_280) = __dsub_rn(csharp2cuda_temp_281, amount));
#line 373 "TransportModule.cs"
#line 373 "TransportModule.cs"
                            double* csharp2cuda_temp_282 = &(right_remaining);
#line 373 "TransportModule.cs"
                            double csharp2cuda_temp_283 = *(csharp2cuda_temp_282);
                            (*(csharp2cuda_temp_282) = __dsub_rn(csharp2cuda_temp_283, amount));
#line 374 "TransportModule.cs"
#line 374 "TransportModule.cs"
                            bool csharp2cuda_temp_284;
#line 374 "TransportModule.cs"
                            if (((left_remaining) == (0.0)))
                            {
#line 374 "TransportModule.cs"
                                int* csharp2cuda_temp_285 = &(left_index);
#line 374 "TransportModule.cs"
                                int csharp2cuda_temp_286 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_285));
#line 374 "TransportModule.cs"
                                int csharp2cuda_temp_287 = (first)->count;
#line 374 "TransportModule.cs"
                                csharp2cuda_temp_284 = ((csharp2cuda_temp_286) < (csharp2cuda_temp_287));
                            }
                            else
                            {
#line 374 "TransportModule.cs"
                                csharp2cuda_temp_284 = false;
                            }
                            if (csharp2cuda_temp_284)
                            {
#line 375 "TransportModule.cs"
#line 375 "TransportModule.cs"
                                double* csharp2cuda_temp_288 = &(left_remaining);
#line 375 "TransportModule.cs"
                                int csharp2cuda_temp_289 = (left_order)[left_index];
#line 375 "TransportModule.cs"
                                double csharp2cuda_temp_290 = (b)[csharp2cuda_temp_289];
                                (*(csharp2cuda_temp_288) = csharp2cuda_temp_290);
                            }
#line 376 "TransportModule.cs"
#line 376 "TransportModule.cs"
                            bool csharp2cuda_temp_291;
#line 376 "TransportModule.cs"
                            if (((right_remaining) == (0.0)))
                            {
#line 376 "TransportModule.cs"
                                int* csharp2cuda_temp_292 = &(right_index);
#line 376 "TransportModule.cs"
                                int csharp2cuda_temp_293 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_292));
#line 376 "TransportModule.cs"
                                int csharp2cuda_temp_294 = (third)->count;
#line 376 "TransportModule.cs"
                                csharp2cuda_temp_291 = ((csharp2cuda_temp_293) < (csharp2cuda_temp_294));
                            }
                            else
                            {
#line 376 "TransportModule.cs"
                                csharp2cuda_temp_291 = false;
                            }
                            if (csharp2cuda_temp_291)
                            {
#line 377 "TransportModule.cs"
#line 377 "TransportModule.cs"
                                double* csharp2cuda_temp_295 = &(right_remaining);
#line 377 "TransportModule.cs"
                                int csharp2cuda_temp_296 = (right_order)[right_index];
#line 377 "TransportModule.cs"
                                double csharp2cuda_temp_297 = (d)[csharp2cuda_temp_296];
                                (*(csharp2cuda_temp_295) = csharp2cuda_temp_297);
                            }
                        }
                    }
#line 379 "TransportModule.cs"
#line 379 "TransportModule.cs"
                    double* csharp2cuda_temp_298 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_298) = total);
#line 380 "TransportModule.cs"
                    break;
                }
#line 382 "TransportModule.cs"
            case 9:
            case 10:
#line 384 "TransportModule.cs"
#line 384 "TransportModule.cs"
                int csharp2cuda_temp_299 = (first)->rows;
#line 384 "TransportModule.cs"
                int csharp2cuda_temp_300 = (second)->columns;
#line 384 "TransportModule.cs"
                bool csharp2cuda_temp_301 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_299, csharp2cuda_temp_300);
                if ((!(csharp2cuda_temp_301)))
                {
#line 385 "TransportModule.cs"
                    break;
                }
#line 386 "TransportModule.cs"
#line 386 "TransportModule.cs"
                int csharp2cuda_temp_302 = (first)->columns;
#line 386 "TransportModule.cs"
                int csharp2cuda_temp_303 = (second)->rows;
                if (((csharp2cuda_temp_302) != (csharp2cuda_temp_303)))
#line 387 "TransportModule.cs"
                {
#line 388 "TransportModule.cs"
#line 388 "TransportModule.cs"
                    int* csharp2cuda_temp_304 = &((output)->valid);
                    (*(csharp2cuda_temp_304) = 0);
#line 389 "TransportModule.cs"
                    break;
                }
#line 391 "TransportModule.cs"
                {
#line 391 "TransportModule.cs"
                    int row = 0;
                    while (true)
                    {
#line 391 "TransportModule.cs"
                        int csharp2cuda_temp_306 = (first)->rows;
                        if (!(((row) < (csharp2cuda_temp_306))))
                            break;
#line 392 "TransportModule.cs"
                        {
#line 392 "TransportModule.cs"
                            int column = 0;
                            while (true)
                            {
#line 392 "TransportModule.cs"
                                int csharp2cuda_temp_308 = (second)->columns;
                                if (!(((column) < (csharp2cuda_temp_308))))
                                    break;
#line 393 "TransportModule.cs"
                                {
#line 394 "TransportModule.cs"
                                    double csharp2cuda_temp_309;
#line 394 "TransportModule.cs"
                                    if (((opcode) == (9)))
                                    {
#line 394 "TransportModule.cs"
                                        csharp2cuda_temp_309 = (-(mathblocks_positive_infinity()));
                                    }
                                    else
                                    {
#line 394 "TransportModule.cs"
                                        csharp2cuda_temp_309 = mathblocks_positive_infinity();
                                    }
#line 394 "TransportModule.cs"
                                    double selected = csharp2cuda_temp_309;
#line 397 "TransportModule.cs"
                                    {
#line 397 "TransportModule.cs"
                                        int inner = 0;
                                        while (true)
                                        {
#line 397 "TransportModule.cs"
                                            int csharp2cuda_temp_311 = (first)->columns;
                                            if (!(((inner) < (csharp2cuda_temp_311))))
                                                break;
#line 398 "TransportModule.cs"
                                            {
#line 399 "TransportModule.cs"
                                                int csharp2cuda_temp_312 = (first)->columns;
#line 399 "TransportModule.cs"
                                                double csharp2cuda_temp_313 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_312), inner)];
#line 400 "TransportModule.cs"
                                                int csharp2cuda_temp_314 = (second)->columns;
#line 400 "TransportModule.cs"
                                                double csharp2cuda_temp_315 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_314), column)];
#line 399 "TransportModule.cs"
                                                double candidate = __dadd_rn(csharp2cuda_temp_313, csharp2cuda_temp_315);
#line 402 "TransportModule.cs"
#line 402 "TransportModule.cs"
                                                double* csharp2cuda_temp_316 = &(selected);
#line 402 "TransportModule.cs"
                                                double csharp2cuda_temp_317;
#line 402 "TransportModule.cs"
                                                if (((opcode) == (9)))
                                                {
#line 402 "TransportModule.cs"
                                                    csharp2cuda_temp_317 = mathblocks_maximum(selected, candidate);
                                                }
                                                else
                                                {
#line 402 "TransportModule.cs"
                                                    csharp2cuda_temp_317 = mathblocks_minimum(selected, candidate);
                                                }
                                                (*(csharp2cuda_temp_316) = csharp2cuda_temp_317);
                                            }
#line 397 "TransportModule.cs"
                                            int* csharp2cuda_temp_310 = &(inner);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_310));
                                        }
                                    }
#line 406 "TransportModule.cs"
#line 406 "TransportModule.cs"
                                    int csharp2cuda_temp_318 = (second)->columns;
#line 406 "TransportModule.cs"
                                    double* csharp2cuda_temp_319 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_318), column)]);
                                    (*(csharp2cuda_temp_319) = selected);
                                }
#line 392 "TransportModule.cs"
                                int* csharp2cuda_temp_307 = &(column);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_307));
                            }
                        }
#line 391 "TransportModule.cs"
                        int* csharp2cuda_temp_305 = &(row);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_305));
                    }
                }
#line 408 "TransportModule.cs"
                break;
        }
#line 411 "TransportModule.cs"
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_320 = (output)->valid;
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_321;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_320)
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_321 = ((opcode) != (3));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_321 = false;
        }
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_322;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_321)
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_322 = ((opcode) != (4));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_322 = false;
        }
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_323;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_322)
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_323 = ((opcode) != (6));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_323 = false;
        }
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_324;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_323)
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_324 = ((opcode) != (9));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_324 = false;
        }
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_325;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_324)
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_325 = ((opcode) != (10));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_325 = false;
        }
#line 411 "TransportModule.cs"
        bool csharp2cuda_temp_326;
#line 411 "TransportModule.cs"
        if (csharp2cuda_temp_325)
        {
#line 413 "TransportModule.cs"
            double csharp2cuda_temp_327 = (output)->scalar_value;
#line 411 "TransportModule.cs"
            csharp2cuda_temp_326 = (!(isfinite(csharp2cuda_temp_327)));
        }
        else
        {
#line 411 "TransportModule.cs"
            csharp2cuda_temp_326 = false;
        }
        if (csharp2cuda_temp_326)
#line 414 "TransportModule.cs"
        {
#line 415 "TransportModule.cs"
#line 415 "TransportModule.cs"
            int* csharp2cuda_temp_328 = &((output)->valid);
            (*(csharp2cuda_temp_328) = 0);
        }
#line 417 "TransportModule.cs"
#line 417 "TransportModule.cs"
        bool csharp2cuda_temp_329 = (output)->valid;
#line 417 "TransportModule.cs"
        bool csharp2cuda_temp_330;
#line 417 "TransportModule.cs"
        if (csharp2cuda_temp_329)
        {
#line 417 "TransportModule.cs"
            bool csharp2cuda_temp_331;
#line 417 "TransportModule.cs"
            if (!(((opcode) == (3))))
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_331 = ((opcode) == (4));
            }
            else
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_331 = true;
            }
#line 417 "TransportModule.cs"
            bool csharp2cuda_temp_332;
#line 417 "TransportModule.cs"
            if (!(csharp2cuda_temp_331))
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_332 = ((opcode) == (6));
            }
            else
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_332 = true;
            }
#line 417 "TransportModule.cs"
            bool csharp2cuda_temp_333;
#line 417 "TransportModule.cs"
            if (!(csharp2cuda_temp_332))
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_333 = ((opcode) == (9));
            }
            else
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_333 = true;
            }
#line 417 "TransportModule.cs"
            bool csharp2cuda_temp_334;
#line 417 "TransportModule.cs"
            if (!(csharp2cuda_temp_333))
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_334 = ((opcode) == (10));
            }
            else
            {
#line 417 "TransportModule.cs"
                csharp2cuda_temp_334 = true;
            }
#line 417 "TransportModule.cs"
            csharp2cuda_temp_330 = csharp2cuda_temp_334;
        }
        else
        {
#line 417 "TransportModule.cs"
            csharp2cuda_temp_330 = false;
        }
        if (csharp2cuda_temp_330)
        {
#line 418 "TransportModule.cs"
            {
#line 418 "TransportModule.cs"
                int index = 0;
                while (true)
                {
#line 418 "TransportModule.cs"
                    int csharp2cuda_temp_336 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_336))))
                        break;
#line 419 "TransportModule.cs"
#line 419 "TransportModule.cs"
                    double csharp2cuda_temp_337 = (result)[index];
                    if ((!(isfinite(csharp2cuda_temp_337))))
                    {
#line 419 "TransportModule.cs"
#line 419 "TransportModule.cs"
                        int* csharp2cuda_temp_338 = &((output)->valid);
                        (*(csharp2cuda_temp_338) = 0);
                    }
#line 418 "TransportModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
                }
            }
        }
    }
}

#line 64 "TransportModule.cs"
__device__ double mathblocks_transport_mean_pairwise(
    const double* left,
    int left_count,
    const double* right,
    int right_count)
#line 70 "TransportModule.cs"
{
#line 71 "TransportModule.cs"
    double sum = 0.0;
#line 72 "TransportModule.cs"
    {
#line 72 "TransportModule.cs"
        int left_index = 0;
        while (true)
        {
            if (!(((left_index) < (left_count))))
                break;
#line 73 "TransportModule.cs"
            {
#line 73 "TransportModule.cs"
                int right_index = 0;
                while (true)
                {
                    if (!(((right_index) < (right_count))))
                        break;
#line 74 "TransportModule.cs"
#line 74 "TransportModule.cs"
                    double* csharp2cuda_temp_2 = &(sum);
#line 74 "TransportModule.cs"
                    double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 74 "TransportModule.cs"
                    double csharp2cuda_temp_4 = (left)[left_index];
#line 74 "TransportModule.cs"
                    double csharp2cuda_temp_5 = (right)[right_index];
                    (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, fabs(__dsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5))));
#line 73 "TransportModule.cs"
                    int* csharp2cuda_temp_1 = &(right_index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                }
            }
#line 72 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(left_index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 75 "TransportModule.cs"
    return __ddiv_rn(sum, ((double)(csharp2cuda_i32_mul(left_count, right_count))));
}